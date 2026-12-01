--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Example controller - copy this file to start a new one. The file name must end with "Controller".
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local State = require(script.Parent.Parent.State)

local TemplateController = {}

--|| Lifecycle ||--

-- Runs first, one controller at a time. Set up this controller's own state; don't call other controllers.
function TemplateController:Init() end

-- Runs after every Init, in parallel. Safe to use other controllers and to yield.
function TemplateController:Start()
	-- Example: react when the player's coins change
	Charm.subscribe(function()
		local data = State.playerData()
		return data and data.Coins
	end, function(_coins) end)
end

return TemplateController
