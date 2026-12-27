local HttpService = game:GetService("HttpService")
local HatService = require(script.Parent.Parent.Hats.HatService)
local RankDisplay = require(script.Parent.RankDisplayService)
local PlayerStatsService = {}

local function currentDamage(player)
	local baseDamage = player:GetAttribute("BaseDamage")
	assert(type(baseDamage) == "number", "Weapon damage must be initialized before leaderstats")
	local ok, slots = pcall(HttpService.JSONDecode, HttpService, player:GetAttribute("EquippedHats") or "")
	return HatService.damage(baseDamage, if ok and type(slots) == "table" then slots else nil)
end

function PlayerStatsService.start(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local damage = Instance.new("IntValue")
	damage.Name = "Damage"
	damage.Parent = stats
	local bonus = Instance.new("IntValue")
	bonus.Name = "Lvl Bonus"
	bonus.Value = 0
	bonus.Parent = stats
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Parent = stats
	local boxes = Instance.new("IntValue")
	boxes.Name = "Boxes"
	boxes.Parent = stats

	local function refresh()
		damage.Value = currentDamage(player)
		coins.Value = player:GetAttribute("Coins") or 0
		boxes.Value = player:GetAttribute("BoxesOpened") or 0
	end
	player:GetAttributeChangedSignal("Coins"):Connect(refresh)
	player:GetAttributeChangedSignal("BoxesOpened"):Connect(refresh)
	player:GetAttributeChangedSignal("EquippedHats"):Connect(refresh)
	player:GetAttributeChangedSignal("BaseDamage"):Connect(refresh)
	refresh()
	stats.Parent = player
	RankDisplay.start(player)
end

return PlayerStatsService
