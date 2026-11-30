--// Allain Automation — Universal Data Scan addon \\--
-- Read-only inspection: dumps the game's structure (static scan) or records remote calls,
-- attribute/value changes and spawns while you play (live capture). Nothing here fires
-- remotes or changes gameplay state.
--
-- Used by games/universal-hub.lua, but any script can reuse it:
--   local DataScan = loadstring(game:HttpGet(repo .. "addons/DataScan.lua"))()
--   DataScan.setup({ Library = Library, Options = Options, titlePrefix = "My Game", folder = "Allain-Hub/scans" })
--   DataScan.BuildUI(Tabs.Scan)
--   DataScan.start("static")  /  DataScan.start("live", 30)

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local Players = cloneref(game:GetService("Players"))
local HttpService = cloneref(game:GetService("HttpService"))
local Lighting = cloneref(game:GetService("Lighting"))
local Teams = cloneref(game:GetService("Teams"))
local ProximityPromptService = cloneref(game:GetService("ProximityPromptService"))

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()

local DataScan = {
	busy = false,
	capturing = false,
	hookInstalled = false,
	LINE_CAP = 1200,
	TIMELINE_CAP = 500,

	-- Generic keyword set: names that usually mark stats, currency, rewards, prompts and content
	KEYWORDS = {
		"cash", "money", "coin", "gem", "diamond", "token", "credit", "currency", "balance", "bank",
		"level", "exp", "xp", "score", "point", "stat", "power", "speed", "damage", "health", "hp",
		"armor", "shield", "mana", "energy", "stamina", "luck", "boost", "multiplier", "rate",
		"shop", "buy", "sell", "price", "cost", "purchase", "upgrade", "tier", "rarity", "value",
		"inventory", "item", "tool", "weapon", "pet", "egg", "crate", "chest", "reward", "claim",
		"quest", "mission", "objective", "task", "daily", "streak", "timer", "countdown", "cooldown",
		"prompt", "interact", "spawn", "npc", "enemy", "boss", "mob", "team", "round", "match",
		"door", "key", "code", "teleport", "portal", "storage", "gift", "trade", "sell",
	},

	cfg = {
		titlePrefix = "Universal",
		folder = "Allain-Hub/scans",
		webhookOption = "DataScanWebhookUrl",
		secondsOption = "DataScanCaptureSeconds",
		defaultSeconds = 30,
		maxRemoteLines = 600,
		extraSections = nil,
	},
}

function DataScan.setup(opts)
	opts = opts or {}
	DataScan.Library = opts.Library or DataScan.Library
	DataScan.Options = opts.Options or DataScan.Options
	DataScan.getWebhook = opts.getWebhook or DataScan.getWebhook

	for key, value in pairs(opts) do
		if key ~= "Library" and key ~= "Options" and key ~= "getWebhook" and (key == "extraSections" or DataScan.cfg[key] ~= nil) then
			DataScan.cfg[key] = value
		end
	end

	if opts.keywords then
		DataScan.KEYWORDS = opts.keywords
	end

	local env = (getgenv and getgenv()) or shared
	env.__AllainDataScanActive = DataScan
	if DataScan.Library and type(DataScan.Library.OnUnload) == "function" and not DataScan.unloadBound then
		DataScan.unloadBound = true
		DataScan.Library:OnUnload(function()
			DataScan.capturing = false
			if env.__AllainDataScanActive == DataScan then
				env.__AllainDataScanActive = nil
			end
		end)
	end

	return DataScan
end

--//----------------------------------------------------------------------------------
--// Formatting helpers
--//----------------------------------------------------------------------------------

function DataScan.path(inst)
	local ok, full = pcall(function()
		return inst:GetFullName()
	end)
	full = ok and full or tostring(inst)
	return (full:gsub("^Players%.[^%.]+%.PlayerGui%.", "PlayerGui."):gsub("^Players%.[^%.]+%.", "LocalPlayer."))
end

