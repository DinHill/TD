--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Weighted random picks, for loot, eggs, rarities...
		RandomUtil.weighted({ Common = 70, Rare = 25, Legendary = 5 })  --> "Common" 70% of the time

		RandomUtil.weightedList(lootTable, function(entry) return entry.Weight end, rng)
		--> one entry of an array like { { Id = "Sword", Weight = 10 }, ... }

	Weights don't need to add up to 100. Items with a weight of 0 or less are never picked.
	Pass a seeded Random (`Random.new(seed)`) for gameplay rolls so a session can be replayed:
	dictionary keys are sorted first, because iteration order of a dictionary is not guaranteed.
]=]

local defaultRandom = Random.new()

local RandomUtil = {}

local function pick<T>(items: { T }, getWeight: (T) -> number, rng: Random?): T?
	local total = 0
	for _, item in items do
		local weight = getWeight(item)
		if weight > 0 then
			total += weight
		end
	end
	if total <= 0 then
		return nil
	end

	local roll = (rng or defaultRandom):NextNumber(0, total)
	local lastPositive: T? = nil
	for _, item in items do
		local weight = getWeight(item)
		if weight <= 0 then
			continue
		end
		lastPositive = item
		roll -= weight
		if roll <= 0 then
			return item
		end
	end

	-- Floating point leftovers: fall back to the last valid item
	return lastPositive
end

-- Picks a key of a { [key]: weight } dictionary.
function RandomUtil.weighted<T>(weights: { [T]: number }, rng: Random?): T?
	local keys: { T } = {}
	for key in weights do
		table.insert(keys, key)
	end
	table.sort(keys, function(a: T, b: T): boolean
		return tostring(a) < tostring(b)
	end)

	return pick(keys, function(key: T): number
		return weights[key]
	end, rng)
end

-- Picks an element of an array, reading each element's weight with `getWeight`.
function RandomUtil.weightedList<T>(items: { T }, getWeight: (T) -> number, rng: Random?): T?
	return pick(items, getWeight, rng)
end

return table.freeze(RandomUtil)
