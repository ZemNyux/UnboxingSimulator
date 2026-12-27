local TweenService = game:GetService("TweenService")
local ShowroomCamera = {}

local DISTANCE = 22
local BASE_VERTICAL_FOV = 38

function ShowroomCamera.findAnchor(weaponId)
	local shop = workspace:FindFirstChild("WeaponShop")
	local anchors = shop and shop:FindFirstChild("CameraAnchors")
	local anchor = anchors and anchors:FindFirstChild(weaponId)
	return if anchor and anchor:IsA("BasePart") then anchor else nil
end

local function frame(camera, anchor)
	local aim = anchor.Position
	local position = anchor.CFrame:PointToWorldSpace(Vector3.new(0, 0.65, DISTANCE))
	local destination = CFrame.lookAt(position, aim, anchor.CFrame.UpVector)
	local viewport = camera.ViewportSize
	local aspect = math.max(viewport.X, 1) / math.max(viewport.Y, 1)
	local verticalMargin = math.clamp(1 - 208 / math.max(viewport.Y, 1), 0.28, 0.64)
	local half = anchor.Size / 2
	local tangent = math.tan(math.rad(BASE_VERTICAL_FOV / 2))

	-- Project the exhibit bounds, leaving room for the title and controls.
	for _, x in { -half.X, half.X } do
		for _, y in { -half.Y, half.Y } do
			for _, z in { -half.Z, half.Z } do
				local corner = anchor.CFrame:PointToWorldSpace(Vector3.new(x, y, z))
				local offset = destination:PointToObjectSpace(corner)
				local depth = math.max(-offset.Z, 0.1)
				tangent = math.max(tangent, math.abs(offset.X) / (depth * aspect * 0.72),
					math.abs(offset.Y) / (depth * verticalMargin))
			end
		end
	end
	return {
		CFrame = destination,
		Focus = CFrame.new(aim),
		FieldOfView = math.min(100, math.deg(2 * math.atan(tangent))),
	}
end

function ShowroomCamera.start(camera)
	local oldType, oldSubject = camera.CameraType, camera.CameraSubject
	local oldCFrame, oldFocus = camera.CFrame, camera.Focus
	local oldMode, oldFov = camera.FieldOfViewMode, camera.FieldOfView
	local anchor, tween
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfViewMode = Enum.FieldOfViewMode.Vertical

	local function aimAt(target, animate)
		anchor = target
		if tween then tween:Cancel() tween = nil end
		local goal = frame(camera, target)
		if animate then
			tween = TweenService:Create(camera, TweenInfo.new(0.4, Enum.EasingStyle.Quad), goal)
			tween:Play()
		else
			camera.CFrame = goal.CFrame
			camera.Focus = goal.Focus
			camera.FieldOfView = goal.FieldOfView
		end
	end

	local viewportChanged = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		if anchor and anchor.Parent then aimAt(anchor, false) end
	end)

	return {
		aimAt = aimAt,
		close = function(fallbackSubject)
			viewportChanged:Disconnect()
			if tween then tween:Cancel() end
			camera.CFrame = oldCFrame
			camera.Focus = oldFocus
			camera.FieldOfViewMode = oldMode
			camera.FieldOfView = oldFov
			local subject = if oldSubject and oldSubject.Parent then oldSubject else fallbackSubject
			if subject then camera.CameraSubject = subject end
			camera.CameraType = oldType
		end,
	}
end

return ShowroomCamera
