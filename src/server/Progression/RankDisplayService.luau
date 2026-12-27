local RankConfig = require(game:GetService("ReplicatedStorage").Shared.RankConfig)
local RankDisplayService = {}

local function update(player, billboard)
	local rank = RankConfig.forBoxes(player:GetAttribute("BoxesOpened") or 0)
	local label = billboard:FindFirstChild("Title")
	if label then
		label.Text = rank.Title .. "\n" .. player.DisplayName
		label.TextColor3 = rank.Color
	end
end

local function attach(player, character)
	if player.Character ~= character then return end
	local head = character:WaitForChild("Head", 10)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if player.Character ~= character or not head or not humanoid then return end
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local old = head:FindFirstChild("UnboxingRank")
	if old then old:Destroy() end
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "UnboxingRank"
	billboard.Size = UDim2.fromOffset(190, 48)
	billboard.StudsOffset = Vector3.new(0, 2.6, 0)
	billboard.MaxDistance = 65
	billboard.Adornee = head
	billboard.Parent = head
	local label = Instance.new("TextLabel")
	label.Name = "Title"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 15
	label.TextStrokeTransparency = 0.3
	label.TextWrapped = true
	label.Parent = billboard
	update(player, billboard)
end

function RankDisplayService.start(player)
	player.CharacterAdded:Connect(function(character)
		attach(player, character)
	end)
	player:GetAttributeChangedSignal("BoxesOpened"):Connect(function()
		local head = player.Character and player.Character:FindFirstChild("Head")
		local billboard = head and head:FindFirstChild("UnboxingRank")
		if billboard then update(player, billboard) end
	end)
	if player.Character then task.spawn(attach, player, player.Character) end
end

return RankDisplayService
