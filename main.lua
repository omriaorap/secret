--!nonstrict
--[[
	remenant hub  -  main.lua
	GUI Framework: Hexium UI (Credits preserved)
	Target PlaceId: 6403373529
	- Rounded corners on all 4 corners of the window & intro overlay
	- Tab order: 1. Home (credits + Discord) | 2. Visuals (Highlight ESP + Tracers) | ... | Settings
	- All Visuals settings can be toggled and adjusted live
]]

--==============================================================================
-- CONFIG  -  edit me
--==============================================================================
local Config = {
	MenuName = "remenant hub",
	TargetPlaceId = 6403373529,
	ToggleKey = Enum.KeyCode.RightShift,

	-- size in pixels (shrinks automatically on small screens)
	Width = 720,
	Height = 460,
	SidebarWidth = 170,
	CornerRadius = 12,

	-- intro
	Intro = true,
	IntroText = "remenant hub • Hexium UI",

	-- card at the bottom of the sidebar
	ShowStatus = true,
	StatusTitle = "remenant hub",
	StatusText = "Place 6403373529",

	-- background dots
	Particles = true,
	ParticleCount = 40,

	Font = "rbxassetid://12187365364", -- Inter
	Preset = "Greyscale",

	-- Credits & links
	Credits = "Hexium UI Framework",
	DiscordInvite = "https://discord.gg/b7nkDnhGye",

	-- Lazy GitHub raw base (modules are ONLY fetched when used)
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

local LocalPlayer = Players.LocalPlayer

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
local RemoteLoader = { modules = {}, cache = {} }

function RemoteLoader:Register(name, relativePath)
	self.modules[name] = relativePath
end

local function fetchRaw(url)
	if typeof(game.HttpGet) == "function" then
		local ok, body = pcall(game.HttpGet, game, url)
		if ok and type(body) == "string" and #body > 0 then return true, body end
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
	if self.cache[name] ~= nil then return self.cache[name] end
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
		R(6, 2
