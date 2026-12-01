--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	What a player may see or buy under Roblox policy (country, age, platform). Filled in on the
	server by ComplianceService from PolicyService, and synced to the client as State.policy.

	RESTRICTED is used until the real policy has loaded, and whenever PolicyService fails:
	a policy check must fail closed.
]=]

export type Policy = {
	-- Paid random items (eggs, gacha, rerolls bought with Robux or Robux-bought currency)
	-- must be hidden or disabled
	PaidRandomItemsRestricted: boolean,
	-- Items bought with Robux or Robux-bought currency may be traded
	PaidItemTradingAllowed: boolean,
	-- Immersive ads may be shown
	AdsAllowed: boolean,
	-- Subscriptions may be sold
	SubscriptionsAllowed: boolean,
}

local RESTRICTED: Policy = table.freeze({
	PaidRandomItemsRestricted = true,
	PaidItemTradingAllowed = false,
	AdsAllowed = false,
	SubscriptionsAllowed = false,
})

return table.freeze({
	RESTRICTED = RESTRICTED,
})
