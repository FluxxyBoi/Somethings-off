-- Contract: wherever the server puts up to six players, they stand in that room, clear of walls,
-- and never inside a voting zone.
return function(t)
	local Config = require(game.ReplicatedStorage.Config)
	local Zones = require(game.ServerScriptService.Zones)
	local expect = t.expect
	local map = workspace.Map

	for _, spot in { "Airlock", "PortraitHall", "StaffRoom", "BreakRoom" } do
		t.test(spot .. " has room for every player", function()
			local params = OverlapParams.new()
			params.FilterType = Enum.RaycastFilterType.Include
			params.FilterDescendantsInstances = { map }
			for index = 1, Config.Server.maxPlayers do
				local at = Zones.standingCFrame(spot, index)
				expect.truthy(Zones.inBox(map.Zones[spot], at.Position))
				for _, part in workspace:GetPartBoundsInBox(at, Vector3.new(4, 4, 2), params) do
					if part.CanCollide then
						error(`{spot} player {index} overlaps {part:GetFullName()}`)
					end
				end
				for _, zone in map.DoorZones:GetChildren() do
					expect.falsy(Zones.inBox(zone, at.Position))
				end
			end
		end)
	end

	t.test("there is one voting zone per door, both inside the airlock", function()
		local doors = {}
		for _, zone in map.DoorZones:GetChildren() do
			doors[zone:GetAttribute("Door")] = true
			expect.truthy(Zones.inBox(map.Zones.Airlock, zone.Position))
		end
		expect.truthy(doors.Red and doors.Green)
	end)
end
