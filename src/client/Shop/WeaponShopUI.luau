local HttpService = game:GetService("HttpService")
local WeaponConfig = require(game:GetService("ReplicatedStorage").Shared.WeaponConfig)
local WeaponShopUI = {}

local function round(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function text(parent, name, size, position, fontSize, color)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.TextColor3 = color
	label.Font = Enum.Font.GothamBold
	label.TextSize = fontSize
	label.TextWrapped = true
	label.Parent = parent
	return label
end

local function button(parent, name, caption, size, position, anchor)
	local item = Instance.new("TextButton")
	item.Name = name
	item.Text = caption
	item.Size = size
	item.Position = position
	item.AnchorPoint = anchor
	item.Font = Enum.Font.GothamBold
	item.TextScaled = true
	item.TextColor3 = Color3.new(1, 1, 1)
	item.BackgroundColor3 = Color3.fromRGB(71, 131, 183)
	item.Parent = parent
	local limit = Instance.new("UITextSizeConstraint")
	limit.MinTextSize = 12
	limit.MaxTextSize = 20
	limit.Parent = item
	round(item, 12)
	return item
end

function WeaponShopUI.create(player, onPrevious, onNext, onAction, onClose)
	local gui = Instance.new("ScreenGui")
	gui.Name = "WeaponShowroomUI"
	gui.DisplayOrder = 10
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local title = text(gui, "WeaponName", UDim2.new(0.8, 0, 0, 54),
		UDim2.new(0.1, 0, 0.045, 0), 34, Color3.fromRGB(255, 231, 137))
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextStrokeTransparency = 0.25
	local titleLimit = Instance.new("UITextSizeConstraint")
	titleLimit.MinTextSize = 19
	titleLimit.MaxTextSize = 34
	titleLimit.Parent = title

	local stats = Instance.new("Frame")
	stats.Name = "SelectedWeaponStats"
	stats.AnchorPoint = Vector2.new(1, 0.5)
	stats.Position = UDim2.new(1, -8, 0.49, 0)
	stats.Size = UDim2.new(0.24, 0, 0, 106)
	stats.BackgroundTransparency = 1
	stats.Parent = gui
	local sizeLimit = Instance.new("UISizeConstraint")
	sizeLimit.MinSize = Vector2.new(70, 106)
	sizeLimit.MaxSize = Vector2.new(108, 106)
	sizeLimit.Parent = stats
	local function placeStats()
		local width = gui.AbsoluteSize.X
		stats.Position = if width >= 860 then UDim2.fromScale(0.73, 0.49)
			else UDim2.new(1, -8, 0.49, 0)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeStats)
	placeStats()

	local function stat(name, caption, y, color, iconText)
		local row = Instance.new("Frame")
		row.Name = name
		row.Size = UDim2.new(1, 0, 0, 40)
		row.Position = UDim2.fromOffset(0, y)
		row.BackgroundTransparency = 1
		row.Parent = stats
		local icon = text(row, "Icon", UDim2.fromOffset(32, 32), UDim2.fromOffset(0, 4), 23, color)
		icon.Text = iconText
		icon.BackgroundColor3 = Color3.fromRGB(37, 50, 62)
		icon.BackgroundTransparency = 0.12
		round(icon, 8)
		if iconText == "" then
			local face = Instance.new("Frame")
			face.Size = UDim2.fromOffset(18, 18)
			face.Position = UDim2.fromOffset(7, 7)
			face.BackgroundTransparency = 1
			face.Parent = icon
			round(face, 9)
			local rim = Instance.new("UIStroke")
			rim.Color = color
			rim.Thickness = 2
			rim.Parent = face
			for _, hand in { Vector2.new(2, 6), Vector2.new(5, 2) } do
				local line = Instance.new("Frame")
				line.Size = UDim2.fromOffset(hand.X, hand.Y)
				line.Position = UDim2.fromOffset(8, if hand.X == 2 then 3 else 8)
				line.BackgroundColor3 = color
				line.BorderSizePixel = 0
				line.Parent = face
			end
		end

		local value = text(row, "Value", UDim2.new(1, -36, 0, 23),
			UDim2.fromOffset(36, 0), 18, Color3.new(1, 1, 1))
		value.TextScaled = true
		value.TextStrokeTransparency = 0.2
		local limit = Instance.new("UITextSizeConstraint")
		limit.MinTextSize = 10
		limit.MaxTextSize = 19
		limit.Parent = value
		local label = text(row, "Caption", UDim2.new(1, -36, 0, 17),
			UDim2.fromOffset(36, 23), 11, Color3.new(1, 1, 1))
		label.Text = caption
		label.TextStrokeTransparency = 0.18
		return value
	end

	local damage = stat("Damage", "Damage", 0, Color3.fromRGB(255, 208, 112), "⚔")
	local interval = stat("AttackInterval", "Interval", 42, Color3.fromRGB(152, 230, 255), "")
	local price = text(stats, "Price", UDim2.new(1, 0, 0, 20),
		UDim2.fromOffset(0, 86), 12, Color3.fromRGB(255, 231, 137))
	price.TextStrokeTransparency = 0.2

	local controls = Instance.new("Frame")
	controls.Name = "Controls"
	controls.AnchorPoint = Vector2.new(0.5, 1)
	controls.Position = UDim2.new(0.5, 0, 1, -8)
	controls.Size = UDim2.new(1, -20, 0, 88)
	controls.BackgroundTransparency = 1
	controls.Parent = gui
	local controlsLimit = Instance.new("UISizeConstraint")
	controlsLimit.MaxSize = Vector2.new(392, 88)
	controlsLimit.Parent = controls

	local status = text(gui, "Status", UDim2.new(0.9, 0, 0, 30),
		UDim2.new(0.05, 0, 1, -126), 14, Color3.fromRGB(255, 240, 181))
	status.TextStrokeTransparency = 0.25
	local previous = button(controls, "Previous", "‹", UDim2.fromOffset(44, 44),
		UDim2.fromOffset(0, 0), Vector2.zero)
	local action = button(controls, "Action", "", UDim2.new(1, -104, 0, 44),
		UDim2.fromScale(0.5, 0), Vector2.new(0.5, 0))
	local nextButton = button(controls, "Next", "›", UDim2.fromOffset(44, 44),
		UDim2.fromScale(1, 0), Vector2.new(1, 0))
	for _, arrow in { previous, nextButton } do
		arrow:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = 32
	end
	local close = button(controls, "Close", "Close", UDim2.fromOffset(82, 32),
		UDim2.fromScale(0.5, 1), Vector2.new(0.5, 1))
	close.BackgroundColor3 = Color3.fromRGB(54, 66, 77)
	previous.Activated:Connect(onPrevious)
	nextButton.Activated:Connect(onNext)
	close.Activated:Connect(onClose)

	local selectedIndex = 1
	local processing = false
	local statusText = ""
	local actionName
	local function refresh()
		local id = WeaponConfig.Order[selectedIndex]
		local definition = WeaponConfig.ById[id]
		local coins = player:GetAttribute("Coins") or 0
		local ok, owned = pcall(HttpService.JSONDecode, HttpService, player:GetAttribute("OwnedWeapons") or "")
		if not ok or type(owned) ~= "table" then owned = {} end
		title.Text = definition.Name
		damage.Text = ("%d"):format(definition.Damage)
		interval.Text = ("%.2fs"):format(definition.AttackInterval)
		price.Text = if definition.Price == 0 then "Free" else ("%d coins"):format(definition.Price)
		if statusText ~= "" then
			status.Text = statusText
		elseif player:GetAttribute("WeaponSaveState") == "Pending" then
			status.Text = "Weapon change active; save pending"
		else
			status.Text = ""
		end
		status.Visible = status.Text ~= ""
		if player:GetAttribute("EquippedWeaponId") == id then
			actionName = nil
			action.Text = "EQUIPPED"
		elseif owned[id] then
			actionName = "Equip"
			action.Text = "EQUIP"
		elseif coins < definition.Price then
			actionName = nil
			action.Text = ("Need %d coins"):format(definition.Price - coins)
		else
			actionName = "Buy"
			action.Text = ("BUY  •  %d coins"):format(definition.Price)
		end
		if processing then action.Text = "PROCESSING…" end
		action.BackgroundColor3 = if actionName and not processing
			then Color3.fromRGB(77, 153, 101) else Color3.fromRGB(111, 117, 119)
	end
	action.Activated:Connect(function()
		if actionName and not processing then onAction(actionName, WeaponConfig.Order[selectedIndex]) end
	end)
	for _, attribute in { "Coins", "OwnedWeapons", "EquippedWeaponId", "WeaponSaveState" } do
		player:GetAttributeChangedSignal(attribute):Connect(refresh)
	end
	refresh()
	return {
		show = function(visible) gui.Enabled = visible end,
		select = function(index)
			selectedIndex = index
			statusText = ""
			refresh()
		end,
		status = function(message)
			statusText = message
			refresh()
		end,
		processing = function(value)
			processing = value
			refresh()
		end,
	}
end

return WeaponShopUI
