local parts = require(script.Parent.ShopParts)
local part, cylinder = parts.part, parts.cylinder
local WeaponConfig = require(game:GetService("ReplicatedStorage").Shared.WeaponConfig)
local WeaponFactory = require(script.Parent.WeaponFactory)

local function segment(parent, name, from, to)
	local middle = (from + to) / 2
	local line = part(parent, name, Vector3.new(0.045, 0.045, (to - from).Magnitude), middle,
		Color3.fromRGB(190, 195, 199), Enum.Material.SmoothPlastic, false)
	line.CastShadow = false
	line.CFrame = CFrame.lookAt(middle, to)
end

local function displayCase(parent, id, location)
	local case = Instance.new("Model")
	case.Name = id
	case.Parent = parent
	local glass = cylinder(case, "GlassCapsule", 6.8, 4.25, location + Vector3.new(0, 5.08, 0),
		Color3.fromRGB(190, 226, 236), Enum.Material.SmoothPlastic, false)
	glass.Transparency = 0.965
	glass.CastShadow = false
	local colorParts = Instance.new("Folder")
	colorParts.Name = "ColorParts"
	colorParts.Parent = case
	local frontX = location.X - 2.17
	for _, side in { -1, 1 } do
		local z = location.Z + side * 2.05
		segment(colorParts, "SideOutline", Vector3.new(frontX, 2.32, z), Vector3.new(frontX, 7.76, z))
	end
	for index = 0, 5 do
		local a = index * math.pi / 6
		local b = (index + 1) * math.pi / 6
		local function point(angle, top)
			return Vector3.new(frontX, (if top then 7.76 + math.sin(angle) * 0.69
				else 2.32 - math.sin(angle) * 0.60), location.Z + math.cos(angle) * 2.05)
		end
		segment(colorParts, "TopOutline", point(a, true), point(b, true))
		segment(colorParts, "BottomOutline", point(a, false), point(b, false))
	end
	return case
end

local ShopDisplays = {}

function ShopDisplays.build(model, center)
	local previews = Instance.new("Folder")
	previews.Name = "Displays"
	previews.Parent = model
	local cases = Instance.new("Folder")
	cases.Name = "DisplayCases"
	cases.Parent = model
	local anchors = Instance.new("Folder")
	anchors.Name = "CameraAnchors"
	anchors.Parent = model

	for index, id in WeaponConfig.Order do
		local location = center + Vector3.new(-1, 0, (index - 3) * 10)
		local case = displayCase(cases, id, location)
		cylinder(case, "PedestalFoot", 0.22, 4.8, location + Vector3.new(0, 0.61, 0),
			Color3.fromRGB(113, 138, 148), Enum.Material.SmoothPlastic, true)
		cylinder(case, "PedestalBody", 1.0, 4.1, location + Vector3.new(0, 1.22, 0),
			Color3.fromRGB(204, 218, 221), Enum.Material.SmoothPlastic, true)
		cylinder(case, "PedestalCap", 0.18, 4.6, location + Vector3.new(0, 1.72, 0),
			Color3.fromRGB(218, 188, 117), Enum.Material.SmoothPlastic, true)

		local rotation = CFrame.Angles(0, math.pi / 2, 0)
		local display = WeaponFactory.createDisplay(id, CFrame.new(location) * rotation)
		display:ScaleTo(if id == "starter_hammer" then 1.95 else 1.45)
		local bounds, size = display:GetBoundingBox()
		-- Center the whole model horizontally and seat its lowest point above the cap.
		local centerOffset = bounds.Position - display:GetPivot().Position
		local previewCenter = location + Vector3.new(0, 1.92 + size.Y / 2, 0)
		display:PivotTo(CFrame.new(previewCenter - centerOffset) * rotation)
		for _, piece in display:GetChildren() do
			if piece:IsA("BasePart") then piece.CastShadow = false end
		end
		display.Parent = previews

		-- The invisible anchor describes the exhibit bounds and looks toward the back wall.
		local aim = location + Vector3.new(0, 4.45, 0)
		local anchor = part(anchors, id, Vector3.new(5.0, 8.1, 5.0), aim,
			Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, false)
		anchor.CFrame = CFrame.lookAt(aim, aim + Vector3.xAxis)
		anchor.Transparency = 1
		anchor.CastShadow = false
	end
end

return ShopDisplays
