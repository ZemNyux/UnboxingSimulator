local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CrateGeometry = require(game:GetService("ReplicatedStorage").Shared.CrateGeometry)
local WeaponConfig = require(game:GetService("ReplicatedStorage").Shared.WeaponConfig)

local AutoCombat = {}
local MELEE_DISTANCE = 2.5
local ROOT_CLEARANCE = 1.1

function AutoCombat.start(player, crates, attack, onTargetChanged, onHoverChanged)
	local mouse = player:GetMouse()
	local hover = Instance.new("Highlight")
	hover.Name = "CrateHover"
	hover.FillTransparency = 1
	hover.OutlineColor = Color3.new(1, 1, 1)
	hover.OutlineTransparency = 0
	hover.Enabled = false
	hover.Parent = player:WaitForChild("PlayerGui")

	local target
	local lastHover
	local tool
	local humanoid
	local root
	local lastSwing = -math.huge
	local beganAt = 0
	local lastPosition
	local stuckSince
	local lastMoveTo = 0
	local blockedSince
	local lastFacing = 0
	local facingTarget
	local connections = {}
	local boundTools = setmetatable({}, { __mode = "k" })
	local characterVersion = 0
	local selectionVersion = 0
	local activeSwing
	local baseGrip
	local settledSince
	local shopOpen = false

	local function stop()
		target = nil
		selectionVersion += 1
		if activeSwing then activeSwing:Cancel() activeSwing = nil end
		if tool and baseGrip then tool.Grip = baseGrip end
		settledSince = nil
		if humanoid then humanoid.AutoRotate = true end
		facingTarget = nil
		onTargetChanged(nil)
		if humanoid and root and humanoid.Health > 0 then
			humanoid:MoveTo(root.Position)
		end
	end

	local function selectTarget(crate)
		if shopOpen then return end
		if not tool or not humanoid or humanoid.Health <= 0 or not root then return end
		if crate.Parent ~= crates or (crate:GetAttribute("Health") or 0) <= 0 then return end
		if target == crate then return end
		if activeSwing then activeSwing:Cancel() activeSwing = nil end
		if tool and baseGrip then tool.Grip = baseGrip end
		settledSince = nil
		selectionVersion += 1
		target = crate
		beganAt = os.clock()
		lastPosition = root.Position
		stuckSince = beganAt
		lastMoveTo = 0
		blockedSince = nil
		onTargetChanged(crate)
	end

	local function bindTool(child)
		if not child:IsA("Tool") or not child:GetAttribute("CrateWeapon") or boundTools[child] then return end
		boundTools[child] = true
		child.Equipped:Connect(function()
			tool = child
			baseGrip = child.Grip
		end)
		child.Unequipped:Connect(function()
			if tool == child then
				stop()
				tool = nil
				baseGrip = nil
			end
		end)
		child.Destroying:Connect(function()
			boundTools[child] = nil
			if tool == child then stop() tool = nil baseGrip = nil end
		end)
		if child.Parent == player.Character then tool = child baseGrip = child.Grip end
	end

	local function bindCharacter(character)
		characterVersion += 1
		local version = characterVersion
		stop()
		tool = nil
		baseGrip = nil
		for _, connection in connections do connection:Disconnect() end
		table.clear(connections)
		local newHumanoid = character:WaitForChild("Humanoid")
		local newRoot = character:WaitForChild("HumanoidRootPart")
		if version ~= characterVersion then return end
		humanoid = newHumanoid
		root = newRoot
		table.insert(connections, humanoid.Died:Connect(stop))
		table.insert(connections, character.ChildAdded:Connect(bindTool))
		for _, child in character:GetChildren() do bindTool(child) end
	end
	player.CharacterAdded:Connect(bindCharacter)
	player:GetAttributeChangedSignal("EquippedWeaponId"):Connect(stop)
	if player.Character then bindCharacter(player.Character) end

	local movementKeys = {
		[Enum.KeyCode.W] = true, [Enum.KeyCode.A] = true, [Enum.KeyCode.S] = true, [Enum.KeyCode.D] = true,
		[Enum.KeyCode.Up] = true, [Enum.KeyCode.Down] = true, [Enum.KeyCode.Left] = true, [Enum.KeyCode.Right] = true,
	}
	UserInputService.InputBegan:Connect(function(input, processed)
		if not target or (processed and UserInputService:GetFocusedTextBox()) then return end
		if movementKeys[input.KeyCode] or input.KeyCode == Enum.KeyCode.Space
			or (input.UserInputType == Enum.UserInputType.Touch and input.Position.X < workspace.CurrentCamera.ViewportSize.X / 2) then
			stop()
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if target and input.KeyCode == Enum.KeyCode.Thumbstick1 and input.Position.Magnitude > 0.15 then stop() end
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if shopOpen or processed or input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		local crate = mouse.Target
		if crate and crate.Parent == crates then selectTarget(crate) end
	end)

	RunService.Heartbeat:Connect(function()
		if shopOpen then
			hover.Adornee = nil
			hover.Enabled = false
			if lastHover then lastHover = nil onHoverChanged(nil) end
			return
		end
		local hovered = mouse.Target
		hover.Adornee = hovered and hovered.Parent == crates and hovered:GetAttribute("Health") and hovered or nil
		hover.Enabled = hover.Adornee ~= nil
		if hover.Adornee ~= lastHover then
			lastHover = hover.Adornee
			onHoverChanged(lastHover)
		end
		if not target then return end
		if not target.Parent or target.Parent ~= crates or (target:GetAttribute("Health") or 0) <= 0
			or not tool or tool.Parent ~= player.Character or not humanoid or humanoid.Health <= 0 or not root then
			stop()
			return
		end
		local offset = Vector3.new(root.Position.X - target.Position.X, 0, root.Position.Z - target.Position.Z)
		local edge = Vector3.new(math.max(math.abs(offset.X) - target.Size.X / 2, 0), 0,
			math.max(math.abs(offset.Z) - target.Size.Z / 2, 0))
		local distance = edge.Magnitude
		local inside = math.abs(offset.X) < target.Size.X / 2 + ROOT_CLEARANCE
			and math.abs(offset.Z) < target.Size.Z / 2 + ROOT_CLEARANCE
		local surfaceDistance = CrateGeometry.surfaceDistance(target, root.Position)
		local weapon = WeaponConfig.ById[tool:GetAttribute("WeaponId")]
		if not weapon then stop() return end
		local reach = weapon.Reach
		local interactionDistance = math.min(MELEE_DISTANCE, reach - 0.5)
		local standDistance = if inside then interactionDistance else math.max(ROOT_CLEARANCE + 0.4, interactionDistance - 1)
		if inside or distance > interactionDistance + 0.35 or surfaceDistance > interactionDistance + 0.35 then
			settledSince = nil
			humanoid.AutoRotate = true
			if os.clock() - beganAt > 12 or (lastPosition and (root.Position - lastPosition).Magnitude < 0.35
				and os.clock() - stuckSince > 2.5) then
				warn("[AutoCombat] Navigation stopped: timeout or no progress")
				stop()
				return
			end
			if not lastPosition or (root.Position - lastPosition).Magnitude >= 0.35 then
				lastPosition = root.Position
				stuckSince = os.clock()
			end
			if os.clock() - lastMoveTo > 0.5 then
				local direction = offset.Magnitude > 0.01 and offset.Unit or Vector3.new(1, 0, 0)
				local closest = Vector3.new(
					math.clamp(root.Position.X, target.Position.X - target.Size.X / 2, target.Position.X + target.Size.X / 2),
					root.Position.Y,
					math.clamp(root.Position.Z, target.Position.Z - target.Size.Z / 2, target.Position.Z + target.Size.Z / 2)
				)
				if inside then
					if math.abs(offset.X) / target.Size.X > math.abs(offset.Z) / target.Size.Z then
						direction = Vector3.new(offset.X >= 0 and 1 or -1, 0, 0)
						closest = Vector3.new(target.Position.X + direction.X * target.Size.X / 2, root.Position.Y, root.Position.Z)
					else
						direction = Vector3.new(0, 0, offset.Z >= 0 and 1 or -1)
						closest = Vector3.new(root.Position.X, root.Position.Y, target.Position.Z + direction.Z * target.Size.Z / 2)
					end
				end
				local stand = closest + direction * standDistance
				humanoid:MoveTo(Vector3.new(stand.X, root.Position.Y, stand.Z))
				lastMoveTo = os.clock()
			end
			return
		end
		local rayParams = RaycastParams.new()
		rayParams.FilterDescendantsInstances = { player.Character }
		local hit = workspace:Raycast(root.Position, target.Position - root.Position, rayParams)
		if not hit or hit.Instance ~= target then
			blockedSince = blockedSince or os.clock()
			if os.clock() - blockedSince > 2.5 then
				warn("[AutoCombat] Target blocked by line of sight")
				stop()
			end
			return
		end
		blockedSince = nil
		settledSince = settledSince or os.clock()
		if os.clock() - settledSince < 0.18 then return end
		if CrateGeometry.surfaceDistance(target, root.Position) > reach - 1 then return end
		if humanoid.AutoRotate then
			humanoid.AutoRotate = false
			humanoid:MoveTo(root.Position)
		end
		local face = Vector3.new(target.Position.X - root.Position.X, 0, target.Position.Z - root.Position.Z)
		if face.Magnitude > 0.01 and (os.clock() - lastFacing > 0.12 or facingTarget ~= target) then
			local desired = CFrame.lookAt(root.Position, root.Position + face)
			if root.CFrame.LookVector:Dot(desired.LookVector) < 0.995 then
				root.CFrame = desired
			end
			lastFacing = os.clock()
			facingTarget = target
		end
		local interval = weapon.AttackInterval
		if os.clock() - lastSwing >= interval + 0.03 then
			lastSwing = os.clock()
			attack:FireServer(target)
			local currentTool = tool
			local grip = baseGrip or currentTool.Grip
			local swing = TweenService:Create(currentTool, TweenInfo.new(interval / 2), { Grip = grip * CFrame.Angles(math.rad(weapon.SwingDegrees), 0, 0) })
			activeSwing = swing
			local version = selectionVersion
			swing:Play()
			swing.Completed:Once(function(state)
				if state == Enum.PlaybackState.Completed and version == selectionVersion and currentTool.Parent then
					activeSwing = TweenService:Create(currentTool, TweenInfo.new(interval / 2), { Grip = grip })
					activeSwing:Play()
				end
			end)
		end
	end)
	return {
		setShopOpen = function(open)
			if open then stop() end
			shopOpen = open
		end,
	}
end

return AutoCombat
