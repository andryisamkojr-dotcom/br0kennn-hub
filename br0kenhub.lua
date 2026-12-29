
--[[
	br0kennn hub  |  LocalScript
	Put it in: StarterPlayer > StarterPlayerScripts
	Single LocalScript. Set MY_GAME_ID below before publishing.
	RIGHT SHIFT = menu   |   click = on/off   |   right-click = settings   |   ... = set a keybind
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer


local S = {
	theme = "Liquid Glass", gameName = "br0kennn hub", island = true, realClock = true,
	stretch = false, stretchAmount = 0.75, view = "3rd",
	fog = false, fogDensity = 0.45, sky = false, skyHaze = 8, clockTime = 14,
	stars = false, starMode = "Sky", starCount = 80, starRainbow = true,
	jumpCircle = false, trail = false, trailLife = 0.8, hat = false, pulse = false,
	body = false, bodyMaterial = "Neon", spin = false, spinSpeed = 12,
	lookGlow = false, outlineAll = false, throughWalls = true, fillAmount = 0.35,
	infJump = false, rainbow = false,
	musicId = "", volume = 0.5,
	aimbot = false, holdRMB = false, aimPart = "Head", smooth = 4, aimSpeed = 360,
	fovRadius = 150, showFov = true, teamCheck = true, visCheck = true,
	trigger = false, triggerDelay = 0.08, auto360 = false, autoDistance = 100,
	aura = false, auraRange = 15,  noclip = false, speed = false, speedValue = 32, boxEsp = false, targetHud = true,
	hudLife = 1, hudLookDistance = 200, hudKeepDistance = 100, hudScale = 1, hudX = 0, hudY = 90,
	bhop = false, bhopSpeed = 30, fly = false, flySpeed = 60, float = false,
	assist = false, assistFov = 120, assistStrength = 5, assistSpeed = 120,
}

local C = { -- colors
	customAccent = Color3.fromRGB(140, 110, 255), customBg = Color3.fromRGB(20, 18, 30),
	fog = Color3.fromRGB(170, 150, 220), sky = Color3.fromRGB(255, 140, 190),
	skyDecay = Color3.fromRGB(90, 60, 160), star = Color3.fromRGB(255, 255, 255),
	circle = Color3.fromRGB(120, 220, 255), trail = Color3.fromRGB(255, 100, 200),
	hat = Color3.fromRGB(255, 80, 120), pulse = Color3.fromRGB(150, 120, 255),
	body = Color3.fromRGB(80, 255, 220), glow = Color3.fromRGB(255, 230, 80),
	outline = Color3.fromRGB(255, 70, 90),
	hudBg = Color3.fromRGB(45, 45, 45), hudBar = Color3.fromRGB(0, 180, 40), hudText = Color3.fromRGB(255, 255, 255),
}

local rgb = Color3.fromRGB
local function theme(bg, panel, text, accent, accent2, alpha)
	return { bg = bg, panel = panel, text = text, accent = accent, accent2 = accent2, alpha = alpha }
end

local THEMES = {
	["Sakura"]       = theme(rgb(45,24,36), rgb(72,38,56), rgb(255,235,242), rgb(255,130,175), rgb(255,190,210), 0.08),
	["Neon"]         = theme(rgb(8,8,16), rgb(20,20,36), rgb(230,255,255), rgb(0,255,200), rgb(255,0,200), 0.05),
	["Dark"]         = theme(rgb(16,16,18), rgb(30,30,34), rgb(240,240,240), rgb(110,120,255), rgb(160,160,180), 0.02),
	["Liquid Glass"] = theme(rgb(85,105,135), rgb(255,255,255), rgb(255,255,255), rgb(120,190,255), rgb(235,245,255), 0.38),
	["Midnight"]     = theme(rgb(10,14,34), rgb(22,30,62), rgb(225,232,255), rgb(90,140,255), rgb(160,100,255), 0.06),
	["Ocean"]        = theme(rgb(6,34,46), rgb(12,58,74), rgb(220,250,255), rgb(0,190,220), rgb(80,255,200), 0.08),
	["Sunset"]       = theme(rgb(44,18,30), rgb(72,32,40), rgb(255,238,225), rgb(255,130,70), rgb(255,70,130), 0.07),
	["Emerald"]      = theme(rgb(8,30,20), rgb(16,52,36), rgb(225,255,238), rgb(40,215,130), rgb(180,255,120), 0.06),
	["Crimson"]      = theme(rgb(28,8,12), rgb(52,16,22), rgb(255,230,232), rgb(230,40,65), rgb(255,120,90), 0.05),
	["Vapor"]        = theme(rgb(30,18,52), rgb(50,30,84), rgb(245,230,255), rgb(255,110,220), rgb(90,230,255), 0.1),
}
local THEME_ORDER = { "Sakura","Neon","Dark","Liquid Glass","Midnight","Ocean","Sunset","Emerald","Crimson","Vapor","Custom" }

local function currentTheme()
	if S.theme == "Custom" then
		return theme(C.customBg, C.customBg:Lerp(Color3.new(1,1,1), 0.1), rgb(245,245,250),
			C.customAccent, C.customAccent:Lerp(Color3.new(1,1,1), 0.45), 0.08)
	end
	return THEMES[S.theme] or THEMES.Dark
end

local function rainbow(offset)
	return Color3.fromHSV((os.clock() * 0.15 + (offset or 0)) % 1, 0.8, 1)
end
local function fx(color) -- effect color, respects the global rainbow switch
	return S.rainbow and rainbow() or color
end

---------------------------------------------------------------- UI HELPERS
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	o.Parent = parent
	return o
end
local function tween(o, t, goal, style)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint), goal)
	tw:Play()
	return tw
end
local function corner(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r or 10) }, o) end

local themed = {} -- { object, property, themeKey }
local function paint(o, prop, key)
	table.insert(themed, { o, prop, key })
	o[prop] = currentTheme()[key]
end

local gui = new("ScreenGui", { Name = "br0kennnHub", ResetOnSpawn = false, IgnoreGuiInset = true,
	DisplayOrder = 50, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))

---------------------------------------------------------------- DYNAMIC ISLAND
local island = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
	Size = UDim2.fromOffset(330, 34), BorderSizePixel = 0, ClipsDescendants = true }, gui)
corner(island, 18)
paint(island, "BackgroundColor3", "bg")
local islandStroke = new("UIStroke", { Thickness = 1.5, Transparency = 0.25 }, island)
paint(islandStroke, "Color", "accent")
local islandText = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -20, 0, 34),
	Position = UDim2.fromOffset(10, 0), Font = Enum.Font.GothamBold, TextSize = 13,
	TextTruncate = Enum.TextTruncate.AtEnd }, island)
paint(islandText, "TextColor3", "text")
local islandNote = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20),
	Position = UDim2.fromOffset(0, 30), Font = Enum.Font.GothamMedium, TextSize = 12, Text = "" }, island)
paint(islandNote, "TextColor3", "accent2")

local noteId = 0
local function notify(msg)
	noteId += 1
	local id = noteId
	islandNote.Text = msg
	tween(island, 0.35, { Size = UDim2.fromOffset(370, 54) }, Enum.EasingStyle.Back)
	task.delay(1.6, function()
		if id == noteId then tween(island, 0.3, { Size = UDim2.fromOffset(330, 34) }) end
	end)
end

---------------------------------------------------------------- WINDOW
local window = new("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52),
	Size = UDim2.fromOffset(780, 520), BorderSizePixel = 0, Visible = false, GroupTransparency = 1 }, gui)
corner(window, 18)
paint(window, "BackgroundColor3", "bg")
window.BackgroundTransparency = currentTheme().alpha
local winStroke = new("UIStroke", { Thickness = 1.5, Transparency = 0.2 }, window)
paint(winStroke, "Color", "accent")
local shine = new("UIGradient", { Rotation = 60, Color = ColorSequence.new(Color3.new(1,1,1), rgb(175,175,190)) }, window)
local scale = new("UIScale", { Scale = 0.9 }, window)
-- invisible modal button frees the mouse while the menu is open (first person)
local modal = new("TextButton", { Modal = true, Text = "", BackgroundTransparency = 1,
	Size = UDim2.fromOffset(0, 0), Visible = false }, gui)

local header = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 0, 56),
	Position = UDim2.fromOffset(20, 0), Font = Enum.Font.GothamBlack, TextSize = 22,
	TextXAlignment = Enum.TextXAlignment.Left, Text = "★ br0kennn hub", Active = true }, window)
paint(header, "TextColor3", "text")

local tabBar = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 60),
	Size = UDim2.new(0, 150, 1, -74) }, window)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, tabBar)
local pageHolder = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(178, 60),
	Size = UDim2.new(1, -192, 1, -74), ClipsDescendants = true }, window)

-- dragging
local drag
header.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		drag = { start = i.Position, pos = window.Position }
	end
end)

local activeSlider
UserInputService.InputChanged:Connect(function(i)
	if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
	if drag then
		local d = i.Position - drag.start
		window.Position = UDim2.new(drag.pos.X.Scale, drag.pos.X.Offset + d.X, drag.pos.Y.Scale, drag.pos.Y.Offset + d.Y)
	end
	if activeSlider then activeSlider(i.Position.X) end
end)
UserInputService.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		drag, activeSlider = nil, nil
	end
end)

local pages, tabButtons, refreshers, onChange = {}, {}, {}, {}

local function selectTab(name)
	for n, page in pairs(pages) do
		page.Visible = n == name
		tween(tabButtons[n], 0.25, { BackgroundTransparency = n == name and 0.55 or 0.92 })
	end
	pages[name].Position = UDim2.fromOffset(24, 0)
	tween(pages[name], 0.35, { Position = UDim2.fromOffset(0, 0) })
end

local function makeTab(name, order)
	local b = new("TextButton", { Size = UDim2.new(1, 0, 0, 36), Text = name, Font = Enum.Font.GothamBold,
		TextSize = 15, BackgroundTransparency = 0.92, BorderSizePixel = 0, AutoButtonColor = false,
		LayoutOrder = order }, tabBar)
	corner(b)
	paint(b, "BackgroundColor3", "accent")
	paint(b, "TextColor3", "text")
	local page = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, Visible = false }, pageHolder)
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	new("UIPadding", { PaddingRight = UDim.new(0, 8) }, page)
	pages[name], tabButtons[name] = page, b
	b.Activated:Connect(function() selectTab(name) end)
	b.MouseEnter:Connect(function()
		if not page.Visible then tween(b, 0.2, { BackgroundTransparency = 0.75 }) end
	end)
	b.MouseLeave:Connect(function()
		if not page.Visible then tween(b, 0.3, { BackgroundTransparency = 0.92 }) end
	end)
	return page
end

local orderN = 0
local function row(page, height)
	orderN += 1
	local f = new("Frame", { Size = UDim2.new(1, 0, 0, height or 34), BorderSizePixel = 0,
		BackgroundTransparency = 0.88, LayoutOrder = orderN, ClipsDescendants = true }, page)
	corner(f)
	paint(f, "BackgroundColor3", "panel")
	return f
end
local function label(parent, text, width)
	local l = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(width or 0.6, -12, 0, 34), Font = Enum.Font.GothamMedium, TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left, Text = text }, parent)
	paint(l, "TextColor3", "text")
	return l
end

local function changed(key)
	if onChange[key] then onChange[key]() end
end

local function option(page, text, key)
	local f = row(page)
	label(f, text)
	local sw = new("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(42, 20), BorderSizePixel = 0 }, f)
	corner(sw, 10)
	local knob = new("Frame", { Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0 }, sw)
	corner(knob, 8)
	local function refresh()
		tween(knob, 0.25, { Position = UDim2.fromOffset(S[key] and 24 or 2, 2) })
		tween(sw, 0.25, { BackgroundColor3 = S[key] and currentTheme().accent or rgb(90, 90, 100) })
	end
	table.insert(refreshers, refresh)
	sw.Activated:Connect(function()
		S[key] = not S[key]
		refresh()
		changed(key)
		notify(text .. (S[key] and "  ON" or "  OFF"))
	end)
	refresh()
end

local function makeSlider(parent, y, text, min, max, step, get, set)
	local name = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, y),
		Size = UDim2.new(0.45, -12, 0, 30), Font = Enum.Font.GothamMedium, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left }, parent)
	paint(name, "TextColor3", "text")
	local track = new("TextButton", { Text = "", AutoButtonColor = false, Position = UDim2.new(0.45, 0, 0, y + 12),
		Size = UDim2.new(0.55, -14, 0, 6), BorderSizePixel = 0, BackgroundColor3 = rgb(80, 80, 92) }, parent)
	corner(track, 3)
	local fill = new("Frame", { BorderSizePixel = 0 }, track)
	corner(fill, 3)
	paint(fill, "BackgroundColor3", "accent")
	local function refresh()
		local v = get()
		fill.Size = UDim2.fromScale(math.clamp((v - min) / (max - min), 0, 1), 1)
		name.Text = text .. ": " .. (step < 1 and string.format("%.2f", v) or tostring(math.floor(v + 0.5)))
	end
	table.insert(refreshers, refresh)
	local function setFromX(x)
		local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		set(math.clamp(math.floor((min + (max - min) * a) / step + 0.5) * step, min, max))
		refresh()
	end
	track.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			activeSlider = setFromX
			setFromX(i.Position.X)
		end
	end)
	refresh()
end

local function slider(page, text, key, min, max, step)
	local f = row(page)
	makeSlider(f, 2, text, min, max, step, function() return S[key] end, function(v) S[key] = v; changed(key) end)
end

local function color(page, text, key, after)
	local f = row(page)
	label(f, text)
	local sw = new("TextButton", { Text = "RGB ▾", Font = Enum.Font.GothamBold, TextSize = 11,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 7), Size = UDim2.fromOffset(60, 20),
		BorderSizePixel = 0, TextStrokeTransparency = 0.4, TextColor3 = Color3.new(1,1,1) }, f)
	corner(sw, 6)
	table.insert(refreshers, function() sw.BackgroundColor3 = C[key] end)
	sw.BackgroundColor3 = C[key]
	for n, ch in ipairs({ "R", "G", "B" }) do
		makeSlider(f, 34 + (n - 1) * 28, ch, 0, 255, 1,
			function() return C[key][ch] * 255 end,
			function(v)
				local c = C[key]
				local t = { R = c.R * 255, G = c.G * 255, B = c.B * 255 }
				t[ch] = v
				C[key] = rgb(t.R, t.G, t.B)
				sw.BackgroundColor3 = C[key]
				if after then after() end
			end)
	end
	local open = false
	sw.Activated:Connect(function()
		open = not open
		tween(f, 0.3, { Size = UDim2.new(1, 0, 0, open and 122 or 34) })
	end)
end

local function choice(page, text, key, options)
	local f = row(page)
	label(f, text, 0.45)
	local b = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(150, 24), Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0,
		BackgroundTransparency = 0.6 }, f)
	corner(b, 8)
	paint(b, "BackgroundColor3", "accent")
	paint(b, "TextColor3", "text")
	local function refresh() b.Text = "‹ " .. tostring(S[key]) .. " ›" end
	table.insert(refreshers, refresh)
	b.Activated:Connect(function()
		local i = table.find(options, S[key]) or 0
		S[key] = options[i % #options + 1]
		refresh()
		changed(key)
	end)
	refresh()
end

local function textbox(page, text, placeholder, initial, callback)
	local f = row(page)
	label(f, text, 0.4)
	local t = new("TextBox", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.new(0.58, 0, 0, 24), Font = Enum.Font.Gotham, TextSize = 12, Text = initial,
		PlaceholderText = placeholder, ClearTextOnFocus = false, BorderSizePixel = 0,
		BackgroundTransparency = 0.6, BackgroundColor3 = Color3.new(0,0,0), TextColor3 = Color3.new(1,1,1),
		TextTruncate = Enum.TextTruncate.AtEnd }, f)
	corner(t, 8)
	t.FocusLost:Connect(function() callback(t.Text) end)
	return t
end

local function button(page, text, callback)
	local f = row(page)
	local b = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text,
		Font = Enum.Font.GothamBold, TextSize = 13 }, f)
	paint(b, "TextColor3", "accent2")
	b.Activated:Connect(callback)
	return b
end

---------------------------------------------------------------- MODULES + KEYBINDS
local binds, actions, bindLabels, moduleNames = {}, {}, {}, {}
local listening

local function showBind(id)
	local key = binds[id]
	bindLabels[id].Text = S.mobile and ((S.pins and S.pins[id]) and "✓" or "+")
		or listening == id and "?" or key and key.Name or "..."
end
local function stopListening()
	local id = listening
	listening = nil
	if id then showBind(id) end
end

