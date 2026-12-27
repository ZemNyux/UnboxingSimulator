local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local AutoCombat = require(script.Combat.AutoCombat)
local HatUI = require(script.Hats.HatUI)
local attack = ReplicatedStorage:WaitForChild("CrateAttack")
local crates = workspace:WaitForChild("MilestoneCrates")
local gui = Instance.new("ScreenGui")
gui.Name = "CrateHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local balance = Instance.new("TextLabel")
balance.Size = UDim2.fromOffset(380, 60)
balance.Position = UDim2.fromOffset(16, 16)
balance.TextSize = 18
balance.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
balance.TextColor3 = Color3.new(1, 1, 1)
balance.Parent = gui
local function refreshCoins()
	balance.Text = "Coins: " .. tostring(player:GetAttribute("Coins") or "Loading") .. "\nEquip Starter Hammer, then select a crate"
end
refreshCoins()
player:GetAttributeChangedSignal("Coins"):Connect(refreshCoins)

local function showHealth(crate)
	if not crate:IsA("BasePart") then return end
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(160, 40)
	billboard.StudsOffset = Vector3.new(0, crate.Size.Y / 2 + 1, 0)
	billboard.Adornee = crate
	billboard.Parent = crate
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 0.3
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextSize = 16
	label.Parent = billboard
	local function refresh()
		label.Text = crate.Name .. "\n" .. tostring(crate:GetAttribute("Health")) .. " / " .. tostring(crate:GetAttribute("MaxHealth"))
	end
	refresh()
	crate:GetAttributeChangedSignal("Health"):Connect(refresh)
end
crates.ChildAdded:Connect(showHealth)
for _, crate in crates:GetChildren() do showHealth(crate) end


HatUI.start(player, gui)
AutoCombat.start(player, crates, attack, function() end)
