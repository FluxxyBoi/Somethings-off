--!strict
-- Clock, strike lamps, timer, the caption line and a status line for anyone not walking.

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

-- What a player who is waiting, watching or done should know. nil hides the line.
local function statusText(state: any): string?
	local swap = state.mode == "SwapShift"
	if state.phase == "Curate" and state.role ~= "curator" then
		return `{state.curatorName or "The Curator"} is changing the gallery...`
	elseif state.phase ~= "Walk" and state.phase ~= "Vote" then
		return nil
	elseif state.role == "benched" then
		return "On a break. Move to rejoin."
	elseif state.role == "waiting" then
		return if swap then "You join on the next turn." else "You join on the next loop."
	elseif state.role == "ghost" then
		return "You're a ghost. Watch them look!"
	elseif Players.LocalPlayer:GetAttribute("Held") then
		return "Vote locked. Waiting for the others."
	elseif swap and state.phase == "Walk" then
		return `What did {state.curatorName or "the Curator"} change?`
	end
	return nil
end

function HUDController.Init(_modules: { [string]: any })
	hud = (Players.LocalPlayer :: any):WaitForChild("PlayerGui"):WaitForChild("HUD")
end

function HUDController.Start()
	local timerEndsAt: number? = nil
	local timerLabel = ""
	local latest: any = nil
	local function showStatus()
		local message = latest and statusText(latest)
		hud.Status.Text = message or ""
		hud.Status.Visible = message ~= nil
	end
	Net.onClient("StateUpdate", function(state)
		latest = state
		local swap = state.mode == "SwapShift"
		hud.Top.Visible = state.phase ~= "Lobby" and state.phase ~= "Results" and state.phase ~= "ModeVote"
		hud.Top.Clock.Text = if swap then `Turn {state.turn} of {state.turns}` else HUDController.clockText(state.correctLoops)
		hud.Top.Strikes.Visible = not swap
		for i = 1, 3 do
			local lit = i <= state.strikes
			local lamp = hud.Top.Strikes["Lamp" .. i]
			lamp.BackgroundColor3 = if lit then LAMP_ON else LAMP_OFF
			lamp.Text = if lit then "×" else "" -- a shape as well as a colour
		end
		timerLabel = if state.phase == "Curate" then "Curator" else "Vote now"
		timerEndsAt = if state.phase == "Vote" or state.phase == "Curate" then state.timerEndsAt else nil
		hud.Timer.Visible = timerEndsAt ~= nil
		showStatus()
	end)
	Players.LocalPlayer:GetAttributeChangedSignal("Held"):Connect(showStatus)
	RunService.RenderStepped:Connect(function()
		if timerEndsAt then
			local left = math.max(0, math.ceil(timerEndsAt - Workspace:GetServerTimeNow()))
			hud.Timer.Text = `{timerLabel}: {left}`
		end
	end)
end

return HUDController