-- click = on/off (or run), right-click = settings, "..." = keybind
local function module(page, text, id, action)
	local HEIGHT = 48
	local card = row(page, HEIGHT)
	local head = new("TextButton", { Size = UDim2.new(1, 0, 0, HEIGHT), BackgroundTransparency = 1, Text = "",
		AutoButtonColor = false }, card)
	local name = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -130, 1, 0), Font = Enum.Font.GothamBold, TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left, Text = text }, head)
	paint(name, "TextColor3", "text")

	local bind = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(34, 34), Font = Enum.Font.GothamBold, TextScaled = true, BorderSizePixel = 0,
		BackgroundTransparency = 0.7, AutoButtonColor = false }, head)
	corner(bind, 9)
	new("UITextSizeConstraint", { MaxTextSize = 15 }, bind)
	new("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) }, bind)
	paint(bind, "BackgroundColor3", "accent")
	paint(bind, "TextColor3", "text")

	local body = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(8, HEIGHT),
		Size = UDim2.new(1, -16, 0, 0) }, card)
	local layout = new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, body)

	local open = false
	local function openHeight()
		return HEIGHT + layout.AbsoluteContentSize.Y / math.max(scale.Scale, 0.01) + 8
	end
	local function toggleSettings()
		if not body:FindFirstChildOfClass("Frame") then notify(text .. " has no settings"); return end
		open = not open
		tween(card, 0.35, { Size = UDim2.new(1, 0, 0, open and openHeight() or HEIGHT) })
	end
	head.MouseButton2Click:Connect(toggleSettings)
	-- phones have no right click, so they get a gear button
	local gear = new("TextButton", { Name = "Gear", Text = "⚙", Visible = S.mobile == true,
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -108, 0.5, 0), Size = UDim2.fromOffset(32, 32),
		Font = Enum.Font.GothamBold, TextSize = 18, BackgroundTransparency = 1, BorderSizePixel = 0 }, head)
	paint(gear, "TextColor3", "text")
	gear.Activated:Connect(toggleSettings)
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		if open then card.Size = UDim2.new(1, 0, 0, openHeight()) end
	end)
	head.MouseEnter:Connect(function() tween(card, 0.2, { BackgroundTransparency = 0.78 }) end)
	head.MouseLeave:Connect(function() tween(card, 0.3, { BackgroundTransparency = 0.88 }) end)

	if action then
		actions[id] = action
	else
		local sw = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -56, 0.5, 0),
			Size = UDim2.fromOffset(46, 24), BorderSizePixel = 0 }, head)
		corner(sw, 12)
		local knob = new("Frame", { Size = UDim2.fromOffset(18, 18), BorderSizePixel = 0,
			BackgroundColor3 = Color3.new(1, 1, 1) }, sw)
		corner(knob, 9)
		local function refresh()
			tween(knob, 0.3, { Position = UDim2.fromOffset(S[id] and 25 or 3, 3) }, Enum.EasingStyle.Back)
			tween(sw, 0.3, { BackgroundColor3 = S[id] and currentTheme().accent or rgb(90, 90, 100) })
		end
		table.insert(refreshers, refresh)
		refresh()
		actions[id] = function()
			S[id] = not S[id]
			refresh()
			changed(id)
			notify(text .. (S[id] and "  ON" or "  OFF"))
		end
	end

	moduleNames[id], bindLabels[id] = text, bind
	showBind(id)
	head.Activated:Connect(function() actions[id]() end)
	bind.Activated:Connect(function()
		if S.mobile then if onChange.pin then onChange.pin(id) end; return end
		stopListening()
		listening = id
		showBind(id)
		notify("Press a key  (Backspace = none)")
	end)
	return body
end

UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.Keyboard or UserInputService:GetFocusedTextBox() then return end
	local key = input.KeyCode
	if listening then
		local id = listening
		if key == Enum.KeyCode.RightShift then stopListening(); return end
		if key == Enum.KeyCode.Backspace or key == Enum.KeyCode.Delete then
			binds[id] = nil
		elseif key ~= Enum.KeyCode.Escape then
			for other, bound in pairs(binds) do
				if bound == key then binds[other] = nil; showBind(other) end
			end
			binds[id] = key
		end
		stopListening()
		return
	end
	for id, bound in pairs(binds) do
		if bound == key then actions[id]() end
	end
end)

local function applyTheme()
	local t = currentTheme()
	for _, e in ipairs(themed) do tween(e[1], 0.35, { [e[2]] = t[e[3]] }) end
	tween(window, 0.35, { BackgroundTransparency = t.alpha })
	island.BackgroundTransparency = t.alpha * 0.6
	shine.Rotation = S.theme == "Liquid Glass" and 115 or 60
	for _, r in ipairs(refreshers) do r() end
end

---------------------------------------------------------------- CHARACTER EFFECTS
local fxFolder = new("Folder", { Name = "LocalVisuals" }, workspace) -- client only
local char, hum, hrp, head
local hat, trail, rootJoint, rootOriginal, spinAngle = nil, nil, nil, nil, 0
local originalParts = {}

local function ring(colorValue, radius, life)
	if not hrp then return end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char, fxFolder }
	local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -30, 0), params)
	local pos = hit and hit.Position or (hrp.Position - Vector3.new(0, 3, 0))
	local r = new("CylinderHandleAdornment", { Adornee = workspace.Terrain, Height = 0.05,
		CFrame = CFrame.new(pos + Vector3.new(0, 0.1, 0)) * CFrame.Angles(math.rad(90), 0, 0),
		Radius = 1, InnerRadius = 0.7, Color3 = colorValue, Transparency = 0.05 }, fxFolder)
	tween(r, life, { Radius = radius, InnerRadius = radius - 0.2, Transparency = 1 })
	task.delay(life, function() r:Destroy() end)
end

local function updateHat()
	if hat then hat:Destroy(); hat = nil end
	if S.hat and head then
		hat = new("ConeHandleAdornment", { Adornee = head, Radius = 1.4, Height = 0.8, Transparency = 0.25,
			CFrame = CFrame.new(0, head.Size.Y / 2, 0) * CFrame.Angles(math.rad(90), 0, 0), Color3 = C.hat }, fxFolder)
	end
end

local function updateTrail()
	if trail then
		trail.Attachment0:Destroy(); trail.Attachment1:Destroy(); trail:Destroy(); trail = nil
	end
	if S.trail and hrp then
		local a0 = new("Attachment", { Position = Vector3.new(0, 1, 0) }, hrp)
		local a1 = new("Attachment", { Position = Vector3.new(0, -1.5, 0) }, hrp)
		trail = new("Trail", { Attachment0 = a0, Attachment1 = a1, Lifetime = S.trailLife, LightEmission = 1,
			Color = ColorSequence.new(C.trail), Transparency = NumberSequence.new(0.1, 1),
			WidthScale = NumberSequence.new(1, 0) }, hrp)
	end
end

-- clothes and textures cover Color/Material, so hide them while the custom body is on
local bodyUndo = {}

local function setTemporary(object, property, value)
	local old = object[property]
	object[property] = value
	table.insert(bodyUndo, function() object[property] = old end)
end

local function styleBodyObject(o)
	if not (S.body and char) or o:FindFirstAncestorOfClass("Tool") then return end
	if o:IsA("BasePart") then
		if o.Name == "HumanoidRootPart" or originalParts[o] then return end
		originalParts[o] = { o.Color, o.Material }
		o.Color, o.Material = C.body, Enum.Material[S.bodyMaterial]
		if o:IsA("MeshPart") and o.TextureID ~= "" then setTemporary(o, "TextureID", "") end
	elseif o:IsA("SpecialMesh") then
		if o.TextureId ~= "" then setTemporary(o, "TextureId", "") end
	elseif o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic") or o:IsA("SurfaceAppearance") then
		local parent = o.Parent
		table.insert(bodyUndo, function()
			if parent and parent.Parent then o.Parent = parent end
		end)
		-- wait a moment: Roblox does not allow re-parenting while the object is being added
		task.defer(function()
			if S.body and o.Parent == parent then o.Parent = nil end
		end)
	elseif o:IsA("Decal") and o.Name == "face" and o.Transparency < 1 then
		setTemporary(o, "Transparency", 1)
	end
end

local function updateBody()
	for _, undo in ipairs(bodyUndo) do pcall(undo) end
	bodyUndo = {}
	for part, data in pairs(originalParts) do
		if part.Parent then part.Color, part.Material = data[1], data[2] end
	end
	originalParts = {}
	if S.body and char then
		for _, o in ipairs(char:GetDescendants()) do styleBodyObject(o) end
	end
end

-- Spin only offsets the root joint on this client, so other players don't see it
local function setJoint(angle)
	if not rootJoint or not rootOriginal then return end
	local cf = CFrame.Angles(0, angle, 0) * rootOriginal
	if rootJoint:IsA("Motor6D") then rootJoint.C0 = cf
	elseif rootJoint.Attachment0 then rootJoint.Attachment0.CFrame = cf end
end

local function onCharacter(c)
	char = c
	hum = c:WaitForChild("Humanoid")
	hrp = c:WaitForChild("HumanoidRootPart")
	head = c:WaitForChild("Head")
	originalParts, trail, spinAngle = {}, nil, 0
	bodyUndo = {}

	local lower = hum.RigType == Enum.HumanoidRigType.R15 and c:WaitForChild("LowerTorso", 5)
	if lower then rootJoint = lower:WaitForChild("Root", 5) else rootJoint = hrp:WaitForChild("RootJoint", 5) end
	rootOriginal = nil
	if rootJoint and rootJoint:IsA("Motor6D") then rootOriginal = rootJoint.C0
	elseif rootJoint and rootJoint:IsA("AnimationConstraint") and rootJoint.Attachment0 then
		rootOriginal = rootJoint.Attachment0.CFrame
	end

	hum.StateChanged:Connect(function(_, state)
		if state == Enum.HumanoidStateType.Jumping and S.jumpCircle then ring(fx(C.circle), 7, 0.6) end
	end)
	task.wait(0.5) -- let the avatar finish loading
	updateHat(); updateTrail(); updateBody()
	-- hats and clothes that load late
	c.DescendantAdded:Connect(function(o)
		if char == c then task.defer(styleBodyObject, o) end
	end)
end
if player.Character then task.spawn(onCharacter, player.Character) end
player.CharacterAdded:Connect(onCharacter)

UserInputService.JumpRequest:Connect(function()
	if S.infJump and hum and hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

---------------------------------------------------------------- PLAYER HIGHLIGHTS
local highlights = {}
local function getHighlight(plr)
	local h = highlights[plr]
	if not h then
		h = new("Highlight", { Enabled = false }, fxFolder)
		highlights[plr] = h
	end
	return h
end
Players.PlayerRemoving:Connect(function(plr)
	if highlights[plr] then highlights[plr]:Destroy(); highlights[plr] = nil end
end)

local function lookedAtCharacter(range)
	local cam = workspace.CurrentCamera
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char, fxFolder }
	local ray = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	local hit = workspace:Raycast(ray.Origin, ray.Direction * (range or 500), params)
	local node = hit and hit.Instance
	while node and node ~= workspace do
		if Players:GetPlayerFromCharacter(node) then return node end
		node = node.Parent
	end
	return nil
end

local function updateHighlights()
	local looked = S.lookGlow and lookedAtCharacter()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local h = getHighlight(plr)
			local isLooked = looked and plr.Character == looked
			h.Adornee = plr.Character
			h.Enabled = plr.Character ~= nil and not S.roleEsp and (isLooked or S.outlineAll) == true
			if h.Enabled then
				h.OutlineColor = fx(isLooked and C.glow or C.outline)
				h.FillColor = h.OutlineColor
				h.OutlineTransparency = 0
				h.FillTransparency = isLooked and 0.75 or 1 - S.fillAmount
				h.DepthMode = (S.throughWalls and not isLooked) and Enum.HighlightDepthMode.AlwaysOnTop
					or Enum.HighlightDepthMode.Occluded
			end
		end
	end
end

---------------------------------------------------------------- WORLD: FOG / SKY / TIME
local worldAtmo, hiddenAtmos = nil, {}
local clockTouched = false

local function updateWorld()
	if S.fog or S.sky then
		for _, o in ipairs(Lighting:GetChildren()) do
			if o:IsA("Atmosphere") and o ~= worldAtmo then
				table.insert(hiddenAtmos, o); o.Parent = nil
			end
		end
		worldAtmo = worldAtmo or new("Atmosphere", {}, Lighting)
		worldAtmo.Color = S.sky and C.sky or C.fog
		worldAtmo.Decay = S.sky and C.skyDecay or C.fog
		worldAtmo.Density = S.fog and S.fogDensity or 0.3
		worldAtmo.Haze = S.sky and S.skyHaze or 2
		worldAtmo.Glare = S.sky and 0.3 or 0
	else
		if worldAtmo then worldAtmo:Destroy(); worldAtmo = nil end
		for _, o in ipairs(hiddenAtmos) do o.Parent = Lighting end
		hiddenAtmos = {}
	end
end

---------------------------------------------------------------- STARS
local stars = {}
local function buildStars()
	for _, s in ipairs(stars) do s.part:Destroy() end
	stars = {}
	if not S.stars then return end
	local rng = Random.new()
	for i = 1, S.starCount do
		local part = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
			Transparency = 1, Size = Vector3.one * 0.2 }, fxFolder)
		local size = rng:NextInteger(8, 18)
		local bb = new("BillboardGui", { Size = UDim2.fromOffset(size, size), LightInfluence = 0 }, part)
		local text = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
			Text = "★", TextScaled = true }, bb)
		local offset
		if S.starMode == "Sky" then
			local a, h = rng:NextNumber(0, math.pi * 2), rng:NextNumber(0.15, 1)
			local flat = math.sqrt(1 - h * h)
			offset = Vector3.new(math.cos(a) * flat, h, math.sin(a) * flat) * 800
		else
			offset = Vector3.new(rng:NextNumber(-90, 90), rng:NextNumber(3, 45), rng:NextNumber(-90, 90))
		end
		local anchor = hrp and hrp.Position or Vector3.zero
		stars[i] = { part = part, text = text, offset = offset, phase = rng:NextNumber(0, 10),
			world = anchor + offset }
	end
end

