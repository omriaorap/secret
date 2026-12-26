--!nonstrict
--[[
	HEXIUM UI  -  Clean Main Loader (No Legacy Code)
	Base: HexiumUI.client (2).luau
	- Home tab includes Hexium UI credits + Discord invite (https://discord.gg/b7nkDnhGye)
	- Settings tab preserved and bound to ui.Visuals
	- GitHub modules are lazy-loaded only when requested
]]

--==============================================================================
-- CONFIG  -  edit me
--==============================================================================
local Config = {
	MenuName = "Hexium Hub",
	ToggleKey = Enum.KeyCode.RightShift,

	-- size in pixels (shrinks automatically on small screens)
	Width = 720,
	Height = 460,
	SidebarWidth = 170,
	CornerRadius = 12,

	-- intro
	Intro = true,
	IntroText = "Powered by Hexium",

	-- card at the bottom of the sidebar
	ShowStatus = true,
	StatusTitle = "Ready",
	StatusText = "v1.0",

	-- background dots
	Particles = true,
	ParticleCount = 40,

	Font = "rbxassetid://12187365364", -- Inter
	Preset = "Greyscale",

	-- Credits & links
	DiscordInvite = "https://discord.gg/b7nkDnhGye",
	GitHubBase = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/",
}

local rgb = Color3.fromRGB

local Presets = {
	Greyscale = {
		Accent = rgb(238, 238, 240),
		OnAccent = rgb(14, 14, 14),
		Background = rgb(12, 12, 13),
		Sidebar = rgb(14, 14, 14),
		Panel = rgb(22, 22, 24),
		Popup = rgb(24, 24, 27),
		Text = rgb(240, 240, 242),
		Muted = rgb(138, 138, 145),
		Dim = rgb(100, 100, 106),
		Tint = rgb(255, 255, 255),
		Danger = rgb(255, 110, 110),
	},
	Midnight = {
		Accent = rgb(110, 140, 255),
		OnAccent = rgb(255, 255, 255),
		Background = rgb(10, 12, 22),
		Sidebar = rgb(13, 15, 28),
		Panel = rgb(19, 23, 40),
		Popup = rgb(23, 27, 48),
	},
	Custom = {},
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")

--==============================================================================
-- THEME + HELPERS
--==============================================================================
local Theme = table.clone(Presets.Greyscale)
for name, color in Presets[Config.Preset] or {} do
	Theme[name] = color
end
Theme.Soft = Theme.Text:Lerp(Theme.Muted, 0.45)
Theme.Track = Theme.Background:Lerp(Theme.Text, 0.16)

local INTER = Config.Font
local Fonts = {
	Regular = Font.new(INTER, Enum.FontWeight.Regular),
	Medium = Font.new(INTER, Enum.FontWeight.Medium),
	SemiBold = Font.new(INTER, Enum.FontWeight.SemiBold),
	Light = Font.new(INTER, Enum.FontWeight.Light),
}

local function create(class, props, children)
	local inst = Instance.new(class)
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
		inst.BackgroundTransparency = 1
	end
	if inst:IsA("GuiButton") then
		inst.AutoButtonColor = false
	end
	if inst:IsA("TextButton") then
		inst.Text = ""
	end
	local parent = props and props.Parent
	for key, value in props or {} do
		if key ~= "Parent" then inst[key] = value end
	end
	for _, child in children or {} do child.Parent = inst end
	inst.Parent = parent
	return inst
end

local function corner(parent, radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius or 10), Parent = parent })
end

local function stroke(parent, alpha, color, thickness)
	return create("UIStroke", {
		Color = color or Theme.Tint, Transparency = 1 - alpha / 255, Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent,
	})
end

local function fill(parent, alpha, color)
	parent.BackgroundColor3 = color or Theme.Tint
	parent.BackgroundTransparency = 1 - alpha / 255
end

local function padding(parent, x, y)
	return create("UIPadding", {
		PaddingLeft = UDim.new(0, x), PaddingRight = UDim.new(0, x),
		PaddingTop = UDim.new(0, y or x), PaddingBottom = UDim.new(0, y or x), Parent = parent,
	})
end

local function list(parent, gap, horizontal)
	return create("UIListLayout", {
		Padding = UDim.new(0, gap or 0), SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		Parent = parent,
	})
end

local function label(parent, text, size, color, font, props)
	local inst = create("TextLabel", {
		Text = text, TextSize = size or 15, TextColor3 = color or Theme.Text, FontFace = font or Fonts.Regular,
		TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, (size or 15) + 5), Parent = parent,
	})
	for key, value in props or {} do inst[key] = value end
	return inst
end

local function frame(parent, size, props)
	local inst = create("Frame", { Size = size, Parent = parent })
	for key, value in props or {} do inst[key] = value end
	return inst
end

local function tween(inst, time, props, style, direction)
	local t = TweenService:Create(inst,
		TweenInfo.new(time, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function hover(button, onChange)
	button.MouseEnter:Connect(function() onChange(true) end)
	button.MouseLeave:Connect(function() onChange(false) end)
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function line(parent, thickness, color)
	return create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 0,
		BackgroundColor3 = color or Theme.Tint, Size = UDim2.fromOffset(0, thickness or 1), Parent = parent,
	})
end

local function placeLine(f, a, b)
	local d = b - a
	f.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
	f.Size = UDim2.fromOffset(d.Magnitude, f.Size.Y.Offset)
	f.Rotation = math.deg(math.atan2(d.Y, d.X))
end

local function dot(parent, diameter, color)
	local f = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(diameter, diameter),
		BackgroundTransparency = 0, BackgroundColor3 = color or Theme.Tint, Parent = parent,
	})
	create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
	return f
end

local function copyClipboard(text)
	local fn = (typeof(setclipboard) == "function" and setclipboard)
		or (typeof(toclipboard) == "function" and toclipboard)
	if fn then
		return pcall(fn, text)
	end
	return false
end

--==============================================================================
-- CALLBACKS
--==============================================================================
local reported = {}
local function safeCall(context, fn, ...)
	if not fn then return end
	local ok, err = xpcall(fn, debug.traceback, ...)
	if ok then return end
	warn(`[{Config.MenuName}] "{context.name}" failed:\n{err}`)
	if not reported[context.name] then
		reported[context.name] = true
		context.ui:Notify(`{context.name} failed (see console)`)
	end
end

--==============================================================================
-- ON-DEMAND GITHUB MODULE LOADER (zero network calls until used)
--==============================================================================
local RemoteLoader = {
	modules = {},
	cache = {},
}

function RemoteLoader:Register(name, relativePath)
	self.modules[name] = relativePath
end

local function fetchRaw(url)
	if typeof(game.HttpGet) == "function" then
		local ok, body = pcall(game.HttpGet, game, url)
		if ok and type(body) == "string" and #body > 0 then
			return true, body
		end
	end
	local req = (typeof(request) == "function" and request)
		or (typeof(syn) == "table" and typeof(syn.request) == "function" and syn.request)
	if req then
		local ok, res = pcall(req, { Url = url, Method = "GET" })
		if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
			return true, res.Body
		end
	end
	return false, "HTTP unavailable"
end

function RemoteLoader:Load(name, ui)
	if self.cache[name] ~= nil then
		return self.cache[name]
	end
	local path = self.modules[name]
	if not path then
		if ui then ui:Notify("Unregistered module: " .. tostring(name)) end
		return nil
	end
	local loader = (typeof(loadstring) == "function" and loadstring) or nil
	if not loader then
		if ui then ui:Notify("loadstring unavailable") end
		return nil
	end
	local ok, src = fetchRaw(Config.GitHubBase .. path)
	if not ok then
		if ui then ui:Notify("Failed to fetch " .. name) end
		return nil
	end
	local chunk, compileErr = loader(src, "@" .. path)
	if not chunk then
		warn("[RemoteLoader] compile error (" .. name .. "): " .. tostring(compileErr))
		return nil
	end
	local okRun, mod = pcall(chunk)
	if not okRun then
		warn("[RemoteLoader] runtime error (" .. name .. "): " .. tostring(mod))
		return nil
	end
	self.cache[name] = mod or true
	if ui then ui:Notify("Loaded " .. name) end
	return self.cache[name]
end

