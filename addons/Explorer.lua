--// Allain Automation — Allain Explorer addon (MoonDex-class features) \\--
-- Lightweight, lazy-loaded Roblox Instance explorer styled to match Alexandria Library.
-- Loaded by games/universal-hub.lua via loadRepoModule("addons/Explorer.lua").

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local Players = cloneref(game:GetService("Players"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local CollectionService = cloneref(game:GetService("CollectionService"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local Lighting = cloneref(game:GetService("Lighting"))
local CoreGui = cloneref(game:GetService("CoreGui"))

local MAX_TREE_ROWS = 250
local MAX_SEARCH_RESULTS = 250

local CLASS_BADGES = {
	Folder = { "FLD", Color3.fromRGB(235, 195, 95) },
	Model = { "MOD", Color3.fromRGB(115, 200, 255) },
	Part = { "PRT", Color3.fromRGB(150, 215, 140) },
	MeshPart = { "MSH", Color3.fromRGB(150, 215, 140) },
	UnionOperation = { "UNI", Color3.fromRGB(150, 215, 140) },
	WedgePart = { "PRT", Color3.fromRGB(150, 215, 140) },
	Seat = { "SET", Color3.fromRGB(150, 215, 140) },
	VehicleSeat = { "VST", Color3.fromRGB(150, 215, 140) },
	RemoteEvent = { "REM", Color3.fromRGB(255, 120, 120) },
	UnreliableRemoteEvent = { "URE", Color3.fromRGB(255, 145, 110) },
	RemoteFunction = { "RFN", Color3.fromRGB(255, 155, 95) },
	BindableEvent = { "BEV", Color3.fromRGB(230, 160, 120) },
	BindableFunction = { "BFN", Color3.fromRGB(230, 160, 120) },
	ModuleScript = { "MODS", Color3.fromRGB(190, 140, 255) },
	LocalScript = { "LSCR", Color3.fromRGB(120, 175, 255) },
	Script = { "SCR", Color3.fromRGB(130, 225, 165) },
	ProximityPrompt = { "PRM", Color3.fromRGB(255, 220, 95) },
	ClickDetector = { "CLK", Color3.fromRGB(255, 220, 95) },
	Humanoid = { "HUM", Color3.fromRGB(105, 235, 175) },
	ScreenGui = { "GUI", Color3.fromRGB(115, 225, 235) },
	Frame = { "FRM", Color3.fromRGB(145, 205, 225) },
	ScrollingFrame = { "SCRF", Color3.fromRGB(145, 205, 225) },
	TextLabel = { "TXT", Color3.fromRGB(175, 215, 235) },
	TextButton = { "BTN", Color3.fromRGB(175, 215, 235) },
	TextBox = { "BOX", Color3.fromRGB(175, 215, 235) },
	ImageLabel = { "IMG", Color3.fromRGB(175, 215, 235) },
	ImageButton = { "IBT", Color3.fromRGB(175, 215, 235) },
	BillboardGui = { "BBG", Color3.fromRGB(115, 225, 235) },
	Highlight = { "HL", Color3.fromRGB(255, 210, 110) },
	StringValue = { "STR", Color3.fromRGB(220, 185, 255) },
	NumberValue = { "NUM", Color3.fromRGB(220, 185, 255) },
	IntValue = { "INT", Color3.fromRGB(220, 185, 255) },
	BoolValue = { "BOL", Color3.fromRGB(220, 185, 255) },
	ObjectValue = { "OBJV", Color3.fromRGB(220, 185, 255) },
	Sound = { "SFX", Color3.fromRGB(255, 165, 210) },
	Workspace = { "WKS", Color3.fromRGB(95, 210, 160) },
	Players = { "PLR", Color3.fromRGB(95, 210, 160) },
	ReplicatedStorage = { "RS", Color3.fromRGB(95, 210, 160) },
	Lighting = { "LGT", Color3.fromRGB(95, 210, 160) },
	CoreGui = { "CORE", Color3.fromRGB(95, 210, 160) },
	PlayerGui = { "PGUI", Color3.fromRGB(115, 225, 235) },
}

local INSERT_CLASSES = {
	"Folder", "Model", "Part", "LocalScript", "ModuleScript",
	"StringValue", "NumberValue", "BoolValue", "ObjectValue",
	"Highlight", "PointLight", "BillboardGui", "ScreenGui",
	"Frame", "TextLabel", "ProximityPrompt", "ClickDetector",
}

local SIGNAL_NAMES = {
	"Changed", "ChildAdded", "ChildRemoved", "DescendantAdded",
	"Activated", "MouseButton1Click", "MouseButton2Click", "FocusLost",
	"Touched", "TouchEnded", "Triggered", "PromptShown", "PromptHidden",
	"MouseClick", "OnClientEvent", "Heartbeat", "RenderStepped", "Stepped",
	"Died", "CharacterAdded", "PlayerAdded", "PlayerRemoving", "Equipped",
}

-- Expanded MoonDex-style property set across Instance, BasePart, Model, Humanoid, GUI, Lights, Prompts, Sound, Camera
local INSPECT_PROPS = {
	{ name = "Name", edit = "string" },
	{ name = "ClassName", edit = nil },
	{ name = "Parent", edit = nil },
	{ name = "Archivable", edit = "boolean" },
	{ name = "Position", edit = "Vector3" },
	{ name = "Orientation", edit = "Vector3" },
	{ name = "Rotation", edit = "Vector3" },
	{ name = "Size", edit = "Vector3" },
	{ name = "CFrame", edit = nil },
	{ name = "Anchored", edit = "boolean" },
	{ name = "CanCollide", edit = "boolean" },
	{ name = "CanTouch", edit = "boolean" },
	{ name = "CanQuery", edit = "boolean" },
	{ name = "Massless", edit = "boolean" },
	{ name = "Locked", edit = "boolean" },
	{ name = "CastShadow", edit = "boolean" },
	{ name = "Transparency", edit = "number" },
	{ name = "Reflectance", edit = "number" },
	{ name = "Color", edit = "Color3" },
	{ name = "BrickColor", edit = "BrickColor" },
	{ name = "Material", edit = "EnumItem" },
	{ name = "Shape", edit = "EnumItem" },
	{ name = "MeshId", edit = "string" },
	{ name = "TextureID", edit = "string" },
	{ name = "PrimaryPart", edit = nil },
	{ name = "WorldPivot", edit = nil },
	{ name = "Scale", edit = "number" },
	{ name = "WalkSpeed", edit = "number" },
	{ name = "JumpPower", edit = "number" },
	{ name = "JumpHeight", edit = "number" },
	{ name = "UseJumpPower", edit = "boolean" },
	{ name = "Health", edit = "number" },
	{ name = "MaxHealth", edit = "number" },
	{ name = "HipHeight", edit = "number" },
	{ name = "Sit", edit = "boolean" },
	{ name = "PlatformStand", edit = "boolean" },
	{ name = "AutoRotate", edit = "boolean" },
	{ name = "SeatPart", edit = nil },
	{ name = "Occupant", edit = nil },
	{ name = "Value", edit = "auto" },
	{ name = "Text", edit = "string" },
	{ name = "PlaceholderText", edit = "string" },
	{ name = "TextColor3", edit = "Color3" },
	{ name = "TextSize", edit = "number" },
	{ name = "TextScaled", edit = "boolean" },
	{ name = "TextWrapped", edit = "boolean" },
	{ name = "BackgroundColor3", edit = "Color3" },
	{ name = "BackgroundTransparency", edit = "number" },
	{ name = "BorderSizePixel", edit = "number" },
	{ name = "Visible", edit = "boolean" },
	{ name = "Enabled", edit = "boolean" },
	{ name = "Active", edit = "boolean" },
	{ name = "Selectable", edit = "boolean" },
	{ name = "ZIndex", edit = "number" },
	{ name = "DisplayOrder", edit = "number" },
	{ name = "ResetOnSpawn", edit = "boolean" },
	{ name = "AlwaysOnTop", edit = "boolean" },
	{ name = "AnchorPoint", edit = "Vector2" },
	{ name = "AbsolutePosition", edit = nil },
	{ name = "AbsoluteSize", edit = nil },
	{ name = "CanvasSize", edit = "UDim2" },
	{ name = "Image", edit = "string" },
	{ name = "ImageColor3", edit = "Color3" },
	{ name = "ImageTransparency", edit = "number" },
	{ name = "HoldDuration", edit = "number" },
	{ name = "ActionText", edit = "string" },
	{ name = "ObjectText", edit = "string" },
	{ name = "KeyboardKeyCode", edit = "EnumItem" },
	{ name = "MaxActivationDistance", edit = "number" },
	{ name = "RequiresLineOfSight", edit = "boolean" },
	{ name = "Exclusivity", edit = "EnumItem" },
	{ name = "SoundId", edit = "string" },
	{ name = "Volume", edit = "number" },
	{ name = "PlaybackSpeed", edit = "number" },
	{ name = "Playing", edit = "boolean" },
	{ name = "Looped", edit = "boolean" },
	{ name = "AnimationId", edit = "string" },
	{ name = "Brightness", edit = "number" },
	{ name = "Range", edit = "number" },
	{ name = "ClockTime", edit = "number" },
	{ name = "FogStart", edit = "number" },
	{ name = "FogEnd", edit = "number" },
	{ name = "GlobalShadows", edit = "boolean" },
	{ name = "Ambient", edit = "Color3" },
	{ name = "OutdoorAmbient", edit = "Color3" },
	{ name = "FieldOfView", edit = "number" },
	{ name = "CameraType", edit = "EnumItem" },
	{ name = "CameraSubject", edit = nil },
	{ name = "Gravity", edit = "number" },
	{ name = "FillColor", edit = "Color3" },
	{ name = "OutlineColor", edit = "Color3" },
	{ name = "FillTransparency", edit = "number" },
	{ name = "OutlineTransparency", edit = "number" },
	{ name = "Rate", edit = "number" },
}

local Explorer = {
	Library = nil,
	Options = nil,
	Toggles = nil,
	espContainer = nil,
	player = nil,
	unloadBound = false,
}

local state = {
	gui = nil,
	window = nil,
	minimized = false,
	normalHeight = 490,
	rootFilter = "All",
	searchText = "",
	searchToken = 0,
	searchResults = nil,
	propFilter = "",
	scriptFind = "",
	selected = nil,
	clipboard = nil,
	cutSource = nil,
	subTab = "Properties",
	newAttrType = "string",
	scriptOutput = "-- Select a ModuleScript, LocalScript, or Remote to inspect.",
	remoteArgs = '"Test", 1',
	pick3D = false,
	hoverTarget = nil,
	hoverBox = nil,
	deleteArmAt = 0,
	clearArmAt = 0,
	syncingToggle = false,
	expanded = setmetatable({}, { __mode = "k" }),
	highlight = nil,
	selBox = nil,
	conns = {},
	ui = {},
}

local function notify(msg, dur)
	if Explorer.Library and type(Explorer.Library.Notify) == "function" then
		Explorer.Library:Notify(tostring(msg), dur or 3)
	end
end

local function schemeColor(key, fallback)
	local lib = Explorer.Library
	if lib and lib.Scheme and lib.Scheme[key] ~= nil then
		return lib.Scheme[key]
	end
	return fallback
end

local function schemeFont()
	return schemeColor("Font", Font.fromEnum(Enum.Font.GothamMedium))
end

local function addConn(conn)
	if conn then
		table.insert(state.conns, conn)
	end
	return conn
end

local function getLocalPlayer()
	return Explorer.player or Players.LocalPlayer
end

local function copyToClipboard(str, label)
	local fn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
	if fn then
		local ok = pcall(fn, tostring(str))
		if ok then
			notify("Copied " .. (label or "text"), 2.5)
			return true
		end
	end
	notify((label or "Text") .. ": " .. tostring(str), 4)
	return false
end

local function formatIdentifier(name)
	if name:match("^[A-Za-z_][A-Za-z0-9_]*$") then
		return "." .. name
	end
	return string.format("[%q]", name)
end

function Explorer.GetLuauPath(inst)
	if not inst or not inst.Parent then
		return inst == game and "game" or ("nil." .. tostring(inst and inst.Name or "nil"))
	end
	if inst == workspace then
		return "workspace"
	end
	local chain = {}
	local cur = inst
	while cur and cur.Parent and cur.Parent ~= game do
		table.insert(chain, 1, cur)
		cur = cur.Parent
	end
	local rootExpr
	if cur == workspace then
		rootExpr = "workspace"
	elseif cur and cur.Parent == game then
		local lp = getLocalPlayer()
		if cur == Players and #chain >= 1 and chain[1] == lp then
			table.remove(chain, 1)
			rootExpr = 'game:GetService("Players").LocalPlayer'
		else
			rootExpr = string.format('game:GetService(%q)', cur.ClassName)
		end
	else
		return tostring(inst:GetFullName())
	end
	for _, node in ipairs(chain) do
		rootExpr ..= formatIdentifier(node.Name)
	end
	return rootExpr
end

local function fmtValue(val)
	local t = typeof(val)
	if t == "string" then
		return #val > 140 and (val:sub(1, 140) .. "...") or val
	elseif t == "Instance" then
		return Explorer.GetLuauPath(val)
	elseif t == "Vector3" then
		return string.format("%.2f, %.2f, %.2f", val.X, val.Y, val.Z)
	elseif t == "Vector2" then
		return string.format("%.2f, %.2f", val.X, val.Y)
	elseif t == "UDim2" then
		return string.format("%.2f, %d, %.2f, %d", val.X.Scale, val.X.Offset, val.Y.Scale, val.Y.Offset)
	elseif t == "CFrame" then
		local p = val.Position
		return string.format("Pos(%.2f, %.2f, %.2f)", p.X, p.Y, p.Z)
	elseif t == "Color3" then
		return string.format("%d, %d, %d", math.floor(val.R * 255 + 0.5), math.floor(val.G * 255 + 0.5), math.floor(val.B * 255 + 0.5))
	elseif t == "EnumItem" then
		return val.Name
	elseif t == "number" then
		return string.format("%.4g", val)
	end
	return tostring(val)
end

local function dumpTable(value, depth, seen, lines)
	depth = depth or 0
	seen = seen or {}
	lines = lines or {}
	if #lines >= 450 then
		return lines
	end
	local indent = string.rep("  ", depth)
	if type(value) ~= "table" then
		table.insert(lines, indent .. fmtValue(value))
		return lines
	end
	if seen[value] then
		table.insert(lines, indent .. "<cycle>")
		return lines
	end
	seen[value] = true
	if depth >= 4 then
		table.insert(lines, indent .. "{ ... }")
		return lines
	end
	local keys = {}
	for k in pairs(value) do
		table.insert(keys, k)
	end
	table.sort(keys, function(a, b)
		return tostring(a) < tostring(b)
	end)
	for _, k in ipairs(keys) do
		if #lines >= 450 then
			table.insert(lines, indent .. "... (truncated at 450 lines)")
			break
		end
		local v = value[k]
		local keyStr = string.format("[%s]", type(k) == "string" and string.format("%q", k) or tostring(k))
		if type(v) == "table" then
			table.insert(lines, string.format("%s%s = {", indent, keyStr))
			dumpTable(v, depth + 1, seen, lines)
			table.insert(lines, indent .. "}")
		elseif type(v) == "string" then
			table.insert(lines, string.format("%s%s = %q", indent, keyStr, #v > 200 and (v:sub(1, 200) .. "...") or v))
		else
			table.insert(lines, string.format("%s%s = %s", indent, keyStr, fmtValue(v)))
		end
	end
	return lines
end

local function parseRichEdit(raw, editMode, currentVal)
	raw = tostring(raw or ""):match("^%s*(.-)%s*$")
	if editMode == "boolean" then
		local l = raw:lower()
		if l == "true" or l == "1" or l == "on" then return true, true end
		if l == "false" or l == "0" or l == "off" then return true, false end
		return false, "Use true or false"
	elseif editMode == "number" then
		local n = tonumber(raw)
		if n then return true, n end
		return false, "Invalid number"
	elseif editMode == "Vector3" then
		local x, y, z = raw:match("^%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*$")
		if x and y and z then
			return true, Vector3.new(tonumber(x), tonumber(y), tonumber(z))
		end
		return false, "Format: x, y, z"
	elseif editMode == "Vector2" then
		local x, y = raw:match("^%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*$")
		if x and y then
			return true, Vector2.new(tonumber(x), tonumber(y))
		end
		return false, "Format: x, y"
	elseif editMode == "UDim2" then
		local a, b, c, d = raw:match("^%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*$")
		if a and b and c and d then
			return true, UDim2.new(tonumber(a), tonumber(b), tonumber(c), tonumber(d))
		end
		return false, "Format: xs, xo, ys, yo"
	elseif editMode == "Color3" then
		local hex = raw:match("^#?([0-9a-fA-F]{6})$")
		if hex then
			return true, Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
		end
		local r, g, b = raw:match("^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*$")
		if r and g and b then
			return true, Color3.fromRGB(math.clamp(tonumber(r), 0, 255), math.clamp(tonumber(g), 0, 255), math.clamp(tonumber(b), 0, 255))
		end
		return false, "Format: r, g, b or #RRGGBB"
	elseif editMode == "BrickColor" then
		local ok, bc = pcall(BrickColor.new, raw)
		if ok and bc then return true, bc end
		return false, "Invalid BrickColor"
	elseif editMode == "EnumItem" and typeof(currentVal) == "EnumItem" then
		local ok, item = pcall(function() return currentVal.EnumType[raw] end)
		if ok and item then return true, item end
		return false, "Invalid " .. tostring(currentVal.EnumType) .. " item"
	end
	return true, raw
end

local function parseRemoteArgs(raw)
	raw = tostring(raw or ""):match("^%s*(.-)%s*$")
	if raw == "" then
		return true, {}
	end
	local loader = loadstring
	if type(loader) ~= "function" then
		return false, "Executor lacks loadstring"
	end
	local fn, err = loader("return " .. raw)
	if not fn then
		return false, tostring(err)
	end
	local packed = table.pack(pcall(fn))
	if not packed[1] then
		return false, tostring(packed[2])
	end
	local args = { n = packed.n - 1 }
	for i = 2, packed.n do
		args[i - 1] = packed[i]
	end
	return true, args
end

local function getRoots()
	local filter = state.rootFilter
	local lp = getLocalPlayer()
	local pGui = lp and lp:FindFirstChild("PlayerGui")
	if filter == "Workspace" then
		return { workspace }
	elseif filter == "RepStorage" then
		return { ReplicatedStorage }
	elseif filter == "Players" then
		return { Players }
	elseif filter == "PlayerGui" then
		return pGui and { pGui } or {}
	elseif filter == "Lighting" then
		return { Lighting }
	elseif filter == "CoreGui" then
		return { CoreGui }
	elseif filter == "Nil" then
		if type(getnilinstances) == "function" then
			local ok, list = pcall(getnilinstances)
			if ok and type(list) == "table" then
				return list
			end
		end
		return {}
	end
	local roots = {
		workspace,
		Players,
		ReplicatedStorage,
		Lighting,
		game:GetService("ReplicatedFirst"),
		game:GetService("StarterGui"),
		game:GetService("StarterPack"),
		game:GetService("StarterPlayer"),
		game:GetService("Teams"),
		game:GetService("SoundService"),
	}
	if pGui then
		table.insert(roots, pGui)
	end
	return roots
end

local function getBadgeFor(inst)
	local b = CLASS_BADGES[inst.ClassName]
	if b then
		return b[1], b[2]
	end
	if inst:IsA("BasePart") then
		return "PRT", Color3.fromRGB(150, 215, 140)
	elseif inst:IsA("GuiObject") then
		return "UI", Color3.fromRGB(165, 210, 235)
	elseif inst:IsA("ValueBase") then
		return "VAL", Color3.fromRGB(220, 185, 255)
	end
	return "OBJ", Color3.fromRGB(175, 180, 195)
end

local function clearChildren(frame)
	for _, ch in ipairs(frame:GetChildren()) do
		if not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") then
			ch:Destroy()
		end
	end
end

local function createButton(parent, text, size, pos, bg, fn)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = pos or UDim2.new()
	b.BackgroundColor3 = bg or schemeColor("MainColor", Color3.fromRGB(32, 31, 40))
	b.BackgroundTransparency = bg and 0.18 or 0.36
	b.BorderSizePixel = 0
	b.Text = text
	b.FontFace = schemeFont()
	b.TextSize = 11
	b.TextColor3 = schemeColor("FontColor", Color3.new(1, 1, 1))
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local rim = Instance.new("UIStroke")
	rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rim.Color = Color3.new(1, 1, 1)
	rim.Thickness = 1
	rim.Transparency = 0.82
	rim.Parent = b
	if fn then
		b.MouseButton1Click:Connect(fn)
	end
	return b
end

local function makeRowButton(parent, h)
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, -4, 0, h)
	row.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(28, 27, 36))
	row.BackgroundTransparency = 0.48
	row.BorderSizePixel = 0
	row.AutoButtonColor = false
	row.Text = ""
	row.Parent = parent
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
	return row
end

local function getTargetPosition(inst)
	if not inst then return nil end
	if inst:IsA("BasePart") then
		return inst.CFrame
	elseif inst:IsA("Model") then
		local ok, piv = pcall(function() return inst:GetPivot() end)
		return ok and piv or nil
	elseif inst:IsA("Attachment") then
		return CFrame.new(inst.WorldPosition)
	elseif inst.Parent and (inst.Parent:IsA("BasePart") or inst.Parent:IsA("Model")) then
		return getTargetPosition(inst.Parent)
	end
	return nil
end

function Explorer.ClearHighlight()
	if state.highlight then
		pcall(function() state.highlight:Destroy() end)
		state.highlight = nil
	end
	if state.selBox then
		pcall(function() state.selBox:Destroy() end)
		state.selBox = nil
	end
end

local function clearHoverBox()
	state.hoverTarget = nil
	if state.hoverBox then
		pcall(function() state.hoverBox:Destroy() end)
		state.hoverBox = nil
	end
end

local function setPick3D(on)
	state.pick3D = on == true
	if not state.pick3D then
		clearHoverBox()
	else
		notify("Pick 3D ON: Click any 3D object (Shift+Click selects Model, Right-Click cancels)", 4)
	end
	local btn = state.ui.pickBtn
	if btn then
		btn.BackgroundColor3 = state.pick3D
			and schemeColor("AccentColor", Color3.fromRGB(110, 175, 255))
			or schemeColor("BackgroundColor", Color3.fromRGB(30, 30, 38))
		btn.TextColor3 = state.pick3D and Color3.new(0.08, 0.08, 0.1) or schemeColor("FontColor", Color3.new(1, 1, 1))
	end
end

function Explorer.TogglePick3D()
	if not Explorer.IsOpen() then
		Explorer.Open()
	end
	setPick3D(not state.pick3D)
end

local function highlightInstance(inst)
	if not inst or not inst.Parent then
		return
	end
	if (state.highlight and state.highlight.Adornee == inst) or (state.selBox and state.selBox.Adornee == inst) then
		Explorer.ClearHighlight()
		notify("Cleared 3D highlight", 2)
		return
	end
	Explorer.ClearHighlight()
	local parent = Explorer.espContainer or CoreGui
	if inst:IsA("BasePart") or inst:IsA("Model") then
		local hl = Instance.new("Highlight")
		hl.Name = "__AllainExplorerHL"
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillColor = schemeColor("AccentColor", Color3.fromRGB(110, 175, 255))
		hl.OutlineColor = Color3.new(1, 1, 1)
		hl.FillTransparency = 0.72
		hl.OutlineTransparency = 0
		hl.Adornee = inst
		hl.Parent = parent
		state.highlight = hl

		local sb = Instance.new("SelectionBox")
		sb.Name = "__AllainExplorerSB"
		sb.LineThickness = 0.05
		sb.Color3 = schemeColor("AccentColor", Color3.fromRGB(110, 175, 255))
		sb.Adornee = inst
		sb.Parent = parent
		state.selBox = sb
		notify("Highlighted " .. inst.Name, 2)
	else
		notify("Highlight supports BasePart or Model instances", 2.5)
	end
end

local function teleportToInstance(inst)
	local lp = getLocalPlayer()
	local root = lp and lp.Character and (lp.Character:FindFirstChild("HumanoidRootPart") or lp.Character.PrimaryPart)
	if not root then
		notify("LocalPlayer character not found", 3)
		return
	end
	local cf = getTargetPosition(inst)
	if not cf then
		notify("No 3D position found for " .. (inst and inst.Name or "target"), 3)
		return
	end
	root.CFrame = cf + Vector3.new(0, 4, 0)
	notify("Teleported to " .. inst.Name, 2.5)
end

local function triggerInstance(inst)
	if not inst then return end
	if inst:IsA("ProximityPrompt") then
		if fireproximityprompt then
			pcall(fireproximityprompt, inst)
			notify("Fired ProximityPrompt: " .. inst.Name, 2)
		else
			notify("Executor lacks fireproximityprompt", 3)
		end
	elseif inst:IsA("ClickDetector") then
		if fireclickdetector then
			pcall(fireclickdetector, inst)
			notify("Fired ClickDetector: " .. inst.Name, 2)
		else
			notify("Executor lacks fireclickdetector", 3)
		end
	elseif inst:IsA("BasePart") then
		local lp = getLocalPlayer()
		local root = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if firetouchinterest and root then
			pcall(function()
				firetouchinterest(root, inst, 0)
				task.wait(0.05)
				firetouchinterest(root, inst, 1)
			end)
			notify("Fired TouchInterest on " .. inst.Name, 2)
		else
			notify("No prompt/clickdetector (or firetouchinterest unavailable)", 3)
		end
	else
		notify("Select a ProximityPrompt, ClickDetector, or BasePart", 3)
	end
end

local refreshTree
local refreshInspector

local function inspectScriptOrModule(inst, mode)
	if not inst then return end
	if mode == "require" or (mode == "auto" and inst:IsA("ModuleScript")) then
		if not inst:IsA("ModuleScript") then
			state.scriptOutput = "-- Select a ModuleScript to require."
		else
			local ok, res = pcall(require, inst)
			if not ok then
				state.scriptOutput = "-- require failed:\n" .. tostring(res)
			elseif type(res) == "table" then
				local lines = { "-- require(" .. Explorer.GetLuauPath(inst) .. ")" }
				dumpTable(res, 0, {}, lines)
				state.scriptOutput = table.concat(lines, "\n")
			else
				state.scriptOutput = "-- returned (" .. typeof(res) .. "):\n" .. fmtValue(res)
			end
		end
	else
		if not (inst:IsA("LocalScript") or inst:IsA("ModuleScript") or inst:IsA("Script")) then
			state.scriptOutput = "-- Select a LocalScript or ModuleScript to inspect."
		elseif type(decompile) == "function" then
			state.scriptOutput = "-- Decompiling " .. inst.Name .. "..."
			state.subTab = "Script"
			refreshInspector()
			task.spawn(function()
				local ok, src = pcall(decompile, inst)
				state.scriptOutput = ok and tostring(src) or ("-- Decompile failed:\n" .. tostring(src))
				if state.selected == inst then
					refreshInspector()
				end
			end)
			return
		elseif type(getscriptbytecode) == "function" then
			local ok, bc = pcall(getscriptbytecode, inst)
			state.scriptOutput = ok
				and string.format("-- Executor lacks decompile(). Bytecode size: %d bytes", #(tostring(bc or "")))
				or ("-- Bytecode check failed: " .. tostring(bc))
		else
			state.scriptOutput = "-- Executor does not expose decompile() for " .. inst.Name .. "."
		end
	end
	state.subTab = "Script"
	refreshInspector()
end

local function closePopups()
	if state.ui.ctxMenu then
		state.ui.ctxMenu.Visible = false
	end
	if state.ui.insertMenu then
		state.ui.insertMenu.Visible = false
	end
end

local function renderPropertiesTab(inst, addKVRow)
	local filter = state.propFilter:lower():match("^%s*(.-)%s*$")
	local shown = 0
	for _, spec in ipairs(INSPECT_PROPS) do
		if filter == "" or spec.name:lower():find(filter, 1, true) then
			local okProp, val = pcall(function() return inst[spec.name] end)
			if okProp then
				shown += 1
				local editMode = spec.edit
				if editMode == "auto" then
					local vt = typeof(val)
					editMode = (vt == "boolean" or vt == "number" or vt == "string") and vt or nil
				end
				addKVRow(spec.name, fmtValue(val), editMode, editMode and function(raw)
					local okP, parsedVal = parseRichEdit(raw, editMode, val)
					if not okP then
						return false, parsedVal
					end
					local setOk, setErr = pcall(function()
						inst[spec.name] = parsedVal
					end)
					if not setOk then
						return false, tostring(setErr)
					end
					notify("Updated " .. spec.name, 2)
					return true
				end or nil)
			end
		end
	end
	if shown == 0 then
		addKVRow("(no match)", "Clear Property filter to view all", nil)
	end
end

local function renderAttributesTab(inst, addKVRow)
	local ui = state.ui
	-- Compact "+ Add Attribute" bar inside propScroll
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -6, 0, 26)
	bar.BackgroundColor3 = schemeColor("BackgroundColor", Color3.fromRGB(24, 26, 34))
	bar.BorderSizePixel = 0
	bar.Parent = ui.propScroll
	Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 4)

	local nameBox = Instance.new("TextBox")
	nameBox.Size = UDim2.new(0.32, -4, 1, -4)
	nameBox.Position = UDim2.fromOffset(4, 2)
	nameBox.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(16, 16, 20))
	nameBox.BorderSizePixel = 0
	nameBox.Text = ""
	nameBox.PlaceholderText = "Attr Name"
	nameBox.FontFace = schemeFont()
	nameBox.TextSize = 11
	nameBox.TextColor3 = schemeColor("FontColor", Color3.new(1, 1, 1))
	nameBox.PlaceholderColor3 = Color3.fromRGB(125, 132, 145)
	nameBox.ClearTextOnFocus = false
	nameBox.Parent = bar
	Instance.new("UICorner", nameBox).CornerRadius = UDim.new(0, 3)

	local valBox = Instance.new("TextBox")
	valBox.Size = UDim2.new(0.32, -4, 1, -4)
	valBox.Position = UDim2.new(0.32, 2, 0, 2)
	valBox.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(16, 16, 20))
	valBox.BorderSizePixel = 0
	valBox.Text = ""
	valBox.PlaceholderText = "Value"
	valBox.FontFace = schemeFont()
	valBox.TextSize = 11
	valBox.TextColor3 = schemeColor("FontColor", Color3.new(1, 1, 1))
	valBox.PlaceholderColor3 = Color3.fromRGB(125, 132, 145)
	valBox.ClearTextOnFocus = false
	valBox.Parent = bar
	Instance.new("UICorner", valBox).CornerRadius = UDim.new(0, 3)

	local typeBtn
	typeBtn = createButton(bar, state.newAttrType:sub(1, 3):upper(), UDim2.new(0.16, -4, 1, -4), UDim2.new(0.64, 2, 0, 2), nil, function()
		if state.newAttrType == "string" then
			state.newAttrType = "number"
		elseif state.newAttrType == "number" then
			state.newAttrType = "boolean"
		else
			state.newAttrType = "string"
		end
		typeBtn.Text = state.newAttrType:sub(1, 3):upper()
	end)

	createButton(bar, "+ Add", UDim2.new(0.20, -6, 1, -4), UDim2.new(0.80, 2, 0, 2), schemeColor("AccentColor", Color3.fromRGB(75, 135, 220)), function()
		local aName = nameBox.Text:match("^%s*(.-)%s*$")
		if aName == "" then
			notify("Enter an attribute name", 2.5)
			return
		end
		local okP, parsed = parseRichEdit(valBox.Text, state.newAttrType)
		if not okP then
			notify(parsed, 2.5)
			return
		end
		pcall(function() inst:SetAttribute(aName, parsed) end)
		notify("Set attribute " .. aName, 2)
		refreshInspector()
	end)

	local okAttrs, attrs = pcall(function() return inst:GetAttributes() end)
	local keys = {}
	if okAttrs and type(attrs) == "table" then
		for k in pairs(attrs) do table.insert(keys, k) end
	end
	table.sort(keys)
	if #keys == 0 then
		addKVRow("(none)", "No attributes on this instance", nil)
	else
		for _, k in ipairs(keys) do
			local v = attrs[k]
			local vt = typeof(v)
			local editMode = (vt == "string" or vt == "number" or vt == "boolean") and vt or nil
			addKVRow(k .. " (" .. vt .. ")", fmtValue(v), editMode, editMode and function(raw)
				local okP, newV = parseRichEdit(raw, vt)
				if not okP then return false, newV end
				pcall(function() inst:SetAttribute(k, newV) end)
				notify("Set attribute " .. k, 2)
				return true
			end or nil, function()
				return tostring(v)
			end, function()
				pcall(function() inst:SetAttribute(k, nil) end)
				notify("Removed attribute " .. k, 2)
				refreshInspector()
			end)
		end
	end
	return 29
end

local function renderTagsTab(inst, addKVRow)
	local ui = state.ui
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -6, 0, 26)
	bar.BackgroundColor3 = schemeColor("BackgroundColor", Color3.fromRGB(24, 26, 34))
	bar.BorderSizePixel = 0
	bar.Parent = ui.propScroll
	Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 4)

	local tagBox = Instance.new("TextBox")
	tagBox.Size = UDim2.new(0.75, -6, 1, -4)
	tagBox.Position = UDim2.fromOffset(4, 2)
	tagBox.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(16, 16, 20))
	tagBox.BorderSizePixel = 0
	tagBox.Text = ""
	tagBox.PlaceholderText = "Add CollectionService tag..."
	tagBox.FontFace = schemeFont()
	tagBox.TextSize = 11
	tagBox.TextColor3 = schemeColor("FontColor", Color3.new(1, 1, 1))
	tagBox.PlaceholderColor3 = Color3.fromRGB(125, 132, 145)
	tagBox.ClearTextOnFocus = false
	tagBox.Parent = bar
	Instance.new("UICorner", tagBox).CornerRadius = UDim.new(0, 3)

	createButton(bar, "+ Add Tag", UDim2.new(0.25, -6, 1, -4), UDim2.new(0.75, 2, 0, 2), schemeColor("AccentColor", Color3.fromRGB(75, 135, 220)), function()
		local tName = tagBox.Text:match("^%s*(.-)%s*$")
		if tName == "" then return end
		pcall(function() CollectionService:AddTag(inst, tName) end)
		notify("Added tag '" .. tName .. "'", 2)
		refreshInspector()
	end)

	local okTags, tags = pcall(function() return CollectionService:GetTags(inst) end)
	if okTags and type(tags) == "table" and #tags > 0 then
		table.sort(tags)
		for _, tagName in ipairs(tags) do
			addKVRow("Tag", tagName, nil, nil, function() return tagName end, function()
				pcall(function() CollectionService:RemoveTag(inst, tagName) end)
				notify("Removed tag '" .. tagName .. "'", 2)
				refreshInspector()
			end)
		end
	else
		addKVRow("Tags", "(none)", nil)
	end

	local okCh, children = pcall(function() return inst:GetChildren() end)
	if okCh and type(children) == "table" then
		local counts, cKeys = {}, {}
		for _, ch in ipairs(children) do
			counts[ch.ClassName] = (counts[ch.ClassName] or 0) + 1
		end
		for k in pairs(counts) do table.insert(cKeys, k) end
		table.sort(cKeys)
		addKVRow("Total Children", tostring(#children), nil)
		for _, k in ipairs(cKeys) do
			addKVRow("Child Class", string.format("%s x%d", k, counts[k]), nil)
		end
	end
	return 29
end

local function renderSignalsTab(inst, addKVRow)
	if type(getconnections) ~= "function" then
		addKVRow("Signals", "Executor lacks getconnections()", nil)
		return
	end
	local totalShown = 0
	for _, sigName in ipairs(SIGNAL_NAMES) do
		local okSig, sig = pcall(function() return inst[sigName] end)
		if okSig and typeof(sig) == "RBXScriptSignal" then
			local okConns, list = pcall(getconnections, sig)
			if okConns and type(list) == "table" and #list > 0 then
				for idx, conn in ipairs(list) do
					totalShown += 1
					local en = conn.Enabled ~= false
					addKVRow(
						string.format("%s #%d", sigName, idx),
						en and "Enabled" or "Disabled",
						"boolean",
						function()
							local okT = pcall(function()
								if en and conn.Disable then conn:Disable() elseif not en and conn.Enable then conn:Enable() end
							end)
							if not okT then return false, "Toggle failed" end
							return true
						end
					)
				end
			end
		end
	end
	if totalShown == 0 then
		addKVRow("Signals", "No active script connections found on common events", nil)
	end
end

refreshInspector = function()
	local inst = state.selected
	local ui = state.ui
	if not ui.propScroll or not state.gui then
		return
	end

	if inst and not inst.Parent and inst ~= game and state.rootFilter ~= "Nil" then
		state.selected = nil
		inst = nil
	end

	local isScriptTab = (state.subTab == "Script")
	ui.propFilterBox.Visible = (state.subTab == "Properties")
	ui.propScroll.Size = (state.subTab == "Properties")
		and UDim2.new(1, -12, 1, -132)
		or UDim2.new(1, -12, 1, -106)
	ui.propScroll.Position = (state.subTab == "Properties")
		and UDim2.fromOffset(6, 128)
		or UDim2.fromOffset(6, 102)
	ui.propScroll.Visible = not isScriptTab
	ui.scriptFrame.Visible = isScriptTab

	for name, btn in pairs(ui.subTabBtns) do
		local active = (name == state.subTab)
		btn.BackgroundColor3 = active and schemeColor("AccentColor", Color3.fromRGB(110, 175, 255))
			or schemeColor("BackgroundColor", Color3.fromRGB(28, 28, 34))
		btn.TextColor3 = active and Color3.new(0.08, 0.08, 0.1) or schemeColor("FontColor", Color3.new(1, 1, 1))
	end

	if not inst then
		ui.selTitle.Text = "Nothing selected"
		ui.selPath.Text = "Click any item in the tree (Right-Click for actions)"
		clearChildren(ui.propScroll)
		ui.propScroll.CanvasSize = UDim2.fromOffset(0, 0)
		ui.scriptBox.Text = state.scriptOutput
		return
	end

	ui.selTitle.Text = string.format("%s  [%s]", inst.Name, inst.ClassName)
	ui.selPath.Text = Explorer.GetLuauPath(inst)

	if isScriptTab then
		local isRemote = inst:IsA("RemoteEvent") or inst:IsA("UnreliableRemoteEvent") or inst:IsA("RemoteFunction")
		ui.remoteBar.Visible = isRemote
		ui.scriptScroll.Size = isRemote and UDim2.new(1, 0, 1, -82) or UDim2.new(1, 0, 1, -54)
		ui.scriptScroll.Position = isRemote and UDim2.fromOffset(0, 80) or UDim2.fromOffset(0, 52)

		local textToShow = state.scriptOutput
		local findQ = state.scriptFind:lower():match("^%s*(.-)%s*$")
		if findQ ~= "" then
			local matched, n = {}, 0
			for line in state.scriptOutput:gmatch("([^\n]*)\n?") do
				if line ~= "" and line:lower():find(findQ, 1, true) then
					n += 1
					table.insert(matched, line)
					if n >= 200 then break end
				end
			end
			textToShow = string.format("-- Filter '%s': %d matching line(s)\n%s", state.scriptFind, n, table.concat(matched, "\n"))
		end
		ui.scriptBox.Text = textToShow
		local lineCount = 1
		for _ in textToShow:gmatch("\n") do lineCount += 1 end
		local contentH = math.max(120, lineCount * 15 + 18)
		ui.scriptBox.Size = UDim2.new(1, -12, 0, contentH)
		ui.scriptScroll.CanvasSize = UDim2.fromOffset(0, contentH + 8)
		return
	end

	clearChildren(ui.propScroll)
	local rowsY = 0
	local function addKVRow(keyText, valText, editMode, onApply, onCopy, onDelete)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 24)
		row.BackgroundColor3 = schemeColor("BackgroundColor", Color3.fromRGB(24, 24, 30))
		row.BackgroundTransparency = 0.25
		row.BorderSizePixel = 0
		row.Parent = ui.propScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 4)

		local valW = onDelete and 0.50 or 0.58
		local kLbl = Instance.new("TextButton")
		kLbl.Size = UDim2.new(0.42, -4, 1, 0)
		kLbl.Position = UDim2.fromOffset(6, 0)
		kLbl.BackgroundTransparency = 1
		kLbl.Text = tostring(keyText)
		kLbl.FontFace = schemeFont()
		kLbl.TextSize = 11
		kLbl.TextColor3 = Color3.fromRGB(185, 195, 215)
		kLbl.TextXAlignment = Enum.TextXAlignment.Left
		kLbl.TextTruncate = Enum.TextTruncate.AtEnd
		kLbl.Parent = row
		kLbl.MouseButton1Click:Connect(function()
			copyToClipboard(onCopy and onCopy() or (tostring(keyText) .. " = " .. tostring(valText)), tostring(keyText))
		end)

		if editMode == "boolean" and onApply then
			local isTrue = (tostring(valText):lower() == "true" or tostring(valText):lower() == "enabled")
			local toggleBtn = createButton(
				row,
				tostring(valText),
				UDim2.new(valW, -8, 1, -4),
				UDim2.new(0.42, 2, 0, 2),
				isTrue and Color3.fromRGB(48, 130, 82) or Color3.fromRGB(115, 52, 56),
				function()
					local ok, msg = onApply(isTrue and "false" or "true")
					if ok == false and msg then notify(msg, 3) end
					refreshInspector()
				end
			)
			toggleBtn.TextSize = 11
		elseif editMode and onApply then
			local box = Instance.new("TextBox")
			box.Size = UDim2.new(valW, -8, 1, -4)
			box.Position = UDim2.new(0.42, 2, 0, 2)
			box.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(18, 18, 22))
			box.BorderSizePixel = 0
			box.Text = tostring(valText)
			box.FontFace = schemeFont()
			box.TextSize = 11
			box.TextColor3 = schemeColor("FontColor", Color3.new(1, 1, 1))
			box.TextXAlignment = Enum.TextXAlignment.Left
			box.ClearTextOnFocus = false
			box.Parent = row
			Instance.new("UICorner", box).CornerRadius = UDim.new(0, 3)
			box.FocusLost:Connect(function(enterPressed)
				if enterPressed then
					local ok, msg = onApply(box.Text)
					if ok == false and msg then notify(msg, 3) end
					refreshInspector()
				end
			end)
		else
			local vBtn = Instance.new("TextButton")
			vBtn.Size = UDim2.new(valW, -8, 1, 0)
			vBtn.Position = UDim2.new(0.42, 2, 0, 0)
			vBtn.BackgroundTransparency = 1
			vBtn.Text = tostring(valText)
			vBtn.FontFace = schemeFont()
			vBtn.TextSize = 11
			vBtn.TextColor3 = schemeColor("FontColor", Color3.new(0.92, 0.94, 0.98))
			vBtn.TextXAlignment = Enum.TextXAlignment.Left
			vBtn.TextTruncate = Enum.TextTruncate.AtEnd
			vBtn.Parent = row
			vBtn.MouseButton1Click:Connect(function()
				copyToClipboard(onCopy and onCopy() or valText, tostring(keyText))
			end)
		end

		if onDelete then
			createButton(row, "x", UDim2.new(0.08, -4, 1, -4), UDim2.new(0.92, 0, 0, 2), Color3.fromRGB(125, 48, 52), onDelete)
		end
		rowsY += 27
	end

	if state.subTab == "Properties" then
		renderPropertiesTab(inst, addKVRow)
	elseif state.subTab == "Attributes" then
		rowsY += renderAttributesTab(inst, addKVRow) or 0
	elseif state.subTab == "Tags" then
		rowsY += renderTagsTab(inst, addKVRow) or 0
	elseif state.subTab == "Signals" then
		renderSignalsTab(inst, addKVRow)
	end

	ui.propScroll.CanvasSize = UDim2.fromOffset(0, rowsY + 6)