local function updateStars()
	local cam, t = workspace.CurrentCamera, os.clock()
	for i, s in ipairs(stars) do
		if S.starMode == "Sky" then
			s.part.Position = cam.CFrame.Position + s.offset
		else
			-- drift around the map, respawn near you if left far behind
			if hrp and (s.world - hrp.Position).Magnitude > 160 then s.world = hrp.Position + s.offset end
			s.part.Position = s.world + Vector3.new(math.sin(t * 0.5 + s.phase) * 8,
				math.sin(t + s.phase) * 3, math.cos(t * 0.4 + s.phase) * 8)
		end
		s.text.TextColor3 = S.starRainbow and rainbow(i / #stars) or C.star
		s.text.TextTransparency = 0.25 + math.sin(t * 2 + s.phase) * 0.25
	end
end

---------------------------------------------------------------- CAMERA
local realCFrame
local function inFirstPerson()
	if S.view == "1st" then return true end
	if S.view == "2nd" or not head then return false end
	-- also covers zooming all the way in with the mouse wheel
	return (workspace.CurrentCamera.CFrame.Position - head.Position).Magnitude < 1.5
end
local function updateView()
	if S.view == "1st" then
		player.CameraMode = Enum.CameraMode.LockFirstPerson
	else
		player.CameraMode = Enum.CameraMode.Classic
		player.CameraMaxZoomDistance = math.max(player.CameraMaxZoomDistance, 30)
		player.CameraMinZoomDistance = 10
		task.delay(0.15, function() player.CameraMinZoomDistance = 0.5 end)
	end
end

-- undo last frame's edit before controls and the default camera read the CFrame
RunService:BindToRenderStep("VisualsRestore", Enum.RenderPriority.First.Value, function()
	if realCFrame then workspace.CurrentCamera.CFrame = realCFrame; realCFrame = nil end
end)
RunService:BindToRenderStep("VisualsCamera", Enum.RenderPriority.Camera.Value + 11, function()
	local cam = workspace.CurrentCamera
	if S.view ~= "2nd" and not S.stretch then return end
	realCFrame = cam.CFrame
	local cf = cam.CFrame
	if S.view == "2nd" and head then -- front view, looking back at you
		local dir = cf.LookVector
		cf = CFrame.lookAt(head.Position + dir * 10, head.Position)
	end
	if S.stretch then
		cf = cf * CFrame.new(0, 0, 0, 1, 0, 0, 0, S.stretchAmount, 0, 0, 0, 1)
	end
	cam.CFrame = cf
end)

---------------------------------------------------------------- MUSIC
local music = new("Sound", { Name = "VisualsMusic", Looped = true, Volume = S.volume }, SoundService)

local function playMusic()
	local id = string.match(S.musicId, "%d+")
	if not id then notify("Paste an audio asset ID first"); return end
	music:Stop()
	music.SoundId = "rbxassetid://" .. id
	music:Play()
	notify("Playing " .. id)
end

---------------------------------------------------------------- TABS
local m
local visuals = makeTab("Visuals", 1)
m = module(visuals, "Jump circle", "jumpCircle")
color(m, "Circle color", "circle")
m = module(visuals, "Trail", "trail")
color(m, "Trail color", "trail", updateTrail)
slider(m, "Trail length", "trailLife", 0.2, 3, 0.1)
m = module(visuals, "China hat", "hat")
color(m, "Hat color", "hat", updateHat)
m = module(visuals, "Pulse", "pulse")
color(m, "Pulse color", "pulse")
module(visuals, "Rainbow effects", "rainbow")

local body = makeTab("Character", 2)
m = module(body, "Custom body", "body")
choice(m, "Body material", "bodyMaterial", { "Neon", "ForceField", "Glass", "Metal", "SmoothPlastic" })
color(m, "Body color", "body", updateBody)
local NEXT_VIEW = { ["1st"] = "2nd", ["2nd"] = "3rd", ["3rd"] = "1st" }
m = module(body, "Switch camera view", "viewSwitch", function()
	S.view = NEXT_VIEW[S.view]
	updateView()
	for _, f in ipairs(refreshers) do f() end
	notify(S.view .. " person view")
end)
choice(m, "Camera view", "view", { "1st", "2nd", "3rd" })
m = module(body, "Spin (only you see it)", "spin")
slider(m, "Spin speed", "spinSpeed", 1, 40, 1)
module(body, "Infinite jump", "infJump")

local playersTab = makeTab("Players", 3)
m = module(playersTab, "Glow on the player I look at", "lookGlow")
color(m, "Glow color", "glow")
m = module(playersTab, "Outline + recolor all", "outlineAll")
option(m, "Show through walls", "throughWalls")
slider(m, "Recolor strength", "fillAmount", 0, 1, 0.05)
color(m, "Outline color", "outline")
module(playersTab, "2D box ESP", "boxEsp")

local world = makeTab("World", 4)
m = module(world, "Custom fog", "fog")
slider(m, "Fog density", "fogDensity", 0.1, 0.8, 0.01)
color(m, "Fog color", "fog", updateWorld)
m = module(world, "Custom sky", "sky")
slider(m, "Sky haze", "skyHaze", 1, 10, 0.5)
color(m, "Sky color", "sky", updateWorld)
color(m, "Horizon color", "skyDecay", updateWorld)
m = module(world, "Stars", "stars")
choice(m, "Star mode", "starMode", { "Sky", "Flying" })
slider(m, "Star count", "starCount", 10, 200, 10)
option(m, "RGB stars", "starRainbow")
color(m, "Star color", "star")
slider(world, "Time of day", "clockTime", 0, 24, 0.25)

local screen = makeTab("Screen", 5)
m = module(screen, "Screen stretch", "stretch")
slider(m, "Stretch (1 = normal)", "stretchAmount", 0.5, 1.2, 0.01)
m = module(screen, "Dynamic Island", "island")
local titleBox = textbox(m, "Island title", "Game name", S.gameName, function(v) S.gameName = v end)
option(m, "Real clock (off = game time)", "realClock")

local musicTab = makeTab("Music", 6)
local idBox = textbox(musicTab, "Audio ID", "e.g. 1234567890", S.musicId, function(v) S.musicId = v end)
button(musicTab, "▶  Play", function() S.musicId = idBox.Text; playMusic() end)
button(musicTab, "⏸  Pause / resume", function()
	if music.IsPlaying then music:Pause() else music:Resume() end
end)
button(musicTab, "■  Stop", function() music:Stop() end)
slider(musicTab, "Volume", "volume", 0, 1, 0.05)

local themesTab = makeTab("Themes", 7)
choice(themesTab, "Theme", "theme", THEME_ORDER)
color(themesTab, "Custom accent", "customAccent", function() if S.theme == "Custom" then applyTheme() end end)
color(themesTab, "Custom background", "customBg", function() if S.theme == "Custom" then applyTheme() end end)

local configBox = textbox(themesTab, "Config", "export, or paste here", "", function() end)
button(themesTab, "Export config (then copy the text)", function()
	local data = { S = S, C = {}, B = {} }
	for k, v in pairs(C) do data.C[k] = v:ToHex() end
	for id, key in pairs(binds) do data.B[id] = key.Name end
	configBox.Text = HttpService:JSONEncode(data)
end)

onChange.hat = updateHat
onChange.trail = updateTrail
onChange.trailLife = updateTrail
onChange.body = updateBody
onChange.bodyMaterial = updateBody
onChange.spin = function() if not S.spin then spinAngle = 0; setJoint(0) end end
onChange.view = updateView
onChange.fog = updateWorld
onChange.fogDensity = updateWorld
onChange.sky = updateWorld
onChange.skyHaze = updateWorld
onChange.clockTime = function() clockTouched = true; Lighting.ClockTime = S.clockTime end
onChange.stars = buildStars
onChange.starMode = buildStars
onChange.starCount = buildStars
onChange.island = function() island.Visible = S.island end
onChange.volume = function() music.Volume = S.volume end
onChange.theme = applyTheme

button(themesTab, "Import config", function()
	local ok, data = pcall(HttpService.JSONDecode, HttpService, configBox.Text)
	if not ok or type(data) ~= "table" or type(data.S) ~= "table" then notify("Invalid config"); return end
	for k, v in pairs(data.S) do
		if S[k] ~= nil and type(S[k]) == type(v) then S[k] = v end
	end
	for k, hex in pairs(data.C or {}) do
		local good, value = pcall(Color3.fromHex, hex)
		if good and C[k] then C[k] = value end
	end
	table.clear(binds)
	for id, keyName in pairs(data.B or {}) do
		local good, key = pcall(function() return Enum.KeyCode[keyName] end)
		if good and bindLabels[id] then binds[id] = key end
	end
	for id in pairs(bindLabels) do showBind(id) end
	for _, f in pairs(onChange) do f() end
	titleBox.Text, idBox.Text = S.gameName, S.musicId
	applyTheme()
	notify("Config loaded")
end)

---------------------------------------------------------------- OPEN / CLOSE
local isOpen = false
local blur = new("BlurEffect", { Size = 0 }, Lighting)

local function setOpen(open)
	isOpen = open
	modal.Visible = open
	local view = workspace.CurrentCamera.ViewportSize
	local fit = math.clamp(math.min((view.X - 40) / 780, (view.Y - 90) / 520), 0.35, 1)
	if not open then stopListening() end
	if open then window.Visible = true end
	tween(window, 0.35, { GroupTransparency = open and 0 or 1 })
	tween(scale, 0.45, { Scale = open and fit or fit * 0.85 }, open and Enum.EasingStyle.Back or Enum.EasingStyle.Quint)
	tween(blur, 0.3, { Size = open and 10 or 0 })
	if not open then
		task.delay(0.3, function() if not isOpen then window.Visible = false end end)
	end
end

UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.RightShift and not UserInputService:GetFocusedTextBox() then
		setOpen(not isOpen)
	end
end)

---------------------------------------------------------------- COMBAT + MOVEMENT TABS
local combat = makeTab("Combat", -1)
m = module(combat, "Aimbot", "aimbot")
option(m, "Only while holding right mouse", "holdRMB")
choice(m, "Aim part", "aimPart", { "Head", "HumanoidRootPart" })
slider(m, "Smoothness", "smooth", 1, 20, 0.5)
slider(m, "Aim speed (deg/s)", "aimSpeed", 30, 1440, 30)
slider(m, "FOV radius", "fovRadius", 30, 600, 10)
option(m, "Show FOV circle", "showFov")
m = module(combat, "Aim assist", "assist")
slider(m, "Assist FOV", "assistFov", 30, 400, 10)
slider(m, "Assist strength", "assistStrength", 1, 20, 1)
slider(m, "Assist speed (deg/s)", "assistSpeed", 30, 360, 10)
m = module(combat, "Triggerbot", "trigger")
slider(m, "Trigger delay (s)", "triggerDelay", 0, 1, 0.01)
m = module(combat, "Auto aim + fire 360", "auto360")
slider(m, "Auto distance", "autoDistance", 10, 500, 5)
m = module(combat, "Kill aura", "aura")
slider(m, "Aura range", "auraRange", 5, 750, 5)
module(combat, "Team check", "teamCheck")
module(combat, "Visible check", "visCheck")

local movement = makeTab("Movement", 0)
module(movement, "Noclip", "noclip")
m = module(movement, "Speed", "speed")
local speedBox
speedBox = textbox(m, "Walk speed", "any number", tostring(S.speedValue), function(v)
	local number = tonumber(v)
	if number then
		S.speedValue = math.clamp(number, 0, 1000)
		changed("speed")
	end
	speedBox.Text = tostring(S.speedValue)
end)
table.insert(refreshers, function() speedBox.Text = tostring(S.speedValue) end)
m = module(movement, "Bhop (hold Space)", "bhop")
slider(m, "Bhop air speed", "bhopSpeed", 16, 100, 2)
m = module(movement, "Fly (Space up, Ctrl down)", "fly")
slider(m, "Fly speed", "flySpeed", 20, 250, 5)
module(movement, "Float (hold height)", "float")

---------------------------------------------------------------- TELEPORT
local tpTarget, tpButton
local function showTarget()
	tpButton.Text = "Target: " .. (tpTarget and tpTarget.DisplayName or "none") .. "  (click to change)"
end
local function teleport()
	local their = tpTarget and tpTarget.Character
	local root = their and their:FindFirstChild("HumanoidRootPart")
	if not (root and char and hum and hum.Health > 0) then notify("Pick a player in the settings"); return end
	hum.Sit = false
	char:PivotTo(root.CFrame * CFrame.new(0, 0, 4)) -- just behind them
	hrp.AssemblyLinearVelocity = Vector3.zero
	notify("Teleported to " .. tpTarget.DisplayName)
end
m = module(movement, "Teleport to player", "teleport", teleport)
tpButton = button(m, "", function()
	local others = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then table.insert(others, plr) end
	end
	local i = table.find(others, tpTarget) or 0
	tpTarget = others[i % math.max(#others, 1) + 1]
	showTarget()
end)
showTarget()
Players.PlayerRemoving:Connect(function(plr)
	if plr == tpTarget then tpTarget = nil; showTarget() end
end)

---------------------------------------------------------------- TARGETING
local function getTarget(plr)
	local c = plr ~= player and plr.Character
	if not c then return end
	local h = c:FindFirstChildOfClass("Humanoid")
	local root = c:FindFirstChild("HumanoidRootPart")
	local part = c:FindFirstChild(S.aimPart)
	if not (h and root and part and h.Health > 0) or c:FindFirstChildOfClass("ForceField") then return end
	if S.teamCheck and player.Team and plr.Team == player.Team then return end
	return c, h, root, part
end

-- walk up the parents until we reach a player's character (works with nested models)
local function playerFromPart(part)
	local node = part
	while node and node ~= workspace do
		local plr = Players:GetPlayerFromCharacter(node)
		if plr then return plr end
		node = node.Parent
	end
	return nil
end

local function castIgnoringSelf(origin, direction)
	-- CurrentCamera holds first person arms/viewmodels, which would block every ray
	local ignore = { fxFolder, char, workspace.CurrentCamera }
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	for _ = 1, 10 do
		params.FilterDescendantsInstances = ignore
		local result = workspace:Raycast(origin, direction, params)
		if not result then return nil end
		local part = result.Instance
		-- pass through invisible, non-solid parts (zones, effects, hit boxes around you)
		if part:IsA("Terrain") or part.CanCollide or part.Transparency < 0.95 or playerFromPart(part) then
			return result
		end
		table.insert(ignore, part)
	end
	return nil
end

local function visible(c, part)
	if not head then return false end
	local result = castIgnoringSelf(head.Position, part.Position - head.Position)
	return not result or result.Instance:IsDescendantOf(c)
end

-- score: lower is better, nil = not a valid target
local function score(plr, cam, fovScale)
	local c, _, root, part = getTarget(plr)
	if not c or not hrp then return end
	local distance = (root.Position - hrp.Position).Magnitude
	if S.visCheck and not visible(c, part) then return end
	if S.auto360 then
		return distance <= S.autoDistance and distance or nil
	end
	local p, onScreen = cam:WorldToViewportPoint(part.Position)
	local fromCenter = (Vector2.new(p.X, p.Y) - cam.ViewportSize / 2).Magnitude
	if onScreen and fromCenter <= S.fovRadius * fovScale then return fromCenter end
end

local locked
local function pickTarget(cam)
	if locked and locked.Parent and score(locked, cam, 1.5) then return locked end
	local best, bestScore = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		local value = score(plr, cam, 1)
		if value and value < bestScore then best, bestScore = plr, value end
	end
	return best
end

local lastShot = 0
-- Your gun script can listen to this if it is not a Tool (common for first person guns):
-- game.Players.LocalPlayer.PlayerGui.br0kennnHub.Shoot.Event:Connect(function() yourFire() end)
local shootSignal = new("BindableEvent", { Name = "Shoot" }, gui)

-- a LocalScript can't damage others, so this uses your weapon and its own damage code
local function shoot()
	if os.clock() - lastShot < 0.16 then return end
	lastShot = os.clock()
	shootSignal:Fire()
	local tool = char and char:FindFirstChildOfClass("Tool")
	if not tool then return end
	tool:Activate()
	-- release it again, so guns that wait for Deactivated can fire the next shot
	task.delay(0.08, function()
		if tool.Parent then tool:Deactivate() end
	end)
end

local fovCircle = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	BackgroundTransparency = 1, Visible = false }, gui)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, fovCircle)
local fovStroke = new("UIStroke", { Thickness = 1.5, Transparency = 0.3 }, fovCircle)
paint(fovStroke, "Color", "accent")

local assisted
-- gentle pull toward one player near the crosshair; the full aimbot takes priority
local function aimAssist(cam, dt)
	local function fromCrosshair(plr)
		local c, _, _, part = getTarget(plr)
		if not c or (S.visCheck and not visible(c, part)) then return nil end
		local p, onScreen = cam:WorldToViewportPoint(part.Position)
		local d = (Vector2.new(p.X, p.Y) - cam.ViewportSize / 2).Magnitude
		if onScreen and d <= S.assistFov then return d end
		return nil
	end
	if not (assisted and assisted.Parent and fromCrosshair(assisted)) then
		assisted = nil
		local best = math.huge
		for _, plr in ipairs(Players:GetPlayers()) do
			local d = fromCrosshair(plr)
			if d and d < best then assisted, best = plr, d end
		end
	end
	if not assisted then return end
	local _, _, _, part = getTarget(assisted)
	local cf = cam.CFrame
	local goal = CFrame.lookAt(cf.Position, part.Position)
	local angle = math.acos(math.clamp(cf.LookVector:Dot(goal.LookVector), -1, 1))
	if angle > 0.002 then
		local alpha = math.min(1 - math.exp(-dt * S.assistStrength), math.rad(S.assistSpeed) * dt / angle)
		cam.CFrame = cf:Lerp(goal, alpha)
	end
end

local onTargetSince, onTargetPlayer
local turning = false

RunService:BindToRenderStep("BrokennnAim", Enum.RenderPriority.Camera.Value + 10, function(dt)
	local cam = workspace.CurrentCamera
	fovCircle.Visible = S.aimbot and S.showFov and not S.auto360
	fovCircle.Size = UDim2.fromOffset(S.fovRadius * 2, S.fovRadius * 2)

	local alive = hum and hum.Health > 0 and hrp and head
	local aiming = alive and not isOpen and (S.auto360 or (S.aimbot
		and (not S.holdRMB or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))))
	locked = aiming and pickTarget(cam) or nil

	if locked then
		local _, _, _, part = getTarget(locked)
		local cf = cam.CFrame
		local goal = CFrame.lookAt(cf.Position, part.Position)
		local angle = math.acos(math.clamp(cf.LookVector:Dot(goal.LookVector), -1, 1))
		local alpha = 1 - math.exp(-dt * 30 / S.smooth)
		if angle > 0.001 then alpha = math.min(alpha, math.rad(S.aimSpeed) * dt / angle) end
		cam.CFrame = cf:Lerp(goal, alpha)
	end

	if S.assist and alive and not isOpen and not locked then aimAssist(cam, dt) end

	-- turn the body toward the target in 360 mode
	if S.auto360 and locked then
		local _, _, root = getTarget(locked)
		local flat = Vector3.new(root.Position.X, hrp.Position.Y, root.Position.Z)
		if (flat - hrp.Position).Magnitude > 0.5 then
			turning = true
			hum.AutoRotate = false
			hrp.CFrame = CFrame.lookAt(hrp.Position, flat)
		end
	elseif turning and hum then
		turning = false
		hum.AutoRotate = true
	end

	-- triggerbot: the locked player, or else whoever is under the crosshair
	local underCrosshair
	if alive and not isOpen and (S.trigger or S.auto360) then
		local ray = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
		local result = castIgnoringSelf(ray.Origin, ray.Direction * 500)
		local plr = result and playerFromPart(result.Instance)
		if plr and getTarget(plr) and (not locked or plr == locked) then underCrosshair = plr end
	end
	if underCrosshair ~= onTargetPlayer then
		onTargetPlayer, onTargetSince = underCrosshair, os.clock()
	end
	if underCrosshair and os.clock() - onTargetSince >= S.triggerDelay then shoot() end

	if S.aura and alive then
		local nearest, best = nil, S.auraRange
		for _, plr in ipairs(Players:GetPlayers()) do
			local c, _, root = getTarget(plr)
			if c and (root.Position - hrp.Position).Magnitude <= best
				and not (S.visCheck and not visible(c, root)) then
				nearest, best = plr, (root.Position - hrp.Position).Magnitude
			end
		end
		-- far targets need the camera on them too, so ranged weapons point the right way
		local farAway = nearest and best > 30
		if nearest and (inFirstPerson() or farAway) then
			-- turn the camera to the target (in first person your body follows it)
			local _, _, _, part = getTarget(nearest)
			cam.CFrame = CFrame.lookAt(cam.CFrame.Position, part.Position)
			shoot()
		elseif nearest then
			local _, _, root = getTarget(nearest)
			local flat = Vector3.new(root.Position.X, hrp.Position.Y, root.Position.Z)
			if (flat - hrp.Position).Magnitude > 0.5 then -- face them so the swing connects
				hrp.CFrame = CFrame.lookAt(hrp.Position, flat)
			end
			shoot()
		end
	end
