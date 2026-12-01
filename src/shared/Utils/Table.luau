--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Table helpers.
		Table.deepCopy(t)        --> independent, writable copy (also of frozen tables)
		Table.deepEqual(a, b)    --> true if both have the same keys and values, recursively
]=]

local Table = {}

function Table.deepCopy<T>(value: T): T
	if type(value) ~= "table" then
		return value
	end

	local copy = {}
	for key, item in value :: any do
		copy[Table.deepCopy(key)] = Table.deepCopy(item)
	end
	return (copy :: any) :: T
end

function Table.deepEqual(a: any, b: any): boolean
	if a == b then
		return true
	end
	if type(a) ~= "table" or type(b) ~= "table" then
		return false
	end

	for key, value in a do
		if not Table.deepEqual(value, b[key]) then
			return false
		end
	end
	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

return table.freeze(Table)
