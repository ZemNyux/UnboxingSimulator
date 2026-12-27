local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local HatConfig = require(game:GetService("ReplicatedStorage").Shared.HatConfig)
local WeaponConfig = require(game:GetService("ReplicatedStorage").Shared.WeaponConfig)
local PlayerDataService = {}
local STORE_NAME = RunService:IsStudio() and "UnboxingPlayerData_v1_Studio" or "UnboxingPlayerData_v1"
local store = DataStoreService:GetDataStore(STORE_NAME)
local sessionId = HttpService:GenerateGUID(false)
local sessions = {}
local SAVE_INTERVAL = 60
local LOCK_SECONDS = 180
local RETRIES = 3

local function request(operation)
	local lastError
	for attempt = 1, RETRIES do
		local ok, result = pcall(operation)
		if ok then return true, result end
		lastError = tostring(result)
		warn(("Player data request failed (%d/%d): %s"):format(attempt, RETRIES, tostring(result)))
		if attempt < RETRIES then task.wait(2 ^ attempt) end
	end
	return false, lastError
end

local function key(player)
	return "Player_" .. player.UserId
end

function PlayerDataService.load(player)
	local acquired = false
	local loadedCoins
	local loadedBoxes
	local previousHats
	local previousSlots
	local loadedWeapons
	local loadedWeaponId
	local failureCategory
	local failureDetail
	local recoveredStaleLock = false
	local ok, requestError = request(function()
		return store:UpdateAsync(key(player), function(previous)
			acquired = false
			failureCategory = nil
			failureDetail = nil
			recoveredStaleLock = false
			if previous ~= nil and (type(previous) ~= "table" or previous.version ~= 1
				or type(previous.coins) ~= "number" or previous.coins < 0) then
				failureCategory = "InvalidStoredData"
				failureDetail = "Unsupported version or invalid coins field"
				return nil
			end
			if previous and previous.boxesOpened ~= nil
				and (type(previous.boxesOpened) ~= "number" or previous.boxesOpened < 0
					or previous.boxesOpened % 1 ~= 0) then
				failureCategory = "InvalidStoredData"
				failureDetail = "Invalid boxesOpened field"
				return nil
			end
			if previous and previous.ownedWeapons ~= nil then
				if type(previous.ownedWeapons) ~= "table" then
					failureCategory = "InvalidStoredData"
					failureDetail = "Invalid ownedWeapons field"
					return nil
				end
				for id, owned in previous.ownedWeapons do
					if not WeaponConfig.ById[id] or owned ~= true then
						failureCategory = "InvalidStoredData"
						failureDetail = "Invalid weapon ownership entry"
						return nil
					end
				end
			end
			if previous and previous.equippedWeaponId ~= nil
				and (not WeaponConfig.ById[previous.equippedWeaponId]
					or (previous.equippedWeaponId ~= "starter_hammer"
						and not (previous.ownedWeapons and previous.ownedWeapons[previous.equippedWeaponId]))) then
				failureCategory = "InvalidStoredData"
				failureDetail = "Invalid equipped weapon"
				return nil
			end
			if previous and previous.hats ~= nil and type(previous.hats) ~= "table" then
				failureCategory = "InvalidStoredData"
				failureDetail = "Invalid hats field"
				return nil
			end
			if previous and previous.hats then
				for id, quantity in previous.hats do
					if not HatConfig[id] or type(quantity) ~= "number" or quantity < 0 or quantity % 1 ~= 0 then
						failureCategory = "InvalidStoredData"
						failureDetail = "Invalid hat quantity or identifier"
						return nil
					end
				end
			end
			if previous and previous.equippedHats ~= nil then
				local slots = previous.equippedHats
				if type(slots) ~= "table" or #slots ~= 3 then
					failureCategory = "InvalidStoredData"
					failureDetail = "Invalid equipped hat slots"
					return nil
				end
				local used = {}
				for index = 1, 3 do
					local id = slots[index]
					if type(id) ~= "string" or (id ~= "" and not HatConfig[id]) then
						failureCategory = "InvalidStoredData"
						failureDetail = "Invalid equipped hat identifier"
						return nil
					end
					if id ~= "" then used[id] = (used[id] or 0) + 1 end
				end
				for id, count in used do
					if count > ((previous.hats or {})[id] or 0) then
						failureCategory = "InvalidStoredData"
						failureDetail = "Equipped hats exceed owned copies"
						return nil
					end
				end
			elseif previous and previous.equippedHat ~= nil
				and (not HatConfig[previous.equippedHat] or not previous.hats
					or (previous.hats[previous.equippedHat] or 0) < 1) then
				failureCategory = "InvalidStoredData"
				failureDetail = "Invalid legacy equipped hat"
				return nil
			end
			if previous and previous.lock ~= nil
				and (type(previous.lock) ~= "table" or type(previous.lock.id) ~= "string"
					or type(previous.lock.expiresAt) ~= "number") then
				failureCategory = "InvalidStoredData"
				failureDetail = "Invalid session lock field"
				return nil
			end
			if previous and previous.lock and previous.lock.id ~= sessionId
				and previous.lock.expiresAt > os.time() then
				failureCategory = "SessionLockConflict"
				failureDetail = "Another server holds an active session lock"
				return nil
			end
			if previous and previous.lock and previous.lock.id ~= sessionId then
				recoveredStaleLock = true
			end
			loadedCoins = previous and previous.coins or 0
			loadedBoxes = previous and previous.boxesOpened or 0
			previousHats = previous and previous.hats and table.clone(previous.hats) or {}
			previousSlots = previous and previous.equippedHats and table.clone(previous.equippedHats)
				or { previous and previous.equippedHat or "", "", "" }
			loadedWeapons = previous and previous.ownedWeapons and table.clone(previous.ownedWeapons) or {}
			loadedWeapons.starter_hammer = true
			loadedWeaponId = previous and previous.equippedWeaponId or "starter_hammer"
			acquired = true
			local data = previous and table.clone(previous) or { version = 1, coins = 0 }
			data.lock = { id = sessionId, expiresAt = os.time() + LOCK_SECONDS }
			return data
		end)
	end)
	if not ok or not acquired or not player.Parent then
		local category = if not ok then "DataStoreRequest" elseif not player.Parent then "PlayerLeftDuringLoad"
			else failureCategory or "LoadNotAcquired"
		local detail = if not ok then requestError or "Unknown DataStore error"
			else failureDetail or "UpdateAsync completed without acquiring a session"
		warn(("[PlayerData] Load failed category=%s message=%s"):format(category, detail))
		if acquired and not player.Parent then
			-- PlayerRemoving will release this lock after the load completes.
			sessions[player] = { coins = loadedCoins, boxesOpened = loadedBoxes, hats = previousHats or {}, slots = previousSlots,
				ownedWeapons = loadedWeapons, weaponId = loadedWeaponId, revision = 0, saved = 0, weaponRevision = 0 }
			PlayerDataService.save(player, true)
			sessions[player] = nil
		end
		return false
	end
	sessions[player] = { coins = loadedCoins, boxesOpened = loadedBoxes, hats = previousHats or {}, slots = previousSlots,
		ownedWeapons = loadedWeapons, weaponId = loadedWeaponId, revision = 0, saved = 0, weaponRevision = 0 }
	if recoveredStaleLock then print("[PlayerData] Stale lock recovered") end
	print("[PlayerData] Lock acquired")
	player:SetAttribute("Coins", loadedCoins)
	player:SetAttribute("BoxesOpened", loadedBoxes)
	player:SetAttribute("HatInventory", HttpService:JSONEncode(previousHats or {}))
	player:SetAttribute("EquippedHats", HttpService:JSONEncode(previousSlots))
	player:SetAttribute("OwnedWeapons", HttpService:JSONEncode(loadedWeapons))
	player:SetAttribute("EquippedWeaponId", loadedWeaponId)
	player:SetAttribute("WeaponSaveState", "Saved")
	return true