--==============================================================================
-- LOGO
--==============================================================================
local Logo = {}
do
	local PIECES = {
		{ {222,178},{268,176},{322,216},{385,127},{442,115},{350,238},{354,268},{280,270},{296,240} },
		{ {208,357},{232,310},{296,297},{268,340} },
		{ {343,290},{385,283},{423,322},{398,333} },
	}
	local CX, CY, H, ASPECT = 325, 236, 242, 234 / 242

	function Logo.mark(parent, size, color)
		local s = size / H
		local width = size * ASPECT
		local root = frame(parent, UDim2.fromOffset(width, size))
		local pieces = {}
		for index, raw in PIECES do
			local points, minY, maxY, sx, sy = {}, math.huge, -math.huge, 0, 0
			for _, p in raw do
				local v = Vector2.new((p[1] - CX) * s + width / 2, (p[2] - CY) * s + size / 2)
				table.insert(points, v)
				minY, maxY = math.min(minY, v.Y), math.max(maxY, v.Y)
				sx += v.X
				sy += v.Y
			end
			local piece = frame(root, UDim2.fromScale(1, 1))
			for y = math.floor(minY), math.ceil(maxY) do
				local scan, hits = y + 0.5, {}
				for i = 1, #points do
					local a, b = points[i], points[i % #points + 1]
					if (a.Y <= scan) ~= (b.Y <= scan) then
						table.insert(hits, a.X + (scan - a.Y) / (b.Y - a.Y) * (b.X - a.X))
					end
				end
				table.sort(hits)
				for i = 1, #hits - 1, 2 do
					frame(piece, UDim2.fromOffset(math.max(1, hits[i + 1] - hits[i]), 1), {
						Position = UDim2.fromOffset(hits[i], y), BackgroundTransparency = 0,
						BackgroundColor3 = color or Theme.Tint,
					})
				end
			end
			pieces[index] = {
				frame = piece,
				dir = (Vector2.new(sx, sy) / #points - Vector2.new(width / 2, size / 2)).Unit,
			}
		end
		return root, pieces
	end
end

--==============================================================================
-- ICONS
--==============================================================================
local function drawIcon(parent, name)
	local root = frame(parent, UDim2.fromOffset(18, 18))
	local fills, strokes = {}, {}
	local function L(x1, y1, x2, y2, th)
		local f = line(root, th or 1.5)
		placeLine(f, Vector2.new(x1, y1), Vector2.new(x2, y2))
		table.insert(fills, f)
	end
	local function D(x, y, d)
		local f = dot(root, d)
		f.Position = UDim2.fromOffset(x, y)
		table.insert(fills, f)
	end
	local function R(x, y, w, h, r)
		local f = frame(root, UDim2.fromOffset(w, h), { Position = UDim2.fromOffset(x, y) })
		corner(f, r or 2)
		table.insert(strokes, stroke(f, 255, Theme.Tint, 1.4))
	end
	local function poly(pts)
		for i = 1, #pts, 2 do
			local j = (i + 1) % #pts + 1
			L(pts[i], pts[i + 1], pts[j], pts[j + 1], 1.3)
		end
	end

	if name == "Home" then
		L(2, 8, 9, 1); L(9, 1, 16, 8); R(4, 7, 10, 9)
	elseif name == "Grid" then
		R(2, 2, 5, 5); R(11, 2, 5, 5); R(2, 11, 5, 5); R(11, 11, 5, 5)
	elseif name == "Notes" then
		R(3, 1, 12, 16); L(6, 6, 12, 6); L(6, 9, 12, 9); L(6, 12, 12, 12)
	elseif name == "Gear" then
		R(5, 5, 8, 8, 8)
		for i = 0, 7 do
			local c, s = math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)
			L(9 + c * 6, 9 + s * 6, 9 + c * 8.5, 9 + s * 8.5, 2)
		end
	elseif name == "Sliders" then
		L(1, 4, 17, 4); D(6, 4, 5); L(1, 9, 17, 9); D(12, 9, 5); L(1, 14, 17, 14); D(8, 14, 5)
	elseif name == "Bolt" then
		poly({ 11,1, 4,10, 9,10, 7,17, 14,8, 9,8 })
	elseif name == "Star" then
		poly({ 9,1, 11,7, 17,7, 12,11, 14,16, 9,13, 4,16, 6,11, 1,7, 7,7 })
	elseif name == "User" then
		R(6, 2, 6, 6, 6); R(3, 11, 12, 6, 6)
	else
		R(2, 2, 14, 14, 14)
	end

	return function(color)
		for _, f in fills do f.BackgroundColor3 = color end
		for _, s in strokes do s.Color = color end
	end
end

--==============================================================================
-- WIDGET BASE
--==============================================================================
local Widget = {}
Widget.__index = Widget

function Widget:Get()
	if self.bound then return self.bound[self.key] end
	return self.value
end

function Widget:Set(value, silent)
	if self.bound then self.bound[self.key] = value else self.value = value end
	self.shown = value
	if self.render then self.render(value) end
	if not silent then
		for _, fn in self.listeners do
			safeCall({ ui = self.ui, name = self.name }, fn, value)
		end
	end
	return self
end

function Widget:OnChange(fn) table.insert(self.listeners, fn); return self end

function Widget:Bind(tbl, key)
	self.bound, self.key = tbl, key
	self.shown = tbl[key]
	if self.render then self.render(self.shown) end
	return self
end

function Widget:Tooltip(text) self.tooltip = text; return self end

function Widget:Description(text)
	label(self.body, text, 13, Theme.Dim, Fonts.Regular, {
		LayoutOrder = 2, TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y,
	})
	return self
end

function Widget:EnabledIf(fn) self.enabledIf = fn; return self end
function Widget:VisibleIf(fn) self.visibleIf = fn; return self end

--==============================================================================
-- SECTION
--==============================================================================
local Section = {}
Section.__index = Section

function Section:_widget(name, height, initial)
	local ui = self.ui
	self.order += 1
	local holder = frame(self.card, UDim2.fromScale(1, 0), {
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self.order,
	})
	local body = frame(holder, UDim2.fromScale(1, 0), { AutomaticSize = Enum.AutomaticSize.Y })
	list(body, 4)
	local row = frame(body, UDim2.new(1, 0, 0, height), { LayoutOrder = 1 })

	local w = setmetatable({
		ui = ui, name = name, value = initial, shown = initial,
		holder = holder, body = body, listeners = {},
	}, Widget)

	self.column.weight += height + 10
	table.insert(ui.widgets, w)

	holder.MouseEnter:Connect(function()
		local token = {}
		ui.tipToken = token
		task.delay(0.4, function()
			if ui.tipToken == token and w.tooltip then ui:_showTip(w.tooltip) end
		end)
	end)
	holder.MouseLeave:Connect(function()
		ui.tipToken = nil
		ui.tip.Visible = false
	end)
	return w, row
end

local function styledButton(parent, text, variant)
	local styles = {
		Primary   = { bg = Theme.Accent, rest = 0, over = 0, text = Theme.OnAccent, line = 0 },
		Secondary = { bg = Theme.Tint, rest = 8, over = 22, text = Theme.Text, line = 30 },
		Ghost     = { bg = Theme.Tint, rest = 0, over = 14, text = Theme.Soft, line = 0 },
		Danger    = { bg = Theme.Danger, rest = 16, over = 40, text = Theme.Danger:Lerp(Theme.Text, 0.4), line = 70 },
	}
	local s = styles[variant or "Secondary"] or styles.Secondary
	local button = create("TextButton", {
		Text = text, FontFace = Fonts.Medium, TextSize = 15, TextColor3 = s.text,
		Size = UDim2.fromScale(1, 1), ClipsDescendants = true, Parent = parent,
	})
	corner(button, 10)
	fill(button, variant == "Primary" and 255 or s.rest, s.bg)
	if s.line > 0 then stroke(button, s.line, variant == "Danger" and Theme.Danger or Theme.Tint) end
	local scale = create("UIScale", { Parent = button })
	hover(button, function(on)
		tween(button, 0.15, {
			BackgroundTransparency = variant == "Primary" and 0 or 1 - (on and s.over or s.rest) / 255,
			BackgroundColor3 = variant == "Primary" and (on and s.bg:Lerp(Color3.new(1, 1, 1), 0.2) or s.bg) or s.bg,
		})
		if not on then tween(scale, 0.1, { Scale = 1 }) end
	end)
	button.InputBegan:Connect(function(i) if isPress(i) then tween(scale, 0.08, { Scale = 0.97 }) end end)
	button.InputEnded:Connect(function(i) if isPress(i) then tween(scale, 0.12, { Scale = 1 }) end end)
	return button
end

function Section:Button(text, fn, variant)
	local w, row = self:_widget(text, 40)
	styledButton(row, text, variant).Activated:Connect(function()
		safeCall({ ui = self.ui, name = text }, fn)
	end)
	return w
end

function Section:ButtonRow()
	local w, row = self:_widget("ButtonRow", 40)
	local cells = {}
	function w:Add(text, fn, variant)
		local cell = frame(row, UDim2.fromScale(1, 1))
		table.insert(cells, cell)
		styledButton(cell, text, variant).Activated:Connect(function()
			safeCall({ ui = self.ui, name = text }, fn)
		end)
		for i, c in cells do
			c.Size = UDim2.new(1 / #cells, -8 * (#cells - 1) / #cells, 1, 0)
			c.Position = UDim2.new((i - 1) / #cells, (i - 1) * 8 / #cells, 0, 0)
		end
		return self
	end
	return w
end

function Section:HoldButton(text, fn, seconds)
	local w, row = self:_widget(text, 40)
	local button = styledButton(row, "", "Secondary")
	local bar = frame(button, UDim2.fromScale(0, 1), { BackgroundTransparency = 0.05, BackgroundColor3 = Theme.Accent })
	corner(bar, 10)
	local caption = label(button, "Hold to " .. text, 15, Theme.Text, Fonts.Medium, {
		Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2,
	})
	local running
	local function release()
		if running then running:Cancel(); running = nil end
		tween(bar, 0.25, { Size = UDim2.fromScale(0, 1) })
		caption.Text, caption.TextColor3 = "Hold to " .. text, Theme.Text
	end
	button.InputBegan:Connect(function(input)
		if not isPress(input) then return end
		caption.Text, caption.TextColor3 = text, Theme.Muted
		local t = tween(bar, seconds or 1.2, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Linear)
		running = t
		t.Completed:Connect(function(state)
			if state ~= Enum.PlaybackState.Completed or running ~= t then return end
			running = nil
			caption.Text, caption.TextColor3 = "Done", Theme.OnAccent
			safeCall({ ui = self.ui, name = text }, fn)
		end)
	end)
	button.InputEnded:Connect(function(i) if isPress(i) then release() end end)
	button.MouseLeave:Connect(release)
	return w
end

function Section:Toggle(text, initial, fn)
	local w, row = self:_widget(text, 34, initial == true)
	local hit = create("TextButton", { Size = UDim2.fromScale(1, 1), Parent = row })
	label(hit, text, 15, Theme.Text, Fonts.Regular, { Size = UDim2.new(1, -54, 1, 0) })
	local track = frame(hit, UDim2.fromOffset(44, 24), {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), BackgroundTransparency = 0,
	})
	corner(track, 12)
	stroke(track, 40)
	local knob = dot(track, 16)
	w.render = function(on)
		tween(track, 0.2, { BackgroundColor3 = on and Theme.Accent or Theme.Track })
		tween(knob, 0.25, {
			Position = UDim2.new(0, on and 32 or 12, 0.5, 0), BackgroundColor3 = on and Theme.OnAccent or Theme.Soft,
		}, Enum.EasingStyle.Back)
	end
	hit.Activated:Connect(function() w:Set(not w:Get()) end)
	w.render(w.value)
	if fn then w:OnChange(fn) end
	return w
end

function Section:Checkbox(text, initial, fn)
	local w, row = self:_widget(text, 30, initial == true)
	local hit = create("TextButton", { Size = UDim2.fromScale(1, 1), Parent = row })
	local box = frame(hit, UDim2.fromOffset(20, 20), {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 1, 0.5, 0),
	})
	corner(box, 6)
	local outline = stroke(box, 70)
	local tick = frame(box, UDim2.fromScale(1, 1))
	placeLine(line(tick, 2, Theme.OnAccent), Vector2.new(5, 10), Vector2.new(9, 14))
	placeLine(line(tick, 2, Theme.OnAccent), Vector2.new(9, 14), Vector2.new(16, 6))
	label(hit, text, 15, Theme.Text, Fonts.Regular, { Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -32, 1, 0) })
	w.render = function(on)
		tween(box, 0.15, { BackgroundColor3 = on and Theme.Accent or Theme.Tint, BackgroundTransparency = on and 0 or 0.96 })
		tween(outline, 0.15, { Transparency = on and 1 or 0.72 })
		tick.Visible = on
	end
	hit.Activated:Connect(function() w:Set(not w:Get()) end)
	w.render(w.value)
	if fn then w:OnChange(fn) end
	return w
