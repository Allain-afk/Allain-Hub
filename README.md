# Allain Automation — Keyless Scripts by Allain

Keyless automation scripts for Roblox. One loadstring works for every supported game: it detects which game you're in and loads the right script.

| Game | Version |
| --- | --- |
| Break and Steal an Egg | v4.0.0 |
| Steal a Balut | v0.2 (beta) |
| Run a Sari-Sari Store | v0.2 (beta) |
| Karinderya | v0.1 |
| Ride a Pet | v1.0.2 |
| Bloxstrike | v0.1 |
| Driving Empire | v0.3.6 |
| Command Huge Armies | v0.1 (beta) |

## How to run

Paste this into your executor and run it while in a supported game:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Allain-afk/Allain-Hub/main/loader.lua"))()
```

Press **RightControl** on PC (or use the floating menu button / header minimize button on mobile) to show or hide the menu. You can change the keybind, floating button, and UI Scale in the **Settings** tab.

## Break and Steal an Egg

### Features

**Automation**
- **Zone Auto-Farm**: runs to eggs in the zones you pick (Zones 1–14 including Mount Olympus, plus automatic `EggConfig` discovery for future updates) and breaks them with the in-game Auto Swing. Filter by egg type, minimum luck (accepts K/M/B/T/Qa, e.g. `500B`) and priority (closest, highest luck, lowest HP).
- **Auto-Take Hatched Pets**: runs to a hatched pet's Steal prompt, takes it with E and carries it back to your plot. It ignores guards and retries every 2s until the pet is banked, then switches back to the pickaxe. Filter by pet, rarity, minimum Cash/s, worst plot pet, or Always Take traits including **Unindexed** (`Collector` support), **Unindexed (Mutation)** (per-page targeting across Gold, Diamond, Lightning, Frozen, Angelic, Hacker, Time, and Void), Mutated, Gold, Diamond, and weight brackets.
- **Guard avoidance** (egg farming): skips eggs near guards and backs off when a guard chases you.
- **Pickaxe guardrail**: switches back to your pickaxe (hotbar slot 1) if you're holding something else.
- **Auto-Progression, Smart Plot Swap, Index, Auto-Enchant & Boosts Dashboard**: equips your best pet (with `Protect Luck/Gem Enchants` + **Smart Swap Around Protected** to upgrade your weakest non-protected plot slot from Backpack without wiping utility/Greedy/Team pets), headlessly buys pickaxes and trails, upgrades your plot and treadmill immediately after rejoin/hop without touching shop booths, claims free **Offline Rewards** popups, enables in-game Auto Swing, auto-claims Ready **Normal** (`Claim`) and **Mutation** (`ClaimAllMutations`) Index rewards with live 80% Bat Skin progress across all 8 mutation pages, remotely rolls Pickaxe or Animal enchants via **Auto Enchant** (`EnchantRequest`, with Min Gem Reserve, Max Rolls cap, Protect Epic+ Enchants lock, Pity tracker, and Discord hit alerts), and displays live Hatch Luck / Gem multipliers, Server Luck timer, Pickaxe enchant & pity counter, all 8 Mastery levels, live Gems/hr & Speed/hr rates with Mastery Next-Level ETAs, and Greedy Earner / Equip Best conflict checks.
- **Auto Treadmill & Mounts**: dismounts, optionally respawns to your base when far away (`Respawn to Return Fast`, carry-safe & ETA-gated), runs onto your plot Treadmill, trains `SpeedPower` to an optional Target Speed (e.g. `3T` for Zone 14) with live `+Speed/s` & ETA, yields to Farm/Take/Merge, pauses Auto-WASD & Auto Re-Mount, and supports `Auto Pick Best Mount` (`RideableBest`).
- **Server & Event Tools**: 1-click **Rejoin Same Server**, **Server Hop** to a fresh non-full server (skipping recently visited servers), optional **Auto-Hop When Server Luck Ends**, and Discord alerts for **Server Luck**, **Titanic Egg**, and **Weather** events.

All movement uses your character's normal in-game speed. The script never changes WalkSpeed and never teleports.

**Eggs**
- **Auto-Merge Pets**: merges 3 of the same pet from your inventory at the Merge Machine (never touches pets placed on your plot), with species/rarity filters, protected traits, Keep Heaviest Per Species, Preview Merges (showing combined KG and estimated post-hatch Cash/s), and automatic placement of merged eggs on your plot.
- **Auto-Sell Junk Inventory**: batch-sells unwanted Backpack pets (`BackpackSellRemote`, up to 200 per request; Merge Eggs and plot pets are never touched) with Dry-Run `Preview Sell`, Double-Click `Sell Now`, Min Backpack trigger, explicit `Rarities to Sell` (empty = sell nothing), Protected Traits (`Enchanted`, `Mutated`, `Gold`, `Diamond`, `BIG`, `HUGE`, `TITANIC`, `Unindexed`), `Never Sell Species`, `Keep Heaviest` per species, and **Protect Merge Triplets** so ready 3x Auto-Merge groups are never sold.
- **Merge Eggs, Auto-Hatch & Merged Egg List**: live list of every growing and ready merged egg on your plot (plus unplaced merge eggs in your inventory) with its species, `WeightKg`, **calculated post-hatch Cash/s** (calibrated live from your plot's `PlacedAnimals` while dividing out per-pet `More Money` / `Celestial Bond` enchants so unenchanted eggs aren't skewed), countdown timer, total post-hatch Cash/s, optional 3D overhead timers, and **Auto-Hatch Ready Eggs** (remotely hatches ready plot eggs without interrupting farming, with Backpack capacity safety, optional post-hatch Equip Best respecting protected enchants, and Discord hatch alerts).
- **Special Eggs**: Interrupt Farm for Titanic Eggs (30x luck) and Prioritize Lucky Eggs.
- **Egg ESP**: highlight high-luck eggs through walls with rarity colors, minimum luck filter, and optional chams.

**Visuals**
- Player, pet, egg and guard ESP, with rarity colors and Cash/s filters.

**Alerts & Power**
- Anti-AFK (WASD mover) and auto-reconnect.
- Low Power mode (stops 3D rendering; FPS cap optional).
- FPS Boost: Unlock FPS, Potato Mode (plain materials), optional pet-texture removal, no shadows / effects / particles, lowest graphics quality, and **Sync Game Perf Settings** (`Performance Mode` ON, `View Others/My Pets`, `View My Eggs`, and `Screen Effects` OFF). Everything is restored when turned off.
- Discord webhook alerts for rare pets (with a follow-up saying who took them), missed wanted pets (with the reason), progress reports and farm summaries (including your 5 most recent pets banked at your plot).

### Default keybinds

| Key | Toggles |
| --- | --- |
| RightControl | Menu |
| H | Zone Auto-Farm |
| Q | Anti-AFK mover |
| T | Player ESP |
| P | Pet ESP |
| G | Egg ESP |
| L | Low Power mode |

Change any keybind in the menu. Your settings are saved automatically.

## Steal a Balut

### Features

**Automation**
- **Egg Auto-Farm**: runs to baluts and breaks them with the in-game Auto Swing (or by clicking with your Asarol). Filter by zone, rarity and max HP; pick the closest, lowest HP or highest rarity egg first.
- **Auto-Steal Pets**: runs to wild pets, holds E on them and walks them home to your base. Filter by rarity and minimum income; pets that would despawn before you get there are skipped.
- **Always Take Pets I Hatch**: takes the pet from every egg the farm breaks, even with only Egg Auto-Farm on.
- **Auto Equip Best** after each pet reaches your base.
- **Auto Equip Best Asarol**: equips your strongest owned Asarol before farming, since your Asarol's power sets your egg damage. The first time, it equips each Asarol once to measure it, then remembers the results.
- **Guard avoidance**: skips eggs and pets near guards and backs off when a guard is alerted or chasing.
- Gets off the Trisikad before walking.

All movement uses your character's normal in-game speed. The script never changes WalkSpeed and never teleports.

**Visuals**
- Egg ESP (rarity, HP, zone) and wild pet ESP (rarity, income, mutation, time left), with a rarity filter.

**Alerts & Scan**
- Rare wild pet alerts (in-game and Discord), and an optional Discord message for each stored pet.
- Game Data Scan: sends the game's structure and a live capture of your actions to a Discord webhook as a .txt file.

### Default keybinds

| Key | Toggles |
| --- | --- |
| RightControl | Menu |
| H | Egg Auto-Farm |
| J | Auto-Steal |
| G | Egg ESP |
| P | Wild Pet ESP |

## Run a Sari-Sari Store

Beta. Store actions use the same prompts and buttons a player uses.

### Features

**Customers**
- **Auto Serve**: taps the shelves for each item the customer at your counter asks for.
- **Auto Checkout**: rings up finished orders and gives the exact change, and confirms KashG payments (optional).
- **Auto Answer Pay Later (beta)**: accepts or declines utang requests.

**Store**
- **Auto Open 24/7**: flips your sign back to Open whenever the store closes, including at night.
- **Auto Clean**: grabs the broom when there's dirt and sweeps every pile.
- **Auto Collect Piso WiFi** and **Return to Store When Idle**.
- **Auto Hit**: throws your weapon (Tsinelas, Kawali, ...) at your sleeping workers, and at thieves, runners and scammers near your store (beta).

**Stock**
- **Auto Pick Up Order Boxes** from your truck bay.
- **Auto Restock**: fills shelves below a set level from the boxes you carry.
- **Auto Order**: orders a box of each product that runs low, keeping a minimum balance. Counts shelves, carried boxes and waiting deliveries.
- **Auto Trash Empty Boxes (beta)**.

**Player**
- Walk speed, jump power, noclip and fly (WASD, Space up, Left Ctrl down).
- FPS Boost: Unlock FPS, Potato Mode, no shadows / effects / particles, lowest graphics quality. Everything is restored when turned off.
- Anti-AFK.

**Alerts & Scan**
- Discord webhook: store summaries, level-ups and shoplift alerts.
- Game Data Scan, Deep Scan and Live Capture for building new features.

Coming next: Auto E-Load, Auto Pay Electricity Bill, Auto New Branch, Auto Unlock Licenses, Auto Shelf / Buy Best Value.

### Default keybinds

| Key | Toggles |
| --- | --- |
| RightControl | Menu |
| H | Auto Serve |
| J | Auto Restock |
| F | Fly |

## Karinderya

First release. Uses the same prompts and remotes a player uses; movement stays at your normal in-game speed.

### Features

**Automation**
- **Auto Take Order**: uses the counter's Take Order prompt and reads the customer's order with `GetCounterInfo` / `CounterSnapshot`.
- **Auto Seat Customers**: assigns each customer to a free seat at your closest owned table with `AssignNPC` (seating is confirmed before the next order is taken).
- **Auto Serve Food**: picks cooked plates off the `Serve` rack and walks them to the correct table and chair (`Serve1` / `Serve2`), matching the plate's `OrderKey` to the seated customer.
- **Auto Open 24/7**: turns the sign back to Open when the store closes, including at night.
- **Auto Wash Dishes**: holds the Sink Wash prompt while dirty dishes are stacked (the 30s hold the game expects).
- **Auto Clean Trash**: holds the Clean Up prompt on nearby trash piles (2.2s each), with a configurable radius.
- **Auto Trash Bags (beta)**: picks up garbage bags and throws them in the Garbage Truck.
- **Auto Catch Runaways**: chases customers who run off and uses `RunawaySwing` + `HitRunawayEvent` with your Pan (or another weapon).
- **Auto Restock (beta)**: buys low ingredients at the Grocery. The `BuyIngredient` argument shape isn't in the scans yet, so it verifies the count actually moved and backs off if it didn't (Rice, Egg and Condiments by default, or every ingredient).
- **Return When Idle**: walks back to your counter when nothing else needs doing.

**Visuals**
- **Objective ESP**: ready plates (green), customers waiting for food (yellow), dirty dishes (blue), trash piles (orange) and runaway customers (red).

**Player & Alerts**
- Walk speed, jump power, noclip, fly (WASD, Space up, Left Ctrl down), Anti-AFK.
- FPS Boost: Unlock FPS, Potato Mode, no shadows / effects / particles, lowest graphics quality. Everything is restored when turned off.
- Discord webhook session summaries and the shared Data Scan (static scan + live capture) for filling in the remaining features.

### Default keybinds

| Key | Toggles |
| --- | --- |
| RightControl | Menu |
| H | Auto Take Order |
| G | Objective ESP |
| F | Fly |

Coming next: softdrink orders, Ihaw grill, workers/permits and auto furniture upgrades.

## Executor requirements

- `loadstring` and `game:HttpGet` are required.
- Simulated input (`VirtualInputManager`) is used for Auto-Take (holding E) and the pickaxe guardrail.
- `request` / `http_request` is needed for Discord webhooks.
- `queue_on_teleport` is needed for auto-reconnect.

## Credits

Script by Allain. The UI is built on the Obsidian / Alexandria UI library by deividcomsono (MIT license, see `LICENSE`; docs: https://docs.mspaint.cc/obsidian).

## Ride a Pet

### Features

- **Egg Automation (`v1.0.2`)**:
  - **Auto Collect Eggs**: flies map-wide to active eggs filtered by minimum rarity, specific target eggs, and priority (`Highest Rarity`, `Highest Luck`, `Nearest`, `Farthest`), tracks `BreakAt` carry deadlines, automatically relays >250-stud carries near your plot perimeter to reset the carry timer, and includes **Quick Queue Egg** controls (**Refresh Active Eggs**, **Queue Selected Egg**, **Clear Queue**) plus **Deliver Basket Now** and **Teleport To Plot** actions.
  - **Auto Plant & Hatch**: plants highest-luck `Egg` tools onto open plot spots (with minimum rarity filter) and hatches `Ready` eggs on your plot automatically.
- **Auto Pets & Progression**:
  - **Auto Place / Swap Pets**: places your highest-scoring pets (`Income × Weight × MutationBonus`) on open plot slots and swaps out weaker placed pets (>5% upgrade).
  - **Auto Feed Pets**: automatically equips and feeds selected food items to your placed pets.
  - **Auto Shop & Rebirth**: listens to restocks to buy selected **Food** and **Radars / Gears** while preserving your **Keep Cash** reserve, plus **Auto Rebirth** and **Auto Claim Index Reward**.
- **Egg & Player ESP**: shows every wild egg on the map through walls (filtering out other players' private eggs) with rarity colors, mutation, weight, distance, and 30-highlight cap, alongside customizable **Player ESP** with unique player colors and overhead stats.
- **Movement, Server & Performance**: **Speed Boost** (pauses during farm flight), **Infinite Jump**, **Noclip**, **Instant Pickup** (`ProximityPrompt` 0s hold with clean restore), **Anti-AFK**, **Server Hop** (`Least Players`, `Most Players`, `Random`), **Rejoin**, **Job ID** join/copy, **Auto Load on Teleport**, **FPS Cap**, **Graphics Optimizer**, draggable **FPS & Ping HUD**, and **Data Scan** Discord webhook tools.

## Driving Empire

### Features

- **Jobs Automation (`v0.3.6`)**:
  - **Delivery Farm**: supports **On Foot** and **Vehicle + Trailer** transport modes (`SemiHitchAttachment` / `GooseHitchAttachment` / `HitchAttachment` detection with cached-root lockstep glide, automatic anti-drift braking while loading/dropping off, and softer landings), automatically starts Delivery shifts (`SetDeliveryMode` + `RequestStartJobSession` with `DeliveryJobPad` `JobPadPrompt` hold fallback), resolves pickup & drop-off targets cleanly (`DeliveryLocationEffects`, `DeliveryTargetAnchor`, `DestinationTrackedChanged`, and hub `DeliveryJobPad` fallback), loads packages up to capacity (`DeliveryLocationInteracted`), and completes deliveries with streaming wait & safe drop-off pacing.
  - **Criminal (Outlaw) Farm**: starts Outlaw shifts, busts spawned ATMs (`AttemptATMBustStart` + 5s `ProximityPrompt` hold), evades nearby Security officers automatically, pauses cleanly during jail/blackout, and delivers `CriminalMoneyBag` loot at `CriminalDropOffPoint`.
  - **Security Farm**: starts Security shifts and investigates active Crime Scenes (`AttemptStartUsingCrimeScene` + `AttemptFinishUsingCrimeScene`), with optional automatic arresting of wanted Outlaws (`RequestArrestCriminal`).
- **Races Tab**: Solo race track selector (`Circuit`, `Highway`, `Drag`, `Cross Country`, `Drawbridge`, `Around The Map`, `Sprint`) + Auto Race toggle and Multiplayer Auto Play layout (awaiting race scan capture).
- **Player & Server Tools**: Anti-AFK, Low Power mode (disables 3D rendering), FPS Unlocker, Rejoin Same Server, Server Hop (avoids recently visited servers), and Auto-Reconnect.
- **Data Scan (Local + Discord)**: Static Scan and Live Capture (`__namecall` return logging, `ProximityPrompt` inventory, `ModuleScript` listing, spawned objects, and GUI updates) saved directly to `Allain-Hub/scans/` and optionally uploaded to your Discord webhook.

## Command Huge Armies

Beta, and deliberately narrow: only the calls that were actually captured in `scans/Battlefield` are automated. One script covers both places (lobby `97821211884645` and battle `131274536397853`) and shows the tab for the half you are in.

### Features

**Lobby**
- **Auto-Forge**: forges blacksmith upgrade nodes on the unit you pick with the same call the Blacksmith UI uses (`LobbyRemote:FireServer("upgrade", { node, unit })`), reads the server's `upgrade` reply for the result, and skips a node the server refuses. Unit list comes from your `Upgrades`, `UnitStats` and saved armies; node ids learned from other players' replicated `Upgrades` are tried before the generic list. Includes a **Keep Gold** reserve, a pause after N refusals, **Forge One Now** and **Reset Node Cache**.
- **Account dashboard**: Gold, Gems, level/XP, wins/losses/battles, daily day and streak, clan, missions and claimed counts, saved armies, pending refunds, and whether you arrived from a battle.
- **Clan state**: `ClanRemote:InvokeServer("state", nil)` reported as clan gold, gems, world keys and crest visibility.

**Battle**
- **Auto-Ready**: once the battle finishes building (`BattleBuild` reaches 1) sends `BattleRemotes.Request:FireServer("ready", 1)` and stops as soon as `BattleReadyId` reports ready, with an attempt cap and a **Force Ready** button.
- **Match panel**: kind, layout, mode, scenario, funds, slots and player count from `MatchState`, the time limit, your nation, build/ready state, wall HP, breaches, capture, surrender state and deploy preset count.
- **Battlefield roster**: groups the rendered soldier batches in `Workspace.Battlefield_Local` per nation and unit (CloseUps standing, Fallen/FallenFar down) plus the regiment marker count.

**Scan**
- Data Scan: static scan and live capture saved to `Allain-Hub/scans/` (and optionally a Discord webhook).

### Not built yet

These were in the plan but are missing from the scans, so they would only be guesses:

- **Starting a match from the lobby** — the lobby capture only ever showed `LobbyRemote "upgrade"` and `"roomsWatch"`, never a queue/campaign/teleport request.
- **Auto-deploy and the tactical bot** — `BattleRemotes.Request "order"` is only confirmed for `{ line = true, kind = "move", run = true, units = {...} }`, and the `units` field was truncated in the dump.
- **Day/mission/clan-daily/refund claiming** — no request was captured for them.
- **HP/morale ESP** — `BattleRemotes.State` is a binary buffer (`buffer: 0x...`), so there is no readable per-regiment health or morale table client-side.

Run a Scan live capture while starting a match and while issuing a charge, and those gaps can be filled in.

### Default keybinds

| Key | Toggles |
| --- | --- |
| RightControl | Menu |
