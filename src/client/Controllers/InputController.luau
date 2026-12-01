--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	The one place input is bound, using Roblox's Input Action System. Actions and their default
	keys are data in Shared/Data/InputActions.luau.

		InputController:OnPressed("ToggleSettings", function() ... end)
		InputController:OnReleased("Sprint", function() ... end)
		InputController:BindButton("Sprint", sprintButton)   -- on-screen (touch) button
		InputController:SetEnabled(false)                     -- e.g. during a cutscene

	Connections returned by OnPressed / OnReleased should be cleaned up by the caller (Trove).
]=]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InputActions = require(ReplicatedStorage.Shared.Data.InputActions)

local CONTEXT_NAME = "GameInput"

local InputController = {}

local context: InputContext? = nil
local actions: { [string]: InputAction } = {}

--|| Private ||--

local function addKeyBindings(action: InputAction, keyCodes: { Enum.KeyCode }?)
	if keyCodes == nil then
		return
	end
	for _, keyCode in keyCodes do
		local binding = Instance.new("InputBinding")
		binding.Name = keyCode.Name
		binding.KeyCode = keyCode
		binding.Parent = action
	end
end

local function getAction(name: string): InputAction
	local action: InputAction? = actions[name]
	if action == nil then
		error(`[InputController] Unknown action "{name}" - add it to Shared/Data/InputActions.luau`, 3)
	end
	return action
end

--|| Public ||--

function InputController:GetAction(name: string): InputAction
	return getAction(name)
end

function InputController:OnPressed(name: string, callback: () -> ()): RBXScriptConnection
	return getAction(name).Pressed:Connect(callback)
end

function InputController:OnReleased(name: string, callback: () -> ()): RBXScriptConnection
	return getAction(name).Released:Connect(callback)
end

-- Makes an on-screen button trigger the action (touch players have no keys). Destroying the
-- button removes the binding with it.
function InputController:BindButton(name: string, button: GuiButton): InputBinding
	local binding = Instance.new("InputBinding")
	binding.Name = `Button_{button.Name}`
	binding.UIButton = button
	binding.Parent = getAction(name)

	button.Destroying:Once(function()
		binding:Destroy()
	end)
	return binding
end

function InputController:SetEnabled(enabled: boolean)
	if context then
		context.Enabled = enabled
	end
end

--|| Lifecycle ||--

function InputController:Init()
	local newContext = Instance.new("InputContext")
	newContext.Name = CONTEXT_NAME

	for name, config in InputActions do
		local action = Instance.new("InputAction")
		action.Name = name
		action.Type = Enum.InputActionType.Bool
		action.DisplayName = config.DisplayName or name

		addKeyBindings(action, config.Keyboard)
		addKeyBindings(action, config.Gamepad)

		action.Parent = newContext
		actions[name] = action
	end

	-- PlayerScripts is client-only and never reset on respawn
	newContext.Parent = Players.LocalPlayer:FindFirstChildOfClass("PlayerScripts")
	context = newContext
end

return InputController