end

local function draggable(ui, area, onMove, onRelease)
	area.InputBegan:Connect(function(input)
		if not isPress(input) then return end
		local function send(pos, first)
			local rel = Vector2.new(pos.X, pos.Y) - area.AbsolutePosition
			onMove(math.clamp(rel.X / area.AbsoluteSize.X, 0, 1), math.clamp(rel.Y / area.AbsoluteSize.Y, 0, 1), pos, first)
		end
		ui.drag = { move = send, release = onRelease }
		send(input.Position, true)
	end)
end

local function sliderTrack(row)
	local hit = create("TextButton", { Size = UDim2.new(1, -16, 0, 22), Position = UDim2.fromOffset(8, 24), Parent = row })
	local track = frame(hit, UDim2.new(1, 0, 0, 4), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5) })
	fill(track, 22)
	corner(track, 2)
	local bar = frame(track, UDim2.fromScale(0, 1), { BackgroundTransparency = 0, BackgroundColor3 = Theme.Accent })
	corner(bar, 2)
	return hit, track, bar
end

function Section:Slider(text, min, max, initial, fn, fmt)
	local w, row = self:_widget(text, 48, initial)
	label(row, text, 15, Theme.Text)
	local readout = label(row, "", 15, Theme.Muted, Fonts.Regular, { TextXAlignment = Enum.TextXAlignment.Right })
	local hit, track, bar = sliderTrack(row)
	local knob = dot(track, 14, Theme.Accent)
	w.render = function(v)
		local t = math.clamp((v - min) / (max - min), 0, 1)
		tween(bar, 0.1, { Size = UDim2.fromScale(t, 1) })
		tween(knob, 0.1, { Position = UDim2.fromScale(t, 0.5) })
		readout.Text = string.format(fmt or "%.0f", v)
	end
	local step = (max - min) > 10 and 1 or 0.01
	function w:Step(s) step = s; return self end
	draggable(self.ui, hit, function(x)
		local v = math.clamp(math.round((min + (max - min) * x) / step) * step, min, max)
		if v ~= w:Get() then w:Set(v) end
	end)
	w.render(initial)
	if fn then w:OnChange(fn) end
	return w
end

function Section:RangeSlider(text, min, max, lo, hi, fn, fmt)
	local w, row = self:_widget(text, 48, { lo, hi })
	label(row, text, 15, Theme.Text)
	local readout = label(row, "", 15, Theme.Muted, Fonts.Regular, { TextXAlignment = Enum.TextXAlignment.Right })
	local hit, track, bar = sliderTrack(row)
	local a, b = dot(track, 14, Theme.Accent), dot(track, 14, Theme.Accent)
	w.render = function(v)
		local t0, t1 = (v[1] - min) / (max - min), (v[2] - min) / (max - min)
		a.Position, b.Position = UDim2.fromScale(t0, 0.5), UDim2.fromScale(t1, 0.5)
		bar.Position, bar.Size = UDim2.fromScale(t0, 0), UDim2.fromScale(t1 - t0, 1)
		local f = fmt or "%.0f"
		readout.Text = string.format(f, v[1]) .. " – " .. string.format(f, v[2])
	end
	local active = 1
	draggable(self.ui, hit, function(x, _, _, first)
		local v = math.round(min + (max - min) * x)
		local cur = w:Get()
		if first then active = math.abs(v - cur[1]) <= math.abs(v - cur[2]) and 1 or 2 end
		local nextValue = active == 1 and { math.min(v, cur[2]), cur[2] } or { cur[1], math.max(v, cur[1]) }
		if nextValue[1] ~= cur[1] or nextValue[2] ~= cur[2] then w:Set(nextValue) end
	end)
	w.render(w.value)
	if fn then w:OnChange(function(v) fn(v[1], v[2]) end) end
	return w
end

function Section:Stepper(text, min, max, initial, step, fn)
	local w, row = self:_widget(text, 36, initial)
	label(row, text, 15, Theme.Text, Fonts.Regular, { Size = UDim2.new(1, -124, 1, 0) })
	local box = frame(row, UDim2.fromOffset(116, 34), { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0) })
	fill(box, 8)
	corner(box, 10)
	stroke(box, 28)
	local value = label(box, "", 15, Theme.Text, Fonts.Medium, {
		Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center,
	})
	for _, side in { { "−", -1, 0 }, { "+", 1, 82 } } do
		local button = create("TextButton", {
			Text = side[1], TextSize = 20, TextColor3 = Theme.Soft, FontFace = Fonts.Regular,
			Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(side[3], 0), Parent = box,
		})
		hover(button, function(on) button.TextColor3 = on and Theme.Text or Theme.Soft end)
		button.Activated:Connect(function()
			local v = math.clamp(w:Get() + side[2] * (step or 1), min, max)
			if v ~= w:Get() then w:Set(v) end
		end)
	end
	w.render = function(v) value.Text = tostring(v) end
	w.render(initial)
	if fn then w:OnChange(fn) end
	return w
end