end

function PlayerDataService.isReady(player)
	local state = sessions[player]
	return state ~= nil and not state.closing
end

function PlayerDataService.getEquippedHats(player)
	local state = sessions[player]
	return state and state.slots
end

function PlayerDataService.getEquippedWeaponId(player)
	local state = sessions[player]
	return state and state.weaponId
end

function PlayerDataService.isSavedAtLeast(player, revision)
	local state = sessions[player]
	return state ~= nil and state.saved >= revision
end

function PlayerDataService.purchaseWeapon(player, id)
	local state = sessions[player]
	local definition = WeaponConfig.ById[id]
	if not state or state.closing then return "NotReady" end
	if not definition or id == "starter_hammer" then return "InvalidWeapon" end
	if state.ownedWeapons[id] then return "AlreadyOwned" end
	if state.coins < definition.Price then return "InsufficientCoins" end
	-- No yield between checking coins and applying both sides of the purchase.
	state.coins -= definition.Price
	state.ownedWeapons[id] = true
	state.weaponId = id
	state.revision += 1
	state.weaponRevision = state.revision
	player:SetAttribute("Coins", state.coins)
	player:SetAttribute("OwnedWeapons", HttpService:JSONEncode(state.ownedWeapons))
	player:SetAttribute("EquippedWeaponId", id)
	player:SetAttribute("WeaponSaveState", "Pending")
	return "Accepted", state.revision
