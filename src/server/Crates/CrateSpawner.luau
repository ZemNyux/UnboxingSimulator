local Workspace = game:GetService("Workspace")
local Config = require(script.Parent.CrateConfig)
local random = Random.new()
local Spawner = {}
local diagnostics = {}

function Spawner.start(folder, register)
	task.spawn(function()
		local zone = Workspace:WaitForChild(Config.ZoneName)
		assert(zone:IsA("BasePart"), "CrateSpawnZone must be a Part")
		local slots = {}
		for index = 1, Config.MaxActive do
			slots[index] = { readyAt = 0 }
		end
		local nextSlotIndex = 1
		while folder.Parent do
			for _ = 1, Config.SpawnChecksPerTick do
				local slot = slots[nextSlotIndex]
				nextSlotIndex = nextSlotIndex % #slots + 1
				if slot.crate and not slot.crate.Parent then
					slot.crate = nil
					slot.readyAt = os.clock() + Config.RespawnDelay
				end
				if slot.crate or os.clock() < slot.readyAt then
					continue
				end
				local total = 0
				for _, definition in Config.Crates do
					total += definition.Weight
				end
				local roll = random:NextNumber(0, total)
				local definition = Config.Crates[#Config.Crates]
				for _, candidate in Config.Crates do
					roll -= candidate.Weight
					if roll <= 0 then
						definition = candidate
						break
					end
				end
				local counts = diagnostics[definition.Name] or { rolled = 0, placed = 0, failed = 0, failedAttempts = 0 }
				diagnostics[definition.Name] = counts
				counts.rolled += 1
				local placed = false
				local size = definition.Size
				local extentX = (zone.Size.X - size.X) / 2 - Config.Clearance
				local extentZ = (zone.Size.Z - size.Z) / 2 - Config.Clearance
				if extentX > 0 and extentZ > 0 then
				for _ = 1, Config.PlacementAttempts do
					counts.failedAttempts += 1
					local position = zone.CFrame:PointToWorldSpace(Vector3.new(
						random:NextNumber(-extentX, extentX), zone.Size.Y / 2,
						random:NextNumber(-extentZ, extentZ)
					))
					local rayParams = RaycastParams.new()
					rayParams.FilterDescendantsInstances = { zone, folder }
					local ground = Workspace:Raycast(position, Vector3.new(0, -zone.Size.Y, 0), rayParams)
					if not ground or ground.Normal.Y < 0.99 then
						continue
					end
					local supported = true
					for _, offset in { Vector3.new(-size.X/2, 0, -size.Z/2), Vector3.new(size.X/2, 0, -size.Z/2),
						Vector3.new(-size.X/2, 0, size.Z/2), Vector3.new(size.X/2, 0, size.Z/2) } do
						local corner = Workspace:Raycast(position + offset, Vector3.new(0, -zone.Size.Y, 0), rayParams)
						if not corner or math.abs(corner.Position.Y - ground.Position.Y) > 0.1 then
							supported = false
							break
						end
					end
					if not supported then
						continue
					end
					local center = ground.Position + Vector3.new(0, size.Y / 2 + 0.05, 0)
					local overlap = OverlapParams.new()
					overlap.FilterDescendantsInstances = { zone }
					local bounds = size + Vector3.new(Config.Clearance * 2, 0, Config.Clearance * 2)
					if #Workspace:GetPartBoundsInBox(CFrame.new(center), bounds, overlap) > 0 then
						continue
					end
					local crate = Instance.new("Part")
					crate.Name = definition.Name .. " Crate"
					crate.Size = size
					crate.Position = center
					crate.Anchored = true
					crate.CanCollide = false
					crate.CanTouch = false
					crate.CanQuery = true
					crate.Material = Enum.Material.WoodPlanks
					crate.Color = Color3.fromRGB(155, 105, 55)
					register(crate, definition)
					crate.Parent = folder
					slot.crate = crate
					placed = true
					counts.failedAttempts -= 1
					crate.Destroying:Connect(function()
						slot.crate = nil
						slot.readyAt = os.clock() + Config.RespawnDelay
					end)
					break
				end
				end
				if placed then counts.placed += 1 else counts.failed += 1 end
				if Config.Diagnostics then
					print(("[Crate spawn] %s rolled=%d placed=%d failedRolls=%d failedAttempts=%d")
						:format(definition.Name, counts.rolled, counts.placed, counts.failed, counts.failedAttempts))
				end
			end
			task.wait(Config.SpawnInterval)
		end
	end)
end

return Spawner
