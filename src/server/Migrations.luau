--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Saved-data migrations, run by DataService when a profile loads, before Reconcile.
	Entry N upgrades a profile from DataVersion N to N + 1, so the current version is
	#Migrations + 1 and DataTemplate.DataVersion must match it.

	To rename a saved key from Gold to Coins, append an entry and bump DataTemplate.DataVersion:

		function(data)
			data.Coins = data.Gold
			data.Gold = nil
		end

	Append only: never edit or reorder an entry that has shipped, players' data already went
	through it. A migration runs on a copy; if it errors the player is kicked and nothing is saved.
]=]

export type Migration = (data: { [string]: any }) -> ()

local Migrations: { Migration } = {}

return table.freeze(Migrations)
