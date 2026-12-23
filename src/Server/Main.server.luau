--!strict
-- Server entry point. Order matters: services listed earlier are ready for those listed later.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = require(ReplicatedStorage:WaitForChild("Loader"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))

Net.createRemotes()

Loader.boot(script.Parent:WaitForChild("Services"), {
	"LiveConfig",
	"Telemetry",
	"ProfileService",
	"MonetizationService",
	"NightPassService",
	"ShopService",
	"ScoreService",
	"SocialWrapper",
	"ProgressService",
	"DailyService",
	"AnomalyService",
	"ShiftDirector",
	"TagService",
	"VoteService",
	"CuratorService",
	"ScareService",
	"MatchController",
})
print("[Server] services started")
