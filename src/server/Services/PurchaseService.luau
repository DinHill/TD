--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Handles Robux purchases.

	Developer products (bought many times, e.g. coins):
	  - add the product in Shared/Data/Products.luau with its Rewards; it is granted automatically
	  - a product that does something other than give currency needs a handler in PRODUCT_HANDLERS
	  A purchase is only confirmed to Roblox once it is saved, so it can't be lost or granted twice,
	  even if the server crashes. If the save can't be confirmed in time, Roblox retries it later.

	Game passes (bought once, e.g. VIP):
	  - add the pass id in Shared/Data/Products.luau
	  - optionally add a perk in GAME_PASS_HANDLERS
	  - check ownership anywhere with PurchaseService:OwnsGamePass(player, "VIP")
	  Ownership is synced to the client (State.gamePasses).
]=]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local DataTemplate = require(ReplicatedStorage.Shared.Data.DataTemplate)
local Products = require(ReplicatedStorage.Shared.Data.Products)
local SyncKeys = require(ReplicatedStorage.Shared.SyncKeys)
local onPlayerAdded = require(ReplicatedStorage.Shared.Utils.PlayerAdded)
local DataService = require(script.Parent.DataService)
local GrantService = require(script.Parent.GrantService)
local SyncService = require(script.Parent.SyncService)

type Data = DataTemplate.Data
type Profile = DataService.Profile
type ProductHandler = (player: Player, data: Data) -> ()

local PURCHASE_ID_CACHE_SIZE = 100
-- How long a receipt waits for data to load / for its save before letting Roblox retry it later
local DATA_WAIT_TIMEOUT = 10
local SAVE_TIMEOUT = 15

-- Developer products that do more than give Rewards. Change `data` in place; it is saved right
-- after, together with the purchase id. Must not yield.
local PRODUCT_HANDLERS: { [string]: ProductHandler } = {}

-- Game pass perks, run once when the player is found to own the pass (on join, or right after
-- buying). Perks that live on the character (speed, tools) must also be applied on respawn.
local GAME_PASS_HANDLERS: { [string]: (player: Player) -> () } = {
	VIP = function(_player) end,
}

local PurchaseService = {}

local productNamesById: { [number]: string } = {}
local gamePassNamesById: { [number]: string } = {}
local ownedGamePasses = Charm.atom({} :: { [number]: { [string]: boolean } })

--|| Developer products ||--

local function getProductHandler(productName: string): ProductHandler?
	local custom = PRODUCT_HANDLERS[productName]
	if custom then
		return custom
	end

	local rewards = Products.DeveloperProducts[productName].Rewards
	if rewards then
		return function(_player, data)
			GrantService.ApplyToDraft(data, rewards)
		end
	end
	return nil
end

local function isPurchaseSaved(profile: Profile, purchaseId: string): boolean
	local savedCache = profile.LastSavedData and profile.LastSavedData.PurchaseIdCache
	return savedCache ~= nil and table.find(savedCache, purchaseId) ~= nil
end

local function grantProduct(player: Player, productName: string, purchaseId: string, handler: ProductHandler): boolean
	local data = DataService:GetData(player)
	if data and table.find(data.PurchaseIdCache, purchaseId) then
		return true -- already granted, only waiting for the save
	end

	local ok = DataService:Update(player, function(draft)
		handler(player, draft)

		local cache = draft.PurchaseIdCache
		while #cache >= PURCHASE_ID_CACHE_SIZE do
			table.remove(cache, 1)
		end
		table.insert(cache, purchaseId)
		return nil
	end)

	local rewards = Products.DeveloperProducts[productName].Rewards
	if ok and rewards and PRODUCT_HANDLERS[productName] == nil then
		GrantService:LogGrant(player, rewards, Enum.AnalyticsEconomyTransactionType.IAP, productName)
	end
	return ok
end

-- Yields until `signal` fires or `timeout` seconds pass.
local function waitWithTimeout(signal: { Connect: (self: any, listener: (...any) -> ()) -> any }, timeout: number)
	local thread = coroutine.running()
	local resumed = false
	local function resume()
		if not resumed then
			resumed = true
			task.spawn(thread)
		end
	end

	local connection = signal:Connect(resume)
	local timer = task.delay(timeout, resume)
	coroutine.yield()

	connection:Disconnect()
	if coroutine.status(timer) == "suspended" then
		task.cancel(timer)
	end
