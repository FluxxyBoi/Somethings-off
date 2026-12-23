--!strict
-- Clock, strike lamps, vote timer and the caption line.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Net = require(ReplicatedStorage:WaitForChild("Net"))

local HUDController = {}

local HOURS = { [0] = "12 AM", "1 AM", "2 AM", "3 AM", "4 AM", "5 AM", "6 AM" }
local LAMP_OFF, LAMP_ON = Color3.fromRGB(75, 72, 80), Color3.fromRGB(200, 45, 45)

local hud: any
local captionId = 0

function HUDController.clockText(correctLoops: number): string
	return HOURS[correctLoops] or HOURS[6]
end

-- Shows a caption; without `seconds` it stays until replaced or cleared with nil.
function HUDController.caption(message: string?, seconds: number?)
	captionId += 1
	local id = captionId
	hud.Caption.Text = message or ""
	hud.Caption.Visible = message ~= nil
	if message and seconds then
		task.delay(seconds, function()
			if captionId == id then
				hud.Caption.Visible = false
			end
		end)
	end
end

function HUDController.Init(_modules: { [string]: any })
	hud = (Players.LocalPlayer :: any):WaitForChild("PlayerGui"):WaitForChild("HUD")
end

function HUDController.Start()
	local timerEndsAt: number? = nil
	Net.onClient("StateUpdate", function(state)
		hud.Top.Visible = state.phase ~= "Lobby" and state.phase ~= "Results"
		hud.Top.Clock.Text = HUDController.clockText(state.correctLoops)
		for i = 1, 3 do
			local lit = i <= state.strikes
			local lamp = hud.Top.Strikes["Lamp" .. i]
			lamp.BackgroundColor3 = if lit then LAMP_ON else LAMP_OFF
			lamp.Text = if lit then "×" else "" -- a shape as well as a colour
		end
		timerEndsAt = if state.phase == "Vote" then state.timerEndsAt else nil
		hud.Timer.Visible = timerEndsAt ~= nil
	end)
	RunService.RenderStepped:Connect(function()
		if timerEndsAt then
			local left = math.max(0, math.ceil(timerEndsAt - Workspace:GetServerTimeNow()))
			hud.Timer.Text = `Vote now: {left}`
		end
	end)
end

return HUDController