end)

---------------------------------------------------------------- NOCLIP + SPEED
local noclipped = {}
local normalSpeed, speedHum
local function applySpeed()
	if S.speed and hum then
		if speedHum ~= hum then speedHum, normalSpeed = hum, hum.WalkSpeed end
		hum.WalkSpeed = S.speedValue
	elseif speedHum then
		speedHum.WalkSpeed = normalSpeed
		speedHum = nil
	end
end
onChange.speed = applySpeed
-- sprint scripts and respawns reset WalkSpeed, so keep applying it every frame
RunService.Heartbeat:Connect(function()
	if not S.speed then return end
	if not (hum and hrp and hum.Parent and hum.Health > 0) then return end
	applySpeed()
	-- also push the body directly, for games with their own movement controller
	local move = hum.MoveDirection
	local busy = S.fly or hum.Sit or (S.bhop and UserInputService:IsKeyDown(Enum.KeyCode.Space))
	if not busy and move.Magnitude > 0 then
		hrp.AssemblyLinearVelocity = Vector3.new(move.X * S.speedValue,
			hrp.AssemblyLinearVelocity.Y, move.Z * S.speedValue)
	end
end)
RunService.Stepped:Connect(function()
	if (S.noclip or S.farmMoving) and char then
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") and p.CanCollide then
				noclipped[p] = true
				p.CanCollide = false
			end
		end
	elseif next(noclipped) then
		for p in pairs(noclipped) do p.CanCollide = true end
		noclipped = {}
	end
end)

---------------------------------------------------------------- BHOP + FLY + FLOAT
local mover, moverAttachment, aligner, moverMode

local function clearMover()
	if mover then mover:Destroy() end
	if aligner then aligner:Destroy() end
	if moverAttachment then moverAttachment:Destroy() end
	if moverMode == "fly" and hum then hum.PlatformStand = false end
	mover, aligner, moverAttachment, moverMode = nil, nil, nil, nil
end

local function setMover(mode)
	if moverMode == mode and mover and mover.Parent == hrp then return end
	clearMover()
	if not mode then return end
	moverMode = mode
	moverAttachment = new("Attachment", {}, hrp)
	mover = new("LinearVelocity", { Attachment0 = moverAttachment, MaxForce = 1e6,
		RelativeTo = Enum.ActuatorRelativeTo.World }, hrp)
	if mode == "fly" then
		hum.PlatformStand = true
		aligner = new("AlignOrientation", { Attachment0 = moverAttachment, MaxTorque = 1e6, Responsiveness = 40,
			Mode = Enum.OrientationAlignmentMode.OneAttachment }, hrp)
	else -- float only controls height, so you can still walk around in the air
		mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
		mover.LineDirection = Vector3.yAxis
	end
end

local function held(key)
	if key == Enum.KeyCode.Space and S.touchUp or key == Enum.KeyCode.LeftControl and S.touchDown then return true end
	return not UserInputService:GetFocusedTextBox() and UserInputService:IsKeyDown(key)
end

RunService.Heartbeat:Connect(function()
	if not (hum and hrp and hum.Health > 0) then clearMover(); return end
	setMover(S.fly and "fly" or S.float and "float" or nil)
	local vertical = (held(Enum.KeyCode.Space) and 1 or 0) - (held(Enum.KeyCode.LeftControl) and 1 or 0)

	if moverMode == "fly" then
		local cf = realCFrame or workspace.CurrentCamera.CFrame
		local forward = (held(Enum.KeyCode.W) and 1 or 0) - (held(Enum.KeyCode.S) and 1 or 0)
		local side = (held(Enum.KeyCode.D) and 1 or 0) - (held(Enum.KeyCode.A) and 1 or 0)
		local direction = cf.LookVector * forward + cf.RightVector * side + Vector3.yAxis * vertical
		if S.mobile then -- thumbstick: forward follows where you look
			local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
			if look.Magnitude > 0.01 then
				direction += cf.LookVector * hum.MoveDirection:Dot(look.Unit) + cf.RightVector * hum.MoveDirection:Dot(cf.RightVector)
			end
		end
		mover.VectorVelocity = direction.Magnitude > 0 and direction.Unit * S.flySpeed or Vector3.zero
		local flat = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
		if flat.Magnitude > 0.01 then aligner.CFrame = CFrame.lookAt(Vector3.zero, flat) end
	elseif moverMode == "float" then
		mover.LineVelocity = vertical * 20
	elseif S.bhop and held(Enum.KeyCode.Space) then
		if hum.FloorMaterial ~= Enum.Material.Air then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
		local move = hum.MoveDirection
		if move.Magnitude > 0 then
			hrp.AssemblyLinearVelocity = Vector3.new(move.X * S.bhopSpeed, hrp.AssemblyLinearVelocity.Y, move.Z * S.bhopSpeed)
		end
	end
end)

---------------------------------------------------------------- 2D BOX ESP
local espGui = new("ScreenGui", { Name = "br0kennnEsp", ResetOnSpawn = false, IgnoreGuiInset = true,
	DisplayOrder = 40 }, player.PlayerGui)
local boxes = {}

local function makeBox()
	local box = new("Frame", { BackgroundTransparency = 1, Visible = false }, espGui)
	local stroke = new("UIStroke", { Thickness = 1.5 }, box)
	local name = new("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -2), Size = UDim2.fromOffset(200, 14), Font = Enum.Font.GothamBold,
		TextSize = 12, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.3 }, box)
	local health = new("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(0, -4, 1, 0),
		BorderSizePixel = 0 }, box)
	return { box = box, stroke = stroke, name = name, health = health }
end

Players.PlayerRemoving:Connect(function(plr)
	if boxes[plr] then boxes[plr].box:Destroy(); boxes[plr] = nil end
end)

RunService:BindToRenderStep("BrokennnEsp", Enum.RenderPriority.Camera.Value + 12, function()
	local cam = workspace.CurrentCamera
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local e = boxes[plr] or makeBox()
			boxes[plr] = e
			local c, h, root = getTarget(plr)
			local show = false
			if S.boxEsp and c then
				local mid, onScreen = cam:WorldToViewportPoint(root.Position)
				if onScreen then
					local top = cam:WorldToViewportPoint(root.Position + Vector3.new(0, 3, 0))
					local bottom = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
					local height = math.abs(bottom.Y - top.Y)
					local ratio = math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1)
					show = true
					e.box.Position = UDim2.fromOffset(mid.X - height * 0.3, math.min(top.Y, bottom.Y))
					e.box.Size = UDim2.fromOffset(height * 0.6, height)
					e.stroke.Color = fx(plr == locked and C.glow or C.outline)
					e.name.Text = string.format("%s [%d]", plr.DisplayName, (root.Position - cam.CFrame.Position).Magnitude)
					e.health.Size = UDim2.new(0, 3, ratio, 0)
					e.health.BackgroundColor3 = Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(60, 255, 100), ratio)
				end
			end
			e.box.Visible = show
		end
	end
end)

---------------------------------------------------------------- FIRST PERSON BODY
-- Roblox hides your body in first person; show it while spinning so you can see the rotation
local bodyShown = false
local function setOwnBody(transparency)
	if not char then return end
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") and p.Name ~= "Head" and p.Name ~= "HumanoidRootPart"
			and not p:FindFirstAncestorOfClass("Accessory") then
			p.LocalTransparencyModifier = transparency
		end
	end
end
RunService:BindToRenderStep("BrokennnBody", Enum.RenderPriority.Camera.Value + 13, function()
	local first = inFirstPerson()
	if hat then hat.Visible = not first end -- the hat would block your view
	if S.spin and first then
		bodyShown = true
		setOwnBody(0)
	elseif bodyShown then
		bodyShown = false
		setOwnBody(first and 1 or 0)
	end
end)

---------------------------------------------------------------- TARGET HUD
local hud = new("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, S.hudX, 0.5, S.hudY),
	Size = UDim2.fromOffset(250, 82), BorderSizePixel = 0, BackgroundColor3 = C.hudBg, Active = true,
	BackgroundTransparency = 0.2, GroupTransparency = 1, Visible = false, ZIndex = 20 }, gui)
corner(hud, 14)
local hudScale = new("UIScale", { Scale = S.hudScale }, hud)
local avatar = new("ImageLabel", { Position = UDim2.fromOffset(9, 9), Size = UDim2.fromOffset(64, 64),
	BackgroundColor3 = Color3.fromRGB(80, 80, 80), BorderSizePixel = 0 }, hud)
corner(avatar, 9)
local function hudLabel(y, size, font)
	return new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(83, y),
		Size = UDim2.new(1, -92, 0, 20), Font = font, TextSize = size, TextColor3 = C.hudText,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, hud)
end
local hudName = hudLabel(10, 16, Enum.Font.GothamBold)
local hudHp = hudLabel(31, 14, Enum.Font.GothamMedium)
local barBack = new("Frame", { Position = UDim2.fromOffset(83, 57), Size = UDim2.new(1, -92, 0, 16),
	BackgroundColor3 = Color3.fromRGB(25, 25, 25), BorderSizePixel = 0 }, hud)
corner(barBack, 6)
local bar = new("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = C.hudBar }, barBack)
corner(bar, 6)

local function updateHudStyle()
	hud.BackgroundColor3 = C.hudBg
	bar.BackgroundColor3 = C.hudBar
	hudName.TextColor3, hudHp.TextColor3 = C.hudText, C.hudText
	hud.Position = UDim2.new(0.5, S.hudX, 0.5, S.hudY)
end
table.insert(refreshers, updateHudStyle)

m = module(playersTab, "Target HUD", "targetHud")
slider(m, "Life time (s)", "hudLife", 0, 10, 0.1)
slider(m, "Look distance", "hudLookDistance", 10, 750, 5)
slider(m, "Keep distance", "hudKeepDistance", 10, 750, 5)
slider(m, "Size", "hudScale", 0.5, 2.5, 0.05)
color(m, "Background color", "hudBg", updateHudStyle)
color(m, "Health bar color", "hudBar", updateHudStyle)
color(m, "Text color", "hudText", updateHudStyle)
button(m, "Reset position and size", function()
	S.hudX, S.hudY, S.hudScale = 0, 90, 1
	for _, f in ipairs(refreshers) do f() end
end)

-- while the menu is open: drag the HUD with the left button, resize it with the mouse wheel
local hudDrag
hud.InputBegan:Connect(function(i)
	if isOpen and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
		hudDrag = { start = i.Position, x = S.hudX, y = S.hudY }
	end
end)
hud.InputChanged:Connect(function(i)
	if isOpen and i.UserInputType == Enum.UserInputType.MouseWheel then
		S.hudScale = math.clamp(S.hudScale + i.Position.Z * 0.1, 0.5, 2.5)
		for _, f in ipairs(refreshers) do f() end
	end
end)
UserInputService.InputChanged:Connect(function(i)
	if hudDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		S.hudX = hudDrag.x + i.Position.X - hudDrag.start.X
		S.hudY = hudDrag.y + i.Position.Y - hudDrag.start.Y
		updateHudStyle()
	end
end)
UserInputService.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		hudDrag = nil
	end
end)

local avatars = {} -- UserId -> image
local hudPlayer, hudSeen, hudOpen, avatarOwner = nil, -math.huge, false, nil

local function showAvatar(plr)
	if avatarOwner == plr then return end
	avatarOwner = plr
	avatar.Image = avatars[plr.UserId] or ""
	if avatars[plr.UserId] then return end
	task.spawn(function()
		local ok, image = pcall(Players.GetUserThumbnailAsync, Players, plr.UserId,
			Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		if ok then
			avatars[plr.UserId] = image
			if avatarOwner == plr then avatar.Image = image end
		end
	end)
end

local function setHudOpen(open)
	if open == hudOpen then return end
	hudOpen = open
	if open then hud.Visible = true end
	tween(hud, 0.25, { GroupTransparency = open and 0 or 1 })
	if not open then
		task.delay(0.3, function() if not hudOpen then hud.Visible = false end end)
	end
end

local function distanceTo(plr)
	local their = plr and plr.Character
	local root = their and their:FindFirstChild("HumanoidRootPart")
	return root and hrp and (root.Position - hrp.Position).Magnitude
end

RunService.RenderStepped:Connect(function()
	local looked = S.targetHud and lookedAtCharacter(S.hudLookDistance + 30) -- extra for camera zoom
	local plr = looked and Players:GetPlayerFromCharacter(looked)
	local away = plr and distanceTo(plr)
	if plr and plr ~= player and away and away <= S.hudLookDistance then
		hudPlayer, hudSeen = plr, os.clock()
	end

	-- after you look away it stays for "life time", while the player is within "keep distance"
	local distance = distanceTo(hudPlayer)
	local looking = plr ~= nil and plr == hudPlayer and away ~= nil and away <= S.hudLookDistance
	local keep = distance ~= nil and hudPlayer.Parent ~= nil
		and (looking or (os.clock() - hudSeen <= S.hudLife and distance <= S.hudKeepDistance))

	-- with the menu open it always shows (yourself as a preview), so you can edit it
	local shown = keep and hudPlayer or (isOpen and player) or nil
	local h = shown and shown.Character and shown.Character:FindFirstChildOfClass("Humanoid")
	local visibleNow = S.targetHud and h ~= nil
	if visibleNow then
		showAvatar(shown)
		hudName.Text = shown.DisplayName
		hudHp.Text = string.format("HP: %.1f  |  %d studs", h.Health, distanceTo(shown) or 0)
		bar.Size = bar.Size:Lerp(UDim2.fromScale(math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1), 1), 0.2)
	end
	hudScale.Scale += (S.hudScale * (visibleNow and 1 or 0.85) - hudScale.Scale) * 0.25
	setHudOpen(visibleNow)
end)

---------------------------------------------------------------- TARGET ESP
do
	S.targetEsp, S.tespMode, S.tespSize, S.tespSpeed, S.tespDistance, S.tespThickness =
		false, "Square", 1, 90, 150, 3
	C.targetEsp = rgb(80, 255, 220)

	local t = module(playersTab, "Target ESP", "targetEsp")
	choice(t, "Mode", "tespMode", { "Square", "Circle", "Triangle", "Star", "Orbs" })
	slider(t, "Size", "tespSize", 0.4, 3, 0.1)
	slider(t, "Rotate speed", "tespSpeed", 0, 720, 10)
	slider(t, "Distance", "tespDistance", 10, 750, 5)
	slider(t, "Thickness", "tespThickness", 1, 8, 1)
	color(t, "Marker color", "targetEsp")

	local holder = new("Folder", { Name = "TargetEsp" }, espGui)
	local pool, used = {}, 0

	local function piece()
		used += 1
		local f = pool[used]
		if not f then
			f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0 }, holder)
			new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
			pool[used] = f
		end
		f.Visible = true
		return f
	end
	local function line(a, b, col)
		local f, d = piece(), b - a
		f.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
		f.Size = UDim2.fromOffset(d.Magnitude + S.tespThickness, S.tespThickness)
		f.Rotation = math.deg(math.atan2(d.Y, d.X))
		f.BackgroundColor3, f.BackgroundTransparency = col, 0
	end
	local function dot(p, size, col, transparency)
		local f = piece()
		f.Position, f.Size, f.Rotation = UDim2.fromOffset(p.X, p.Y), UDim2.fromOffset(size, size), 0
		f.BackgroundColor3, f.BackgroundTransparency = col, transparency
	end
	local function around(center, radius, angle)
		return center + Vector2.new(math.cos(angle), math.sin(angle)) * radius
	end

	local shapes = {
		Square = function(c, r, a, col) -- four rotating corners
			for i = 0, 3 do
				local angle = a + i * math.pi / 2 + math.pi / 4
				local corner0 = around(c, r, angle)
				local nextCorner = around(c, r, angle + math.pi / 2)
				local prevCorner = around(c, r, angle - math.pi / 2)
				line(corner0, corner0:Lerp(nextCorner, 0.3), col)
				line(corner0, corner0:Lerp(prevCorner, 0.3), col)
			end
		end,
		Circle = function(c, r, a, col) -- three arcs
			for arc = 0, 2 do
				local start = a + arc * math.pi * 2 / 3
				for i = 0, 7 do
					line(around(c, r, start + i * 0.19), around(c, r, start + (i + 1) * 0.19), col)
				end
			end
		end,
		Triangle = function(c, r, a, col)
			for i = 0, 2 do
				line(around(c, r, a + i * math.pi * 2 / 3), around(c, r, a + (i + 1) * math.pi * 2 / 3), col)
			end
		end,
		Star = function(c, r, a, col)
			for i = 0, 9 do
				local r1, r2 = i % 2 == 0 and r or r * 0.45, i % 2 == 0 and r * 0.45 or r
				line(around(c, r1, a + i * math.pi / 5), around(c, r2, a + (i + 1) * math.pi / 5), col)
			end
		end,
		Orbs = function(c, r, a, col) -- three comets circling the body
			for orb = 0, 2 do
				for tail = 0, 9 do
					local angle = a + orb * math.pi * 2 / 3 - tail * 0.12
					local p = c + Vector2.new(math.cos(angle) * r, math.sin(angle) * r * 0.35 + (orb - 1) * r * 0.45)
					dot(p, (S.tespThickness + 6) * (1 - tail / 12), col, tail / 11)
				end
			end
		end,
	}

	local current, lastSeen, spinNow = nil, 0, 0

	local function inRange(plr)
		if not (plr and plr.Parent and hrp) then return nil end
		local c, _, root = getTarget(plr)
		if c and (root.Position - hrp.Position).Magnitude <= S.tespDistance then return root end
		return nil
	end

	RunService:BindToRenderStep("BrokennnTargetEsp", Enum.RenderPriority.Camera.Value + 14, function(dt)
		used = 0
		if S.targetEsp then
			local cam = workspace.CurrentCamera
			spinNow = (spinNow + math.rad(S.tespSpeed) * dt) % (math.pi * 2)

			-- aimbot target first, then whoever is closest to the crosshair
			local found = inRange(locked) and locked or inRange(assisted) and assisted
			if not found then
				local best = 250
				for _, plr in ipairs(Players:GetPlayers()) do
					local root = plr ~= player and inRange(plr)
					if root then
						local p, onScreen = cam:WorldToViewportPoint(root.Position)
						local d = (Vector2.new(p.X, p.Y) - cam.ViewportSize / 2).Magnitude
						if onScreen and d < best then found, best = plr, d end
					end
				end
			end
			if found then
				current, lastSeen = found, os.clock()
			elseif os.clock() - lastSeen > 1.5 then
				current = nil
			end

			local root = inRange(current)
			if root then
				local mid, onScreen = cam:WorldToViewportPoint(root.Position)
				if onScreen then
					local top = cam:WorldToViewportPoint(root.Position + Vector3.new(0, 2.5, 0))
					local radius = math.max(math.abs(mid.Y - top.Y), 16) * S.tespSize
					local draw = shapes[S.tespMode] or shapes.Square
					draw(Vector2.new(mid.X, mid.Y), radius, spinNow, fx(C.targetEsp))
				end
			end
		end
		for i = used + 1, #pool do pool[i].Visible = false end
	end)
