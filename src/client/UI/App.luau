--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Root of the UI. The HUD is always shown; menus open one at a time through State.openScreen.
	To add a menu: create it in Screens/, add it to SCREENS below, then open it with
	State.openScreen("YourMenu").

	The ScreenGui keeps its content inside the core UI safe area (clear of the Roblox top bar
	and of phone notches), so screens can position with plain Scale.
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

local State = require(script.Parent.Parent.State)
local HUD = require(script.Parent.Screens.HUD)
local Settings = require(script.Parent.Screens.Settings)

local SCREENS: { [string]: () -> any } = {
	Settings = Settings,
}

local function App()
	local openScreen = ReactCharm.useAtom(State.openScreen)
	local screen = if openScreen then SCREENS[openScreen] else nil

	-- Named "GameUI" by its key in UI/init
	return React.createElement("ScreenGui", {
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		HUD = React.createElement(HUD),
		Screen = if screen then React.createElement(screen) else nil,
	})
end

return App
