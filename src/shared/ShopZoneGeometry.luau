local ShopZoneGeometry = {}

function ShopZoneGeometry.contains(zone, worldPosition)
	if not zone or not zone:IsA("BasePart") then return false end
	local localPosition = zone.CFrame:PointToObjectSpace(worldPosition)
	local half = zone.Size / 2
	local horizontal = (localPosition.X / half.X) ^ 2 + (localPosition.Z / half.Z) ^ 2
	return math.abs(localPosition.Y) <= half.Y and horizontal <= 1
end

return ShopZoneGeometry
