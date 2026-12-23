--!strict
-- Wing 1, Main Gallery. The 12 greybox rows for M1; M4 completes the GDD's 40.
-- Never reuse or rename an id: player logbooks are keyed by it. Append new rows at the end.

local function row(id, room, exhibit, category, difficulty, transform, logName, reveal)
	return {
		id = id,
		wing = "main",
		room = room,
		exhibit = exhibit,
		category = category,
		difficulty = difficulty,
		transform = transform,
		logName = logName,
		reveal = reveal,
		enabled = true,
	}
end

return {
	row("PH_rubber_duck", "PortraitHall", "PH_Bench_01", "Extra", 1,
		{ type = "Extra", params = { prop = "RubberDuck", offset = CFrame.new(0, 2, 0) } },
		"Quack", "A giant rubber duck sat down on the bench."),
	row("PH_upside_down", "PortraitHall", "PH_Portrait_03", "Rotation", 1,
		{ type = "Rotate", params = { axis = "Z", degrees = 180 } },
		"Head Over Heels", "This painting was hung upside down."),
	row("PH_swapped_paintings", "PortraitHall", "PH_Portrait_08", "Swap", 4,
		{ type = "Swap", params = { with = "PH_Portrait_10" } },
		"Musical Frames", "Two paintings traded places."),
	row("SC_traffic_cone", "SculptureCourt", "SC_Statue_02", "Extra", 1,
		{ type = "Extra", params = { prop = "TrafficCone", offset = CFrame.new(1.7, 3.6, 0) } },
		"Modern Art", "The statue picked up a traffic cone."),
	row("SC_statue_larger", "SculptureCourt", "SC_Statue_05", "Scale", 2,
		{ type = "Scale", params = { factor = 1.5 } },
		"Growth Spurt", "This statue grew by half."),
	row("SC_rope_missing", "SculptureCourt", "SC_Rope_01", "Missing", 3,
		{ type = "Hide", params = {} },
		"Unguarded", "The velvet rope disappeared."),
	row("NH_fossil_empty", "NaturalHistory", "NH_FossilCase_02", "Missing", 2,
		{ type = "Hide", params = { only = "Fossil" } },
		"Out to Lunch", "The fossil left its case."),
	row("NH_butterflies_recoloured", "NaturalHistory", "NH_Butterflies_01", "Recolour", 3,
		{ type = "Recolour", params = { only = "Butterfly", color = Color3.fromRGB(70, 130, 230) } },
		"Feeling Blue", "Every butterfly turned the same colour."),
	row("NH_globe_spinning", "NaturalHistory", "NH_Globe_01", "Behaviour", 4,
		{ type = "Behaviour", params = { behaviour = "Spin" } },
		"World Tour", "The globe was slowly spinning."),
	row("GS_plush_huge", "GiftShop", "GS_Plush_02", "Scale", 1,
		{ type = "Scale", params = { factor = 3 } },
		"Big Softie", "One plush got very, very big."),
	row("GS_light_flicker", "GiftShop", "GS_CeilingLight_01", "Light", 2,
		{ type = "Light", params = { behaviour = "Flicker" } },
		"Bad Wiring", "A ceiling light was flickering."),
	row("GS_price_tags", "GiftShop", "GS_PriceTags_01", "Recolour", 5,
		{ type = "Recolour", params = { only = "Tag", color = Color3.fromRGB(80, 150, 255) } },
		"Clearance", "The price tags changed colour."),
}