end

function PlayerDataService.equipWeapon(player, id)
	local state = sessions[player]
	if not state or state.closing then return "NotReady" end
	if not WeaponConfig.ById[id] then return "InvalidWeapon" end
	if not state.ownedWeapons[id] then return "NotOwned" end
	if state.weaponId == id then return "AlreadyEquipped" end
	state.weaponId = id
	state.revision += 1
	state.weaponRevision = state.revision
	player:SetAttribute("EquippedWeaponId", id)
	player:SetAttribute("WeaponSaveState", "Pending")
	return "Equipped"
end

function PlayerDataService.equipHat(player, slot, id)
	local state = sessions[player]
	if not state or state.closing or type(slot) ~= "number" or slot % 1 ~= 0
		or slot < 1 or slot > 3 or type(id) ~= "string" then return end
	if id ~= "" and not HatConfig[id] then return end
	local used = 0
	if id ~= "" then
		for index, equipped in state.slots do
			if index ~= slot and equipped == id then used += 1 end
		end
		if used >= (state.hats[id] or 0) then return end
	end
	if state.slots[slot] == id then return end
	state.slots[slot] = id
	state.revision += 1
	player:SetAttribute("EquippedHats", HttpService:JSONEncode(state.slots))
end

function PlayerDataService.award(player, amount, hatId)
	local state = sessions[player]
	if not state or state.closing or not player.Parent then return end
	state.coins += amount
	state.boxesOpened += 1
	if hatId and HatConfig[hatId] then
		state.hats[hatId] = (state.hats[hatId] or 0) + 1
		player:SetAttribute("HatInventory", HttpService:JSONEncode(state.hats))
	end
	state.revision += 1
	player:SetAttribute("Coins", state.coins)
	player:SetAttribute("BoxesOpened", state.boxesOpened)
	return true
end

function PlayerDataService.save(player, release)
	local state = sessions[player]
	if not state then return true end
	if release then state.closing = true end
	while state.saving do task.wait(0.1) end
	if sessions[player] ~= state then return true end
	state.saving = true
	if release then print("[PlayerData] Final save started") end
	local snapshot = state.coins
	local boxesSnapshot = state.boxesOpened
	local revision = state.revision
	local hatsSnapshot = table.clone(state.hats)
	local equippedSnapshot = table.clone(state.slots)
	local ownedWeaponsSnapshot = table.clone(state.ownedWeapons)
	local weaponIdSnapshot = state.weaponId
	local owned = false
	local ok = request(function()
		return store:UpdateAsync(key(player), function(previous)
			owned = false
			if type(previous) ~= "table" or previous.version ~= 1
				or type(previous.lock) ~= "table" or previous.lock.id ~= sessionId then
				return nil
			end
			owned = true
			local nextData = table.clone(previous)
			nextData.coins = snapshot
			nextData.boxesOpened = boxesSnapshot
			nextData.hats = hatsSnapshot
			nextData.equippedHats = equippedSnapshot
			nextData.equippedHat = nil
			nextData.ownedWeapons = ownedWeaponsSnapshot
			nextData.equippedWeaponId = weaponIdSnapshot
			if release then
				nextData.lock = nil
			else
				nextData.lock = { id = sessionId, expiresAt = os.time() + LOCK_SECONDS }
			end
			return nextData
		end)
	end)
	if ok and owned then
		state.saved = revision
		if state.saved >= state.weaponRevision and player.Parent then
			player:SetAttribute("WeaponSaveState", "Saved")
		end
	end
	state.saving = false
	local savedLatest = ok and owned and state.saved == state.revision
	if release then
		if savedLatest then
			sessions[player] = nil
			print("[PlayerData] Final save succeeded")
			print("[PlayerData] Lock released")
		else
			warn("[PlayerData] Final save failed; lock remains until its bounded expiry")
		end
	end
	return savedLatest
end

function PlayerDataService.saveAllOnClose()
	local pending = 0
	for player in sessions do
		pending += 1
		task.spawn(function()
			PlayerDataService.save(player, true)
			pending -= 1
		end)
	end
	local deadline = os.clock() + 25
	while pending > 0 and os.clock() < deadline do task.wait(0.1) end
end

function PlayerDataService.start()
	task.spawn(function()
		while true do
			task.wait(SAVE_INTERVAL)
			for player, state in sessions do
				if player.Parent and not state.saving then
					task.spawn(PlayerDataService.save, player, false)
				end
			end
		end
	end)
end

return PlayerDataService
