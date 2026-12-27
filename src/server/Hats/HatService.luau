local HatConfig = require(game:GetService("ReplicatedStorage").Shared.HatConfig)
local random = Random.new()
local HatService = {}

function HatService.roll(crateDefinition)
	local roll = random:NextNumber(0, 100)
	if roll < crateDefinition.RareHatChance then return "rare_crown" end
	if roll < crateDefinition.RareHatChance + crateDefinition.CommonHatChance then return "common_cap" end
	return nil
end

function HatService.damage(baseDamage, equippedHat)
	local definition = equippedHat and HatConfig[equippedHat]
	return baseDamage + (definition and definition.DamageBonus or 0)
end

return HatService
