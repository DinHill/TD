--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Shared colors, fonts and sizes for the UI. Change them here to restyle every component at once.
	Text uses TextScaled with a UITextSizeConstraint; TextSize holds the max size per text role so
	text stays readable on large screens and doesn't overflow on phones.
]=]

return table.freeze({
	Colors = table.freeze({
		Background = Color3.fromRGB(24, 26, 33),
		Surface = Color3.fromRGB(38, 41, 51),
		SurfaceHover = Color3.fromRGB(52, 56, 69),
		Accent = Color3.fromRGB(88, 166, 255),
		Text = Color3.fromRGB(240, 242, 247),
		TextMuted = Color3.fromRGB(160, 166, 180),
		Off = Color3.fromRGB(80, 84, 96),
	}),

	Font = Font.fromEnum(Enum.Font.GothamBold),
	FontRegular = Font.fromEnum(Enum.Font.Gotham),

	TextSize = table.freeze({
		Min = 10,
		Body = 22,
		Button = 26,
		Title = 34,
	}),

	-- Buttons and small elements; panels are larger, so the same scale would look too round
	CornerRadius = UDim.new(0.15, 0),
	PanelCornerRadius = UDim.new(0.05, 0),
	-- Inner padding of panels and buttons, as a fraction of their size
	Padding = UDim.new(0.06, 0),

	-- Background transparency of HUD elements drawn over the game world
	HudTransparency = 0.2,
})
