--!strict
-- Client entry point.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = require(ReplicatedStorage:WaitForChild("Loader"))

Loader.boot(script.Parent:WaitForChild("Controllers"), {
	"SettingsController",
	"InputController",
	"AudioController",
	"HUDController",
	"TagController",
	"RevealController",
	"AnomalyFXController",
	"CuratorController",
	"CctvController",
	"ScareController",
	"ResultsController",
	"ShopController",
	"NightPassController",
	"LogbookController",
	"TutorialController",
})
print("[Client] controllers started")