end

local function openContextMenu(inst, mousePos)
	local menu = state.ui.ctxMenu
	if not menu or not state.gui then return end
	clearChildren(menu)

	local actions = {
		{ "Copy Path", function() copyToClipboard(Explorer.GetLuauPath(inst), "Path") end },
		{ "Select Parent", function()
			if inst.Parent and inst.Parent ~= game then
				Explorer.Select(inst.Parent)
			end
		end },
		{ "Expand Children", function()
			state.expanded[inst] = true
			for _, ch in ipairs(inst:GetChildren()) do
				if #ch:GetChildren() > 0 then state.expanded[ch] = true end
			end
			refreshTree()
		end },
		{ "Collapse Children", function()
			state.expanded[inst] = nil
			for _, ch in ipairs(inst:GetChildren()) do state.expanded[ch] = nil end
			refreshTree()
		end },
		{ "Duplicate", function()
			local ok, cl = pcall(function() return inst:Clone() end)
			if ok and cl then
				cl.Parent = inst.Parent
				Explorer.Select(cl)
				notify("Duplicated " .. inst.Name, 2)
			else
				notify("Cannot clone " .. inst.ClassName, 2.5)
			end
		end },
		{ "Copy Instance", function()
			state.clipboard = inst
			state.cutSource = nil
			notify("Copied " .. inst.Name, 2)
		end },
		{ "Cut Instance", function()
			state.clipboard = inst
			state.cutSource = inst
			notify("Cut " .. inst.Name, 2)
		end },
		{ state.clipboard and ("Paste Into (" .. state.clipboard.Name .. ")") or "Paste Into (empty)", function()
			if not state.clipboard then notify("Clipboard is empty", 2.5); return end
			if state.cutSource == state.clipboard then
				local ok = pcall(function() state.clipboard.Parent = inst end)
				state.cutSource = nil
				if ok then Explorer.Select(state.clipboard); notify("Moved into " .. inst.Name, 2) end
			else
				local ok, cl = pcall(function() return state.clipboard:Clone() end)
				if ok and cl then cl.Parent = inst; Explorer.Select(cl); notify("Pasted into " .. inst.Name, 2) end
			end
		end },
		{ "Insert Object...", function()
			closePopups()
			local im = state.ui.insertMenu
			if im then
				im.Position = menu.Position
				im.Visible = true
			end
		end },
		{ "Rename (focus Name)", function()
			state.selected = inst
			state.subTab = "Properties"
			state.propFilter = "Name"
			if state.ui.propFilterBox then state.ui.propFilterBox.Text = "Name" end
			refreshInspector()
		end },
		{ "Teleport To", function() teleportToInstance(inst) end },
		{ "Highlight 3D", function() highlightInstance(inst) end },
		{ "Inspect / Require / Decompile", function() inspectScriptOrModule(inst, "auto") end },
		{ "Save Instance (saveinstance)", function()
			if type(saveinstance) == "function" then
				task.spawn(function()
					notify("Saving " .. inst.Name .. "...", 3)
					local ok, err = pcall(saveinstance, inst)
					notify(ok and ("Saved " .. inst.Name) or ("saveinstance failed: " .. tostring(err)), 4)
				end)
			else
				notify("Executor does not provide saveinstance()", 3)
			end
		end },
		{ "Clear Children", function()
			if inst == game or inst == workspace then notify("Refusing to clear " .. inst.Name, 3); return end
			local now = os.clock()
			if now - state.clearArmAt > 3 then
				state.clearArmAt = now
				notify("Click Clear Children again within 3s to confirm", 3)
				return
			end
			state.clearArmAt = 0
			pcall(function() inst:ClearAllChildren() end)
			refreshTree()
			refreshInspector()
		end },
		{ "Delete", function()
			if inst == game or inst == workspace then notify("Cannot delete root", 2.5); return end
			local parent = inst.Parent
			local ok = pcall(function() inst:Destroy() end)
			if ok then
				state.selected = parent
				refreshTree()
				refreshInspector()
			end
		end },
	}

	local h = #actions * 23 + 8
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
	local px = math.clamp(mousePos.X + 4, 8, math.max(12, vp.X - 188))
	local py = math.clamp(mousePos.Y + 4, 8, math.max(12, vp.Y - h - 8))
	menu.Size = UDim2.fromOffset(180, h)
	menu.Position = UDim2.fromOffset(px, py)

	for _, act in ipairs(actions) do
		local b = createButton(menu, "  " .. act[1], UDim2.new(1, -8, 0, 21), nil, nil, function()
			closePopups()
			act[2]()
		end)
		b.TextXAlignment = Enum.TextXAlignment.Left
	end
	menu.Visible = true
