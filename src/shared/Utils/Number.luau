--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Number formatting for UI.
		Number.abbreviate(1234)       --> "1.2K"
		Number.abbreviate(5_600_000)  --> "5.6M"
		Number.commas(1234567)        --> "1,234,567"
]=]

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

local Number = {}

-- Removes trailing zeros after the decimal point: "1.50" -> "1.5", "2.0" -> "2"
local function trimZeros(text: string): string
	if not text:find("%.") then
		return text
	end
	return (text:gsub("0+$", ""):gsub("%.$", ""))
end

-- Short form with a suffix (K, M, B...). Values are truncated, never rounded up,
-- so 999,999 shows "999.9K" instead of a misleading "1000K".
function Number.abbreviate(value: number, decimals: number?): string
	local places = decimals or 1
	local sign = if value < 0 then "-" else ""
	local scaled = math.abs(value)

	local tier = 1
	while scaled >= 1000 and tier < #SUFFIXES do
		scaled /= 1000
		tier += 1
	end

	if tier == 1 then
		return sign .. tostring(math.floor(scaled))
	end

	local factor = 10 ^ places
	local truncated = math.floor(scaled * factor) / factor
	return sign .. trimZeros(string.format(`%.{places}f`, truncated)) .. SUFFIXES[tier]
end

-- Whole number with thousands separators.
function Number.commas(value: number): string
	local sign = if value < 0 then "-" else ""
	local digits = string.format("%.0f", math.floor(math.abs(value)))
	local grouped = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if grouped:sub(1, 1) == "," then
		grouped = grouped:sub(2)
	end
	return sign .. grouped
end

return table.freeze(Number)
