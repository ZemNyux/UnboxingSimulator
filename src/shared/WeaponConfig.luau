local WeaponConfig = {}

WeaponConfig.Order = { "starter_hammer", "wooden_sword", "iron_sword", "steel_sword", "golden_sword" }
WeaponConfig.ById = {
	starter_hammer = { Name = "Starter Hammer", Damage = 10, AttackInterval = 0.60, Price = 0, Reach = 6, SwingDegrees = -30, Color = Color3.fromRGB(120, 85, 55) },
	wooden_sword = { Name = "Wooden Sword", Damage = 15, AttackInterval = 0.55, Price = 150, Reach = 6, SwingDegrees = -42, Color = Color3.fromRGB(172, 118, 67) },
	iron_sword = { Name = "Iron Sword", Damage = 25, AttackInterval = 0.50, Price = 500, Reach = 6, SwingDegrees = -48, Color = Color3.fromRGB(151, 158, 170) },
	steel_sword = { Name = "Steel Sword", Damage = 40, AttackInterval = 0.45, Price = 1500, Reach = 6, SwingDegrees = -52, Color = Color3.fromRGB(113, 162, 190) },
	golden_sword = { Name = "Golden Sword", Damage = 65, AttackInterval = 0.40, Price = 5000, Reach = 6, SwingDegrees = -55, Color = Color3.fromRGB(243, 190, 56) },
}

return WeaponConfig
