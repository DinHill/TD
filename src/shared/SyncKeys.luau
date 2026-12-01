--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Names of the state synced from server to client with CharmSync.
	The server (SyncService) and the client (SyncController) must use the same keys.
]=]

local SyncKeys = {
	-- Per-player state: the real key is `<key>-<UserId>` (see SyncKeys.forPlayer)
	PlayerData = "playerData",
	GamePasses = "gamePasses",
	Policy = "policy",
}

function SyncKeys.forPlayer(key: string, userId: number): string
	return `{key}-{userId}`
end

return table.freeze(SyncKeys)
