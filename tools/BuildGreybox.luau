--!nonstrict
-- Builds Wing 1 into Workspace.Map (GDD: Wing 1 map layout). Edit mode only.
-- Rerunning replaces what it built before, so do not hand-edit its parts.
-- Meshes come from ServerStorage.Kit (art/build_kit.py). Each is stretched to the size given here;
-- a missing one falls back to a plain part, so the map always builds and plays.
-- Run: require(game.ServerStorage.DevTools.BuildGreybox:Clone())()
--
-- Plan (x right, z down; one loop, clockwise from Portrait Hall):
--   Break Room  Staff Room | Portrait Hall  -> Sculpture Court
--   Airlock  ------------> |                        v
--   Decision Hall  <------ | Gift Shop      <- Natural History

local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")

local WALL_HEIGHT, DOOR_HEIGHT = 14, 10
local SKYLIGHT = { x1 = 94, x2 = 106, z1 = 11, z2 = 19, top = 17 } -- the opening in Sculpture Court's ceiling

local ROOMS = {
	StaffRoom = { x1 = 20, x2 = 40, z1 = -2, z2 = 18, color = Color3.fromRGB(120, 110, 95) },
	BreakRoom = { x1 = 0, x2 = 20, z1 = -2, z2 = 18, color = Color3.fromRGB(110, 115, 105) },
	PortraitHall = { x1 = 40, x2 = 80, z1 = 0, z2 = 30, color = Color3.fromRGB(110, 35, 50) },
	SculptureCourt = { x1 = 80, x2 = 120, z1 = 0, z2 = 30, color = Color3.fromRGB(95, 125, 160) },
	NaturalHistory = { x1 = 80, x2 = 120, z1 = 30, z2 = 60, color = Color3.fromRGB(80, 110, 65) },
	GiftShop = { x1 = 40, x2 = 80, z1 = 30, z2 = 60, color = Color3.fromRGB(205, 145, 60) },
	DecisionHall = { x1 = 10, x2 = 40, z1 = 30, z2 = 50, color = Color3.fromRGB(90, 85, 95) },
	Airlock = { x1 = 0, x2 = 40, z1 = 18, z2 = 30, color = Color3.fromRGB(70, 75, 85) },
}

local RED, GREEN = Color3.fromRGB(200, 45, 45), Color3.fromRGB(45, 160, 80)
local GOLD, WOOD = Color3.fromRGB(205, 165, 70), Color3.fromRGB(120, 80, 50)
local MARBLE, CREAM = Color3.fromRGB(215, 215, 220), Color3.fromRGB(235, 225, 205)
local DARK = Color3.fromRGB(45, 45, 50)
local MATERIALS = { { GOLD, Enum.Material.Metal }, { WOOD, Enum.Material.Wood }, { MARBLE, Enum.Material.Marble } }
local FLOORS = {
	PortraitHall = Enum.Material.WoodPlanks, GiftShop = Enum.Material.WoodPlanks, SculptureCourt = Enum.Material.CeramicTiles,
	NaturalHistory = Enum.Material.Fabric, Airlock = Enum.Material.Marble, DecisionHall = Enum.Material.Marble,
}

-- Night look per room. Walls and ceilings are dark enough for lamp light to fall off into black.
-- lamp = the ceiling light { brightness, range, colour }; without one the fitting is there but dead.
local WARM, SICK, COLD = Color3.fromRGB(255, 205, 150), Color3.fromRGB(205, 225, 175), Color3.fromRGB(165, 190, 215)
local LOOK = {
	StaffRoom = { wall = Color3.fromRGB(104, 90, 74), ceiling = Color3.fromRGB(80, 72, 64), lamp = { 1.6, 28, WARM } }, -- the one safe room
	BreakRoom = { wall = Color3.fromRGB(88, 88, 78), ceiling = Color3.fromRGB(72, 70, 64), lamp = { 0.9, 24, WARM } },
	PortraitHall = { wall = Color3.fromRGB(88, 60, 56), ceiling = Color3.fromRGB(58, 54, 52) },
	SculptureCourt = { wall = Color3.fromRGB(66, 68, 74), ceiling = Color3.fromRGB(54, 54, 58) },
	NaturalHistory = { wall = Color3.fromRGB(66, 72, 58), ceiling = Color3.fromRGB(50, 52, 46) },
	GiftShop = { wall = Color3.fromRGB(96, 78, 54), ceiling = Color3.fromRGB(62, 56, 48), lamp = { 0.55, 24, SICK } },
	DecisionHall = { wall = Color3.fromRGB(60, 58, 64), ceiling = Color3.fromRGB(44, 44, 48) },
	Airlock = { wall = Color3.fromRGB(62, 68, 76), ceiling = Color3.fromRGB(50, 52, 56), lamp = { 0.4, 20, COLD } },
}

