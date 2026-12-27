local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HatConfig = require(ReplicatedStorage.Shared.HatConfig)

local HatUI = {}
local COLORS = { Common = Color3.fromRGB(79, 163, 235), Rare = Color3.fromRGB(178, 111, 241) }
local ORDER = {}
for id in HatConfig do table.insert(ORDER, id) end
table.sort(ORDER, function(left, right)
	return HatConfig[left].Name < HatConfig[right].Name
end)

local function round(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = instance
end

local function readJson(value, fallback)
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, value or "")
	return if ok and type(decoded) == "table" then decoded else fallback
end

function HatUI.start(player, gui)
	local equipRequest = ReplicatedStorage:WaitForChild("EquipHat")
	local panel = Instance.new("Frame")
	panel.Name = "HatInventory"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.52)
	panel.Size = UDim2.new(0.9, 0, 0.78, 0)
	panel.BackgroundColor3 = Color3.fromRGB(25, 31, 46)
	panel.Visible = false
	panel.Parent = gui
	round(panel, 16)
	local sizeLimit = Instance.new("UISizeConstraint")
	sizeLimit.MaxSize = Vector2.new(560, 560)
	sizeLimit.MinSize = Vector2.new(250, 300)
	sizeLimit.Parent = panel

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -70, 0, 44)
	title.Position = UDim2.fromOffset(18, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 22
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.new(1, 1, 1)
	title.Text = "Hats"
	title.Parent = panel
	local close = Instance.new("TextButton")
	close.Size = UDim2.fromOffset(38, 38)
	close.Position = UDim2.new(1, -48, 0, 5)
	close.BackgroundColor3 = Color3.fromRGB(55, 64, 84)
	close.Text = "×"
	close.TextSize = 24
	close.TextColor3 = Color3.new(1, 1, 1)
	close.Parent = panel
	round(close, 10)
	close.Activated:Connect(function() panel.Visible = false end)

	local bonus = Instance.new("TextLabel")
	bonus.Size = UDim2.new(1, -30, 0, 24)
	bonus.Position = UDim2.fromOffset(15, 42)
	bonus.BackgroundTransparency = 1
	bonus.TextColor3 = Color3.fromRGB(213, 223, 244)
	bonus.TextSize = 15
	bonus.TextXAlignment = Enum.TextXAlignment.Left
	bonus.Parent = panel

	local selectedSlot
	local selectedHat
	local refresh
	local slots = {}
	for index = 1, 3 do
		local button = Instance.new("TextButton")
		button.Name = "Slot" .. index
		button.Size = UDim2.new(1 / 3, -12, 0, 64)
		button.Position = UDim2.new((index - 1) / 3, 8, 0, 70)
		button.BackgroundColor3 = Color3.fromRGB(49, 60, 83)
		button.Font = Enum.Font.GothamMedium
		button.TextSize = 13
		button.TextWrapped = true
		button.TextColor3 = Color3.new(1, 1, 1)
		button.Parent = panel
		round(button, 9)
		slots[index] = button
		button.Activated:Connect(function()
			selectedSlot = index
			selectedHat = nil
			refresh()
		end)
	end

	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, -28, 1, -215)
	list.Position = UDim2.fromOffset(14, 142)
	list.BackgroundTransparency = 1
	list.ScrollBarThickness = 5
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.fromOffset(0, 0)
	list.Parent = panel
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.Parent = list
	local empty = Instance.new("TextLabel")
	empty.Size = UDim2.new(1, 0, 0, 56)
	empty.BackgroundTransparency = 1
	empty.TextColor3 = Color3.fromRGB(186, 197, 218)
	empty.TextSize = 16
	empty.TextWrapped = true
	empty.Text = "No hats yet. Break crates to find one."
	empty.Parent = list

	local cards = {}
	for _, id in ORDER do
		local definition = HatConfig[id]
		local card = Instance.new("TextButton")
		card.Name = id
		card.Size = UDim2.new(1, -8, 0, 74)
		card.BackgroundColor3 = Color3.fromRGB(42, 50, 70)
		card.Text = ""
		card.Parent = list
		round(card, 12)
		local stroke = Instance.new("UIStroke")
		stroke.Color = COLORS[definition.Rarity]
		stroke.Thickness = 2
		stroke.Parent = card
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -24, 1, -10)
		label.Position = UDim2.fromOffset(12, 5)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 15
		label.TextWrapped = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Parent = card
		cards[id] = { card = card, label = label, stroke = stroke }
		card.Activated:Connect(function()
			selectedHat = id
			refresh()
		end)
	end

	local action = Instance.new("TextButton")
	action.Size = UDim2.new(1, -28, 0, 46)
	action.Position = UDim2.new(0, 14, 1, -58)
	action.BackgroundColor3 = Color3.fromRGB(79, 163, 235)
	action.Font = Enum.Font.GothamBold
	action.TextSize = 16
	action.TextColor3 = Color3.new(1, 1, 1)
	action.Parent = panel
	round(action, 10)

	local inventory = {}
	local equipped = { "", "", "" }
	local targetSlot
	refresh = function()
		inventory = readJson(player:GetAttribute("HatInventory"), {})
		equipped = readJson(player:GetAttribute("EquippedHats"), { "", "", "" })
		local totalBonus = 0
		local used = {}
		for index = 1, 3 do
			local id = equipped[index] or ""
			local definition = HatConfig[id]
			if definition then
				used[id] = (used[id] or 0) + 1
				totalBonus += definition.DamageBonus
			end
			slots[index].Text = ("Slot %d\n%s"):format(index, definition and definition.Name or "Empty")
			slots[index].BackgroundColor3 = if selectedSlot == index
				then Color3.fromRGB(83, 123, 180) else Color3.fromRGB(49, 60, 83)
		end
		bonus.Text = ("Equipped bonus  +%d damage"):format(totalBonus)
		local ownedAny = false
		for _, id in ORDER do
			local count = inventory[id] or 0
			local card = cards[id]
			card.card.Visible = count > 0
			if count > 0 then
				ownedAny = true
				local definition = HatConfig[id]
				card.label.Text = ("%s  •  %s  •  +%d damage\nOwned %d  •  Equipped %d  •  Available %d")
					:format(definition.Name, definition.Rarity, definition.DamageBonus,
						count, used[id] or 0, count - (used[id] or 0))
				card.stroke.Transparency = if selectedHat == id then 0 else 0.65
			end
		end
		empty.Visible = not ownedAny
		if selectedHat and (inventory[selectedHat] or 0) < 1 then selectedHat = nil end
		targetSlot = selectedSlot
		if selectedHat and not targetSlot then
			for index = 1, 3 do
				if equipped[index] == "" then targetSlot = index break end
			end
		end
		if selectedHat then
			if not targetSlot then
				action.Text = "All slots full — select a slot to replace"
			elseif (inventory[selectedHat] or 0) <= (used[selectedHat] or 0)
				and equipped[targetSlot] ~= selectedHat then
				action.Text = "No available copies"
			else
				action.Text = ("Equip in slot %d"):format(targetSlot)
			end
		elseif selectedSlot and equipped[selectedSlot] ~= "" then
			action.Text = ("Unequip slot %d"):format(selectedSlot)
		else
			action.Text = "Select a hat or occupied slot"
		end
	end
	action.Activated:Connect(function()
		if selectedHat and targetSlot then
			equipRequest:FireServer(targetSlot, selectedHat)
		elseif not selectedHat and selectedSlot and equipped[selectedSlot] ~= "" then
			equipRequest:FireServer(selectedSlot, "")
		end
	end)
	player:GetAttributeChangedSignal("HatInventory"):Connect(refresh)
	player:GetAttributeChangedSignal("EquippedHats"):Connect(refresh)
	refresh()
	return function() panel.Visible = not panel.Visible end
end

return HatUI
