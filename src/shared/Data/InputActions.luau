--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Every input action of the game and its default keys, by name. InputController turns these into
	Roblox Input Action System instances (InputContext > InputAction > InputBinding).

		InputController:OnPressed("ToggleSettings", function() ... end)

	Touch has no keys: on-screen buttons are bound with InputController:BindButton(name, button).
	Gameplay code and UI never hard-code keys; show key labels from the action's PreferredBinding.
]=]

export type ActionConfig = {
	Keyboard: { Enum.KeyCode }?,
	Gamepad: { Enum.KeyCode }?,
	-- Shown in controls/help UI
	DisplayName: string?,
}

local InputActions: { [string]: ActionConfig } = {
	ToggleSettings = {
		Keyboard = { Enum.KeyCode.P },
		Gamepad = { Enum.KeyCode.ButtonY },
		DisplayName = "Settings",
	},
}

for _, config in InputActions do
	table.freeze(config)
end

return table.freeze(InputActions)
