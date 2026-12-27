local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Weapons = require(ReplicatedStorage.Shared.WeaponConfig)
local Service = require(script.Crates.CrateService)
local Spawner = require(script.Crates.CrateSpawner)
local PlayerData = require(script.Data.PlayerDataService)
local HatVisuals = require(script.Hats.HatVisualService)
local PlayerStats = require(script.Progression.PlayerStatsService)
local ShopWorld = require(script.Weapons.ShopWorld)
local WeaponService = require(script.Weapons.WeaponService)

local folder = Instance.new("Folder")
folder.Name = "MilestoneCrates"
folder.Parent = workspace
local equipHat = Instance.new("RemoteEvent")
equipHat.Name = "EquipHat"
equipHat.Parent = ReplicatedStorage
local hatReward = Instance.new("RemoteEvent")
hatReward.Name = "HatReward"
hatReward.Parent = ReplicatedStorage
local attack = Instance.new("RemoteEvent")
attack.Name = "CrateAttack"
attack.Parent = ReplicatedStorage
local weaponAction = Instance.new("RemoteEvent")
weaponAction.Name = "WeaponAction"
weaponAction.Parent = ReplicatedStorage
local weaponResult = Instance.new("RemoteEvent")
weaponResult.Name = "WeaponActionResult"
weaponResult.Parent = ReplicatedStorage
local joined = {}
local shopZone = ShopWorld.create()
WeaponService.start(shopZone, weaponAction, weaponResult)

local function addPlayer(player)
	if joined[player] then return end
	joined[player] = true
	HatVisuals.start(player)
	task.spawn(function()
		if PlayerData.load(player) then
			if player.Parent then
				local id = PlayerData.getEquippedWeaponId(player)
				player:SetAttribute("BaseDamage", Weapons.ById[id].Damage)
				WeaponService.startPlayer(player)
				PlayerStats.start(player)
			end
		elseif player.Parent then
			player:Kick("Could not load your player data. Please rejoin.")
		end
	end)
end

Players.PlayerAdded:Connect(addPlayer)
Players.PlayerRemoving:Connect(function(player)
	PlayerData.save(player, true)
	joined[player] = nil
	WeaponService.removePlayer(player)
	Service.removePlayer(player)
end)
for _, player in Players:GetPlayers() do addPlayer(player) end

attack.OnServerEvent:Connect(function(player, target)
	if not PlayerData.isReady(player) then return end
	if WeaponService.isInShop(player) then return end
	local tool, stats = WeaponService.getCombatWeapon(player)
	if not tool or not stats then return end
	Service.attack(player, target, tool, stats, function(recipient, amount, hatId)
		if PlayerData.award(recipient, amount, hatId) and hatId then
			hatReward:FireClient(recipient, hatId)
		end
	end, PlayerData.getEquippedHats)
end)
equipHat.OnServerEvent:Connect(PlayerData.equipHat)
Spawner.start(folder, Service.register)

PlayerData.start()
game:BindToClose(function()
	PlayerData.saveAllOnClose()
end)
