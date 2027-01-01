--// Allain Automation Loader \\--
-- Public entry point for every game. Detects which game you're in and loads its script.
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/Allain-afk/Allain-Hub/main/loader.lua"))()
-- Game scripts live in games-obfuscated/ next to this file in the same repo.

local repo = "https://raw.githubusercontent.com/Allain-afk/Allain-Hub/main/"

-- Detection order: universe GameId, then PlaceId, then a name match on the place's title.
-- Fill in the IDs (run `print(game.GameId, game.PlaceId)` in-game) so copycat games with
-- similar names can't trigger the wrong script. Name matching is only a fallback.
local GAMES = {
	{
		name = "Break and Steal an Egg",
		file = "games-obfuscated/break-and-steal-an-egg.obfuscated.lua",
		gameIds = {},
		placeIds = {},
		nameMatches = { "break and steal" },
	},
	{
		name = "Steal a Balut",
		file = "games-obfuscated/steal-a-balut.obfuscated.lua",
		gameIds = { 10771643321 },
		placeIds = { 90773083590844 },
		nameMatches = { "steal a balut" },
	},
	{
		name = "Run a Sari-Sari Store",
		file = "games-obfuscated/run-a-sari-sari-store.obfuscated.lua",
		gameIds = { 10126644530 },
		placeIds = { 104178853788462 },
		nameMatches = { "run a sari sari", "run a sari-sari" }, -- not "My Sari-Sari Store" (different game)
	},
	{
		name = "Karinderya",
		file = "games-obfuscated/karinderya.obfuscated.lua",
		gameIds = { 10648820673 },
		placeIds = { 116497287371701 },
		nameMatches = { "karinderya" },
	},
	{
		name = "Ride a Pet",
		file = "games-obfuscated/ride-a-pet.obfuscated.lua",
		gameIds = { 10035204815 },
		placeIds = { 124216119978534 },
		nameMatches = { "ride a pet" },
	},
	{
		name = "Bloxstrike",
		file = "games-obfuscated/bloxstrike.obfuscated.lua",
		gameIds = { 114234929420007 },
		placeIds = { 114234929420007 },
		nameMatches = { "bloxstrike", "blox strike" },
	},
	{
		name = "Driving Empire",
		file = "games-obfuscated/driving-empire.obfuscated.lua",
		gameIds = { 1202096104 },
		placeIds = { 3351674303 },
		nameMatches = { "driving empire" },
	},
	{
		name = "Untitled Boxing Game",
		file = "games-obfuscated/untitled-boxing-game.obfuscated.lua",
		gameIds = { 4730278139 },
		placeIds = { 13621938427 },
		nameMatches = { "untitled boxing game" },
	},
	{
		name = "Mechanic Legends",
		file = "games-obfuscated/mechanic-legends.obfuscated.lua",
		gameIds = { 9979684281 },
		placeIds = { 82854191372599 },
		nameMatches = { "mechanic legends" },
	},
	{
		name = "Build A Boat For Treasure",
		file = "games-obfuscated/build-a-boat-for-treasure-obf.lua",
		gameIds = { 210851291 },
		placeIds = { 537413528 },
		nameMatches = { "build a boat for treasure" },
	},
	{
		name = "Command Huge Armies",
		file = "games-obfuscated/command-huge-armies.obfuscated.lua",
		gameIds = { 10775042455 },
		placeIds = { 97821211884645, 131274536397853 },
		nameMatches = { "command huge armies" },
	},
	{
		name = "Are you lonely",
		file = "games-obfuscated/are-you-lonely-relapse.obfuscated.lua",
		gameIds = { 6318887244 },
		placeIds = { 18649596490 },
		nameMatches = { "are you lonely" },
	},
}

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local function notify(text)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Allain Automation",
			Text = text,
			Duration = 8,
		})
	end)
end

local function hasId(list, id)
	for _, v in ipairs(list) do
		if v == id then
			return true
		end
	end
	return false
end

local function detectGame()
	for _, entry in ipairs(GAMES) do
		if hasId(entry.gameIds, game.GameId) or hasId(entry.placeIds, game.PlaceId) then
			return entry
		end
	end

	local ok, info = pcall(function()
		return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
	end)
	local placeName = (ok and type(info) == "table" and type(info.Name) == "string") and info.Name:lower() or ""
	if placeName ~= "" then
		for _, entry in ipairs(GAMES) do
			for _, pattern in ipairs(entry.nameMatches) do
				if placeName:find(pattern, 1, true) then
					return entry
				end
			end
		end
	end
	return nil, placeName
end

local entry, placeName = detectGame()
if not entry then
	-- No dedicated script for this game: fall back to the game-agnostic hub
	-- (Player ESP, Anti-AFK, Low Power, FPS unlock, Rejoin/Server Hop, Discord webhook)
	local okGeneric, genericSource = pcall(function()
		return game:HttpGet(repo .. "games-obfuscated/universal-hub.obfuscated.lua")
	end)
	local genericChunk, genericErr = false, nil
	if okGeneric and type(genericSource) == "string" then
		genericChunk, genericErr = loadstring(genericSource)
	end
	if genericChunk then
		return genericChunk()
	end

	local msg = string.format(
		"Unsupported game (%s | GameId %d, PlaceId %d).",
		placeName ~= "" and placeName or "unknown",
		game.GameId,
		game.PlaceId
	)
	warn("[Allain Loader] " .. msg .. " Universal hub failed: " .. tostring(genericErr or genericSource))
	notify(msg)
	return
end

local okFetch, source = pcall(function()
	return game:HttpGet(repo .. entry.file)
end)
if not okFetch or type(source) ~= "string" then
	warn("[Allain Loader] Failed to download " .. entry.name .. " script: " .. tostring(source))
	notify("Failed to download the " .. entry.name .. " script.")
	return
end

local chunk, compileErr = loadstring(source)
if not chunk then
	warn("[Allain Loader] Failed to compile " .. entry.name .. " script: " .. tostring(compileErr))
	notify("Failed to load the " .. entry.name .. " script.")
	return
end

return chunk()
