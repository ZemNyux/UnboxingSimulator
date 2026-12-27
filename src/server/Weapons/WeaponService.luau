local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ShopZoneGeometry = require(ReplicatedStorage.Shared.ShopZoneGeometry)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local PlayerData = require(script.Parent.Parent.Data.PlayerDataService)
local WeaponFactory = require(script.Parent.WeaponFactory)
local WeaponService = {}

local issuedTools = {}
local generations = {}
local zone
local resultEvent

local function replaceTool(player, character)
	generations[player] = (generations[player] or 0) + 1
	local generation = generations[player]
	local old = issuedTools[player]
	issuedTools[player] = nil
	if old then
		old.Grip = CFrame.new()
		old:Destroy()
	end
	local humanoid = character:WaitForChild("Humanoid", 10)
	local backpack = player:WaitForChild("Backpack", 10)
	if not humanoid or not backpack or humanoid.Health <= 0 or player.Character ~= character
		or generations[player] ~= generation or not PlayerData.isReady(player) then return end
	local id = PlayerData.getEquippedWeaponId(player)
	if not WeaponConfig.ById[id] then return end
	local tool = WeaponFactory.createTool(id)
	issuedTools[player] = tool
	tool.Parent = backpack
	humanoid:EquipTool(tool)
	player:SetAttribute("BaseDamage", WeaponConfig.ById[id].Damage)
end

local function inShop(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return zone and zone.Parent == workspace and humanoid and humanoid.Health > 0 and root
		and ShopZoneGeometry.contains(zone, root.Position)
end

function WeaponService.getCombatWeapon(player)
	local id = PlayerData.getEquippedWeaponId(player)
	local tool = issuedTools[player]
	if not id or not tool or tool:GetAttribute("WeaponId") ~= id then return nil, nil end
	return tool, WeaponConfig.ById[id]
end

function WeaponService.isInShop(player)
	return inShop(player) == true
end

function WeaponService.startPlayer(player)
	local function onCharacter(character)
		task.spawn(replaceTool, player, character)
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then onCharacter(player.Character) end
end

function WeaponService.removePlayer(player)
	generations[player] = (generations[player] or 0) + 1
	issuedTools[player] = nil
	generations[player] = nil
end

function WeaponService.start(shopZone, request, result)
	zone = shopZone
	resultEvent = result
	request.OnServerEvent:Connect(function(player, action, id)
		if type(action) ~= "string" or type(id) ~= "string" or not WeaponConfig.ById[id] then
			resultEvent:FireClient(player, "InvalidWeapon", id)
			return
		end
		if not PlayerData.isReady(player) then
			resultEvent:FireClient(player, "NotReady", id)
			return
		end
		if not inShop(player) then
			resultEvent:FireClient(player, "OutOfRange", id)
			return
		end
		if action == "Buy" then
			local status, revision = PlayerData.purchaseWeapon(player, id)
			if status == "Accepted" then
				local character = player.Character
				if character then task.spawn(replaceTool, player, character) end
				resultEvent:FireClient(player, "Accepted", id)
				-- The purchase is usable in this session now; only a successful save confirms persistence.
				task.spawn(function()
					PlayerData.save(player, false)
					if player.Parent then
						resultEvent:FireClient(player,
							if PlayerData.isSavedAtLeast(player, revision) then "Saved" else "SavePending", id)
					end
				end)
			else
				resultEvent:FireClient(player, status, id)
			end
		elseif action == "Equip" then
			local status = PlayerData.equipWeapon(player, id)
			if status == "Equipped" then
				local character = player.Character
				if character then task.spawn(replaceTool, player, character) end
			end
			resultEvent:FireClient(player, status, id)
		else
			resultEvent:FireClient(player, "InvalidAction", id)
		end
	end)
end

return WeaponService
