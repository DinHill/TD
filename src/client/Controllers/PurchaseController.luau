--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Opens Roblox purchase prompts by name (names and ids are in Shared/Data/Products).
	What a purchase gives is handled on the server by PurchaseService.

		PurchaseController:PromptProduct("Coins100")
		PurchaseController:PromptGamePass("VIP")
		PurchaseController:OwnsGamePass("VIP")  --> true / false
]=]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local Products = require(ReplicatedStorage.Shared.Data.Products)
local State = require(script.Parent.Parent.State)

local PurchaseController = {}

--|| Private ||--

local function getId(entry: { Id: number }?, name: string, kind: string): number?
	if entry == nil or entry.Id == 0 then
		warn(`[PurchaseController] {kind} "{name}" has no id in Products`)
		return nil
	end
	return entry.Id
end

--|| Public ||--

function PurchaseController:PromptProduct(name: string)
	local id = getId(Products.DeveloperProducts[name], name, "Product")
	if id then
		MarketplaceService:PromptProductPurchase(Players.LocalPlayer, id)
	end
end

function PurchaseController:PromptGamePass(name: string)
	if self:OwnsGamePass(name) then
		return
	end
	local id = getId(Products.GamePasses[name], name, "Game pass")
	if id then
		MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, id)
	end
end

function PurchaseController:OwnsGamePass(name: string): boolean
	return Charm.untracked(State.gamePasses)[name] == true
end

return PurchaseController
