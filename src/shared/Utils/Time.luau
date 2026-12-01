--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Time formatting for timers and cooldowns.
		Time.clock(330)    --> "05:30"
		Time.clock(3930)   --> "1:05:30"
		Time.short(4800)   --> "1h 20m"
		Time.short(45)     --> "45s"
]=]

local MINUTE = 60
local HOUR = 60 * MINUTE
local DAY = 24 * HOUR

local Time = {}

-- Digital clock format. Hours are only shown when needed.
function Time.clock(seconds: number): string
	local total = math.max(0, math.floor(seconds))
	local hours = total // HOUR
	local minutes = (total % HOUR) // MINUTE
	local secs = total % MINUTE

	if hours > 0 then
		return string.format("%d:%02d:%02d", hours, minutes, secs)
	end
	return string.format("%02d:%02d", minutes, secs)
end

-- Compact format showing the two largest units.
function Time.short(seconds: number): string
	local total = math.max(0, math.floor(seconds))
	local units: { { amount: number, suffix: string } } = {
		{ amount = total // DAY, suffix = "d" },
		{ amount = (total % DAY) // HOUR, suffix = "h" },
		{ amount = (total % HOUR) // MINUTE, suffix = "m" },
		{ amount = total % MINUTE, suffix = "s" },
	}

	local parts: { string } = {}
	for _, unit in units do
		if unit.amount > 0 or (#parts > 0) then
			table.insert(parts, `{unit.amount}{unit.suffix}`)
		end
		if #parts == 2 then
			break
		end
	end

	if #parts == 0 then
		return "0s"
	end
	-- Drop a trailing zero unit: "2h 0m" -> "2h"
	if #parts == 2 and parts[2]:match("^0%a$") then
		table.remove(parts, 2)
	end
	return table.concat(parts, " ")
end

return table.freeze(Time)
