-- Contract: every enabled anomaly fits the real map, changes something visible from the path
-- within 25 studs, meets the GDD minimum change, and undoes itself exactly.
return function(t)
	local CollectionService = game:GetService("CollectionService")
	local AnomalyDefs = require(game.ReplicatedStorage.AnomalyDefs)
	local Transforms = require(game.ReplicatedStorage.Transforms)
	local expect = t.expect

	local exhibits = {}
	for _, model in CollectionService:GetTagged("Exhibit") do
		exhibits[model:GetAttribute("ExhibitId")] = model
	end
	local env = {
		find = function(id)
			return exhibits[id]
		end,
		props = game.ServerStorage.AnomalyProps,
	}

	-- Everything a player could see, for every exhibit, at full precision.
	local function fingerprint()
		local lines = {}
		for id, model in exhibits do
			local parts = {}
			for _, d in model:GetDescendants() do
				if d:IsA("BasePart") then
					local numbers = { d.CFrame:GetComponents() }
					for _, n in { d.Size.X, d.Size.Y, d.Size.Z, d.Color.R, d.Color.G, d.Color.B, d.Transparency } do
						table.insert(numbers, n)
					end
					for i, n in numbers do
						numbers[i] = string.format("%.9g", n)
					end
					table.insert(parts, d.Name .. table.concat(numbers, ",") .. tostring(d.CanCollide) .. tostring(d.CanQuery))
				end
			end
			table.sort(parts)
			lines[id] = table.concat(parts, ";") .. tostring(model:GetPivot()) .. model:GetScale() .. tostring(model:GetAttribute("Behaviour"))
		end
		return lines
	end

	t.test("every exhibit has a unique id and the GDD attributes", function()
		local count = 0
		for _ in exhibits do
			count += 1
		end
		expect.equal(count, #CollectionService:GetTagged("Exhibit"))
		for _, model in exhibits do
			expect.truthy(model:GetAttribute("Room"))
			expect.truthy(table.find({ "S", "M", "L" }, model:GetAttribute("SizeClass")))
			expect.equal(type(model:GetAttribute("AllowedTransforms")), "string")
			expect.equal(model.ModelStreamingMode, Enum.ModelStreamingMode.Persistent)
		end
	end)

	t.test("ids are unique and M1 has three anomalies in each of the four rooms", function()
		local seen, rooms = {}, {}
		for _, def in AnomalyDefs.all() do
			expect.falsy(seen[def.id])
			seen[def.id] = true
			rooms[def.room] = (rooms[def.room] or 0) + 1
		end
		for _, room in { "PortraitHall", "SculptureCourt", "NaturalHistory", "GiftShop" } do
			expect.truthy(rooms[room] >= 3)
		end
	end)

	for _, def in AnomalyDefs.all() do
		t.test(def.id .. " changes its exhibit and reverts exactly", function()
			local model = exhibits[def.exhibit]
			expect.truthy(model)
			expect.equal(model:GetAttribute("Room"), def.room)
			local transform = Transforms.get(def.transform.type)
			local before = fingerprint()
			transform.apply(model, def.transform.params, env)
			local during = fingerprint()
			transform.revert(model)
			local after = fingerprint()
			local changed = {}
			for id in before do
				if before[id] ~= during[id] then
					changed[id] = true
				end
				expect.equal(after[id], before[id])
			end
			local allowed = { [def.exhibit] = true }
			if def.transform.type == "Swap" then
				allowed[def.transform.params.with] = true
			end
			expect.deepEqual(changed, allowed)
		end)

		t.test(def.id .. " meets the minimum change", function()
			local params = def.transform.params
			if def.transform.type == "Scale" then
				expect.truthy(params.factor >= 1.25 or params.factor <= 0.75)
			elseif def.transform.type == "Rotate" then
				expect.truthy(math.abs(params.degrees) >= 45)
			end
			expect.truthy(def.difficulty >= 1 and def.difficulty <= 5 and def.logName ~= "" and def.reveal ~= "")
		end)

		t.test(def.id .. " is visible from the path within 25 studs", function()
			local model = exhibits[def.exhibit]
			local ray = RaycastParams.new()
			local characters = {}
			for _, player in game.Players:GetPlayers() do
				table.insert(characters, player.Character)
			end
			ray.FilterDescendantsInstances = characters
			local target = model:GetBoundingBox().Position
			local visible = false
			for _, node in CollectionService:GetTagged("PathNode") do
				local offset = target - node.Position
				if offset.Magnitude <= 25 then
					local hit = workspace:Raycast(node.Position, offset, ray)
					visible = visible or hit == nil or hit.Instance:IsDescendantOf(model)
				end
			end
			expect.truthy(visible)
		end)
	end
end
