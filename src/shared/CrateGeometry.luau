local CrateGeometry = {}

function CrateGeometry.closestPoint(crate, position)
	local localPoint = crate.CFrame:PointToObjectSpace(position)
	local half = crate.Size / 2
	return crate.CFrame:PointToWorldSpace(Vector3.new(
		math.clamp(localPoint.X, -half.X, half.X),
		math.clamp(localPoint.Y, -half.Y, half.Y),
		math.clamp(localPoint.Z, -half.Z, half.Z)
	))
end

function CrateGeometry.surfaceDistance(crate, position)
	return (position - CrateGeometry.closestPoint(crate, position)).Magnitude
end

return CrateGeometry