return function()
	local map = workspace.Map

	local function clear(folder)
		folder:ClearAllChildren()
		return folder
	end
	local function ensure(parent, name)
		local folder = parent:FindFirstChild(name)
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = name
			folder.Parent = parent
		end
		return clear(folder)
	end

	local function part(parent, name, size, cframe, color, props)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Size = size
		p.CFrame = if typeof(cframe) == "Vector3" then CFrame.new(cframe) else cframe
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		for _, row in MATERIALS do
			if row[1] == color then
				p.Material = row[2]
			end
		end
		for key, value in props or {} do
			p[key] = value
		end
		p.Parent = parent
		return p
	end

	local kit = ServerStorage:FindFirstChild("Kit")
	local function has(meshName)
		return kit ~= nil and kit:FindFirstChild("Kit_" .. meshName) ~= nil
	end
	-- A part that looks like a kit mesh. `props.Shape` only matters for the fallback.
	local function mesh(parent, name, meshName, size, cframe, color, props)
		local plain = part(nil, name, size, cframe, color, props)
		if has(meshName) then
			local p = kit["Kit_" .. meshName]:Clone()
			p:ClearAllChildren()
			for _, key in { "Name", "Anchored", "Size", "CFrame", "Color", "Material", "Transparency", "CanCollide", "CanQuery", "CanTouch" } do
				p[key] = plain[key]
			end
			p.CFrame *= CFrame.Angles(0, math.pi, 0) -- the importer turns every mesh half a turn
			plain = p
		end
		plain.Parent = parent
		return plain
	end

	local function sign(p, face, text, color)
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBold
		label.TextScaled = true
		label.TextColor3 = color or Color3.new(1, 1, 1)
		label.Text = text
		label.Parent = gui
		gui.Parent = p
	end

	-- Structure ---------------------------------------------------------------------------------
	for name, r in ROOMS do
		local structure = clear(map[name].Structure)
		clear(map[name].Exhibits)
		clear(map[name].Lights)
		local w, d = r.x2 - r.x1, r.z2 - r.z1
		local cx, cz = (r.x1 + r.x2) / 2, (r.z1 + r.z2) / 2
		part(structure, "Floor", Vector3.new(w, 1, d), Vector3.new(cx, -0.5, cz), r.color:Lerp(DARK, 0.45), { Material = FLOORS[name] or Enum.Material.Concrete })
		local function ceiling(x1, x2, z1, z2)
			part(structure, "Ceiling", Vector3.new(x2 - x1, 1, z2 - z1), Vector3.new((x1 + x2) / 2, WALL_HEIGHT + 0.5, (z1 + z2) / 2), LOOK[name].ceiling, { Material = Enum.Material.Plaster })
		end
		if name == "SculptureCourt" then -- leaves a real hole for the skylight
			ceiling(r.x1, SKYLIGHT.x1, r.z1, r.z2)
			ceiling(SKYLIGHT.x2, r.x2, r.z1, r.z2)
			ceiling(SKYLIGHT.x1, SKYLIGHT.x2, r.z1, SKYLIGHT.z1)
			ceiling(SKYLIGHT.x1, SKYLIGHT.x2, SKYLIGHT.z2, r.z2)
		else
			ceiling(r.x1, r.x2, r.z1, r.z2)
		end
	end

	-- A wall along x or z at a fixed coordinate, with door gaps { from, to }.
	local function wall(room, axis, at, from, to, gaps)
		local structure = map[room].Structure
		local color = LOOK[room].wall
		local function piece(a, b, y1, y2)
			if b - a > 0.01 then
				local mid, length, height = (a + b) / 2, b - a, y2 - y1
				local size = if axis == "x" then Vector3.new(length, height, 1) else Vector3.new(1, height, length)
				local pos = if axis == "x" then Vector3.new(mid, (y1 + y2) / 2, at) else Vector3.new(at, (y1 + y2) / 2, mid)
				part(structure, "Wall", size, pos, color, { Material = Enum.Material.Plaster })
				local function trim(y, thick, tall)
					local along = if axis == "x" then Vector3.new(length, tall, thick) else Vector3.new(thick, tall, length)
					part(structure, "Trim", along, Vector3.new(pos.X, y, pos.Z), ROOMS[room].color:Lerp(DARK, 0.6), { Material = Enum.Material.Wood, CanCollide = false })
				end
				if y1 == 0 then
					trim(0.45, 1.3, 0.9)
				end
				trim(WALL_HEIGHT - 0.3, 1.4, 0.6)
			end
		end
		local cursor = from
		for _, gap in gaps or {} do
			piece(cursor, gap[1], 0, WALL_HEIGHT)
			piece(gap[1], gap[2], DOOR_HEIGHT, WALL_HEIGHT)
			cursor = gap[2]
		end
		piece(cursor, to, 0, WALL_HEIGHT)
	end
	wall("PortraitHall", "z", 40, -2, 30, { { 4, 10 }, { 20, 28 } })
	wall("GiftShop", "z", 40, 30, 60, { { 36, 44 } })
	wall("SculptureCourt", "z", 80, 0, 30, { { 10, 20 } })
	wall("NaturalHistory", "z", 80, 30, 60, { { 40, 50 } })
	wall("SculptureCourt", "z", 120, 0, 30)
	wall("NaturalHistory", "z", 120, 30, 60)
	wall("PortraitHall", "x", 0, 40, 80)
	wall("SculptureCourt", "x", 0, 80, 120)
	wall("PortraitHall", "x", 30, 40, 80)
	wall("NaturalHistory", "x", 30, 80, 120, { { 105, 115 } })
	wall("GiftShop", "x", 60, 40, 80)
	wall("NaturalHistory", "x", 60, 80, 120)
	wall("DecisionHall", "x", 30, 0, 40, { { 14, 22 }, { 28, 36 } })
	wall("DecisionHall", "z", 10, 30, 50)
	wall("DecisionHall", "x", 50, 10, 40)
	wall("Airlock", "z", 0, -2, 30)
	wall("Airlock", "x", 18, 0, 40)
	wall("StaffRoom", "x", -2, 0, 40)
	wall("BreakRoom", "z", 20, -2, 18, { { 10, 16 } })

	-- Doors, zones, spots, path -----------------------------------------------------------------
	local doors = ensure(map, "Doors")
	local shutter = Color3.fromRGB(95, 100, 110)
	part(doors, "StaffDoor", Vector3.new(0.8, DOOR_HEIGHT, 6), Vector3.new(40, 5, 7), shutter)
	part(doors, "AirlockExit", Vector3.new(0.8, DOOR_HEIGHT, 8), Vector3.new(40, 5, 24), shutter)
	part(doors, "RedDoor", Vector3.new(8, DOOR_HEIGHT, 0.8), Vector3.new(18, 5, 30), RED)
	part(doors, "GreenDoor", Vector3.new(8, DOOR_HEIGHT, 0.8), Vector3.new(32, 5, 30), GREEN)

	local decision = map.DecisionHall.Structure
	for _, d in { { 18, RED, "× REPORT" }, { 32, GREEN, "✓ ALL CLEAR" } } do
		local x, color = d[1], d[2]
		sign(part(decision, "DoorSign", Vector3.new(9, 2.6, 0.3), Vector3.new(x, 11.8, 30.7), color), Enum.NormalId.Back, d[3])
		for _, side in { -4.3, 4.3 } do
			part(decision, "DoorFrame", Vector3.new(0.6, DOOR_HEIGHT, 1.4), Vector3.new(x + side, 5, 30), color, { Material = Enum.Material.Neon })
		end
		part(decision, "DoorMat", Vector3.new(8, 0.1, 5), Vector3.new(x, 0.05, 33.5), color)
	end

	local invisible = { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
	local doorZones = clear(map.DoorZones)
	for _, d in { { "Red", 18 }, { "Green", 32 } } do
		local zone = part(doorZones, d[1] .. "Zone", Vector3.new(8, 12, 4), Vector3.new(d[2], 5, 26.5), RED, invisible)
		zone:SetAttribute("Door", d[1])
		CollectionService:AddTag(zone, "DoorZone")
	end
	local zones = ensure(map, "Zones")
	for name, r in ROOMS do
		part(zones, name, Vector3.new(r.x2 - r.x1, WALL_HEIGHT + 4, r.z2 - r.z1),
			Vector3.new((r.x1 + r.x2) / 2, WALL_HEIGHT / 2, (r.z1 + r.z2) / 2), r.color, invisible)
	end

	local spots = ensure(map, "Spots")
	part(spots, "Airlock", Vector3.one, CFrame.lookAt(Vector3.new(23, 3, 21), Vector3.new(40, 3, 21)), RED, invisible)
	part(spots, "PortraitHall", Vector3.one, CFrame.lookAt(Vector3.new(46, 3, 13), Vector3.new(80, 3, 13)), RED, invisible)
	part(spots, "BreakRoom", Vector3.one, CFrame.lookAt(Vector3.new(4, 3, 4), Vector3.new(20, 3, 4)), RED, invisible)
	part(spots, "StaffRoom", Vector3.one, CFrame.lookAt(Vector3.new(30, 3, 7), Vector3.new(40, 3, 7)), RED, invisible)

	-- CCTV: one high corner camera per room, for players waiting to join.
	local cameras = ensure(map, "Cameras")
	for i, name in { "PortraitHall", "SculptureCourt", "NaturalHistory", "GiftShop", "DecisionHall" } do
		local r = ROOMS[name]
		local from = Vector3.new(r.x1 + 3, WALL_HEIGHT - 2, r.z1 + 3)
		local camera = part(cameras, name, Vector3.one, CFrame.lookAt(from, Vector3.new((r.x1 + r.x2) / 2 + 4, 2, (r.z1 + r.z2) / 2 + 3)), RED, invisible)
		camera:SetAttribute("Order", i)
	end

	local nodes = clear(map.PathNodes)
	for order, at in {
		{ 34, 7 }, { 46, 11 }, { 60, 11 }, { 72, 14 }, { 86, 15 }, { 98, 15 }, { 109, 17 }, { 110, 30 },
		{ 110, 42 }, { 108, 53 }, { 96, 53 }, { 86, 47 }, { 74, 45 }, { 60, 43 }, { 47, 40 }, { 36, 40 },
	} do
		local node = part(nodes, string.format("Node%02d", order), Vector3.one, Vector3.new(at[1], 4.5, at[2]), GOLD, invisible)
		node:SetAttribute("Order", order)
		CollectionService:AddTag(node, "PathNode")
	end

	-- Exhibits ----------------------------------------------------------------------------------
	-- build(model, origin) adds parts; the pivot becomes `origin`.
	local function exhibit(room, id, sizeClass, allowed, origin, build)
		local model = Instance.new("Model")
		model.Name = id
		model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		build(model, origin)
		model.WorldPivot = origin
		model:SetAttribute("ExhibitId", id)
		model:SetAttribute("Room", room)
		model:SetAttribute("SizeClass", sizeClass)
		model:SetAttribute("AllowedTransforms", allowed)
		CollectionService:AddTag(model, "Exhibit")
		model.Parent = map[room].Exhibits
		return model
	end
	local PROP = "Rotate,Swap,Scale,Recolour,Hide"
	local STATUE = PROP .. ",FacePlayer"
	local ball = { Shape = Enum.PartType.Ball }

	-- Paintings: a composition that is clearly different upside down, and different per frame.
	local PALETTE = {
		Color3.fromRGB(190, 90, 60), Color3.fromRGB(70, 110, 140), Color3.fromRGB(210, 170, 80),
		Color3.fromRGB(90, 130, 90), Color3.fromRGB(140, 90, 150), Color3.fromRGB(200, 130, 140),
	}
	local hidden = { Transparency = 1, CanCollide = false, CanQuery = false } -- spare parts for Variant
	-- Sombre oil portraits in low relief: long pale faces, sunken eyes, near-black clothes. Each has
	-- its own background, coat, hair and age, so swaps stay noticeable. Transforms use the part names.
	local OILS = {
		Color3.fromRGB(98, 74, 44), Color3.fromRGB(52, 72, 62), Color3.fromRGB(104, 44, 38),
		Color3.fromRGB(62, 74, 92), Color3.fromRGB(122, 104, 66), Color3.fromRGB(78, 56, 80),
	}
	local COATS = {
		Color3.fromRGB(34, 30, 34), Color3.fromRGB(72, 26, 28), Color3.fromRGB(30, 44, 40),
		Color3.fromRGB(88, 78, 62), Color3.fromRGB(36, 42, 62),
	}
	local function ellipsoid(parent, name, size, cframe, color, props)
		local p = part(parent, name, size, cframe, color, props)
		local round = Instance.new("SpecialMesh")
		round.MeshType = Enum.MeshType.Sphere
		round.Parent = p
		return p
	end
	local function painting(m, o, i)
		local function at(x, y, depth)
			return o * CFrame.new(x, y, -depth)
		end
		local function oval(...)
			return ellipsoid(m, ...)
		end
		local sky = OILS[(i - 1) % 6 + 1]
		local coat = COATS[(i * 2) % 5 + 1]
		local x = (i % 3 - 1) * 0.22
		local gaunt = 1.12 + (i * 5 % 4) * 0.09 -- face width
		local skin = Color3.fromRGB(196, 184, 160):Lerp(Color3.fromRGB(128, 104, 84), i % 4 / 3)
		part(m, "Backing", Vector3.new(3.4, 4.4, 0.1), at(0, 0, 0.12), DARK)
		if has("Frame") then
			-- Its outline has a hole that collision shapes would fill, so clicks and rays skip it.
			mesh(m, "Frame", "Frame", Vector3.new(4.15, 5.15, 0.42), at(0, 0, 0.12), GOLD, { CanQuery = false })
		else
			for _, side in { -1, 1 } do
				part(m, "Frame", Vector3.new(0.35, 5, 0.4), at(side * 1.85, 0, 0.1), GOLD)
				part(m, "Frame", Vector3.new(4.05, 0.35, 0.4), at(0, side * 2.35, 0.1), GOLD)
			end
		end
		part(m, "Canvas", Vector3.new(3.4, 4.4, 0.1), at(0, 0, 0.2), sky, { Material = Enum.Material.Fabric })
		part(m, "Ground", Vector3.new(3.4, 0.9, 0.06), at(0, -1.75, 0.24), sky:Lerp(DARK, 0.65), { Material = Enum.Material.Fabric })
		oval("Body", Vector3.new(2.5 + i % 3 * 0.15, 1.9, 0.5), at(x, -1.2, 0.3), coat, { Material = Enum.Material.Fabric })
		oval("Neck", Vector3.new(0.5, 0.8, 0.3), at(x, -0.3, 0.38), skin:Lerp(DARK, 0.3))
		part(m, "Collar", Vector3.new(0.62, 0.16, 0.12), at(x, -0.42, 0.52), if i % 2 == 0 then Color3.fromRGB(176, 168, 148) else coat:Lerp(GOLD, 0.35))
		mesh(m, "Head", "MannequinHead", Vector3.new(gaunt, 1.85, 0.5), at(x, 0.62, 0.4), skin)
		local style = ({ { "Hair1", 1.62, 1.35, 1.12 }, { "Hair2", 1.6, 0.9, 1.68 }, { "Hair3", 1.6, 1.3, 1.1 }, { "Hair4", 1.2, 0.55, 1.75 } })[(i * 3) % 4 + 1]
		if has("Hair1") then
			local color = if style[1] == "Hair4" then GOLD:Lerp(DARK, 0.35) elseif style[1] == "Hair2" then Color3.fromRGB(26, 24, 26) else Color3.fromRGB(30, 24, 24):Lerp(Color3.fromRGB(150, 144, 134), i % 5 / 4)
			mesh(m, "Hair", style[1], Vector3.new(style[2] * gaunt / 1.25, style[3], 0.16), at(x, style[4], 0.42), color)
		end
		mesh(m, "Nose", "Nose", Vector3.new(0.2, 0.5, 0.22), at(x, 0.5, 0.66), skin:Lerp(DARK, 0.12))
		-- The mouth is a little too wide, and wider on some than on others.
		oval("Mouth", Vector3.new(0.42 + i % 4 * 0.1, 0.07, 0.08), at(x, 0.08, 0.62), Color3.fromRGB(40, 20, 20))
		for _, side in { -1, 1 } do
			local ex, ey = x + side * gaunt * 0.235, 0.82
			oval("Socket", Vector3.new(0.4, 0.52, 0.12), at(ex, ey - 0.02, 0.62), Color3.fromRGB(22, 16, 16))
			oval("Eye", Vector3.new(0.22, 0.13, 0.1), at(ex, ey, 0.67), Color3.fromRGB(206, 196, 160))
			oval("Pupil", Vector3.new(0.07, 0.1, 0.08), at(ex, ey, 0.71), Color3.fromRGB(8, 6, 6))
			oval("Lid", Vector3.new(0.42, 0.5, 0.14), at(ex, ey - 0.02, 0.67), skin, hidden)
			oval("Lid", Vector3.new(0.38, 0.05, 0.08), at(ex, ey - 0.08, 0.73), Color3.fromRGB(22, 16, 16), hidden)
			if i % 4 == 1 then -- old paint has run
				part(m, "Run", Vector3.new(0.05, 0.5 + side * 0.14, 0.03), at(ex + side * 0.03, 0.4 - side * 0.05, 0.64), Color3.fromRGB(26, 20, 20))
			end
		end
	end
	for i = 1, 12 do
		local north = i <= 6
		local column = if north then i else 13 - i
		local pos = Vector3.new(39.5 + column * 6, 6, if north then 0.8 else 29.2)
		local origin = CFrame.lookAt(pos, pos + Vector3.new(0, 0, if north then 1 else -1))
		exhibit("PortraitHall", string.format("PH_Portrait_%02d", i), "M", PROP, origin, function(m, o)
			painting(m, o, i)
		end)
	end
	for _, model in map.PortraitHall.Exhibits:GetChildren() do
		model:SetAttribute("Mount", "Wall") -- Curators turn wall pieces on the wall, not off it
	end
	exhibit("PortraitHall", "PH_Bench_01", "M", PROP, CFrame.new(60, 0, 18), function(m, o)
		mesh(m, "Seat", "BenchSeat", Vector3.new(8, 0.6, 2.4), o * CFrame.new(0, 1.7, 0), WOOD, { Material = Enum.Material.Leather })
		for _, x in { -3.2, 3.2 } do
			mesh(m, "Leg", "BenchLeg", Vector3.new(0.6, 1.4, 2), o * CFrame.new(x, 0.7, 0), DARK)
		end
	end)
	exhibit("PortraitHall", "PH_Clock_01", "S", PROP, CFrame.lookAt(Vector3.new(79.2, 9, 5), Vector3.new(0, 9, 5)), function(m, o)
		part(m, "Face", Vector3.new(0.4, 3, 3), o * CFrame.Angles(0, math.rad(90), 0), CREAM, { Shape = Enum.PartType.Cylinder })
		if has("ClockRim") then
			mesh(m, "Rim", "ClockRim", Vector3.new(3.3, 3.3, 0.34), o * CFrame.new(0, 0, -0.17), DARK, { CanQuery = false })
		end
		part(m, "HourHand", Vector3.new(0.2, 0.9, 0.1), o * CFrame.new(0, 0.4, -0.25), DARK)
		part(m, "MinuteHand", Vector3.new(1.3, 0.12, 0.1), o * CFrame.new(0.6, 0, -0.25), DARK)
		part(m, "SecondHand", Vector3.new(0.08, 1.3, 0.06), o * CFrame.new(0, 0.55, -0.32), RED)
	end)
	local clock = map.PortraitHall.Exhibits.PH_Clock_01
	clock:SetAttribute("Mount", "Wall")
	clock:SetAttribute("Idle", "Clock") -- always runs; see AnomalyFXController

	local function rope(room, id, origin)
		exhibit(room, id, "M", PROP, origin, function(m, o)
			for _, x in { -3, 0, 3 } do
				mesh(m, "Post", "RopePost", Vector3.new(0.8, 3, 0.8), o * CFrame.new(x, 1.5, 0), GOLD)
			end
			for _, x in { -1.5, 1.5 } do
				mesh(m, "Rope", "RopeSag", Vector3.new(2.8, 0.75, 0.28), o * CFrame.new(x, 2.35, 0), Color3.fromRGB(150, 25, 45))
			end
		end)
	end
	rope("PortraitHall", "PH_Rope_01", CFrame.new(51, 0, 4))
	rope("SculptureCourt", "SC_Rope_01", CFrame.new(98, 0, 8.5))

	-- Statues: a shared body, with a different pose piece so each has its own silhouette.
	local function statue(m, o, i)
		local tint = MARBLE:Lerp(Color3.fromRGB(150, 160, 175), (i % 3) * 0.25)
		local marble = { Material = Enum.Material.SmoothPlastic } -- real marble veins hide the faces
		mesh(m, "Body", "StatueBody" .. i % 3 + 1, Vector3.new(1.5, 2.6, 0.95), o * CFrame.new(0, 1.3, 0), tint, marble)
		mesh(m, "Head", "StatueHead", Vector3.one * 1.2, o * CFrame.new(0, 3.2, 0), tint, { Shape = Enum.PartType.Ball, Material = Enum.Material.SmoothPlastic })
		mesh(m, "Nose", "Nose", Vector3.new(0.22, 0.25, 0.35), o * CFrame.new(0, 3.15, -0.6), tint, marble)
		for _, side in { -0.25, 0.25 } do
			part(m, "Eye", Vector3.one * 0.2, o * CFrame.new(side, 3.4, -0.5), tint, ball) -- blank stone eyes
			-- A heavy brow over the mesh's thin one, which reads as sunglasses. Named Eye so it turns with the head.
			ellipsoid(m, "Eye", Vector3.new(0.52, 0.24, 0.4), o * CFrame.new(side * 0.84, 3.55, -0.5) * CFrame.Angles(0, 0, side * 0.7), tint)
		end
		mesh(m, "ArmLeft", "StatueArm", Vector3.new(0.45, 1.9, 0.5), o * CFrame.new(-0.82, 1.55, 0), tint, marble)
		mesh(m, "ArmRight", "StatueArmOut", Vector3.new(0.45, 0.5, 1.6), o * CFrame.new(0.82, 2.1, -0.5), tint, marble)
		if i % 3 == 1 then
			mesh(m, "Hat", "StatueHat", Vector3.new(1.5, 0.5, 1.5), o * CFrame.new(0, 3.85, 0), tint, marble)
		elseif i % 3 == 2 then
			mesh(m, "Cape", "StatueCape", Vector3.new(2, 2.8, 0.4), o * CFrame.new(0, 1.4, 0.55), tint, marble)
		else
			mesh(m, "Shield", "StatueShield", Vector3.new(0.2, 1.6, 1.4), o * CFrame.new(-1.12, 1.5, -0.2), tint, marble)
		end
	end
	local pedestals = { { 86, 4.5 }, { 94, 4.5 }, { 102, 4.5 }, { 110, 4.5 }, { 85, 25.5 }, { 93, 25.5 }, { 101, 25.5 }, { 117, 15 } }
	for i, at in pedestals do
		local base = Vector3.new(at[1], 0, at[2])
		local facing = if i == 8 then Vector3.new(-1, 0, 0) elseif at[2] < 15 then Vector3.zAxis else -Vector3.zAxis
		exhibit("SculptureCourt", "SC_Pedestal_0" .. i, "M", "Recolour", CFrame.lookAt(base, base + facing), function(m, o)
			mesh(m, "Base", "Pedestal", Vector3.new(3, 2.4, 3), o * CFrame.new(0, 1.2, 0), Color3.fromRGB(160, 165, 175))
			mesh(m, "Plaque", "Plaque", Vector3.new(1.6, 0.7, 0.12), o * CFrame.new(0, 1.3, if has("Pedestal") then -1.3 else -1.55), GOLD)
		end)
		if i < 8 then
			local top = base + Vector3.new(0, 2.4, 0)
			exhibit("SculptureCourt", "SC_Statue_0" .. i, "M", STATUE, CFrame.lookAt(top, top + facing), function(m, o)
				statue(m, o, i)
			end)
		end
	end

	local BONE = Color3.fromRGB(225, 215, 190)
	exhibit("NaturalHistory", "NH_Skeleton_01", "L", "Rotate,Recolour,Hide", CFrame.new(97, 0, 43), function(m, o)
		part(m, "Plinth", Vector3.new(14, 0.8, 5), o * CFrame.new(0, 0.4, 0), WOOD)
		mesh(m, "Spine", "Spine", Vector3.new(7, 0.7, 0.6), o * CFrame.new(0, 5, 0), BONE)
		for x = -2.5, 2.5, 1 do
			mesh(m, "Rib", "Rib", Vector3.new(0.3, 2, 2), o * CFrame.new(x, 4, 0), BONE)
		end
		mesh(m, "Neck", "Neck", Vector3.new(2.6, 0.6, 0.6), o * CFrame.new(4.3, 6, 0) * CFrame.Angles(0, 0, math.rad(50)), BONE)
		mesh(m, "Skull", "SkullBack", Vector3.new(1.4, 1.4, 1.4), o * CFrame.new(5.6, 7.2, 0), BONE)
		mesh(m, "Skull", "Snout", Vector3.new(1.5, 0.6, 1), o * CFrame.new(6.9, 7.2, 0), BONE)
		mesh(m, "Jaw", "Jaw", Vector3.new(1.4, 0.25, 0.9), o * CFrame.new(6.8, 6.6, 0) * CFrame.Angles(0, 0, math.rad(-10)), BONE)
		part(m, "EyeSocket", Vector3.new(1.22, 0.42, 0.42), o * CFrame.new(5.85, 7.35, 0) * CFrame.Angles(0, math.rad(90), 0), DARK, { Shape = Enum.PartType.Cylinder })
		mesh(m, "Tail", "Tail", Vector3.new(4, 0.5, 0.5), o * CFrame.new(-5.2, 4.2, 0) * CFrame.Angles(0, 0, math.rad(25)), BONE)
		for _, x in { -2, 2 } do
			mesh(m, "Leg", "DinoLeg", Vector3.new(0.7, 4.2, 0.6), o * CFrame.new(x, 2.9, 0.9), BONE)
			mesh(m, "Leg", "DinoLeg", Vector3.new(0.7, 4.2, 0.6), o * CFrame.new(x, 2.9, -0.9), BONE)
		end
	end)
	for i = 1, 3 do
		local pos = Vector3.new(117, 0, 30 + i * 7)
		exhibit("NaturalHistory", "NH_FossilCase_0" .. i, "M", PROP, CFrame.lookAt(pos, pos - Vector3.xAxis), function(m, o)
			mesh(m, "Table", "CaseTable", Vector3.new(4, 2.6, 2.6), o * CFrame.new(0, 1.3, 0), WOOD)
			part(m, "Glass", Vector3.new(3.8, 2, 2.4), o * CFrame.new(0, 3.6, 0), Color3.fromRGB(190, 220, 230), { Transparency = 0.8, Material = Enum.Material.Glass })
			-- 1: ammonite, 2: bone, 3: footprint slab
			local turned = CFrame.Angles(0, math.rad(90), 0)
			if i == 1 and has("Ammonite") then
				mesh(m, "Fossil", "Ammonite", Vector3.new(1.85, 1.65, 0.5), o * CFrame.new(0, 3.5, 0), BONE:Lerp(WOOD, 0.35))
			elseif i == 2 and has("FossilBone") then
				mesh(m, "Fossil", "FossilBone", Vector3.new(2.8, 0.9, 0.55), o * CFrame.new(0, 3.3, 0) * CFrame.Angles(0, 0, 0.2), BONE)
			elseif i == 3 and has("FossilSlab") and has("ClawPrint") then
				mesh(m, "Fossil", "FossilSlab", Vector3.new(2.5, 1.7, 0.3), o * CFrame.new(0, 3.5, 0), BONE:Lerp(WOOD, 0.5))
				mesh(m, "Fossil", "ClawPrint", Vector3.new(0.95, 1.15, 0.1), o * CFrame.new(0, 3.5, -0.17), DARK)
			elseif i == 1 then
				for ring, width in { 1.7, 1.1, 0.5 } do
					part(m, "Fossil", Vector3.new(0.3 + ring * 0.12, width, width), o * CFrame.new(ring * 0.08, 3.55, 0) * turned,
						BONE:Lerp(WOOD, ring % 2 * 0.4), { Shape = Enum.PartType.Cylinder })
				end
			elseif i == 2 then
				part(m, "Fossil", Vector3.new(2.2, 0.4, 0.4), o * CFrame.new(0, 3.3, 0), BONE)
				for _, end_ in { { -1.1, 3.5 }, { -1.1, 3.1 }, { 1.1, 3.5 }, { 1.1, 3.1 } } do
					part(m, "Fossil", Vector3.one * 0.6, o * CFrame.new(end_[1], end_[2], 0), BONE, ball)
				end
			else
				part(m, "Fossil", Vector3.new(2.4, 1.6, 0.3), o * CFrame.new(0, 3.5, 0), BONE:Lerp(WOOD, 0.5))
				for toe = -1, 1 do
					part(m, "Fossil", Vector3.new(0.25, 0.9, 0.1), o * CFrame.new(toe * 0.3, 3.65, -0.18) * CFrame.Angles(0, 0, math.rad(toe * -28)), DARK)
				end
			end
			for _, crack in { { 0, 3.7, 35, 2 }, { -0.5, 3.3, -40, 1.5 }, { 0.6, 4, -15, 1.4 }, { 0.5, 3.2, 70, 1.1 } } do
				part(m, "Crack", Vector3.new(crack[4], 0.09, 0.05), o * CFrame.new(crack[1], crack[2], -1.24) * CFrame.Angles(0, 0, math.rad(crack[3])), Color3.new(1, 1, 1), hidden)
			end
		end)
	end
	exhibit("NaturalHistory", "NH_Butterflies_01", "M", "Recolour,Hide", CFrame.lookAt(Vector3.new(93, 5.5, 30.8), Vector3.new(93, 5.5, 60)), function(m, o)
		part(m, "Case", Vector3.new(7, 4, 0.3), o, WOOD)
		part(m, "Backing", Vector3.new(6.5, 3.5, 0.1), o * CFrame.new(0, 0, -0.2), CREAM)
		for i = 0, 7 do
			local centre = o * CFrame.new(-2.4 + i % 4 * 1.6, 0.85 - i // 4 * 1.7, -0.3)
			for _, side in { -1, 1 } do
				-- The wing's inner edge is at -x; the left one is the same mesh turned over.
				local turn = if side < 0 then CFrame.Angles(0, math.pi, 0) else CFrame.identity
				mesh(m, "Butterfly", "Wing", Vector3.new(0.6, 0.9, 0.1), centre * CFrame.new(side * 0.35, 0, 0) * CFrame.Angles(0, 0, side * (if has("Wing") then 0.1 else -0.5)) * turn, PALETTE[i % 6 + 1])
			end
		end
	end)
	exhibit("NaturalHistory", "NH_Diorama_01", "L", "Recolour,Hide", CFrame.lookAt(Vector3.new(97, 0, 58), Vector3.new(97, 0, 30)), function(m, o)
		part(m, "Back", Vector3.new(9, 7, 0.3), o * CFrame.new(0, 4, 1.2), Color3.fromRGB(35, 45, 85))
		part(m, "Ground", Vector3.new(9, 1, 2.6), o * CFrame.new(0, 0.5, 0), Color3.fromRGB(75, 90, 55))
		part(m, "Moon", Vector3.new(0.2, 1.6, 1.6), o * CFrame.new(2.6, 6, 1) * CFrame.Angles(0, math.rad(90), 0), CREAM, { Shape = Enum.PartType.Cylinder })
		part(m, "Sun", Vector3.new(0.25, 2.2, 2.2), o * CFrame.new(2.6, 6, 0.95) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(255, 190, 40), { Shape = Enum.PartType.Cylinder, Transparency = 1, CanCollide = false, CanQuery = false })
		mesh(m, "Trunk", "Trunk", Vector3.new(0.6, 5, 0.6), o * CFrame.new(-2, 3.4, 0), WOOD)
		mesh(m, "Branch", "Branch", Vector3.new(2.2, 0.3, 0.3), o * CFrame.new(-3.2, 2.8, 0), WOOD)
		mesh(m, "Branch", "Branch", Vector3.new(3, 0.3, 0.3), o * CFrame.new(-0.6, 4.4, 0), WOOD)
		mesh(m, "Bird", "Bird", Vector3.new(1, 0.8, 0.7), o * CFrame.new(0.4, 5, 0), Color3.fromRGB(190, 90, 60))
	end)
	exhibit("NaturalHistory", "NH_Globe_01", "M", PROP, CFrame.new(86, 0, 55), function(m, o)
		mesh(m, "Stand", "GlobeStand", Vector3.new(2, 2, 2), o * CFrame.new(0, 1, 0), WOOD)
		-- AnomalyFXController turns everything inside "Spinner".
		local spinner = Instance.new("Model")
		spinner.Name = "Spinner"
		spinner.Parent = m
		local centre = o * CFrame.new(0, 4, 0)
		part(spinner, "Ocean", Vector3.one * 4, centre, Color3.fromRGB(60, 110, 170), ball)
		if has("Continents") then
			mesh(spinner, "Land", "Continents", Vector3.new(3.98, 3.92, 4.08), centre, Color3.fromRGB(95, 150, 80))
		end
		for i = 0, if has("Continents") then -1 else 4 do
			part(spinner, "Land", Vector3.one * (1.5 + i % 2 * 0.5),
				centre * CFrame.Angles(0, math.rad(i * 72), math.rad(i % 2 * 50 - 20)) * CFrame.new(1.45, 0, 0), Color3.fromRGB(95, 150, 80), ball)
		end
		spinner.WorldPivot = centre
	end)

	exhibit("GiftShop", "GS_Shelf_01", "L", "Recolour", CFrame.lookAt(Vector3.new(60, 0, 32), Vector3.new(60, 0, 60)), function(m, o)
		for _, y in { 2.5, 5.5 } do
			part(m, "Shelf", Vector3.new(14, 0.3, 2), o * CFrame.new(0, y, 0), WOOD)
		end
		for _, x in { -7, 7 } do
			part(m, "Side", Vector3.new(0.3, 7, 2), o * CFrame.new(x, 3.5, 0), WOOD)
		end
	end)
	for i, color in { Color3.fromRGB(230, 150, 170), Color3.fromRGB(150, 110, 80), Color3.fromRGB(130, 180, 200) } do
		local pos = Vector3.new(66 - i * 3, 2.65, 32)
		exhibit("GiftShop", "GS_Plush_0" .. i, "S", PROP, CFrame.lookAt(pos, pos + Vector3.zAxis), function(m, o)
			-- A bear, a rabbit and a cat.
			local soft = { Shape = Enum.PartType.Ball, Material = Enum.Material.Fabric }
			local ear = ({ { "EarRound", Vector3.new(0.35, 0.35, 0.2), 1.8 }, { "EarLong", Vector3.new(0.28, 0.9, 0.2), 2 }, { "EarPointed", Vector3.new(0.38, 0.4, 0.22), 1.85 } })[i]
			mesh(m, "Body", "PlushBody", Vector3.new(1.2, 1.1, 1), o * CFrame.new(0, 0.55, 0), color, soft)
			mesh(m, "Head", "PlushHead", Vector3.new(0.9, 0.85, 0.95), o * CFrame.new(0, 1.35, -0.1), color, soft)
			mesh(m, "EarLeft", ear[1], ear[2], o * CFrame.new(-0.3, ear[3], -0.05), color, soft)
			mesh(m, "EarRight", ear[1], ear[2], o * CFrame.new(0.3, ear[3], -0.05), color, soft)
			for _, side in { -0.2, 0.2 } do
				part(m, "Eye", Vector3.one * 0.13, o * CFrame.new(side, 1.47, -0.47), DARK, ball)
			end
		end)
	end
	exhibit("GiftShop", "GS_PriceTags_01", "S", "Recolour,Hide", CFrame.lookAt(Vector3.new(60, 2.5, 33.1), Vector3.new(60, 2.5, 60)), function(m, o)
		for i = -3, 3 do
			part(m, "Tag", Vector3.new(1, 0.6, 0.1), o * CFrame.new(i * 1.9, 0, 0), Color3.fromRGB(245, 205, 60))
		end
	end)
	exhibit("GiftShop", "GS_Mugs_01", "M", PROP, CFrame.new(68, 0, 55), function(m, o)
		part(m, "Table", Vector3.new(5, 2.6, 4), o * CFrame.new(0, 1.3, 0), WOOD)
		for row = 0, 2 do
			for i = 0, 2 - row do
				local name = if row == 0 and i == 0 then "CornerMug" else "Mug"
				local at = o * CFrame.new((i - (2 - row) / 2) * 1.2, 3.1 + row, 0)
				if has("Mug") then
					mesh(m, name, "Mug", Vector3.new(1.1, 1, 0.85), at * CFrame.Angles(0, math.rad(40), 0), PALETTE[row + 1])
				else
					part(m, name, Vector3.new(1, 0.9, 0.9), at * CFrame.Angles(0, 0, math.rad(90)), PALETTE[row + 1], { Shape = Enum.PartType.Cylinder })
				end
			end
		end
	end)
	exhibit("GiftShop", "GS_Postcards_01", "M", PROP, CFrame.new(56, 0, 55), function(m, o)
		part(m, "Pole", Vector3.new(0.4, 6, 0.4), o * CFrame.new(0, 3, 0), DARK)
		for i = 0, 5 do
			part(m, "Card", Vector3.new(1.3, 0.9, 0.1), o * CFrame.new(i % 2 * 1.6 - 0.8, 2.4 + i // 2 * 1.3, -0.4), PALETTE[i + 1])
		end
	end)
	exhibit("GiftShop", "GS_Till_01", "S", PROP, CFrame.new(47, 0, 54), function(m, o)
		part(m, "Counter", Vector3.new(8, 3, 2.4), o * CFrame.new(0, 1.5, 0), WOOD)
		mesh(m, "Till", "Till", Vector3.new(1.8, 1.3, 1.5), o * CFrame.new(0, 3.65, 0), DARK)
		local drawer = part(m, "Drawer", Vector3.new(1.6, 0.35, 1.3), o * CFrame.new(0, 3.3, -1.2), Color3.fromRGB(255, 220, 110), { Material = Enum.Material.Neon, Transparency = 1, CanCollide = false, CanQuery = false })
		local glow = Instance.new("PointLight")
		glow.Name, glow.Range, glow.Brightness, glow.Color, glow.Enabled = "Glow", 9, 1.6, Color3.fromRGB(255, 210, 110), false
		glow.Parent = drawer
	end)
	exhibit("GiftShop", "GS_SnowGlobe_01", "S", PROP, CFrame.new(44.5, 3, 54), function(m, o)
		mesh(m, "Base", "GlobeBase", Vector3.new(1.2, 0.4, 1.2), o * CFrame.new(0, 0.2, 0), WOOD)
		part(m, "Dome", Vector3.one * 1.4, o * CFrame.new(0, 1, 0), Color3.fromRGB(200, 230, 240), { Shape = Enum.PartType.Ball, Transparency = 0.5 })
		mesh(m, "Tree", "Pine", Vector3.new(0.4, 0.8, 0.4), o * CFrame.new(0, 0.8, 0), Color3.fromRGB(60, 130, 70))
	end)
	exhibit("GiftShop", "GS_MusicBox_01", "S", PROP, CFrame.new(49.5, 3, 54), function(m, o)
		mesh(m, "Box", "MusicBox", Vector3.new(1.4, 0.8, 1), o * CFrame.new(0, 0.4, 0), Color3.fromRGB(140, 60, 70))
		part(m, "Lid", Vector3.new(1.4, 0.8, 0.1), o * CFrame.new(0, 1.1, 0.5), GOLD)
	end)
	exhibit("GiftShop", "GS_Mannequin_01", "M", STATUE, CFrame.lookAt(Vector3.new(44, 0, 33), Vector3.new(60, 0, 45)), function(m, o)
		part(m, "Pole", Vector3.new(0.4, 2.4, 0.4), o * CFrame.new(0, 1.2, 0), DARK)
		mesh(m, "Torso", "MannequinTorso", Vector3.new(1.8, 2.4, 1), o * CFrame.new(0, 3.6, 0), CREAM)
		mesh(m, "Head", "MannequinHead", Vector3.one * 1.2, o * CFrame.new(0, 5.4, 0), CREAM, ball)
	end)
	exhibit("GiftShop", "GS_ExitSign_01", "S", "Recolour,Hide", CFrame.lookAt(Vector3.new(40.8, 11.8, 40), Vector3.new(80, 11.8, 40)), function(m, o)
		local plate = part(m, "Plate", Vector3.new(4, 1.6, 0.3), o, Color3.fromRGB(30, 115, 58), { Material = Enum.Material.Neon })
		sign(plate, Enum.NormalId.Front, "EXIT")
	end)

	-- Lights ------------------------------------------------------------------------------------
	local function ceilingLight(room, x, z, dead)
		local panel = part(map[room].Lights, "Panel", Vector3.new(4, 0.3, 2), Vector3.new(x, WALL_HEIGHT - 0.2, z), Color3.fromRGB(255, 235, 200), { Material = Enum.Material.Neon })
		local light = Instance.new("PointLight")
		light.Parent = panel
		local lamp = LOOK[room].lamp
		if lamp and not dead then
			light.Brightness, light.Range, light.Color = lamp[1], lamp[2], lamp[3]
			panel.Color = lamp[3]:Lerp(Color3.new(), 0.25)
		else
			panel.Material, panel.Color, light.Enabled = Enum.Material.Glass, Color3.fromRGB(38, 38, 36), false
		end
		return panel
	end
	for name, r in ROOMS do
		local cz = (r.z1 + r.z2) / 2
		if name == "GiftShop" then
			ceilingLight(name, 70, cz, true)
			exhibit(name, "GS_CeilingLight_01", "S", "Hide", CFrame.new(52, WALL_HEIGHT - 0.2, cz), function(m)
				ceilingLight(name, 52, cz).Parent = m
			end)
		elseif r.x2 - r.x1 >= 40 then
			ceilingLight(name, r.x1 + 11, cz)
			ceilingLight(name, r.x2 - 11, cz)
		else
			ceilingLight(name, (r.x1 + r.x2) / 2, cz)
		end
	end

	-- Warm wall lamps between the exhibits. `look` = { brightness, range, shadows } for a relit room:
	-- its light starts 3 studs out from the shade, or it would only graze the paintings.
	local function sconce(room, x, z, facing, look)
		local o = CFrame.lookAt(Vector3.new(x, 8.6, z), Vector3.new(x, 8.6, z) + facing)
		mesh(map[room].Lights, "Sconce", "Sconce", Vector3.new(0.7, 1.1, 0.8), o * CFrame.new(0, -0.4, -0.4), GOLD, { CanCollide = false })
		local shade = mesh(map[room].Lights, "Shade", "Shade", Vector3.new(0.9, 0.8, 0.9), o * CFrame.new(0, 0.35, -0.5), Color3.fromRGB(255, 214, 150), { Material = Enum.Material.Neon, CanCollide = false })
		local light = Instance.new("PointLight")
		light.Range, light.Brightness, light.Color = 14, 0.9, Color3.fromRGB(255, 196, 120)
		light.Parent = shade
		if look then
			local throw = Instance.new("Attachment")
			throw.Name = "Throw"
			throw.Parent = shade
			throw.WorldPosition = shade.Position + facing * 3 - Vector3.new(0, 0.6, 0)
			light.Brightness, light.Range, light.Shadows = look[1], look[2], look[3]
			light.Color = Color3.fromRGB(255, 190, 122)
			light.Parent = throw
			shade.CastShadow = false
			shade.Color = Color3.fromRGB(70, 46, 28):Lerp(Color3.fromRGB(255, 184, 108), math.min(1, look[1] / 1.5))
		end
	end
	-- Uneven on purpose: strong on one diagonal, failing on the other, so the corners stay unseen.
	sconce("PortraitHall", 54.5, 0.5, Vector3.zAxis, { 0.75, 16, false })
	sconce("PortraitHall", 66.5, 0.5, Vector3.zAxis, { 1.3, 17, true })
	sconce("PortraitHall", 54.5, 29.5, -Vector3.zAxis, { 1.1, 17, true })
	sconce("PortraitHall", 66.5, 29.5, -Vector3.zAxis, { 0.85, 17, false })
	-- Sculpture Court: the moon does the work; the lamps only pick out who is standing there.
	sconce("SculptureCourt", 90, 0.5, Vector3.zAxis, { 0.6, 15, true })
	sconce("SculptureCourt", 106, 0.5, Vector3.zAxis, { 0.6, 14, false }) -- shows which way the last head faces
	sconce("SculptureCourt", 89, 29.5, -Vector3.zAxis, { 0.35, 14, false })
	sconce("SculptureCourt", 97, 29.5, -Vector3.zAxis, { 0.5, 14, false })
	sconce("SculptureCourt", 119.5, 19.5, -Vector3.xAxis, { 0.4, 13, false }) -- so the empty pedestal is never quite empty
	-- Natural History: one strong lamp throws the skeleton's shadow across the room.
	sconce("NaturalHistory", 119.5, 40.5, -Vector3.xAxis, { 1.3, 26, true })
	sconce("NaturalHistory", 119.5, 47.5, -Vector3.xAxis, { 0.4, 12, false })
	sconce("NaturalHistory", 90, 59.5, -Vector3.zAxis, { 0.75, 15, true })
	sconce("NaturalHistory", 104, 59.5, -Vector3.zAxis, { 0.4, 13, false })
	sconce("NaturalHistory", 98.5, 30.5, Vector3.zAxis, { 0.6, 13, false })
	sconce("NaturalHistory", 80.5, 51.8, Vector3.xAxis, { 1, 15, false }) -- the globe turns; it must be seen turning
	-- Gift Shop: one sickly ceiling light still works; the lamps are nearly spent.
	sconce("GiftShop", 51.5, 59.5, -Vector3.zAxis, { 0.9, 15, false }) -- lights the music box on the counter
	sconce("GiftShop", 62, 59.5, -Vector3.zAxis, { 0.85, 16, true })
	sconce("GiftShop", 74, 59.5, -Vector3.zAxis, { 0.3, 13, false })
	-- Decision Hall: only the two doors give light.
	for _, d in { { 18, Color3.fromRGB(255, 60, 50) }, { 32, Color3.fromRGB(70, 230, 120) } } do
		local source = part(map.DecisionHall.Lights, "DoorGlow", Vector3.one, Vector3.new(d[1], 8, 33.5), d[2], invisible)
		local glow = Instance.new("PointLight")
		glow.Brightness, glow.Range, glow.Color = 0.9, 17, d[2]
		glow.Shadows = true -- or it leaks through the wall into Portrait Hall
		glow.Parent = source
	end

	-- A real skylight: a hole with a raised frame, and a moon above it. The light comes in at a slant and
	-- the glazing bars throw the window's shape on the floor.
	local court, sky = map.SculptureCourt.Lights, SKYLIGHT
	local skyX, skyZ, skyW, skyD = (sky.x1 + sky.x2) / 2, (sky.z1 + sky.z2) / 2, sky.x2 - sky.x1, sky.z2 - sky.z1
	local curbY, curbH = (WALL_HEIGHT + sky.top) / 2, sky.top - WALL_HEIGHT
	for _, side in { -1, 1 } do
		part(court, "SkylightCurb", Vector3.new(0.5, curbH, skyD + 1), Vector3.new(skyX + side * (skyW / 2 + 0.25), curbY, skyZ), LOOK.SculptureCourt.wall, { Material = Enum.Material.Plaster })
		part(court, "SkylightCurb", Vector3.new(skyW, curbH, 0.5), Vector3.new(skyX, curbY, skyZ + side * (skyD / 2 + 0.25)), LOOK.SculptureCourt.wall, { Material = Enum.Material.Plaster })
	end
	part(court, "Skylight", Vector3.new(skyW, 0.1, skyD), Vector3.new(skyX, sky.top, skyZ), Color3.fromRGB(46, 60, 90), { Material = Enum.Material.Neon, Transparency = 0.12, CastShadow = false })
	for i = 0, 3 do
		part(court, "Glazing", Vector3.new(0.4, 0.4, skyD), Vector3.new(sky.x1 + i * skyW / 3, sky.top - 0.2, skyZ), DARK)
	end
	for i = 0, 2 do
		part(court, "Glazing", Vector3.new(skyW, 0.4, 0.4), Vector3.new(skyX, sky.top - 0.2, sky.z1 + i * skyD / 2), DARK)
	end
	local window = Vector3.new(skyX, sky.top, skyZ)
	local moonAt = window + Vector3.new(-8, 24, -5)
	local moonRay = (window - moonAt).Unit
	local pool = window + moonRay * (sky.top / -moonRay.Y) -- where the middle of the light meets the floor
	local moon = Instance.new("SpotLight")
	moon.Face, moon.Angle, moon.Range, moon.Brightness = Enum.NormalId.Front, 36, 60, 10
	moon.Color, moon.Shadows = Color3.fromRGB(150, 180, 255), true
	moon.Parent = part(court, "Moon", Vector3.one, CFrame.lookAt(moonAt, window), DARK, invisible)
	-- What the floor throws back: cold light from below, so the statues are never quite black.
	local bounce = Instance.new("PointLight")
	bounce.Brightness, bounce.Range, bounce.Color = 0.7, 20, Color3.fromRGB(120, 150, 225)
	bounce.Parent = part(court, "MoonBounce", Vector3.one, pool + Vector3.new(0, 2.5, 0), DARK, invisible)

	-- Air: slow dust that only shows where light falls, and thin mist that stays below the knee.
	-- Kept sparse for phones, and low so it never covers an exhibit.
	local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
	local function air(room, name, size, at, rate, look)
		local source = part(map[room].Lights, name, size, at, DARK, invisible)
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Rate = SMOKE, rate
		e.SpreadAngle, e.EmissionDirection = Vector2.new(180, 180), Enum.NormalId.Top
		e.LightEmission, e.Rotation = 0, NumberRange.new(0, 360)
		for key, value in look do
			e[key] = value
		end
		e.Parent = source
	end
	local function fade(clearest)
		return NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, clearest), NumberSequenceKeypoint.new(0.7, clearest), NumberSequenceKeypoint.new(1, 1) })
	end
	local DUST = { Size = NumberSequence.new(0.07), Transparency = fade(0.35), Lifetime = NumberRange.new(12, 18), Speed = NumberRange.new(0.05, 0.25),
		LightInfluence = 1, Brightness = 2, Color = ColorSequence.new(Color3.fromRGB(230, 220, 200)) }
	local MIST = { Size = NumberSequence.new(5, 8), Transparency = fade(0.76), Lifetime = NumberRange.new(14, 20), Speed = NumberRange.new(0.1, 0.35),
		RotSpeed = NumberRange.new(-4, 4), LightInfluence = 0.85, Color = ColorSequence.new(Color3.fromRGB(150, 160, 175)), SpreadAngle = Vector2.new(4, 4) }
	for _, name in { "PortraitHall", "SculptureCourt", "NaturalHistory", "GiftShop", "DecisionHall" } do
		local r = ROOMS[name]
		local w, d, cx, cz = r.x2 - r.x1, r.z2 - r.z1, (r.x1 + r.x2) / 2, (r.z1 + r.z2) / 2
		air(name, "Dust", Vector3.new(w - 4, 8, d - 4), Vector3.new(cx, 6, cz), 8, DUST)
		air(name, "Mist", Vector3.new(w - 10, 0.2, d - 10), Vector3.new(cx, 0.2, cz), if name == "SculptureCourt" then 3 else 2, MIST)
	end
	air("SculptureCourt", "MoonDust", Vector3.new(7, 7, 16), CFrame.lookAt(window:Lerp(pool, 0.5), pool), 12, DUST)
	-- Haze hanging in the moonlight makes the beam visible.
	air("SculptureCourt", "Moonbeam", Vector3.new(5, 5, 13), CFrame.lookAt(window:Lerp(pool, 0.45), pool), 3, { Size = NumberSequence.new(4, 6), Transparency = fade(0.93),
		Lifetime = NumberRange.new(12, 18), Speed = NumberRange.new(0.05, 0.2), RotSpeed = NumberRange.new(-3, 3), LightInfluence = 0,
		LightEmission = 0.6, Color = ColorSequence.new(Color3.fromRGB(95, 120, 175)) })

	-- Columns stand in the gallery corners, clear of the path and the exhibits.
	for _, at in { { "SculptureCourt", 118.4, 1.6 }, { "SculptureCourt", 118.4, 28.4 }, { "NaturalHistory", 118.4, 58.4 }, { "PortraitHall", 41.6, 1.6 }, { "GiftShop", 78.4, 58.4 } } do
		mesh(map[at[1]].Structure, "Column", "Column", Vector3.new(2, WALL_HEIGHT, 2), Vector3.new(at[2], WALL_HEIGHT / 2, at[3]), CREAM, { Material = Enum.Material.Marble })
	end

	-- Staff Room and Break Room -------------------------------------------------------------------
	local staff, rest = map.StaffRoom.Structure, map.BreakRoom.Structure
	local steel = Color3.fromRGB(95, 115, 130)
	for i = 0, 3 do
		mesh(staff, "Locker", "Locker", Vector3.new(2, 7, 2.1), CFrame.lookAt(Vector3.new(22.5 + i * 2.1, 3.5, -0.4), Vector3.new(22.5 + i * 2.1, 3.5, 20)), steel, { Material = Enum.Material.Metal })
	end
	part(staff, "Desk", Vector3.new(8, 0.3, 2.4), Vector3.new(34, 3, 16.2), WOOD)
	for _, x in { 30.4, 37.6 } do
		part(staff, "DeskLeg", Vector3.new(0.3, 2.85, 2.2), Vector3.new(x, 1.425, 16.2), DARK)
	end
	for i = 0, 2 do
		local o = CFrame.lookAt(Vector3.new(31.4 + i * 2.7, 4.15, 16.4), Vector3.new(31.4 + i * 2.7, 4.15, 0))
		mesh(staff, "Monitor", "Monitor", Vector3.new(2.5, 1.9, 1), o, DARK)
		part(staff, "Screen", Vector3.new(2, 1.35, 0.05), o * CFrame.new(0, 0, -0.52), Color3.fromRGB(110, 170, 160), { Material = Enum.Material.Neon })
	end
	local poster = part(staff, "Rules", Vector3.new(5, 5, 0.1), Vector3.new(36, 7.5, -1.42), CREAM)
	sign(poster, Enum.NormalId.Back, "NIGHT RULES\n1. Learn the gallery.\n2. Something changed? RED.\n3. Nothing changed? GREEN.\n4. Never trust the duck.", DARK)

	mesh(rest, "Sofa", "SofaBase", Vector3.new(8, 2.65, 3.4), CFrame.lookAt(Vector3.new(14, 1.33, 15.7), Vector3.new(14, 1.33, 0)), Color3.fromRGB(110, 50, 60), { Material = Enum.Material.Fabric })
	for _, x in { 12.45, 15.55 } do
		mesh(rest, "Cushion", "SofaCushion", Vector3.new(3, 0.6, 2.4), Vector3.new(x, 1.55, 15.2), Color3.fromRGB(150, 75, 80), { Material = Enum.Material.Fabric })
	end
	local machine = CFrame.lookAt(Vector3.new(16, 4, -0.1), Vector3.new(16, 4, 20))
	mesh(rest, "Vending", "Vending", Vector3.new(4, 8, 2.75), machine, Color3.fromRGB(170, 50, 55))
	part(rest, "VendingWindow", Vector3.new(2.4, 4.4, 0.1), machine * CFrame.new(0.45, 0.1, -1.36), Color3.fromRGB(62, 92, 96), { Material = Enum.Material.Neon })
	part(rest, "MirrorFrame", Vector3.new(5.4, 7.4, 0.2), Vector3.new(8, 5, -1.4), WOOD)
	part(rest, "Mirror", Vector3.new(5, 7, 0.1), Vector3.new(8, 5, -1.28), Color3.fromRGB(200, 215, 225), { Material = Enum.Material.Glass, Reflectance = 0.5 })

	-- Boards and the mirror open their page. F and not E, which is the emote wheel.
	local function opens(target, page, action)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText, prompt.ObjectText = action, ""
		prompt.KeyboardKeyCode = Enum.KeyCode.F
		prompt.MaxActivationDistance = 8
		prompt.RequiresLineOfSight = false
		prompt:SetAttribute("Page", page)
		CollectionService:AddTag(prompt, "MenuPrompt")
		prompt.Parent = target
	end
	opens(rest.Mirror, "Shop", "Try uniforms")
	local passBoard = part(rest, "NightPassBoard", Vector3.new(0.3, 5, 7), Vector3.new(0.7, 6.5, 4), Color3.fromRGB(55, 40, 85))
	sign(passBoard, Enum.NormalId.Right, "NIGHT PASS\n50 tiers of rewards\nFree track for everyone", Color3.fromRGB(255, 205, 90))
	opens(passBoard, "Pass", "Night Pass")
	local scareBoard = part(rest, "ScareBoard", Vector3.new(0.3, 5, 7), Vector3.new(19.3, 6.5, 4.5), Color3.fromRGB(35, 32, 42))
	sign(scareBoard, Enum.NormalId.Left, "SCARE A GUARD\nPick a friend. Boo.", Color3.fromRGB(240, 240, 250))
	opens(scareBoard, "Scares", "Scare a Guard")

	-- VIP lounge corner. The rope is solid; CosmeticsController opens it for VIPs.
	local velvet, gilt = Color3.fromRGB(130, 25, 45), Color3.fromRGB(235, 190, 80)
	part(rest, "LoungeRug", Vector3.new(7.4, 0.08, 6.8), Vector3.new(4.2, 0.04, 14), velvet, { Material = Enum.Material.Fabric, CanCollide = false })
	mesh(rest, "LoungeSofa", "SofaBase", Vector3.new(6, 2.65, 3), CFrame.lookAt(Vector3.new(3.8, 1.33, 15.8), Vector3.new(3.8, 1.33, 0)), gilt, { Material = Enum.Material.Fabric })
	for _, x in { 2.6, 5 } do
		mesh(rest, "LoungeCushion", "SofaCushion", Vector3.new(2.3, 0.6, 2.1), Vector3.new(x, 1.55, 15.4), velvet, { Material = Enum.Material.Fabric })
	end
	sign(part(rest, "LoungeSign", Vector3.new(6, 1.6, 0.2), Vector3.new(4, 8.5, 17.35), velvet), Enum.NormalId.Front, "VIP LOUNGE", gilt)
	for _, at in { { 0.9, 10.4 }, { 4.4, 10.4 }, { 8, 10.4 }, { 8, 13.8 }, { 8, 17 } } do
		part(rest, "RopePost", Vector3.new(0.3, 3, 0.3), Vector3.new(at[1], 1.5, at[2]), GOLD, { CanCollide = false })
	end
	local soft = { Material = Enum.Material.Fabric, CanCollide = false }
	part(rest, "Rope", Vector3.new(7.1, 0.22, 0.22), Vector3.new(4.45, 2.6, 10.4), velvet, soft)
	part(rest, "Rope", Vector3.new(0.22, 0.22, 6.6), Vector3.new(8, 2.6, 13.7), velvet, soft)
	for _, w in { { Vector3.new(7.6, 12, 0.3), Vector3.new(4.2, 6, 10.4) }, { Vector3.new(0.3, 12, 7.1), Vector3.new(8, 6, 13.9) } } do
		CollectionService:AddTag(part(rest, "RopeBarrier", w[1], w[2], velvet, { Transparency = 1, CanQuery = false, CanTouch = false }), "VipRope")
	end

	-- Anomaly props -----------------------------------------------------------------------------
	local props = clear(ServerStorage.AnomalyProps)
	local function prop(name, build)
		local model = Instance.new("Model")
		model.Name = name
		build(model)
		model.WorldPivot = CFrame.identity
		model.Parent = props
	end
	prop("RubberDuck", function(m)
		local yellow = Color3.fromRGB(255, 210, 40)
		mesh(m, "Body", "DuckBody", Vector3.new(3.4, 2.8, 3.4), Vector3.new(0, 1.2, 0), yellow)
		part(m, "Head", Vector3.one * 2.2, Vector3.new(0, 3.7, -0.8), yellow, ball)
		mesh(m, "Beak", "DuckBeak", Vector3.new(0.9, 0.35, 0.8), Vector3.new(0, 3.6, -2.1), Color3.fromRGB(240, 130, 30))
		part(m, "EyeLeft", Vector3.one * 0.35, Vector3.new(-0.5, 4.1, -1.7), DARK, ball)
		part(m, "EyeRight", Vector3.one * 0.35, Vector3.new(0.5, 4.1, -1.7), DARK, ball)
	end)
	prop("ExtraPainting", function(m)
		painting(m, CFrame.identity, 14)
	end)
	prop("ExtraStatue", function(m)
		statue(m, CFrame.identity, 9)
	end)
	prop("Footprints", function(m)
		-- From the path to the diorama, which faces -Z in its own frame.
		for i = 0, 6 do
			part(m, "Print", Vector3.new(0.7, 0.06, 1.3), CFrame.new(if i % 2 == 0 then -0.55 else 0.55, 0.04, -2 - i * 1.15), Color3.fromRGB(205, 195, 165), { CanCollide = false })
		end
	end)
	prop("GuardUniform", function(m)
		local navy = Color3.fromRGB(35, 50, 95)
		mesh(m, "Jacket", "Jacket", Vector3.new(2, 2.5, 1.2), Vector3.new(0, 3.6, 0), navy)
		part(m, "Badge", Vector3.new(0.4, 0.4, 0.1), Vector3.new(-0.5, 4.2, -0.63), GOLD)
		mesh(m, "CapTop", "CapTop", Vector3.new(1.5, 0.5, 1.5), Vector3.new(0, 6.1, 0), navy)
		mesh(m, "CapPeak", "CapPeak", Vector3.new(1.3, 0.12, 0.6), Vector3.new(0, 5.9, -0.95), DARK)
	end)
	prop("TrafficCone", function(m)
		local orange = Color3.fromRGB(240, 110, 30)
		mesh(m, "Base", "ConeBase", Vector3.new(1.8, 0.2, 1.8), Vector3.new(0, 0, 0), orange)
		if has("ConeBody") then
			mesh(m, "Ring", "ConeBody", Vector3.new(1.36, 2.4, 1.36), Vector3.new(0, 1.3, 0), orange)
			mesh(m, "Ring", "ConeStripe", Vector3.new(1.06, 0.6, 1.06), Vector3.new(0, 1.2, 0), Color3.new(1, 1, 1))
		end
		for i, width in if has("ConeBody") then {} else { 1.3, 1, 0.7, 0.4 } do
			part(m, "Ring", Vector3.new(0.6, width, width), CFrame.new(0, i * 0.6 - 0.2, 0) * CFrame.Angles(0, 0, math.rad(90)),
				if i == 2 then Color3.new(1, 1, 1) else orange, { Shape = Enum.PartType.Cylinder })
		end
	end)

	-- Template leftovers and spawn --------------------------------------------------------------
	local baseplate = workspace:FindFirstChild("Baseplate")
	if baseplate then
		baseplate:Destroy()
	end
	local spawn = workspace:FindFirstChildOfClass("SpawnLocation") or Instance.new("SpawnLocation")
	spawn:ClearAllChildren()
	spawn.Anchored = true
	spawn.Size = Vector3.new(8, 0.2, 8)
	spawn.CFrame = CFrame.lookAt(Vector3.new(28, 0.1, 7), Vector3.new(40, 0.1, 7))
	spawn.Color = ROOMS.StaffRoom.color
	spawn.Duration = 0
	spawn.Parent = workspace

	local lighting = game:GetService("Lighting")
	lighting.ClockTime = 0
	lighting.LightingStyle = Enum.LightingStyle.Realistic
	-- Near-black, slightly cold fill: every visible surface is lit by a lamp the player can point at.
	lighting.Ambient = Color3.fromRGB(20, 23, 31)
	lighting.OutdoorAmbient = Color3.fromRGB(20, 23, 31)
	lighting.Brightness, lighting.ExposureCompensation = 0, -0.15
	lighting.EnvironmentDiffuseScale, lighting.EnvironmentSpecularScale = 0, 0.25
	lighting.ShadowSoftness = 0.35
	local bloom = lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
	bloom.Intensity, bloom.Size, bloom.Threshold, bloom.Parent = 0.5, 30, 1.6, lighting
	local fog = lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	fog.Density, fog.Haze, fog.Glare = 0.42, 1.2, 0
	fog.Color, fog.Decay, fog.Parent = Color3.fromRGB(30, 34, 40), Color3.fromRGB(12, 14, 18), lighting
	local grade = lighting:FindFirstChild("Grade") or Instance.new("ColorCorrectionEffect")
	grade.Name, grade.Contrast, grade.Saturation = "Grade", 0.08, -0.25
	grade.TintColor, grade.Parent = Color3.fromRGB(255, 250, 240), lighting
	for _, effect in lighting:GetChildren() do
		if effect:IsA("DepthOfFieldEffect") or effect:IsA("SunRaysEffect") then
			effect.Enabled = false -- blur would hide anomalies
		end
	end

	return #CollectionService:GetTagged("Exhibit")
end