function Section:Knob(text, min, max, initial, fn, fmt)
	local w, row = self:_widget(text, 56, initial)
	local hit = create("TextButton", { Size = UDim2.fromOffset(54, 54), Parent = row })
	local face = dot(hit, 34, Theme.Track)
	face.Position = UDim2.fromScale(0.5, 0.5)
	local ticks = {}
	for i = 0, 27 do
		local a = math.rad(135 + i * 10)
		local tick = dot(hit, 4)
		tick.Position = UDim2.fromOffset(27 + math.cos(a) * 24, 27 + math.sin(a) * 24)
		ticks[i] = tick
	end
	local pointer = line(hit, 2, Theme.Accent)
	label(row, text, 15, Theme.Text, Fonts.Regular, { Position = UDim2.fromOffset(70, 6) })
	local readout = label(row, "", 20, Theme.Muted, Fonts.SemiBold, { Position = UDim2.fromOffset(70, 27) })
	w.render = function(v)
		local t = math.clamp((v - min) / (max - min), 0, 1)
		local a = math.rad(135 + 270 * t)
		local dir = Vector2.new(math.cos(a), math.sin(a))
		placeLine(pointer, Vector2.new(27, 27) + dir * 6, Vector2.new(27, 27) + dir * 15)
		for i, tick in ticks do tick.BackgroundColor3 = i / 27 <= t and Theme.Accent or Theme.Track end
		readout.Text = string.format(fmt or "%.0f", v)
	end
	local lastY, start
	draggable(self.ui, hit, function(_, _, pos, first)
		if first then lastY, start = pos.Y, w:Get() end
		local v = math.clamp(math.round(start + (lastY - pos.Y) * (max - min) / 180), min, max)
		if v ~= w:Get() then w:Set(v) end
	end)
	w.render(initial)
	if fn then w:OnChange(fn) end
	return w
end

