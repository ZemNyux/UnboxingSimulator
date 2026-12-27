local RankConfig = {}

RankConfig.Ranks = {
	{ Boxes = 0, Title = "Noob Unboxer", Color = Color3.fromRGB(190, 200, 214) },
	{ Boxes = 10, Title = "Fresh Unboxer", Color = Color3.fromRGB(138, 211, 179) },
	{ Boxes = 25, Title = "Box Cutter", Color = Color3.fromRGB(105, 206, 160) },
	{ Boxes = 50, Title = "Box Craver", Color = Color3.fromRGB(84, 190, 202) },
	{ Boxes = 100, Title = "Crazy Unboxer", Color = Color3.fromRGB(77, 174, 232) },
	{ Boxes = 250, Title = "Box Crusher", Color = Color3.fromRGB(104, 145, 239) },
	{ Boxes = 500, Title = "Angry Unboxer", Color = Color3.fromRGB(144, 125, 239) },
	{ Boxes = 1000, Title = "Box Specialist", Color = Color3.fromRGB(175, 119, 236) },
	{ Boxes = 1500, Title = "Box Master", Color = Color3.fromRGB(195, 110, 223) },
	{ Boxes = 2500, Title = "Box Eater", Color = Color3.fromRGB(222, 110, 188) },
	{ Boxes = 5000, Title = "Unboxing Rogue", Color = Color3.fromRGB(235, 113, 150) },
	{ Boxes = 10000, Title = "Unboxing Champion", Color = Color3.fromRGB(241, 125, 113) },
	{ Boxes = 20000, Title = "Unboxing Wizard", Color = Color3.fromRGB(245, 151, 91) },
	{ Boxes = 30000, Title = "Box Destroyer", Color = Color3.fromRGB(246, 178, 79) },
	{ Boxes = 50000, Title = "Lord of Boxes", Color = Color3.fromRGB(248, 201, 86) },
	{ Boxes = 75000, Title = "Universal Unboxer", Color = Color3.fromRGB(222, 219, 93) },
	{ Boxes = 100000, Title = "Godly Unboxer", Color = Color3.fromRGB(173, 224, 117) },
	{ Boxes = 135000, Title = "Mythical Unboxer", Color = Color3.fromRGB(119, 218, 185) },
	{ Boxes = 175000, Title = "Insane Unboxer", Color = Color3.fromRGB(115, 194, 248) },
	{ Boxes = 250000, Title = "Box Overlord", Color = Color3.fromRGB(242, 214, 122) },
}

function RankConfig.forBoxes(boxes)
	local current = RankConfig.Ranks[1]
	for _, rank in RankConfig.Ranks do
		if boxes < rank.Boxes then break end
		current = rank
	end
	return current
end

return RankConfig
