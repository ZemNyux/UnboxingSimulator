local RankConfig = require(game:GetService("ReplicatedStorage").Shared.RankConfig)
local RankBoardUI = {}

local function text(parent, name, value, size, position, color, alignment)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Size = size
	label.Position = position
	label.Font = Enum.Font.GothamBold
	label.Text = value
	label.TextColor3 = color
	label.TextSize = 28
	label.TextXAlignment = alignment
	label.Parent = parent
	return label
end

function RankBoardUI.start(player)
	local surface
	local rows = {}
	local function update()
		local current = RankConfig.forBoxes(player:GetAttribute("BoxesOpened") or 0)
		for rank, row in rows do
			row.BackgroundColor3 = if rank == current then Color3.fromRGB(53, 73, 106)
				else Color3.fromRGB(31, 41, 61)
		end
	end
	local function attach(board)
		if surface or not board:IsA("BasePart") then return end
		surface = Instance.new("SurfaceGui")
		surface.Name = "BoxesOpenedRanks"
		surface.Adornee = board
		surface.Face = Enum.NormalId.Back
		surface.CanvasSize = Vector2.new(1000, 1400)
		surface.LightInfluence = 0
		surface.Parent = board

		local background = Instance.new("Frame")
		background.Size = UDim2.fromScale(1, 1)
		background.BackgroundColor3 = Color3.fromRGB(21, 29, 44)
		background.Parent = surface
		text(background, "Heading", "BOXES OPENED", UDim2.new(1, -48, 0, 80),
			UDim2.fromOffset(24, 12), Color3.fromRGB(255, 226, 147), Enum.TextXAlignment.Center).TextSize = 48
		text(background, "RankColumn", "RANK", UDim2.fromOffset(690, 50),
			UDim2.fromOffset(42, 96), Color3.fromRGB(175, 192, 214), Enum.TextXAlignment.Left)
		text(background, "BoxesColumn", "BOXES", UDim2.fromOffset(220, 50),
			UDim2.fromOffset(740, 96), Color3.fromRGB(175, 192, 214), Enum.TextXAlignment.Right)

		for index, rank in RankConfig.Ranks do
			local row = Instance.new("Frame")
			row.Name = "Rank" .. index
			row.Size = UDim2.new(1, -48, 0, 58)
			row.Position = UDim2.fromOffset(24, 150 + (index - 1) * 61)
			row.BackgroundColor3 = Color3.fromRGB(31, 41, 61)
			row.Parent = background
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 8)
			corner.Parent = row
			text(row, "Title", rank.Title, UDim2.new(0.7, -24, 1, 0),
				UDim2.fromOffset(18, 0), rank.Color, Enum.TextXAlignment.Left)
			text(row, "Threshold", tostring(rank.Boxes), UDim2.new(0.25, -18, 1, 0),
				UDim2.new(0.75, 0, 0, 0), Color3.new(1, 1, 1), Enum.TextXAlignment.Right)
			rows[rank] = row
		end
		update()
	end

	local board = workspace:FindFirstChild("BoxesOpenedBoard")
	if board then attach(board) end
	workspace.ChildAdded:Connect(function(child)
		if child.Name == "BoxesOpenedBoard" then attach(child) end
	end)
	player:GetAttributeChangedSignal("BoxesOpened"):Connect(update)
end

return RankBoardUI
