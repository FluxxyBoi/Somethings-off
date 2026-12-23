--!strict
-- What a Curator can do in Swap Shift: the six base transforms. `transform` must be in the
-- exhibit's AllowedTransforms. Swap needs a second exhibit; items with a `color` form the palette.

export type Item = { id: string, transform: string, label: string, title: string, detail: string, color: Color3? }

local CuratorMenu = {}

CuratorMenu.items = {
	{ id = "Turn90", transform = "Rotate", label = "90°", title = "Quarter Turn", detail = "This was turned sideways." },
	{ id = "Turn180", transform = "Rotate", label = "180°", title = "About Face", detail = "This was turned right around." },
	{ id = "Grow25", transform = "Scale", label = "+25%", title = "Slightly Bigger", detail = "This grew by a quarter." },
	{ id = "Grow50", transform = "Scale", label = "+50%", title = "Much Bigger", detail = "This grew by half." },
	{ id = "Shrink25", transform = "Scale", label = "-25%", title = "Slightly Smaller", detail = "This shrank by a quarter." },
	{ id = "Shrink50", transform = "Scale", label = "-50%", title = "Much Smaller", detail = "This shrank by half." },
	{ id = "Hide", transform = "Hide", label = "Hide", title = "Vanished", detail = "This was hidden." },
	{ id = "Swap", transform = "Swap", label = "Swap", title = "Trading Places", detail = "These two swapped places." },
	{ id = "Face", transform = "FacePlayer", label = "Stare", title = "Rude to Stare", detail = "This kept turning to face you." },
} :: { Item }

-- Named, so nobody has to tell them apart by colour alone.
for _, paint in {
	{ "Red", Color3.fromRGB(200, 50, 50) },
	{ "Orange", Color3.fromRGB(235, 130, 40) },
	{ "Yellow", Color3.fromRGB(245, 215, 70) },
	{ "Green", Color3.fromRGB(60, 150, 80) },
	{ "Sky", Color3.fromRGB(110, 195, 240) },
	{ "Blue", Color3.fromRGB(40, 80, 190) },
	{ "Purple", Color3.fromRGB(130, 70, 170) },
	{ "White", Color3.fromRGB(245, 245, 245) },
} :: { { any } } do
	table.insert(CuratorMenu.items, {
		id = "Paint" .. paint[1], transform = "Recolour", label = paint[1], title = "Fresh Paint",
		detail = `This was painted {string.lower(paint[1])}.`, color = paint[2],
	})
end

local AMOUNT = { Turn90 = 90, Turn180 = 180, Grow25 = 1.25, Grow50 = 1.5, Shrink25 = 0.75, Shrink50 = 0.5 }

function CuratorMenu.get(id: string): Item?
	for _, item in CuratorMenu.items do
		if item.id == id then
			return item
		end
	end
	return nil
end

-- The transform row for one exhibit, in the same shape as an anomaly's. `with` is Swap's partner.
function CuratorMenu.transformFor(item: Item, model: Instance, with: string?): { type: string, params: { [string]: any } }
	local params: { [string]: any } = {}
	if item.transform == "Rotate" then
		params.axis = if model:GetAttribute("Mount") == "Wall" then "Z" else "Y"
		params.degrees = AMOUNT[item.id]
	elseif item.transform == "Scale" then
		params.factor = AMOUNT[item.id]
	elseif item.transform == "Recolour" then
		params.color = item.color
	elseif item.transform == "Swap" then
		params.with = with
	elseif item.transform == "FacePlayer" then
		return { type = "Behaviour", params = { behaviour = "FacePlayer" } }
	end
	return { type = item.transform, params = params }
end

return CuratorMenu
