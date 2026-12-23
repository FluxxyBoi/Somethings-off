--!strict
-- Door votes (GDD: Rules). A vote is cast by standing in a door zone, as seen by the server, and
-- locks at once. There is no vote remote.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage:WaitForChild("Types"))
local Zones = require(script.Parent.Parent:WaitForChild("Zones"))

local VoteService = {}

type Door = Types.Door
export type Vote = { player: any, door: Door }

local votes: { Vote } = {}

-- Majority door; a tie goes to the first voter's door; nil without votes.
function VoteService.tally(list: { Vote }): (Door?, number, number)
	local red, green = 0, 0
	for _, vote in list do
		if vote.door == "Red" then
			red += 1
		else
			green += 1
		end
	end
	local winner: Door? = nil
	if red > green then
		winner = "Red"
	elseif green > red then
		winner = "Green"
	elseif #list > 0 then
		winner = list[1].door
	end
	return winner, red, green
end

function VoteService.reset()
	votes = {}
end

function VoteService.voteOf(player: Player): Door?
	for _, vote in votes do
		if vote.player == player then
			return vote.door
		end
	end
	return nil
end

-- Records new votes and drops those of players who left. Returns the votes in casting order.
function VoteService.poll(participants: { Player }): { Vote }
	for index = #votes, 1, -1 do
		if not table.find(participants, votes[index].player) then
			table.remove(votes, index)
		end
	end
	for _, player in participants do
		if not VoteService.voteOf(player) then
			local door = Zones.door(player)
			if door then
				table.insert(votes, { player = player, door = door :: Door })
			end
		end
	end
	return votes
end

return VoteService