end

refreshTree = function()
	local ui = state.ui
	if not ui.treeScroll or not state.gui then
		return
	end
	clearChildren(ui.treeScroll)

	local rendered = 0
	local totalHeight = 0

	local function addNoticeRow(text)
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -6, 0, 22)
		lbl.BackgroundTransparency = 1
		lbl.Text = "  " .. text
		lbl.FontFace = schemeFont()
		lbl.TextSize = 11
		lbl.TextColor3 = Color3.fromRGB(165, 175, 195)
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = ui.treeScroll
		totalHeight += 24
	end

	local function renderRow(inst, depth, showPathHint)
		if rendered >= MAX_TREE_ROWS then
			return false
		end
		rendered += 1

		local row = makeRowButton(ui.treeScroll, 23)
		local isSel = (state.selected == inst)
		row.BackgroundColor3 = isSel
			and schemeColor("AccentColor", Color3.fromRGB(110, 175, 255))
			or schemeColor("BackgroundColor", Color3.fromRGB(26, 26, 32))
		row.BackgroundTransparency = isSel and 0.72 or 0.45

		local okCh, children = pcall(function() return inst:GetChildren() end)
		children = (okCh and type(children) == "table") and children or {}
		local hasChildren = #children > 0
		local isExp = state.expanded[inst] == true
		local xPad = 4 + depth * 13

		if hasChildren and not showPathHint then
			local arrow = Instance.new("TextButton")
			arrow.Size = UDim2.fromOffset(18, 23)
			arrow.Position = UDim2.fromOffset(xPad, 0)
			arrow.BackgroundTransparency = 1
			arrow.Text = isExp and "▾" or "▸"
			arrow.FontFace = schemeFont()
			arrow.TextSize = 13
			arrow.TextColor3 = schemeColor("FontColor", Color3.new(1, 1, 1))
			arrow.Parent = row
			arrow.MouseButton1Click:Connect(function()
				closePopups()
				state.expanded[inst] = not isExp or nil
				refreshTree()
			end)
		end

		local tagText, tagColor = getBadgeFor(inst)
		local badge = Instance.new("TextLabel")
		badge.Size = UDim2.fromOffset(36, 15)
		badge.Position = UDim2.fromOffset(xPad + 18, 4)
		badge.BackgroundColor3 = tagColor
		badge.BackgroundTransparency = 0.82
		badge.BorderSizePixel = 0
		badge.Text = tagText
		badge.FontFace = schemeFont()
		badge.TextSize = 9
		badge.TextColor3 = tagColor
		badge.Parent = row
		Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 3)

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -(xPad + 60), 1, 0)
		label.Position = UDim2.fromOffset(xPad + 58, 0)
		label.BackgroundTransparency = 1
		local suffix = showPathHint and ("  — " .. Explorer.GetLuauPath(inst)) or (hasChildren and (" (" .. #children .. ")") or "")
		label.Text = tostring(inst.Name) .. suffix
		label.FontFace = schemeFont()
		label.TextSize = 11
		label.TextColor3 = schemeColor("FontColor", Color3.new(1, 1, 1))
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.Parent = row

		row.MouseButton1Click:Connect(function()
			closePopups()
			state.selected = inst
			if hasChildren and not showPathHint and not isExp then
				state.expanded[inst] = true
			end
			refreshTree()
			refreshInspector()
		end)
		row.MouseButton2Click:Connect(function()
			state.selected = inst
			refreshTree()
			refreshInspector()
			openContextMenu(inst, UserInputService:GetMouseLocation())
		end)

		totalHeight += 25

		if hasChildren and isExp and not showPathHint then
			table.sort(children, function(a, b)
				if a.ClassName ~= b.ClassName then return a.ClassName < b.ClassName end
				return a.Name < b.Name
			end)
			for idx, child in ipairs(children) do
				if not renderRow(child, depth + 1, false) then
					addNoticeRow(string.format("... +%d more items (use Search to filter)", #children - idx + 1))
					return false
				end
			end
		end
		return true
	end

	if state.searchResults ~= nil then
		addNoticeRow(string.format("Search results: %d match(es)", #state.searchResults))
		for idx, inst in ipairs(state.searchResults) do
			if inst and (inst.Parent or state.rootFilter == "Nil") then
				if not renderRow(inst, 0, true) then
					addNoticeRow(string.format("... +%d more results", #state.searchResults - idx + 1))
					break
				end
			end
		end
	else
		local roots = getRoots()
		if state.rootFilter == "Nil" and #roots == 0 then
			addNoticeRow("No nil instances found (or executor lacks getnilinstances)")
		else
			for _, root in ipairs(roots) do
				if root and (root == game or root.Parent or state.rootFilter == "Nil") then
					if not renderRow(root, 0, false) then
						break
					end
				end
			end
		end
	end

	ui.treeScroll.CanvasSize = UDim2.fromOffset(0, totalHeight + 8)
end

local function matchesQuery(inst, mode, needle)
	if mode == "class" then
		return inst.ClassName:lower():find(needle, 1, true) ~= nil
	elseif mode == "attr" then
		local ok, attrs = pcall(function() return inst:GetAttributes() end)
		if ok and type(attrs) == "table" then
			for k, v in pairs(attrs) do
				if tostring(k):lower():find(needle, 1, true) or tostring(v):lower():find(needle, 1, true) then
					return true
				end
			end
		end
		return false
	elseif mode == "tag" then
		local ok, tags = pcall(function() return CollectionService:GetTags(inst) end)
		if ok and type(tags) == "table" then
			for _, t in ipairs(tags) do
				if tostring(t):lower():find(needle, 1, true) then return true end
			end
		end
		return false
	end
	return inst.Name:lower():find(needle, 1, true) ~= nil
		or inst.ClassName:lower():find(needle, 1, true) ~= nil
end

local function runSearch(query)
	query = tostring(query or ""):match("^%s*(.-)%s*$")
	state.searchText = query
	state.searchToken += 1
	local myToken = state.searchToken

	if query == "" then
		state.searchResults = nil
		refreshTree()
		return
	end

	local mode = "name"
	local needle = query:lower()
	local prefix, rest = needle:match("^(%a+):(.+)$")
	if prefix == "class" or prefix == "c" then
		mode, needle = "class", rest:match("^%s*(.-)%s*$")
	elseif prefix == "attr" or prefix == "a" then
		mode, needle = "attr", rest:match("^%s*(.-)%s*$")
	elseif prefix == "tag" or prefix == "t" then
		mode, needle = "tag", rest:match("^%s*(.-)%s*$")
	end

	task.spawn(function()
		local results, visited = {}, 0
		for _, root in ipairs(getRoots()) do
			if matchesQuery(root, mode, needle) then
				table.insert(results, root)
			end
			local okDesc, desc = pcall(function() return root:GetDescendants() end)
			if okDesc and type(desc) == "table" then
				for _, inst in ipairs(desc) do
					if state.searchToken ~= myToken or (Explorer.Library and Explorer.Library.Unloaded) then
						return
					end
					visited += 1
					if matchesQuery(inst, mode, needle) then
						table.insert(results, inst)
						if #results >= MAX_SEARCH_RESULTS then break end
					end
					if visited % 400 == 0 then task.wait() end
				end
			end
			if #results >= MAX_SEARCH_RESULTS then break end
		end
		if state.searchToken == myToken then
			state.searchResults = results
			refreshTree()
		end
	end)
end

local function syncExplorerToggle(val)
	local t = Explorer.Toggles and Explorer.Toggles.ExplorerOpen
	if t and t.Value ~= val then
		state.syncingToggle = true
		pcall(t.SetValue, t, val)
		state.syncingToggle = false
	end
end

local function installPick3DListeners()
	addConn(UserInputService.InputChanged:Connect(function(input)
		if not state.pick3D then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			local cam = workspace.CurrentCamera
			if not cam then return end
			local mPos = UserInputService:GetMouseLocation()
			local ray = cam:ViewportPointToRay(mPos.X, mPos.Y)
			local lp = getLocalPlayer()
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = lp and lp.Character and { lp.Character } or {}
			local res = workspace:Raycast(ray.Origin, ray.Direction * 3000, params)
			local inst = res and res.Instance or nil
			if inst and (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)) then
				inst = inst:FindFirstAncestorOfClass("Model") or inst
			end
			if inst ~= state.hoverTarget then
				clearHoverBox()
				if inst then
					state.hoverTarget = inst
					local sb = Instance.new("SelectionBox")
					sb.Name = "__AllainPickHover"
					sb.LineThickness = 0.04
					sb.Color3 = Color3.fromRGB(255, 220, 95)
					sb.Adornee = inst
					sb.Parent = Explorer.espContainer or CoreGui
					state.hoverBox = sb
				end
			end
		end
	end))

	addConn(UserInputService.InputBegan:Connect(function(input, gp)
		if state.ui.ctxMenu and state.ui.ctxMenu.Visible then
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				-- Let menu button clicks fire first before hiding if clicked outside
				task.defer(function()
					local menu = state.ui.ctxMenu
					if not menu or not menu.Visible then return end
					local mp = UserInputService:GetMouseLocation()
					local p, s = menu.AbsolutePosition, menu.AbsoluteSize
					if mp.X < p.X or mp.X > p.X + s.X or mp.Y < p.Y or mp.Y > p.Y + s.Y then
						menu.Visible = false
					end
				end)
			end
		end
		if not state.pick3D then return end
		if input.KeyCode == Enum.KeyCode.Escape or input.UserInputType == Enum.UserInputType.MouseButton2 then
			setPick3D(false)
			notify("Pick 3D cancelled", 2)
			return
		end
		if not gp and input.UserInputType == Enum.UserInputType.MouseButton1 then
			local tgt = state.hoverTarget
			setPick3D(false)
			if tgt then
				Explorer.SetRootFilter("Workspace")
				Explorer.Select(tgt)
				notify("Picked " .. tgt.Name .. " [" .. tgt.ClassName .. "]", 2.5)
			else
				notify("No 3D part under cursor", 2)
			end
		end
	end))
end

local function buildWindow()
	if state.gui then
		return
	end
	local guiParent = Explorer.espContainer or (gethui and gethui()) or CoreGui
	local old = guiParent:FindFirstChild("__AllainExplorerGui")
	if old then pcall(function() old:Destroy() end) end

	local gui = Instance.new("ScreenGui")
	gui.Name = "__AllainExplorerGui"
	gui.DisplayOrder = 1500
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Enabled = false
	gui.Parent = guiParent
	state.gui = gui

	local isMob = Explorer.Library and Explorer.Library.IsMobile
	local w = isMob and 600 or 820
	local h = isMob and 370 or 510
	local headerH = 56
	state.normalWidth = w
	state.normalHeight = h
	state.expanded = false

	local win = Instance.new("Frame")
	win.Size = UDim2.fromOffset(w, h)
	win.Position = UDim2.new(0.5, -math.floor(w / 2), 0.5, -math.floor(h / 2))
	win.BackgroundColor3 = schemeColor("BackgroundColor", Color3.fromRGB(18, 17, 22))
	win.BackgroundTransparency = 0.22
	win.BorderSizePixel = 0
	win.ClipsDescendants = true
	win.ZIndex = 2
	win.Parent = gui
	state.window = win
	Instance.new("UICorner", win).CornerRadius = UDim.new(0, 12)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Thickness = 1
	stroke.Transparency = 0.72
	stroke.Parent = win
	local winGrad = Instance.new("UIGradient")
	winGrad.Rotation = 90
	winGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(220, 220, 232)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(185, 185, 200)),
	})
	winGrad.Parent = win

	-- Soft ambient drop shadow behind frosted window
	local shadow = Instance.new("ImageLabel")
	shadow.BackgroundTransparency = 1
	shadow.Image = "rbxassetid://6015897843"
	shadow.ImageColor3 = Color3.new(0, 0, 0)
	shadow.ImageTransparency = 0.78
	shadow.ScaleType = Enum.ScaleType.Slice
	shadow.SliceCenter = Rect.new(49, 49, 450, 450)
	shadow.ZIndex = 1
	shadow.Parent = gui
	local function syncShadow()
		shadow.Visible = win.Visible
		shadow.Position = UDim2.fromOffset(win.AbsolutePosition.X - 22, win.AbsolutePosition.Y - 14)
		shadow.Size = UDim2.fromOffset(win.AbsoluteSize.X + 44, win.AbsoluteSize.Y + 44)
	end
	for _, prop in ipairs({ "AbsolutePosition", "AbsoluteSize", "Visible" }) do
		addConn(win:GetPropertyChangedSignal(prop):Connect(syncShadow))
	end
	task.defer(syncShadow)

	-- macOS Glass Top Titlebar
	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, headerH)
	top.BackgroundTransparency = 1
	top.BorderSizePixel = 0
	top.Parent = win

	local headerDiv = Instance.new("Frame")
	headerDiv.Size = UDim2.new(1, -32, 0, 1)
	headerDiv.Position = UDim2.fromOffset(16, headerH - 1)
	headerDiv.BackgroundColor3 = Color3.new(1, 1, 1)
	headerDiv.BackgroundTransparency = 0.65
	headerDiv.BorderSizePixel = 0
	headerDiv.Parent = win
	local hDivGrad = Instance.new("UIGradient")
	hDivGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	hDivGrad.Parent = headerDiv

	-- macOS traffic-light dots (hide / fold / bigger)
	local dotLegend = Instance.new("TextLabel")
	dotLegend.AnchorPoint = Vector2.new(1, 0)
	dotLegend.Position = UDim2.new(1, -16, 0, 6)
	dotLegend.Size = UDim2.fromOffset(210, 14)
	dotLegend.BackgroundTransparency = 1
	dotLegend.RichText = true
	dotLegend.Text = '<font color="#FF5F57">●</font> hide   <font color="#FEBC2E">●</font> fold   <font color="#28C840">●</font> bigger'
	dotLegend.FontFace = schemeFont()
	dotLegend.TextSize = 10
	dotLegend.TextColor3 = Color3.fromRGB(165, 165, 180)
	dotLegend.TextXAlignment = Enum.TextXAlignment.Right
	dotLegend.Parent = top

	local dotCols = { Color3.fromRGB(255, 95, 87), Color3.fromRGB(254, 188, 46), Color3.fromRGB(40, 200, 64) }
	local dots = {}
	for di, dcol in ipairs(dotCols) do
		local d = Instance.new("TextButton")
		d.AutoButtonColor = false
		d.BackgroundColor3 = dcol
		d.BorderSizePixel = 0
		d.Position = UDim2.fromOffset(16 + (di - 1) * 18, 10)
		d.Size = UDim2.fromOffset(11, 11)
		d.Text = ""
		d.Parent = top
		Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
		dots[di] = d
	end

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -240, 0, 24)
	titleLbl.Position = UDim2.fromOffset(16, 26)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = "Allain — Explorer"
	titleLbl.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
	titleLbl.TextSize = 16
	titleLbl.TextColor3 = schemeColor("FontColor", Color3.fromRGB(242, 240, 246))
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Parent = top

	state.ui.pickBtn = createButton(top, "Pick 3D", UDim2.fromOffset(62, 24), UDim2.new(1, -206, 0, 26), nil, function()
		setPick3D(not state.pick3D)
	end)
	createButton(top, "Refresh", UDim2.fromOffset(62, 24), UDim2.new(1, -140, 0, 26), nil, function()
		refreshTree()
		refreshInspector()
	end)
	createButton(top, "Clear HL", UDim2.fromOffset(62, 24), UDim2.new(1, -74, 0, 26), nil, Explorer.ClearHighlight)

	dots[1].MouseButton1Click:Connect(function()
		Explorer.Close()
	end)
	dots[2].MouseButton1Click:Connect(function()
		state.minimized = not state.minimized
		local targetH = state.minimized and headerH or (state.expanded and 590 or state.normalHeight)
		win.Size = UDim2.fromOffset(win.Size.X.Offset, targetH)
	end)
	dots[3].MouseButton1Click:Connect(function()
		state.expanded = not state.expanded
		state.minimized = false
		local targetW = state.expanded and 960 or state.normalWidth
		local targetH = state.expanded and 590 or state.normalHeight
		win.Size = UDim2.fromOffset(targetW, targetH)
	end)

	-- Dragging
	local dragging, dragStart, startPos = false, nil, nil
	addConn(top.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = win.Position
		end
	end))
	addConn(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			win.Position = UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
		end
	end))
	addConn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	-- Toolbar: Search + Root Chips
	local toolbar = Instance.new("Frame")
	toolbar.Size = UDim2.new(1, -24, 0, 32)
	toolbar.Position = UDim2.fromOffset(12, headerH + 6)
	toolbar.BackgroundTransparency = 1
	toolbar.Parent = win

	local searchBox = Instance.new("TextBox")
	searchBox.Size = UDim2.new(0.42, -6, 1, -4)
	searchBox.Position = UDim2.fromOffset(0, 2)
	searchBox.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(28, 27, 34))
	searchBox.BackgroundTransparency = 0.35
	searchBox.BorderSizePixel = 0
	searchBox.Text = ""
	searchBox.PlaceholderText = "Search name, class:, attr:, tag:..."
	searchBox.FontFace = schemeFont()
	searchBox.TextSize = 11
	searchBox.TextColor3 = schemeColor("FontColor", Color3.new(1, 1, 1))
	searchBox.PlaceholderColor3 = Color3.fromRGB(145, 145, 165)
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.ClearTextOnFocus = false
	searchBox.Parent = toolbar
	Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 8)
	local sbPad = Instance.new("UIPadding", searchBox)
	sbPad.PaddingLeft, sbPad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	local sbRim = Instance.new("UIStroke", searchBox)
	sbRim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	sbRim.Color = Color3.new(1, 1, 1)
	sbRim.Transparency = 0.84
	searchBox.FocusLost:Connect(function(enterPressed)
		if enterPressed or searchBox.Text == "" then
			runSearch(searchBox.Text)
		end
	end)
	state.ui.searchBox = searchBox

	local chipScroll = Instance.new("ScrollingFrame")
	chipScroll.Size = UDim2.new(0.58, 0, 1, 0)
	chipScroll.Position = UDim2.new(0.42, 0, 0, 0)
	chipScroll.BackgroundTransparency = 1
	chipScroll.BorderSizePixel = 0
	chipScroll.ScrollBarThickness = 2
	chipScroll.Parent = toolbar
	local chipLayout = Instance.new("UIListLayout")
	chipLayout.FillDirection = Enum.FillDirection.Horizontal
	chipLayout.Padding = UDim.new(0, 4)
	chipLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	chipLayout.Parent = chipScroll

	local chipBtns, chipW = {}, 0
	for _, rName in ipairs({ "All", "Workspace", "RepStorage", "Players", "PlayerGui", "Lighting", "CoreGui", "Nil" }) do
		local bw = #rName * 6.5 + 14
		chipW += bw + 4
		local cb = createButton(chipScroll, rName, UDim2.fromOffset(bw, 24), nil, nil, function()
			Explorer.SetRootFilter(rName)
			if state.searchText ~= "" then
				runSearch(state.searchText)
			else
				refreshTree()
			end
		end)
		chipBtns[rName] = cb
	end
	chipScroll.CanvasSize = UDim2.fromOffset(chipW, 0)
	state.ui.chipBtns = chipBtns
	chipBtns.All.BackgroundColor3 = schemeColor("AccentColor", Color3.fromRGB(110, 175, 255))
	chipBtns.All.TextColor3 = Color3.new(0.08, 0.08, 0.1)

	-- Split body: left tree (45%) + right inspector (55%)
	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, -24, 1, -headerH - 52)
	body.Position = UDim2.fromOffset(12, headerH + 42)
	body.BackgroundTransparency = 1
	body.Parent = win

	local treeScroll = Instance.new("ScrollingFrame")
	treeScroll.Size = UDim2.new(0.45, -6, 1, 0)
	treeScroll.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(24, 23, 30))
	treeScroll.BackgroundTransparency = 0.34
	treeScroll.BorderSizePixel = 0
	treeScroll.ScrollBarThickness = 3
	treeScroll.CanvasSize = UDim2.fromOffset(0, 0)
	treeScroll.Parent = body
	Instance.new("UICorner", treeScroll).CornerRadius = UDim.new(0, 10)
	local tRim = Instance.new("UIStroke", treeScroll)
	tRim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	tRim.Color = Color3.new(1, 1, 1)
	tRim.Transparency = 0.85
	local tLayout = Instance.new("UIListLayout")
	tLayout.Padding = UDim.new(0, 2)
	tLayout.Parent = treeScroll
	local tPad = Instance.new("UIPadding")
	tPad.PaddingTop, tPad.PaddingLeft, tPad.PaddingRight = UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6)
	tPad.Parent = treeScroll
	state.ui.treeScroll = treeScroll

	local rightPane = Instance.new("Frame")
	rightPane.Size = UDim2.new(0.55, 0, 1, 0)
	rightPane.Position = UDim2.new(0.45, 0, 0, 0)
	rightPane.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(24, 23, 30))
	rightPane.BackgroundTransparency = 0.34
	rightPane.BorderSizePixel = 0
	rightPane.Parent = body
	Instance.new("UICorner", rightPane).CornerRadius = UDim.new(0, 10)
	local rRim = Instance.new("UIStroke", rightPane)
	rRim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rRim.Color = Color3.new(1, 1, 1)
	rRim.Transparency = 0.85

	local selTitle = Instance.new("TextLabel")
	selTitle.Size = UDim2.new(1, -14, 0, 20)
	selTitle.Position = UDim2.fromOffset(8, 6)
	selTitle.BackgroundTransparency = 1
	selTitle.Text = "Nothing selected"
	selTitle.FontFace = schemeFont()
	selTitle.TextSize = 13
	selTitle.TextColor3 = schemeColor("FontColor", Color3.new(1, 1, 1))
	selTitle.TextXAlignment = Enum.TextXAlignment.Left
	selTitle.TextTruncate = Enum.TextTruncate.AtEnd
	selTitle.Parent = rightPane
	state.ui.selTitle = selTitle

	local selPath = Instance.new("TextLabel")
	selPath.Size = UDim2.new(1, -14, 0, 16)
	selPath.Position = UDim2.fromOffset(8, 25)
	selPath.BackgroundTransparency = 1
	selPath.Text = ""
	selPath.FontFace = schemeFont()
	selPath.TextSize = 11
	selPath.TextColor3 = Color3.fromRGB(145, 155, 175)
	selPath.TextXAlignment = Enum.TextXAlignment.Left
	selPath.TextTruncate = Enum.TextTruncate.AtEnd
	selPath.Parent = rightPane
	state.ui.selPath = selPath

	local actionBar = Instance.new("Frame")
	actionBar.Size = UDim2.new(1, -12, 0, 26)
	actionBar.Position = UDim2.fromOffset(6, 44)
	actionBar.BackgroundTransparency = 1
	actionBar.Parent = rightPane
	local aLayout = Instance.new("UIListLayout")
	aLayout.FillDirection = Enum.FillDirection.Horizontal
	aLayout.Padding = UDim.new(0, 4)
	aLayout.Parent = actionBar

	createButton(actionBar, "Copy Path", UDim2.fromOffset(64, 24), nil, nil, function()
		if state.selected then copyToClipboard(Explorer.GetLuauPath(state.selected), "Path") end
	end)
	createButton(actionBar, "TP To", UDim2.fromOffset(46, 24), nil, nil, function()
		teleportToInstance(state.selected)
	end)
	createButton(actionBar, "Highlight", UDim2.fromOffset(60, 24), nil, nil, function()
		highlightInstance(state.selected)
	end)
	createButton(actionBar, "Trigger", UDim2.fromOffset(52, 24), nil, nil, function()
		triggerInstance(state.selected)
	end)
	createButton(actionBar, "Inspect", UDim2.fromOffset(54, 24), nil, nil, function()
		inspectScriptOrModule(state.selected, "auto")
	end)
	createButton(actionBar, "Delete", UDim2.fromOffset(50, 24), nil, Color3.fromRGB(130, 46, 50), function()
		local inst = state.selected
		if not inst or inst == game or inst == workspace then notify("Cannot delete root", 2.5); return end
		local now = os.clock()
		if now - state.deleteArmAt > 3 then
			state.deleteArmAt = now
			notify("Click Delete again within 3s to destroy " .. inst.Name, 3)
			return
		end
		state.deleteArmAt = 0
		local parent = inst.Parent
		local ok, err = pcall(function() inst:Destroy() end)
		if ok then
			state.selected = parent
			notify("Destroyed " .. inst.Name, 2)
			refreshTree()
			refreshInspector()
		else
			notify("Delete failed: " .. tostring(err), 3)
		end
	end)

	-- Sub-tabs
	local subBar = Instance.new("Frame")
	subBar.Size = UDim2.new(1, -12, 0, 24)
	subBar.Position = UDim2.fromOffset(6, 74)
	subBar.BackgroundTransparency = 1
	subBar.Parent = rightPane
	local sLayout = Instance.new("UIListLayout")
	sLayout.FillDirection = Enum.FillDirection.Horizontal
	sLayout.Padding = UDim.new(0, 4)
	sLayout.Parent = subBar

	local subTabBtns = {}
	for _, spec in ipairs({
		{ id = "Properties", label = "Properties", w = 74 },
		{ id = "Attributes", label = "Attributes", w = 72 },
		{ id = "Tags", label = "Tags", w = 52 },
		{ id = "Signals", label = "Signals", w = 62 },
		{ id = "Script", label = "Script / Remote", w = 96 },
	}) do
		local b = createButton(subBar, spec.label, UDim2.fromOffset(spec.w, 22), nil, nil, function()
			state.subTab = spec.id
			refreshInspector()
		end)
		subTabBtns[spec.id] = b
	end
	state.ui.subTabBtns = subTabBtns

	local propFilterBox = Instance.new("TextBox")
	propFilterBox.Size = UDim2.new(1, -12, 0, 22)
	propFilterBox.Position = UDim2.fromOffset(6, 102)
	propFilterBox.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(22, 22, 28))
	propFilterBox.BorderSizePixel = 0
	propFilterBox.Text = ""
	propFilterBox.PlaceholderText = "Filter properties (e.g. Position, Color, Text)..."
	propFilterBox.FontFace = schemeFont()
	propFilterBox.TextSize = 11
	propFilterBox.TextColor3 = schemeColor("FontColor", Color3.new(1, 1, 1))
	propFilterBox.PlaceholderColor3 = Color3.fromRGB(125, 132, 145)
	propFilterBox.TextXAlignment = Enum.TextXAlignment.Left
	propFilterBox.ClearTextOnFocus = false
	propFilterBox.Parent = rightPane
	Instance.new("UICorner", propFilterBox).CornerRadius = UDim.new(0, 4)
	propFilterBox:GetPropertyChangedSignal("Text"):Connect(function()
		state.propFilter = propFilterBox.Text
		if state.subTab == "Properties" then
			refreshInspector()
		end
	end)
	state.ui.propFilterBox = propFilterBox

	local propScroll = Instance.new("ScrollingFrame")
	propScroll.Size = UDim2.new(1, -12, 1, -132)
	propScroll.Position = UDim2.fromOffset(6, 128)
	propScroll.BackgroundTransparency = 1
	propScroll.BorderSizePixel = 0
	propScroll.ScrollBarThickness = 5
	propScroll.CanvasSize = UDim2.fromOffset(0, 0)
	propScroll.Parent = rightPane
	local pLayout = Instance.new("UIListLayout")
	pLayout.Padding = UDim.new(0, 3)
	pLayout.Parent = propScroll
	state.ui.propScroll = propScroll

	-- Script / Table / Remote Caller container
	local scriptFrame = Instance.new("Frame")
	scriptFrame.Size = UDim2.new(1, -12, 1, -106)
	scriptFrame.Position = UDim2.fromOffset(6, 102)
	scriptFrame.BackgroundTransparency = 1
	scriptFrame.Visible = false
	scriptFrame.Parent = rightPane
	state.ui.scriptFrame = scriptFrame

	createButton(scriptFrame, "Copy", UDim2.fromOffset(48, 22), UDim2.fromOffset(0, 0), nil, function()
		copyToClipboard(state.scriptOutput, "Output")
	end)
	createButton(scriptFrame, "Require", UDim2.fromOffset(58, 22), UDim2.fromOffset(52, 0), nil, function()
		inspectScriptOrModule(state.selected, "require")
	end)
	createButton(scriptFrame, "Decompile", UDim2.fromOffset(68, 22), UDim2.fromOffset(114, 0), nil, function()
		inspectScriptOrModule(state.selected, "decompile")
	end)
	createButton(scriptFrame, "Save .lua", UDim2.fromOffset(62, 22), UDim2.fromOffset(186, 0), nil, function()
		if not writefile then notify("Executor lacks writefile()", 3); return end
		if makefolder and isfolder then
			if not isfolder("Allain-Hub") then pcall(makefolder, "Allain-Hub") end
			if not isfolder("Allain-Hub/exports") then pcall(makefolder, "Allain-Hub/exports") end
		end
		local fname = tostring(state.selected and state.selected.Name or "dump"):gsub("[^%w_%-]", "_")
		local path = "Allain-Hub/exports/" .. fname .. ".lua"
		pcall(writefile, path, state.scriptOutput)
		notify("Saved to " .. path, 3)
	end)

	local findBox = Instance.new("TextBox")
	findBox.Size = UDim2.new(1, 0, 0, 22)
	findBox.Position = UDim2.fromOffset(0, 26)
	findBox.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(22, 22, 28))
	findBox.BorderSizePixel = 0
	findBox.Text = ""
	findBox.PlaceholderText = "Find lines in output..."
	findBox.FontFace = schemeFont()
	findBox.TextSize = 11
	findBox.TextColor3 = schemeColor("FontColor", Color3.new(1, 1, 1))
	findBox.PlaceholderColor3 = Color3.fromRGB(125, 132, 145)
	findBox.TextXAlignment = Enum.TextXAlignment.Left
	findBox.ClearTextOnFocus = false
	findBox.Parent = scriptFrame
	Instance.new("UICorner", findBox).CornerRadius = UDim.new(0, 4)
	findBox:GetPropertyChangedSignal("Text"):Connect(function()
		state.scriptFind = findBox.Text
		if state.subTab == "Script" then refreshInspector() end
	end)

	-- Inline Remote Caller bar (visible when a RemoteEvent / RemoteFunction is selected)
	local remoteBar = Instance.new("Frame")
	remoteBar.Size = UDim2.new(1, 0, 0, 24)
	remoteBar.Position = UDim2.fromOffset(0, 52)
	remoteBar.BackgroundTransparency = 1
	remoteBar.Visible = false
	remoteBar.Parent = scriptFrame
	state.ui.remoteBar = remoteBar

	local argsBox = Instance.new("TextBox")
	argsBox.Size = UDim2.new(1, -138, 1, 0)
	argsBox.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(22, 22, 28))
	argsBox.BorderSizePixel = 0
	argsBox.Text = state.remoteArgs
	argsBox.PlaceholderText = 'Lua args: "Buy", 1, true'
	argsBox.FontFace = schemeFont()
	argsBox.TextSize = 11
	argsBox.TextColor3 = schemeColor("FontColor", Color3.new(1, 1, 1))
	argsBox.ClearTextOnFocus = false
	argsBox.Parent = remoteBar
	Instance.new("UICorner", argsBox).CornerRadius = UDim.new(0, 4)
	argsBox:GetPropertyChangedSignal("Text"):Connect(function()
		state.remoteArgs = argsBox.Text
	end)

	createButton(remoteBar, "Fire/Invoke", UDim2.fromOffset(68, 24), UDim2.new(1, -134, 0, 0), schemeColor("AccentColor", Color3.fromRGB(75, 135, 220)), function()
		local rem = state.selected
		if not rem then return end
		local okA, args = parseRemoteArgs(argsBox.Text)
		if not okA then notify("Args error: " .. tostring(args), 3); return end
		if rem:IsA("RemoteFunction") then
			task.spawn(function()
				local res = table.pack(pcall(rem.InvokeServer, rem, table.unpack(args, 1, args.n)))
				if res[1] then
					local out = { "-- InvokeServer(" .. argsBox.Text .. ") returned:" }
					for i = 2, res.n do
						if type(res[i]) == "table" then
							dumpTable(res[i], 0, {}, out)
						else
							table.insert(out, string.format("[%d] = %s", i - 1, fmtValue(res[i])))
						end
					end
					state.scriptOutput = table.concat(out, "\n")
					notify("Invoked " .. rem.Name, 2.5)
				else
					state.scriptOutput = "-- InvokeServer error:\n" .. tostring(res[2])
				end
				refreshInspector()
			end)
		elseif rem:IsA("RemoteEvent") or rem:IsA("UnreliableRemoteEvent") then
			local okF, errF = pcall(rem.FireServer, rem, table.unpack(args, 1, args.n))
			state.scriptOutput = okF
				and string.format("-- Fired %s:FireServer(%s)", rem.Name, argsBox.Text)
				or ("-- FireServer error:\n" .. tostring(errF))
			notify(okF and ("Fired " .. rem.Name) or ("Fire failed: " .. tostring(errF)), 2.5)
			refreshInspector()
		end
	end)
	createButton(remoteBar, "Copy Call", UDim2.fromOffset(62, 24), UDim2.new(1, -62, 0, 0), nil, function()
		local rem = state.selected
		if not rem then return end
		local m = rem:IsA("RemoteFunction") and "InvokeServer" or "FireServer"
		copyToClipboard(string.format("%s:%s(%s)", Explorer.GetLuauPath(rem), m, argsBox.Text), "Remote call")
	end)

	local scriptScroll = Instance.new("ScrollingFrame")
	scriptScroll.Size = UDim2.new(1, 0, 1, -54)
	scriptScroll.Position = UDim2.fromOffset(0, 52)
	scriptScroll.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(14, 14, 18))
	scriptScroll.BorderSizePixel = 0
	scriptScroll.ScrollBarThickness = 5
	scriptScroll.CanvasSize = UDim2.fromOffset(0, 120)
	scriptScroll.Parent = scriptFrame
	Instance.new("UICorner", scriptScroll).CornerRadius = UDim.new(0, 4)
	state.ui.scriptScroll = scriptScroll

	local scriptBox = Instance.new("TextBox")
	scriptBox.Size = UDim2.new(1, -10, 0, 120)
	scriptBox.Position = UDim2.fromOffset(5, 4)
	scriptBox.BackgroundTransparency = 1
	scriptBox.MultiLine = true
	scriptBox.TextWrapped = true
	scriptBox.TextEditable = false
	scriptBox.ClearTextOnFocus = false
	scriptBox.Font = Enum.Font.Code
	scriptBox.TextSize = 11
	scriptBox.TextColor3 = Color3.fromRGB(220, 228, 240)
	scriptBox.TextXAlignment = Enum.TextXAlignment.Left
	scriptBox.TextYAlignment = Enum.TextYAlignment.Top
	scriptBox.Text = state.scriptOutput
	scriptBox.Parent = scriptScroll
	state.ui.scriptBox = scriptBox

	-- Context menu + Insert Object popup (parented to ScreenGui so they float above panes cleanly)
	local ctxMenu = Instance.new("Frame")
	ctxMenu.Size = UDim2.fromOffset(180, 100)
	ctxMenu.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(22, 22, 28))
	ctxMenu.BorderSizePixel = 0
	ctxMenu.ZIndex = 20
	ctxMenu.Visible = false
	ctxMenu.Parent = gui
	Instance.new("UICorner", ctxMenu).CornerRadius = UDim.new(0, 6)
	local cStroke = Instance.new("UIStroke")
	cStroke.Color = schemeColor("OutlineColor", Color3.fromRGB(60, 64, 76))
	cStroke.Parent = ctxMenu
	local cLayout = Instance.new("UIListLayout")
	cLayout.Padding = UDim.new(0, 2)
	cLayout.Parent = ctxMenu
	local cPad = Instance.new("UIPadding")
	cPad.PaddingTop, cPad.PaddingLeft = UDim.new(0, 4), UDim.new(0, 4)
	cPad.Parent = ctxMenu
	state.ui.ctxMenu = ctxMenu

	local insertMenu = Instance.new("ScrollingFrame")
	insertMenu.Size = UDim2.fromOffset(170, 240)
	insertMenu.BackgroundColor3 = schemeColor("MainColor", Color3.fromRGB(22, 22, 28))
	insertMenu.BorderSizePixel = 0
	insertMenu.ScrollBarThickness = 4
	insertMenu.CanvasSize = UDim2.fromOffset(0, #INSERT_CLASSES * 24 + 12)
	insertMenu.ZIndex = 22
	insertMenu.Visible = false
	insertMenu.Parent = gui
	Instance.new("UICorner", insertMenu).CornerRadius = UDim.new(0, 6)
	local iLayout = Instance.new("UIListLayout")
	iLayout.Padding = UDim.new(0, 2)
	iLayout.Parent = insertMenu
	local iPad = Instance.new("UIPadding")
	iPad.PaddingTop, iPad.PaddingLeft = UDim.new(0, 4), UDim.new(0, 4)
	iPad.Parent = insertMenu
	for _, clsName in ipairs(INSERT_CLASSES) do
		local ib = createButton(insertMenu, "  + " .. clsName, UDim2.new(1, -10, 0, 22), nil, nil, function()
			insertMenu.Visible = false
			local parentInst = state.selected or workspace
			local ok, created = pcall(Instance.new, clsName)
			if ok and created then
				pcall(function() created.Parent = parentInst end)
				state.expanded[parentInst] = true
				Explorer.Select(created)
				notify("Inserted " .. clsName, 2)
			else
				notify("Failed to create " .. clsName, 3)
			end
		end)
		ib.TextXAlignment = Enum.TextXAlignment.Left
	end
	state.ui.insertMenu = insertMenu

	-- Bottom-right resize handle
	local resizeBtn = createButton(win, "::", UDim2.fromOffset(18, 18), UDim2.new(1, -18, 1, -18), Color3.fromRGB(36, 38, 46))
	resizeBtn.TextSize = 11
	local resizing, rStart, rSize = false, nil, nil
	addConn(resizeBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			rStart = input.Position
			rSize = win.Size
			state.minimized = false
		end
	end))
	addConn(UserInputService.InputChanged:Connect(function(input)
		if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - rStart
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
			local nw = math.clamp(rSize.X.Offset + delta.X, 500, math.max(520, vp.X - 40))
			local nh = math.clamp(rSize.Y.Offset + delta.Y, 320, math.max(340, vp.Y - 40))
			win.Size = UDim2.fromOffset(nw, nh)
			state.normalHeight = nh
		end
	end))
	addConn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = false
		end
	end))

	installPick3DListeners()
