--!strict
-- Deterministic random for the Daily Shift. Everyone must get the same sequence on every server
-- and engine version, so this is a fixed algorithm (FNV-1a + mulberry32), not Random.new().
-- Changing any arithmetic here changes every Daily Shift; the tests pin known outputs.

local Seed = {}

local U32 = 2 ^ 32
local SECONDS_PER_DAY = 86400

export type Stream = {
	nextU32: (self: Stream) -> number,
	nextFloat: (self: Stream) -> number,
	nextInteger: (self: Stream, min: number, max: number) -> number,
	pickWeighted: (self: Stream, weights: { number }) -> number?,
}

-- 32-bit multiply; a plain a*b loses low bits above 2^53.
local function mul32(a: number, b: number): number
	local aHigh, aLow = a // 65536, a % 65536
	local bHigh, bLow = b // 65536, b % 65536
	local middle = (aHigh * bLow + aLow * bHigh) % 65536
	return (middle * 65536 + aLow * bLow) % U32
end

-- FNV-1a hash of a string to an unsigned 32-bit integer.
function Seed.hash(text: string): number
	local h = 0x811C9DC5
	for i = 1, #text do
		h = mul32(bit32.bxor(h, string.byte(text, i)), 0x01000193)
	end
	return h
end

-- UTC calendar day as "YYYY-MM-DD".
function Seed.dayKey(unixTime: number): string
	return os.date("!%Y-%m-%d", unixTime) :: string
end

-- Whole UTC days since 1970, for streak arithmetic.
function Seed.dayNumber(unixTime: number): number
	return unixTime // SECONDS_PER_DAY
end

function Seed.new(seed: number): Stream
	local state = seed % U32
	local stream = {} :: any

	function stream.nextU32(_self): number
		state = (state + 0x6D2B79F5) % U32
		local t = state
		t = mul32(bit32.bxor(t, bit32.rshift(t, 15)), bit32.bor(t, 1))
		local mixed = mul32(bit32.bxor(t, bit32.rshift(t, 7)), bit32.bor(t, 61))
		t = bit32.bxor(t, (t + mixed) % U32)
		return bit32.bxor(t, bit32.rshift(t, 14))
	end

	-- In [0, 1).
	function stream.nextFloat(self): number
		return self:nextU32() / U32
	end

	-- Inclusive on both ends.
	function stream.nextInteger(self, min: number, max: number): number
		assert(max >= min, "nextInteger: max must be at least min")
		return min + math.floor(self:nextFloat() * (max - min + 1))
	end

	-- Index into weights, or nil when nothing has a positive weight.
	function stream.pickWeighted(self, weights: { number }): number?
		local total = 0
		for _, weight in weights do
			total += math.max(weight, 0)
		end
		if total <= 0 then
			return nil
		end
		local roll = self:nextFloat() * total
		local last: number? = nil
		for index, weight in weights do
			if weight > 0 then
				last = index
				roll -= weight
				if roll < 0 then
					return index
				end
			end
		end
		return last
	end

	return stream
end

-- The stream every server uses for the given UTC day.
function Seed.forDay(unixTime: number): Stream
	return Seed.new(Seed.hash("daily:" .. Seed.dayKey(unixTime)))
end

return Seed
