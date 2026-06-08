local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui          = game:GetService("CoreGui")
local ContentProvider  = game:GetService("ContentProvider")

local lp             = Players.LocalPlayer
local lagEnabled     = false
local speedEnabled   = false
local lagAmount      = 0.1
local speedAmount    = 30
local lagKeybind     = nil
local speedKeybind   = nil
local waitingLag     = false
local waitingSpeed   = false
local sliderDragging = false
local uiScale        = 100

local LOGO_ID = "rbxassetid://93494794753969"
task.spawn(function() pcall(function() ContentProvider:PreloadAsync({LOGO_ID}) end) end)

-- ══ PALETTE ══════════════════════════════════════════════════════════════════
-- COL_BG: main body dark
local COL_BG         = Color3.fromRGB(13, 13, 17)
-- Header band is extra dark to match the near-black behind the H logo
local COL_HEADER_BG  = Color3.fromRGB(5, 5, 7)
local COL_ROW        = Color3.fromRGB(20, 20, 27)
-- Toggle OFF matches original Ice Hub toggle colour
local COL_TOGGLE_OFF = Color3.fromRGB(30, 40, 70)
-- Pink accent (border peak colour) — used for labels, slider fill, toggle ON
local COL_PINK       = Color3.fromRGB(220, 75, 175)
local COL_PINK_BRIGHT= Color3.fromRGB(255, 115, 205)
local COL_PINK_DIM   = Color3.fromRGB(160, 50, 130)
-- Slider knob: 80% white / 20% gray
local COL_KNOB       = Color3.fromRGB(204, 204, 204)

-- ══ ANIMATED BORDER GRADIENT ════════════════════════════════════════════════
-- dark pink → pink → white → pink → dark pink  (same as gui border)
local STROKE_CS = ColorSequence.new({
	ColorSequenceKeypoint.new(0,    Color3.fromRGB(80, 5, 60)),
	ColorSequenceKeypoint.new(0.25, COL_PINK_DIM),
	ColorSequenceKeypoint.new(0.5,  Color3.new(1, 1, 1)),
	ColorSequenceKeypoint.new(0.75, COL_PINK_DIM),
	ColorSequenceKeypoint.new(1,    Color3.fromRGB(80, 5, 60)),
})
local allStrokeGrads = {}

local function addAnimatedStroke(parent, thickness)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 1.5
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = Color3.new(1, 1, 1)
	s.Parent = parent
	local g = Instance.new("UIGradient")
	g.Color = STROKE_CS
	g.Rotation = 0
	g.Parent = s
	table.insert(allStrokeGrads, g)
	return s, g
end

-- ══ CLEANUP ══════════════════════════════════════════════════════════════════
if not CoreGui:FindFirstChild("HiddenUI") then
	Instance.new("Folder", CoreGui).Name = "HiddenUI"
end
if CoreGui.HiddenUI:FindFirstChild("IceHub_SpeedBypass") then
	CoreGui.HiddenUI.IceHub_SpeedBypass:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "IceHub_SpeedBypass"
gui.ResetOnSpawn = false
gui.Parent = CoreGui.HiddenUI

local scaleObj = Instance.new("UIScale")
scaleObj.Scale = 1

-- ══ MAIN FRAME ═══════════════════════════════════════════════════════════════
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 240, 0, 295)
main.Position = UDim2.new(0.5, -120, 0.5, -147)
main.BackgroundColor3 = COL_BG
main.BackgroundTransparency = 0.05
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Active = true
main.Parent = gui
scaleObj.Parent = main
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)
addAnimatedStroke(main, 2)

-- Body depth gradient
local bodyGrad = Instance.new("UIGradient")
bodyGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0,   Color3.fromRGB(20, 20, 28)),
	ColorSequenceKeypoint.new(0.4, COL_BG),
	ColorSequenceKeypoint.new(1,   Color3.fromRGB(8, 8, 11)),
})
bodyGrad.Rotation = 90
bodyGrad.Parent = main

