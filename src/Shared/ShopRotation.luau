--!strict
-- What the shop puts in front: 4 featured items a day and one bundle a week. Everything comes back:
-- each cycle shows every item once, in a new order.

local Catalog = require(script.Parent:WaitForChild("Catalog"))
local Seed = require(script.Parent:WaitForChild("Seed"))

local ShopRotation = {}

ShopRotation.FEATURED = 4

local function sortedKeys(source: { [string]: any }, accept: (any) -> boolean): { string }
	local keys = {}
	for key, value in source do
		if accept(value) then
			table.insert(keys, key)
		end
	end
	table.sort(keys)
	return keys
end

function ShopRotation.featured(day: number): { string }
	local pool = sortedKeys(Catalog.Cosmetics, function(item)
		return item.robux ~= nil
	end)
	local days = math.ceil(#pool / ShopRotation.FEATURED)
	local stream = Seed.new(Seed.hash(`featured:{day // days}`))
	for index = #pool, 2, -1 do
		local other = stream:nextInteger(1, index)
		pool[index], pool[other] = pool[other], pool[index]
	end
	local picked = {}
	for index = 1, ShopRotation.FEATURED do
		table.insert(picked, pool[(day % days * ShopRotation.FEATURED + index - 1) % #pool + 1])
	end
	return picked
end

function ShopRotation.bundle(week: number): string
	local keys = sortedKeys(Catalog.Bundles, function(bundle)
		return bundle.onSale
	end)
	return keys[week % #keys + 1]
end

return ShopRotation