end

function Explorer.Select(inst)
	buildWindow()
	if inst and (inst == game or inst.Parent or state.rootFilter == "Nil") then
		local cur = inst.Parent
		while cur and cur ~= game do
			state.expanded[cur] = true
			cur = cur.Parent
		end
		state.selected = inst
	end
	refreshTree()
	refreshInspector()
end

function Explorer.SetRootFilter(filterName)
	state.rootFilter = filterName or "All"
	if state.ui.chipBtns then
		for k, b in pairs(state.ui.chipBtns) do
			local act = (k == state.rootFilter)
			b.BackgroundColor3 = act and schemeColor("AccentColor", Color3.fromRGB(110, 175, 255))
				or schemeColor("BackgroundColor", Color3.fromRGB(30, 30, 38))
			b.TextColor3 = act and Color3.new(0.08, 0.08, 0.1) or schemeColor("FontColor", Color3.new(1, 1, 1))
		end
	end
end

function Explorer.Open(target)
	buildWindow()
	state.gui.Enabled = true
	syncExplorerToggle(true)
	if typeof(target) == "Instance" then
		Explorer.Select(target)
	else
		refreshTree()
		refreshInspector()
	end
end

function Explorer.Close()
	setPick3D(false)
	closePopups()
	if state.gui then
		state.gui.Enabled = false
	end
	syncExplorerToggle(false)