-- ══ HEADER BAND ══════════════════════════════════════════════════════════════
-- Very dark, matching the darkness behind the H logo in the reference image
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 68)
header.Position = UDim2.new(0, 0, 0, 0)
header.BackgroundColor3 = COL_HEADER_BG
header.BorderSizePixel = 0
header.ZIndex = 3
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)

-- Square off bottom corners of header
local hFix = Instance.new("Frame")
hFix.Size = UDim2.new(1, 0, 0, 14)
hFix.Position = UDim2.new(0, 0, 1, -14)
hFix.BackgroundColor3 = COL_HEADER_BG
hFix.BorderSizePixel = 0
hFix.ZIndex = 3
hFix.Parent = header

-- Thin pink separator line at bottom of header
local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, -28, 0, 1)
headerLine.Position = UDim2.new(0, 14, 1, -1)
headerLine.BackgroundColor3 = COL_PINK
headerLine.BackgroundTransparency = 0.5
headerLine.BorderSizePixel = 0
headerLine.ZIndex = 4
headerLine.Parent = header

-- Logo 48×48
local logo = Instance.new("ImageLabel")
logo.Size = UDim2.new(0, 48, 0, 48)
logo.Position = UDim2.new(0, 10, 0, 10)
logo.BackgroundTransparency = 1
logo.Image = LOGO_ID
logo.ZIndex = 4
logo.Parent = header

-- Title "Humble Hub"
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -112, 0, 20)
title.Position = UDim2.new(0, 66, 0, 9)
title.BackgroundTransparency = 1
title.Text = "Humble Hub"
title.Font = Enum.Font.GothamBlack
title.TextSize = 16
title.TextColor3 = Color3.new(1, 1, 1)
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 4
title.Parent = header

-- Subtitle "speed bypass"
local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -112, 0, 14)
subtitle.Position = UDim2.new(0, 66, 0, 30)
subtitle.BackgroundTransparency = 1
subtitle.Text = "speed bypass"
subtitle.Font = Enum.Font.GothamMedium
subtitle.TextSize = 11
subtitle.TextColor3 = Color3.fromRGB(170, 165, 185)
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.ZIndex = 4
subtitle.Parent = header

-- Author "by sorenvyx" in pink
local author = Instance.new("TextLabel")
author.Size = UDim2.new(1, -112, 0, 12)
author.Position = UDim2.new(0, 66, 0, 46)
author.BackgroundTransparency = 1
author.Text = "by sorenvyx"
author.Font = Enum.Font.GothamMedium
author.TextSize = 10
author.TextColor3 = COL_PINK
author.TextXAlignment = Enum.TextXAlignment.Left
author.ZIndex = 4
author.Parent = header

-- ══ X / CLOSE BUTTON ═════════════════════════════════════════════════════════
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -36, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(200, 195, 210)
closeBtn.Font = Enum.Font.GothamBlack
closeBtn.TextSize = 12
closeBtn.BorderSizePixel = 0
closeBtn.AutoButtonColor = false
closeBtn.ZIndex = 5
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 7)
addAnimatedStroke(closeBtn, 1.5)

closeBtn.MouseEnter:Connect(function()
	TweenService:Create(closeBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(55,18,42) }):Play()
end)
closeBtn.MouseLeave:Connect(function()
	TweenService:Create(closeBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(28,28,38) }):Play()
end)

-- ══ SCALE BOX – sits below X button, top-right of header ═════════════════════
-- "Scale:" label + small TextBox, right-aligned under the close button

local scaleLabelInHeader = Instance.new("TextLabel")
scaleLabelInHeader.Size = UDim2.new(0, 34, 0, 12)
scaleLabelInHeader.Position = UDim2.new(1, -82, 0, 40)
scaleLabelInHeader.BackgroundTransparency = 1
scaleLabelInHeader.Text = "Scale:"
scaleLabelInHeader.Font = Enum.Font.GothamMedium
scaleLabelInHeader.TextSize = 9
scaleLabelInHeader.TextColor3 = Color3.fromRGB(140, 130, 155)
scaleLabelInHeader.TextXAlignment = Enum.TextXAlignment.Right
scaleLabelInHeader.ZIndex = 5
scaleLabelInHeader.Parent = header

