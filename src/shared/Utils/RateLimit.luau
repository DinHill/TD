--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Token-bucket rate limiter for remote handlers a client could spam. Each key (usually the
	Player) may act `perSecond` times per second on average, with bursts of up to `burst`.

		local settingsLimit = RateLimit.new(1, 5)

		Net.UpdateSettings.On(function(player, settings)
			if not settingsLimit:Allow(player) then
				return
			end
			...
		end)

	Keys are held weakly, so players who leave are forgotten without any cleanup.
]=]

type Bucket = {
	tokens: number,
	updatedAt: number,
}

export type RateLimit = {
	Allow: (self: RateLimit, key: any) -> boolean,
	Reset: (self: RateLimit, key: any) -> (),
}

local RateLimit = {}

function RateLimit.new(perSecond: number, burst: number): RateLimit
	assert(perSecond > 0, "RateLimit: perSecond must be above 0")
	assert(burst >= 1, "RateLimit: burst must be at least 1")

	local buckets: { [any]: Bucket } = setmetatable({}, { __mode = "k" }) :: any
	local limiter = {}

	-- Returns true and uses one token if the key may act now, false if it is over the limit.
	function limiter.Allow(_self: RateLimit, key: any): boolean
		local now = os.clock()
		local bucket = buckets[key]
		if bucket == nil then
			bucket = { tokens = burst, updatedAt = now }
			buckets[key] = bucket
		end

		bucket.tokens = math.min(burst, bucket.tokens + (now - bucket.updatedAt) * perSecond)
		bucket.updatedAt = now

		if bucket.tokens < 1 then
			return false
		end
		bucket.tokens -= 1
		return true
	end

	function limiter.Reset(_self: RateLimit, key: any)
		buckets[key] = nil
	end

	return limiter :: RateLimit
end

return table.freeze(RateLimit)
