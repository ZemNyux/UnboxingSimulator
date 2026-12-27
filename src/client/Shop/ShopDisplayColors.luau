local HttpService = game:GetService("HttpService")
local WeaponConfig = require(game:GetService("ReplicatedStorage").Shared.WeaponConfig)
local ShopDisplayColors = {}

local OWNED = Color3.fromRGB(38, 151, 217)
local UNOWNED = Color3.fromRGB(233, 103, 87)

function ShopDisplayColors.start(player)
	local shop
	local shopConnection
	local function ownedWeapons()
		local ok, value = pcall(HttpService.JSONDecode, HttpService, player:GetAttribute("OwnedWeapons") or "")
		return if ok and type(value) == "table" then value else {}
	end
	local function colorPart(piece, owned)
		if not piece:IsA("BasePart") or not piece.Parent or piece.Parent.Name ~= "ColorParts" then return end
		local case = piece.Parent.Parent
		if case and WeaponConfig.ById[case.Name] then
			piece.Color = if owned[case.Name] then OWNED else UNOWNED
		end
	end
	local function refresh()
		if not shop or not shop.Parent then return end
		local owned = ownedWeapons()
		local cases = shop:FindFirstChild("DisplayCases")
		if not cases then return end
		for _, case in cases:GetChildren() do
			local pieces = case:FindFirstChild("ColorParts")
			if pieces then
				for _, piece in pieces:GetChildren() do colorPart(piece, owned) end
			end
		end
	end
	local function attach(model)
		if shopConnection then shopConnection:Disconnect() shopConnection = nil end
		shop = model
		shopConnection = model.DescendantAdded:Connect(function(descendant)
			colorPart(descendant, ownedWeapons())
		end)
		refresh()
	end
	player:GetAttributeChangedSignal("OwnedWeapons"):Connect(refresh)
	workspace.ChildAdded:Connect(function(child)
		if child.Name == "WeaponShop" and child:IsA("Model") then attach(child) end
	end)
	local existing = workspace:FindFirstChild("WeaponShop")
	if existing and existing:IsA("Model") then attach(existing) end
end

return ShopDisplayColors