local function dropdownBase(w, row, text, options, onPick)
	row.AutomaticSize = Enum.AutomaticSize.Y
	list(row, 6)
	label(row, text, 15, Theme.Text, Fonts.Regular, { LayoutOrder = 1 })
	local field = create("TextButton", { Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 2, Parent = row })
	fill(field, 8)
	corner(field, 10)
	stroke(field, 28)
	local current = label(field, "", 15, Theme.Text, Fonts.Regular, {
		Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -48, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local chevron = label(field, "⌄", 18, Theme.Soft, Fonts.Regular, {
		Position = UDim2.new(1, -30, 0, -3), Size = UDim2.new(0, 18, 1, 0),
	})
	local menu = frame(row, UDim2.new(1, 0, 0, 0), {
		LayoutOrder = 3, ClipsDescendants = true, Visible = false, BackgroundTransparency = 0, BackgroundColor3 = Theme.Popup,
	})
	corner(menu, 10)
	stroke(menu, 30)
	padding(menu, 6)
	list(menu, 2)
	local open = false
	local function setOpen(value)
		open = value
		if open then menu.Visible = true end
		local t = tween(menu, 0.18, { Size = UDim2.new(1, 0, 0, open and #options * 34 + 10 or 0) })
		chevron.Rotation = open and 180 or 0
		t.Completed:Connect(function() if not open then menu.Visible = false end end)
	end
	field.Activated:Connect(function() setOpen(not open) end)
	local rows = {}
	for i, option in options do
		local item = create("TextButton", { Size = UDim2.new(1, 0, 0, 32), LayoutOrder = i, Parent = menu })
		corner(item, 7)
		rows[i] = label(item, option, 15, Theme.Soft, Fonts.Regular, {
			Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -12, 1, 0),
		})
		hover(item, function(on) fill(item, on and 14 or 0) end)
		item.Activated:Connect(function() onPick(i, setOpen) end)
	end
	return current, rows
end

function Section:Dropdown(text, options, initial, fn)
	local w, row = self:_widget(text, 66, initial or 1)
	local current, rows = dropdownBase(w, row, text, options, function(i, setOpen)
		setOpen(false)
		if i ~= w:Get() then w:Set(i) end
	end)
	w.render = function(index)
		current.Text = options[index] or ""
		for i, r in rows do r.TextColor3 = i == index and Theme.Text or Theme.Soft end
	end
	w.render(w.value)
	if fn then w:OnChange(function(i) fn(i, options[i]) end) end
	return w
end

function Section:MultiDropdown(text, options, fn)
	local w, row = self:_widget(text, 66, {})
	local current, rows = dropdownBase(w, row, text, options, function(i)
		local nextValue = table.clone(w:Get())
		nextValue[i] = not nextValue[i] or nil
		w:Set(nextValue)
	end)
	w.render = function(selected)
		local names = {}
		for i, option in options do
			rows[i].Text = (selected[i] and "✓  " or "    ") .. option
			rows[i].TextColor3 = selected[i] and Theme.Text or Theme.Soft
			if selected[i] then table.insert(names, option) end
		end
		current.Text = #names == 0 and "None selected" or #names > 2 and #names .. " selected" or table.concat(names, ", ")
		current.TextColor3 = #names == 0 and Theme.Dim or Theme.Text
	end
	w.render(w.value)
	if fn then w:OnChange(fn) end
	return w
end

function Section:Segmented(text, options, initial, fn)
	local w, row = self:_widget(text, 64, initial or 1)
	label(row, text, 15, Theme.Text)
	local bar = frame(row, UDim2.new(1, 0, 0, 38), { Position = UDim2.fromOffset(0, 26) })
	fill(bar, 8)
	corner(bar, 10)
	stroke(bar, 24)
	local inner = frame(bar, UDim2.new(1, -6, 1, -6), { Position = UDim2.fromOffset(3, 3) })
	local pill = frame(inner, UDim2.fromScale(1 / #options, 1), { BackgroundTransparency = 0, BackgroundColor3 = Theme.Accent })
	corner(pill, 8)
	local buttons = {}
	for i, option in options do
		local button = create("TextButton", {
			Text = option, TextSize = 14, FontFace = Fonts.Medium, ZIndex = 2,
			Size = UDim2.fromScale(1 / #options, 1), Position = UDim2.fromScale((i - 1) / #options, 0), Parent = inner,
		})
		button.Activated:Connect(function() if i ~= w:Get() then w:Set(i) end end)
		buttons[i] = button
	end
	w.render = function(index)
		tween(pill, 0.22, { Position = UDim2.fromScale((index - 1) / #options, 0) })
		for i, button in buttons do button.TextColor3 = i == index and Theme.OnAccent or Theme.Muted end
	end
	w.render(w.value)
	if fn then w:OnChange(function(i) fn(i, options[i]) end) end
	return w
end

function Section:Radio(text, options, initial, fn)
	local w, row = self:_widget(text, 26 + #options * 32, initial or 1)
	label(row, text, 15, Theme.Text)
	local marks = {}
	for i, option in options do
		local button = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 26 + (i - 1) * 32), Parent = row,
		})
		local ring = frame(button, UDim2.fromOffset(18, 18), { Position = UDim2.fromOffset(1, 6) })
		corner(ring, 9)
		local outline = stroke(ring, 60, Theme.Tint, 1.4)
		local core = dot(ring, 0, Theme.Accent)
		core.Position = UDim2.fromScale(0.5, 0.5)
		local caption = label(button, option, 15, Theme.Soft, Fonts.Regular, {
			Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -30, 1, 0),
		})
		button.Activated:Connect(function() if i ~= w:Get() then w:Set(i) end end)
		marks[i] = { core = core, outline = outline, caption = caption }
	end
	w.render = function(index)
		for i, m in marks do
			local on = i == index
			tween(m.core, 0.2, { Size = UDim2.fromOffset(on and 9 or 0, on and 9 or 0) }, Enum.EasingStyle.Back)
			m.outline.Transparency = on and 0.05 or 0.76
			m.caption.TextColor3 = on and Theme.Text or Theme.Soft
		end
	end
	w.render(w.value)
	if fn then w:OnChange(function(i) fn(i, options[i]) end) end
	return w
end

function Section:Chips(text, options, fn)
	local w, row = self:_widget(text, 30, {})
	row.AutomaticSize = Enum.AutomaticSize.Y
	list(row, 8)
	label(row, text, 15, Theme.Text, Fonts.Regular, { LayoutOrder = 1 })
	local wrap = frame(row, UDim2.fromScale(1, 0), { AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 })
	local layout = list(wrap, 8, true)
	layout.Wraps = true
	local chips = {}
	for i, option in options do
		local chip = create("TextButton", {
			Text = option, TextSize = 14, FontFace = Fonts.Medium, LayoutOrder = i,
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30), Parent = wrap,
		})
		padding(chip, 14, 0)
		corner(chip, 15)
		chips[i] = { button = chip, outline = stroke(chip, 40) }
		chip.Activated:Connect(function()
			local nextValue = table.clone(w:Get())
			nextValue[i] = not nextValue[i] or nil
			w:Set(nextValue)
		end)
	end
	w.render = function(selected)
		for i, c in chips do
			local on = selected[i] == true
			tween(c.button, 0.15, {
				BackgroundColor3 = on and Theme.Accent or Theme.Tint, BackgroundTransparency = on and 0 or 0.97,
				TextColor3 = on and Theme.OnAccent or Theme.Soft,
			})
			c.outline.Transparency = on and 1 or 0.84
		end
	end
	w.render(w.value)
	if fn then w:OnChange(fn) end
	return w
end

function Section:ListBox(text, items, initial, fn, visibleRows)
	local height = (visibleRows or 4) * 34 + 8
	local w, row = self:_widget(text, 26 + height, initial or 1)
	label(row, text, 15, Theme.Text)
	local scroller = create("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, height), Position = UDim2.fromOffset(0, 26), ScrollBarThickness = 3,
		CanvasSize = UDim2.fromOffset(0, #items * 34 + 8), Parent = row,
	})
	fill(scroller, 6)
	corner(scroller, 10)
	stroke(scroller, 24)
	padding(scroller, 4)
	list(scroller, 2)
	local rows = {}
	for i, item in items do
		local button = create("TextButton", { Size = UDim2.new(1, 0, 0, 32), LayoutOrder = i, Parent = scroller })
		corner(button, 7)
		local caption = label(button, item, 15, Theme.Soft, Fonts.Regular, {
			Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -12, 1, 0),
		})
		hover(button, function(on) tween(caption, 0.12, { Position = UDim2.fromOffset(on and 15 or 12, 0) }) end)
		button.Activated:Connect(function() if i ~= w:Get() then w:Set(i) end end)
		rows[i] = { button = button, caption = caption }
	end
	w.render = function(index)
		for i, r in rows do
			fill(r.button, i == index and 22 or 0)
			r.caption.TextColor3 = i == index and Theme.Text or Theme.Soft
		end
	end
	w.render(w.value)
	if fn then w:OnChange(function(i) fn(i, items[i]) end) end
	return w
end

function Section:TextInput(text, placeholder, onSubmit)
	local w, row = self:_widget(text, 66, "")
	label(row, text, 15, Theme.Text)
	local holder = frame(row, UDim2.new(1, 0, 0, 40), { Position = UDim2.fromOffset(0, 26) })
	fill(holder, 10)
	corner(holder, 10)
	local outline = stroke(holder, 28)
	local box = create("TextBox", {
		Text = "", PlaceholderText = placeholder or "", PlaceholderColor3 = Theme.Dim, TextColor3 = Theme.Text,
		TextSize = 15, FontFace = Fonts.Regular, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true, Size = UDim2.new(1, -28, 1, 0), Position = UDim2.fromOffset(14, 0), Parent = holder,
	})
	local mask
	local function refreshMask()
		if not mask then return end
		local empty = box.Text == ""
		mask.Text = empty and (placeholder or "") or string.rep("•", utf8.len(box.Text) or #box.Text)
		mask.TextColor3 = empty and Theme.Dim or Theme.Text
	end
	function w:Password()
		box.TextTransparency = 1
		mask = label(holder, "", 15, Theme.Text, Fonts.Regular, {
			Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0),
		})
		refreshMask()
		return self
	end
	w.render = function(v) if box.Text ~= v then box.Text = v end end
	box:GetPropertyChangedSignal("Text"):Connect(function()
		refreshMask()
		if box.Text ~= w:Get() then w:Set(box.Text) end
	end)
	box.Focused:Connect(function() tween(outline, 0.15, { Transparency = 0.6 }) end)
	box.FocusLost:Connect(function(enter)
		tween(outline, 0.15, { Transparency = 0.89 })
		if enter then safeCall({ ui = self.ui, name = text }, onSubmit, box.Text) end
	end)
	return w
end

function Section:Keybind(text, key, fn)
	local w, row = self:_widget(text, 36, key or Enum.KeyCode.Unknown)
	label(row, text, 15, Theme.Text, Fonts.Regular, { Size = UDim2.new(1, -120, 1, 0) })
	local cap = create("TextButton", {
		TextSize = 14, FontFace = Fonts.Medium, TextColor3 = Theme.Text, AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(64, 32), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 2), Parent = row,
	})
	padding(cap, 14, 0)
	fill(cap, 14)
	corner(cap, 8)
	stroke(cap, 40)
	w.render = function(code)
		cap.Text = code == Enum.KeyCode.Unknown and "None" or code.Name
		cap.TextColor3 = Theme.Text
	end
	w.onPress = fn
	cap.Activated:Connect(function()
		cap.Text, cap.TextColor3 = "Press a key…", Theme.Muted
		self.ui.listening = w
	end)
	table.insert(self.ui.keybinds, w)
	w.render(w.value)
	return w
end

function Section:ColorPicker(text, initial, fn)
	local w, row = self:_widget(text, 36, initial or Theme.Tint)
	row.AutomaticSize = Enum.AutomaticSize.Y
	list(row, 8)
	local top = frame(row, UDim2.new(1, 0, 0, 36), { LayoutOrder = 1 })
	label(top, text, 15, Theme.Text, Fonts.Regular, { Size = UDim2.new(1, -130, 1, 0) })
	local hex = label(top, "", 14, Theme.Muted, Fonts.Regular, {
		Size = UDim2.new(1, -58, 1, 0), TextXAlignment = Enum.TextXAlignment.Right,
	})
	local swatch = create("TextButton", {
		Size = UDim2.fromOffset(46, 28), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5),
		BackgroundTransparency = 0, Parent = top,
	})
	corner(swatch, 8)
	stroke(swatch, 50)

	local panel = frame(row, UDim2.new(1, 0, 0, 130), { LayoutOrder = 2, Visible = false })
	local sv = create("TextButton", { Size = UDim2.new(1, 0, 0, 106), BackgroundTransparency = 0, Parent = panel })
	corner(sv, 8)
	local function overlay(color, rotation, reversed)
		local f = frame(sv, UDim2.fromScale(1, 1), { BackgroundTransparency = 0, BackgroundColor3 = color })
		corner(f, 8)
		create("UIGradient", {
			Rotation = rotation, Parent = f,
			Transparency = NumberSequence.new(reversed and 1 or 0, reversed and 0 or 1),
		})
	end
	overlay(Color3.new(1, 1, 1), 0, false)
	overlay(Color3.new(), 90, true)
	local marker = dot(sv, 10)
	marker.ZIndex = 3
	stroke(marker, 200, Color3.new())

	local hueBar = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 114), BackgroundTransparency = 0,
		BackgroundColor3 = Color3.new(1, 1, 1), Parent = panel,
	})
	corner(hueBar, 7)
	local stops = {}
	for i = 0, 6 do
		table.insert(stops, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
	end
	create("UIGradient", { Color = ColorSequence.new(stops), Parent = hueBar })

	local h, s, v = w.value:ToHSV()
	w.render = function(color)
		if color ~= Color3.fromHSV(h, s, v) then h, s, v = color:ToHSV() end
		swatch.BackgroundColor3 = color
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		marker.Position = UDim2.fromScale(s, 1 - v)
		hex.Text = "#" .. color:ToHex():upper()
	end
	draggable(self.ui, sv, function(x, y) s, v = x, 1 - y; w:Set(Color3.fromHSV(h, s, v)) end)
	draggable(self.ui, hueBar, function(x) h = x; w:Set(Color3.fromHSV(h, s, v)) end)
	swatch.Activated:Connect(function() panel.Visible = not panel.Visible end)
	w.render(w.value)
	if fn then w:OnChange(fn) end
	return w
end

function Section:Progress(text, source)
	local w, row = self:_widget(text, 36)
	label(row, text, 15, Theme.Text)
	local readout = label(row, "0%", 15, Theme.Muted, Fonts.Regular, { TextXAlignment = Enum.TextXAlignment.Right })
	local track = frame(row, UDim2.new(1, 0, 0, 8), { Position = UDim2.fromOffset(0, 28) })
	fill(track, 20)
	corner(track, 4)
	local bar = frame(track, UDim2.fromScale(0, 1), { BackgroundTransparency = 0, BackgroundColor3 = Theme.Accent })
	corner(bar, 4)
	local shown = 0
	w.step = function(dt)
		local target = math.clamp(source and source() or 0, 0, 1)
		shown += (target - shown) * (1 - math.exp(-8 * dt))
		bar.Size = UDim2.fromScale(shown, 1)
		readout.Text = string.format("%.0f%%", shown * 100)
	end
	return w
end

function Section:Label(text, muted)
	local w, row = self:_widget(text, 20)
	row.AutomaticSize = Enum.AutomaticSize.Y
	label(row, text, 15, muted and Theme.Muted or Theme.Text, Fonts.Regular, {
		TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y,
	})
	return w
end

function Section:Separator()
	local w, row = self:_widget("Separator", 12)
	fill(frame(row, UDim2.new(1, 0, 0, 1), { Position = UDim2.fromOffset(0, 6) }), 22)
	return w
end

--==============================================================================
-- WINDOW
--==============================================================================
local Hexium = {}
Hexium.__index = Hexium
local Tab = {}
Tab.__index = Tab

local WIDTH, HEIGHT, TITLE_H, SIDEBAR_W = Config.Width, Config.Height, 38, Config.SidebarWidth

function Hexium.new()
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local old = playerGui:FindFirstChild("HexiumUI")
	if old then old:Destroy() end

	local self = setmetatable({
		tabs = {}, widgets = {}, keybinds = {}, connections = {}, current = 0,
		toggleKey = Config.ToggleKey,
		Visuals = {
			particles = Config.Particles, mouseInteraction = true, reduceMotion = false,
			count = Config.ParticleCount, linkDistance = 90, force = 1, brightness = 1,
		},
	}, Hexium)

	self.gui = create("ScreenGui", {
		Name = "HexiumUI", ResetOnSpawn = false, IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 50, Parent = playerGui,
	})
	self.window = frame(self.gui, UDim2.fromOffset(WIDTH, HEIGHT), {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 0, BackgroundColor3 = Theme.Background, ClipsDescendants = true, Active = true,
	})
	corner(self.window, Config.CornerRadius)
	stroke(self.window, 30)
	self.scale = create("UIScale", { Parent = self.window })

	self.particleLayer = frame(self.window, UDim2.fromScale(1, 1))
	self:_buildTitleBar()
	self:_buildSidebar()
	self.content = frame(self.window, UDim2.new(1, -SIDEBAR_W, 1, -TITLE_H), {
		Position = UDim2.fromOffset(SIDEBAR_W, TITLE_H), ClipsDescendants = true,
	})

	self.tip = label(self.gui, "", 13, Theme.Text, Fonts.Regular, {
		Visible = false, AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.new(), ZIndex = 20,
		BackgroundTransparency = 0, BackgroundColor3 = Theme.Popup,
	})
	padding(self.tip, 12, 8)
	corner(self.tip, 8)
	stroke(self.tip, 30)

	self.toasts = frame(self.gui, UDim2.new(0, 320, 1, -48), {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 24), ZIndex = 30,
	})
	local toastLayout = list(self.toasts, 10)
	toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	toastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

	self:_startInput()
	self:_startParticles()
	self:_startLoop()
	self.gui.Destroying:Connect(function()
		for _, c in self.connections do c:Disconnect() end
		table.clear(self.connections)
	end)
	if Config.Intro then self:_playIntro() end
	return self