end

---------------------------------------------------------------- KILL EFFECT (only you see it)
do
	S.killFx, S.killGhost, S.killBomb, S.killMine = false, true, true, false
	S.killRise, S.killBombHeight = 18, 40
	C.killBoom = rgb(255, 140, 40)

	local k = module(visuals, "Kill effect", "killFx")
	option(k, "Ghost flies to the sky", "killGhost")
	option(k, "Bomb falls and explodes", "killBomb")
	option(k, "Also when I die", "killMine")
	slider(k, "Ghost fly speed", "killRise", 4, 60, 1)
	slider(k, "Bomb height", "killBombHeight", 10, 100, 5)
	color(k, "Explosion color", "killBoom")

	local function ghostPart(part)
		return new(part, { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false }, fxFolder)
	end

	-- a copy of the dead body, made before it falls apart
	local function makeGhost(c)
		c.Archivable = true
		for _, o in ipairs(c:GetDescendants()) do o.Archivable = true end
		local ghost = c:Clone()
		if not ghost then return nil end
		for _, o in ipairs(ghost:GetDescendants()) do
			if o:IsA("BaseScript") or o:IsA("Sound") or o:IsA("ForceField") or o:IsA("Tool") then
				o:Destroy()
			elseif o:IsA("BasePart") then
				o.Anchored, o.CanCollide, o.CanQuery, o.CanTouch = true, false, false, false
				if o.Transparency < 1 then o.Transparency = 0.5 end
			elseif o:IsA("Decal") then
				o.Transparency = 0.5
			elseif o:IsA("Humanoid") then -- kept, so clothes still show
				o.EvaluateStateMachine = false
				o.RequiresNeck = false
				o.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				o.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
			end
		end
		return ghost
	end

	local function flyUp(ghost)
		ghost.Parent = fxFolder
		local start, began = ghost:GetPivot(), os.clock()
		local connection
		connection = RunService.RenderStepped:Connect(function()
			local t = os.clock() - began
			if t > 4 or not ghost.Parent then
				connection:Disconnect()
				ghost:Destroy()
				return
			end
			ghost:PivotTo(CFrame.new(start.Position + Vector3.new(0, t * S.killRise, 0))
				* CFrame.Angles(0, t * 2, 0) * start.Rotation)
		end)
	end

	local function explode(position)
		-- zero pressure and joint radius: looks like an explosion but pushes and breaks nothing
		new("Explosion", { Position = position, BlastPressure = 0, BlastRadius = 6,
			DestroyJointRadiusPercent = 0, ExplosionType = Enum.ExplosionType.NoCraters }, fxFolder)
		local ball = ghostPart("Part")
		ball.Shape, ball.Material, ball.Color = Enum.PartType.Ball, Enum.Material.Neon, fx(C.killBoom)
		ball.Size, ball.Position, ball.Transparency = Vector3.one * 2, position, 0.2
		tween(ball, 0.6, { Size = Vector3.one * 18, Transparency = 1 })
		task.delay(0.7, function() ball:Destroy() end)
	end

	local function dropBomb(position, landed)
		local bomb = ghostPart("Part")
		bomb.Shape, bomb.Color, bomb.Material = Enum.PartType.Ball, rgb(20, 20, 24), Enum.Material.Metal
		bomb.Size = Vector3.one * 3
		bomb.Position = position + Vector3.new(0, S.killBombHeight, 0)
		local spark = new("PointLight", { Color = fx(C.killBoom), Range = 14, Brightness = 3 }, bomb)
		local fire = new("Fire", { Size = 3, Heat = 8, Color = spark.Color }, bomb)
		fire.SecondaryColor = spark.Color
		local fall = TweenService:Create(bomb, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = position })
		fall.Completed:Once(function()
			bomb:Destroy()
			explode(position)
			landed()
		end)
		fall:Play()
	end

	local function onDeath(plr, c)
		if not S.killFx or (plr == player and not S.killMine) then return end
		local root = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Head")
		if not root then return end
		local position = root.Position
		local ghost = S.killGhost and makeGhost(c)
		local function rise()
			if ghost then flyUp(ghost) end
		end
		if S.killBomb then dropBomb(position, rise) else rise() end
	end

	local function watch(plr)
		local function added(c)
			local h = c:WaitForChild("Humanoid", 10)
			if h then h.Died:Once(function() onDeath(plr, c) end) end
		end
		if plr.Character then task.spawn(added, plr.Character) end
		plr.CharacterAdded:Connect(added)
	end
	for _, plr in ipairs(Players:GetPlayers()) do watch(plr) end
	Players.PlayerAdded:Connect(watch)
end