end

-- Yields until the purchase is saved to the DataStore. Returns false if the player leaves or the
-- save isn't confirmed within SAVE_TIMEOUT.
local function waitForSave(profile: Profile, purchaseId: string): boolean
	local deadline = os.clock() + SAVE_TIMEOUT
	while profile:IsActive() and os.clock() < deadline do
		if isPurchaseSaved(profile, purchaseId) then
			return true
		end
		profile:Save()
		waitWithTimeout(profile.OnAfterSave, deadline - os.clock())
	end
	return isPurchaseSaved(profile, purchaseId)
end

local function processReceipt(receipt: { [string]: any }): Enum.ProductPurchaseDecision
	local notProcessed = Enum.ProductPurchaseDecision.NotProcessedYet

	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if player == nil then
		return notProcessed -- Roblox retries next time the player joins
	end

	local productName = productNamesById[receipt.ProductId]
	local handler = productName and getProductHandler(productName)
	if productName == nil or handler == nil then
		-- Roblox keeps retrying this receipt until a handler exists, so make it loud
		warn(
			`[PurchaseService] No handler for product {receipt.ProductId} ({productName or "not in Products"}).`
				.. " Add Rewards in Products.luau or a PRODUCT_HANDLERS entry."
		)
		return notProcessed
	end

	if DataService:WaitForData(player, DATA_WAIT_TIMEOUT) == nil then
		return notProcessed
	end
	local profile = DataService:GetProfile(player)
	if profile == nil or not profile:IsActive() then
		return notProcessed
	end

	local purchaseId: string = receipt.PurchaseId
	if not grantProduct(player, productName, purchaseId, handler) then
		return notProcessed
	end

	if waitForSave(profile, purchaseId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return notProcessed
end

--|| Game passes ||--

local function setGamePassOwned(player: Player, passName: string)
	local userId = player.UserId
	ownedGamePasses(function(current)
		local nextOwned = table.clone(current)
		local passes = table.clone(nextOwned[userId] or {})
		passes[passName] = true
		nextOwned[userId] = passes
		return nextOwned
	end)

	local handler = GAME_PASS_HANDLERS[passName]
	if handler then
		task.spawn(handler, player)
	end
end

local function loadGamePasses(player: Player)
	for passName, pass in Products.GamePasses do
		if pass.Id == 0 then
			continue
		end

		local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, pass.Id)
		if not ok then
			warn(`[PurchaseService] Could not check game pass {passName} for {player.Name}:`, owns)
		elseif owns and player.Parent == Players then
			setGamePassOwned(player, passName)
		end
	end
end

--|| Public ||--

function PurchaseService:OwnsGamePass(player: Player, passName: string): boolean
	local passes = Charm.untracked(ownedGamePasses)[player.UserId]
	return passes ~= nil and passes[passName] == true
end

--|| Lifecycle ||--

function PurchaseService:Init()
	for name, product in Products.DeveloperProducts do
		if product.Id ~= 0 then
			productNamesById[product.Id] = name
		end
	end
	for name, pass in Products.GamePasses do
		if pass.Id ~= 0 then
			gamePassNamesById[pass.Id] = name
		end
	end

	SyncService:AddPlayerSignal(SyncKeys.GamePasses, function(player)
		local userId = player.UserId
		return Charm.computed(function()
			return ownedGamePasses()[userId] or {}
		end)
	end)
end

function PurchaseService:Start()
	-- Only one script in the whole game may set ProcessReceipt
	MarketplaceService.ProcessReceipt = processReceipt

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		local passName = gamePassNamesById[passId]
		if purchased and passName then
			setGamePassOwned(player, passName)
		end
	end)

	onPlayerAdded(loadGamePasses)

	Players.PlayerRemoving:Connect(function(player)
		ownedGamePasses(function(current)
			local nextOwned = table.clone(current)
			nextOwned[player.UserId] = nil
			return nextOwned
		end)
	end)
end

return PurchaseService