function DataScan.fmt(value, depth)
	depth = depth or 0
	local kind = typeof(value)

	if kind == "string" then
		return string.format("%q", #value > 120 and (value:sub(1, 120) .. "...") or value)
	elseif kind == "Instance" then
		return "<" .. value.ClassName .. "> " .. DataScan.path(value)
	elseif kind == "table" then
		if depth >= 2 then
			return "{...}"
		end
		local parts, count = {}, 0
		pcall(function()
			for key, item in pairs(value) do
				count += 1
				if count > 10 then
					table.insert(parts, "...")
					break
				end
				table.insert(parts, tostring(key) .. "=" .. DataScan.fmt(item, depth + 1))
			end
		end)
		return "{" .. table.concat(parts, ", ") .. "}"
	elseif kind == "CFrame" then
		local p = value.Position
		return string.format("CFrame(%.1f, %.1f, %.1f)", p.X, p.Y, p.Z)
	elseif kind == "Vector3" then
		return string.format("V3(%.1f, %.1f, %.1f)", value.X, value.Y, value.Z)
	elseif kind == "Vector2" then
		return string.format("V2(%.1f, %.1f)", value.X, value.Y)
	elseif kind == "Color3" then
		return string.format("Color3(%d, %d, %d)", math.floor(value.R * 255 + 0.5), math.floor(value.G * 255 + 0.5), math.floor(value.B * 255 + 0.5))
	elseif kind == "BrickColor" then
		return "BrickColor(" .. tostring(value.Name) .. ")"
	elseif kind == "EnumItem" then
		return tostring(value)
	elseif kind == "number" then
		return (string.format("%.3f", value):gsub("%.?0+$", ""))
	end

	local ok, text = pcall(tostring, value)
	return ok and text or "?"
end

function DataScan.fmtArgs(packed)
	local parts = {}
	for i = 1, math.min(packed.n or #packed, 8) do
		local ok, text = pcall(DataScan.fmt, packed[i], 1)
		table.insert(parts, ok and text or "?")
	end
	return table.concat(parts, ", ")
end

function DataScan.attrs(inst)
	local parts = {}
	local ok, attrs = pcall(function()
		return inst:GetAttributes()
	end)
	if ok then
		for key, value in pairs(attrs) do
			table.insert(parts, tostring(key) .. "=" .. DataScan.fmt(value, 1))
		end
	end
	table.sort(parts)
	return #parts > 0 and (" @{" .. table.concat(parts, ", ") .. "}") or ""
end

function DataScan.describe(inst)
	local extra = ""

	if inst:IsA("ValueBase") then
		extra = " = " .. DataScan.fmt(inst.Value, 1)
	elseif inst:IsA("Humanoid") then
		extra = string.format(" (HP=%.1f/%.1f WalkSpeed=%.1f)", inst.Health, inst.MaxHealth, inst.WalkSpeed)
	elseif inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
		if inst.Text ~= "" then
			extra = " " .. DataScan.fmt(inst.Text)
		end
	elseif inst:IsA("ProximityPrompt") then
		extra = string.format(" (%s/%s hold=%.2fs dist=%.0f)", tostring(inst.ActionText), tostring(inst.ObjectText), inst.HoldDuration, inst.MaxActivationDistance)
	elseif inst:IsA("Model") and Players:GetPlayerFromCharacter(inst) then
		extra = " (player character)"
	end

	return string.format("%s [%s]%s%s", inst.Name, inst.ClassName, extra, DataScan.attrs(inst))
end

-- Groups identical siblings ("Coin [Model] x24") so a folder with hundreds of copies stays readable
function DataScan.tree(root, maxDepth, out, skipChars, cap)
	local start = #out
	cap = cap or DataScan.LINE_CAP

	local function walk(inst, depth)
		local ok, children = pcall(function()
			return inst:GetChildren()
		end)
		if not ok then
			return
		end

		local groups, order = {}, {}
		for _, child in ipairs(children) do
			local key = child.Name .. "\0" .. child.ClassName
			if not groups[key] then
				groups[key] = {}
				table.insert(order, key)
			end
			table.insert(groups[key], child)
		end

		for _, key in ipairs(order) do
			if #out - start >= cap then
				return
			end

			local group = groups[key]
			local child = group[1]
			table.insert(out, string.rep("  ", depth) .. DataScan.describe(child) .. (#group > 1 and ("  x" .. #group) or ""))

			local isCharacter = skipChars and child:IsA("Model") and Players:GetPlayerFromCharacter(child)
			if depth + 1 < maxDepth and not isCharacter and not child:IsA("Terrain") then
				walk(child, depth + 1)
			end
		end
	end

	table.insert(out, DataScan.describe(root))
	walk(root, 1)
	if #out - start >= cap then
		table.insert(out, string.format("... (section capped at %d lines)", cap))
	end
end

function DataScan.keywordOf(name)
	name = tostring(name):lower()
	for _, keyword in ipairs(DataScan.KEYWORDS) do
		if name:find(keyword, 1, true) then
			return keyword
		end
	end
	return nil
end

--//----------------------------------------------------------------------------------
--// Delivery: always try a local .txt first, then the webhook
--//----------------------------------------------------------------------------------

local function validWebhook(url)
	if typeof(url) ~= "string" then
		return nil
	end
	url = url:match("^%s*(.-)%s*$")
	if url:find("^https://discord%.com/api/webhooks/") or url:find("^https://discordapp%.com/api/webhooks/") then
		return url
	end
	return nil
end

function DataScan.getWebhookUrl()
	if DataScan.getWebhook then
		local ok, url = pcall(DataScan.getWebhook)
		if ok then
			local checked = validWebhook(url)
			if checked then
				return checked
			end
		end
	end
	local option = DataScan.Options and DataScan.Options[DataScan.cfg.webhookOption]
	return validWebhook(option and tostring(option.Value or "") or "")
end

function DataScan.httpRequest()
	return request or http_request or (syn and syn.request) or (fluxus and fluxus.request)
end

function DataScan.canWriteFile()
	return writefile ~= nil and makefolder ~= nil
end

local function ensureFolder(folder)
	local current = ""
	for part in tostring(folder):gmatch("[^/]+") do
		current = current == "" and part or (current .. "/" .. part)
		if not (isfolder and isfolder(current)) then
			pcall(makefolder, current)
		end
	end
end

function DataScan.saveLocal(text, kind)
	local folder = DataScan.cfg.folder
	if not folder or folder == "" or not DataScan.canWriteFile() then
		return nil
	end

	ensureFolder(folder)
	local safePrefix = tostring(DataScan.cfg.titlePrefix or "universal"):lower():gsub("[^%w%-_]", "-")
	local path = string.format("%s/%s-%d-%s.txt", folder, safePrefix, game.PlaceId, kind)
	local ok, err = pcall(writefile, path, text)
	if ok then
		return path
	end
	return nil, tostring(err)
end

function DataScan.send(title, summary, text, fileName)
	local url = DataScan.getWebhookUrl()
	local httpRequest = DataScan.httpRequest()
	if not url or not httpRequest then
		return false, "No webhook URL or executor HTTP support"
	end

	local boundary = "AllainScan" .. HttpService:GenerateGUID(false):gsub("-", "")
	local payload = HttpService:JSONEncode({
		username = "Allain-afk Data Scan",
		embeds = { { title = title, description = summary, color = 0x2D73FF } },
	})
	local body = table.concat({
		"--" .. boundary,
		'Content-Disposition: form-data; name="payload_json"',
		"Content-Type: application/json",
		"",
		payload,
		"--" .. boundary,
		'Content-Disposition: form-data; name="files[0]"; filename="' .. fileName .. '"',
		"Content-Type: text/plain; charset=utf-8",
		"",
		text,
		"--" .. boundary .. "--",
		"",
	}, "\r\n")

	local ok, res = pcall(httpRequest, {
		Url = url,
		Method = "POST",
		Headers = { ["Content-Type"] = "multipart/form-data; boundary=" .. boundary },
		Body = body,
	})
	local code = ok and type(res) == "table" and tonumber(res.StatusCode) or nil
	if ok and (code == nil or (code >= 200 and code < 300)) then
		return true
	end

	-- Attachment failed (413/429/etc): fall back to a few compact messages so the data still arrives
	local sent = 0
	for i = 1, #text, 1900 do
		if sent >= 8 then
			break
		end
		pcall(httpRequest, {
			Url = url,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode({
				username = "Allain-afk Data Scan",
				content = (sent == 0 and ("**" .. title .. "** (file upload failed, truncated)\n") or "") .. "```\n" .. text:sub(i, i + 1899) .. "\n```",
			}),
		})
		sent += 1
		task.wait(1.2)
	end
	return sent > 0
end

function DataScan.deliver(kind, summary, text)
	local path = DataScan.saveLocal(text, kind)
	local fileName = string.format("%s-%d-%s.txt", tostring(DataScan.cfg.titlePrefix or "universal"):lower():gsub("%s+", "-"), game.PlaceId, kind)
	local uploaded, uploadErr = false, nil

	if DataScan.getWebhookUrl() then
		local ok, sent = pcall(DataScan.send, string.format("🎯 %s: %s Scan", DataScan.cfg.titlePrefix or "Universal", kind == "static" and "Static" or "Live"), summary, text, fileName)
		if ok then
			uploaded = sent == true
		else
			uploadErr = tostring(sent)
		end
	end

	return { path = path, uploaded = uploaded, uploadErr = uploadErr }
end

--//----------------------------------------------------------------------------------
--// Static scan
--//----------------------------------------------------------------------------------

function DataScan.header(out, title)
	local placeName = "?"
	pcall(function()
		placeName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
	end)

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local camera = workspace.CurrentCamera

	table.insert(out, "==== " .. title .. " ====")
	table.insert(out, string.format("Game: %s | PlaceId %d | GameId %d | JobId %s", placeName, game.PlaceId, game.GameId, tostring(game.JobId)))
	table.insert(out, string.format("Player: %s (%d) | Players in server: %d | Executor: %s", player.Name, player.UserId, #Players:GetPlayers(), identifyexecutor and tostring(identifyexecutor()) or "?"))
	table.insert(out, "My position: " .. (root and DataScan.fmt(root.Position) or "no character"))
	table.insert(out, "Camera: " .. (camera and DataScan.fmt(camera.CFrame) or "none"))
	table.insert(out, "This scan is read-only: no remotes are fired and no state is changed.")
	table.insert(out, "")
end

function DataScan.section(out, name)
	table.insert(out, "")
	table.insert(out, "######## " .. name .. " ########")
end

local function collectRemotes()
	local remotes, seen = {}, {}
	for _, root in ipairs({ game:GetService("ReplicatedStorage"), workspace, player }) do
		local ok, descendants = pcall(function()
			return root:GetDescendants()
		end)
		if ok then
			for _, inst in ipairs(descendants) do
				if not seen[inst] and (inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") or inst:IsA("UnreliableRemoteEvent") or inst:IsA("BindableEvent")) then
					seen[inst] = true
					table.insert(remotes, string.format("%s [%s]", DataScan.path(inst), inst.ClassName))
				end
			end
		end
	end
	table.sort(remotes)
	return remotes
end

local function collectPrompts()
	local prompts = {}
	local ok, descendants = pcall(function()
		return workspace:GetDescendants()
	end)
	if not ok then
		return prompts
	end

	for _, inst in ipairs(descendants) do
		if inst:IsA("ProximityPrompt") then
			table.insert(prompts, string.format(
				"%s  Action=%q Object=%q Hold=%.2fs Dist=%.0f Enabled=%s LineOfSight=%s",
				DataScan.path(inst),
				tostring(inst.ActionText),
				tostring(inst.ObjectText),
				inst.HoldDuration,
				inst.MaxActivationDistance,
				tostring(inst.Enabled),
				tostring(inst.RequiresLineOfSight)
			))
			if #prompts >= 400 then
				table.insert(prompts, "... (capped at 400 prompts)")
				break
			end
		end
	end
	table.sort(prompts)
	return prompts
end

function DataScan.runStatic()
	local out = {}
	DataScan.header(out, DataScan.cfg.titlePrefix .. " - Static Scan")

	DataScan.section(out, "SERVICES & PLACE")
	table.insert(out, string.format("Workspace: %d descendants | ReplicatedStorage: %d descendants", #workspace:GetDescendants(), #game:GetService("ReplicatedStorage"):GetDescendants()))
	local lightingParts = {}
	for _, inst in ipairs(Lighting:GetChildren()) do
		table.insert(lightingParts, DataScan.describe(inst))
	end
	table.sort(lightingParts)
	for _, line in ipairs(lightingParts) do
		table.insert(out, line)
	end

	DataScan.section(out, "TEAMS")
	for _, team in ipairs(Teams:GetChildren()) do
		table.insert(out, DataScan.describe(team) .. (team:IsA("Team") and (" TeamColor=" .. tostring(team.TeamColor.Name)) or ""))
	end

	DataScan.section(out, "PLAYERS & CHARACTERS")
	for index, target in ipairs(Players:GetPlayers()) do
		if index > 16 then
			table.insert(out, "... (capped at 16 players)")
			break
		end

		local teamName = target.Team and target.Team.Name or (not target.Neutral and target.TeamColor.Name or "None")
		table.insert(out, string.format("-- %s (Display=%s, UserId=%d, Team=%s)%s", target.Name, target.DisplayName, target.UserId, teamName, DataScan.attrs(target)))

		for _, child in ipairs(target:GetChildren()) do
			if child.Name ~= "PlayerGui" and child.Name ~= "PlayerScripts" then
				DataScan.tree(child, 4, out, false, 300)
			end
		end

		local character = target.Character
		if character then
			table.insert(out, "  [Character Model @ " .. DataScan.path(character) .. "]" .. DataScan.attrs(character))
			DataScan.tree(character, 4, out, false, 300)
		end
	end

	DataScan.section(out, "WORKSPACE (depth 4)")
	DataScan.tree(workspace, 4, out, true, DataScan.LINE_CAP)

	DataScan.section(out, "REPLICATEDSTORAGE (depth 4)")
	local replicatedStorage = game:GetService("ReplicatedStorage")
	DataScan.tree(replicatedStorage, 4, out, true, DataScan.LINE_CAP)

	DataScan.section(out, "MODULESCRIPTS")
	local modules = {}
	for _, inst in ipairs(replicatedStorage:GetDescendants()) do
		if inst:IsA("ModuleScript") then
			table.insert(modules, DataScan.path(inst))
		end
	end
	table.sort(modules)
	table.insert(out, "Count: " .. #modules)
	for index, line in ipairs(modules) do
		if index > 400 then
			table.insert(out, "... (capped)")
			break
		end
		table.insert(out, line)
	end

	DataScan.section(out, "REMOTES")
	local remotes = collectRemotes()
	table.insert(out, "Count: " .. #remotes)
	for index, line in ipairs(remotes) do
		if index > DataScan.cfg.maxRemoteLines then
			table.insert(out, "... (capped)")
			break
		end
		table.insert(out, line)
	end

	DataScan.section(out, "PROXIMITYPROMPTS")
	local prompts = collectPrompts()
	table.insert(out, "Count: " .. #prompts)
	for _, line in ipairs(prompts) do
		table.insert(out, line)
	end

	DataScan.section(out, "KEYWORD-NAMED OBJECTS (" .. table.concat(DataScan.KEYWORDS, ", ") .. ")")
	local hits, order = {}, {}
	local scanned = 0
	for _, inst in ipairs(workspace:GetDescendants()) do
		scanned += 1
		if scanned > 250000 then
			table.insert(out, "... (stopped after 250,000 objects)")
			break
		end
		if scanned % 4000 == 0 then
			task.wait()
		end
		local keyword = DataScan.keywordOf(inst.Name)
		if keyword then
			local key = inst.Name .. " [" .. inst.ClassName .. "]"
			local group = hits[key]
			if not group then
				group = { key = key, count = 0, sample = DataScan.path(inst) }
				hits[key] = group
				table.insert(order, group)
			end
			group.count += 1
		end
	end
	table.sort(order, function(a, b)
		return a.count > b.count
	end)
	for index, group in ipairs(order) do
		if index > 250 then
			table.insert(out, "... (capped)")
			break
		end
		table.insert(out, string.format("%s x%d  e.g. %s", group.key, group.count, group.sample))
	end

	local playerGui = player:FindFirstChild("PlayerGui")
	if playerGui then
		DataScan.section(out, "PLAYERGUI (depth 5)")
		DataScan.tree(playerGui, 5, out, true, DataScan.LINE_CAP)
	end

	if DataScan.cfg.extraSections then
		local ok, err = pcall(DataScan.cfg.extraSections, out, DataScan)
		if not ok then
			table.insert(out, "Extra section failed: " .. tostring(err))
		end
	end

	local text = table.concat(out, "\n")
	local summary = string.format("PlaceId `%d` · GameId `%d`\n%d lines · %d players · %d remotes · %d prompts", game.PlaceId, game.GameId, #out, #Players:GetPlayers(), #remotes, #prompts)
	return DataScan.deliver("static", summary, text)
end

--//----------------------------------------------------------------------------------
--// Live capture
--//----------------------------------------------------------------------------------

function DataScan.installHook()
	local env = (getgenv and getgenv()) or shared
	env.__AllainDataScanActive = DataScan
	if env.__AllainDataScanHookInstalled then
		DataScan.hookInstalled = true
		return true
	end
	if DataScan.hookInstalled or not (hookmetamethod and getnamecallmethod) then
		return DataScan.hookInstalled
	end

	local wrap = newcclosure or function(func)
		return func
	end
	local inNcHook = false
	local old
	old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
		local active = env.__AllainDataScanActive
		if inNcHook or not active or not active.capturing or (checkcaller and checkcaller()) or typeof(self) ~= "Instance" then
			return old(self, ...)
		end
		local method = getnamecallmethod()
		if method == "FireServer" then
			inNcHook = true
			pcall(active.recordRemote, "OUT", self, method, table.pack(...))
			inNcHook = false
			return old(self, ...)
		elseif method == "InvokeServer" then
			inNcHook = true
			pcall(active.recordRemote, "OUT", self, method, table.pack(...))
			inNcHook = false
			-- Log the return so a request/response pair can be matched in the capture
			local results = table.pack(old(self, ...))
			if not inNcHook and active.capturing then
				inNcHook = true
				pcall(active.recordReturn, self, results)
				inNcHook = false
			end
			return table.unpack(results, 1, results.n)
		end
		return old(self, ...)
	end))

	env.__AllainDataScanHookInstalled = true
	DataScan.hookInstalled = true
	return true
end

function DataScan.recordRemote(direction, remote, method, packed)
	local cap = DataScan.cap
	if not cap then
		return
	end

	local byRemote = cap.remotes[remote]
	if not byRemote then
		byRemote = {}
		cap.remotes[remote] = byRemote
	end

	local key = direction .. method
	local group = byRemote[key]
	if not group then
		group = { direction = direction, remote = remote, method = method, count = 0, samples = {} }
		byRemote[key] = group
		table.insert(cap.remoteOrder, group)
	end

	group.count += 1
	if #group.samples < 3 then
		table.insert(group.samples, packed)
	end

	if group.count <= 5 and #cap.timeline < DataScan.TIMELINE_CAP then
		table.insert(cap.timeline, { t = os.clock() - cap.start, remote = remote, direction = direction, method = method, args = packed })
	end
end

function DataScan.recordReturn(remote, results)
	local cap = DataScan.cap
	if not cap then
		return
	end

	local byRemote = cap.remotes[remote]
	local group = byRemote and byRemote["OUTInvokeServer"]
	if group then
		if not group.returns then
			group.returns = {}
		end
		if #group.returns < 3 then
			table.insert(group.returns, results)
		end
	end
	if #cap.timeline < DataScan.TIMELINE_CAP then
		table.insert(cap.timeline, { t = os.clock() - cap.start, text = string.format("RETURN %s -> (%s)", DataScan.path(remote), DataScan.fmtArgs(results)) })
	end
end

function DataScan.note(text)
	local cap = DataScan.cap
	if cap and #cap.timeline < DataScan.TIMELINE_CAP then
		table.insert(cap.timeline, { t = os.clock() - cap.start, text = text })
	end
end

local function connect(cap, signal, callback)
	local ok, connection = pcall(function()
		return signal:Connect(callback)
	end)
	if ok and connection then
		table.insert(cap.connections, connection)
	end
end

local function watchRemotes(cap, root)
	local ok, descendants = pcall(function()
		return root:GetDescendants()
	end)
	if not ok then
		return
	end

	for _, inst in ipairs(descendants) do
		if inst:IsA("RemoteEvent") or inst:IsA("UnreliableRemoteEvent") then
			connect(cap, inst.OnClientEvent, function(...)
				DataScan.recordRemote("IN", inst, "OnClientEvent", table.pack(...))
			end)
		end
	end
end

local function watchCharacter(cap, target, character)
	connect(cap, character.AttributeChanged, function(name)
		DataScan.note(string.format("CharAttr[%s] %s = %s", target.Name, name, DataScan.fmt(character:GetAttribute(name), 1)))
	end)
end

local function watchPlayer(cap, target)
	connect(cap, target.AttributeChanged, function(name)
		DataScan.note(string.format("PlayerAttr[%s] %s = %s", target.Name, name, DataScan.fmt(target:GetAttribute(name), 1)))
	end)

	local character = target.Character
	if character then
		watchCharacter(cap, target, character)
	end

	connect(cap, target.CharacterAdded, function(newCharacter)
		DataScan.note(string.format("CharacterAdded %s -> %s", target.Name, newCharacter.Name))
		task.delay(1, function()
			if DataScan.cap == cap then
				watchCharacter(cap, target, newCharacter)
			end
		end)
	end)
end

function DataScan.runCapture(seconds)
	local cap = {
		start = os.clock(),
		remotes = {},
		remoteOrder = {},
		timeline = {},
		spawned = {},
		spawnGroups = {},
		spawnOrder = {},
		gui = {},
		guiOrder = {},
		connections = {},
	}
	DataScan.cap = cap

	local hooked = DataScan.installHook()
	local replicatedStorage = game:GetService("ReplicatedStorage")

	for _, root in ipairs({ replicatedStorage, workspace, player }) do
		watchRemotes(cap, root)
	end
	-- Remotes created after the capture starts (per-round systems) are watched too
	connect(cap, replicatedStorage.DescendantAdded, function(inst)
		if inst:IsA("RemoteEvent") or inst:IsA("UnreliableRemoteEvent") then
			connect(cap, inst.OnClientEvent, function(...)
				DataScan.recordRemote("IN", inst, "OnClientEvent", table.pack(...))
			end)
		end
	end)

	for _, target in ipairs(Players:GetPlayers()) do
		watchPlayer(cap, target)
	end
	connect(cap, Players.PlayerAdded, function(target)
		if DataScan.cap == cap then
			watchPlayer(cap, target)
		end
	end)

	connect(cap, ProximityPromptService.PromptTriggered, function(prompt, triggerPlayer)
		DataScan.note(string.format("PromptTriggered %s by %s", DataScan.path(prompt), triggerPlayer and triggerPlayer.Name or "?"))
	end)

	local playerGui = player:FindFirstChild("PlayerGui")
	local ok, descendants = pcall(function()
		return player:GetDescendants()
	end)
	if ok then
		for _, inst in ipairs(descendants) do
			if inst:IsA("ValueBase") and not (playerGui and inst:IsDescendantOf(playerGui)) then
				local last = inst.Value
				connect(cap, inst.Changed, function()
					DataScan.note(string.format("Value %s: %s -> %s", DataScan.path(inst), DataScan.fmt(last, 1), DataScan.fmt(inst.Value, 1)))
					last = inst.Value
				end)
			end
		end
	end

	if playerGui then
		local count = 0
		for _, inst in ipairs(playerGui:GetDescendants()) do
			if (inst:IsA("TextLabel") or inst:IsA("TextButton")) and count < 3000 then
				count += 1
				connect(cap, inst:GetPropertyChangedSignal("Text"), function()
					local group = cap.gui[inst]
					if not group then
						group = { path = DataScan.path(inst), first = inst.Text, count = 0 }
						cap.gui[inst] = group
						table.insert(cap.guiOrder, group)
					end
					group.count += 1
					group.last = inst.Text
				end)
			end
		end
	end

	connect(cap, workspace.DescendantAdded, function(inst)
		if not (inst:IsA("BasePart") or inst:IsA("Model") or inst:IsA("Folder") or inst:IsA("Tool")) then
			return
		end
		task.defer(function()
			if not inst.Parent then
				return
			end
			local ancestor = inst.Parent
			while ancestor and ancestor ~= workspace do
				if cap.spawned[ancestor] then
					return
				end
				ancestor = ancestor.Parent
			end
			local key = inst.Name .. " [" .. inst.ClassName .. "] in " .. DataScan.path(inst.Parent)
			local group = cap.spawnGroups[key]
			if not group then
				group = { key = key, count = 0, removed = 0, sample = DataScan.describe(inst) }
				cap.spawnGroups[key] = group
				table.insert(cap.spawnOrder, group)
			end
			group.count += 1
			cap.spawned[inst] = group
		end)
	end)
	connect(cap, workspace.DescendantRemoving, function(inst)
		local group = cap.spawned[inst]
		if group then
			group.removed += 1
			cap.spawned[inst] = nil
		end
	end)

	DataScan.capturing = true
	local lastNotified = 0
	while os.clock() - cap.start < seconds and not (DataScan.Library and DataScan.Library.Unloaded) do
		task.wait(1)
		local elapsed = math.floor(os.clock() - cap.start)
		if elapsed - lastNotified >= 15 and elapsed < seconds then
			lastNotified = elapsed
			if DataScan.Library then
				DataScan.Library:Notify(string.format("Live capture: %ds left", seconds - elapsed), 2)
			end
		end
	end
	DataScan.capturing = false

	for _, connection in ipairs(cap.connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	if DataScan.Library and DataScan.Library.Unloaded then
		return false
	end

	local out = {}
	DataScan.header(out, string.format("%s - Live Capture (%ds)", DataScan.cfg.titlePrefix, seconds))
	table.insert(out, "Outgoing remote logging: " .. (hooked and "ON" or "OFF (executor lacks hookmetamethod)"))
	table.insert(out, "")

	DataScan.section(out, "TIMELINE (first 5 calls per remote + attribute/value/prompt changes)")
	for _, entry in ipairs(cap.timeline) do
		if entry.text then
			table.insert(out, string.format("[%6.2fs] %s", entry.t, entry.text))
		else
			table.insert(out, string.format("[%6.2fs] %s %s:%s(%s)", entry.t, entry.direction, DataScan.path(entry.remote), entry.method, DataScan.fmtArgs(entry.args)))
		end
	end

	DataScan.section(out, "REMOTES (by call count, with sample args)")
	table.sort(cap.remoteOrder, function(a, b)
		return a.count > b.count
	end)
	for _, group in ipairs(cap.remoteOrder) do
		table.insert(out, string.format("%s %s:%s x%d", group.direction, DataScan.path(group.remote), group.method, group.count))
		for _, sample in ipairs(group.samples) do
			table.insert(out, "    (" .. DataScan.fmtArgs(sample) .. ")")
		end
		if group.returns then
			for _, results in ipairs(group.returns) do
				table.insert(out, "    -> (" .. DataScan.fmtArgs(results) .. ")")
			end
		end
	end

	DataScan.section(out, "GUI TEXT CHANGES (by change count)")
	table.sort(cap.guiOrder, function(a, b)
		return a.count > b.count
	end)
	for index, group in ipairs(cap.guiOrder) do
		if index > 100 then
			table.insert(out, "... (capped)")
			break
		end
		table.insert(out, string.format("%s x%d: %s -> %s", group.path, group.count, DataScan.fmt(group.first), DataScan.fmt(group.last or "")))
	end

	DataScan.section(out, "NEW WORKSPACE OBJECTS")
	table.sort(cap.spawnOrder, function(a, b)
		return a.count > b.count
	end)
	for index, group in ipairs(cap.spawnOrder) do
		if index > 150 then
			table.insert(out, "... (capped)")
			break
		end
		table.insert(out, string.format("%s x%d (removed %d)\n    %s", group.key, group.count, group.removed, group.sample))
	end

	DataScan.cap = nil

	local summary = string.format("%ds capture · %d remotes active · %d timeline events · %d GUI labels changed · %d spawn groups", seconds, #cap.remoteOrder, #cap.timeline, #cap.guiOrder, #cap.spawnOrder)
	return DataScan.deliver("live", summary, table.concat(out, "\n"))
end

--//----------------------------------------------------------------------------------
--// Entry point & UI
--//----------------------------------------------------------------------------------

function DataScan.start(kind, seconds)
	if DataScan.busy then
		if DataScan.Library then
			DataScan.Library:Notify("A scan is already running...", 2)
		end
		return false
	end

	local hasWebhook = DataScan.getWebhookUrl() ~= nil
	if not hasWebhook and not DataScan.canWriteFile() then
		if DataScan.Library then
			DataScan.Library:Notify("Enter a Discord webhook URL, or run this in an executor with file access.", 4)
		end
		return false
	end
	if hasWebhook and not DataScan.httpRequest() then
		if DataScan.Library then
			DataScan.Library:Notify("Your executor doesn't support HTTP requests.", 4)
		end
		return false
	end

	DataScan.busy = true
	task.spawn(function()
		local ok, result
		if kind == "live" then
			seconds = math.clamp(math.floor(tonumber(seconds) or DataScan.cfg.defaultSeconds), 5, 300)
			if DataScan.Library then
				DataScan.Library:Notify(string.format("Live capture started (%ds). Play normally so calls are recorded.", seconds), 6)
			end
			ok, result = pcall(DataScan.runCapture, seconds)
		else
			if DataScan.Library then
				DataScan.Library:Notify("Scanning game data...", 3)
			end
			ok, result = pcall(DataScan.runStatic)
		end

		DataScan.busy = false
		DataScan.capturing = false

		if not ok then
			warn("[DataScan] Scan error: " .. tostring(result))
			if DataScan.Library then
				DataScan.Library:Notify("Scan failed: " .. tostring(result):sub(1, 100), 6)
			end
		elseif result and DataScan.Library then
			local where = result.path and ("saved to " .. result.path) or "not saved locally"
			if result.uploaded then
				DataScan.Library:Notify("Scan sent to Discord (" .. where .. ").", 5)
			elseif hasWebhook then
				DataScan.Library:Notify("Webhook failed; scan " .. where .. ".", 6)
			else
				DataScan.Library:Notify("Scan " .. where .. ".", 5)
			end
		elseif DataScan.Library and not DataScan.Library.Unloaded then
			DataScan.Library:Notify("Scan finished but nothing was delivered.", 5)
		end
	end)
	return true
end

function DataScan.BuildUI(tab, opts)
	DataScan.setup(opts)

	local webhookOption = DataScan.cfg.webhookOption
	local secondsOption = DataScan.cfg.secondsOption

	local webhookBox = tab:AddGroupbox({
		Side = "Left",
		Name = "Discord",
		IconName = "send",
	})

	webhookBox:AddInput(webhookOption, {
		Text = "Scan Webhook URL",
		Placeholder = "https://discord.com/api/webhooks/...",
		ClearTextOnFocus = false,
		Tooltip = "Where static scans and live captures are uploaded. Leave empty to keep captures local only.",
	})

	webhookBox:AddLabel("Scans are also saved to your executor's workspace when file access is available.", true)

	local scanBox = tab:AddGroupbox({
		Side = "Right",
		Name = "Data Scan",
		IconName = "search",
	})

	scanBox:AddButton({
		Text = "Send Static Scan",
		Tooltip = "Dumps players, characters, Workspace, ReplicatedStorage, remotes, ProximityPrompts and PlayerGui",
		Func = function()
			DataScan.start("static")
		end,
	})

	scanBox:AddDivider()

	scanBox:AddSlider(secondsOption, {
		Text = "Capture Length",
		Default = DataScan.cfg.defaultSeconds,
		Min = 5,
		Max = 300,
		Rounding = 0,
		Suffix = "s",
	})

	scanBox:AddButton({
		Text = "Start Live Capture",
		Tooltip = "Records incoming/outgoing remote calls, attributes, values, prompts and spawned objects while you play",
		Func = function()
			local option = DataScan.Options and DataScan.Options[secondsOption]
			DataScan.start("live", option and option.Value or DataScan.cfg.defaultSeconds)
		end,
	})

	scanBox:AddLabel("Run the static scan after the game has loaded your character; run a live capture while performing the action you want to map.", true)
end

return DataScan
