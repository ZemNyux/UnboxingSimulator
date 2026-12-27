local Workspace = game:GetService("Workspace")
local ServerStorage = game:GetService("ServerStorage")
local WeaponConfig = require(game:GetService("ReplicatedStorage").Shared.WeaponConfig)
local ShopEnvironment = require(script.Parent.ShopEnvironment)
local ShopDisplays = require(script.Parent.ShopDisplays)
local part = require(script.Parent.ShopParts).part
local ShopWorld = {}

-- East of the documented crate zone and away from BoxesOpenedBoard.
local CENTER = Vector3.new(125, 0, 0)
local ENTRANCE = Vector3.new(95, 4, 0)

local function areaIsClear()
	local crateFolder = Workspace:FindFirstChild("MilestoneCrates")
	for _, instance in Workspace:GetDescendants() do
		if instance:IsA("BasePart") and instance ~= Workspace.Terrain
			and instance ~= Workspace:FindFirstChild("Baseplate")
			and (not crateFolder or not instance:IsDescendantOf(crateFolder)) then
			local half = instance.Size / 2
			local basis = instance.CFrame
			local extent = Vector3.new(
				math.abs(basis.RightVector.X) * half.X + math.abs(basis.UpVector.X) * half.Y + math.abs(basis.LookVector.X) * half.Z,
				math.abs(basis.RightVector.Y) * half.X + math.abs(basis.UpVector.Y) * half.Y + math.abs(basis.LookVector.Y) * half.Z,
				math.abs(basis.RightVector.Z) * half.X + math.abs(basis.UpVector.Z) * half.Y + math.abs(basis.LookVector.Z) * half.Z
			)
			local delta = instance.Position - Vector3.new(122, 8, 0)
			if math.abs(delta.X) < 35 + extent.X and math.abs(delta.Y) < 8 + extent.Y
				and math.abs(delta.Z) < 30 + extent.Z then
				warn("[WeaponShop] Planned area is occupied by " .. instance.Name .. "; shop was not placed")
				return false
			end
		end
	end
	for _, offset in { Vector3.new(-25, 0, -25), Vector3.new(-25, 0, 25),
		Vector3.new(25, 0, -25), Vector3.new(25, 0, 25), ENTRANCE - CENTER } do
		local sample = CENTER + offset
		local ground = Workspace:Raycast(sample + Vector3.new(0, 20, 0), Vector3.new(0, -40, 0))
		if not ground or math.abs(ground.Position.Y) > 0.25 or ground.Normal.Y < 0.99 then
			warn("[WeaponShop] Planned area needs clear, level ground; shop was not placed")
			return false
		end
	end
	return true
end

local function cloneAuthoredVisuals()
	local template = ServerStorage:FindFirstChild("WeaponShowroomVisuals")
	if not template then return nil end
	local anchors = template:FindFirstChild("CameraAnchors")
	local displays = template:FindFirstChild("Displays")
	local valid = template:IsA("Model") and template.Archivable and anchors and displays
	for _, id in WeaponConfig.Order do
		local anchor = anchors and anchors:FindFirstChild(id)
		local display = displays and displays:FindFirstChild(id)
		valid = valid and anchor and anchor:IsA("BasePart") and display and display:IsA("Model")
	end
	for _, descendant in template:GetDescendants() do
		if descendant:IsA("LuaSourceContainer") or not descendant.Archivable then
			valid = false
			break
		end
	end
	if not valid then
		warn("[WeaponShop] WeaponShowroomVisuals needs one anchor and display per weapon and no scripts; using generated visuals")
		return nil
	end
	local model = template:Clone()
	model:PivotTo(CFrame.new(CENTER))
	return model
end

function ShopWorld.create()
	if Workspace:FindFirstChild("WeaponShop") or Workspace:FindFirstChild("WeaponShopZone") then
		warn("[WeaponShop] Existing shop object found; generated shop was not placed")
		return nil
	end
	if not areaIsClear() then return nil end
	local model = cloneAuthoredVisuals()
	if not model then
		model = Instance.new("Model")
		ShopEnvironment.build(model, CENTER, ENTRANCE)
		ShopDisplays.build(model, CENTER)
	end
	model.Name = "WeaponShop"
	model.Parent = Workspace
	local zone = part(Workspace, "WeaponShopZone", Vector3.new(14, 8, 14), ENTRANCE,
		Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, false)
	zone.Transparency = 1
	return zone
end

return ShopWorld