local scaleBox = Instance.new("TextBox")
scaleBox.Size = UDim2.new(0, 40, 0, 18)
scaleBox.Position = UDim2.new(1, -38, 0, 36)
scaleBox.BackgroundColor3 = Color3.fromRGB(22, 22, 32)
scaleBox.BorderSizePixel = 0
scaleBox.Text = "100"
scaleBox.PlaceholderText = "100"
scaleBox.Font = Enum.Font.GothamBold
scaleBox.TextSize = 10
scaleBox.TextColor3 = COL_PINK_BRIGHT
scaleBox.ClearTextOnFocus = false
scaleBox.ZIndex = 5
scaleBox.Parent = header
Instance.new("UICorner", scaleBox).CornerRadius = UDim.new(0, 5)
addAnimatedStroke(scaleBox, 1)

scaleBox.FocusLost:Connect(function()
	local v = tonumber(scaleBox.Text)
	if v then
		v = math.clamp(math.floor(v), 70, 130)
		uiScale = v
		scaleBox.Text = tostring(v)
		TweenService:Create(scaleObj, TweenInfo.new(0.18, Enum.EasingStyle.Quint), { Scale = v / 100 }):Play()
	else
		scaleBox.Text = tostring(uiScale)
	end
end)

-- ══ REOPEN / TOGGLE BAR (stays visible when GUI is hidden) ═══════════════════
-- Pill-shaped bar: [H logo] [Humble Hub / speed bypass] [+ button]
local toggleBar = Instance.new("Frame")
toggleBar.Name = "ToggleBar"
toggleBar.Size = UDim2.new(0, 260, 0, 54)
toggleBar.Position = UDim2.new(0.5, -130, 0, 14)
toggleBar.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
toggleBar.BackgroundTransparency = 0.08
toggleBar.BorderSizePixel = 0
toggleBar.Visible = false
toggleBar.Active = true
toggleBar.Parent = gui
Instance.new("UICorner", toggleBar).CornerRadius = UDim.new(0, 16)
addAnimatedStroke(toggleBar, 2)

local tbGrad = Instance.new("UIGradient")
tbGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 20, 30)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 8, 12)),
})
tbGrad.Rotation = 90
tbGrad.Parent = toggleBar

local tbLogo = Instance.new("ImageLabel")
tbLogo.Size = UDim2.new(0, 36, 0, 36)
tbLogo.Position = UDim2.new(0, 9, 0.5, -18)
tbLogo.BackgroundTransparency = 1
tbLogo.Image = LOGO_ID
tbLogo.ZIndex = 2
tbLogo.Parent = toggleBar

local tbTitle = Instance.new("TextLabel")
tbTitle.Size = UDim2.new(1, -112, 0, 18)
tbTitle.Position = UDim2.new(0, 52, 0, 8)
tbTitle.BackgroundTransparency = 1
tbTitle.Text = "Humble Hub"
tbTitle.Font = Enum.Font.GothamBlack
tbTitle.TextSize = 14
tbTitle.TextColor3 = Color3.new(1, 1, 1)
tbTitle.TextXAlignment = Enum.TextXAlignment.Left
tbTitle.ZIndex = 2
tbTitle.Parent = toggleBar

local tbSub = Instance.new("TextLabel")
tbSub.Size = UDim2.new(1, -112, 0, 13)
tbSub.Position = UDim2.new(0, 52, 0, 28)
tbSub.BackgroundTransparency = 1
tbSub.Text = "speed bypass"
tbSub.Font = Enum.Font.GothamMedium
tbSub.TextSize = 10
tbSub.TextColor3 = Color3.fromRGB(160, 155, 175)
tbSub.TextXAlignment = Enum.TextXAlignment.Left
tbSub.ZIndex = 2
tbSub.Parent = toggleBar

local reopenBtn = Instance.new("TextButton")
reopenBtn.Size = UDim2.new(0, 32, 0, 32)
reopenBtn.Position = UDim2.new(1, -42, 0.5, -16)
reopenBtn.BackgroundColor3 = Color3.fromRGB(22, 18, 30)
reopenBtn.Text = "+"
reopenBtn.TextColor3 = Color3.new(1, 1, 1)
reopenBtn.Font = Enum.Font.GothamBlack
reopenBtn.TextSize = 18
reopenBtn.BorderSizePixel = 0
reopenBtn.AutoButtonColor = false
reopenBtn.ZIndex = 3
reopenBtn.Parent = toggleBar
Instance.new("UICorner", reopenBtn).CornerRadius = UDim.new(0, 8)
addAnimatedStroke(reopenBtn, 1.5)

