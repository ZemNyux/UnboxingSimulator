local HatConfig = require(game:GetService("ReplicatedStorage").Shared.HatConfig)
local random = Random.new()
local HatService = {}

function HatService.roll(crateDefinition)
	local roll = random:NextNumber(0, 100)
	if roll < crateDefinition.RareHatChance then return "rare_crown" end
	if roll < crateDefinition.RareHatChance + crateDefinition.CommonHatChance then return "common_cap" end
	return nil
end

function HatService.damage(baseDamage, equippedHats)
	local total = baseDamage
	for _, id in equippedHats or {} do
		local definition = HatConfig[id]
		if definition then total += definition.DamageBonus end
	end
	return total
end

return HatService
