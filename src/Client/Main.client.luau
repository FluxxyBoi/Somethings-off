--!strict
-- Client entry point.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = require(ReplicatedStorage:WaitForChild("Loader"))

Loader.boot(script.Parent:WaitForChild("Controllers"), {
	"SettingsController",
	"InputController",
	"AudioController",
	"HUDController",
	"MenuController",
	"TagController",
	"RevealController",
	"AnomalyFXController",
	"LampController",
	"CuratorController",
	"CctvController",
	"ScareController",
	"ResultsController",
	"ShopController",
	"NightPassController",
	"LogbookController",
	"CosmeticsController",
	"TutorialController",
})
print("[Client] controllers started")
