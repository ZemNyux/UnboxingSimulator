local TweenService = game:GetService("TweenService")

local CrateHealthUI = {}

local function createIndicator(player, name, color)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = name
	billboard.Size = UDim2.fromOffset(144, 38)
	billboard.MaxDistance = 65
	billboard.Enabled = false
	billboard.Parent = player:WaitForChild("PlayerGui")

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(25, 31, 46)
	frame.BackgroundTransparency = 0.12
	frame.Parent = billboard
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 7)
	corner.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -10, 0, 20)
	label.Position = UDim2.fromOffset(5, 2)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 12
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Parent = frame

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -10, 0, 7)
	track.Position = UDim2.new(0, 5, 1, -11)
	track.BackgroundColor3 = Color3.fromRGB(66, 76, 94)
	track.Parent = frame
	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = color
	fill.Parent = track
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = fill

	local current
	local healthConnection
	local destroyConnection
	local tween
	local function clear()
		if healthConnection then healthConnection:Disconnect() healthConnection = nil end
		if destroyConnection then destroyConnection:Disconnect() destroyConnection = nil end
		if tween then tween:Cancel() tween = nil end
		current = nil
		billboard.Adornee = nil
		billboard.Enabled = false
	end
	local function refresh(smooth)
		if not current then return end
		local health = current:GetAttribute("Health") or 0
		local maximum = current:GetAttribute("MaxHealth") or 1
		local fraction = math.clamp(health / math.max(maximum, 1), 0, 1)
		label.Text = ("%s  %d/%d"):format(current.Name, health, maximum)
		if tween then tween:Cancel() tween = nil end
		if smooth then
			tween = TweenService:Create(fill, TweenInfo.new(0.18), { Size = UDim2.fromScale(fraction, 1) })
			tween:Play()
		else
			fill.Size = UDim2.fromScale(fraction, 1)
		end
	end
	local function show(crate)
		if crate == current then return end
		clear()
		if not crate or not crate:IsA("BasePart") or not crate.Parent then return end
		current = crate
		billboard.Adornee = crate
		billboard.StudsOffset = Vector3.new(0, crate.Size.Y / 2 + 0.8, 0)
		billboard.Enabled = true
		healthConnection = crate:GetAttributeChangedSignal("Health"):Connect(function() refresh(true) end)
		destroyConnection = crate.Destroying:Connect(clear)
		refresh(false)
	end
	return show
end

function CrateHealthUI.start(player)
	local showTarget = createIndicator(player, "TargetHealth", Color3.fromRGB(91, 204, 128))
	local showHover = createIndicator(player, "HoverHealth", Color3.fromRGB(197, 211, 231))
	local target
	local hovered
	local function update()
		showTarget(target)
		showHover(if hovered ~= target then hovered else nil)
	end
	return function(crate)
		target = crate
		update()
	end, function(crate)
		hovered = crate
		update()
	end
end

return CrateHealthUI
