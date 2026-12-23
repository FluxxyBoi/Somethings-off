--!strict
-- Shows what something costs right now. Prices always come from Roblox, which may have a discount
-- for this player; the Catalog's own prices only appear in Studio, where no product exists yet.

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))

local Price = {}

local ROBUX = utf8.char(0xE002) -- the Robux symbol in Roblox fonts
local known: { [string]: number } = {}

-- Can it be bought? In Studio everything on sale can, as a test.
function Price.isOnSale(key: string): boolean
	local _, entry = Catalog.lookup(key)
	return entry ~= nil and entry.onSale and (entry.id > 0 or RunService:IsStudio())
end

local function withPrice(label: string, price: number): string
	return if label == "" then `{ROBUX}{price}` else `{label}  {ROBUX}{price}`
end

-- Sets the button's text to `label` and the price, once it is known.
function Price.show(button: any, key: string, label: string)
	local kind, entry = Catalog.lookup(key)
	if not kind or not entry or not Price.isOnSale(key) then
		button.Text = if label == "" then "Coming soon" else `{label}: coming soon`
		return
	end
	if entry.id == 0 then
		known[key] = entry.price
	end
	if known[key] then
		button.Text = withPrice(label, known[key])
		return
	end
	button.Text = label
	task.spawn(function()
		local infoType = if kind == "pass" then Enum.InfoType.GamePass else Enum.InfoType.Product
		local ok, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, entry.id, infoType)
		if ok and info.PriceInRobux then
			known[key] = info.PriceInRobux
			if button.Parent and string.sub(button.Text, 1, #label) == label then
				button.Text = withPrice(label, info.PriceInRobux)
			end
		end
	end)
end

return Price
