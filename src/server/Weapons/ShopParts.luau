local function part(parent, name, size, position, color, material, collision)
	local piece = Instance.new("Part")
	piece.Name = name
	piece.Size = size
	piece.Position = position
	piece.Color = color
	piece.Material = material
	piece.Anchored = true
	piece.CanCollide = collision
	piece.CanTouch = false
	piece.CanQuery = collision
	piece.Parent = parent
	return piece
end

local function cylinder(parent, name, height, diameter, position, color, material, collision)
	local piece = part(parent, name, Vector3.new(height, diameter, diameter), position,
		color, material, collision)
	piece.Shape = Enum.PartType.Cylinder
	piece.CFrame = piece.CFrame * CFrame.Angles(0, 0, math.pi / 2)
	return piece
end

return { part = part, cylinder = cylinder }
