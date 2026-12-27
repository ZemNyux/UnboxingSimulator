local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Weapons = require(script.Crates.WeaponConfig)
local Service = require(script.Crates.CrateService)
local Spawner = require(script.Crates.CrateSpawner)
local PlayerData = require(script.Data.PlayerDataService)
local HatVisuals = require(script.Hats.HatVisualService)
local PlayerStats = require(script.Progression.PlayerStatsService)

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
local weapons = {}
local joined = {}

local function equipStarter(player, character)
	local backpack = player:WaitForChild("Backpack")
	if player.Character ~= character then return end
	local tool = Instance.new("Tool")
	tool.Name = Weapons.StarterHammer.Name
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.35, 3, 0.35)
	handle.Color = Color3.fromRGB(120, 75, 40)
	handle.Material = Enum.Material.Wood
	handle.CanCollide = false
	handle.CanTouch = false
	handle.CanQuery = false
	handle.Massless = true
	handle.Parent = tool
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1.8, 0.7, 0.7)
	head.Color = Color3.fromRGB(85, 85, 90)
	head.Material = Enum.Material.Metal
	head.CanCollide = false
	head.CanTouch = false
	head.CanQuery = false
	head.Massless = true
	head.CFrame = handle.CFrame * CFrame.new(0, 1.2, 0)
	head.Parent = tool
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = handle
	weld.Part1 = head
	weld.Parent = head
	tool.CanBeDropped = false
	tool:SetAttribute("CrateWeapon", true)
	tool:SetAttribute("AttackInterval", Weapons.StarterHammer.AttackInterval)
	tool:SetAttribute("AttackReach", Weapons.StarterHammer.Reach)
	weapons[player] = tool
	tool.Parent = backpack
end

local function addPlayer(player)
	if joined[player] then return end
	joined[player] = true
	player:SetAttribute("BaseDamage", Weapons.StarterHammer.Damage)
	HatVisuals.start(player)
	task.spawn(function()
		if PlayerData.load(player) then
			if player.Parent then PlayerStats.start(player) end
		elseif player.Parent then
			player:Kick("Could not load your player data. Please rejoin.")
		end
	end)
	player.CharacterAdded:Connect(function(character)
		equipStarter(player, character)
	end)
	if player.Character then
		task.spawn(equipStarter, player, player.Character)
	end
end

Players.PlayerAdded:Connect(addPlayer)
Players.PlayerRemoving:Connect(function(player)
	PlayerData.save(player, true)
	joined[player] = nil
	weapons[player] = nil
	Service.removePlayer(player)
end)
for _, player in Players:GetPlayers() do addPlayer(player) end

attack.OnServerEvent:Connect(function(player, target)
	if not PlayerData.isReady(player) then return end
	Service.attack(player, target, weapons[player], Weapons.StarterHammer, function(recipient, amount, hatId)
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
