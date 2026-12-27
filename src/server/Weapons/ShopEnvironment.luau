local parts = require(script.Parent.ShopParts)
local part, cylinder = parts.part, parts.cylinder
local CREAM = Color3.fromRGB(226, 219, 196)
local WOOD = Color3.fromRGB(87, 62, 45)
local STONE = Color3.fromRGB(157, 160, 154)

local function floorAndWalls(model, CENTER, ENTRANCE)
	part(model, "StoneFloor", Vector3.new(55, 0.5, 56), CENTER + Vector3.new(0, 0.25, 0),
		STONE, Enum.Material.SmoothPlastic, true)
	part(model, "EntranceApron", Vector3.new(17, 0.5, 16), Vector3.new(ENTRANCE.X, 0.25, ENTRANCE.Z),
		STONE, Enum.Material.SmoothPlastic, true)
	local grout = Color3.fromRGB(125, 130, 127)
	for offset = -4, 4, 4 do
		part(model, "FloorJoint", Vector3.new(0.055, 0.025, 16), Vector3.new(ENTRANCE.X + offset, 0.52, ENTRANCE.Z),
			grout, Enum.Material.SmoothPlastic, false)
	end
	for x = -24, 24, 4 do
		part(model, "FloorJoint", Vector3.new(0.055, 0.025, 56), CENTER + Vector3.new(x, 0.52, 0),
			grout, Enum.Material.SmoothPlastic, false)
	end
	for z = -24, 24, 4 do
		part(model, "FloorJoint", Vector3.new(55, 0.025, 0.055), CENTER + Vector3.new(0, 0.52, z),
			grout, Enum.Material.SmoothPlastic, false)
	end
	part(model, "BackLowerWall", Vector3.new(1, 3, 56), CENTER + Vector3.new(24, 1.5, 0),
		CREAM, Enum.Material.SmoothPlastic, true)
	part(model, "BackUpperWall", Vector3.new(1, 4, 56), CENTER + Vector3.new(24, 12, 0),
		CREAM, Enum.Material.SmoothPlastic, true)
	for _, z in { -27.5, 27.5 } do
		part(model, "SideWall", Vector3.new(55, 14, 1), CENTER + Vector3.new(0, 7, z),
			CREAM, Enum.Material.SmoothPlastic, true)
		part(model, "FrontPost", Vector3.new(1.8, 14, 1.8), CENTER + Vector3.new(-26, 7, z),
			WOOD, Enum.Material.Wood, true)
		part(model, "CeilingBeam", Vector3.new(53, 0.8, 1), CENTER + Vector3.new(0, 13.3, z),
			WOOD, Enum.Material.Wood, false)
	end
	local ceiling = part(model, "Ceiling", Vector3.new(55, 0.6, 56), CENTER + Vector3.new(0, 14, 0),
		Color3.fromRGB(239, 232, 212), Enum.Material.SmoothPlastic, true)
	ceiling.CastShadow = false
	part(model, "FrontBeam", Vector3.new(1.8, 1.5, 56), CENTER + Vector3.new(-26, 13.2, 0),
		WOOD, Enum.Material.Wood, true)
	part(model, "BackBeam", Vector3.new(1.8, 1.4, 56), CENTER + Vector3.new(24, 13.2, 0),
		WOOD, Enum.Material.Wood, false)
end

local function windowsAndScenery(model, CENTER)
	for _, z in { -18, 0, 18 } do
		local pane = part(model, "WindowGlass", Vector3.new(0.18, 6.6, 14),
			CENTER + Vector3.new(24, 6.5, z), Color3.fromRGB(152, 211, 235), Enum.Material.Glass, false)
		pane.Transparency = 0.32
		pane.CastShadow = false
		for _, side in { -7.1, 7.1 } do
			part(model, "WindowFrame", Vector3.new(0.8, 7.3, 0.55),
				CENTER + Vector3.new(23.7, 6.5, z + side), Color3.fromRGB(242, 235, 216),
				Enum.Material.SmoothPlastic, false)
		end
		part(model, "WindowCrossbar", Vector3.new(0.8, 0.3, 14),
			CENTER + Vector3.new(23.7, 6.4, z), Color3.fromRGB(242, 235, 216),
			Enum.Material.SmoothPlastic, false)
		part(model, "TreeTrunk", Vector3.new(0.7, 3.2, 0.7),
			CENTER + Vector3.new(27, 3.7, z + 2), Color3.fromRGB(112, 80, 53), Enum.Material.Wood, false)
		local crown = part(model, "TreeCanopy", Vector3.new(3.6, 4.2, 3.6),
			CENTER + Vector3.new(27, 6.6, z + 2), Color3.fromRGB(75, 143, 105),
			Enum.Material.SmoothPlastic, false)
		crown.Shape = Enum.PartType.Ball
	end
	for _, z in { -20, 0, 20 } do
		local fixture = part(model, "CeilingLight", Vector3.new(0.7, 0.3, 3),
			CENTER + Vector3.new(-6, 11.7, z), Color3.fromRGB(255, 237, 187),
			Enum.Material.SmoothPlastic, false)
		local light = Instance.new("PointLight")
		light.Brightness = 1.25
		light.Range = 27
		light.Color = Color3.fromRGB(255, 239, 207)
		light.Shadows = false
		light.Parent = fixture
	end
