--!strict
-- What a Curator can do in Swap Shift. M2 ships three base transforms in seven sizes; M4 adds
-- Swap, Recolour and Face the Player. `transform` must be in the exhibit's AllowedTransforms.

export type Item = { id: string, transform: string, label: string, title: string, detail: string }

local CuratorMenu = {}

CuratorMenu.items = {
	{ id = "Turn90", transform = "Rotate", label = "Turn 90°", title = "Quarter Turn", detail = "This was turned sideways." },
	{ id = "Turn180", transform = "Rotate", label = "Turn 180°", title = "About Face", detail = "This was turned right around." },
	{ id = "Grow25", transform = "Scale", label = "+25%", title = "Slightly Bigger", detail = "This grew by a quarter." },
	{ id = "Grow50", transform = "Scale", label = "+50%", title = "Much Bigger", detail = "This grew by half." },
	{ id = "Shrink25", transform = "Scale", label = "-25%", title = "Slightly Smaller", detail = "This shrank by a quarter." },
	{ id = "Shrink50", transform = "Scale", label = "-50%", title = "Much Smaller", detail = "This shrank by half." },
	{ id = "Hide", transform = "Hide", label = "Hide", title = "Vanished", detail = "This was hidden." },
} :: { Item }

local AMOUNT = { Turn90 = 90, Turn180 = 180, Grow25 = 1.25, Grow50 = 1.5, Shrink25 = 0.75, Shrink50 = 0.5 }

function CuratorMenu.get(id: string): Item?
	for _, item in CuratorMenu.items do
		if item.id == id then
			return item
		end
	end
	return nil
end

-- The transform row for one exhibit, in the same shape as an anomaly's.
function CuratorMenu.transformFor(item: Item, model: Instance): { type: string, params: { [string]: any } }
	local params: { [string]: any } = {}
	if item.transform == "Rotate" then
		params.axis = if model:GetAttribute("Mount") == "Wall" then "Z" else "Y"
		params.degrees = AMOUNT[item.id]
	elseif item.transform == "Scale" then
		params.factor = AMOUNT[item.id]
	end
	return { type = item.transform, params = params }
end

return CuratorMenu
