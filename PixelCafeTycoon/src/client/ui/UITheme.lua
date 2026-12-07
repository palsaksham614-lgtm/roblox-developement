-- UITheme: shared look for the whole game (dark navy panels, big
-- rounded buttons) so every screen reads like a real tycoon UI.
local UITheme = {}

UITheme.Colors = {
	BG = Color3.fromRGB(18, 20, 30),
	Panel = Color3.fromRGB(30, 33, 48),
	PanelLight = Color3.fromRGB(42, 46, 66),
	Stroke = Color3.fromRGB(84, 92, 120),
	White = Color3.fromRGB(255, 255, 255),
	Dim = Color3.fromRGB(165, 172, 195),
	Green = Color3.fromRGB(46, 204, 113),
	GreenDark = Color3.fromRGB(32, 160, 86),
	Orange = Color3.fromRGB(243, 156, 18),
	Blue = Color3.fromRGB(52, 152, 219),
	Purple = Color3.fromRGB(155, 89, 182),
	Red = Color3.fromRGB(231, 76, 60),
	Gold = Color3.fromRGB(241, 196, 15),
	Teal = Color3.fromRGB(0, 210, 180),
}

function UITheme.corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 14)
	c.Parent = parent
	return c
end

function UITheme.stroke(parent, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or UITheme.Colors.Stroke
	s.Thickness = thickness or 2
	s.Parent = parent
	return s
end

function UITheme.pad(parent, l, r, t, b)
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, l or 14)
	p.PaddingRight = UDim.new(0, r or 14)
	p.PaddingTop = UDim.new(0, t or 12)
	p.PaddingBottom = UDim.new(0, b or 12)
	p.Parent = parent
	return p
end

function UITheme.label(parent, text, size, color, bold, align)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	l.TextScaled = false
	l.TextSize = size or 20
	l.TextColor3 = color or UITheme.Colors.White
	l.TextXAlignment = align or Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.Text = text
	l.TextStrokeTransparency = 0.75
	l.Parent = parent
	return l
end

-- Chunky tycoon button with icon line + caption line
function UITheme.button(parent, name, text, caption, color, pos, size)
	local b = Instance.new("TextButton")
	b.Name = name
	b.AutoButtonColor = true
	b.BackgroundColor3 = color
	b.Size = size or UDim2.fromOffset(86, 78)
	b.Position = pos or UDim2.new()
	b.Text = ""
	b.Parent = parent
	UITheme.corner(b, 16)
	UITheme.stroke(b, Color3.fromRGB(0, 0, 0), 0)
	local icon = UITheme.label(b, text, 30, UITheme.Colors.White, true, Enum.TextXAlignment.Center)
	icon.Name = "Icon"
	icon.Size = UDim2.new(1, 0, 0, 40)
	icon.Position = UDim2.new(0, 0, 0, 6)
	icon.TextStrokeTransparency = 0.5
	local cap = UITheme.label(b, caption or "", 15, UITheme.Colors.White, true, Enum.TextXAlignment.Center)
	cap.Name = "Caption"
	cap.Size = UDim2.new(1, 0, 0, 22)
	cap.Position = UDim2.new(0, 0, 1, -24)
	cap.TextStrokeTransparency = 0.5
	return b
end

function UITheme.panel(parent, name, title, subtitle, size, pos)
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundColor3 = UITheme.Colors.Panel
	f.Size = size or UDim2.fromOffset(760, 520)
	f.Position = pos or UDim2.new(0.5, -(size and size.X.Offset or 760) / 2, 0.5, -(size and size.Y.Offset or 520) / 2)
	f.Visible = false
	f.Parent = parent
	UITheme.corner(f, 18)
	UITheme.stroke(f)

	local titleL = UITheme.label(f, title, 30, UITheme.Colors.White, true)
	titleL.Size = UDim2.new(1, -120, 0, 40)
	titleL.Position = UDim2.fromOffset(18, 10)
	local sub = UITheme.label(f, subtitle or "", 16, UITheme.Colors.Dim)
	sub.Size = UDim2.new(1, -120, 0, 26)
	sub.Position = UDim2.fromOffset(18, 50)

	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.Text = "✕"
	close.Font = Enum.Font.GothamBold
	close.TextSize = 22
	close.TextColor3 = UITheme.Colors.White
	close.BackgroundColor3 = UITheme.Colors.Red
	close.Size = UDim2.fromOffset(44, 44)
	close.Position = UDim2.new(1, -58, 0, 14)
	close.Parent = f
	UITheme.corner(close, 22)

	-- bottom status bar (cash lives here, like real tycoon panels)
	local bar = Instance.new("Frame")
	bar.Name = "StatusBar"
	bar.BackgroundColor3 = UITheme.Colors.BG
	bar.Size = UDim2.new(1, 0, 0, 44)
	bar.Position = UDim2.new(0, 0, 1, -44)
	bar.Parent = f
	UITheme.corner(bar, 18)
	return f
end

return UITheme