end

function Explorer.IsOpen()
	return state.gui ~= nil and state.gui.Enabled
end

function Explorer.Toggle()
	if Explorer.IsOpen() then
		Explorer.Close()
	else
		Explorer.Open()
	end
end

function Explorer.setup(opts)
	opts = opts or {}
	Explorer.Library = opts.Library or Explorer.Library
	Explorer.Options = opts.Options or Explorer.Options
	Explorer.Toggles = opts.Toggles or Explorer.Toggles
	Explorer.espContainer = opts.espContainer or Explorer.espContainer
	Explorer.player = opts.player or Explorer.player

	if Explorer.Library and type(Explorer.Library.OnUnload) == "function" and not Explorer.unloadBound then
		Explorer.unloadBound = true
		Explorer.Library:OnUnload(function()
			setPick3D(false)
			Explorer.ClearHighlight()
			for _, c in ipairs(state.conns) do
				pcall(function() c:Disconnect() end)
			end
			table.clear(state.conns)
			if state.gui then
				pcall(function() state.gui:Destroy() end)
				state.gui = nil
			end
		end)
	end
	return Explorer
end

local function findNearestInstance(wantClass)
	local lp = getLocalPlayer()
	local root = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local origin = root.Position
	local best, bestDist = nil, math.huge
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA(wantClass) and (wantClass ~= "Model" or not Players:GetPlayerFromCharacter(d)) then
			local cf = getTargetPosition(d)
			if cf then
				local dist = (cf.Position - origin).Magnitude
				if dist < bestDist then best, bestDist = d, dist end
			end
		end
	end
	return best, bestDist
