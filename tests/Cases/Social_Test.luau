-- Contract: tag limits, mode voting, and what Curators may change.
return function(t)
	local CollectionService = game:GetService("CollectionService")
	local Services = game.ServerScriptService.Services
	local AnomalyService = require(Services.AnomalyService)
	local CuratorMenu = require(game.ReplicatedStorage.CuratorMenu)
	local CuratorService = require(Services.CuratorService)
	local MatchController = require(Services.MatchController)
	local Sightline = require(game.ServerScriptService.Sightline)
	local TagService = require(Services.TagService)
	local Transforms = require(game.ReplicatedStorage.Transforms)
	local expect = t.expect

	t.test("two tags per player, never twice on one exhibit", function()
		local list = { { player = "A", exhibitId = "X" } }
		expect.falsy(TagService.fits(list, "A", "X"))
		expect.truthy(TagService.fits(list, "B", "X"))
		expect.truthy(TagService.fits(list, "A", "Y"))
		table.insert(list, { player = "A", exhibitId = "Y" })
		expect.falsy(TagService.fits(list, "A", "Z"))
	end)

	t.test("mode vote: majority, then first choice, then Night Shift", function()
		local night, swap = { mode = "NightShift" }, { mode = "SwapShift" }
		expect.equal(MatchController.tallyModes({}), "NightShift")
		expect.equal(MatchController.tallyModes({ night, swap, swap }), "SwapShift")
		expect.equal(MatchController.tallyModes({ swap, night }), "SwapShift")
		expect.equal(MatchController.tallyModes({ night, swap }), "NightShift")
	end)

	local exhibits = CollectionService:GetTagged("Exhibit")
	local function optionsOf(model)
		local text = model:GetAttribute("CuratorOptions")
		return if text and text ~= "" then string.split(text, ",") else {}
	end

	t.test("Curators have at least 30 exhibits, and only allowed transforms", function()
		local count = 0
		for _, model in exhibits do
			local allowed = string.split(model:GetAttribute("AllowedTransforms"), ",")
			for _, id in optionsOf(model) do
				local item = CuratorMenu.get(id)
				expect.truthy(table.find(allowed, item.needs or item.transform))
			end
			count += if #optionsOf(model) > 0 then 1 else 0
		end
		expect.truthy(count >= 30)
	end)

	t.test("a turn that looks the same is not offered", function()
		local round = Instance.new("Model")
		local ball = Instance.new("Part")
		ball.Shape = Enum.PartType.Ball
		ball.Size = Vector3.one * 2
		ball.CFrame = CFrame.new(3, 4, 5)
		ball.Parent = round
		local before = CuratorService.look(round)
		round:PivotTo(round:GetPivot() * CFrame.Angles(0, math.pi / 2, 0))
		expect.equal(CuratorService.look(round), before)
		ball.Shape = Enum.PartType.Block
		ball.Size = Vector3.new(1, 2, 3)
		before = CuratorService.look(round)
		round:PivotTo(round:GetPivot() * CFrame.Angles(0, math.pi / 2, 0))
		expect.truthy(CuratorService.look(round) ~= before)
	end)

	t.test("each Toolkit transform is offered on a real exhibit", function()
		local count = {}
		for _, model in exhibits do
			for _, id in optionsOf(model) do
				if CuratorMenu.get(id).pass == "CuratorToolkit" then
					count[id] = (count[id] or 0) + 1
				end
			end
		end
		for _, id in { "Flicker", "Gaze", "Double", "Repaint", "Tilt", "Drift" } do
			if (count[id] or 0) < 6 then
				error(`{id} is offered on only {count[id] or 0} exhibits`)
			end
		end
	end)

	t.test("all six base transforms are offered somewhere, and swaps work both ways", function()
		local offered = {}
		for _, model in exhibits do
			for _, id in optionsOf(model) do
				if not CuratorMenu.get(id).pass then
					offered[CuratorMenu.get(id).transform] = true
				end
			end
			for _, id in string.split(model:GetAttribute("SwapWith") or "", ",") do
				if id ~= "" then
					local back = string.split(AnomalyService.find(id):GetAttribute("SwapWith"), ",")
					expect.truthy(table.find(back, model:GetAttribute("ExhibitId")))
				end
			end
		end
		expect.deepEqual(offered, { Rotate = true, Scale = true, Hide = true, Swap = true, Recolour = true, FacePlayer = true })
	end)

	t.test("paint must be visible without telling red from green", function()
		local model = Instance.new("Model")
		local part = Instance.new("Part")
		part.Color = Color3.new(0.8, 0.2, 0.2)
		part.Parent = model
		expect.truthy(CuratorService.paintChange(model, Color3.new(0.2, 0.8, 0.2)) < 0.1)
		expect.truthy(CuratorService.paintChange(model, Color3.new(0.2, 0.3, 0.9)) > 0.2)
	end)

	t.test("no Curator change blocks the walking path", function()
		for _, model in exhibits do
			for _, id in optionsOf(model) do
				if id == "Swap" then
					continue -- CuratorService.canSwap checks both places
				end
				local copy = model:Clone()
				CollectionService:RemoveTag(copy, "Exhibit")
				local row = CuratorMenu.transformFor(CuratorMenu.get(id), copy, nil, CuratorService.copyOffset(model))
				Transforms.get(row.type).apply(copy, row.params, { find = AnomalyService.find })
				local box, size = copy:GetBoundingBox()
				Transforms.get(row.type).revert(copy)
				copy:Destroy()
				for _, node in CollectionService:GetTagged("PathNode") do
					local offset = box:PointToObjectSpace(node.Position)
					local gap = offset - offset:Max(-size / 2):Min(size / 2)
					if gap.Magnitude < 1.5 then
						error(`{model.Name} {id} blocks {node.Name}`)
					end
				end
			end
		end
	end)

	t.test("every exhibit can be reached and tagged from somewhere", function()
		for _, model in exhibits do
			local centre = model:GetBoundingBox().Position
			local reachable = false
			for angle = 0, 345, 15 do
				for _, radius in { 4, 7, 10 } do
					local from = Vector3.new(centre.X + math.cos(math.rad(angle)) * radius, 4.5, centre.Z + math.sin(math.rad(angle)) * radius)
					reachable = reachable or (Sightline.distance(from, model) <= 14 and Sightline.isClear(from, model))
				end
			end
			if not reachable then
				error(model.Name)
			end
		end
	end)

	t.test("two changes apply together, refuse a repeat, and both revert", function()
		if #AnomalyService.changes() > 0 then
			error("run this in the Lobby or a normal loop") -- the match owns the gallery now
		end
		local a, b = AnomalyService.find("PH_Bench_01"), AnomalyService.find("GS_Plush_01")
		local lookA, lookB = CuratorService.look(a), CuratorService.look(b)
		local function change(exhibit, id, model)
			return { id = id, exhibit = exhibit, transform = CuratorMenu.transformFor(CuratorMenu.get(id), model), logName = "", reveal = "" }
		end
		expect.truthy(AnomalyService.apply(change("PH_Bench_01", "Turn90", a)))
		expect.falsy(AnomalyService.apply(change("PH_Bench_01", "Hide", a)))
		expect.truthy(AnomalyService.apply(change("GS_Plush_01", "Grow50", b)))
		expect.deepEqual(AnomalyService.targets(), { { "PH_Bench_01" }, { "GS_Plush_01" } })
		expect.truthy(CuratorService.look(a) ~= lookA and CuratorService.look(b) ~= lookB)
		AnomalyService.revert()
		expect.equal(CuratorService.look(a), lookA)
		expect.equal(CuratorService.look(b), lookB)
	end)
end
