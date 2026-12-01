--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Developer products and game passes, by name. Copy the ids from the Creator Dashboard.
	An id of 0 means "not set up yet" and is ignored.

	A developer product with `Rewards` is granted automatically (through GrantService). A product
	that does something else needs a handler in PurchaseService (PRODUCT_HANDLERS).
	Game pass perks are defined on the server, in PurchaseService (GAME_PASS_HANDLERS).

	Prices are not stored here: Roblox sets them per region, so read them with
	MarketplaceService:GetProductInfoAsync when a shop needs to show them.
	The client prompts purchases by name through PurchaseController.
]=]

-- Amount to give per currency field of the player's data, e.g. { Coins = 100 }
export type Rewards = { [string]: number }

export type DeveloperProduct = {
	Id: number,
	Rewards: Rewards?,
}

export type GamePass = {
	Id: number,
}

export type Products = {
	DeveloperProducts: { [string]: DeveloperProduct },
	GamePasses: { [string]: GamePass },
}

local Products: Products = {
	DeveloperProducts = {
		Coins100 = { Id = 0, Rewards = { Coins = 100 } }, -- TODO: tune
	},

	GamePasses = {
		VIP = { Id = 0 },
	},
}

local function deepFreeze(value: any)
	if type(value) ~= "table" or table.isfrozen(value) then
		return
	end
	for _, child in value do
		deepFreeze(child)
	end
	table.freeze(value)
end

deepFreeze(Products)

return Products
