local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ShopZoneGeometry = require(ReplicatedStorage.Shared.ShopZoneGeometry)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local ShowroomCamera = require(script.Parent.ShowroomCamera)
local WeaponShopUI = require(script.Parent.WeaponShopUI)
local ShopZoneController = {}

function ShopZoneController.start(player, combat)
	local request = ReplicatedStorage:WaitForChild("WeaponAction")
	local result = ReplicatedStorage:WaitForChild("WeaponActionResult")
	local open = false
	local armed = true
	local selected = 1
	local pendingId
	local requestVersion = 0
	local camera
	local cameraSession
	local deathConnection
	local backpackWasEnabled
	local frozenHumanoid
	local oldWalkSpeed
	local oldJumpPower
	local oldJumpHeight
	local hiddenHud
	local hudWasEnabled
	local ui

	local function close()
		if not open then return end
		open = false
		armed = false
		pendingId = nil
		ui.processing(false)
		ui.show(false)
		if deathConnection then deathConnection:Disconnect() deathConnection = nil end
		if backpackWasEnabled ~= nil then
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, backpackWasEnabled)
			backpackWasEnabled = nil
		end
		if cameraSession then
			local currentHumanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			cameraSession.close(currentHumanoid)
			cameraSession = nil
		end
		camera = nil
		if frozenHumanoid and frozenHumanoid.Parent and frozenHumanoid.Health > 0 then
			frozenHumanoid.WalkSpeed = oldWalkSpeed
			frozenHumanoid.JumpPower = oldJumpPower
			frozenHumanoid.JumpHeight = oldJumpHeight
		end
		frozenHumanoid = nil
		if hiddenHud and hiddenHud.Parent then hiddenHud.Enabled = hudWasEnabled end
		hiddenHud = nil
		combat.setShopOpen(false)
	end

	local function enter()
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if open or not humanoid or humanoid.Health <= 0 then return end
		local root = character:FindFirstChild("HumanoidRootPart")
		local anchor = ShowroomCamera.findAnchor(WeaponConfig.Order[1])
		if not root or not anchor then return end
		camera = workspace.CurrentCamera
		if not camera then return end
		backpackWasEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
		frozenHumanoid = humanoid
		oldWalkSpeed = humanoid.WalkSpeed
		oldJumpPower = humanoid.JumpPower
		oldJumpHeight = humanoid.JumpHeight
		hiddenHud = player.PlayerGui:FindFirstChild("CrateHUD")
		if hiddenHud then
			hudWasEnabled = hiddenHud.Enabled
			hiddenHud.Enabled = false
		end
		combat.setShopOpen(true)
		humanoid:MoveTo(root.Position)
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
		humanoid.JumpHeight = 0
		cameraSession = ShowroomCamera.start(camera)
		open = true
		armed = false
		selected = 1
		ui.select(selected)
		ui.status("")
		ui.show(true)
		deathConnection = humanoid.Died:Connect(close)
		cameraSession.aimAt(anchor, false)
	end

	ui = WeaponShopUI.create(player, function()
		if not open or pendingId then return end
		local index = (selected - 2) % #WeaponConfig.Order + 1
		local anchor = ShowroomCamera.findAnchor(WeaponConfig.Order[index])
		if not anchor then return end
		selected = index
		ui.select(selected)
		cameraSession.aimAt(anchor, true)
	end, function()
		if not open or pendingId then return end
		local index = selected % #WeaponConfig.Order + 1
		local anchor = ShowroomCamera.findAnchor(WeaponConfig.Order[index])
		if not anchor then return end
		selected = index
		ui.select(selected)
		cameraSession.aimAt(anchor, true)
	end, function(action, id)
		if not open or pendingId then return end
		requestVersion += 1
		local version = requestVersion
		pendingId = id
		ui.processing(true)
		request:FireServer(action, id)
		task.delay(10, function()
			if open and pendingId == id and requestVersion == version then
				pendingId = nil
				ui.processing(false)
				ui.status("Request timed out; check ownership and coins before retrying")
			end
		end)
	end, close)

	result.OnClientEvent:Connect(function(status, id)
		if not open then return end
		if status == "Saved" then
			ui.status(WeaponConfig.ById[id].Name .. " saved permanently")
			return
		elseif status == "SavePending" then
			ui.status("Purchase active; save pending. Stay connected.")
			return
		end
		if pendingId ~= id then return end
		pendingId = nil
		ui.processing(false)
		local messages = {
			Accepted = "Purchase accepted in this session; saving…",
			Equipped = "Weapon equipped in this session",
			AlreadyOwned = "You already own this weapon",
			AlreadyEquipped = "Already equipped",
			InsufficientCoins = "Not enough coins",
			OutOfRange = "Move into the yellow shop entrance",
			NotOwned = "You do not own this weapon",
			NotReady = "Player data is still loading",
			InvalidWeapon = "Invalid weapon",
			InvalidAction = "Invalid action",
		}
		ui.status(messages[status] or "Request could not be completed")
		if status == "OutOfRange" then close() end
	end)
	player:GetAttributeChangedSignal("WeaponSaveState"):Connect(function()
		if open and player:GetAttribute("WeaponSaveState") == "Saved" then
			ui.status("Weapon changes saved")
		end
	end)

	player.CharacterRemoving:Connect(close)
	player.CharacterAdded:Connect(close)
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(close)
	local lastCheck = 0
	RunService.Heartbeat:Connect(function()
		if os.clock() - lastCheck < 0.15 then return end
		lastCheck = os.clock()
		local zone = workspace:FindFirstChild("WeaponShopZone")
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local alive = humanoid and humanoid.Health > 0
		local inside = zone and zone.Parent == workspace and root and ShopZoneGeometry.contains(zone, root.Position)
		if open and (not alive or not inside or not ShowroomCamera.findAnchor(WeaponConfig.Order[selected])) then close() end
		if alive and root and zone and not inside then armed = true end
		if alive and inside and armed and player:GetAttribute("OwnedWeapons") then enter() end
	end)
end

return ShopZoneController
