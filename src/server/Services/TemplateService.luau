--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Example service - copy this file to start a new one. The file name must end with "Service".
	Games with combat/death/revive set up characters in one lifecycle service instead of
	CharacterAdded (see docs/systems/player-lifecycle.md).
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local onPlayerAdded = require(ReplicatedStorage.Shared.Utils.PlayerAdded)
local DataService = require(script.Parent.DataService)

local TemplateService = {}

--|| Private ||--

local function onCharacterAdded(_player: Player, _character: Model) end

--|| Public ||--

-- Other services call this with: require(script.Parent.TemplateService):Example(player)
function TemplateService:Example(player: Player): number?
	local data = DataService:GetData(player)
	return data and data.Coins
end

--|| Lifecycle ||--

-- Runs first, one service at a time. Set up this service's own state; don't call other services.
function TemplateService:Init() end

-- Runs after every Init, in parallel. Safe to use other services and to yield.
function TemplateService:Start()
	onPlayerAdded(function(player)
		-- The Player is destroyed when they leave, which disconnects this
		player.CharacterAdded:Connect(function(character)
			onCharacterAdded(player, character)
		end)
		if player.Character then
			onCharacterAdded(player, player.Character)
		end
	end)
end

return TemplateService
