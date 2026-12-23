--!strict
-- Game pass checks, receipts, gifts. Purchases arrive in M5 part 2.

local MonetizationService = {}

-- Applied to Tickets from shifts, not to rewards or purchases.
function MonetizationService.ticketMultiplier(_player: Player): number
	return 1
end

return MonetizationService
