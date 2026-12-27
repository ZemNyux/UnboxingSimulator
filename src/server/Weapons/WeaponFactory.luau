local WeaponConfig = require(game:GetService("ReplicatedStorage").Shared.WeaponConfig)
local WeaponFactory = {}

local function part(parent, name, size, offset, color, material, anchored, handle)
	local piece = Instance.new("Part")
	piece.Name = name
	piece.Size = size
	piece.CFrame = offset
	piece.Color = color
	piece.Material = material
	piece.Anchored = anchored
	piece.CanCollide = false
	piece.CanTouch = false
	piece.CanQuery = false
	piece.Massless = true
	piece.Parent = parent
	if handle then
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = handle
		weld.Part1 = piece
		weld.Parent = piece
	end
	return piece
end

local function build(container, id, anchored)
	local definition = WeaponConfig.ById[id]
	local hammer = id == "starter_hammer"
	local handleColor = if hammer then Color3.fromRGB(120, 75, 40)
		else if id == "golden_sword" then Color3.fromRGB(132, 93, 31) else Color3.fromRGB(98, 67, 43)
	local handle = part(container, "Handle", if hammer then Vector3.new(0.35, 3, 0.35)
		else Vector3.new(0.34, 1.2, 0.34), CFrame.new(),
		handleColor, Enum.Material.Wood, anchored)
	if hammer then
		part(container, "HammerHead", Vector3.new(1.8, 0.7, 0.7), CFrame.new(0, 1.2, 0),
			Color3.fromRGB(85, 85, 90), Enum.Material.Metal, anchored, if anchored then nil else handle)
	else
		local bladeMaterial = if id == "wooden_sword" then Enum.Material.Wood else Enum.Material.Metal
		local bladeWidth = if id == "golden_sword" then 0.78 else if id == "steel_sword" then 0.7
			else if id == "iron_sword" then 0.6 else 0.55
		local bladeLength = if id == "golden_sword" then 3.1 else if id == "steel_sword" then 2.95 else 2.7
		part(container, "Blade", Vector3.new(bladeWidth, bladeLength, 0.2), CFrame.new(0, 1.9, 0),
			definition.Color, bladeMaterial, anchored, if anchored then nil else handle)
		part(container, "BladeTip", Vector3.new(bladeWidth * 0.72, 0.55, 0.2),
			CFrame.new(0, 1.9 + bladeLength / 2 + 0.2, 0) * CFrame.Angles(0, 0, math.pi / 4),
			definition.Color, bladeMaterial, anchored, if anchored then nil else handle)
		local guardColor = if id == "golden_sword" then Color3.fromRGB(255, 223, 101)
			else if id == "wooden_sword" then Color3.fromRGB(107, 72, 43) else Color3.fromRGB(73, 82, 98)
		part(container, "Guard", Vector3.new(1.25, 0.2, 0.38), CFrame.new(0, 0.63, 0),
			guardColor, bladeMaterial, anchored, if anchored then nil else handle)
		local pommel = part(container, "Pommel", Vector3.new(0.48, 0.48, 0.48), CFrame.new(0, -0.62, 0),
			guardColor, bladeMaterial, anchored, if anchored then nil else handle)
		pommel.Shape = Enum.PartType.Ball
		if id ~= "wooden_sword" then
			part(container, "BladeRidge", Vector3.new(0.1, bladeLength * 0.72, 0.05),
				CFrame.new(0, 1.9, -0.13), Color3.fromRGB(235, 235, 225), Enum.Material.Metal,
				anchored, if anchored then nil else handle)
		end
	end
	return handle
end

function WeaponFactory.createTool(id)
	local definition = WeaponConfig.ById[id]
	assert(definition, "Unknown weapon ID")
	local tool = Instance.new("Tool")
	tool.Name = definition.Name
	tool.CanBeDropped = false
	tool.Grip = CFrame.new()
	tool:SetAttribute("WeaponId", id)
	tool:SetAttribute("CrateWeapon", true)
	tool:SetAttribute("AttackInterval", definition.AttackInterval)
	tool:SetAttribute("AttackReach", definition.Reach)
	tool:SetAttribute("SwingDegrees", definition.SwingDegrees)
	build(tool, id, false)
	return tool
end

function WeaponFactory.createDisplay(id, location)
	local model = Instance.new("Model")
	model.Name = id
	local handle = build(model, id, true)
	model.PrimaryPart = handle
	model:PivotTo(location)
	return model
end

return WeaponFactory
