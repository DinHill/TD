--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	The one place that gives players currency, so every grant is validated and logged the same
	way (AnalyticsService economy events). Rewards are { [currency field of Data]: amount }.

		GrantService:Give(player, { Coins = 50 }, Enum.AnalyticsEconomyTransactionType.Gameplay)
		GrantService:Give(player, { Coins = 100 }, Enum.AnalyticsEconomyTransactionType.TimedReward, "DailyReward")

	Inside an existing DataService:Update (e.g. a purchase that also records its id), apply the
	rewards to the draft, then log once the update succeeded:

		DataService:Update(player, function(draft)
			GrantService.ApplyToDraft(draft, rewards)
		end)
		GrantService:LogGrant(player, rewards, Enum.AnalyticsEconomyTransactionType.IAP, "Coins100")

	Roblox analytics allows at most 5 currency types and 100 item SKUs per experience.
]=]

local AnalyticsService = game:GetService("AnalyticsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataTemplate = require(ReplicatedStorage.Shared.Data.DataTemplate)
local Products = require(ReplicatedStorage.Shared.Data.Products)
local DataService = require(script.Parent.DataService)

type Data = DataTemplate.Data
type Rewards = Products.Rewards

local GrantService = {}

--|| Private ||--

local function isValidAmount(amount: number): boolean
	return amount > 0 and amount < math.huge
end

--|| Public ||--

-- Adds the rewards to a writable data draft. Errors on an unknown currency or a bad amount, so
-- the surrounding DataService:Update changes nothing.
function GrantService.ApplyToDraft(draft: Data, rewards: Rewards)
	local fields = draft :: any
	for currency, amount in rewards do
		if type(fields[currency]) ~= "number" then
			error(`[GrantService] "{currency}" is not a number field of player data`)
		end
		if not isValidAmount(amount) then
			error(`[GrantService] Invalid amount {amount} for "{currency}"`)
		end
		fields[currency] += amount
	end
end

-- Logs a grant that already happened. Analytics must never break a grant, so errors only warn.
function GrantService:LogGrant(
	player: Player,
	rewards: Rewards,
	transactionType: Enum.AnalyticsEconomyTransactionType,
	sku: string?
)
	local data = DataService:GetData(player) :: any
	if data == nil then
		return
	end

	for currency, amount in rewards do
		local ok, err = pcall(
			AnalyticsService.LogEconomyEvent,
			AnalyticsService,
			player,
			Enum.AnalyticsEconomyFlowType.Source,
			currency,
			amount,
			data[currency],
			transactionType.Name,
			sku or currency
		)
		if not ok then
			warn(`[GrantService] Could not log economy event for {currency}:`, err)
		end
	end
end

-- Gives the rewards and logs them. Returns false if the player's data isn't loaded or a reward is
-- invalid.
function GrantService:Give(
	player: Player,
	rewards: Rewards,
	transactionType: Enum.AnalyticsEconomyTransactionType,
	sku: string?
): boolean
	local ok = DataService:Update(player, function(draft)
		GrantService.ApplyToDraft(draft, rewards)
		return nil
	end)
	if ok then
		self:LogGrant(player, rewards, transactionType, sku)
	end
	return ok
end

return GrantService
