--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Text button with a hover/press spring animation and a click sound. Works with mouse, touch and
	gamepad selection (it animates while selected).

		React.createElement(Button, {
			Text = "Play",
			Size = UDim2.fromScale(0.2, 0.1),
			AspectRatio = 3,
			OnActivated = function() ... end,
		})

	It plays its click through SoundController: the one controller components may use, so UI
	feedback sounds live in one place.
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local ReactSpring = require(ReplicatedStorage.Packages.ReactSpring)

local SoundController = require(script.Parent.Parent.Parent.Controllers.SoundController)
local Theme = require(script.Parent.Parent.Theme)

export type Props = {
	Text: string,
	Size: UDim2?,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	-- Width / height. Keeps the button's shape on every screen; the width scale wins.
	AspectRatio: number?,
	LayoutOrder: number?,
	Color: Color3?,
	OnActivated: (() -> ())?,
}

local DEFAULT_SIZE = UDim2.fromScale(0.2, 0.1)

local function Button(props: Props)
	local hovered, setHovered = React.useState(false)
	local pressed, setPressed = React.useState(false)

	local styles = ReactSpring.useSpring({
		scale = if pressed then 0.94 elseif hovered then 1.05 else 1,
		config = { tension = 400, friction = 22 },
	}, { hovered, pressed })

	return React.createElement("TextButton", {
		Text = props.Text,
		Size = props.Size or DEFAULT_SIZE,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		BackgroundColor3 = props.Color or (if hovered then Theme.Colors.SurfaceHover else Theme.Colors.Surface),
		AutoButtonColor = false,
		FontFace = Theme.Font,
		TextColor3 = Theme.Colors.Text,
		TextScaled = true,

		[React.Event.MouseEnter] = function()
			setHovered(true)
		end,
		[React.Event.MouseLeave] = function()
			setHovered(false)
			setPressed(false)
		end,
		[React.Event.SelectionGained] = function()
			setHovered(true)
		end,
		[React.Event.SelectionLost] = function()
			setHovered(false)
			setPressed(false)
		end,
		[React.Event.MouseButton1Down] = function()
			setPressed(true)
		end,
		[React.Event.MouseButton1Up] = function()
			setPressed(false)
		end,
		[React.Event.Activated] = function()
			SoundController:Play("UI_Click")
			if props.OnActivated then
				props.OnActivated()
			end
		end,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = Theme.CornerRadius }),
		Padding = React.createElement("UIPadding", {
			PaddingTop = Theme.Padding,
			PaddingBottom = Theme.Padding,
			PaddingLeft = Theme.Padding,
			PaddingRight = Theme.Padding,
		}),
		TextSize = React.createElement("UITextSizeConstraint", {
			MinTextSize = Theme.TextSize.Min,
			MaxTextSize = Theme.TextSize.Button,
		}),
		AspectRatio = if props.AspectRatio
			then React.createElement("UIAspectRatioConstraint", { AspectRatio = props.AspectRatio })
			else nil,
		Scale = React.createElement("UIScale", { Scale = styles.scale }),
	})
end

return Button