---------------------------------------------------------------- CUSTOM CURSOR
do
	S.cursor, S.curNormal, S.curLock, S.curAim = false, "Pixel arrow", "Plus", "Circle"
	S.curSize, S.curThickness, S.curGap, S.curSpin = 1, 2, 6, 0
	S.curDot, S.curOutline, S.curRainbow, S.curImage = true, true, false, ""
	C.cursor = rgb(255, 255, 255)

	local STYLES = { "Pixel arrow", "X", "Cross", "Plus", "Circle", "Image" }
	local m2 = module(screen, "Custom cursor", "cursor")
	choice(m2, "Normal cursor", "curNormal", STYLES)
	choice(m2, "Shift lock / 1st person", "curLock", STYLES)
	choice(m2, "Aiming (right mouse)", "curAim", STYLES)
	slider(m2, "Size", "curSize", 0.5, 3, 0.1)
	slider(m2, "Thickness", "curThickness", 1, 6, 1)
	slider(m2, "Center gap", "curGap", 0, 20, 1)
	slider(m2, "Rotate speed", "curSpin", 0, 360, 10)
	option(m2, "Center dot", "curDot")
	option(m2, "Dark outline", "curOutline")
	option(m2, "RGB cursor", "curRainbow")
	color(m2, "Cursor color", "cursor")
	local imageBox = textbox(m2, "Image ID", "your own image asset ID", S.curImage,
		function(v) S.curImage = v end)
	table.insert(refreshers, function() imageBox.Text = S.curImage end)

	local cursorGui = new("ScreenGui", { Name = "br0kennnCursor", ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = 1000 }, player.PlayerGui)
	local image = new("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Visible = false }, cursorGui)
	local pool, used = {}, 0

	local function piece(position, size, col, rotation, round)
		used += 1
		local e = pool[used]
		if not e then
			local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0 }, cursorGui)
			e = { f = f, corner = new("UICorner", {}, f),
				stroke = new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1 }, f) }
			pool[used] = e
		end
		e.f.Visible = true
		e.f.Position = UDim2.fromOffset(position.X, position.Y)
		e.f.Size = UDim2.fromOffset(size.X, size.Y)
		e.f.Rotation = rotation or 0
		e.f.BackgroundColor3 = col
		e.corner.CornerRadius = UDim.new(round and 1 or 0, 0)
		return e
	end
	local function line(a, b, col)
		local d = b - a
		local e = piece((a + b) / 2, Vector2.new(d.Magnitude + S.curThickness, S.curThickness), col,
			math.deg(math.atan2(d.Y, d.X)), true)
		e.stroke.Enabled = S.curOutline
	end
	local function dot(c, col)
		local size = (S.curThickness + 2) * S.curSize
		piece(c, Vector2.new(size, size), col, 0, true).stroke.Enabled = S.curOutline
	end
	local function around(c, r, a)
		return c + Vector2.new(math.cos(a), math.sin(a)) * r
	end
	local function spokes(c, col, angle)
		local inner = S.curGap * S.curSize
		for i = 0, 3 do
			local a = angle + i * math.pi / 2
			line(around(c, inner, a), around(c, inner + 11 * S.curSize, a), col)
		end
		if S.curDot then dot(c, col) end
	end

	-- # = black edge, o = cursor color, r = red
	local ARROW = { "#", "##", "#o#", "#oo#", "#ooo#", "#oooo#", "#ooooo#", "#oooooo#", "#ooooooo#",
		"#ooooo####", "#oo#oo#", "#o# #oo#", "##  #oo#", "#    #oo#", "     #oo#", "      ##" }
	local HEART = { " ## ## ", "#rr#rr#", "#rrrrr#", " #rrr# ", "  #r#  ", "   #   " }
	local function bitmap(map, origin, px, col)
		for y, row in ipairs(map) do
			for x = 1, #row do
				local ch = string.sub(row, x, x)
				if ch ~= " " then
					local pixel = ch == "o" and col or ch == "r" and rgb(235, 50, 70) or Color3.new(0, 0, 0)
					piece(origin + Vector2.new(x - 0.5, y - 0.5) * px, Vector2.new(px, px), pixel).stroke.Enabled = false
				end
			end
		end
	end

	local styles = {
		["Pixel arrow"] = function(c, col)
			local px = math.max(math.floor(1.5 * S.curSize + 0.5), 1)
			bitmap(ARROW, c, px, col)
			bitmap(HEART, c + Vector2.new(10, 13) * px, px, col)
		end,
		X = function(c, col, spin) spokes(c, col, spin + math.pi / 4) end,
		Plus = function(c, col, spin) spokes(c, col, spin) end,
		Cross = function(c, col) -- hollow outlined cross
			local points = { {-75,-450}, {75,-450}, {75,-225}, {300,-225}, {300,-75}, {75,-75},
				{75,450}, {-75,450}, {-75,-75}, {-300,-75}, {-300,-225}, {-75,-225} }
			local k = 18 * S.curSize / 450
			for i, a in ipairs(points) do
				local b = points[i % #points + 1]
				line(c + Vector2.new(a[1], a[2]) * k, c + Vector2.new(b[1], b[2]) * k, col)
			end
		end,
		Circle = function(c, col, spin)
			local r = (6 + S.curGap) * S.curSize
			for i = 0, 23 do
				line(around(c, r, spin + i * math.pi / 12), around(c, r, spin + (i + 1) * math.pi / 12), col)
			end
			if S.curDot then dot(c, col) end
		end,
	}

	local hidden, spin = false, 0
	RunService:BindToRenderStep("BrokennnCursor", Enum.RenderPriority.Camera.Value + 15, function(dt)
		used = 0
		image.Visible = false
		-- the menu always gets a visible pointer
		if S.cursor and not UserInputService:GetFocusedTextBox() then
			local centered = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
			local position = centered and workspace.CurrentCamera.ViewportSize / 2
				or UserInputService:GetMouseLocation()
			local aiming = not isOpen and (locked ~= nil
				or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
			local style = isOpen and S.curNormal or aiming and S.curAim or centered and S.curLock or S.curNormal
			local col = (S.curRainbow or S.rainbow) and rainbow() or C.cursor
			spin = (spin + math.rad(S.curSpin) * dt) % (math.pi * 2)

			local id = string.match(S.curImage, "%d+")
			if style == "Image" and id then
				image.Image = "rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150"
				image.ImageColor3 = col
				image.Position = UDim2.fromOffset(position.X, position.Y)
				image.Size = UDim2.fromOffset(32 * S.curSize, 32 * S.curSize)
				image.Visible = true
			else
				(styles[style] or styles.Plus)(position, col, spin)
			end
			hidden = true
			UserInputService.MouseIconEnabled = false
		elseif hidden then
			hidden = false
			UserInputService.MouseIconEnabled = true
		end
		for i = used + 1, #pool do pool[i].f.Visible = false end
	end)
end

---------------------------------------------------------------- KEYSTROKES
do
	S.keys, S.keysCps, S.keysSize, S.keysFade, S.keysX, S.keysY = false, true, 1, 0.35, 20, -140
	C.keysFill = rgb(140, 110, 255)
	C.keysBg = rgb(60, 60, 64)
	C.keysText = rgb(255, 255, 255)

	local k = module(screen, "Keystrokes", "keys")
	option(k, "Show CPS", "keysCps")
	slider(k, "Size", "keysSize", 0.5, 2.5, 0.05)
	slider(k, "Background see-through", "keysFade", 0, 0.9, 0.05)
	color(k, "Pressed color", "keysFill")
	color(k, "Background color", "keysBg")
	color(k, "Text color", "keysText")
	button(k, "Reset position and size", function()
		S.keysX, S.keysY, S.keysSize = 20, -140, 1
		for _, f in ipairs(refreshers) do f() end
	end)

	local panel = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1),
		Size = UDim2.fromOffset(174, 220), Active = true, Visible = false, ZIndex = 20 }, gui)
	local panelScale = new("UIScale", {}, panel)

	local keys = {}
	local function addKey(title, x, y, w, h, isDown, clickType)
		local f = new("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
			BorderSizePixel = 0 }, panel)
		corner(f, 4)
		local text = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
			Font = Enum.Font.Arcade, TextSize = clickType and 18 or 24, Text = title,
			TextStrokeTransparency = 0.5 }, f)
		local line = title == "" and new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(70, 4), BorderSizePixel = 0 }, f) or nil
		table.insert(keys, { frame = f, text = text, line = line, title = title, isDown = isDown,
			clickType = clickType, clicks = {}, amount = 0 })
	end

	local function keyDown(code)
		return function() return held(code) end
	end
	local function mouseDown(button_)
		return function() return UserInputService:IsMouseButtonPressed(button_) end
	end
	addKey("W", 60, 0, 54, 54, keyDown(Enum.KeyCode.W))
	addKey("A", 0, 60, 54, 54, keyDown(Enum.KeyCode.A))
	addKey("S", 60, 60, 54, 54, keyDown(Enum.KeyCode.S))
	addKey("D", 120, 60, 54, 54, keyDown(Enum.KeyCode.D))
	addKey("LMB", 0, 120, 84, 54, mouseDown(Enum.UserInputType.MouseButton1), Enum.UserInputType.MouseButton1)
	addKey("RMB", 90, 120, 84, 54, mouseDown(Enum.UserInputType.MouseButton2), Enum.UserInputType.MouseButton2)
	addKey("", 0, 180, 174, 40, keyDown(Enum.KeyCode.Space))

	-- drag it while the menu is open
	local keysDrag
	panel.InputBegan:Connect(function(i)
		if isOpen and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			keysDrag = { start = i.Position, x = S.keysX, y = S.keysY }
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if keysDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			S.keysX = keysDrag.x + i.Position.X - keysDrag.start.X
			S.keysY = keysDrag.y + i.Position.Y - keysDrag.start.Y
		end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			keysDrag = nil
		end
	end)

	-- count clicks for CPS
	UserInputService.InputBegan:Connect(function(i)
		for _, key in ipairs(keys) do
			if key.clickType == i.UserInputType then table.insert(key.clicks, os.clock()) end
		end
	end)

	RunService.RenderStepped:Connect(function(dt)
		panel.Visible = S.keys
		panel.Position = UDim2.new(0, S.keysX, 1, S.keysY)
		panelScale.Scale = S.keysSize
		local now = os.clock()
		for _, key in ipairs(keys) do
			while key.clicks[1] and now - key.clicks[1] > 1 do table.remove(key.clicks, 1) end
			local down = key.isDown() and 1 or 0
			key.amount += (down - key.amount) * math.min(dt * 25, 1) -- quick smooth fill
			local fill = S.rainbow and rainbow() or C.keysFill
			key.frame.BackgroundColor3 = C.keysBg:Lerp(fill, key.amount)
			key.frame.BackgroundTransparency = S.keysFade * (1 - key.amount)
			key.text.TextColor3 = C.keysText
			if key.line then key.line.BackgroundColor3 = C.keysText end
			if key.clickType then
				key.text.Text = S.keysCps and (key.title .. "\n" .. #key.clicks .. " CPS") or key.title
			end
		end
	end)
end

---------------------------------------------------------------- OTHERS: AUTO FARM (Build A Boat map)
do
	S.autoFarm, S.farmSpeed, S.farmWait = false, 150, 0.5

	local others = makeTab("Others", 8)
	local a = module(others, "Auto farm (Build A Boat)", "autoFarm")
	a.Parent.Name = "BAB"
	slider(a, "Fly speed", "farmSpeed", 30, 600, 10)
	slider(a, "Wait at each stage (s)", "farmWait", 0, 3, 0.1)

	-- stage points in order, then the chest at the end
	local function route()
		local boat = workspace:FindFirstChild("BoatStages")
		local stages = boat and boat:FindFirstChild("NormalStages")
		if not stages then return nil end
		local points = {}
		for i = 1, 10 do
			local stage = stages:FindFirstChild("CaveStage" .. i)
			local part = stage and stage:FindFirstChild("DarknessPart", true)
			if part then table.insert(points, part) end
		end
		local theEnd = stages:FindFirstChild("TheEnd")
		local chest = theEnd and theEnd:FindFirstChild("GoldenChest", true)
		local trigger = chest and chest:FindFirstChild("Trigger", true)
		if trigger then table.insert(points, trigger) end
		return #points > 0 and points or nil
	end

	local function running(c)
		return S.autoFarm and char == c and hum and hum.Health > 0 and hrp and hrp.Parent
	end

	local function flyTo(c, position)
		while running(c) do
			local dt = RunService.Heartbeat:Wait()
			if not running(c) then return false end
			local offset = position - hrp.Position
			local step = S.farmSpeed * dt
			hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
			if offset.Magnitude <= step then
				hrp.CFrame = CFrame.new(position)
				return true
			end
			hrp.CFrame = CFrame.new(hrp.Position + offset.Unit * step)
		end
		return false
	end

	local function hold(c, seconds)
		local position, start = hrp.Position, os.clock()
		while running(c) and os.clock() - start < seconds do
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.CFrame = CFrame.new(position)
			RunService.Heartbeat:Wait()
		end
	end

	task.spawn(function()
		while true do
			task.wait(0.5)
			local c = char
			if not running(c) then continue end
			local points = route()
			if not points then
				S.autoFarm = false
				for _, f in ipairs(refreshers) do f() end
				notify("No BoatStages.NormalStages in workspace")
				continue
			end
			for _, part in ipairs(points) do
				if not flyTo(c, part.Position) then break end
				hold(c, S.farmWait)
			end
			-- wait at the chest until the map respawns you, then go again
			local start = os.clock()
			while running(c) and os.clock() - start < 30 do
				hrp.AssemblyLinearVelocity = Vector3.zero
				RunService.Heartbeat:Wait()
			end
		end
	end)
end

---------------------------------------------------------------- OTHERS: ROLE ESP (Murder Mystery map)
do
	S.roleEsp = false
	module(pages.Others, "Role ESP", "roleEsp").Parent.Name = "MM2"

	local ROLE_COLORS = {
		Murderer = rgb(255, 40, 40), Sheriff = rgb(40, 110, 255),
		Hero = rgb(255, 220, 30), Innocent = rgb(40, 230, 90),
	}
	local marks = {}
	local firstSheriff -- UserId of the sheriff this round

	local function has(plr, toolName)
		local c, backpack = plr.Character, plr:FindFirstChildOfClass("Backpack")
		return (c and c:FindFirstChild(toolName) or backpack and backpack:FindFirstChild(toolName)) ~= nil
	end

	local function remove(plr)
		local m3 = marks[plr]
		if m3 then m3.highlight:Destroy(); m3.tag:Destroy(); marks[plr] = nil end
	end
	Players.PlayerRemoving:Connect(remove)

	local function getMark(plr)
		local m3 = marks[plr]
		if not m3 then
			local highlight = new("Highlight", { FillTransparency = 0.55,
				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop }, fxFolder)
			local tag = new("BillboardGui", { Size = UDim2.fromOffset(200, 20), AlwaysOnTop = true,
				StudsOffset = Vector3.new(0, 3, 0) }, fxFolder)
			local text = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
				Font = Enum.Font.GothamBold, TextSize = 13, TextStrokeTransparency = 0.3 }, tag)
			m3 = { highlight = highlight, tag = tag, text = text }
			marks[plr] = m3
		end
		return m3
	end

	local last = 0
	RunService.Heartbeat:Connect(function()
		if os.clock() - last < 0.2 then return end
		last = os.clock()

		local murdererExists = false
		for _, plr in ipairs(Players:GetPlayers()) do
			if has(plr, "Knife") then murdererExists = true end
		end
		if not murdererExists then firstSheriff = nil end -- round is over
		if murdererExists and not firstSheriff then
			for _, plr in ipairs(Players:GetPlayers()) do
				if has(plr, "Gun") then firstSheriff = plr.UserId; break end
			end
		end

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then
				local c = plr.Character
				local head_ = c and c:FindFirstChild("Head")
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if S.roleEsp and head_ and h and h.Health > 0 then
					local role = "Innocent"
					if has(plr, "Knife") then
						role = "Murderer"
					elseif has(plr, "Gun") then
						role = (firstSheriff and firstSheriff ~= plr.UserId) and "Hero" or "Sheriff"
					end
					local m3 = getMark(plr)
					local col = ROLE_COLORS[role]
					m3.highlight.Adornee = c
					m3.highlight.FillColor, m3.highlight.OutlineColor = col, col
					m3.tag.Adornee = head_
					m3.text.TextColor3 = col
					m3.text.Text = plr.DisplayName .. "  |  " .. role
				else
					remove(plr)
				end
			end
		end
	end)

	S.autoMurder, S.sheriffAim, S.sheriffShoot, S.autoGun = false, false, false, false
	module(pages.Others, "Auto win as murderer", "autoMurder").Parent.Name = "MM2"
	local aimBody = module(pages.Others, "Sheriff aimbot", "sheriffAim")
	aimBody.Parent.Name = "MM2"
	option(aimBody, "Also shoot automatically", "sheriffShoot")
	module(pages.Others, "Auto grab dropped gun", "autoGun").Parent.Name = "MM2"

	local function alive()
		return char and hum and hum.Health > 0 and hrp and hrp.Parent
	end

	local function equip(name)
		local tool = char:FindFirstChild(name)
		if tool then return tool end
		local backpack = player:FindFirstChildOfClass("Backpack")
		tool = backpack and backpack:FindFirstChild(name)
		if tool then hum:EquipTool(tool) end
		return tool
	end

	-- murderer: go behind every player and use the knife
	task.spawn(function()
		while gui.Parent do
			task.wait(0.3)
			if not (S.autoMurder and alive() and has(player, "Knife")) then continue end
			local start = hrp.CFrame
			for _, plr in ipairs(Players:GetPlayers()) do
				local began = os.clock()
				while S.autoMurder and alive() and plr ~= player and os.clock() - began < 2 do
					local c = plr.Character
					local h = c and c:FindFirstChildOfClass("Humanoid")
					local root = c and c:FindFirstChild("HumanoidRootPart")
					if not (h and root and h.Health > 0) or c:FindFirstChildOfClass("ForceField") then break end
					local knife = equip("Knife")
					if not knife then break end
					hrp.CFrame = root.CFrame * CFrame.new(0, 0, 2)
					hrp.AssemblyLinearVelocity = Vector3.zero
					knife:Activate()
					task.wait(0.15)
				end
			end
			if alive() then hrp.CFrame = start end
		end
	end)

	-- sheriff / hero: aim at whoever holds the knife
	S.snapUntil = 0 -- set by the "Shoot murderer" button
	local aimSince, lockedMouse = nil, false

	local function murdererPart()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and has(plr, "Knife") then
				local c = plr.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if h and h.Health > 0 then
					-- torso is the biggest target; try the head if the torso is covered
					for _, name in ipairs({ "UpperTorso", "Torso", "HumanoidRootPart", "Head" }) do
						local part = c:FindFirstChild(name)
						if part and visible(c, part) then return part, c end
					end
				end
			end
		end
	end

	RunService:BindToRenderStep("BrokennnSheriff", Enum.RenderPriority.Camera.Value + 9, function()
		local snapping = os.clock() < S.snapUntil
		local part, c
		if (S.sheriffAim or snapping) and not isOpen and alive() and char:FindFirstChild("Gun") then
			part, c = murdererPart()
		end
		if not part then
			aimSince = nil
			if lockedMouse then
				lockedMouse = false
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end
			return
		end
		aimSince = aimSince or os.clock()
		-- put the mouse in the middle too, because guns usually fire at the mouse
		lockedMouse = true
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		local cam = workspace.CurrentCamera
		local lead = part.AssemblyLinearVelocity * math.min(player:GetNetworkPing(), 0.2)
		cam.CFrame = CFrame.lookAt(cam.CFrame.Position, part.Position + lead)

		-- wait for the camera to settle, and only fire when the crosshair is really on them
		if (snapping or S.sheriffShoot) and os.clock() - aimSince >= 0.15 then
			local ray = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
			local hit = castIgnoringSelf(ray.Origin, ray.Direction * 500)
			if hit and hit.Instance:IsDescendantOf(c) then
				hum.TargetPoint = hit.Position -- classic tools fire at this point
				shoot()
				S.snapUntil = 0
			end
		end
	end)


	-- coin farm: fly smoothly to the nearest coin
	S.coinFarm, S.coinSpeed = false, 25
	local coinBody = module(pages.Others, "Coin auto farm", "coinFarm")
	coinBody.Parent.Name = "MM2"
	slider(coinBody, "Fly speed", "coinSpeed", 10, 200, 5)
	S.coinNames = "coin, ball, candy, pumpkin, snow, egg, token"
	local namesBox = textbox(coinBody, "Coin names", "name1, name2", S.coinNames,
		function(v) S.coinNames = v end)
	table.insert(refreshers, function() namesBox.Text = S.coinNames end)

	-- keep a list of touchable parts, so the whole map is never searched again
	local touchables = {}
	local function track(o)
		if o:IsA("TouchTransmitter") and o.Parent and o.Parent:IsA("BasePart") then
			touchables[o.Parent] = o
		end
	end
	for _, o in ipairs(workspace:GetDescendants()) do track(o) end
	workspace.DescendantAdded:Connect(track)
	workspace.DescendantRemoving:Connect(function(o)
		if o:IsA("TouchTransmitter") then
			for part, touch in pairs(touchables) do
				if touch == o then touchables[part] = nil; break end
			end
		end
	end)

	local function namedCoin(part)
		local name = string.lower(part.Name)
		for word in string.gmatch(string.lower(S.coinNames), "[^,]+") do
			word = string.match(word, "^%s*(.-)%s*$")
			if word ~= "" and string.find(name, word, 1, true) then return true end
		end
		return false
	end

	-- only parts in a CoinContainer or with a coin name, never far up, down or away
	local function findCoin(done)
		local coin, best = nil, math.huge
		for part in pairs(touchables) do
			if part.Parent and not done[part] then
				local model = part:FindFirstAncestorOfClass("Model")
				local onPlayer = part:FindFirstAncestorOfClass("Tool")
					or (model and model:FindFirstChildOfClass("Humanoid"))
				if not onPlayer and (part:FindFirstAncestor("CoinContainer") or namedCoin(part)) then
					local offset = part.Position - hrp.Position
					local d = offset.Magnitude
					if d < best and d < 600 and math.abs(offset.Y) < 80 then coin, best = part, d end
				end
			end
		end
		return coin
	end

	task.spawn(function()
		local done = setmetatable({}, { __mode = "k" })
		while gui.Parent do
			task.wait(0.25)
			if not (S.coinFarm and alive()) or S.attacking then continue end
			for part, when in pairs(done) do -- try skipped coins again later
				if os.clock() - when > 30 then done[part] = nil end
			end
			local coin = findCoin(done)
			if not coin then continue end

			local touch = coin:FindFirstChildOfClass("TouchTransmitter")
			local best, progressAt = math.huge, os.clock()
			while S.coinFarm and alive() and coin.Parent and not S.attacking do
				local dt = RunService.Heartbeat:Wait()
				if not alive() or (touch and touch.Parent ~= coin) then break end -- collected
				local offset = coin.Position - hrp.Position
				local distance = offset.Magnitude
				-- not getting closer (stuck, pushed back, or coin won't collect) for 5 s: skip it
				if distance < best - 1 then
					best, progressAt = distance, os.clock()
				elseif os.clock() - progressAt >= 5 then
					break
				end
				local step = S.coinSpeed * dt
				S.farmMoving = true -- walls can't launch you while this is on
				hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
				if distance <= math.max(step, 1) then
					-- bob a little on the coin so the touch registers
					hrp.CFrame = CFrame.new(coin.Position + Vector3.new(0, math.sin(os.clock() * 12) * 0.8, 0))
				else
					hrp.CFrame = CFrame.new(hrp.Position + offset.Unit * step)
				end
			end
			done[coin] = os.clock()
			local gone = not coin.Parent or (touch and touch.Parent ~= coin)
			-- only count it if you were on it; other players take coins too
			if gone and not S.realBag and alive() and (coin.Position - hrp.Position).Magnitude < 5 then
				S.bag = (S.bag or 0) + 1
			end
			S.farmMoving = false
			if alive() then hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.zero, Vector3.zero end
		end
	end)

	-- sheriff / hero: shoot when the murderer is under your crosshair
	S.sheriffTrigger, S.sheriffDelay = false, 0.05
	local trigBody = module(pages.Others, "Sheriff triggerbot", "sheriffTrigger")
	trigBody.Parent.Name = "MM2"
	slider(trigBody, "Shot delay (s)", "sheriffDelay", 0, 0.5, 0.01)

	local seenAt
	RunService.Heartbeat:Connect(function()
		local murderer
		if S.sheriffTrigger and not isOpen and alive() and char:FindFirstChild("Gun") then
			local cam = workspace.CurrentCamera
			local point = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
				and cam.ViewportSize / 2 or UserInputService:GetMouseLocation()
			if S.mobile then point = cam.ViewportSize / 2 end
			local ray = cam:ViewportPointToRay(point.X, point.Y)
			local hit = castIgnoringSelf(ray.Origin, ray.Direction * 500)
			local plr = hit and playerFromPart(hit.Instance)
			if plr and plr ~= player and has(plr, "Knife") then
				murderer = plr
				hum.TargetPoint = hit.Position
			end
		end
		if not murderer then seenAt = nil; return end
		seenAt = seenAt or os.clock()
		if os.clock() - seenAt >= S.sheriffDelay then shoot() end
	end)

	-- full coin bag: murderer kills everyone, sheriff / hero goes for the murderer
	S.fullAttack, S.bagSize, S.bag, S.attacking = false, 40, 0, false
	local fullBody = module(pages.Others, "Attack when bag is full", "fullAttack")
	fullBody.Parent.Name = "MM2"
	slider(fullBody, "Coins in a full bag", "bagSize", 5, 60, 1)

	player.CharacterAdded:Connect(function() S.bag = 0 end) -- new round

	-- MM2 maps usually report the real bag with a "CoinCollected" event: use it when there is one
	S.realBag = false
	local remote = game:GetService("ReplicatedStorage"):FindFirstChild("CoinCollected", true)
	if remote and remote:IsA("RemoteEvent") then
		remote.OnClientEvent:Connect(function(...)
			local numbers = {}
			for _, value in ipairs({ ... }) do
				if type(value) == "number" then table.insert(numbers, value) end
			end
			if numbers[1] then
				S.realBag, S.bag = true, numbers[1]
				if numbers[2] and numbers[2] > 0 then
					S.bagSize = numbers[2]
					for _, f in ipairs(refreshers) do f() end
				end
			end
		end)
	end
	local startedMurder, roundSeen = false, false
	task.spawn(function()
		while gui.Parent do
			task.wait(0.3)
			local murderer
			for _, plr in ipairs(Players:GetPlayers()) do
				if has(plr, "Knife") then murderer = plr end
			end
			if murderer then roundSeen = true
			elseif roundSeen then roundSeen, S.bag = false, 0 end -- round ended

			local full = S.fullAttack and alive() and murderer and S.bag >= S.bagSize
			if full and murderer == player then
				S.attacking = true
				if not S.autoMurder then S.autoMurder, startedMurder = true, true end
			elseif full and has(player, "Gun") then
				S.attacking = true
				local c = murderer.Character
				local root = c and c:FindFirstChild("HumanoidRootPart")
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if root and h and h.Health > 0 and equip("Gun") then
					-- appear behind the murderer, then let the sheriff aim line up and fire
					local spot = root.CFrame * CFrame.new(0, 0, 9)
					hrp.CFrame = CFrame.lookAt(spot.Position, root.Position)
					hrp.AssemblyLinearVelocity = Vector3.zero
					S.snapUntil = os.clock() + 0.8
					task.wait(0.8)
				end
			else
				S.attacking = false
				if startedMurder then S.autoMurder, startedMurder = false, false end
			end
		end
	end)

	-- grab the dropped gun and come straight back
	local triedDrop, triedAt = nil, 0
	task.spawn(function()
		while gui.Parent do
			task.wait(0.2)
			if not (S.autoGun and alive()) or has(player, "Knife") or has(player, "Gun") then continue end
			local drop = workspace:FindFirstChild("GunDrop", true)
			if drop and drop:IsA("Model") then drop = drop:FindFirstChildWhichIsA("BasePart", true) end
			if not (drop and drop:IsA("BasePart")) then continue end
			if drop == triedDrop and os.clock() - triedAt < 2 then continue end
			triedDrop, triedAt = drop, os.clock()
			local back = hrp.CFrame
			while alive() and drop.Parent and not has(player, "Gun") and os.clock() - triedAt < 0.6 do
				hrp.CFrame = drop.CFrame
				RunService.Heartbeat:Wait()
			end
			if alive() then
				hrp.CFrame = back
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
		end
	end)
end

---------------------------------------------------------------- OTHERS: FLING + SUB TABS
do
	local target, flinging, pick = nil, false, nil

	local function showPick()
		pick.Text = "Target: " .. (target and target.DisplayName or "none") .. "  (click to change)"
	end

	S.flingPower = 10
	local function fling()
		if flinging then return end
		local c = target and target.Character
		local root = c and c:FindFirstChild("HumanoidRootPart")
		if not (root and char and hrp and hum and hum.Health > 0) then
			notify("Pick a player in the settings")
			return
		end
		flinging = true
		local back, me, began = hrp.CFrame, char, os.clock()
		local power = S.flingPower
		local heavy = {} -- a heavy body hits much harder
		for _, o in ipairs(char:GetDescendants()) do
			if o:IsA("BasePart") then
				heavy[o] = { o.CustomPhysicalProperties }
				o.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5)
			end
		end
		while gui.Parent and char == me and hum.Health > 0 and root.Parent and os.clock() - began < 4
			and root.AssemblyLinearVelocity.Magnitude < 1000 do
			-- spin very fast while moving through the target, leading it if it runs
			local wobble = Vector3.new(math.sin(os.clock() * 60), math.sin(os.clock() * 45),
				math.cos(os.clock() * 60)) * 1.2
			hrp.CFrame = CFrame.new(root.Position + root.AssemblyLinearVelocity * 0.05 + wobble)
				* CFrame.Angles(os.clock() * 50, os.clock() * 70, 0)
			hrp.AssemblyLinearVelocity = Vector3.new(1, 1.5, 1) * power * 5000
			hrp.AssemblyAngularVelocity = Vector3.one * power * 10000
			RunService.Heartbeat:Wait()
		end
		for part, data in pairs(heavy) do
			if part.Parent then part.CustomPhysicalProperties = data[1] end
		end
		-- stop spinning and return
		for _ = 1, 20 do
			if char ~= me or not hrp.Parent then break end
			hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
			hrp.CFrame = back
			RunService.Heartbeat:Wait()
		end
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		flinging = false
	end

	local body_ = module(pages.Others, "Fling player", "fling", function() task.spawn(fling) end)
	slider(body_, "Fling power", "flingPower", 1, 20, 1)
	pick = button(body_, "", function()
		local list = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then table.insert(list, plr) end
		end
		local i = table.find(list, target) or 0
		target = list[i % math.max(#list, 1) + 1]
		showPick()
	end)
	showPick()
	Players.PlayerRemoving:Connect(function(plr)
		if plr == target then target = nil; showPick() end
	end)

	-- mode 1: laser eyes, fling whoever you look at
	S.laser, S.laserLength = false, 150
	C.laser = rgb(255, 30, 30)
	local laserBody = module(pages.Others, "Laser eyes fling", "laser")
	slider(laserBody, "Laser length", "laserLength", 10, 750, 10)
	S.laserThickness, S.laserWalls = 0.12, false
	slider(laserBody, "Laser thickness", "laserThickness", 0.05, 1, 0.01)
	option(laserBody, "Laser stops at walls", "laserWalls")
	color(laserBody, "Laser color", "laser")

	local beams, lastZap = {}, 0
	RunService.RenderStepped:Connect(function()
		local on = S.laser and head and hrp and hum and hum.Health > 0
		if not on then
			for _, b in ipairs(beams) do b.Transparency = 1 end
			return
		end
		if #beams == 0 then
			for i = 1, 2 do
				beams[i] = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
					Material = Enum.Material.Neon }, fxFolder)
			end
		end
		local cam = workspace.CurrentCamera
		local ray = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
		-- start level with your head, so things between the camera and you don't cut the laser
		local origin = ray.Origin + ray.Direction * (math.max((head.Position - ray.Origin):Dot(ray.Direction), 0) + 1)
		local hit = castIgnoringSelf(origin, ray.Direction * S.laserLength)
		local finish = (S.laserWalls and hit) and hit.Position or origin + ray.Direction * S.laserLength
		for i, b in ipairs(beams) do
			local eye = (head.CFrame * CFrame.new(i == 1 and -0.2 or 0.2, 0.2, -0.6)).Position
			b.Color, b.Transparency = fx(C.laser), flinging and 1 or 0
			b.Size = Vector3.new(S.laserThickness, S.laserThickness, (finish - eye).Magnitude)
			b.CFrame = CFrame.lookAt((eye + finish) / 2, finish)
		end
		local plr = hit and playerFromPart(hit.Instance)
		if plr and plr ~= player and not isOpen and not flinging and os.clock() - lastZap > 4
			and (hit.Position - head.Position).Magnitude <= S.laserLength then
			lastZap, target = os.clock(), plr
			showPick()
			task.spawn(fling)
		end
	end)

	-- mode 2: FPV drone, explode on a player and fling them
	S.drone, S.droneSpeed = false, 70
	local droneBody = module(pages.Others, "FPV drone fling", "drone")
	slider(droneBody, "Drone speed", "droneSpeed", 20, 250, 5)

	local function flyDrone()
		local me, root = char, hrp
		local drone = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
			Size = Vector3.new(2, 0.4, 2), Color = rgb(30, 30, 35), Material = Enum.Material.Metal,
			CFrame = root.CFrame * CFrame.new(0, 4, -4) }, fxFolder)
		local props = {}
		for _, x in ipairs({ -1.2, 1.2 }) do
			for _, z in ipairs({ -1.2, 1.2 }) do
				local prop = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
					Size = Vector3.new(1.2, 0.1, 0.25), Color = rgb(0, 255, 200), Material = Enum.Material.Neon }, fxFolder)
				table.insert(props, { part = prop, offset = Vector3.new(x, 0.35, z) })
			end
		end
		local cam = workspace.CurrentCamera
		cam.CameraSubject = drone
		root.Anchored = true -- your body waits while you fly

		local victim
		while S.drone and char == me and hum.Health > 0 and not victim do
			local dt = RunService.Heartbeat:Wait()
			local look = cam.CFrame
			local direction = look.LookVector * ((held(Enum.KeyCode.W) and 1 or 0) - (held(Enum.KeyCode.S) and 1 or 0))
				+ look.RightVector * ((held(Enum.KeyCode.D) and 1 or 0) - (held(Enum.KeyCode.A) and 1 or 0))
				+ Vector3.yAxis * ((held(Enum.KeyCode.Space) and 1 or 0) - (held(Enum.KeyCode.LeftControl) and 1 or 0))
			local position = drone.Position
			if S.mobile then direction += hum.MoveDirection end
			if direction.Magnitude > 0 then position += direction.Unit * S.droneSpeed * dt end
			drone.CFrame = CFrame.new(position) * look.Rotation
			for _, p in ipairs(props) do
				p.part.CFrame = drone.CFrame * CFrame.new(p.offset) * CFrame.Angles(0, os.clock() * 40, 0)
			end
			for _, plr in ipairs(Players:GetPlayers()) do
				local c = plr ~= player and plr.Character
				local other = c and c:FindFirstChild("HumanoidRootPart")
				if other and (other.Position - position).Magnitude < 5 then victim = plr end
			end
		end

		if root.Parent then root.Anchored = false end
		if hum then cam.CameraSubject = hum end
		if victim then -- visual only explosion, it pushes nothing
			new("Explosion", { Position = drone.Position, BlastPressure = 0, BlastRadius = 6,
				DestroyJointRadiusPercent = 0, ExplosionType = Enum.ExplosionType.NoCraters }, fxFolder)
		end
		drone:Destroy()
		for _, p in ipairs(props) do p.part:Destroy() end
		if victim then
			target = victim
			showPick()
			fling()
		end
		S.drone = false
		for _, f in ipairs(refreshers) do f() end
	end

	local droneRunning = false
	task.spawn(function()
		while gui.Parent do
			task.wait(0.1)
			if S.drone and not droneRunning and not flinging and hrp and hum and hum.Health > 0 then
				droneRunning = true
				flyDrone()
				droneRunning = false
			end
		end
	end)

	-- image loader: shows a Roblox image in front of you (only you see it)
	S.imageSize = 16
	local picture
	local imageBody = module(pages.Others, "Image loader (Build A Boat)", "imageLoad", function()
		notify("Right-click to load an image")
	end)
	imageBody.Parent.Name = "BAB"
	local input = textbox(imageBody, "Image ID", "Roblox image / decal ID", "", function() end)
	slider(imageBody, "Picture size", "imageSize", 4, 80, 2)
	button(imageBody, "Load picture", function()
		local text = input.Text
		local id = string.match(text, "^%s*(%d+)%s*$") or string.match(text, "roblox%.com/%a+/(%d+)")
			or string.match(text, "rbxassetid://(%d+)")
		if not id then notify("Upload it to Roblox first, then paste the ID"); return end
		if not hrp then return end
		if picture then picture:Destroy() end
		local where = hrp.Position + hrp.CFrame.LookVector * (S.imageSize + 4) + Vector3.new(0, S.imageSize / 2 - 3, 0)
		picture = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
			Transparency = 1, Size = Vector3.new(S.imageSize, S.imageSize, 0.2),
			CFrame = CFrame.lookAt(where, Vector3.new(hrp.Position.X, where.Y, hrp.Position.Z)) }, fxFolder)
		local sg = new("SurfaceGui", { Face = Enum.NormalId.Front, LightInfluence = 0 }, picture)
		new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
			Image = "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420" }, sg)
	end)
	button(imageBody, "Remove picture", function()
		if picture then picture:Destroy(); picture = nil end
	end)

	;(function()
	-- shaders: screen effects and lighting, only on your screen
	S.shaders, S.shaderMode, S.shaderPower = false, "Realistic", 1
	S.shaderTime, S.shaderOwnTime, S.shaderBloom, S.shaderRays, S.shaderDof = 14, false, 1, 1, 0.2
	local sh = module(pages.Others, "Shaders", "shaders")
	sh.Parent.Name = "Shaders"

	-- time, brightness, exposure, contrast, saturation, tint, bloom, sun rays, ambient
	local MODES = {
		Realistic = { 14.5, 2.4, 0.05, 0.12, 0.08, rgb(255, 248, 238), 0.5, 0.1, rgb(120, 125, 140) },
		Sunset    = { 17.7, 2.2, 0.1, 0.18, 0.2, rgb(255, 214, 180), 0.8, 0.28, rgb(140, 95, 90) },
		Night     = { 0.5, 1.6, 0.15, 0.15, -0.05, rgb(185, 200, 255), 0.9, 0, rgb(65, 75, 120) },
		Vibrant   = { 13, 2.6, 0.08, 0.2, 0.45, rgb(255, 255, 255), 0.6, 0.12, rgb(130, 130, 140) },
		Cinematic = { 16, 2, -0.05, 0.3, -0.15, rgb(230, 235, 245), 0.45, 0.15, rgb(90, 95, 105) },
		Anime     = { 12, 3, 0.15, 0.08, 0.3, rgb(245, 240, 255), 1, 0.08, rgb(170, 160, 190) },
		Winter    = { 10, 2.5, 0.1, 0.1, -0.2, rgb(215, 232, 255), 0.7, 0.1, rgb(140, 155, 180) },
	}
	choice(sh, "Mode", "shaderMode", { "Realistic", "Sunset", "Night", "Vibrant", "Cinematic", "Anime", "Winter" })
	slider(sh, "Power", "shaderPower", 0, 2, 0.05)
	slider(sh, "Glow (bloom)", "shaderBloom", 0, 2, 0.05)
	slider(sh, "Sun rays", "shaderRays", 0, 3, 0.1)
	slider(sh, "Far blur", "shaderDof", 0, 1, 0.05)
	option(sh, "Use my own time", "shaderOwnTime")
	slider(sh, "My time", "shaderTime", 0, 24, 0.25)

	local effects, saved
	local PROPS = { "ClockTime", "Brightness", "ExposureCompensation", "OutdoorAmbient", "GlobalShadows",
		"EnvironmentDiffuseScale", "EnvironmentSpecularScale" }

	RunService.Heartbeat:Connect(function(dt)
		if not S.shaders then
			if effects then -- put the map's own lighting back
				for _, e in pairs(effects) do e:Destroy() end
				for name, value in pairs(saved) do Lighting[name] = value end
				effects, saved = nil, nil
			end
			return
		end
		if not effects then
			saved = {}
			for _, name in ipairs(PROPS) do saved[name] = Lighting[name] end
			effects = {
				cc = new("ColorCorrectionEffect", {}, Lighting),
				bloom = new("BloomEffect", { Size = 28 }, Lighting),
				rays = new("SunRaysEffect", { Spread = 0.8 }, Lighting),
				dof = new("DepthOfFieldEffect", { FocusDistance = 30, InFocusRadius = 45, NearIntensity = 0 }, Lighting),
			}
		end
		local v, p = MODES[S.shaderMode] or MODES.Realistic, S.shaderPower
		local a = math.min(dt * 5, 1) -- fade smoothly between modes
		local function blend(o, name, goal)
			o[name] = o[name] + (goal - o[name]) * a
		end
		local time = S.shaderOwnTime and S.shaderTime or v[1]
		clockTouched = false
		Lighting.ClockTime = time
		Lighting.GlobalShadows = true
		Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 1, 1
		blend(Lighting, "Brightness", saved.Brightness + (v[2] - saved.Brightness) * math.min(p, 1))
		blend(Lighting, "ExposureCompensation", v[3] * p)
		Lighting.OutdoorAmbient = Lighting.OutdoorAmbient:Lerp(v[9], a)
		blend(effects.cc, "Contrast", v[4] * p)
		blend(effects.cc, "Saturation", v[5] * p)
		effects.cc.TintColor = effects.cc.TintColor:Lerp(Color3.new(1, 1, 1):Lerp(v[6], math.min(p, 1)), a)
		blend(effects.bloom, "Intensity", v[7] * p * S.shaderBloom)
		effects.bloom.Threshold = 1.6
		blend(effects.rays, "Intensity", math.min(v[8] * p * S.shaderRays, 1))
		effects.dof.FarIntensity = S.shaderDof
	end)

	end)()

	;(function() -- one tap MM2 actions, handy as phone buttons
		local function holds(plr, name)
			local c, backpack = plr.Character, plr:FindFirstChildOfClass("Backpack")
			return (c and c:FindFirstChild(name) or backpack and backpack:FindFirstChild(name)) ~= nil
		end
		local function murderer()
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= player and holds(plr, "Knife") then return plr end
			end
		end
		local function equip(name)
			if not (char and hum and hum.Health > 0) then return nil end
			local backpack = player:FindFirstChildOfClass("Backpack")
			local tool = char:FindFirstChild(name) or backpack and backpack:FindFirstChild(name)
			if tool and tool.Parent ~= char then hum:EquipTool(tool) end
			return tool
		end
		local function useAt(tool, plr)
			local part = plr.Character and plr.Character:FindFirstChild("Head")
			if not (tool and part) then return end
			task.spawn(function()
				task.wait(0.15) -- let the tool finish equipping
				local cam = workspace.CurrentCamera
				cam.CFrame = CFrame.lookAt(cam.CFrame.Position, part.Position)
				task.wait()
				shoot()
			end)
		end
		local function add(title, id, run)
			module(pages.Others, title, id, run).Parent.Name = "MM2"
		end
		add("Shoot murderer", "shootMurder", function()
			local plr, gun = murderer(), equip("Gun")
			if not (plr and gun) then notify(gun and "No murderer found" or "You have no gun"); return end
			S.snapUntil = os.clock() + 1.2 -- the sheriff aim lines up and fires
		end)
		add("Throw knife", "throwKnife", function()
			local knife, best, distance = equip("Knife"), nil, math.huge
			if not (knife and hrp) then notify("You have no knife"); return end
			for _, plr in ipairs(Players:GetPlayers()) do
				local root = plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
				local h = root and plr.Character:FindFirstChildOfClass("Humanoid")
				if h and h.Health > 0 and (root.Position - hrp.Position).Magnitude < distance then
					best, distance = plr, (root.Position - hrp.Position).Magnitude
				end
			end
			if best then useAt(knife, best) end
		end)
		add("Fling murderer", "flingMurder", function()
			local plr = murderer()
			if not plr then notify("No murderer found"); return end
			target = plr
			showPick()
			task.spawn(fling)
		end)
	end)()

	-- small tabs at the top of Others
	local bar_ = row(pages.Others)
	bar_.LayoutOrder = 0
	local tabs = {}
	local function show(name)
		for _, card in ipairs(pages.Others:GetChildren()) do
			if card:IsA("Frame") and card ~= bar_ then
				local group = card.Name == "MM2" and "MM2" or card.Name == "BAB" and "Build A Boat"
					or card.Name == "Shaders" and "Shaders" or "General"
				card.Visible = group == name
			end
		end
		for n, b in pairs(tabs) do b.BackgroundTransparency = n == name and 0.45 or 0.9 end
	end
	for i, name in ipairs({ "General", "MM2", "Build A Boat", "Shaders" }) do
		local b = new("TextButton", { Position = UDim2.new((i - 1) / 4, 3, 0, 3), Size = UDim2.new(1 / 4, -6, 1, -6),
			Text = name, Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0 }, bar_)
		corner(b, 7)
		paint(b, "BackgroundColor3", "accent")
		paint(b, "TextColor3", "text")
		b.Activated:Connect(function() show(name) end)
		tabs[name] = b
	end
	show("General")
