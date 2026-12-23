--!strict
-- The only caller of AnalyticsService (GDD: Analytics). Roblox drops events sent from Studio, so
-- there the calls are also kept in Telemetry.recent, for tests to read.

local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Telemetry = {}

-- In the order a new player meets them. The first vote and reveal happen in loop 1, before anyone
-- has a reason to tag, and logging a later step marks every earlier one as done. Never renumber.
Telemetry.STEPS = {
	"Spawned", "Card Closed", "First Vote", "First Reveal", "Loop 1 Done", "First Tag", "Shift Ended", "Play Again",
}

Telemetry.recent = {} :: { { player: string, name: string, value: number?, fields: { string } } }

local MAX_RECENT = 300
local FIELD_KEYS = { "CustomField01", "CustomField02", "CustomField03" }

local done: { [Player]: { [string]: boolean } } = {}

local function remember(player: Player, name: string, value: number?, fields: { string })
	if RunService:IsStudio() then
		table.insert(Telemetry.recent, { player = player.Name, name = name, value = value, fields = fields })
		if #Telemetry.recent > MAX_RECENT then
			table.remove(Telemetry.recent, 1)
		end
	end
end

local function send(callback: () -> ())
	local ok, err = pcall(callback)
	if not ok then
		warn(`[Telemetry] {err}`)
	end
end

-- Logs an onboarding step, once per player per session.
function Telemetry.step(player: Player, name: string)
	local number = assert(table.find(Telemetry.STEPS, name), `Unknown onboarding step "{name}"`)
	local steps = done[player]
	if not steps or steps[name] then
		return
	end
	if name == "First Tag" and not steps["Loop 1 Done"] then
		steps.tagWaiting = true -- a late joiner can tag first; sent once loop 1 is done
		return
	end
	steps[name] = true
	remember(player, name, number, {})
	send(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, number, name)
	end)
	if name == "Loop 1 Done" and steps.tagWaiting then
		Telemetry.step(player, "First Tag")
	end
end

-- Up to three fields, each "Label - value" so dashboard filters explain themselves.
function Telemetry.event(player: Player, name: string, value: number?, fields: { string })
	assert(#fields <= #FIELD_KEYS, "at most three custom fields")
	local custom = {}
	for index, text in fields do
		custom[(Enum.AnalyticsCustomFieldKeys :: any)[FIELD_KEYS[index]].Name] = text
	end
	remember(player, name, value, fields)
	send(function()
		AnalyticsService:LogCustomEvent(player, name, value or 1, custom)
	end)
end

-- Every Ticket earned or spent. `kind` is an AnalyticsEconomyTransactionType name.
function Telemetry.tickets(player: Player, change: number, balance: number, kind: string, source: string)
	remember(player, "tickets", change, { kind, source, tostring(balance) })
	local flow = if change > 0 then Enum.AnalyticsEconomyFlowType.Source else Enum.AnalyticsEconomyFlowType.Sink
	send(function()
		AnalyticsService:LogEconomyEvent(player, flow, "Tickets", math.abs(change), balance, kind, source)
	end)
end

function Telemetry.Start()
	local function onPlayer(player: Player)
		if not done[player] then
			done[player] = {}
			Telemetry.step(player, "Spawned")
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		done[player] = nil
	end)
end

return Telemetry
