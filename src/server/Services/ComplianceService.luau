--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Reads each player's Roblox policy (PolicyService) once on join, so features can follow the
	rules for the player's country, age and platform. Until it loads, or if it fails, the player
	gets the restricted policy (fail closed).

		if ComplianceService:GetPolicy(player).PaidRandomItemsRestricted then
			return -- no paid eggs / gacha for this player
		end

	The client sees the same values in State.policy (to hide the UI); the server still checks.
]=]

local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local Policy = require(ReplicatedStorage.Shared.Policy)
local SyncKeys = require(ReplicatedStorage.Shared.SyncKeys)
local onPlayerAdded = require(ReplicatedStorage.Shared.Utils.PlayerAdded)
local SyncService = require(script.Parent.SyncService)

type Policy = Policy.Policy

local FETCH_ATTEMPTS = 3
local RETRY_DELAY = 2

local ComplianceService = {}

local policies = Charm.atom({} :: { [number]: Policy })

--|| Private ||--

local function fetchPolicy(player: Player): Policy?
	for attempt = 1, FETCH_ATTEMPTS do
		local ok, info = pcall(PolicyService.GetPolicyInfoForPlayerAsync, PolicyService, player)
		if ok then
			return table.freeze({
				PaidRandomItemsRestricted = info.ArePaidRandomItemsRestricted ~= false,
				PaidItemTradingAllowed = info.IsPaidItemTradingAllowed == true,
				AdsAllowed = info.AreAdsAllowed == true,
				SubscriptionsAllowed = info.IsEligibleToPurchaseSubscription == true,
			})
		end

		warn(`[ComplianceService] Policy fetch {attempt}/{FETCH_ATTEMPTS} failed for {player.Name}:`, info)
		if attempt < FETCH_ATTEMPTS then
			task.wait(RETRY_DELAY * attempt)
		end
	end
	return nil
end

local function loadPolicy(player: Player)
	local policy = fetchPolicy(player)
	if policy == nil or player.Parent ~= Players then
		return
	end

	local userId = player.UserId
	policies(function(current)
		local nextPolicies = table.clone(current)
		nextPolicies[userId] = policy
		return nextPolicies
	end)
end

--|| Public ||--

function ComplianceService:GetPolicy(player: Player): Policy
	return Charm.untracked(policies)[player.UserId] or Policy.RESTRICTED
end

--|| Lifecycle ||--

function ComplianceService:Init()
	SyncService:AddPlayerSignal(SyncKeys.Policy, function(player)
		local userId = player.UserId
		return Charm.computed(function()
			return policies()[userId] or Policy.RESTRICTED
		end)
	end)
end

function ComplianceService:Start()
	onPlayerAdded(loadPolicy)

	Players.PlayerRemoving:Connect(function(player)
		policies(function(current)
			local nextPolicies = table.clone(current)
			nextPolicies[player.UserId] = nil
			return nextPolicies
		end)
	end)
end

return ComplianceService