end

function Hexium:_connect(signal, fn)
	table.insert(self.connections, signal:Connect(fn))
end

function Hexium:_buildTitleBar()
	local bar = frame(self.window, UDim2.new(1, 0, 0, TITLE_H), { Active = true, ZIndex = 3 })
	fill(bar, 200, Theme.Sidebar)
	label(bar, Config.MenuName, 15, Theme.Text, Fonts.SemiBold, {
		Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -120, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd,
	})
	fill(frame(bar, UDim2.new(1, 0, 0, 1), { Position = UDim2.new(0, 0, 1, -1) }), 22)

	local function chrome(text, offset, onClick)
		local button = create("TextButton", {
			Text = text, TextSize = 18, TextColor3 = Theme.Muted, FontFace = Fonts.Regular,
			Size = UDim2.fromOffset(46, TITLE_H), Position = UDim2.new(1, offset, 0, 0), Parent = bar,
		})
		hover(button, function(on)
			button.TextColor3 = on and Theme.Text or Theme.Muted
			fill(button, on and 20 or 0)
		end)
		button.Activated:Connect(onClick)
	end
	local reopen = create("TextButton", {
		Text = Config.MenuName, TextSize = 14, FontFace = Fonts.Medium, TextColor3 = Theme.Text, Visible = false,
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 34), AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12), BackgroundTransparency = 0, BackgroundColor3 = Theme.Panel, Parent = self.gui,
	})
	padding(reopen, 16, 0)
	corner(reopen, 10)
	stroke(reopen, 40)
	reopen.Activated:Connect(function() self.window.Visible = true end)
	self:_connect(self.window:GetPropertyChangedSignal("Visible"), function()
		reopen.Visible = not self.window.Visible
	end)

	chrome("−", -92, function() self.window.Visible = false end)
	chrome("×", -46, function() self:Destroy() end)

	bar.InputBegan:Connect(function(input)
		if not isPress(input) then return end
		local start, origin = input.Position, self.window.Position
		self.drag = { move = function(pos)
			local d = pos - start
			self.window.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
		end }
	end)
end

function Hexium:_buildSidebar()
	local side = frame(self.window, UDim2.new(0, SIDEBAR_W, 1, -TITLE_H), { Position = UDim2.fromOffset(0, TITLE_H) })
	fill(side, 225, Theme.Sidebar)
	fill(frame(side, UDim2.new(0, 1, 1, 0), { Position = UDim2.new(1, -1, 0, 0) }), 22)
	self.nav = create("ScrollingFrame", {
		Size = UDim2.new(1, -16, 1, Config.ShowStatus and -76 or -16), Position = UDim2.fromOffset(8, 8), ScrollBarThickness = 0,
		CanvasSize = UDim2.new(), Parent = side,
	})
	self.pill = frame(self.nav, UDim2.new(1, 0, 0, 36), {})
	fill(self.pill, 18)
	corner(self.pill, 10)
	local accent = frame(self.pill, UDim2.new(0, 3, 0, 18), {
		Position = UDim2.new(0, 1, 0, 9), BackgroundTransparency = 0, BackgroundColor3 = Theme.Accent,
	})
	corner(accent, 2)

	if not Config.ShowStatus then return end
	local card = frame(side, UDim2.new(1, -16, 0, 52), { Position = UDim2.new(0, 8, 1, -60) })
	fill(card, 8)
	corner(card, 10)
	stroke(card, 22)
	dot(card, 7, Theme.Accent).Position = UDim2.fromOffset(16, 18)
	label(card, Config.StatusTitle, 13, Theme.Text, Fonts.Medium, { Position = UDim2.fromOffset(28, 9) })
	label(card, Config.StatusText, 11, Theme.Dim, Fonts.Regular, { Position = UDim2.fromOffset(28, 28) })
end

local function newPage(self)
	local page = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), Visible = false, ScrollBarThickness = 4, ScrollBarImageTransparency = 0.8,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y, Parent = self.content,
	})
	padding(page, 16)
	return page
end

function Hexium:_addTab(name, icon)
	local tab = setmetatable({ ui = self, name = name, page = newPage(self), columns = {} }, Tab)
	table.insert(self.tabs, tab)
	local index = #self.tabs
	local button = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 36), Position = UDim2.fromOffset(0, (index - 1) * 40), ZIndex = 2, Parent = self.nav,
	})
	local recolor = drawIcon(button, icon)
	local iconFrame = button:FindFirstChildOfClass("Frame")
	iconFrame.Position = UDim2.fromOffset(10, 9)
	local caption = label(button, name, 14, Theme.Muted, Fonts.Medium, {
		Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -36, 1, 0),
	})
	tab.highlight = function(color)
		caption.TextColor3 = color
		recolor(color)
	end
	tab.highlight(Theme.Muted)
	hover(button, function(on) if self.current ~= index then tab.highlight(on and Theme.Soft or Theme.Muted) end end)
	button.Activated:Connect(function() self:Select(index) end)
	self.nav.CanvasSize = UDim2.fromOffset(0, index * 40)
	if index == 1 then self:Select(1) end
	return tab
end

function Hexium:Tab(name, icon, subtitle, columns)
	local tab = self:_addTab(name, icon)
	list(tab.page, 10)
	label(tab.page, name, 20, Theme.Text, Fonts.SemiBold, { LayoutOrder = 1 })
	if subtitle then label(tab.page, subtitle, 13, Theme.Muted, Fonts.Regular, { LayoutOrder = 2 }) end
	local body = frame(tab.page, UDim2.fromScale(1, 0), { AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3 })
	local count = columns or 2
	for i = 1, count do
		local column = frame(body, UDim2.new(1 / count, -16 * (count - 1) / count, 0, 0), {
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = UDim2.new((i - 1) / count, (i - 1) * 16 / count, 0, 0),
		})
		list(column, 16)
		tab.columns[i] = { frame = column, weight = 0 }
	end
	return tab
end

function Tab:Section(title, columnIndex)
	local column = columnIndex and self.columns[columnIndex]
	if not column then
		column = self.columns[1]
		for _, c in self.columns do
			if c.weight < column.weight then column = c end
		end
	end
	column.weight += 80
	local card = frame(column.frame, UDim2.fromScale(1, 0), {
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = column.weight,
	})
	fill(card, 215, Theme.Panel)
	corner(card, 12)
	stroke(card, 22)
	padding(card, 16)
	list(card, 10)
	if title and title ~= "" then
		label(card, string.upper(title), 11, Theme.Muted, Fonts.SemiBold, { LayoutOrder = 0 })
	end
	return setmetatable({ ui = self.ui, card = card, column = column, order = 0 }, Section)
