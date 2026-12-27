local HttpService = game:GetService("HttpService")
local HatConfig = require(game:GetService("ReplicatedStorage").Shared.HatConfig)
local HudUI = {}

local function makeLabel(parent, name, position)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = UDim2.new(0.5, -12, 1, 0)
	label.Position = position
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 18
	label.TextScaled = true
	local textLimit = Instance.new("UITextSizeConstraint")
	textLimit.MinTextSize = 12
	textLimit.MaxTextSize = 18
	textLimit.Parent = label
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

function HudUI.start(player, gui, toggleInventory)
	local bar = Instance.new("Frame")
	bar.Name = "StatsBar"
	bar.Size = UDim2.new(0.94, 0, 0, 62)
	bar.Position = UDim2.new(0.03, 0, 0, 16)
	bar.BackgroundColor3 = Color3.fromRGB(25, 31, 46)
	bar.Parent = gui
	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(620, 62)
	constraint.Parent = bar
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = bar

	local coins = makeLabel(bar, "Coins", UDim2.fromOffset(12, 0))
	coins.Size = UDim2.new(0.4, -12, 1, 0)
	local damage = makeLabel(bar, "Damage", UDim2.new(0.43, 0, 0, 0))
	damage.Size = UDim2.new(0.29, 0, 1, 0)
	local inventory = Instance.new("TextButton")
	inventory.Name = "InventoryButton"
	inventory.Size = UDim2.new(0.25, -8, 0, 42)
	inventory.Position = UDim2.new(0.75, 0, 0, 10)
	inventory.BackgroundColor3 = Color3.fromRGB(68, 141, 218)
	inventory.Font = Enum.Font.GothamBold
	inventory.TextSize = 16
	inventory.TextColor3 = Color3.new(1, 1, 1)
	inventory.Text = "Hats"
	inventory.Parent = bar
	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 9)
	buttonCorner.Parent = inventory
	inventory.Activated:Connect(toggleInventory)

	local function updateCoins()
		coins.Text = "Coins  " .. tostring(player:GetAttribute("Coins") or "…")
	end
	local function updateDamage()
		local ok, slots = pcall(HttpService.JSONDecode, HttpService, player:GetAttribute("EquippedHats") or "")
		local total = player:GetAttribute("BaseDamage")
		if type(total) ~= "number" then damage.Text = "Damage  …" return end
		if ok and type(slots) == "table" then
			for _, id in slots do
				if HatConfig[id] then total += HatConfig[id].DamageBonus end
			end
		end
		damage.Text = "Damage  " .. tostring(total)
	end
	player:GetAttributeChangedSignal("Coins"):Connect(updateCoins)
	player:GetAttributeChangedSignal("EquippedHats"):Connect(updateDamage)
	player:GetAttributeChangedSignal("BaseDamage"):Connect(updateDamage)
	updateCoins()
	updateDamage()
end

return HudUI