reopenBtn.MouseEnter:Connect(function()
	TweenService:Create(reopenBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(55, 18, 42) }):Play()
end)
reopenBtn.MouseLeave:Connect(function()
	TweenService:Create(reopenBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(22, 18, 30) }):Play()
end)

do
	local tbDrag, tbDragStart, tbStartPos = false, nil, nil
	toggleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			tbDrag      = true
			tbDragStart = input.Position
			tbStartPos  = toggleBar.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if tbDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta    = input.Position - tbDragStart
			local viewport = workspace.CurrentCamera.ViewportSize
			local nx = math.clamp(tbStartPos.X.Offset + delta.X, 0, viewport.X - toggleBar.AbsoluteSize.X)
			local ny = math.clamp(tbStartPos.Y.Offset + delta.Y, 0, viewport.Y - toggleBar.AbsoluteSize.Y)
			toggleBar.Position = UDim2.new(0, nx, 0, ny)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			tbDrag = false
		end
	end)
end

closeBtn.MouseButton1Click:Connect(function()
	main.Visible = false
	toggleBar.Visible = true
end)
reopenBtn.MouseButton1Click:Connect(function()
	main.Visible = true
	toggleBar.Visible = false
end)

-- ══ DIVIDER BELOW HEADER ══════════════════════════════════════════════════════
local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -28, 0, 1)
divider.Position = UDim2.new(0, 14, 0, 70)
divider.BackgroundColor3 = Color3.fromRGB(38, 36, 52)
divider.BorderSizePixel = 0
divider.Parent = main

-- ══ ROW FACTORY ═══════════════════════════════════════════════════════════════
-- Toggle is identical to original Ice Hub: 36×18 track, 14×14 knob, UDim2 positions
-- Colour changes: OFF = COL_TOGGLE_OFF (original blue-dark), ON = COL_PINK
-- Tab label = COL_PINK (matches border)

local function makeRow(yPos, labelText)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -20, 0, 34)
	row.Position = UDim2.new(0, 10, 0, yPos)
	row.BackgroundColor3 = COL_ROW
	row.BorderSizePixel = 0
	row.Parent = main
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
	addAnimatedStroke(row, 1)

	-- Row inner gradient (subtle)
	local rg = Instance.new("UIGradient")
	rg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 26, 36)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 16, 22)),
	})
	rg.Rotation = 90
	rg.Parent = row

	-- Label — pink colour matching border
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -100, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = 13
	lbl.TextColor3 = COL_PINK         -- matched to border
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	-- Keybind button  [...]
	local kbBtn = Instance.new("TextButton")
	kbBtn.Size = UDim2.new(0, 35, 0, 18)
	kbBtn.Position = UDim2.new(1, -86, 0.5, -9)
	kbBtn.BackgroundColor3 = COL_TOGGLE_OFF
	kbBtn.Text = "[...]"
	kbBtn.TextColor3 = Color3.new(1, 1, 1)
	kbBtn.Font = Enum.Font.GothamBold
	kbBtn.TextSize = 10
	kbBtn.BorderSizePixel = 0
	kbBtn.AutoButtonColor = false
	kbBtn.Parent = row
	Instance.new("UICorner", kbBtn).CornerRadius = UDim.new(0, 4)

	-- Toggle TRACK  — exact Ice Hub dimensions: 36×18, radius 9
	local track = Instance.new("Frame")
	track.Size = UDim2.new(0, 36, 0, 18)
	track.Position = UDim2.new(1, -46, 0.5, -9)
	track.BackgroundColor3 = COL_TOGGLE_OFF
	track.BorderSizePixel = 0
	track.Parent = row
	Instance.new("UICorner", track).CornerRadius = UDim.new(0, 9)
	addAnimatedStroke(track, 1)

	-- Toggle KNOB  — exact Ice Hub dimensions: 14×14, radius 7
	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.Position = UDim2.new(0, 2, 0.5, -7)    -- OFF position (left)
	knob.BackgroundColor3 = COL_KNOB             -- 80% white / 20% gray
	knob.BorderSizePixel = 0
	knob.Parent = track
	Instance.new("UICorner", knob).CornerRadius = UDim.new(0, 7)

	-- Invisible click zone over toggle (exact Ice Hub size)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 46, 1, 0)
	btn.Position = UDim2.new(1, -46, 0, 0)
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.Parent = row

	return row, btn, knob, track, kbBtn
