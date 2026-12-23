--!strict
-- End-of-shift screen. M1 shows the outcome and Play again; M2 adds points, awards and mode vote.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Net = require(ReplicatedStorage:WaitForChild("Net"))

local ResultsController = {}

local gui: any
local HUDController: any

local function show(data: any)
	local panel = gui.Panel
	panel.Outcome.Text = if data.won then "Sunrise! You made it." else "You're fired!"
	panel.Summary.Text = `Reached {HUDController.clockText(data.correctLoops)} with {data.strikes} of 3 strikes`
	local accuracy = if data.yourVotes > 0 then math.round(100 * data.yourCorrect / data.yourVotes) else 0
	panel.Accuracy.Text = `Your calls: {data.yourCorrect} of {data.yourVotes} right ({accuracy}%)`
	panel.Missed.Text = if #data.missed > 0 then `Walked right past: {table.concat(data.missed, ", ")}` else ""
	panel.PlayAgain.Text = "Play again"
	panel.PlayAgain.Active = true
	gui.Enabled = true
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = panel.PlayAgain
	end
end

function ResultsController.Init(modules: { [string]: any })
	HUDController = modules.HUDController
	gui = (Players.LocalPlayer :: any):WaitForChild("PlayerGui"):WaitForChild("Results")
end

function ResultsController.Start()
	Net.onClient("ResultsData", show)
	Net.onClient("StateUpdate", function(state)
		if state.phase ~= "Results" then
			gui.Enabled = false
			if GuiService.SelectedObject == gui.Panel.PlayAgain then
				GuiService.SelectedObject = nil
			end
		end
	end)
	gui.Panel.PlayAgain.Activated:Connect(function()
		gui.Panel.PlayAgain.Text = "Starting..."
		Net.get("ModeVote"):FireServer("NightShift")
	end)
end

return ResultsController
