local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local HatConfig = require(game:GetService("ReplicatedStorage").Shared.HatConfig)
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
	local previousHats
	local previousEquipped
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
			if previous and previous.equippedHat ~= nil
				and (not HatConfig[previous.equippedHat] or not previous.hats
					or (previous.hats[previous.equippedHat] or 0) < 1) then
				failureCategory = "InvalidStoredData"
				failureDetail = "Invalid equipped hat"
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
			previousHats = previous and previous.hats and table.clone(previous.hats) or {}
			previousEquipped = previous and previous.equippedHat or nil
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
			sessions[player] = { coins = loadedCoins, hats = previousHats or {}, equippedHat = previousEquipped, revision = 0, saved = 0 }
			PlayerDataService.save(player, true)
			sessions[player] = nil
		end
		return false
	end
	sessions[player] = { coins = loadedCoins, hats = previousHats or {}, equippedHat = previousEquipped, revision = 0, saved = 0 }
	if recoveredStaleLock then print("[PlayerData] Stale lock recovered") end
	print("[PlayerData] Lock acquired")
	player:SetAttribute("Coins", loadedCoins)
	player:SetAttribute("HatInventory", HttpService:JSONEncode(previousHats or {}))
	player:SetAttribute("EquippedHat", previousEquipped or "")
	return true
end

function PlayerDataService.isReady(player)
	return sessions[player] ~= nil
end

function PlayerDataService.getEquippedHat(player)
	local state = sessions[player]
	return state and state.equippedHat
end

function PlayerDataService.equipHat(player, id)
	local state = sessions[player]
	if not state or state.closing then return end
	if id ~= "" and (type(id) ~= "string" or not HatConfig[id] or (state.hats[id] or 0) < 1) then return end
	state.equippedHat = if id == "" then nil else id
	state.revision += 1
	player:SetAttribute("EquippedHat", state.equippedHat or "")
end

function PlayerDataService.award(player, amount, hatId)
	local state = sessions[player]
	if not state or state.closing or not player.Parent then return end
	state.coins += amount
	if hatId and HatConfig[hatId] then
		state.hats[hatId] = (state.hats[hatId] or 0) + 1
		player:SetAttribute("HatInventory", HttpService:JSONEncode(state.hats))
	end
	state.revision += 1
	player:SetAttribute("Coins", state.coins)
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
	local revision = state.revision
	local hatsSnapshot = table.clone(state.hats)
	local equippedSnapshot = state.equippedHat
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
			nextData.hats = hatsSnapshot
			nextData.equippedHat = equippedSnapshot
			if release then
				nextData.lock = nil
			else
				nextData.lock = { id = sessionId, expiresAt = os.time() + LOCK_SECONDS }
			end
			return nextData
		end)
	end)
	if ok and owned then state.saved = revision end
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