end

function Hexium:Select(target)
	if type(target) == "string" then
		for i, tab in self.tabs do
			if tab.name == target then target = i break end
		end
	end
	local tab = self.tabs[target]
	if not tab or target == self.current then return end
	local previous = self.tabs[self.current]
	if previous then
		previous.page.Visible = false
		previous.highlight(Theme.Muted)
	end
	self.current = target
	tab.highlight(Theme.Text)
	tab.page.Visible = true
	tab.page.Position = UDim2.fromOffset(0, 16)
	tween(tab.page, 0.3, { Position = UDim2.new() }, Enum.EasingStyle.Cubic)
	tween(self.pill, 0.25, { Position = UDim2.fromOffset(0, (target - 1) * 40) }, Enum.EasingStyle.Cubic)
	if tab.onShow then tab.onShow() end
end

function Hexium:Notify(text)
	local slot = frame(self.toasts, UDim2.fromOffset(TextService:GetTextSize(text, 15, Enum.Font.GothamMedium,
		Vector2.new(1000, 40)).X + 70, 50))
	local toast = frame(slot, UDim2.fromScale(1, 1), {
		Position = UDim2.fromScale(1.3, 0), BackgroundTransparency = 0, BackgroundColor3 = Theme.Accent,
	})
	corner(toast, 12)
	Logo.mark(toast, 16, Theme.OnAccent).Position = UDim2.fromOffset(16, 17)
	label(toast, text, 15, Theme.OnAccent, Fonts.Medium, { Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -44, 1, 0) })
	local timer = frame(toast, UDim2.new(1, -28, 0, 2), {
		Position = UDim2.new(0, 14, 1, -4), BackgroundTransparency = 0.75, BackgroundColor3 = Theme.OnAccent,
	})
	tween(toast, 0.45, { Position = UDim2.new() }, Enum.EasingStyle.Back)
	tween(timer, 2.4, { Size = UDim2.fromOffset(0, 2) }, Enum.EasingStyle.Linear)
	task.delay(2.4, function()
		tween(toast, 0.35, { Position = UDim2.fromScale(1.3, 0) }, Enum.EasingStyle.Cubic, Enum.EasingDirection.In)
		task.wait(0.4)
		slot:Destroy()
	end)
end

function Hexium:_showTip(text)
	local mouse = UserInputService:GetMouseLocation()
	self.tip.Text = text
	self.tip.Position = UDim2.fromOffset(mouse.X + 14, mouse.Y + 14)
	self.tip.Visible = true
end

function Hexium:_startInput()
	self:_connect(UserInputService.InputChanged, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		self.mouse = Vector2.new(input.Position.X, input.Position.Y)
		if self.drag then self.drag.move(input.Position) end
	end)
	self:_connect(UserInputService.InputEnded, function(input)
		if isPress(input) and self.drag then
			if self.drag.release then self.drag.release() end
			self.drag = nil
		end
	end)
	self:_connect(UserInputService.InputBegan, function(input, processed)
		local listening = self.listening
		if listening and input.UserInputType == Enum.UserInputType.Keyboard then
			self.listening = nil
			local code = input.KeyCode
			if code == Enum.KeyCode.Escape then
				listening.render(listening:Get())
			elseif code == Enum.KeyCode.Backspace or code == Enum.KeyCode.Delete then
				listening:Set(Enum.KeyCode.Unknown)
			else
				listening:Set(code)
			end
			return
		end
		if processed or input.KeyCode == Enum.KeyCode.Unknown then return end
		if input.KeyCode == self.toggleKey then
			self.window.Visible = not self.window.Visible
		end
		for _, bind in self.keybinds do
			if bind:Get() == input.KeyCode then
				safeCall({ ui = self, name = bind.name }, bind.onPress)
			end
		end
	end)
end

function Hexium:_startParticles()
	local V = self.Visuals
	local layer, dots, lines = self.particleLayer, {}, {}
	local rng = Random.new()

	self:_connect(UserInputService.InputBegan, function(input)
		if not (isPress(input) and V.particles and self.window.Visible) then return end
		local at = (Vector2.new(input.Position.X, input.Position.Y) - self.window.AbsolutePosition) / self.scale.Scale
		if at.X < 0 or at.Y < TITLE_H or at.X > WIDTH or at.Y > HEIGHT then return end
		for _, d in dots do
			local away = d.p - at
			local dist = away.Magnitude
			if dist > 0 and dist < 260 then d.v += away.Unit * (1 - dist / 260) * 320 end
		end
		local ring = dot(layer, 16)
		ring.BackgroundTransparency = 1
		ring.Position = UDim2.fromOffset(at.X, at.Y)
		local outline = stroke(ring, 150, Theme.Accent)
		tween(ring, 1.2, { Size = UDim2.fromOffset(440, 440) }, Enum.EasingStyle.Cubic)
		tween(outline, 1.2, { Transparency = 1 })
		task.delay(1.2, ring.Destroy, ring)
	end)

	self:_connect(RunService.RenderStepped, function(dt)
		layer.Visible = V.particles
		if not (V.particles and self.window.Visible) then return end
		if V.reduceMotion then dt *= 0.25 end
		local count = math.floor(V.count)
		while #dots < count do
			local angle, speed = rng:NextNumber(0, math.pi * 2), rng:NextNumber(6, 20)
			local size = rng:NextNumber(2, 4)
			local gui = dot(layer, size, Theme.Accent)
			gui.BackgroundTransparency = rng:NextNumber(0.4, 0.7)
			table.insert(dots, {
				gui = gui, v = Vector2.new(math.cos(angle), math.sin(angle)) * speed,
				p = Vector2.new(rng:NextNumber(0, WIDTH), rng:NextNumber(0, HEIGHT)),
			})
		end
		while #dots > count do table.remove(dots).gui:Destroy() end

		local mouse = self.mouse and (self.mouse - self.window.AbsolutePosition) / self.scale.Scale
		if not V.mouseInteraction then mouse = nil end
		for _, d in dots do
			if mouse then
				local away = d.p - mouse
				local dist = away.Magnitude
				if dist > 0 and dist < 120 then
					local u = away.Unit
					d.v += (u + Vector2.new(-u.Y, u.X) * 0.35) * (1 - dist / 120) * 260 * V.force * dt
				end
			end
			local speed = d.v.Magnitude
			if speed > 18 then d.v = d.v.Unit * (speed + (18 - speed) * (1 - math.exp(-1.6 * dt))) end
			d.p += d.v * dt
			d.p = Vector2.new(d.p.X % WIDTH, d.p.Y % HEIGHT)
			d.gui.Position = UDim2.fromOffset(d.p.X, d.p.Y)
		end

		local used, link = 0, V.linkDistance
		for i = 1, #dots do
			for j = i + 1, #dots do
				local a, b = dots[i].p, dots[j].p
				local dist = (a - b).Magnitude
				if dist < link and used < 160 then
					used += 1
					local l = lines[used]
					if not l then
						l = line(layer, 1, Theme.Accent)
						lines[used] = l
					end
					l.Visible = true
					l.BackgroundTransparency = 1 - (1 - dist / link) * 0.22 * V.brightness
					placeLine(l, a, b)
				end
			end
		end
		for i = used + 1, #lines do lines[i].Visible = false end
	end)
end

function Hexium:_startLoop()
	self:_connect(RunService.Heartbeat, function(dt)
		local camera = workspace.CurrentCamera
		if camera then
			local size = camera.ViewportSize
			self.scale.Scale = math.min(1, (size.X - 24) / WIDTH, (size.Y - 24) / HEIGHT)
		end
		for _, w in self.widgets do
			if w.visibleIf then w.holder.Visible = w.visibleIf() == true end
			if w.enabledIf then
				local enabled = w.enabledIf() == true
				if enabled and w.blocker then
					w.blocker:Destroy()
					w.blocker = nil
				elseif not enabled and not w.blocker then
					w.blocker = create("TextButton", {
						Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.4, BackgroundColor3 = Theme.Panel,
						ZIndex = 10, Parent = w.holder,
					})
				end
			end
			if w.bound and w.bound[w.key] ~= w.shown then
				w.shown = w.bound[w.key]
				if w.render then w.render(w.shown) end
			end
			if w.step then w.step(dt) end
		end
	end)
end

