--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Settings menu: music volume, sound effects volume, low graphics.
	Changes apply instantly and are saved by SettingsController.
]=]

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local React = require(ReplicatedStorage.Packages.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

local SettingsController = require(script.Parent.Parent.Parent.Controllers.SettingsController)
local State = require(script.Parent.Parent.Parent.State)
local Theme = require(script.Parent.Parent.Theme)
local Button = require(script.Parent.Parent.Components.Button)
local Slider = require(script.Parent.Parent.Components.Slider)
local Toggle = require(script.Parent.Parent.Components.Toggle)

-- Panel width / height, and its size limits in pixels
local PANEL_ASPECT = 1.2
local PANEL_MIN_SIZE = Vector2.new(280, 233)
local PANEL_MAX_SIZE = Vector2.new(480, 400)

local function Settings()
	local settings = ReactCharm.useAtom(State.settings)
	local panelRef = React.useRef(nil :: Frame?)

	-- Gamepad players start with the menu selected; selection is released when it closes
	React.useEffect(function()
		local panel = panelRef.current
		if panel and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService:Select(panel)
		end
		return function()
			if panel and GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
				GuiService.SelectedObject = nil
			end
		end
	end, {})

	return React.createElement("Frame", {
		ref = panelRef,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.4, 0.6),
		BackgroundColor3 = Theme.Colors.Background,
	}, {
		AspectRatio = React.createElement("UIAspectRatioConstraint", { AspectRatio = PANEL_ASPECT }),
		SizeLimit = React.createElement("UISizeConstraint", {
			MinSize = PANEL_MIN_SIZE,
			MaxSize = PANEL_MAX_SIZE,
		}),
		Corner = React.createElement("UICorner", { CornerRadius = Theme.PanelCornerRadius }),
		Padding = React.createElement("UIPadding", {
			PaddingTop = Theme.Padding,
			PaddingBottom = Theme.Padding,
			PaddingLeft = Theme.Padding,
			PaddingRight = Theme.Padding,
		}),

		Title = React.createElement("TextLabel", {
			Text = "Settings",
			Size = UDim2.fromScale(0.8, 0.14),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextColor3 = Theme.Colors.Text,
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, {
			TextSize = React.createElement("UITextSizeConstraint", {
				MinTextSize = Theme.TextSize.Min,
				MaxTextSize = Theme.TextSize.Title,
			}),
		}),

		Close = React.createElement(Button, {
			Text = "X",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromScale(0.12, 0.14),
			AspectRatio = 1,
			OnActivated = function()
				State.openScreen(nil)
			end,
		}),

		Options = React.createElement("Frame", {
			Position = UDim2.fromScale(0, 0.2),
			Size = UDim2.fromScale(1, 0.8),
			BackgroundTransparency = 1,
		}, {
			Layout = React.createElement("UIListLayout", {
				Padding = UDim.new(0.04, 0),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Music = React.createElement(Slider, {
				Label = "Music",
				Value = settings.MusicVolume,
				Size = UDim2.fromScale(1, 0.3),
				LayoutOrder = 1,
				OnChanged = function(value)
					SettingsController:Set("MusicVolume", value)
				end,
			}),
			Sfx = React.createElement(Slider, {
				Label = "Sound effects",
				Value = settings.SfxVolume,
				Size = UDim2.fromScale(1, 0.3),
				LayoutOrder = 2,
				OnChanged = function(value)
					SettingsController:Set("SfxVolume", value)
				end,
			}),
			LowGraphics = React.createElement(Toggle, {
				Label = "Low graphics",
				Value = settings.LowGraphics,
				Size = UDim2.fromScale(1, 0.2),
				LayoutOrder = 3,
				OnChanged = function(value)
					SettingsController:Set("LowGraphics", value)
				end,
			}),
		}),
	})
end

return Settings