end

function Explorer.BuildUI(tab, opts)
	Explorer.setup(opts)

	local mainBox = tab:AddGroupbox({
		Side = "Left",
		Name = "Allain Explorer",
		IconName = "layers",
	})

	mainBox:AddCheckbox("ExplorerOpen", {
		Text = "Show Allain Explorer",
		Default = false,
		Tooltip = "Opens the floating MoonDex-style Allain Explorer window",
	})

	if Explorer.Toggles and Explorer.Toggles.ExplorerOpen then
		Explorer.Toggles.ExplorerOpen:OnChanged(function(v)
			if state.syncingToggle then return end
			if v then Explorer.Open() else Explorer.Close() end
		end)
	end

	mainBox:AddButton("Toggle Explorer", function()
		Explorer.Toggle()
	end):AddButton({
		Text = "Pick in 3D",
		Func = function()
			Explorer.TogglePick3D()
		end,
	})

	mainBox:AddButton("Clear 3D Highlight", function()
		Explorer.ClearHighlight()
		notify("Cleared 3D highlight", 2)
	end):AddButton({
		Text = "Save Place",
		Func = function()
			if type(saveinstance) == "function" then
				task.spawn(function()
					notify("Running saveinstance()...", 3)
					local ok, err = pcall(saveinstance)
					notify(ok and "Saved place!" or ("saveinstance failed: " .. tostring(err)), 4)
				end)
			else
				notify("Executor lacks saveinstance()", 3)
			end
		end,
	})

	mainBox:AddDivider()

	mainBox:AddButton("Workspace", function()
		Explorer.SetRootFilter("Workspace")
		Explorer.Open(workspace)
	end):AddButton({
		Text = "RepStorage",
		Func = function()
			Explorer.SetRootFilter("RepStorage")
			Explorer.Open(ReplicatedStorage)
		end,
	})

	mainBox:AddButton("PlayerGui", function()
		local lp = getLocalPlayer()
		Explorer.SetRootFilter("PlayerGui")
		Explorer.Open(lp and lp:FindFirstChild("PlayerGui"))
	end):AddButton({
		Text = "CoreGui",
		Func = function()
			Explorer.SetRootFilter("CoreGui")
			Explorer.Open(CoreGui)
		end,
	})

	mainBox:AddButton("Nil Instances", function()
		Explorer.SetRootFilter("Nil")
		Explorer.Open()
	end):AddButton({
		Text = "My Character",
		Func = function()
			local lp = getLocalPlayer()
			Explorer.SetRootFilter("Workspace")
			Explorer.Open(lp and lp.Character or workspace)
		end,
	})

	local toolsBox = tab:AddGroupbox({
		Side = "Right",
		Name = "Quick Tools & MoonDex Guide",
		IconName = "compass",
	})

	toolsBox:AddButton("Inspect Nearest Prompt", function()
		local prm, d = findNearestInstance("ProximityPrompt")
		if prm then
			Explorer.SetRootFilter("Workspace")
			Explorer.Open(prm)
			notify(string.format("Selected %s (%dm)", prm.Name, math.floor(d + 0.5)), 3)
		else
			notify("No ProximityPrompt found in Workspace", 3)
		end
	end):AddButton({
		Text = "Inspect Nearest Model",
		Func = function()
			local mdl, d = findNearestInstance("Model")
			if mdl then
				Explorer.SetRootFilter("Workspace")
				Explorer.Open(mdl)
				notify(string.format("Selected %s (%dm)", mdl.Name, math.floor(d + 0.5)), 3)
			else
				notify("No Model found in Workspace", 3)
			end
		end,
	})

	toolsBox:AddDivider()
	toolsBox:AddLabel(
		"<b>MoonDex Features Built-In</b>:\n• <b>Pick 3D</b>: Click any part in-world (Shift+Click selects Model)\n• <b>Right-Click Node</b>: Cut/Copy/Paste, Duplicate, Rename, Insert Object, Clear Children, Delete, Save Instance\n• <b>Inspector</b>: Searchable Properties (booleans, numbers, Vector3, Color3, UDim2, EnumItem), Attributes (+Add/Delete), Tags (+Add/Delete), Signals (getconnections)\n• <b>Script / Remote Tab</b>: Require dumper, Decompiler + Save .lua, Search output, Live Remote Fire/Invoke + Copy Call\n• <b>Command</b>: <b>;explorer</b> (or <b>;dex</b> / <b>;explorer pick</b> / <b>;explorer nil</b>)",
		true
	)
end

return Explorer
