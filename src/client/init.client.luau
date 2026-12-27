local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local AutoCombat = require(script.Combat.AutoCombat)
local HatUI = require(script.Hats.HatUI)
local RewardNotification = require(script.Hats.RewardNotification)
local HudUI = require(script.UI.HudUI)
local CrateHealthUI = require(script.UI.CrateHealthUI)
local RankBoardUI = require(script.Progression.RankBoardUI)
local attack = ReplicatedStorage:WaitForChild("CrateAttack")
local crates = workspace:WaitForChild("MilestoneCrates")
local gui = Instance.new("ScreenGui")
gui.Name = "CrateHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local toggleInventory = HatUI.start(player, gui)
HudUI.start(player, gui, toggleInventory)
RewardNotification.start(gui)
RankBoardUI.start(player)

local setTargetHealth, setHoverHealth = CrateHealthUI.start(player)
AutoCombat.start(player, crates, attack, setTargetHealth, setHoverHealth)