end

---------------------------------------------------------------- UNLOAD
do
	local startClock = Lighting.ClockTime
	local startCamera = { player.CameraMode, player.CameraMinZoomDistance, player.CameraMaxZoomDistance }
	local unloading = false

	button(themesTab, "Unload br0kennn hub", function()
		if unloading then return end
		unloading = true
		setOpen(false)
		-- switch everything off and give the loops a moment to undo their changes
		for id in pairs(moduleNames) do
			if S[id] == true then S[id] = false end
		end
		S.stretch, S.view, clockTouched = false, "3rd", false
		task.wait(0.5)

		for _, name in ipairs({ "VisualsRestore", "VisualsCamera", "BrokennnAim", "BrokennnEsp",
			"BrokennnTargetEsp", "BrokennnBody", "BrokennnCursor", "BrokennnSheriff" }) do
			RunService:UnbindFromRenderStep(name)
		end
		applySpeed(); clearMover(); updateWorld(); updateBody(); updateHat(); updateTrail(); setJoint(0)
		if hum then hum.AutoRotate = true end
		player.CameraMode = startCamera[1]
		player.CameraMaxZoomDistance = startCamera[3]
		player.CameraMinZoomDistance = startCamera[2]
		Lighting.ClockTime = startClock
		UserInputService.MouseIconEnabled = true
		music:Destroy(); blur:Destroy(); fxFolder:Destroy(); espGui:Destroy(); gui:Destroy()
		local cursorGui = player.PlayerGui:FindFirstChild("br0kennnCursor")
		if cursorGui then cursorGui:Destroy() end
		script.Enabled = false -- this disconnects every event of the script
	end)