end

-- ══ SLIDER FACTORY ════════════════════════════════════════════════════════════
-- Fill colour = COL_PINK (border colour), knob = COL_KNOB with pink ring

local function makeSlider(yPos, min, max, default, formatFn, onChange)
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, -20, 0, 30)
	container.Position = UDim2.new(0, 10, 0, yPos)
	container.BackgroundTransparency = 1
	container.Parent = main

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 14)
	lbl.BackgroundTransparency = 1
	lbl.Text = formatFn(default)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 10
	lbl.TextColor3 = COL_PINK_BRIGHT   -- pink, matching border
	lbl.TextTransparency = 0.1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = container

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, 5)
	bar.Position = UDim2.new(0, 0, 0, 18)
	bar.BackgroundColor3 = Color3.fromRGB(38, 36, 52)
	bar.BorderSizePixel = 0
	bar.Parent = container
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local startRel = math.clamp((default - min) / (max - min), 0, 1)

	-- Fill: pink matching border
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(startRel, 0, 1, 0)
	fill.BackgroundColor3 = COL_PINK
	fill.BorderSizePixel = 0
	fill.Parent = bar
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	-- Shimmer on fill
	local fillGrad = Instance.new("UIGradient")
	fillGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0,   COL_PINK_DIM),
		ColorSequenceKeypoint.new(0.5, COL_PINK_BRIGHT),
		ColorSequenceKeypoint.new(1,   COL_PINK_DIM),
	})
	fillGrad.Parent = fill
	table.insert(allStrokeGrads, fillGrad)

	-- Knob: 80% white / 20% gray (COL_KNOB), with pink ring
	local knobS = Instance.new("Frame")
	knobS.Size = UDim2.new(0, 10, 0, 10)
	knobS.AnchorPoint = Vector2.new(0.5, 0.5)
	knobS.Position = UDim2.new(startRel, 0, 0.5, 0)
	knobS.BackgroundColor3 = COL_KNOB
	knobS.BorderSizePixel = 0
	knobS.Parent = bar
	Instance.new("UICorner", knobS).CornerRadius = UDim.new(1, 0)

	local knobRing = Instance.new("UIStroke")
	knobRing.Thickness = 1
	knobRing.Color = COL_PINK
	knobRing.Transparency = 0.35
	knobRing.Parent = knobS

	local thisSliderDragging = false

	local function startDrag()
		thisSliderDragging = true
		sliderDragging = true
	end
	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then startDrag() end
	end)
	knobS.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then startDrag() end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if thisSliderDragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local rel = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
			fill.Size = UDim2.new(rel, 0, 1, 0)
			knobS.Position = UDim2.new(rel, 0, 0.5, 0)
			lbl.Text = formatFn(min + rel * (max - min))
			onChange(min + rel * (max - min))
		end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			thisSliderDragging = false
			sliderDragging = false
		end
	end)

	return container, lbl
end

-- ══ BUILD ROWS & SLIDERS (Speed first, Lag second) ════════════════════════════

local _, speedBtn, speedKnob, speedTrack, speedKbBtn = makeRow(78, "Speed")
local _, lagBtn,   lagKnob,   lagTrack,   lagKbBtn   = makeRow(118, "Lag")

