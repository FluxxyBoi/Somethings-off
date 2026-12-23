--!strict
-- Clock, strike lamps, timer, the caption line and a status line for anyone not walking.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Net = require(ReplicatedStorage:WaitForChild("Net"))

local HUDController = {}

local HOURS = { [0] = "12 AM", "1 AM", "2 AM", "3 AM", "4 AM", "5 AM", "6 AM" }
local LAMP_OFF = Color3.fromRGB(75, 72, 80)

local SettingsController: any
local hud: any
local toasts: any
local toastCount = 0
local captionId = 0

function HUDController.clockText(correctLoops: number): string
	return HOURS[correctLoops] or HOURS[6]
end

-- A short message at the side that never blocks anything: purchases, rewards, scares.
function HUDController.toast(message: string)
	local label = toasts.List.Template:Clone()
	label.Name = "Toast"
	label.Text = message
	label.Visible = true
	toastCount += 1
	label.LayoutOrder = toastCount
	label.Parent = toasts.List
	local shown = {}
	for _, child in toasts.List:GetChildren() do
		if child.Name == "Toast" then
			table.insert(shown, child)
		end
	end
	if #shown > 4 then
		table.sort(shown, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		shown[1]:Destroy()
	end
	task.delay(4, label.Destroy, label)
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

function HUDController.Init(modules: { [string]: any })
	SettingsController = modules.SettingsController
	local playerGui = (Players.LocalPlayer :: any):WaitForChild("PlayerGui")
	hud = playerGui:WaitForChild("HUD")
	toasts = playerGui:WaitForChild("Toasts")
end

function HUDController.Start()
	local timerEndsAt: number? = nil
	local curateTitle: string? = nil
	local latest: any = nil
	Net.onClient("Notice", HUDController.toast)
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
			lamp.BackgroundColor3 = if lit then SettingsController.badColor() else LAMP_OFF
			lamp.Text = if lit then "×" else "" -- a shape as well as a colour
		end
		local playing = state.phase ~= "Results" and state.phase ~= "ModeVote"
		hud.ShopButton.Visible, hud.LogButton.Visible = playing, playing -- the results screen has its own
		curateTitle = if state.phase == "Curate" then hud.Top.Clock.Text else nil
		timerEndsAt = if state.phase == "Vote" or state.phase == "Curate" then state.timerEndsAt else nil
		hud.Timer.Visible = timerEndsAt ~= nil and not curateTitle
		showStatus()
	end)
	Players.LocalPlayer:GetAttributeChangedSignal("Held"):Connect(showStatus)
	RunService.RenderStepped:Connect(function()
		if timerEndsAt then
			local left = math.max(0, math.ceil(timerEndsAt - Workspace:GetServerTimeNow()))
			if curateTitle then -- in the top box, because the Curator's menu covers the usual place
				hud.Top.Clock.Text = `{curateTitle}: {left}s`
			else
				hud.Timer.Text = `Vote now: {left}`
			end
		end
	end)
end

return HUDController
