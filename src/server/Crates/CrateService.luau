
local HatService = require(script.Parent.Parent.Hats.HatService)
local CrateGeometry = require(game:GetService("ReplicatedStorage").Shared.CrateGeometry)
local Service = {}
local active = {}
local nextAttackAt = {}
local random = Random.new()
local lastDiagnostic = {}
local function reject(player, reason, detail)
	local now = os.clock()
	local key = tostring(player.UserId) .. ":" .. reason
	if now - (lastDiagnostic[key] or -math.huge) >= 5 then
		warn("[CrateCombat] Attack rejected: " .. reason .. (detail or ""))
		lastDiagnostic[key] = now
	end
end

function Service.register(crate, definition)
	active[crate] = { health = definition.Health, definition = definition }
	crate:SetAttribute("Health", definition.Health)
	crate:SetAttribute("MaxHealth", definition.Health)
	crate.Destroying:Connect(function()
		active[crate] = nil
	end)
end

function Service.removePlayer(player)
	nextAttackAt[player] = nil
	for key in lastDiagnostic do
		if string.find(key, "^" .. tostring(player.UserId) .. ":") then lastDiagnostic[key] = nil end
	end
end

function Service.attack(player, target, weapon, stats, award, getEquippedHat)
	if typeof(target) ~= "Instance" then reject(player, "invalid target") return end
	local state = active[target]
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not state or not target:IsDescendantOf(workspace) or not humanoid or humanoid.Health <= 0 or not root then reject(player, "target or player unavailable") return end
	if not weapon or weapon.Parent ~= character then reject(player, "weapon not equipped") return end
	local now = os.clock()
	if now < (nextAttackAt[player] or -math.huge) then return end
	local distance = CrateGeometry.surfaceDistance(target, root.Position)
	if distance > stats.Reach then
		reject(player, "outside melee reach", (" distance=%.2f reach=%.2f"):format(distance, stats.Reach))
		return
	end
	local parameters = RaycastParams.new()
	parameters.FilterDescendantsInstances = { character }
	local hit = workspace:Raycast(root.Position, target.Position - root.Position, parameters)
	if not hit or hit.Instance ~= target then reject(player, "line of sight blocked") return end
	-- Keep the previous weapon's deadline even when the player switches Tools.
	nextAttackAt[player] = now + stats.AttackInterval
	state.health = math.max(0, state.health - HatService.damage(stats.Damage, getEquippedHat(player)))
	target:SetAttribute("Health", state.health)
	if state.health == 0 then
		-- Remove eligibility before awarding. This path never yields.
		active[target] = nil
		award(player, random:NextInteger(state.definition.CoinsMin, state.definition.CoinsMax), HatService.roll(state.definition))
		target:Destroy()
	end
end

return Service
