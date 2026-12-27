local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HatConfig = require(ReplicatedStorage.Shared.HatConfig)

local HatUI = {}

function HatUI.start(player, gui)
	local equipRequest = ReplicatedStorage:WaitForChild("EquipHat")
	local panel = Instance.new("Frame")
	panel.Name = "HatInventory"
	panel.Size = UDim2.fromOffset(290, 180)
	panel.Position = UDim2.new(1, -306, 0, 16)
	panel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	panel.Parent = gui

	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromOffset(290, 36)
	title.BackgroundTransparency = 1
	title.TextColor3 = Color3.new(1, 1, 1)
	title.TextSize = 18
	title.Text = "Hats"
	title.Parent = panel

	local buttons = {}
	for index, id in { "common_cap", "rare_crown" } do
		local button = Instance.new("TextButton")
		button.Name = id
		button.Size = UDim2.fromOffset(274, 58)
		button.Position = UDim2.fromOffset(8, 38 + (index - 1) * 66)
		button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
		button.TextColor3 = Color3.new(1, 1, 1)
		button.TextSize = 15
		button.TextWrapped = true
		button.Parent = panel
		button.Activated:Connect(function()
			local inventoryText = player:GetAttribute("HatInventory")
			if not inventoryText then return end
			local ok, inventory = pcall(HttpService.JSONDecode, HttpService, inventoryText)
			if not ok or (inventory[id] or 0) < 1 then return end
			equipRequest:FireServer(if player:GetAttribute("EquippedHat") == id then "" else id)
		end)
		buttons[id] = button
	end

	local function refresh()
		local ok, inventory = pcall(HttpService.JSONDecode, HttpService, player:GetAttribute("HatInventory") or "{}")
		if not ok or type(inventory) ~= "table" then inventory = {} end
		local equipped = player:GetAttribute("EquippedHat")
		for id, definition in HatConfig do
			local count = inventory[id] or 0
			buttons[id].Text = ("%s (%s)  x%d\n+%d damage  %s"):format(
				definition.Name, definition.Rarity, count, definition.DamageBonus,
				if equipped == id then "Equipped — click to remove" else if count > 0 then "Click to equip" else "Unowned"
			)
		end
	end
	player:GetAttributeChangedSignal("HatInventory"):Connect(refresh)
	player:GetAttributeChangedSignal("EquippedHat"):Connect(refresh)
	refresh()
end

return HatUI
