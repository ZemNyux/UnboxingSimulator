return {
	MaxActive = 8,
	RespawnDelay = 4,
	SpawnInterval = 1,
	PlacementAttempts = 8,
	Clearance = 1,
	ZoneName = "CrateSpawnZone",
	Diagnostics = true,
	Crates = {
		{ Name = "Small", Health = 30, Weight = 65, CoinsMin = 4, CoinsMax = 6, CommonHatChance = 7, RareHatChance = 1, Size = Vector3.new(3, 3, 3) },
		{ Name = "Medium", Health = 90, Weight = 25, CoinsMin = 14, CoinsMax = 20, CommonHatChance = 18, RareHatChance = 5, Size = Vector3.new(4, 4, 4) },
		{ Name = "Large", Health = 210, Weight = 10, CoinsMin = 35, CoinsMax = 49, CommonHatChance = 31, RareHatChance = 12, Size = Vector3.new(6, 6, 6) },
	},
}
