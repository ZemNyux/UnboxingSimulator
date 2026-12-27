local HttpService = game:GetService("HttpService")
local HatConfig = require(game:GetService("ReplicatedStorage").Shared.HatConfig)
local HatVisualService = {}

local function addPart(model, head, name, size, offset, color, shape)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Shape = shape or Enum.PartType.Block
	part.Anchored = false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.CFrame = head.CFrame * offset
	part.Parent = model
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = head
	weld.Part1 = part
	weld.Parent = part
end

local function createHat(model, head, id)
	if id == "common_cap" then
		addPart(model, head, "Cap", Vector3.new(0.35, 1.8, 1.8),
			CFrame.new(0, 0.72, 0) * CFrame.Angles(0, 0, math.pi / 2),
			Color3.fromRGB(56, 154, 232), Enum.PartType.Cylinder)
		addPart(model, head, "Brim", Vector3.new(1.7, 0.12, 0.7),
			CFrame.new(0, 0.57, -0.9), Color3.fromRGB(37, 112, 194))
	elseif id == "rare_crown" then
		addPart(model, head, "Band", Vector3.new(0.4, 1.85, 1.85),
			CFrame.new(0, 0.7, 0) * CFrame.Angles(0, 0, math.pi / 2),
			Color3.fromRGB(244, 190, 48), Enum.PartType.Cylinder)
		for index = 0, 4 do
			local angle = index * math.pi * 2 / 5
			addPart(model, head, "Point" .. index, Vector3.new(0.27, 0.48, 0.27),
				CFrame.new(math.cos(angle) * 0.65, 1.08, math.sin(angle) * 0.65),
				Color3.fromRGB(255, 217, 91))
		end
	end
end

local function update(player, character)
	if player.Character ~= character then return end
	local head = character:FindFirstChild("Head")
	if not head then return end
	local ok, slots = pcall(HttpService.JSONDecode, HttpService, player:GetAttribute("EquippedHats") or "[]")
	if not ok or type(slots) ~= "table" then return end
	for index = 1, 3 do
		local id = slots[index]
		local name = "EquippedHatVisual" .. index
		local old = character:FindFirstChild(name)
		if old and old:GetAttribute("HatId") == id then continue end
		if old then old:Destroy() end
		if HatConfig[id] then
			local model = Instance.new("Model")
			model.Name = name
			model:SetAttribute("HatId", id)
			model.Parent = character
			createHat(model, head, id)
		end
	end
end

function HatVisualService.start(player)
	player:GetAttributeChangedSignal("EquippedHats"):Connect(function()
		if player.Character then update(player, player.Character) end
	end)
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("Head")
		update(player, character)
	end)
	if player.Character then
		local character = player.Character
		task.spawn(function()
			character:WaitForChild("Head")
			update(player, character)
		end)
	end
end

return HatVisualService
