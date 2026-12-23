--!strict
-- Stands in for DataStoreService in Studio, so a test can never read or change real player data.
-- Values are copied through JSON, which refuses what a real data store would refuse.

local HttpService = game:GetService("HttpService")

local MemoryData = {}

local stores: { [string]: any } = {}

function MemoryData.new(): any
	local values: { [string]: string } = {}
	local store = { failNext = 0 } -- tests set failNext to make that many calls fail

	local function begin()
		task.wait()
		if store.failNext > 0 then
			store.failNext -= 1
			error("simulated data store failure")
		end
	end
	local function read(key: string): any
		return if values[key] then HttpService:JSONDecode(values[key]) else nil
	end

	function store.UpdateAsync(_self, key: string, transform: (any) -> any): any
		begin()
		local new = transform(read(key))
		if new ~= nil then
			values[key] = HttpService:JSONEncode(new)
		end
		return read(key)
	end
	function store.GetAsync(_self, key: string): any
		begin()
		return read(key)
	end
	function store.SetAsync(_self, key: string, value: any, _userIds: { number }?)
		begin()
		values[key] = HttpService:JSONEncode(value)
	end
	function store.BatchGetAsync(_self, keys: { string }): { [string]: { value: any } }
		begin()
		local result = {}
		for _, key in keys do
			if values[key] then
				result[key] = { value = read(key) }
			end
		end
		return result
	end
	return store
end

function MemoryData.get(name: string): any
	stores[name] = stores[name] or MemoryData.new()
	return stores[name]
end

return MemoryData