function Hexium:_playIntro()
	local screen = create("CanvasGroup", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = Theme.Background,
		ZIndex = 50, Parent = self.window,
	})
	corner(screen, Config.CornerRadius)
	local holder = frame(screen, UDim2.fromOffset(78, 80), {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -24),
	})
	local _, pieces = Logo.mark(holder, 80, Theme.Accent)
	for i, piece in pieces do
		piece.frame.Position = UDim2.fromOffset(piece.dir.X * 70, piece.dir.Y * 70)
		piece.frame.Rotation = i % 2 == 0 and 55 or -65
		piece.frame.Visible = false
		task.delay((i - 1) * 0.12, function()
			piece.frame.Visible = true
			tween(piece.frame, 0.75, { Position = UDim2.new(), Rotation = 0 }, Enum.EasingStyle.Back)
		end)
	end
	local caption = label(screen, Config.IntroText, 18, Theme.Text, Fonts.Medium, {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 46), TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	task.spawn(function()
		task.wait(0.75)
		if not screen.Parent then return end
		local ring = dot(screen, 80)
		ring.BackgroundTransparency = 1
		ring.Position = UDim2.new(0.5, 0, 0.5, -24)
		local outline = stroke(ring, 70, Theme.Accent)
		tween(ring, 0.7, { Size = UDim2.fromOffset(300, 300) }, Enum.EasingStyle.Cubic)
		tween(outline, 0.7, { Transparency = 1 })
		tween(caption, 0.6, { TextTransparency = 0, Position = UDim2.new(0.5, 0, 0.5, 36) })
		task.wait(1.3)
		tween(screen, 0.6, { GroupTransparency = 1 })
		task.wait(0.6)
		screen:Destroy()
	end)
	local skip = create("TextButton", { Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = screen })
	skip.Activated:Connect(function() screen:Destroy() end)
end

function Hexium:Destroy()
	self.gui:Destroy()
end

--==============================================================================
--  YOUR MENU  -  Home (Credits + Discord), Lazy Modules, Inputs & Settings
--==============================================================================
local State = {
	selectedModule = "example_module",
	quality = "High",
	platforms = {},
	view = "Grid",
	difficulty = "Normal",
	interests = {},
	region = "Europe",
	displayName = Players.LocalPlayer.DisplayName,
	accent = Theme.Accent,
	volume = 65,
	players = 4,
	gain = 40,
}

RemoteLoader:Register("example_module", "modules/example.luau")

local ui = Hexium.new()

---- Home ----------------------------------------------------------------------
local home = ui:Tab("Home", "Home", "Welcome, " .. Players.LocalPlayer.DisplayName)

local about = home:Section("About & Credits", 1)
about:Label(Config.MenuName .. " is ready.")
about:Label("UI Credits: Hexium UI Framework", true)
about:Label("Discord: " .. Config.DiscordInvite, true)
about:Label("Toggle key: " .. Config.ToggleKey.Name, true)

local quick = home:Section("Quick actions", 2)
quick:Button("Copy Discord Invite", function()
	if copyClipboard(Config.DiscordInvite) then
		ui:Notify("Copied Discord invite")
	else
		ui:Notify(Config.DiscordInvite)
	end
end, "Primary")
quick:Button("Open Settings", function() ui:Select("Settings") end)

---- Modules (Lazy GitHub Calls) ----------------------------------------------
local modulesTab = ui:Tab("Modules", "Grid", "Fetched from GitHub only when used.")

local modSec = modulesTab:Section("On-Demand GitHub", 1)
local moduleList = { "example_module" }
modSec:Dropdown("Module", moduleList, 1, function(_, name)
	State.selectedModule = name
end)
modSec:Button("Load Selected Module", function()
	local mod = RemoteLoader:Load(State.selectedModule, ui)
	if type(mod) == "table" and mod.Init then
		safeCall({ ui = ui, name = State.selectedModule .. ".Init" }, mod.Init, ui, State)
	end
end, "Primary")

local modState = modulesTab:Section("Module Toggle", 2)
modState:Toggle("Enable Selected Module", false, function(on)
	if on then
		local mod = RemoteLoader:Load(State.selectedModule, ui)
		if type(mod) == "table" and mod.Enable then
			safeCall({ ui = ui, name = State.selectedModule .. ".Enable" }, mod.Enable, true)
		end
	elseif RemoteLoader.cache[State.selectedModule] and type(RemoteLoader.cache[State.selectedModule]) == "table" then
		local mod = RemoteLoader.cache[State.selectedModule]
		if mod.Enable then safeCall({ ui = ui, name = State.selectedModule .. ".Enable" }, mod.Enable, false) end
	end
end)

---- Controls ------------------------------------------------------------------
local controls = ui:Tab("Controls", "Bolt", "Wired controls and state.")

local actions = controls:Section("Actions", 1)
actions:ButtonRow()
	:Add("Ghost", function() ui:Notify("Ghost action") end, "Ghost")
	:Add("Danger", function() ui:Notify("Danger action") end, "Danger")
actions:HoldButton("reset state", function()
	State.volume = 65
	State.players = 4
	State.gain = 40
	ui:Notify("State reset")
end, 1.2):Tooltip("Hold to reset")

local switches = controls:Section("Switches", 2)
local master = switches:Toggle("Master switch", true)
local function masterOn() return master:Get() end
switches:Toggle("Auto-save", true):EnabledIf(masterOn)
switches:Checkbox("Show hints", true):EnabledIf(masterOn)

local tuning = controls:Section("Tuning", 1)
local volume = tuning:Slider("Volume", 0, 100, State.volume, function(v) State.volume = v end, "%.0f%%")
tuning:RangeSlider("Range", 0, 500, 120, 360, function(lo, hi) State.range = { lo, hi } end, "$%.0f")
tuning:Button("Reset volume", function() volume:Set(65) end, "Ghost")

local numbers = controls:Section("Numbers", 2)
numbers:Stepper("Players", 1, 16, State.players, 1, function(v) State.players = v end)
numbers:Knob("Gain", 0, 100, State.gain, function(v) State.gain = v end, "%.0f dB"):Description("Drag up or down")
local progress = 0
numbers:Progress("Progress", function() return progress end)
numbers:ButtonRow()
	:Add("+10%", function() progress = math.min(1, progress + 0.1) end)
	:Add("Clear", function() progress = 0 end, "Ghost")

---- Inputs --------------------------------------------------------------------
local inputs = ui:Tab("Inputs", "Sliders", "Dropdowns, pickers, text and keybinds.")

local choices = inputs:Section("Choices", 1)
local qualities = { "Low", "Medium", "High" }
choices:Dropdown("Quality", qualities, 3, function(_, s) State.quality = s; ui:Notify("Quality: " .. s) end)
local platforms = { "Windows", "macOS", "Linux" }
choices:MultiDropdown("Platforms", platforms, function(selected) State.platforms = selected end)
local views = { "List", "Grid", "Board" }
choices:Segmented("View", views, 2, function(_, s) State.view = s end)
local difficulties = { "Easy", "Normal", "Hard" }
choices:Radio("Difficulty", difficulties, 2, function(_, s) State.difficulty = s end)

local tags = inputs:Section("Tags & lists", 2)
local interests = { "Design", "Music", "Code", "Games", "Film" }
tags:Chips("Interests", interests, function(selected) State.interests = selected end)
local regions = { "Europe", "North America", "South America", "Asia", "Oceania" }
tags:ListBox("Region", regions, 1, function(_, s) State.region = s end, 3)

local text = inputs:Section("Text", 1)
text:TextInput("Display name", "Type and press Enter", function(s)
	State.displayName = s == "" and Players.LocalPlayer.DisplayName or s
	ui:Notify("Display name: " .. State.displayName)
end)
text:TextInput("Token", "Optional"):Password()

local keys = inputs:Section("Keybinds & colour", 2)
local menuBind = keys:Keybind("Toggle Menu Key", Config.ToggleKey, function() end)
menuBind:OnChange(function(code)
	if code ~= Enum.KeyCode.Unknown then
		Config.ToggleKey = code
		ui.toggleKey = code
		ui:Notify("Toggle key: " .. code.Name)
	end
end)
keys:Keybind("Quick toast", Enum.KeyCode.F2, function() ui:Notify("F2 pressed") end)
keys:ColorPicker("Accent", Theme.Accent, function(color)
	State.accent = color
	Theme.Accent = color
end)

---- Settings ------------------------------------------------------------------
local settings = ui:Tab("Settings", "Gear", "Tune the motion and feel.")
local V = ui.Visuals

local motion = settings:Section("Motion", 1)
motion:Toggle("Particle field"):Bind(V, "particles")
motion:Toggle("Mouse interaction"):Bind(V, "mouseInteraction")
motion:Toggle("Reduce motion"):Bind(V, "reduceMotion")

local field = settings:Section("Particle field", 2)
local function particlesOn() return V.particles end
field:Slider("Density", 10, 100, V.count, nil, "%.0f dots"):Bind(V, "count"):EnabledIf(particlesOn)
field:Slider("Link distance", 40, 180, V.linkDistance, nil, "%.0f px"):Bind(V, "linkDistance"):EnabledIf(particlesOn)
field:Slider("Cursor force", 0, 3, V.force, nil, "%.1fx"):Step(0.1):Bind(V, "force"):EnabledIf(particlesOn)