end

local function entrance(model, CENTER, ENTRANCE)
	local board = part(model, "WeaponsEntranceSign", Vector3.new(0.6, 2.5, 17),
		CENTER + Vector3.new(-26.3, 11.2, 0), WOOD, Enum.Material.Wood, false)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Left
	gui.CanvasSize = Vector2.new(700, 120)
	gui.LightInfluence = 0
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 221, 98)
	label.TextStrokeTransparency = 0.5
	label.Text = "WEAPONS"
	label.Parent = gui
	local markerCenter = ENTRANCE - Vector3.new(0, 3.35, 0)
	local outline = cylinder(model, "YellowEntranceOutline", 0.18, 14.2, markerCenter,
		Color3.fromRGB(184, 150, 35), Enum.Material.SmoothPlastic, false)
	outline.Transparency = 0.12
	local fill = cylinder(model, "YellowEntrance", 0.2, 13.5,
		markerCenter + Vector3.new(0, 0.03, 0), Color3.fromRGB(252, 221, 94),
		Enum.Material.SmoothPlastic, false)
	fill.Transparency = 0.36
end

local function merchant(model, CENTER)
	local trader = Instance.new("Model")
	trader.Name = "Merchant"
	trader.Parent = model
	local p = CENTER + Vector3.new(13, 0, -24)
	part(trader, "Torso", Vector3.new(1.8, 2.5, 1.2), p + Vector3.new(0, 3.3, 0),
		Color3.fromRGB(94, 139, 165), Enum.Material.SmoothPlastic, false)
	part(trader, "Apron", Vector3.new(0.12, 2.3, 1.25), p + Vector3.new(-0.96, 3.1, 0),
		Color3.fromRGB(158, 104, 65), Enum.Material.SmoothPlastic, false)
	part(trader, "LeftArm", Vector3.new(0.65, 2.4, 0.8), p + Vector3.new(0, 3.2, -1.27),
		Color3.fromRGB(226, 181, 128), Enum.Material.SmoothPlastic, false)
	part(trader, "RightArm", Vector3.new(0.65, 2.4, 0.8), p + Vector3.new(0, 3.2, 1.27),
		Color3.fromRGB(226, 181, 128), Enum.Material.SmoothPlastic, false)
	for _, z in { -0.5, 0.5 } do
		part(trader, "Boot", Vector3.new(0.8, 2, 0.8), p + Vector3.new(0, 1, z),
			Color3.fromRGB(70, 66, 61), Enum.Material.SmoothPlastic, false)
	end
	part(trader, "Neck", Vector3.new(0.6, 0.35, 0.6), p + Vector3.new(0, 4.75, 0),
		Color3.fromRGB(226, 181, 128), Enum.Material.SmoothPlastic, false)
	part(trader, "Head", Vector3.new(1.5, 1.5, 1.5), p + Vector3.new(0, 5.55, 0),
		Color3.fromRGB(231, 190, 140), Enum.Material.SmoothPlastic, false)
	for _, z in { -0.34, 0.34 } do
		part(trader, "Eye", Vector3.new(0.08, 0.12, 0.12), p + Vector3.new(-0.79, 5.68, z),
			Color3.fromRGB(55, 45, 39), Enum.Material.SmoothPlastic, false)
	end
	part(trader, "Smile", Vector3.new(0.08, 0.07, 0.48), p + Vector3.new(-0.79, 5.2, 0),
		Color3.fromRGB(112, 66, 55), Enum.Material.SmoothPlastic, false)
	part(trader, "HatCrown", Vector3.new(1.8, 0.55, 1.8), p + Vector3.new(0, 6.52, 0),
		Color3.fromRGB(93, 66, 46), Enum.Material.SmoothPlastic, false)
	part(trader, "HatBrim", Vector3.new(2.2, 0.16, 2.2), p + Vector3.new(0, 6.26, 0),
		WOOD, Enum.Material.SmoothPlastic, false)
end

local ShopEnvironment = {}

function ShopEnvironment.build(parent, center, entry)
	local model = Instance.new("Model")
	model.Name = "Environment"
	model.Parent = parent
	floorAndWalls(model, center, entry)
	windowsAndScenery(model, center)
	entrance(model, center, entry)
	merchant(model, center)
end

return ShopEnvironment
