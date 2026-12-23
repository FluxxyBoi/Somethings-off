--!strict
-- Shows what guards wear at the moments that matter: door stamps as they vote, the Curator's reveal
-- effect, animated titles, and the VIP lounge rope that only lets VIPs through.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local ClientProfile = require(script.Parent.Parent:WaitForChild("ClientProfile"))
local CosmeticArt = require(script.Parent.Parent:WaitForChild("CosmeticArt"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local CosmeticsController = {}

local ShopController: any
local reveal: any
local voting = false
local linkShown = false -- "Get this effect", at most once per match
local linkKey: string? = nil

local function nearDoor(position: Vector3): boolean
	for _, zone in CollectionService:GetTagged(Config.Tag.DoorZone) do
		if ((zone :: BasePart).Position - position).Magnitude < 9 then
			return true
		end
	end
	return false
end

local function onHeld(player: Player)
	local id = player:GetAttribute("Wears_stamp")
	local head = player.Character and player.Character:FindFirstChild("Head") :: BasePart?
	if not voting or not player:GetAttribute(Config.Attribute.Held) or type(id) ~= "string" or not head or not nearDoor(head.Position) then
		return
	end
	-- In place, not on the guard: the server moves them on into the airlock.
	local spot = Ui.make("Part", workspace, {
		Name = "DoorStamp", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1,
		Size = Vector3.one * 0.2, Position = head.Position + Vector3.new(0, 2.5, 0),
	})
	local board = Ui.make("BillboardGui", spot, { Size = UDim2.fromScale(7, 2.6), MaxDistance = 70, LightInfluence = 0 })
	CosmeticArt.stamp(board, id, 34)
	task.delay(2.2, spot.Destroy, spot)
end

local function onReveal(data: any)
	reveal.GetEffect.Visible = false
	if not data.effect then
		return
	end
	CosmeticArt.reveal(reveal, data.effect)
	if data.effectBy ~= Players.LocalPlayer.UserId and not linkShown and ClientProfile.get() and not ClientProfile.owns(data.effect) then
		linkShown = true
		linkKey = data.effect
		reveal.GetEffect.Visible = true
	end
end

function CosmeticsController.Init(modules: { [string]: any })
	ShopController = modules.ShopController
	reveal = (Players.LocalPlayer :: any):WaitForChild("PlayerGui"):WaitForChild("Reveal")
end

function CosmeticsController.Start()
	Net.onClient("StateUpdate", function(state)
		voting = state.phase == "Walk" or state.phase == "Vote"
		if state.phase == "Results" then
			linkShown = false
		end
	end)
	Net.onClient("RevealData", onReveal)
	reveal.GetEffect.Activated:Connect(function()
		ShopController.open("Reveals", linkKey)
	end)

	local function watch(player: Player)
		player:GetAttributeChangedSignal(Config.Attribute.Held):Connect(function()
			onHeld(player)
		end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end

	local function openRope()
		if ClientProfile.hasPass("VIPNightGuard") then
			for _, part in CollectionService:GetTagged("VipRope") do
				(part :: BasePart).CanCollide = false
			end
		end
	end
	Players.LocalPlayer:GetAttributeChangedSignal("Pass_VIPNightGuard"):Connect(openRope)
	CollectionService:GetInstanceAddedSignal("VipRope"):Connect(openRope)
	openRope()

	local last = 0
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now - last < 0.1 then
			return
		end
		last = now
		for _, player in Players:GetPlayers() do
			local head = player.Character and player.Character:FindFirstChild("Head")
			local tag = head and head:FindFirstChild("GuardTag")
			local title = tag and tag:GetAttribute("Animated") and tag:FindFirstChild("Title") :: TextLabel?
			if title then
				title.TextColor3 = Color3.fromHSV(0.09 + 0.05 * math.sin(now * 1.5), 0.45 + 0.25 * math.sin(now * 2), 1)
			end
		end
	end)
end

return CosmeticsController
