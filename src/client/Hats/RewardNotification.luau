local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local HatConfig = require(ReplicatedStorage.Shared.HatConfig)

local RewardNotification = {}

function RewardNotification.start(gui)
	local event = ReplicatedStorage:WaitForChild("HatReward")
	local queue = {}
	local showing = false
	local banner = Instance.new("TextLabel")
	banner.Name = "HatRewardNotice"
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, -90)
	banner.Size = UDim2.new(0.8, 0, 0, 58)
	banner.TextSize = 18
	banner.Font = Enum.Font.GothamBold
	banner.TextColor3 = Color3.new(1, 1, 1)
	banner.Visible = false
	banner.Parent = gui
	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(390, 58)
	constraint.Parent = banner
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = banner

	local function displayNext()
		if showing or #queue == 0 then return end
		showing = true
		local entry = table.remove(queue, 1)
		local definition = HatConfig[entry.id]
		banner.Text = ("Found %s  •  %s%s"):format(definition.Name, definition.Rarity,
			if entry.count > 1 then " ×" .. entry.count else "")
		banner.BackgroundColor3 = if definition.Rarity == "Rare"
			then Color3.fromRGB(132, 72, 194) else Color3.fromRGB(43, 126, 197)
		banner.Visible = true
		TweenService:Create(banner, TweenInfo.new(0.25), { Position = UDim2.new(0.5, 0, 0, 90) }):Play()
		task.delay(2.4, function()
			local exit = TweenService:Create(banner, TweenInfo.new(0.25), { Position = UDim2.new(0.5, 0, 0, -90) })
			exit:Play()
			exit.Completed:Wait()
			banner.Visible = false
			showing = false
			displayNext()
		end)
	end

	event.OnClientEvent:Connect(function(id)
		if not HatConfig[id] then return end
		local matching
		for _, entry in queue do
			if entry.id == id then matching = entry break end
		end
		if matching then
			matching.count += 1
		else
			table.insert(queue, { id = id, count = 1 })
		end
		displayNext()
	end)
end

return RewardNotification