-- Speed toggle
speedBtn.MouseButton1Click:Connect(function()
	speedEnabled = not speedEnabled
	-- Knob slides: OFF=UDim2(0,2,0.5,-7)  ON=UDim2(1,-16,0.5,-7)  — original Ice Hub offsets
	TweenService:Create(speedKnob, TweenInfo.new(0.15), {
		Position = speedEnabled and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
	}):Play()
	TweenService:Create(speedTrack, TweenInfo.new(0.15), {
		BackgroundColor3 = speedEnabled and COL_PINK or COL_TOGGLE_OFF
	}):Play()
end)
speedKbBtn.MouseButton1Click:Connect(function()
	waitingSpeed = true
	speedKbBtn.Text = "[...]"
end)

-- Lag toggle
lagBtn.MouseButton1Click:Connect(function()
	lagEnabled = not lagEnabled
	TweenService:Create(lagKnob, TweenInfo.new(0.15), {
		Position = lagEnabled and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
	}):Play()
	TweenService:Create(lagTrack, TweenInfo.new(0.15), {
		BackgroundColor3 = lagEnabled and COL_PINK or COL_TOGGLE_OFF
	}):Play()
end)
lagKbBtn.MouseButton1Click:Connect(function()
	waitingLag = true
	lagKbBtn.Text = "[...]"
end)

-- Speed slider (top), Lag Power slider (bottom)
makeSlider(160, 16, 70, speedAmount, function(v)
	return string.format("Speed: %d", math.floor(v))
end, function(v) speedAmount = v end)

makeSlider(196, 0, 0.2, lagAmount, function(v)
	return string.format("Lag Power: %d%%", math.floor(v / 0.2 * 150))
end, function(v) lagAmount = v end)

-- ══ KEYBIND ═══════════════════════════════════════════════════════════════════
UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if waitingLag then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			lagKeybind = input.KeyCode
			lagKbBtn.Text = "[" .. lagKeybind.Name .. "]"
			waitingLag = false
		end
		return
	end
	if waitingSpeed then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			speedKeybind = input.KeyCode
			speedKbBtn.Text = "[" .. speedKeybind.Name .. "]"
			waitingSpeed = false
		end
		return
	end
	if lagKeybind   and input.KeyCode == lagKeybind   then lagBtn.MouseButton1Click:Fire()   end
	if speedKeybind and input.KeyCode == speedKeybind then speedBtn.MouseButton1Click:Fire() end
end)

-- ══ DRAG ══════════════════════════════════════════════════════════════════════
do
	local dragging, dragStart, startPos = false, nil, nil
	main.InputBegan:Connect(function(input)
		if sliderDragging then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging  = true
			dragStart = input.Position
			startPos  = main.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if sliderDragging then dragging = false return end
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta    = input.Position - dragStart
			local viewport = workspace.CurrentCamera.ViewportSize
			local nx = math.clamp(startPos.X.Offset + delta.X, 0, viewport.X - main.AbsoluteSize.X)
			local ny = math.clamp(startPos.Y.Offset + delta.Y, 0, viewport.Y - main.AbsoluteSize.Y)
			main.Position = UDim2.new(0, nx, 0, ny)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

-- ══ ANIMATED BORDERS + FILL SHIMMER ══════════════════════════════════════════
RunService.RenderStepped:Connect(function()
	local t = tick()
	local rot = (t * 55) % 360
	local off = Vector2.new(math.sin(t * 1.6) * 0.45, math.cos(t * 1.0) * 0.45)
	for _, g in ipairs(allStrokeGrads) do
		g.Rotation = rot
		g.Offset   = off
	end
end)

-- ══ SPEED LOGIC ═══════════════════════════════════════════════════════════════
RunService.RenderStepped:Connect(function()
	if not speedEnabled then return end
	local char = lp.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end
	if hum.MoveDirection.Magnitude > 0 then
		local dir = hum.MoveDirection.Unit
		hrp.AssemblyLinearVelocity = Vector3.new(
			dir.X * speedAmount,
			hrp.AssemblyLinearVelocity.Y,
			dir.Z * speedAmount
		)
	end
end)

-- ══ LAG LOGIC ═════════════════════════════════════════════════════════════════
RunService.RenderStepped:Connect(function()
	if lagEnabled and lagAmount > 0 then
		local t = tick()
		while tick() - t < lagAmount do end
	end
end)