end

---------------------------------------------------------------- PHONE SUPPORT
;(function()
	-- on by itself for touch devices; tap the Dynamic Island 3 times to switch it
	S.mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	S.touchUp, S.touchDown = false, false

	local function circle(text, position, size)
		local b = new("TextButton", { Text = text, Font = Enum.Font.GothamBlack, TextSize = 22, Visible = false,
			AnchorPoint = Vector2.new(0.5, 0.5), Position = position, Size = UDim2.fromOffset(size, size),
			BorderSizePixel = 0, BackgroundTransparency = 0.3, ZIndex = 40 }, gui)
		corner(b, size / 2)
		paint(b, "BackgroundColor3", "bg")
		paint(b, "TextColor3", "text")
		paint(new("UIStroke", { Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b), "Color", "accent")
		return b
	end
	local menu = circle("≡", UDim2.new(0, 40, 0.35, 0), 50)
	local up = circle("▲", UDim2.new(1, -50, 0.4, 0), 56)
	local down = circle("▼", UDim2.new(1, -50, 0.4, 64), 56)
	menu.Activated:Connect(function() setOpen(not isOpen) end)

	for button_, key in pairs({ [up] = "touchUp", [down] = "touchDown" }) do
		button_.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
				S[key] = true
				i.Changed:Connect(function()
					if i.UserInputState == Enum.UserInputState.End then S[key] = false end
				end)
			end
		end)
	end

	local function updateMode()
		for id in pairs(bindLabels) do showBind(id) end
		for _, o in ipairs(pageHolder:GetDescendants()) do
			if o.Name == "Gear" then o.Visible = S.mobile end
		end
	end

	local tap = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5 }, island)
	local taps, lastTap = 0, 0
	tap.Activated:Connect(function()
		taps = os.clock() - lastTap < 0.6 and taps + 1 or 1
		lastTap = os.clock()
		if taps >= 3 then
			taps = 0
			S.mobile = not S.mobile
			S.touchUp, S.touchDown = false, false
			updateMode()
			setOpen(S.mobile)
			notify("Phone mode " .. (S.mobile and "ON" or "OFF"))
		end
	end)

	RunService.Heartbeat:Connect(function()
		menu.Visible = S.mobile
		local flyKeys = S.mobile and not isOpen and (S.fly or S.float or S.drone or S.bhop) == true
		up.Visible, down.Visible = flyKeys, flyKeys
		if not flyKeys then S.touchUp, S.touchDown = false, false end
	end)
	updateMode()
end)()

---------------------------------------------------------------- FAKE EMOTES (only you see them)
;(function()
	S.emote, S.emoteName, S.emoteSpeed = false, "Zen", 1
	local m6 = module(body, "Fake emotes", "emote")
	choice(m6, "Emote", "emoteName", { "Zen", "Sit", "Dab", "Floss", "Zombie", "Wave", "Spin dance", "Ninja rest" })
	slider(m6, "Emote speed", "emoteSpeed", 0.3, 3, 0.1)
	S.emoteAlways = false
	option(m6, "Keep on while walking / auto farm", "emoteAlways")

	local angle, ang = math.rad, CFrame.Angles
	local function rot(x, y, z) return ang(angle(x or 0), angle(y or 0), angle(z or 0)) end

	-- poses: joint -> rotation (x: swing forward, z: swing sideways), "Lift" moves the whole body
	local EMOTES = {
		Zen = function(t)
			return { Lift = 2 + math.sin(t * 2) * 0.3, RightHip = rot(80, -35), LeftHip = rot(80, 35),
				RightKnee = rot(-100), LeftKnee = rot(-100), RightShoulder = rot(25, 0, 25),
				LeftShoulder = rot(25, 0, -25), RightElbow = rot(50), LeftElbow = rot(50) }
		end,
		Sit = function()
			return { Lift = -1.6, RightHip = rot(90, 0, 8), LeftHip = rot(90, 0, -8),
				RightShoulder = rot(-30, 0, 12), LeftShoulder = rot(-30, 0, -12) }
		end,
		Dab = function()
			return { RightShoulder = rot(0, 0, 125), LeftShoulder = rot(110, 0, 70), LeftElbow = rot(70),
				Neck = rot(-30, 25), Waist = rot(0, 15) }
		end,
		Floss = function(t)
			local swing, front = math.sin(t * 7), math.cos(t * 3.5) > 0 and 25 or -25
			return { RightShoulder = rot(front, 0, swing * 45), LeftShoulder = rot(front, 0, swing * 45),
				Root = rot(0, 0, swing * 8), Waist = rot(0, 0, swing * 6) }
		end,
		Zombie = function(t)
			return { RightShoulder = rot(90 + math.sin(t * 3) * 8), LeftShoulder = rot(90 - math.sin(t * 3) * 8),
				Neck = rot(-10, 0, math.sin(t * 2) * 15), Waist = rot(-10) }
		end,
		Wave = function(t)
			return { RightShoulder = rot(0, 0, 150 + math.sin(t * 8) * 25), Neck = rot(0, 0, -10) }
		end,
		["Ninja rest"] = function(t) -- upside down freeze on your head, legs spread
			local sway = math.sin(t * 2) * 3
			return { Lift = -0.2 + math.sin(t * 2) * 0.08, Root = rot(0, 0, -155 + sway),
				LeftShoulder = rot(0, 0, -115), RightShoulder = rot(0, 0, 112),
				LeftHip = rot(0, 0, -33 - sway), RightHip = rot(0, 0, 33 + sway) }
		end,
		["Spin dance"] = function(t)
			return { Root = rot(0, t * 260), RightShoulder = rot(0, 0, 100 + math.sin(t * 8) * 30),
				LeftShoulder = rot(0, 0, -100 + math.sin(t * 8) * 30), RightHip = rot(math.sin(t * 8) * 30),
				LeftHip = rot(-math.sin(t * 8) * 30) }
		end,
	}
	-- R6 rigs use different joint names
	local R6 = { RootJoint = "Root", ["Right Shoulder"] = "RightShoulder", ["Left Shoulder"] = "LeftShoulder",
		["Right Hip"] = "RightHip", ["Left Hip"] = "LeftHip" }

	local clock = 0
	RunService.PreSimulation:Connect(function(dt)
		if not (S.emote and char and hum and hum.Health > 0) then clock = 0; return end
		if not S.emoteAlways and (hum.MoveDirection.Magnitude > 0 or hum.FloorMaterial == Enum.Material.Air) then
			S.emote = false -- moving or jumping stops the emote
			for _, f in ipairs(refreshers) do f() end
			return
		end
		clock += dt * S.emoteSpeed
		local pose = (EMOTES[S.emoteName] or EMOTES.Zen)(clock)
		for _, joint in ipairs(char:GetDescendants()) do
			local motor = joint:IsA("Motor6D")
			if motor or joint:IsA("AnimationConstraint") then
				local name = R6[joint.Name] or joint.Name
				local turn = pose[name]
				local base = motor and joint.C0 or joint.Attachment0 and joint.Attachment0.CFrame
				if base and (turn or name == "Root") then
					local r = base.Rotation
					local lift = name == "Root" and pose.Lift or 0
					joint.Transform = r:Inverse() * CFrame.new(0, lift, 0) * (turn or CFrame.identity) * r
				end
			end
		end
	end)
end)()

---------------------------------------------------------------- PHONE BUTTONS
;(function()
	S.pinSize, S.pinFade, S.pinLock = 1, 0.35, false
	S.pins = {} -- no buttons until you add them with +
	local made = {} -- id -> button

	local function build(id)
		local b = new("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Font = Enum.Font.GothamBold,
			TextWrapped = true, BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 35,
			BackgroundColor3 = rgb(15, 15, 25), TextColor3 = Color3.new(1, 1, 1) }, gui)
		corner(b, 12)
		new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, b)
		local stroke = new("UIStroke", { Thickness = 1.5, Transparency = 0.2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)

		b.InputBegan:Connect(function(i)
			if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
			local start, moved = i.Position, false
			local from = S.pins[id]
			local fromX, fromY = from[1], from[2]
			local move, finish
			move = UserInputService.InputChanged:Connect(function(m)
				if m ~= i and m.UserInputType ~= Enum.UserInputType.MouseMovement then return end
				local delta = m.Position - start
				if delta.Magnitude > 10 then moved = true end
				if moved and not S.pinLock and S.pins[id] then
					local view = workspace.CurrentCamera.ViewportSize
					S.pins[id] = { math.clamp(fromX + delta.X / view.X, 0.03, 0.97),
						math.clamp(fromY + delta.Y / view.Y, 0.05, 0.95) }
				end
			end)
			finish = i.Changed:Connect(function()
				if i.UserInputState ~= Enum.UserInputState.End then return end
				move:Disconnect()
				finish:Disconnect()
				if not moved and actions[id] then actions[id]() end
			end)
		end)
		made[id] = { button = b, stroke = stroke }
		return made[id]
	end

	onChange.pin = function(id)
		if not id then return end
		if S.pins[id] then
			S.pins[id] = nil
		else
			S.pins[id] = { 0.5, 0.3 }
			notify("Button added - drag it where you want")
		end
		showBind(id)
	end

	local opened = module(screen, "Phone buttons", "pinMenu", function() notify("Tap the gear to customize") end)
	slider(opened, "Button size", "pinSize", 0.5, 2, 0.05)
	slider(opened, "See-through", "pinFade", 0, 0.9, 0.05)
	option(opened, "Lock positions", "pinLock")
	button(opened, "Remove all buttons", function()
		S.pins = {}
		for id in pairs(bindLabels) do showBind(id) end
	end)

	RunService.Heartbeat:Connect(function()
		for id, data in pairs(made) do
			if not S.pins[id] then data.button:Destroy(); made[id] = nil end
		end
		for id, position in pairs(S.pins) do
			if actions[id] then
				local data = made[id] or build(id)
				local b = data.button
				local t = currentTheme()
				local on = S[id] == true
				b.Visible = S.mobile
				b.Position = UDim2.fromScale(position[1], position[2])
				b.Size = UDim2.fromOffset(128 * S.pinSize, 50 * S.pinSize)
				b.TextSize = math.clamp(13 * S.pinSize, 9, 22)
				b.BackgroundColor3 = on and t.accent or t.bg
				b.TextColor3 = t.text
				b.BackgroundTransparency = S.pinFade
				data.stroke.Color = S.rainbow and rainbow() or t.accent
				local title = moduleNames[id]
				b.Text = type(S[id]) == "boolean" and (title .. ": " .. (S[id] and "ON" or "OFF")) or title
			end
		end
	end)
end)()

---------------------------------------------------------------- ENABLED LIST
do -- keeps these locals out of the main chunk
	local TextService = game:GetService("TextService")
	S.enabledList = true
	module(screen, "Enabled list", "enabledList")

	local holder = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(260, 600), ZIndex = 0 }, gui)
	new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center }, holder)

	local entries = {} -- module id -> row

	local function addEntry(id)
		local row = new("Frame", { BackgroundTransparency = 1 }, holder)
		local chip = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 280, 0, 0),
			Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, row)
		corner(chip, 7)
		local stripe = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0),
			Size = UDim2.new(0, 3, 1, -10), BorderSizePixel = 0 }, chip)
		corner(stripe, 2)
		local text = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 0),
			Size = UDim2.new(1, -22, 1, 0), Font = Enum.Font.GothamBold, TextSize = 14, RichText = false,
			TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 0.7 }, chip)
		tween(chip, 0.35, { Position = UDim2.fromScale(1, 0) })
		return { row = row, chip = chip, stripe = stripe, text = text }
	end

	local function removeEntry(id)
		local e = entries[id]
		entries[id] = nil
		tween(e.chip, 0.25, { Position = UDim2.new(1, 280, 0, 0) })
		task.delay(0.25, function() e.row:Destroy() end)
	end

	RunService.RenderStepped:Connect(function()
		holder.Visible = S.enabledList
		local t = currentTheme()
		local active = {}
		for id, title in pairs(moduleNames) do
			if id ~= "enabledList" and S[id] == true then
				local key = binds[id]
				local shownText = key and (title .. "  [" .. key.Name .. "]") or title
				local width = TextService:GetTextSize(shownText, 14, Enum.Font.GothamBold, Vector2.new(1000, 100)).X
				table.insert(active, { id = id, text = shownText, width = width })
			elseif entries[id] then
				removeEntry(id)
			end
		end
		-- longest name on top
		table.sort(active, function(a, b)
			if a.width == b.width then return a.text < b.text end
			return a.width > b.width
		end)
		for i, item in ipairs(active) do
			local e = entries[item.id] or addEntry(item.id)
			entries[item.id] = e
			local accent = S.rainbow and rainbow(i * 0.06) or t.accent:Lerp(t.accent2, (i - 1) / math.max(#active - 1, 1))
			e.row.LayoutOrder = i
			e.row.Size = UDim2.fromOffset(item.width + 24, 24)
			e.chip.BackgroundColor3 = t.bg
			e.chip.BackgroundTransparency = math.max(t.alpha * 0.6, 0.2)
			e.stripe.BackgroundColor3 = accent
			e.text.TextColor3 = accent
			e.text.Text = item.text
		end
	end)
end

---------------------------------------------------------------- MAIN LOOP
local fps, frames, lastStat, lastPulse = 60, 0, os.clock(), 0

RunService.RenderStepped:Connect(function(dt)
	frames += 1
	local now = os.clock()
	if now - lastStat >= 0.5 then
		fps = math.floor(frames / (now - lastStat) + 0.5)
		frames, lastStat = 0, now
		local clock = S.realClock and os.date("%H:%M") or string.sub(Lighting.TimeOfDay, 1, 5)
		islandText.Text = string.format("%s  •  %s  •  %d FPS  •  %d ms",
			S.gameName, clock, fps, math.floor(player:GetNetworkPing() * 1000))
	end

	if S.spin then
		spinAngle = (spinAngle + dt * S.spinSpeed) % (math.pi * 2)
		setJoint(spinAngle)
	end
	if S.pulse and now - lastPulse > 1.1 then
		lastPulse = now
		ring(fx(C.pulse), 11, 1)
	end
	if hat then
		hat.Color3 = fx(C.hat)
		hat.Transparency = S.pulse and 0.3 + math.sin(now * 4) * 0.15 or 0.25
	end
	if trail then trail.Color = ColorSequence.new(fx(C.trail)) end
	if S.rainbow then
		for part in pairs(originalParts) do part.Color = rainbow() end
	end
	islandStroke.Transparency = S.pulse and 0.35 + math.sin(now * 4) * 0.35 or 0.25
	if clockTouched then Lighting.ClockTime = S.clockTime end

	updateStars()
	updateHighlights()
end)

selectTab("Combat")
applyTheme()
setOpen(true) -- show the menu as soon as it loads
notify("Right Shift to close / open")
print("br0kennn hub loaded")
