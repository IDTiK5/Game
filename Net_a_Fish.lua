--[[
================================================================================
  NET A FISH  -  SMART AUTOMATION                                       v2.3.0
  Game     : Net a Fish (Roblox). Written from Net_a_Fish.zip (client + shared modules; the dump has no server code).
  Engine   : Roblox client, Luau, executor script
  Language : Luau. UI = DeaUI, every text is bilingual English / Tieng Viet (L(en, vi)); the language follows the
             DeaUI language switch (Settings page or Script page, both stay in step).
  Needs    : workspace/DeaUI/DeaUI.lua (DeaUI 2.0.0 or newer; every DeaUI call was checked against the DeaUI 2.2.0 source
             sent on 2026-12-01, and what only 2.1.0 / 2.2.0 offer is optional). Executor APIs: readfile, isfile,
             loadstring. Optional: getgenv, setclipboard (Logs > Copy), firesignal / getconnections (mini-games, money pads).

  RUN      : execute this file. Menu key RightControl (phones: the round menu button). Dashboard: turn "Smart Preset"
             or "Automation" on. Run it again to reload: the new run unloads the old one first.
  STOP     : title-bar power button or the Dashboard "Automation" switch / F6 (stops automation) | Script > "Unload script"
             (stops every loop, disconnects every listener, removes the cards; the window stays until you rejoin) |
             Settings > Unload (also closes the window) | re-execute.

  RULES    : only remotes that the game's own UI calls, with the same arguments, only when the game's own
             client conditions hold. No Robux, no skip buttons, no data edits, no forged results. Every action is
             verified with the server reply or fresh data ("sent" is never "done"); refusals back off.
             Irreversible choices (bulk sell, skill respec, gear salvage, shuck, rebirth) are opt-in and ask first.
             Automation breaks Roblox's Terms of Use: the account can be moderated.

  CHANGELOG v1.0.0 -> v2.0.0
    + Skill Tree module: presets (Balanced / Money / Luck / Net / Crew), chain-aware planner, opt-in respec
    + Smart Cooler: BestSetup -> smart fuse -> sell everything that is not kept; event driven
    + New modules: Gear, Pets, Potions, Tackle, Boat, Star perks (Ascension itself is retired in the game)
    + Upgrades ranked by value per cost and bought in a row; Fishing is event driven; priority Net queue
    + Smart Preset one-tap switch, new pages (Skill Tree, Gear/Pets/Boat), DeaUI loader fixed (DeaUI1 / DeaUI)

  CHANGELOG v2.0.0 -> v2.1.0  (dump of the Thanksgiving / Harvest Festival update, 2026-11-21)
    + Mini-games: plays Perfect Reel, Fish Frenzy and Bait Memory through the game's own UI (page Mini-games)
    + Money pads: walks onto every showcase Collect.Pad that holds money (page Collect and Shops)
    + Wheel: FIXED. state.spin.spins is where the spins live (v2.0 read state.spins) and the game's `claim` follows
      the spin after its animation; the check is scheduled from nextIn and woken by RetentionPing "spinAdded"
    + Events: Bloodmaw turret (new boss, Rebirth 4), Pirate raid (net stays in while a ship is near the dock),
      trips and shopping stay away from events, Harvest Festival state on the dashboard
    + Shops: Black Market (hourly stock) and Harvest Festival market (corn)
    + Fix: the Cooler page "Scan now" button called Cooler.sweep, which never existed (it runs Cooler.cycle now)

  CHANGELOG v2.1.0 -> v2.2.0  (UI only, no automation logic changed)
    + Pages grouped into clear categories: Control / Quests and rewards / Fishing / Income and shops / Progression / System
    + New elements from the DeaUI example: Tag + Labels (live status), Segmented, Checkbox (sub-options), MultiSelect,
      Dividers, collapsible groups, Code viewer, Prompt (codes), Dialog (About), ContextMenu (Logs), toggle keybinds
    + New pages: Appearance (theme, accent, scale, animations, menu key, Theme editor) and Overlays (watermark,
      keybind list, mobile button); Settings page now has Config and Unload groups; title-bar actions (Stop, About)
    + Bilingual status words through DeaUI.Define, language switch also calls DeaUI.SetLanguage

  CHANGELOG v2.2.0 -> v2.3.0  (UI only: no automation logic, Config key or public API changed)
    + ITEM CARDS: upgrades, nets, crew, skills, gear, pets, potions, tackle, boat, Black Market and Harvest market are
      shown as cards with the GAME's own art (UIAssets image -> emoji -> initials), a state border (next / ok / warn),
      a level or progress bar and a detail dialog on tap. Rows no longer carry an icon each: only the page tabs and the
      title bar keep one. The old text paragraphs are kept in collapsed "Details (text)" groups, nothing was dropped.
    + Dashboard: four stat tiles (cash, rebirth, fish per minute, unspent skill points) above the status tag.
    + DeaUI Settings page is the only place for theme, accent, scale, animations, menu key, menu button, watermark and
      keybind list: the duplicate pages Appearance and Overlays are gone (flags naf_theme, naf_accent, naf_scale,
      naf_anim, naf_menukey, naf_ov_mark, naf_ov_keys, naf_ov_mobile are removed; every other Flag is unchanged).
    + Language: Settings page, Script page and Core.lang stay in step through the DeaUI language signal.
    + DeaUI 2.2.0: Init passes ConfigId = "net-a-fish", so configurations are kept per game and per script in
      workspace/DeaUI/configs/net-a-fish/<game>/ (configurations saved by v2.2.0 sit in workspace/DeaUI/configs/: Settings >
      Config > "Older configurations" > Import copies them). While the DeaUI loader is on screen, control callbacks and the
      automatic config load wait for it; the script copes because the automation loops stay idle until Automation is switched on
      (the UI refresher only reads cached data).
      DeaUI 2.0.0 / 2.1.0 ignore the new options and behave as before.
    + Cards only read data the modules already cache (no extra remote call) and are rebuilt at most every 1.5 s after a
      data change; every builder runs under pcall and a failure is logged once (Logs page) instead of breaking the UI.

  REMOTES - VERIFIED FROM THE DUMP (name, arguments and client conditions read in the *Menu / *Client code)
    GetData, DataUpdate, ThrowNet, ReelIn, GoHome, CatchReady, ResolveCatch, Contracts(state, claim),
    Challenge(state, claim), SeasonPass(state, claimAll), Halloween(state, claim), Rewards(state, claimDaily,
    claimGift, index, claimIndex, claimMutSetAll, redeem), Retention(state, spin), CoolerAction(releaseMany,
    fuse key sig, shuck, fav), BestSetup (no arguments, no reply), BuyItem(Upgrade | Net, id),
    HelperAction / SpearAction / BoatAction(buy), RebirthRequest, MegEvent / BloopEvent(enter, fire, leave),
    SkillTree(state, buy, reset), Gear(state, equip, craft, upgrade, salvage), Potions(state, buy slot, useAll),
    Tackle(state, equipBait, equipRig, buyBait), Pets(equip id slot, levelUp), Ascension(state, buy perk)
   v2.1 : Retention(state, spin, claim), BlackMarket(state, buy id), Harvest(state, buy id), BloodmawEvent(enter, fire,
     leave), MiniGame + MiniGamePing and CashCollected (listened to; the game's own buttons and pads do the calls)
  ASSUMED - how to check them while it runs (Logs page, WARN lines show the server's own err text)
    * reply nesting {state=...} vs the state itself for every RemoteFunction (handled both ways)
    * Rewards "index" table shape, Potions "state".active fields, Tackle / Pets / Gear reply shapes
    * Gear item field names (u, s, t, l) and Mat (Scrap, Doub, Stone), read from GearMenu usage
    * server side Req of skill nodes: a refusal is read, logged and the node skipped for 10 minutes
    * heuristics, not game data: preset weights, per-level gain of upgrades, tackle throughput score
    * v2.3 cards: art keys (UIAssets.image keys such as Skill_<NodeId>, GearHelmet) come from the dump; a card whose key
      is unknown falls back to the emoji or the initials and logs nothing. Net tiers and pets have no icon in the game.
  LIMITS   : NOT run inside Roblox by the author of this revision. Checked: static review, a Luau-aware syntax and scope check,
    and a smoke test on plain Lua 5.4 with a Roblox mock, a DeaUI 2.2.0 mock and the game's own shared modules (boot, 20 card
    panels, detail dialogs, language switch, every control, 90 s of automation, unload, re-execution, saved config).
    The mock does not draw anything, so layout and colours are unverified. If a card or a page misbehaves, send the Logs
    page (WARN / ERR lines) together with the game version.
  NEVER CALLED: Ascension "ascend" (retired), "InstantFuse" and "SkipWait" (Robux), Potions "deleteAll",
    upgrades flagged Hidden (not listed by UpgradeMenu), the Gold pass track without ownership.
================================================================================
]]

local VERSION = "2.3.0"
local env = (getgenv and getgenv()) or _G
if type(env.NAF_SMART) == "table" and type(env.NAF_SMART.Destroy) == "function" then
	pcall(env.NAF_SMART.Destroy) -- re-execution: stop the previous instance first
end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
if not game:IsLoaded() then game.Loaded:Wait() end
local LP = Players.LocalPlayer
while not LP do task.wait(0.1) LP = Players.LocalPlayer end

local Core = {
	alive = true, master = false, paused = false, pausedUntil = 0,
	conns = {}, threads = {}, mods = {}, state = "Paused", lang = "vi",
	plan = { owner = "idle", reason = "" }, t0 = os.clock(), version = VERSION,
}
env.NAF_SMART = Core

-- forward declarations (filled in later parts)
local FS, Rewards, Fishing, Events, Cooler, Upgrades, Planner, UI = nil, {}, {}, {}, {}, {}, {}, {}
local Mini, Collect, Market = {}, {}, {}

------------------------------------------------------------------------------
-- small helpers
------------------------------------------------------------------------------
local function S(en, vi) if Core.lang == "vi" then return vi end return en end
local function L(en, vi) return { en = en, vi = vi } end
local function now() return os.clock() end
local function snow() return workspace:GetServerTimeNow() end
local function clamp(v, a, b) return math.max(a, math.min(b, v)) end

local function fmtDur(s)
	s = tonumber(s)
	if not s or s ~= s then return "?" end
	if s < 0 then s = 0 end
	s = math.floor(s)
	local h, m, sec = math.floor(s / 3600), math.floor(s / 60) % 60, s % 60
	if h > 0 then return string.format("%d:%02d:%02d", h, m, sec) end
	return string.format("%d:%02d", m, sec)
end

local SUF = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }
local function fmtNum(n)
	n = tonumber(n)
	if not n or n ~= n then return "?" end
	if n == math.huge then return "inf" end
	local neg = n < 0
	n = math.abs(n)
	local i = 1
	while n >= 1000 and i < #SUF do n = n / 1000 i = i + 1 end
	local txt
	if i == 1 or n >= 100 then txt = string.format("%d", math.floor(n + 0.5)) else txt = string.format("%.2f", n) end
	return (neg and "-" or "") .. txt .. SUF[i]
end

local function hasMu(v) return v ~= nil and v ~= false and v ~= 0 and v ~= "" end
local function count(t) local n = 0 if type(t) == "table" then for _ in pairs(t) do n = n + 1 end end return n end

------------------------------------------------------------------------------
-- log (ring buffer shown in the Logs page)
------------------------------------------------------------------------------
local Log = { buf = {}, max = 200, rev = 0 }
function Log.add(level, mod, msg)
	if level == "DEBUG" and not (Core.Config and Core.Config.VerboseLog) then return end
	local b = Log.buf
	b[#b + 1] = { t = os.date("%H:%M:%S"), lv = level, m = mod, s = tostring(msg) }
	if #b > Log.max then table.remove(b, 1) end
	Log.rev = Log.rev + 1
end
function Log.text(n)
	local b, out = Log.buf, {}
	for i = math.max(1, #b - (n or 25) + 1), #b do
		local e = b[i]
		out[#out + 1] = string.format("%s %-4s %s: %s", e.t, e.lv, e.m, e.s)
	end
	if #out == 0 then return S("(empty)", "(trong)") end
	return table.concat(out, "\n")
end

------------------------------------------------------------------------------
-- configuration (every key below is wired to real logic)
------------------------------------------------------------------------------
local Config = {
	Mode = "Auto",            -- "Auto" acts, "Monitor" only reads and reports
	Priority = "Event",       -- Event | Quest | Progression
	-- rewards
	AutoContracts = true, AutoChallenge = true, AutoPass = true, AutoHalloween = true,
	AutoDaily = true, AutoGifts = true, AutoSpin = true, AutoIndex = true, AutoMutSets = true,
	RewardInterval = 25,
	-- fishing
	AutoThrow = false, AutoReel = true, ReelMode = "Full", ReelFraction = 0.8, ReturnToDock = true,
	AutoResolve = true, ResolveMode = "Game", KeepRarity = 3, NeverSell = "",
	-- events
	AutoKraken = true, AutoTurret = true, TurretMeg = true, TurretBloop = true, QuestDefer = 0.85,
	-- cooler
	CoolerMode = "Analyze", SellMaxRarity = 2, SellMinCount = 40, SellInterval = 60,
	ProtectMutation = true, ProtectSpecial = true, AutoShuck = false, ShuckMinRarity = 3, ShuckLimit = 5,
	-- progression / passive
	AutoUpgrade = false, AutoNet = true, UpgradeBudget = 0.6, UpgradeReserve = 0, UpgradeIds = nil,
	AutoHelper = false, AutoSpear = false, AutoRebirth = false, VerboseLog = false,
	AntiAFK = true, -- chống kick do Roblox đánh dấu Idle
	-- v2.1 events
	TurretBloodmaw = true, AutoPirate = true, PirateMode = "Smart",
	-- v2.1 mini-games (Auto = best difficulty per game)
	AutoMini = false, MiniReel = true, MiniJump = true, MiniLures = true, MiniDiff = "Auto",
	-- v2.1 money pads
	AutoCollect = false, CollectEvery = 180, CollectMode = "Hybrid", CollectMinCash = 0,
	-- v2.1 shops
	AutoBlackMarket = false, BMBudget = 0.3, BMReserve = 0, BMSkip = "",
	AutoHarvest = false, HvOnce = false, HvReserve = 0, HvSkip = "",
}
Core.Config = Config

------------------------------------------------------------------------------
-- Anti-AFK: xử lý sự kiện Idle của Roblox, không can thiệp logic câu cá
------------------------------------------------------------------------------
do
	local ok, VirtualUser = pcall(function()
		return game:GetService("VirtualUser")
	end)
	if ok and VirtualUser then
		local idleConn = LP.Idled:Connect(function()
			if not Core.alive or Config.AntiAFK ~= true then return end
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new(0, 0))
			end)
		end)
		Core.conns[#Core.conns + 1] = idleConn
	else
		Log.add("WARN", "Anti-AFK", "VirtualUser unavailable in this executor")
	end
end

local function canAct() return Core.alive and Core.master and not Core.paused and Config.Mode == "Auto" end
local function canRead() return Core.alive and Core.master and not Core.paused end
local function tutorialDone()
	local ts = LP:GetAttribute("TutStep")
	return ts == nil or (tonumber(ts) or 99) >= 10
end
Core.canAct = canAct

------------------------------------------------------------------------------
-- module loop runner: pcall + exponential backoff, one bad module never kills the rest
------------------------------------------------------------------------------
function Core.loop(name, step, fn)
	local m = { name = name, status = "idle", runs = 0, errs = 0, streak = 0, backoff = 0, lastErr = "", last = 0, waiting = nil, pending = false }
	Core.mods[name] = m
	-- wake(): run the module now instead of waiting for its next period (event driven)
	function m.wake()
		if not Core.alive then return end
		local co = m.waiting
		if co then
			m.waiting = nil
			if coroutine.status(co) == "suspended" then task.spawn(co) end
		else
			m.pending = true
		end
	end
	Core.threads[#Core.threads + 1] = task.spawn(function()
		while Core.alive do
			local t0 = now()
			if t0 >= m.backoff then
				m.pending = false
				local ok, err = pcall(fn, m)
				m.runs = m.runs + 1
				m.last = t0
				if ok then
					m.streak = 0
				else
					m.errs = m.errs + 1
					m.streak = m.streak + 1
					m.lastErr = tostring(err)
					m.status = "error"
					Log.add("ERR", name, m.lastErr)
					m.backoff = now() + math.min(60, 2 ^ m.streak)
				end
			end
			if not m.pending and Core.alive then
				local co = coroutine.running()
				m.waiting = co
				local timer = task.delay(type(step) == "function" and step() or step, function()
					if m.waiting == co then
						m.waiting = nil
						if coroutine.status(co) == "suspended" then task.spawn(co) end
					end
				end)
				coroutine.yield()
				pcall(task.cancel, timer)
			end
		end
	end)
	return m
end

Core.cleanups = {}
function Core.onDestroy(fn) Core.cleanups[#Core.cleanups + 1] = fn end
local function wakeMod(name) local m = Core.mods[name] if m and m.wake then m.wake() end end

function Core.connect(signal, fn)
	local c = signal:Connect(fn)
	Core.conns[#Core.conns + 1] = c
	return c
end

function Core.setState(s) if Core.state ~= s then Core.state = s end end

------------------------------------------------------------------------------
-- network layer: cached remotes, evenly spaced InvokeServer slots, no spam
------------------------------------------------------------------------------
local Net = { folder = nil, cache = {}, gap = 0.12, nextAt = 0, calls = 0, fails = 0, failStreak = 0, q = { {}, {}, {} }, pumping = false }
Net.miss = {}
function Net.get(name, timeout)
	local r = Net.cache[name]
	if r and r.Parent then return r end
	if Net.miss[name] and now() < Net.miss[name] then return nil end
	if not Net.folder or not Net.folder.Parent then
		Net.folder = RS:FindFirstChild("Remotes") or RS:WaitForChild("Remotes", timeout or 8)
	end
	if not Net.folder then return nil end
	r = Net.folder:FindFirstChild(name) or Net.folder:WaitForChild(name, timeout or 3)
	if r then Net.cache[name] = r else Net.miss[name] = now() + 60 end
	return r
end

-- one dispatcher, three FIFO queues: 1 fishing/events/verification, 2 claims and cooler, 3 shopping.
-- Calls are spaced by `gap` (realtime ones almost not at all) so nothing floods the server and
-- a long shopping list can never delay an income-critical call.
local function pump()
	if Net.pumping then return end
	Net.pumping = true
	task.spawn(function()
		while Core.alive do
			local job
			for p = 1, 3 do
				if #Net.q[p] > 0 then job = table.remove(Net.q[p], 1) break end
			end
			if not job then break end
			local w = Net.nextAt - now()
			if w > 0 and job.p > 1 then task.wait(w) end
			Net.nextAt = math.max(now(), Net.nextAt) + (job.p == 1 and 0.03 or Net.gap)
			task.spawn(job.run)
		end
		Net.pumping = false
	end)
end
local function submit(job)
	table.insert(Net.q[job.p], job)
	pump()
	while not job.done and Core.alive do task.wait() end
	return job.done == true
end
function Net.call(prio, name, ...)
	local r = Net.get(name)
	if not r or not r:IsA("RemoteFunction") then return false, "missing remote: " .. name end
	local args, n = { ... }, select("#", ...)
	local job = { p = prio }
	job.run = function()
		Net.calls = Net.calls + 1
		local ok, res = pcall(r.InvokeServer, r, unpack(args, 1, n))
		if ok then Net.failStreak = 0 else Net.fails = Net.fails + 1 Net.failStreak = Net.failStreak + 1 end
		job.ok, job.res, job.done = ok, res, true
	end
	if not submit(job) then return false, "stopped" end
	return job.ok, job.res
end
function Net.invoke(name, ...) return Net.call(2, name, ...) end
function Net.fireQ(prio, name, ...)
	local r = Net.get(name)
	if not r or not r:IsA("BaseRemoteEvent") then return false end
	local args, n = { ... }, select("#", ...)
	local job = { p = prio }
	job.run = function()
		Net.calls = Net.calls + 1
		job.ok = (pcall(r.FireServer, r, unpack(args, 1, n)))
		job.done = true
	end
	return submit(job) and job.ok == true
end
-- realtime fire (ThrowNet / ReelIn / ResolveCatch / turret): never queued
function Net.fire(name, ...)
	local r = Net.get(name)
	if not r or not r:IsA("BaseRemoteEvent") then return false end
	Net.calls = Net.calls + 1
	return (pcall(r.FireServer, r, ...))
end

------------------------------------------------------------------------------
-- shared game module (formulas the game itself uses)
------------------------------------------------------------------------------
do
	local ok, mod = pcall(function() return require(RS:WaitForChild("FishingShared", 20)) end)
	if ok and type(mod) == "table" then FS = mod else Log.add("WARN", "Boot", "FishingShared not available: " .. tostring(mod)) end
end
local function fsCall(name, ...)
	if not FS or type(FS[name]) ~= "function" then return nil end
	local ok, a, b, c = pcall(FS[name], ...)
	if ok then return a, b, c end
	return nil
end
local function speciesOf(id) return FS and FS.SpeciesById and FS.SpeciesById[id] or nil end
local function rarityName(r)
	local t = FS and FS.Rarities and FS.Rarities[r]
	return t and t.Name or tostring(r)
end

------------------------------------------------------------------------------
-- player data cache (GetData + DataUpdate, same Cooler/CoolerDelta merge as the game)
------------------------------------------------------------------------------
local Data = { t = nil, at = 0, cooler = nil, inflight = false, lastTry = 0, fails = 0, rev = 0, coolerRev = 0, listeners = {} }
function Data.onChange(fn) Data.listeners[#Data.listeners + 1] = fn end
function Data.ingest(p)
	if type(p) ~= "table" then return end
	local t, cch = {}, false
	for k, v in pairs(p) do t[k] = v end
	if type(p.Cooler) == "table" then
		Data.cooler, cch = p.Cooler, true
	elseif type(p.CoolerDelta) == "table" then
		local m = {}
		for k, v in pairs(Data.cooler or {}) do m[k] = v end
		for k, v in pairs(p.CoolerDelta) do m[k] = v or nil end
		Data.cooler, cch = m, true
	end
	t.Cooler = Data.cooler
	Data.t, Data.at, Data.rev = t, now(), Data.rev + 1
	if cch then Data.coolerRev = Data.coolerRev + 1 end
	for _, fn in ipairs(Data.listeners) do task.spawn(fn, cch) end
end
function Data.refresh(force)
	if Data.inflight then return Data.t end
	if force then
		local gap = 0.6 - (now() - Data.lastTry)
		if gap > 0 then task.wait(gap) end
		if Data.inflight then return Data.t end
	elseif now() - Data.at < 20 or now() - Data.lastTry < 2.5 then
		return Data.t
	end
	Data.inflight, Data.lastTry = true, now()
	local ok, res = Net.call(force and 1 or 3, "GetData")
	Data.inflight = false
	if ok and type(res) == "table" then Data.ingest(res) Data.fails = 0 else Data.fails = Data.fails + 1 end
	return Data.t
end
-- wait until pred(data) is true. DataUpdate pushes are checked every 60 ms; if the server did not push
-- anything within `forceAfter` seconds one GetData is forced. Returns (ok, data). Never waits longer than timeout.
function Data.waitFor(pred, timeout, forceAfter)
	local t0, forced = now(), false
	local function test()
		local d = Data.t
		if d then
			local ok, r = pcall(pred, d)
			if ok and r then return true, d end
		end
		return false, d
	end
	while Core.alive and now() - t0 < timeout do
		local ok, d = test()
		if ok then return true, d end
		if not forced and now() - t0 >= (forceAfter or 0.7) then
			forced = true
			Data.refresh(true)
		else
			task.wait(0.06)
		end
	end
	return test()
end
function Data.get() return Data.t end
local function rebirths()
	local d = Data.t
	return tonumber(LP:GetAttribute("Rebirths")) or (d and tonumber(d.Rebirths)) or 0
end

------------------------------------------------------------------------------
-- world snapshot: event state is published by the server as workspace attributes
------------------------------------------------------------------------------
local World = { s = { meg = {}, bloop = {}, bloodmaw = {}, boss = {}, pirate = {}, wave = {}, river = {}, hw = {}, hv = {}, misc = {} } }
local function WA(n) return workspace:GetAttribute(n) end
function World.read()
	local s = World.s
	s.t = snow()
	local m = s.meg
	m.active, m.start, m.ends, m.nextAt, m.hp = WA("MegActive") == true, WA("MegStart"), WA("MegEnds"), WA("MegNext"), WA("MegHP")
	m = s.bloop
	m.active, m.start, m.ends, m.nextAt, m.hp = WA("BloopActive") == true, WA("BloopStart"), WA("BloopEnds"), WA("BloopNext"), WA("BloopHP")
	m = s.bloodmaw
	m.active, m.start, m.ends, m.nextAt, m.hp = WA("BloodmawActive") == true, WA("BloodmawStart"), WA("BloodmawEnds"), WA("BloodmawNext"), WA("BloodmawHP")
	m = s.boss
	m.active, m.start, m.ends, m.nextAt, m.hp, m.hold = WA("BossActive") == true, WA("BossStart"), WA("BossEnds"), WA("BossNext"), WA("BossHP"), WA("BossHold")
	m = s.pirate
	m.active, m.start, m.ends, m.nextAt, m.wave = WA("PirateActive") == true, WA("PirateStart"), WA("PirateEnds"), WA("PirateNext"), WA("PirateWave")
	m = s.wave
	m.rush, m.nextAt, m.ends = WA("WaveRush") == true, WA("NextWaveRush"), WA("WaveRushEnds")
	m.active = fsCall("WaveActive") == true
	m = s.river
	m.name, m.ends, m.nextName, m.nextAt = WA("RiverEvent"), WA("RiverEventEnds"), WA("NextRiverEvent"), nil
	m = s.hw
	m.on, m.witching, m.bossAt = WA("HalloweenOn") == true, WA("WitchingEnds"), WA("HwBossAt")
	m = s.hv
	m.on, m.bossAt, m.bossEnds, m.hourEnds, m.feastEnds = WA("HarvestOn") == true, WA("HvBossAt"), WA("HvBossEnds"), WA("HarvestHourEnds"), WA("HvFeastEnds")
	m = s.misc
	m.luckEnds, m.crateEnds, m.weekend = WA("ServerLuckEnds"), WA("CrateEnds"), WA("WeekendLuck")
	return s
end
World.read()

------------------------------------------------------------------------------
-- character / base helpers
------------------------------------------------------------------------------
local function hrp()
	local c = LP.Character
	return c and c:FindFirstChild("HumanoidRootPart") or nil
end
local function alive()
	local c = LP.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0 and hrp() ~= nil
end
local baseCache
local function myBase()
	if baseCache and baseCache.Parent then return baseCache end
	local map = workspace:FindFirstChild("Map")
	local bases = map and map:FindFirstChild("Bases")
	if not bases then return nil end
	for _, m in ipairs(bases:GetChildren()) do
		if m:GetAttribute("OwnerUserId") == LP.UserId then baseCache = m return m end
	end
	return nil
end

------------------------------------------------------------------------------
-- FISHING (mirrors CastHUDClient: ThrowNet / ReelIn, GameClient: CatchReady -> ResolveCatch)
-- v2: event driven. The base attributes NetState / NetCount / NetCap / NetReelAt wake the module,
-- the throw cooldown (the game's own 1.2 s) is scheduled instead of polled.
------------------------------------------------------------------------------
Fishing.s = {
	casts = 0, reels = 0, catches = 0, fish = 0, resolved = 0, throwFail = 0, best = 0,
	lastThrow = 0, lastReel = 0, lastResolve = 0, pending = nil, pendingAt = 0,
	lastState = nil, stateAt = now(), backoff = 0, goHome = 0, failStreak = 0,
	awaitThrow = nil, awaitReel = nil, t0 = now(), keep = 0, cooler = 0, conns = {}, boundBase = nil, wakeAt = 0,
}

local neverCache = { raw = nil, set = {} }
local function neverSet()
	local raw = Config.NeverSell or ""
	if neverCache.raw ~= raw then
		local set = {}
		for part in string.gmatch(string.lower(raw), "[^,;\n]+") do
			part = string.match(part, "^%s*(.-)%s*$")
			if part ~= "" then set[part] = true end
		end
		neverCache.raw, neverCache.set = raw, set
	end
	return neverCache.set
end

function Fishing.wakeIn(sec)
	local s = Fishing.s
	local at = now() + sec
	if s.wakeAt > now() and s.wakeAt <= at then return end
	s.wakeAt = at
	task.delay(sec + 0.01, function() if Core.alive then wakeMod("Fishing") end end)
end

function Fishing.bind(base)
	local s = Fishing.s
	if s.boundBase == base then return end
	for _, c in ipairs(s.conns) do pcall(function() c:Disconnect() end) end
	s.conns, s.boundBase = {}, base
	if not base then return end
	for _, a in ipairs({ "NetState", "NetCount", "NetCap", "NetReelAt" }) do
		s.conns[#s.conns + 1] = base:GetAttributeChangedSignal(a):Connect(function() wakeMod("Fishing") end)
	end
end
Core.onDestroy(function() for _, c in ipairs(Fishing.s.conns) do pcall(function() c:Disconnect() end) end end)

function Fishing.onDock(base)
	local h = hrp()
	if not h then return false end
	if not FS or type(FS.OnOwnDock) ~= "function" then return true end
	local ok, r = pcall(FS.OnOwnDock, base, h.Position)
	if not ok then return true end
	return r ~= false
end

-- aim values exactly as the game computes its default aim: zc = base Z, out = maxOut / 2.
-- (FishSwim/River code in the dump is cosmetic and the catch rule is server side, so no better aim can be verified.)
function Fishing.params(base)
	local reach = 20
	local d = Data.t
	if d then
		local cs = fsCall("CastStats", d, fsCall("EquippedBait", d))
		if type(cs) == "table" and tonumber(cs.reach) then reach = cs.reach end
	end
	local diam = fsCall("NetDiameter", reach) or reach
	return {
		reach = reach, r = diam / 2,
		maxOut = fsCall("NetMaxOut", reach) or 30,
		zMid = base:GetPivot().Position.Z,
		zr = (FS and tonumber(FS.NetZRange)) or 22,
	}
end

function Fishing.throw(zc, out)
	local s = Fishing.s
	LP:SetAttribute("ThrowClickAt", now()) -- the HUD button sets this flag before firing
	local ok
	if zc ~= nil and out ~= nil then ok = Net.fire("ThrowNet", zc, out) else ok = Net.fire("ThrowNet") end
	s.lastThrow = now()
	if ok then
		s.casts, s.awaitThrow = s.casts + 1, now()
		Fishing.wakeIn(1.22) -- next cast the moment the game's own cooldown allows it
		Fishing.wakeIn(2.6)  -- verification point
	end
	return ok
end

function Fishing.reel()
	local s = Fishing.s
	if Net.fire("ReelIn") then
		s.reels, s.lastReel, s.awaitReel = s.reels + 1, now(), now()
		Fishing.wakeIn(2.6)
		return true
	end
	return false
end

function Fishing.decide(f, never)
	local keep = false
	if f.new then keep = true end -- a new species is never sent away blindly
	local sp = speciesOf(f.s)
	local nm = sp and sp.Name and string.lower(tostring(sp.Name)) or nil
	if nm and never[nm] then keep = true end
	if Config.CoolerMode == "Smart" then
		-- the Smart Cooler rules: only what a challenge / contract / index still needs is kept, the rest goes to the cooler and is sold there
		if Cooler.needs and Cooler.needs(f) then keep = true end
	elseif Config.ResolveMode == "Game" then -- the game's own default
		if hasMu(f.mu) or f.perfect or (tonumber(f.r) or 0) >= (Config.KeepRarity or 3) then keep = true end
	end
	return keep and "keep" or "sell"
end

function Fishing.resolve(list)
	local s = Fishing.s
	if s.pending ~= list then return end
	local never, dec, k, c = neverSet(), {}, 0, 0
	for _, f in ipairs(list) do
		if type(f) == "table" and f.uid ~= nil then
			local d = Fishing.decide(f, never)
			dec[tostring(f.uid)] = d
			if d == "keep" then k = k + 1 else c = c + 1 end
		end
	end
	s.pending = nil
	if next(dec) == nil then return end
	if Net.fire("ResolveCatch", dec) then
		s.lastResolve, s.resolved, s.keep, s.cooler = now(), s.resolved + 1, s.keep + k, s.cooler + c
		Log.add("DEBUG", "Fishing", S(string.format("catch resolved: keep %d / cooler %d", k, c), string.format("đã xử lý mẻ cá: giữ %d / tủ lạnh %d", k, c)))
	end
end

function Fishing.onCatch(list)
	local s = Fishing.s
	if type(list) ~= "table" then return end
	local n = 0
	for _, f in ipairs(list) do
		if type(f) == "table" then
			n = n + 1
			local r = tonumber(f.r) or 0
			if r > s.best then s.best = r end
		end
	end
	s.catches, s.fish = s.catches + 1, s.fish + n
	s.pending, s.pendingAt = list, now()
	if Config.AutoResolve and canAct() then
		task.delay(0.12 + math.random() * 0.13, function()
			if Core.alive then Fishing.resolve(list) wakeMod("Fishing") end
		end)
	else
		Fishing.wakeIn(12.05) -- pending expires, the throw loop may continue
	end
end

function Fishing.tick(m)
	local s, P = Fishing.s, Core.plan
	local base = myBase()
	Fishing.bind(base)
	if not base then m.status = S("no base yet", "chưa có base") Fishing.wakeIn(1) return end
	if not alive() then m.status = S("respawning", "đang hồi sinh") Fishing.wakeIn(1) return end
	local st = base:GetAttribute("NetState")
	if st ~= s.lastState then
		s.lastState, s.stateAt = st, now()
		if st == "Out" or st == "Fishing" then s.awaitThrow, s.failStreak = nil, 0 end
		if st == "Reeling" then s.awaitReel = nil end
	end
	if s.pending and now() - s.pendingAt > 12 then s.pending = nil end
	if not canAct() or not tutorialDone() then m.status = S("off", "tắt") return end

	-- verify the previous actions (a remote call is not a result)
	if s.awaitThrow and now() - s.awaitThrow > 2.5 then
		s.awaitThrow, s.failStreak, s.throwFail = nil, s.failStreak + 1, s.throwFail + 1
		if s.failStreak >= 4 then
			s.backoff, s.failStreak = now() + 12, 0
			Log.add("WARN", "Fishing", S("ThrowNet changed nothing 4x in a row, pausing 12s", "ThrowNet không đổi trạng thái 4 lần liên tiếp, tạm dừng 12s"))
		end
	end
	if s.awaitReel and now() - s.awaitReel > 2.5 then s.awaitReel = nil end

	-- 1) reel the moment the net is full (or at the chosen fill)
	if Config.AutoReel and st == "Fishing" and not P.holdReel and not s.awaitReel and now() - s.lastReel > 1.2 then
		local cnt, cap = tonumber(base:GetAttribute("NetCount")) or 0, tonumber(base:GetAttribute("NetCap")) or 0
		local want = false
		if cap > 0 then
			if Config.ReelMode == "Full" then
				want = cnt >= cap
			elseif Config.ReelMode == "Fraction" then
				want = cnt >= math.max(1, math.floor(cap * Config.ReelFraction + 0.5)) and now() - s.lastThrow > 3
			end
		end
		if want then
			Fishing.reel()
			m.status = S(string.format("reel %d/%d", cnt, cap), string.format("giật lưới %d/%d", cnt, cap))
			return
		end
	end

	-- 2) throw again as soon as the net is idle and the previous catch is resolved
	local idle = st ~= "Out" and st ~= "Fishing" and st ~= "Reeling"
	local want = ((Config.AutoThrow and P.owner ~= "turret") or P.wantThrow == true) and not Collect.s.running
	if not idle then
		local cnt, cap = tonumber(base:GetAttribute("NetCount")) or 0, tonumber(base:GetAttribute("NetCap")) or 0
		m.status = string.format("%s %d/%d", tostring(st), cnt, cap)
		return
	end
	if not want then m.status = S("waiting (throw is off)", "chờ (tắt ném lưới)") return end
	if now() < s.backoff then m.status = S("backoff", "tạm nghỉ") Fishing.wakeIn(s.backoff - now()) return end
	if s.pending then m.status = S("waiting catch resolve", "chờ xử lý mẻ cá") Fishing.wakeIn(math.max(0.2, 12.05 - (now() - s.pendingAt))) return end
	local cd = 1.21 - (now() - s.lastThrow)
	if cd > 0 then Fishing.wakeIn(cd) return end

	local d = Data.t
	local native = d ~= nil and fsCall("HasPass", d, "AutoThrow") == true
	if native and not P.wantThrow and now() - s.stateAt < 4 then
		m.status = S("game auto-throw owns the throw", "auto-throw của game đang xử lý")
		Fishing.wakeIn(4.1 - (now() - s.stateAt))
		return
	end
	if not Fishing.onDock(base) then
		if Config.ReturnToDock and now() - s.goHome > 6 then
			s.goHome = now()
			Net.fire("GoHome")
			Log.add("INFO", "Fishing", S("not on own dock, GoHome", "không đứng trên dock của mình, gọi GoHome"))
		end
		m.status = S("not on dock", "không ở dock")
		Fishing.wakeIn(1.5)
		return
	end
	local pr = Fishing.params(base)
	local zc, out = pr.zMid, pr.maxOut / 2 -- the game's default aim
	if native then zc, out = nil, nil -- no-argument throw, as the game does when it does not ask for aim
	elseif P.aim then zc, out = P.aim.zc or zc, P.aim.out or out end
	if zc then
		zc = clamp(zc, pr.zMid - pr.zr, pr.zMid + pr.zr)
		out = clamp(out, 0, pr.maxOut)
	end
	if Fishing.throw(zc, out) then m.status = S("net thrown", "đã ném lưới") end
end

------------------------------------------------------------------------------
-- EVENTS: Kraken and Pirate (keep the net in the water at your dock), Megalodon / Bloop / Bloodmaw (turret)
------------------------------------------------------------------------------
local TURRETS = {
	meg   = { id = "meg",   remote = "MegEvent",   cfgName = "Megalodon", posFn = "MegPos",   cfgKey = "TurretMeg",   label = "Megalodon" },
	bloop = { id = "bloop", remote = "BloopEvent", cfgName = "Bloop",     posFn = "BloopPos", cfgKey = "TurretBloop", label = "Bloop" },
	bloodmaw = { id = "bloodmaw", remote = "BloodmawEvent", cfgName = "Bloodmaw", posFn = "BloodmawPos", cfgKey = "TurretBloodmaw", label = "Bloodmaw" },
}
Events.ts = { key = nil, confirmed = false, mine = false, sawMode = false, tries = 0, kicks = 0, lastEnter = 0, lastFire = 0,
	shots = 0, hits = 0, dmg = 0, from = nil, giveUp = {}, leftKey = nil, lastStatus = "-" }
Events.kr = { windows = 0, lastKey = nil, status = "-" }
Events.prev = {}
Events.completedAt = 0

function Events.turretCandidate(id)
	local def = TURRETS[id]
	if not Config.AutoTurret or not Config[def.cfgKey] or not FS then return nil end
	local w, c = World.s[id], FS[def.cfgName]
	if not w or not c or not w.active or not w.start then return nil end
	if rebirths() < (c.NeedRebirth or 0) then return nil end
	local left = (w.ends or (w.start + (c.Duration or 0))) - snow()
	if left < 8 then return nil end
	local key = id .. ":" .. tostring(w.start)
	if Events.ts.giveUp[key] or Events.ts.leftKey == key then return nil end
	return { id = id, def = def, cfg = c, w = w, left = left, key = key }
end

function Events.turretTick(c)
	local ts, def = Events.ts, c.def
	if ts.key ~= c.key then
		ts.key, ts.confirmed, ts.mine, ts.sawMode, ts.tries, ts.kicks, ts.lastEnter, ts.lastFire, ts.from = c.key, false, false, false, 0, 0, 0, 0, nil
		Log.add("INFO", "Turret", S(def.label .. " is active, entering turret", def.label .. " đang diễn ra, vào turret"))
	end
	local mode = LP:GetAttribute("TurretMode")
	if mode ~= nil then ts.sawMode = true end
	if ts.confirmed and ts.sawMode and mode == nil then -- the player left by hand: respect it for this event
		ts.leftKey, ts.confirmed = c.key, false
		Log.add("INFO", "Turret", S("left the turret manually, stopping for this event", "bạn đã rời turret, dừng cho event này"))
		return "left"
	end
	if not ts.confirmed and mode ~= nil then ts.confirmed = true end
	if not ts.confirmed then
		if now() - ts.lastEnter >= 3 then
			if ts.tries >= 5 then
				ts.giveUp[c.key] = true
				Log.add("WARN", "Turret", S("server never confirmed 'enter' (5 tries), giving up this event", "server không xác nhận 'enter' (5 lần), bỏ qua event này"))
				return "gaveup"
			end
			ts.tries, ts.lastEnter, ts.mine = ts.tries + 1, now(), true
			Net.fire(def.remote, "enter")
		end
		return S("entering", "đang vào turret")
	end
	local cd = (c.cfg.Cooldown or 2) + 0.06
	if now() - ts.lastFire < cd then return S("cooldown", "hồi chiêu") end
	local pos = fsCall(def.posFn, snow() - c.w.start)
	if typeof(pos) ~= "Vector3" then return S("no target position", "không có vị trí mục tiêu") end
	local b = myBase()
	local from = ts.from or (b and b:GetPivot().Position) or (hrp() and hrp().Position)
	if from and (pos - from).Magnitude > (c.cfg.Range or 200) + (c.cfg.HitR or 0) then return S("boss out of range", "boss ngoài tầm bắn") end
	ts.lastFire = now()
	if Net.fire(def.remote, "fire", pos) then ts.shots = ts.shots + 1 end
	return S("firing", "đang bắn")
end

-- server -> client messages of MegEvent / BloopEvent / BloodmawEvent (the game's own script listens as well)
function Events.hook()
	for id, def in pairs(TURRETS) do
		task.spawn(function()
			local r = Net.get(def.remote, 20)
			if not r or not r:IsA("BaseRemoteEvent") then return end
			Core.connect(r.OnClientEvent, function(action, a, _b)
				local ts = Events.ts
				if ts.key == nil or string.sub(ts.key, 1, #id) ~= id then return end
				if action == "turret" then
					if a then
						ts.confirmed = true
					elseif ts.confirmed or ts.mine then
						ts.confirmed, ts.kicks = false, ts.kicks + 1
						if ts.kicks >= 3 then ts.giveUp[ts.key] = true Log.add("WARN", "Turret", S("kicked out of the turret 3x, giving up this event", "bị đẩy khỏi turret 3 lần, bỏ qua event này")) end
					end
				elseif action == "shot" and type(a) == "table" and a.uid == LP.UserId then
					if typeof(a.from) == "Vector3" then ts.from = a.from end
					if a.hit then ts.hits = ts.hits + 1 ts.dmg = ts.dmg + (tonumber(a.dmg) or 0) end
				elseif action == "end" then
					ts.confirmed = false
				end
			end)
		end)
	end
	task.spawn(function()
		local r = Net.get("CatchReady", 20)
		if r and r:IsA("BaseRemoteEvent") then Core.connect(r.OnClientEvent, Fishing.onCatch) end
	end)
	task.spawn(function()
		local r = Net.get("DataUpdate", 20)
		if r and r:IsA("BaseRemoteEvent") then Core.connect(r.OnClientEvent, Data.ingest) end
	end)
end

-- Kraken: the net must be IN the water while the boss is at your dock (BossClient: "keep your net in")
function Events.krakenWindow()
	if not Config.AutoKraken or not FS then return nil end
	local b = World.s.boss
	if not b.active or not b.start then Events.kr.status = "-" return nil end
	local base = myBase()
	if not base then return nil end
	local z = base:GetPivot().Position.Z
	local t = snow() - b.start
	local v = fsCall("KrakenNextVisit", t, base:GetAttribute("Side") or 1, z)
	if type(v) ~= "table" or not v.arrive or not v.leave then Events.kr.status = S("no visit at your dock", "không ghé dock của bạn") return nil end
	local lead, tail = 4, 1.5
	if t < v.arrive - lead or t > v.leave + tail then
		Events.kr.status = t < v.arrive and S("arrives at your dock in " .. fmtDur(v.arrive - t), "đến dock bạn sau " .. fmtDur(v.arrive - t)) or S("visit over", "đã qua dock bạn")
		return nil
	end
	local aim
	local pr = Fishing.params(base)
	local hover = (FS.Kraken and tonumber(FS.Kraken.HoverX)) or 30
	local dockEnd = (FS.River and tonumber(FS.River.DockEndX)) or 59.5
	aim = { zc = clamp(tonumber(v.z) or z, pr.zMid - pr.zr, pr.zMid + pr.zr), out = clamp(dockEnd - pr.r - hover, 0, pr.maxOut) }
	local key = tostring(b.start) .. ":" .. tostring(v.arrive)
	if Events.kr.lastKey ~= key then
		Events.kr.lastKey, Events.kr.windows = key, Events.kr.windows + 1
		Log.add("INFO", "Kraken", S("boss at your dock, net stays in the water", "Kraken đang ở dock bạn, giữ lưới dưới nước"))
	end
	Events.kr.status = S("AT YOUR DOCK, net stays in, " .. fmtDur(v.leave - t) .. " left", "TẠI DOCK, giữ lưới, còn " .. fmtDur(v.leave - t))
	return { aim = aim, left = v.leave - t, arrive = v.arrive, t = t }
end

-- Pirate raid (PirateClient: "keep your net in the water when a ship stops at your dock, every ship you hit drops your
-- own chest"). Ships follow PirateData.ShipPos(wave, ship, t); hits are decided by the server while the net is near
-- a ship, so the net is kept in the water only while a ship is near the dock (Smart) or for the whole raid (Whole).
Events.pr = { status = "-", key = nil, wins = nil, windows = 0, lastCur = nil, mod = nil }

function Events.pirateMod()
	local p = Events.pr
	if p.mod == nil then
		local node = RS:FindFirstChild("PirateData")
		local ok, mod = false, nil
		if node then ok, mod = pcall(require, node) end
		p.mod = (ok and type(mod) == "table" and type(mod.ShipPos) == "function" and type(mod.Waves) == "table") and mod or false
	end
	return p.mod or nil
end

-- time spans (seconds since PirateStart) in which a ship is inside the reach of this base's net
function Events.pirateWindows(PD, base)
	local pos = base:GetPivot().Position
	local zMid, side = pos.Z, pos.X >= 0 and 1 or -1
	local len = tonumber(type(PD.RaidLength) == "function" and PD.RaidLength() or PD.RaidLength) or 300
	local out, cur = {}, nil
	local t = 0
	while t <= len do
		local near = false
		for w, wave in ipairs(PD.Waves) do
			for i = 1, wave.n or 0 do
				local ok, p, state = pcall(PD.ShipPos, w, i, t)
				if ok and typeof(p) == "Vector3" and (state == "sail" or state == "stop") then
					local hit = wave.flag and (PD.FlagHitR or 50) or (PD.HitR or 24)
					if math.abs(p.Z - zMid) <= hit + 22 and (wave.flag or p.X * side > 0) then near = true break end
				end
			end
			if near then break end
		end
		if near then
			if cur and t - cur.b <= 3 then
				cur.b = t
			else
				cur = { a = t, b = t }
				out[#out + 1] = cur
			end
		end
		t = t + 0.5
	end
	return out
end

function Events.pirateWindow()
	local p = Events.pr
	if not Config.AutoPirate then p.status = "-" return nil end
	local w = World.s.pirate
	if not w.active or not w.start then p.status = "-" return nil end
	local PD = Events.pirateMod()
	if not PD then p.status = S("PirateData missing", "thiếu PirateData") return nil end
	local need = tonumber(PD.UnlockRebirth) or 9
	if rebirths() < need then p.status = S("needs Rebirth ", "cần Rebirth ") .. need return nil end
	local base = myBase()
	if not base then return nil end
	local t = snow() - w.start
	local len = tonumber(type(PD.RaidLength) == "function" and PD.RaidLength() or PD.RaidLength) or 300
	local key = tostring(w.start)
	local cur, left = nil, 0
	if Config.PirateMode ~= "Whole" then
		if p.key ~= key then
			p.key, p.wins = key, nil
			local ok, wins = pcall(Events.pirateWindows, PD, base)
			if ok and type(wins) == "table" then p.wins = wins end
		end
	end
	if Config.PirateMode == "Whole" or not p.wins then -- Whole mode, or the plan could not be computed: hold the whole raid
		if t >= -3 and t <= len + 2 then cur, left = key, len + 2 - t end
		if not cur then p.status = S("raid over", "đã hết đợt cướp") return nil end
	else
		local nextIn
		for _, win in ipairs(p.wins) do
			if t >= win.a - 4 and t <= win.b + 2 then cur, left = win, win.b + 2 - t break end
			if t < win.a - 4 and not nextIn then nextIn = win.a - 4 - t end
		end
		if not cur then
			p.status = nextIn and (S("next ship at your dock in ", "tàu kế tiếp tới dock sau ") .. fmtDur(nextIn)) or S("no more ships for you", "hết tàu ghé dock bạn")
			return nil
		end
	end
	local pr = Fishing.params(base)
	local lane = tonumber(PD.Lane) or 32
	local dockEnd = (FS and FS.River and tonumber(FS.River.DockEndX)) or 59.5
	local aim = { zc = pr.zMid, out = clamp(dockEnd - pr.r - lane, 0, pr.maxOut) }
	if p.lastCur ~= cur then
		p.lastCur, p.windows = cur, p.windows + 1
		Log.add("INFO", "Pirate", S("ship near your dock, net stays in the water", "tàu cướp gần dock, giữ lưới dưới nước"))
	end
	p.status = S("SHIPS AT YOUR DOCK, net stays in, ", "TÀU Ở DOCK, giữ lưới, còn ") .. fmtDur(left)
	return { aim = aim, left = left, t = t }
end

-- seconds until the Kraken reaches this dock (0 = there now); nil when it does not concern this player
function Events.krakenIn()
	if not Config.AutoKraken or not FS then return nil end
	local b = World.s.boss
	if not b.active or not b.start then return nil end
	local base = myBase()
	if not base then return nil end
	local t = snow() - b.start
	local v = fsCall("KrakenNextVisit", t, base:GetAttribute("Side") or 1, base:GetPivot().Position.Z)
	if type(v) ~= "table" or not v.arrive or not v.leave or t > v.leave + 1.5 then return nil end
	return math.max(0, v.arrive - t)
end

-- seconds until the next Pirate span at this dock (0 = inside one); nil when it does not concern this player
function Events.pirateIn()
	if not Config.AutoPirate then return nil end
	local PD = Events.pirateMod()
	if not PD or rebirths() < (tonumber(PD.UnlockRebirth) or 9) then return nil end
	local w, p = World.s.pirate, Events.pr
	if w.active and w.start then
		if p.key == tostring(w.start) and p.wins then
			local t = snow() - w.start
			for _, win in ipairs(p.wins) do
				if t <= win.b + 2 then return math.max(0, win.a - 4 - t) end
			end
			return nil
		end
		return 0
	end
	if type(w.nextAt) == "number" then return math.max(0, w.nextAt - snow()) end
	return nil
end

-- true when something this player joins is active or starts within `sec` seconds (used to keep trips away)
function Events.soon(sec)
	local s, t = World.s, snow()
	if Config.AutoTurret and FS then
		for id, def in pairs(TURRETS) do
			local c = FS[def.cfgName]
			if Config[def.cfgKey] and c and rebirths() >= (c.NeedRebirth or 0) then
				if Events.turretCandidate(id) then return true, def.label end
				local at = s[id] and s[id].nextAt
				if type(at) == "number" and at > t and at - t <= sec then return true, def.label end
			end
		end
	end
	local k = Events.krakenIn()
	if k and k <= sec then return true, "Kraken" end
	local pi = Events.pirateIn()
	if pi and pi <= sec then return true, "Pirate" end
	return false
end

function Events.track()
	local s, p = World.s, Events.prev
	local names = { meg = "Megalodon", bloop = "Bloop", bloodmaw = "Bloodmaw", boss = "Kraken", pirate = "Pirate" }
	for k, label in pairs(names) do
		local a = s[k] and s[k].active == true
		if p[k] ~= nil and p[k] ~= a then
			Log.add("INFO", "Event", label .. (a and S(" started", " bắt đầu") or S(" ended", " kết thúc")))
			if not a then Events.completedAt = now() end
		end
		p[k] = a
	end
	local rn = s.river.name
	if p.river ~= rn then
		if p.river ~= nil then Log.add("INFO", "Event", "River: " .. tostring(rn or "-")) end
		p.river = rn
	end
	local wa = s.wave.active == true
	if p.wave ~= nil and p.wave ~= wa then Log.add("INFO", "Event", "Wave Rush" .. (wa and S(" started", " bắt đầu") or S(" ended", " kết thúc"))) end
	p.wave = wa
end

function Events.tick(m)
	local P, ts = Core.plan, Events.ts
	if P.owner == "turret" and P.turret and canAct() then
		m.status = tostring(Events.turretTick(P.turret) or "-")
		Events.ts.lastStatus = m.status
		return
	end
	if ts.confirmed and ts.mine then -- leave only a turret that this script entered
		local def = TURRETS[string.match(ts.key or "", "^(%a+):") or ""]
		if def then Net.fire(def.remote, "leave") end
		ts.confirmed, ts.mine = false, false
		Log.add("INFO", "Turret", S("left the turret", "đã rời turret"))
	end
	m.status = (P.owner == "kraken" and Events.kr.status) or (P.owner == "pirate" and Events.pr.status) or S("no event to join", "không có event để tham gia")
end

------------------------------------------------------------------------------
-- PLANNER: the central arbiter. One owner at a time controls the net.
--   turret (Bloodmaw/Megalodon/Bloop)  >  kraken window  >  pirate window  >  normal fishing  >  idle
------------------------------------------------------------------------------
function Planner.run()
	local P = { owner = "idle", reason = "", holdReel = false, wantThrow = false }
	World.read()
	Events.track()
	if not Core.master then
		Core.setState("Paused")
	elseif Core.paused then
		Core.setState("Recovering")
	else
		if canAct() and tutorialDone() then
			for _, id in ipairs({ "bloodmaw", "meg", "bloop" }) do
				local c = Events.turretCandidate(id)
				if c then
					if Config.Priority == "Quest" and Rewards.nearComplete and Rewards.nearComplete() and c.left > 60 then
						P.reason = S("turret deferred: a quest is almost done", "hoãn turret: có quest sắp xong")
					else
						P.owner, P.turret, P.reason, P.noThrow = "turret", c, c.id, true
						break
					end
				end
			end
			if P.owner == "idle" then
				local w = Events.krakenWindow()
				if w then P.owner, P.holdReel, P.wantThrow, P.aim, P.reason, P.kw = "kraken", true, true, w.aim, "kraken", w end
			end
			if P.owner == "idle" then
				local okp, w = pcall(Events.pirateWindow) -- a bug in the raid code must never stop the planner
				if okp and w then P.owner, P.holdReel, P.wantThrow, P.aim, P.reason, P.pw = "pirate", true, true, w.aim, "pirate", w end
			end
			if P.owner == "idle" and (Config.AutoThrow or Config.AutoReel) then P.owner = "fishing" end
		end
		-- label for the dashboard
		local anyErr = false
		for _, m in pairs(Core.mods) do if m.status == "error" and now() < m.backoff then anyErr = true end end
		if Config.Mode == "Monitor" then Core.setState("Scanning")
		elseif anyErr then Core.setState("Error")
		elseif Rewards.busy then Core.setState("Claiming")
		elseif P.owner == "kraken" and P.kw and P.kw.t < P.kw.arrive then Core.setState("Preparing")
		elseif P.owner == "turret" or P.owner == "kraken" or P.owner == "pirate" then Core.setState("Executing")
		elseif P.owner == "fishing" then
			local b = myBase()
			local st = b and b:GetAttribute("NetState")
			Core.setState((st == "Fishing" or st == "Out" or st == "Reeling") and "Waiting" or "Executing")
		elseif now() - Events.completedAt < 6 then Core.setState("Completed")
		else Core.setState("Idle") end
	end
	Core.plan = P
end

------------------------------------------------------------------------------
-- REWARDS: contracts (quests), daily challenge, Leviathan pass, Haunted pass,
--          daily / online gifts, wheel spins, fish index.  Every claim is verified.
------------------------------------------------------------------------------
Rewards.s = {
	contracts = nil, challenge = nil, pass = nil, hw = nil, rw = nil, spin = nil,
	claimed = { contract = 0, challenge = 0, pass = 0, halloween = 0, daily = 0, gift = 0, spin = 0, index = 0, mutset = 0 },
	fails = {}, tasks = {}, lastNote = "-",
}
Rewards.busy = false

local function unwrap(res)
	if type(res) ~= "table" then return nil end
	if type(res.state) == "table" then return res.state end
	return res
end
local function okRes(res) return type(res) == "table" and res.ok ~= false and res.err == nil end
local function errOf(res)
	if type(res) == "table" then return tostring(res.err or res.msg or "no ok flag") end
	return tostring(res)
end

-- stop hammering a claim the server keeps refusing: 3 refusals -> 2 minute pause for that key
function Rewards.allowed(key)
	local f = Rewards.s.fails[key]
	return not f or f.n < 3 or now() > f.untilT
end
function Rewards.refused(key, why)
	local f = Rewards.s.fails[key] or { n = 0, untilT = 0 }
	f.n, f.untilT = f.n + 1, now() + 120
	Rewards.s.fails[key] = f
	Log.add("WARN", "Rewards", key .. ": " .. tostring(why))
end
function Rewards.accepted(key) Rewards.s.fails[key] = nil end

local function claimedCount(map, tier)
	if type(map) ~= "table" then return false end
	return map[tostring(tier)] == true or map[tier] == true
end
local function passClaimable(st)
	if type(st) ~= "table" then return 0 end
	local n = 0
	for t = 1, tonumber(st.tier) or 0 do
		if not claimedCount(st.free, t) then n = n + 1 end
		if st.vip and not claimedCount(st.gold, t) then n = n + 1 end -- Gold track only when owned
	end
	return n
end
local function hwClaimable(st)
	if type(st) ~= "table" then return 0 end
	local n = 0
	for t = 1, tonumber(st.tier) or 0 do
		if not claimedCount(st.pass, t) then n = n + 1 end
		if st.vip and not claimedCount(st.vpass, t) then n = n + 1 end
	end
	return n
end

function Rewards.nearComplete()
	local st = Rewards.s.contracts
	for _, c in ipairs(st and st.list or {}) do
		if type(c) == "table" and c.k ~= "wait" then
			local g = tonumber(c.goal) or 0
			local r = g > 0 and (tonumber(c.p) or 0) / g or 0
			if r >= (Config.QuestDefer or 0.85) and r < 1 then return true end
		end
	end
	return false
end
function Rewards.hasClaimable()
	local st = Rewards.s.contracts
	for _, c in ipairs(st and st.list or {}) do
		if type(c) == "table" and c.k ~= "wait" and (tonumber(c.p) or 0) >= (tonumber(c.goal) or math.huge) then return true end
	end
	return false
end

-- 1) contracts ---------------------------------------------------------------
function Rewards.doContracts()
	local ok, res = Net.invoke("Contracts", "state")
	local st = ok and unwrap(res) or nil
	if not st or type(st.list) ~= "table" then return end
	Rewards.s.contracts = st
	if not (Config.AutoContracts and canAct()) then return end
	for i, c in ipairs(st.list) do
		if type(c) == "table" and c.k ~= "wait" and (tonumber(c.p) or 0) >= (tonumber(c.goal) or math.huge) then
			local key = "contract" .. i
			if Rewards.allowed(key) then
				local ok2, r2 = Net.invoke("Contracts", "claim", i)
				if ok2 and okRes(r2) then
					local ns = unwrap(r2)
					if not (ns and type(ns.list) == "table") then
						local ok3, r3 = Net.invoke("Contracts", "state")
						ns = ok3 and unwrap(r3) or nil
					end
					local e = ns and ns.list and ns.list[i]
					local done = ns ~= nil and (e == nil or e.k == "wait" or (tonumber(e.p) or 0) < (tonumber(e.goal) or math.huge) or (tonumber(ns.done) or 0) > (tonumber(st.done) or 0))
					if ns then Rewards.s.contracts = ns end
					if done then
						Rewards.s.claimed.contract = Rewards.s.claimed.contract + 1
						Rewards.accepted(key)
						Log.add("OK", "Quest", S("claimed contract #" .. i .. " (" .. tostring(c.k) .. ")", "đã nhận quest #" .. i .. " (" .. tostring(c.k) .. ")"))
					else
						Rewards.refused(key, "claim sent but contract unchanged")
					end
				else
					Rewards.refused(key, errOf(r2))
				end
			end
		end
	end
end

-- 2) daily species challenge ---------------------------------------------------
function Rewards.doChallenge()
	local ok, res = Net.invoke("Challenge", "state")
	local st = ok and unwrap(res) or nil
	if not st or type(st.tiers) ~= "table" then return end
	Rewards.s.challenge = st
	if not (Config.AutoChallenge and canAct()) then return end
	for t, tier in ipairs(st.tiers) do
		if type(tier) == "table" and tier.done and not tier.claimed then
			local key = "challenge" .. t
			if Rewards.allowed(key) then
				local ok2, r2 = Net.invoke("Challenge", "claim", t)
				local ns = ok2 and okRes(r2) and unwrap(r2) or nil
				local nt = ns and ns.tiers and ns.tiers[t]
				if nt and nt.claimed then
					Rewards.s.claimed.challenge = Rewards.s.claimed.challenge + 1
					Rewards.s.challenge = ns
					Rewards.accepted(key)
					Log.add("OK", "Challenge", S("claimed tier " .. t, "đã nhận mốc " .. t))
				else
					Rewards.refused(key, ok2 and errOf(r2) or "claim failed")
				end
			end
		end
	end
end

-- 3) Leviathan season pass (free track; Gold only if the account owns it) -----
local passUnlock
function Rewards.doPass()
	if not passUnlock then
		passUnlock = 4
		pcall(function() local m = require(RS:WaitForChild("SeasonPass", 5)) if tonumber(m.UnlockRebirth) then passUnlock = m.UnlockRebirth end end)
	end
	if rebirths() < passUnlock then return end
	local ok, res = Net.invoke("SeasonPass", "state")
	local st = ok and unwrap(res) or nil
	if not st then return end
	Rewards.s.pass = st
	local before = passClaimable(st)
	if before <= 0 or not (Config.AutoPass and canAct()) or not Rewards.allowed("pass") then return end
	local ok2, r2 = Net.invoke("SeasonPass", "claimAll")
	local ns = ok2 and okRes(r2) and unwrap(r2) or nil
	if not (ns and ns.tier) then
		local ok3, r3 = Net.invoke("SeasonPass", "state")
		ns = ok3 and unwrap(r3) or nil
	end
	if ns then Rewards.s.pass = ns end
	local after = passClaimable(ns)
	if ns and after < before then
		Rewards.s.claimed.pass = Rewards.s.claimed.pass + (before - after)
		Rewards.accepted("pass")
		Log.add("OK", "Pass", S("claimed " .. (before - after) .. " pass reward(s)", "đã nhận " .. (before - after) .. " phần thưởng pass"))
	else
		Rewards.refused("pass", ok2 and errOf(r2) or "claimAll refused")
	end
end

-- 4) Haunted pass (Halloween event), same shape as the season pass ----------------
function Rewards.doHalloween()
	if not World.s.hw.on then return end
	local ok, res = Net.invoke("Halloween", "state")
	local st = ok and unwrap(res) or nil
	if not st then return end
	Rewards.s.hw = st
	if not (Config.AutoHalloween and canAct()) then return end
	local sent = 0
	for t = 1, tonumber(st.tier) or 0 do
		if sent >= 6 then break end
		for _, gold in ipairs({ false, true }) do
			local map = gold and st.vpass or st.pass
			if (not gold or st.vip) and not claimedCount(map, t) and Rewards.allowed("hw" .. t .. tostring(gold)) then
				local ok2, r2 = Net.invoke("Halloween", "claim", { tier = t, gold = gold })
				sent = sent + 1
				if not (ok2 and okRes(r2)) then Rewards.refused("hw" .. t .. tostring(gold), errOf(r2)) else Rewards.accepted("hw" .. t .. tostring(gold)) end
			end
		end
	end
	if sent > 0 then
		local before = hwClaimable(st)
		local ok3, r3 = Net.invoke("Halloween", "state")
		local ns = ok3 and unwrap(r3) or nil
		if ns then
			Rewards.s.hw = ns
			local diff = before - hwClaimable(ns)
			if diff > 0 then
				Rewards.s.claimed.halloween = Rewards.s.claimed.halloween + diff
				Log.add("OK", "Halloween", S("claimed " .. diff .. " event reward(s)", "đã nhận " .. diff .. " phần thưởng event"))
			end
		end
	end
end

-- 5) daily reward + timed online gifts ----------------------------------------
function Rewards.doDailyGifts()
	local ok, res = Net.invoke("Rewards", "state")
	local st = ok and unwrap(res) or nil
	if not st then return end
	Rewards.s.rw = st
	if not canAct() then return end
	if Config.AutoDaily and type(st.daily) == "table" and st.daily.claimable and Rewards.allowed("daily") then
		local ok2, r2 = Net.invoke("Rewards", "claimDaily")
		local ok3, r3 = Net.invoke("Rewards", "state")
		local ns = ok3 and unwrap(r3) or nil
		if ok2 and okRes(r2) and ns and ns.daily and not ns.daily.claimable then
			Rewards.s.claimed.daily = Rewards.s.claimed.daily + 1
			Rewards.accepted("daily")
			Log.add("OK", "Daily", S("daily reward claimed", "đã nhận thưởng hằng ngày"))
		else
			Rewards.refused("daily", ok2 and errOf(r2) or "claimDaily failed")
		end
		if ns then Rewards.s.rw, st = ns, ns end
	end
	if Config.AutoGifts and type(st.gifts) == "table" then
		for i, g in pairs(st.gifts) do
			if type(g) == "table" and g.ready and not g.claimed and Rewards.allowed("gift" .. tostring(i)) then
				local ok2, r2 = Net.invoke("Rewards", "claimGift", tonumber(i) or i)
				if ok2 and okRes(r2) then
					Rewards.s.claimed.gift = Rewards.s.claimed.gift + 1
					Rewards.accepted("gift" .. tostring(i))
					Log.add("OK", "Gift", S("online gift #" .. tostring(i) .. " claimed", "đã nhận quà online #" .. tostring(i)))
				else
					Rewards.refused("gift" .. tostring(i), errOf(r2))
				end
			end
		end
	end
end

-- 6) wheel spins (spins are earned in game; nothing is bought) -------------------
-- Wheel (RetentionClient). `state` carries the wheel as state.spin = { spins, nextIn }; `spin` answers
-- { ok, index, text, state = { spins, nextIn } }, the game plays its ~5.5 s wheel animation and then calls `claim`.
-- v2.0 read state.spins (always nil) and never claimed, so the wheel never turned. A free spin arrives every 30 min.
function Rewards.doSpin()
	local ok, res = Net.invoke("Retention", "state")
	local top = ok and type(res) == "table" and res or nil
	if not top then return end
	local st = type(top.spin) == "table" and top.spin or (type(top.state) == "table" and type(top.state.spin) == "table" and top.state.spin) or nil
	if not st then return end
	Rewards.s.spin = st
	local tk = Rewards.s.tasks.spin
	local function schedule(sp)
		local ni = tonumber(sp and sp.nextIn)
		if tk and ni and (tonumber(sp.spins) or 0) <= 0 then tk.due = now() + clamp(ni + 3, 15, 1900) end
	end
	if not (Config.AutoSpin and canAct()) then return end
	local left = tonumber(st.spins) or 0
	local n = 0
	while left > 0 and n < 5 and canAct() and Rewards.allowed("spin") do
		local ok2, r2 = Net.invoke("Retention", "spin")
		n = n + 1
		if ok2 and type(r2) == "table" and r2.ok == true and type(r2.index) == "number" then
			local ns = type(r2.state) == "table" and r2.state or st
			Rewards.s.spin = ns
			left = tonumber(ns.spins) or math.max(0, left - 1)
			Rewards.s.claimed.spin = Rewards.s.claimed.spin + 1
			Rewards.accepted("spin")
			Log.add("OK", "Spin", S("wheel: ", "vòng quay: ") .. tostring(r2.text or r2.index))
			task.wait(5.6) -- the game finishes its wheel animation before it claims
			local ok3, r3 = Net.invoke("Retention", "claim")
			Log.add("DEBUG", "Spin", "claim -> " .. tostring(ok3) .. " " .. (type(r3) == "table" and tostring(r3.ok) or tostring(r3)))
		else
			Rewards.refused("spin", ok2 and errOf(r2) or "spin refused")
			break
		end
	end
	if n > 0 then
		local ok4, r4 = Net.invoke("Retention", "state")
		local sp2 = ok4 and type(r4) == "table" and type(r4.spin) == "table" and r4.spin or nil
		if sp2 then
			Rewards.s.spin = sp2
			schedule(sp2)
		end
	else
		schedule(st)
	end
end

-- the server announces a new free spin: check the wheel right away instead of waiting for the timer
function Rewards.hookSpin()
	task.spawn(function()
		local r = Net.get("RetentionPing", 20)
		if r and r:IsA("BaseRemoteEvent") then
			Core.connect(r.OnClientEvent, function(p)
				if type(p) == "table" and p.kind == "spinAdded" then
					local tk = Rewards.s.tasks.spin
					if tk then tk.due = 0 end
					wakeMod("Rewards")
				end
			end)
		end
	end)
end

-- 7) fish index pages + mutation sets --------------------------------------------
function Rewards.doIndex()
	if not canAct() then return end
	if Config.AutoIndex then
		local ok, res = Net.invoke("Rewards", "index")
		local idx = ok and type(res) == "table" and (type(res.index) == "table" and res.index or res) or nil
		if idx then
			for id, e in pairs(idx) do
				local can = e == true or (type(e) == "table" and (e.claimable == true or e.ready == true))
				local key = "index" .. tostring(id)
				if can and Rewards.allowed(key) then
					local ok2, r2 = Net.invoke("Rewards", "claimIndex", tonumber(id) or id)
					if ok2 and okRes(r2) then
						Rewards.s.claimed.index = Rewards.s.claimed.index + 1
						Rewards.accepted(key)
						Log.add("OK", "Index", S("index page " .. tostring(id) .. " claimed", "đã nhận trang index " .. tostring(id)))
					else
						Rewards.refused(key, errOf(r2))
					end
				end
			end
		end
	end
	if Config.AutoMutSets then
		local ok, r = Net.invoke("Rewards", "claimMutSetAll")
		if ok and type(r) == "table" and r.ok == true then
			Rewards.s.claimed.mutset = Rewards.s.claimed.mutset + 1
			Log.add("OK", "Index", S("mutation set rewards claimed", "đã nhận thưởng bộ đột biến"))
		end
	end
end

-- manual code redeem (the code list is server side, it is not in the dump)
function Rewards.redeem(code)
	code = tostring(code or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if code == "" then return false, "empty" end
	local ok, res = Net.invoke("Rewards", "redeem", code)
	if ok and okRes(res) then return true, tostring(type(res) == "table" and (res.msg or "ok") or "ok") end
	return false, ok and errOf(res) or tostring(res)
end

-- scheduler: each task has its own period, "Claim now" resets them all -------------
Rewards.taskDefs = {
	{ name = "contracts", every = 20,  on = function() return true end,                    fn = Rewards.doContracts },
	{ name = "challenge", every = 45,  on = function() return true end,                    fn = Rewards.doChallenge },
	{ name = "pass",      every = 60,  on = function() return true end,                    fn = Rewards.doPass },
	{ name = "halloween", every = 60,  on = function() return World.s.hw.on end,           fn = Rewards.doHalloween },
	{ name = "daily",     every = 60,  on = function() return true end,                    fn = Rewards.doDailyGifts },
	{ name = "spin",      every = 120, on = function() return true end,                    fn = Rewards.doSpin },
	{ name = "index",     every = 180, on = function() return true end,                    fn = Rewards.doIndex },
}
for _, t in ipairs(Rewards.taskDefs) do Rewards.s.tasks[t.name] = { due = 0, last = 0, err = nil } end

function Rewards.claimNow() for _, t in pairs(Rewards.s.tasks) do t.due = 0 end end

function Rewards.tick(m)
	if not canRead() or not tutorialDone() then m.status = S("off", "tắt") Rewards.busy = false return end
	local scale = math.max(0.5, (Config.RewardInterval or 25) / 25)
	local ran = 0
	for _, def in ipairs(Rewards.taskDefs) do
		local t = Rewards.s.tasks[def.name]
		if now() >= t.due and def.on() then
			t.due = now() + def.every * scale
			Rewards.busy = true
			local ok, err = pcall(def.fn)
			t.last, t.err = now(), (not ok) and tostring(err) or nil
			if not ok then Log.add("ERR", "Rewards." .. def.name, tostring(err)) end
			ran = ran + 1
		end
	end
	Rewards.busy = false
	m.status = ran > 0 and (S("checked ", "đã kiểm tra ") .. ran) or S("waiting", "chờ")
end

------------------------------------------------------------------------------
-- reporting helpers for the Quest Manager page
------------------------------------------------------------------------------
local HOW = {
	count = { "Fishing: every catch counts", "Câu cá: mọi mẻ đều tính" },
	rarity = { "Fishing: needs the rarity (Luck / net tier help)", "Câu cá: cần độ hiếm (Luck / lưới tốt hơn giúp ích)" },
	mutation = { "Fishing: needs a mutation (Shimmer river event, Wave Rush help)", "Câu cá: cần đột biến (River Shimmer, Wave Rush giúp ích)" },
	value = { "Fishing: needs a valuable fish", "Câu cá: cần cá giá trị cao" },
	species = { "Fishing: that species only", "Câu cá: đúng loài yêu cầu" },
	collect = { "Collect / index progress", "Thu thập / tiến độ index" },
	showcase = { "Showcase (placed by hand in game)", "Showcase (đặt tay trong game)" },
	discovery = { "Discover a new species", "Khám phá loài mới" },
	wait = { "Waiting for the next contract (the Robux skip is never used)", "Đang chờ contract mới (không bao giờ dùng nút Robux)" },
}
function Rewards.contractText()
	local st = Rewards.s.contracts
	if not st or type(st.list) ~= "table" then return S("No contract data yet (Automation off or not pulled).", "Chưa có dữ liệu contract (đang tắt hoặc chưa tải).") end
	local rows = {}
	for i, c in ipairs(st.list) do
		if type(c) == "table" then
			local g, p = tonumber(c.goal) or 0, tonumber(c.p) or 0
			local ratio = g > 0 and p / g or 0
			local how = HOW[c.k] and S(HOW[c.k][1], HOW[c.k][2]) or tostring(c.k)
			local line
			if c.k == "wait" then
				line = string.format("#%d  [%s] %s", i, tostring(c.role or "-"), how)
				if tonumber(c.waitIn) then line = line .. "  " .. fmtDur(c.waitIn) end
			else
				line = string.format("#%d  [%s] %s  %s/%s (%d%%)%s\n      %s", i, tostring(c.role or "-"), tostring(c.text or c.k), fmtNum(p), fmtNum(g), math.floor(ratio * 100),
					p >= g and (S("  CLAIMABLE", "  CÓ THỂ NHẬN")) or "", how)
				-- ETA only from this session's measured catch rate and only for plain count contracts
				local mins = (now() - Fishing.s.t0) / 60
				if c.k == "count" and p < g and Fishing.s.fish >= 10 and mins > 1 then
					line = line .. string.format("  ~%s", fmtDur((g - p) / (Fishing.s.fish / mins) * 60))
				end
			end
			rows[#rows + 1] = line
		end
	end
	table.sort(rows)
	return table.concat(rows, "\n")
end
function Rewards.challengeText()
	local st = Rewards.s.challenge
	if not st then return S("No challenge data yet.", "Chưa có dữ liệu challenge.") end
	local sp = speciesOf(st.species)
	local out = { S("Catch: ", "Bắt: ") .. (sp and sp.Name or tostring(st.species)) .. string.format("  (%s)", tostring(tonumber(st.n) or 0)) }
	for t, tier in ipairs(st.tiers or {}) do
		if type(tier) == "table" then
			out[#out + 1] = string.format("  %d) %s  %s", t, tostring(tier.goal or "?"), tier.claimed and S("claimed", "đã nhận") or (tier.done and S("READY", "SẴN SÀNG") or "..."))
		end
	end
	if tonumber(st.endsIn) then out[#out + 1] = S("Resets in ", "Làm mới sau ") .. fmtDur(st.endsIn) end
	return table.concat(out, "\n")
end
function Rewards.passText()
	local st = Rewards.s.pass
	local lines = {}
	if st then
		lines[#lines + 1] = string.format("%s: tier %s  XP %s  | %s: %d  | Gold: %s", S("Leviathan pass", "Pass Leviathan"), tostring(st.tier), tostring(st.xp), S("claimable", "có thể nhận"), passClaimable(st), st.vip and S("owned", "đã sở hữu") or S("not owned", "chưa sở hữu"))
	elseif rebirths() < (passUnlock or 4) then
		lines[#lines + 1] = S("Season pass unlocks at Rebirth ", "Pass mở ở Rebirth ") .. tostring(passUnlock or 4)
	end
	local hw = Rewards.s.hw
	if hw then lines[#lines + 1] = string.format("Haunted pass: tier %s  | %s: %d", tostring(hw.tier), S("claimable", "có thể nhận"), hwClaimable(hw)) end
	local rw = Rewards.s.rw
	if rw and type(rw.daily) == "table" then lines[#lines + 1] = string.format("%s: %s  (streak %s)", S("Daily", "Hằng ngày"), rw.daily.claimable and S("READY", "SẴN SÀNG") or S("claimed", "đã nhận"), tostring(rw.daily.streak or "-")) end
	local sp = Rewards.s.spin
	if sp then lines[#lines + 1] = S("Wheel spins: ", "Lượt quay: ") .. tostring(tonumber(sp.spins) or 0) end
	if #lines == 0 then return S("No data yet.", "Chưa có dữ liệu.") end
	return table.concat(lines, "\n")
end
function Rewards.claimedText()
	local c = Rewards.s.claimed
	return string.format("%s %d · %s %d · %s %d · Halloween %d · %s %d · %s %d · %s %d · Index %d",
		S("Quests", "Quest"), c.contract, "Challenge", c.challenge, "Pass", c.pass, c.halloween, S("Daily", "Daily"), c.daily, S("Gifts", "Quà"), c.gift, S("Spins", "Quay"), c.spin, c.index)
end

------------------------------------------------------------------------------
-- PRESETS: what each kind of bonus is worth to the chosen build (Skill Tree, upgrades, potions,
-- tackle, pets). These weights are heuristics of this script, not game data; wherever the game ships
-- its own formula (CastStats, ShowcaseIncome, PieceBonus, PetMultAt...) that formula is used instead.
------------------------------------------------------------------------------
local PRESETS = {
	Balanced = { luck = 1.0, mut = 0.8, income = 1.0, sell = 1.0, cap = 1.0, reach = 0.7, size = 0.9, twins = 0.9, surge = 0.8, offline = 0.3, bait = 0.3, rarer = 0.7, helper = 0.5, spear = 0.5, boat = 0.5, pet = 0.5, crewLuck = 0.5, crewWait = 0.5, crewFish = 0.5, showcase = 1.0, qol = 0.2 },
	Money    = { luck = 0.6, mut = 0.8, income = 1.6, sell = 1.6, cap = 0.9, reach = 0.5, size = 1.0, twins = 0.8, surge = 0.8, offline = 0.5, bait = 0.4, rarer = 0.5, helper = 0.5, spear = 0.5, boat = 0.6, pet = 0.6, crewLuck = 0.3, crewWait = 0.3, crewFish = 0.3, showcase = 1.5, qol = 0.2 },
	Luck     = { luck = 1.7, mut = 1.5, income = 0.6, sell = 0.5, cap = 0.7, reach = 0.6, size = 0.7, twins = 0.8, surge = 0.7, offline = 0.2, bait = 0.3, rarer = 1.3, helper = 0.3, spear = 0.3, boat = 0.3, pet = 0.4, crewLuck = 0.6, crewWait = 0.3, crewFish = 0.3, showcase = 0.6, qol = 0.2 },
	Net      = { luck = 0.8, mut = 0.6, income = 0.7, sell = 0.7, cap = 1.7, reach = 1.3, size = 1.2, twins = 1.5, surge = 1.3, offline = 0.2, bait = 0.3, rarer = 0.6, helper = 0.3, spear = 0.3, boat = 0.3, pet = 0.4, crewLuck = 0.3, crewWait = 0.3, crewFish = 0.3, showcase = 0.6, qol = 0.2 },
	Crew     = { luck = 0.7, mut = 0.5, income = 0.7, sell = 0.7, cap = 0.6, reach = 0.4, size = 0.6, twins = 0.6, surge = 0.6, offline = 0.3, bait = 0.2, rarer = 0.5, helper = 1.6, spear = 1.6, boat = 1.6, pet = 1.6, crewLuck = 1.6, crewWait = 1.6, crewFish = 1.6, showcase = 0.7, qol = 0.2 },
}
Config.Preset = "Balanced"
local function presetW() return PRESETS[Config.Preset] or PRESETS.Balanced end

-- how much of "1 unit" one skill-tree Fx value is worth (reach is in feet, the rest are fractions)
local FXNORM = { reach = 1 / 20, surge = 0.08, offline = 0.6, bait = 0.5, helper = 0.6, spear = 0.6, boat = 0.6, pet = 0.6, crewWait = 0.6, rarer = 2 }
local function fxValue(fx)
	local w, v = presetW(), 0
	for k, x in pairs(fx or {}) do v = v + (w[k] or 0.3) * (tonumber(x) or 0) * (FXNORM[k] or 1) end
	return v
end

-- approximate gain of ONE level of each upgrade (category, fraction), read from the in-game descriptions
local UPV = {
	Reel = { "cap", 0.04 }, Luck = { "luck", 0.05 }, Sell = { "qol", 0.03 }, Walk = { "qol", 0.02 }, Weave = { "cap", 0.06 },
	BigBait = { "size", 0.06 }, Twin = { "twins", 0.05 }, Golden = { "mut", 0.05 }, Bulk = { "offline", 0.10 }, Treasure = { "income", 0.04 },
	BaitSave = { "bait", 0.05 }, Showroom = { "showcase", 0.04 }, Sense = { "rarer", 0.03 }, Wide = { "reach", 0.05 }, RareTwin = { "twins", 0.03 },
	Monger = { "sell", 0.10 }, Crew = { "crewWait", 0.05 }, Colossus = { "size", 0.02 }, Trophy = { "showcase", 0.05 }, Ascendant = { "showcase", 0.05 },
	Crown = { "showcase", 0.04 }, Titan = { "size", 0.015 }, Fleet = { "crewLuck", 0.10 }, Observatory = { "showcase", 0.07 }, Unchained = { "showcase", 0.06 },
	Infinite = { "cap", 0.02 },
}
local function upgradeWorth(id)
	local e = UPV[id]
	if not e then return 0.02 * (presetW().qol or 0.2) end
	return (presetW()[e[1]] or 0.3) * e[2]
end

------------------------------------------------------------------------------
-- SMART COOLER:  BestSetup -> smart fuse -> sell everything that is not kept.
-- Event driven: a change of the Cooler data wakes it (debounced), no 60 s polling.
-- Every step is verified with fresh data; nothing repeats when nothing changed.
------------------------------------------------------------------------------
Cooler.s = { last = nil, sold = 0, shucked = 0, fused = 0, cycles = 0, bestRuns = 0, bestSig = nil, incomeGain = 0, lastRun = 0, note = "-", busy = false, revSeen = -1 }

local function showcasePlaced(d)
	local out = {}
	if type(d.Showcase) == "table" then
		for slot, f in pairs(d.Showcase) do if type(f) == "table" then out[#out + 1] = { slot = slot, fish = f } end end
	end
	return out
end
function Cooler.income(d)
	local sum = 0
	for _, e in ipairs(showcasePlaced(d)) do sum = sum + (fsCall("ShowcaseIncome", d, e.fish) or 0) end
	return sum
end
-- sorted ascending list of what each pedestal currently earns (empty pedestals count as 0, locked ones are excluded)
function Cooler.weakList(d)
	local list, placed = {}, 0
	for _, e in ipairs(showcasePlaced(d)) do
		placed = placed + 1
		if not e.fish.locked then list[#list + 1] = fsCall("ShowcaseIncome", d, e.fish) or 0 end
	end
	local open = fsCall("OpenSlots", d)
	local empty = math.max(0, (type(open) == "table" and #open or 0) - placed)
	for _ = 1, empty do list[#list + 1] = 0 end
	table.sort(list)
	return list
end
local function coolerTotalOf(d)
	local n = 0
	if d and type(d.Cooler) == "table" then for _, st in pairs(d.Cooler) do if type(st) == "table" then n = n + (tonumber(st.n) or 0) end end end
	return n
end
function Cooler.sig(d)
	local stacks = 0
	if d and type(d.Cooler) == "table" then for _ in pairs(d.Cooler) do stacks = stacks + 1 end end
	return coolerTotalOf(d) .. "|" .. stacks .. "|" .. count(d and d.Showcase)
end

-- what is still needed by a challenge / contract (the rules of the keep set)
function Cooler.keepInfo()
	local info = { species = {}, rarity = {}, anyMut = false }
	local ch = Rewards.s.challenge
	if ch and ch.species ~= nil then
		for _, t in ipairs(ch.tiers or {}) do if type(t) == "table" and not t.claimed then info.species[ch.species] = "challenge" break end end
	end
	local ct = Rewards.s.contracts
	for _, c in ipairs(ct and ct.list or {}) do
		if type(c) == "table" and c.k ~= "wait" and (tonumber(c.p) or 0) < (tonumber(c.goal) or 0) then
			if c.k == "species" and c.s ~= nil and not info.species[c.s] then info.species[c.s] = "contract" end
			if c.k == "rarity" and c.r ~= nil then info.rarity[c.r] = true end
			if c.k == "mutation" then info.anyMut = true end
		end
	end
	return info
end
function Cooler.indexNew(d, f)
	if not hasMu(f.mu) or type(d.MutDiscovered) ~= "table" or next(d.MutDiscovered) == nil then return false end
	local m = d.MutDiscovered[f.mu]
	return not (type(m) == "table" and m[f.s])
end
-- used by the catch resolver as well: a fish the Smart rules want to keep
function Cooler.needs(f)
	local d = Data.t
	if not d then return false end
	local info = Cooler.keepInfo()
	if info.species[f.s] then return true end
	local sp = speciesOf(f.s)
	if info.rarity[sp and tonumber(sp.Rarity) or tonumber(f.r) or 0] then return true end
	if info.anyMut and hasMu(f.mu) then return true end
	return Cooler.indexNew(d, f)
end
function Cooler.stackKeep(d, key, stack, info, never, fav)
	if fav[key] then return "star" end
	if Config.ProtectSpecial ~= false and type(stack.k) == "table" and next(stack.k) ~= nil then return "special" end
	local sp = speciesOf(stack.s)
	local nm = sp and sp.Name and string.lower(tostring(sp.Name))
	if nm and never[nm] then return "never" end
	if info.species[stack.s] then return info.species[stack.s] end
	if info.rarity[sp and tonumber(sp.Rarity) or 0] or (info.anyMut and hasMu(stack.mu)) then return "contract" end
	if Config.ProtectMutation and hasMu(stack.mu) then return "mutation" end
	if Cooler.indexNew(d, stack) then return "index" end
	return nil
end

function Cooler.analyze()
	local d = Data.t
	if not d or type(d.Cooler) ~= "table" then return nil end
	local never, fav, info = neverSet(), type(d.CoolerFav) == "table" and d.CoolerFav or {}, Cooler.keepInfo()
	local smart = Config.CoolerMode == "Smart"
	local a = { total = 0, stacks = 0, sellKeys = {}, sellFish = 0, shuck = {}, shuckFish = 0,
		prot = { star = 0, locked = 0, special = 0, never = 0, challenge = 0, contract = 0, mutation = 0, index = 0, rarity = 0 } }
	local netMax
	if FS and FS.Nets and FS.Nets[tonumber(d.NetTier) or 0] then netMax = FS.Nets[tonumber(d.NetTier)].MaxRarity end
	for key, stack in pairs(d.Cooler) do
		if type(stack) == "table" then
			local n = tonumber(stack.n) or 0
			local free = fsCall("CoolerFree", stack) or n
			local sp = speciesOf(stack.s)
			local rar = sp and tonumber(sp.Rarity) or 0
			a.total, a.stacks = a.total + n, a.stacks + 1
			local why = free <= 0 and "locked" or Cooler.stackKeep(d, key, stack, info, never, fav)
			if why then
				a.prot[why] = (a.prot[why] or 0) + n
			elseif Config.AutoShuck and rar >= (Config.ShuckMinRarity or 3) then
				local pv = 0
				pcall(function() pv = FS.Pearls.shuckValue(rar, stack.mu, netMax) or 0 end)
				if pv > 0 then a.shuck[#a.shuck + 1] = { key = key, free = free } a.shuckFish = a.shuckFish + free
				else a.prot.rarity = a.prot.rarity + n end
			elseif smart or rar <= (Config.SellMaxRarity or 2) then
				a.sellKeys[#a.sellKeys + 1] = key
				a.sellFish = a.sellFish + free
			else
				a.prot.rarity = a.prot.rarity + n
			end
		end
	end
	return a
end

-- 1) BestSetup: no arguments, no reply -> verified by the showcase income and the cooler signature
function Cooler.bestSetup(force)
	local s, d = Cooler.s, Data.t
	if not d then return false end
	local sig = Cooler.sig(d)
	if not force and s.bestSig == sig then return false end
	local before = Cooler.income(d)
	if not Net.fireQ(2, "BestSetup") then s.note = S("BestSetup remote missing", "thiếu remote BestSetup") return false end
	s.bestRuns = s.bestRuns + 1
	local _, nd = Data.waitFor(function(x) return Cooler.income(x) ~= before or Cooler.sig(x) ~= sig end, 1.5, 0.6)
	nd = nd or Data.t or d
	local after = Cooler.income(nd)
	s.bestSig = Cooler.sig(nd)
	if after > before + 1e-9 then
		s.incomeGain = s.incomeGain + (after - before)
		Log.add("OK", "Cooler", S(string.format("BestSetup: showcase %s -> %s /s", fmtNum(before), fmtNum(after)), string.format("BestSetup: showcase %s -> %s /s", fmtNum(before), fmtNum(after))))
	elseif after < before - 1e-9 then
		Log.add("WARN", "Cooler", S("BestSetup lowered the showcase income (unexpected)", "BestSetup làm giảm thu nhập showcase (bất thường)"))
	else
		Log.add("DEBUG", "Cooler", S("BestSetup changed nothing (already best)", "BestSetup không đổi gì (đã tốt nhất)"))
	end
	return true
end

-- 2) smart fuse: only when the fused fish can beat the weakest pedestal fish (j-th result vs j-th weakest) or is a new Index entry
function Cooler.smartFuse(d)
	if not FS or not d or type(d.Cooler) ~= "table" then return 0 end
	local s = Cooler.s
	local never, fav, info = neverSet(), type(d.CoolerFav) == "table" and d.CoolerFav or {}, Cooler.keepInfo()
	local plans = {}
	for key, stack in pairs(d.Cooler) do
		if type(stack) == "table" and not Cooler.stackKeep(d, key, stack, info, never, fav) then
			local plan = fsCall("CoolerFusePlan", stack)
			if type(plan) == "table" and plan.ok and plan.sig and plan.nextMu then
				local sp = speciesOf(stack.s)
				local fish = { s = stack.s, r = sp and sp.Rarity or 0, mu = plan.nextMu, size = plan.size or 1, v = plan.v or 0 }
				local newIdx = type(d.MutDiscovered) == "table" and not (type(d.MutDiscovered[plan.nextMu]) == "table" and d.MutDiscovered[plan.nextMu][stack.s])
				plans[#plans + 1] = { key = key, sig = plan.sig, inc = fsCall("ShowcaseIncome", d, fish) or 0, newIdx = newIdx, before = tonumber(stack.n) or 0, mu = plan.nextMu }
			end
		end
	end
	table.sort(plans, function(x, y) return x.inc > y.inc end)
	local weak, done = Cooler.weakList(d), 0
	for i, p in ipairs(plans) do
		if done >= (Config.FuseLimit or 6) then break end
		if p.newIdx or (weak[i] ~= nil and p.inc > weak[i]) then
			local ok, res = Net.call(2, "CoolerAction", "fuse", p.key, p.sig)
			if not (ok and okRes(res)) then
				Log.add("WARN", "Cooler", "fuse: " .. errOf(res))
				break -- refused: the next plans would be built on the same stale state
			end
			local good = Data.waitFor(function(x) local st = type(x.Cooler) == "table" and x.Cooler[p.key] return st == nil or (tonumber(st.n) or 0) < p.before end, 2.0, 0.6)
			if good then
				done, s.fused = done + 1, s.fused + 1
				Log.add("OK", "Cooler", S("fused into " .. tostring(p.mu) .. " (" .. fmtNum(p.inc) .. "/s)", "đã fuse thành " .. tostring(p.mu) .. " (" .. fmtNum(p.inc) .. "/s)"))
			else
				Log.add("WARN", "Cooler", S("fuse accepted but the stack did not shrink", "fuse được nhận nhưng stack không giảm"))
				break
			end
		end
	end
	return done
end

-- 3) optional shuck (pearls) for the stacks the analysis marked as shuckable
function Cooler.shuck(a)
	if not Config.AutoShuck or #a.shuck == 0 then return end
	local p0, left, done = tonumber(LP:GetAttribute("Pearls")) or 0, Config.ShuckLimit or 5, 0
	for _, e in ipairs(a.shuck) do
		for _ = 1, math.min(e.free, left) do
			local ok, res = Net.call(2, "CoolerAction", "shuck", e.key, 1)
			if not (ok and okRes(res)) then Log.add("WARN", "Cooler", "shuck: " .. errOf(res)) left = 0 break end
			done, left = done + 1, left - 1
		end
		if left <= 0 then break end
	end
	if done > 0 then
		Data.waitFor(function() return (tonumber(LP:GetAttribute("Pearls")) or 0) > p0 end, 2, 0.8)
		local p1 = tonumber(LP:GetAttribute("Pearls")) or p0
		Cooler.s.shucked = Cooler.s.shucked + done
		Log.add(p1 > p0 and "OK" or "WARN", "Cooler", S(string.format("shuck: %d sent, pearls %+d", done, p1 - p0), string.format("shuck: gửi %d, ngọc trai %+d", done, p1 - p0)))
	end
end

-- 4) sell what is left (releaseMany in chunks of 40), verified by the cooler total
function Cooler.sellRest()
	local s = Cooler.s
	local a = Cooler.analyze()
	s.last = a
	if not a or #a.sellKeys == 0 then s.note = S("nothing to sell", "không có gì để bán") return end
	if Config.CoolerMode ~= "Smart" and a.sellFish < (Config.SellMinCount or 40) then
		s.note = S(string.format("%d sellable fish, waiting for %d", a.sellFish, Config.SellMinCount or 40), string.format("%d cá có thể bán, chờ đủ %d", a.sellFish, Config.SellMinCount or 40))
		return
	end
	-- what the sold stacks held before: the check must survive new catches landing in the cooler meanwhile
	local snap, d = {}, Data.t
	for _, key in ipairs(a.sellKeys) do
		local st = d and d.Cooler and d.Cooler[key]
		if st then snap[key] = tonumber(st.n) or 0 end
	end
	local function removed(x)
		local n = 0
		for key, was in pairs(snap) do
			local st = x.Cooler and x.Cooler[key]
			n = n + math.max(0, was - (st and tonumber(st.n) or 0))
		end
		return n
	end
	for i = 1, #a.sellKeys, 40 do
		local chunk = table.move(a.sellKeys, i, math.min(i + 39, #a.sellKeys), 1, {})
		local ok, res = Net.call(2, "CoolerAction", "releaseMany", chunk, nil)
		if not (ok and okRes(res)) then
			s.note = "releaseMany: " .. errOf(res)
			Log.add("WARN", "Cooler", s.note)
			return
		end
	end
	local good, nd = Data.waitFor(function(x) return removed(x) > 0 end, 2.5, 0.8)
	local gone = removed(nd or Data.t or {})
	if good and gone > 0 then
		s.sold, s.sweeps = s.sold + gone, (s.sweeps or 0) + 1
		s.note = S(string.format("sold %d fish", gone), string.format("đã bán %d cá", gone))
		Log.add(gone >= 15 and "OK" or "DEBUG", "Cooler", s.note)
	else
		s.note = S("sell reply was ok but the stacks did not change", "server trả ok nhưng các stack không đổi")
		Log.add("WARN", "Cooler", s.note)
	end
end

function Cooler.cycle()
	local s = Cooler.s
	if s.busy then return end
	s.busy = true
	local ok, err = pcall(function()
		local d = Data.t
		if not d or type(d.Cooler) ~= "table" then return end
		local a = Cooler.analyze()
		s.last, s.lastRun, s.cycles = a, now(), s.cycles + 1
		if not a or a.total == 0 then s.note = S("cooler is empty", "tủ lạnh trống") s.bestSig = Cooler.sig(d) return end
		if Config.CoolerMode == "Analyze" or not canAct() or not tutorialDone() then
			s.note = S("analysis only, nothing was sold", "chỉ phân tích, không bán gì")
			return
		end
		-- the keep rules need the challenge and contract data: never sell before it is known (90 s at most)
		if Config.CoolerMode == "Smart" and (Rewards.s.contracts == nil or Rewards.s.challenge == nil) and now() - (Core.masterAt or 0) < 90 then
			s.note = S("waiting for quest and challenge data before selling", "chờ dữ liệu quest và challenge trước khi bán")
			s.lastRun = 0
			return
		end
		if Config.CoolerMode == "Smart" then
			Cooler.bestSetup(false)
			if Config.AutoFuse and Cooler.smartFuse(Data.t) > 0 then Cooler.bestSetup(true) end
		end
		Cooler.shuck(Cooler.analyze() or a)
		Cooler.sellRest()
		s.bestSig = Cooler.sig(Data.t) -- the next cycle with the same cooler does nothing
	end)
	s.busy = false
	if not ok then error(err, 0) end
end

Data.onChange(function(cch) if cch then wakeMod("Cooler") end end)
function Cooler.tick(m)
	if not canRead() then m.status = S("off", "tắt") return end
	local s = Cooler.s
	local period = Config.CoolerMode == "Smart" and 20 or (Config.SellInterval or 60)
	local changed = s.revSeen ~= Data.coolerRev and Config.CoolerMode == "Smart"
	if not (changed or s.lastRun == 0 or now() - s.lastRun >= period) then m.status = s.note return end
	local gap = 3 - (now() - s.lastRun)
	if gap > 0 and s.lastRun > 0 then task.delay(gap + 0.05, function() if Core.alive then m.wake() end end) m.status = s.note return end
	if s.lastRun == 0 and s.waitedAt and now() - s.waitedAt < 4 then return end
	s.revSeen = Data.coolerRev
	Data.refresh(false)
	Cooler.cycle()
	if s.lastRun == 0 then s.waitedAt = now() task.delay(4, function() if Core.alive then m.wake() end end) end -- cycle was postponed
	m.status = s.note
end

function Cooler.report()
	local a, s = Cooler.s.last, Cooler.s
	if not a then return S("No cooler data yet. Turn Automation on and wait for the first scan.", "Chưa có dữ liệu tủ lạnh. Bật Automation và chờ lần quét đầu.") end
	local p = a.prot
	return string.format("%s: %d %s / %d stacks\n%s: %d %s (%d stacks)%s\n%s: star %d · locked %d · special %d · never %d · %s %d · %s %d · %s %d · index %d · %s %d\n%s %s/s · BestSetup %d · fuse %d · %s %s\n%s",
		S("Cooler", "Tủ lạnh"), a.total, S("fish", "cá"), a.stacks,
		S("Would sell", "Sẽ bán"), a.sellFish, S("fish", "cá"), #a.sellKeys, Config.AutoShuck and string.format("  · shuck %d", a.shuckFish) or "",
		S("Kept", "Giữ lại"), p.star, p.locked, p.special, p.never, S("challenge", "challenge"), p.challenge, S("contract", "contract"), p.contract, S("mutation", "đột biến"), p.mutation, p.index, S("rarity", "độ hiếm"), p.rarity,
		S("Showcase gain", "Showcase tăng"), fmtNum(s.incomeGain), s.bestRuns, s.fused, S("sold", "đã bán"), fmtNum(s.sold), s.note)
end

------------------------------------------------------------------------------
-- UPGRADES v2: ranked by value per cost (preset weights x gain of one level / cost), bought in a
-- row until money or budget runs out, each purchase verified by fresh data. REBIRTH planner kept.
-- Upgrades flagged Hidden in FishingShared (Slots, Income, Spotlight, Momentum, Storage, Lure, SunLure)
-- are not listed by the game's UpgradeMenu (UpgradeTabs = Nets / Fishing / Market), so they are never bought.
------------------------------------------------------------------------------
Upgrades.s = { bought = 0, spent = 0, status = "-", plan = {}, fail = {}, rbTry = 0, rbAt = 0, rebirths = 0, rbNote = "-", last = 0 }

local function failed(key) local f = Upgrades.s.fail[key] return f and now() < f end
local function markFail(key) Upgrades.s.fail[key] = now() + 90 end

function Upgrades.candidates(d)
	local out = {}
	if not FS then return out end
	local w = presetW()
	if Config.AutoNet then
		local nid = (tonumber(d.NetTier) or 0) + 1
		local nt = FS.Nets and FS.Nets[nid]
		if nt and fsCall("NetRebirthOk", d, nid) ~= false and tonumber(nt.Cost) then
			out[#out + 1] = { kind = "Net", id = nid, cost = nt.Cost, name = tostring(nt.Name or ("Net " .. nid)), lv = nid - 1, eff = math.huge }
		end
	end
	if Config.AutoUpgrade and FS.Upgrades then
		for _, u in ipairs(FS.Upgrades) do
			local lv = tonumber(d.Upgrades and d.Upgrades[u.Id]) or 0
			if not u.Hidden and (tonumber(u.Max) or 0) > lv and (Config.UpgradeIds == nil or Config.UpgradeIds[u.Id]) and fsCall("UpgradeLevelOk", d, u, lv + 1) ~= false then
				local c = fsCall("UpgradeCost", u.Id, lv)
				if c and c > 0 and c < math.huge then out[#out + 1] = { kind = "Upgrade", id = u.Id, cost = c, name = tostring(u.Name or u.Id), lv = lv, eff = upgradeWorth(u.Id) / c } end
			end
		end
	end
	if Config.AutoHelper and FS.Helper and FS.Helper.Upgrades then
		for _, u in ipairs(FS.Helper.Upgrades) do
			local lv = tonumber(d.Helper and d.Helper[u.Id]) or 0
			if (tonumber(u.Max) or 0) > lv and fsCall("HelperLevelOk", d, u, lv + 1) ~= false then
				local c = fsCall("HelperCost", u.Id, lv)
				if c and c > 0 and c < math.huge then out[#out + 1] = { kind = "Helper", id = u.Id, cost = c, name = "Fisherman: " .. tostring(u.Name or u.Id), lv = lv, eff = (w.helper or 0.5) * 0.08 / c } end
			end
		end
	end
	if Config.AutoSpear and FS.Spear and FS.Spear.Upgrades then
		for _, u in ipairs(FS.Spear.Upgrades) do
			local lv = tonumber(d.Spear and d.Spear[u.Id]) or 0
			if (tonumber(u.Max) or 0) > lv then
				local c = fsCall("SpearCost", u.Id, lv)
				if c and c > 0 and c < math.huge then out[#out + 1] = { kind = "Spear", id = u.Id, cost = c, name = "Spear: " .. tostring(u.Name or u.Id), lv = lv, eff = (w.spear or 0.5) * 0.08 / c } end
			end
		end
	end
	table.sort(out, function(x, y) return x.eff > y.eff end)
	return out
end

local function levelOf(d, c)
	if c.kind == "Net" then return tonumber(d.NetTier) or 0 end
	local t = c.kind == "Upgrade" and d.Upgrades or c.kind == "Helper" and d.Helper or d.Spear
	return tonumber(type(t) == "table" and t[c.id]) or 0
end

function Upgrades.buy(c, d)
	local key = c.kind .. tostring(c.id)
	local before = levelOf(d, c)
	local reply
	if c.kind == "Net" or c.kind == "Upgrade" then
		if not Net.fireQ(3, "BuyItem", c.kind, c.id) then markFail(key) return false end
	else
		local ok, res = Net.call(3, c.kind == "Helper" and "HelperAction" or "SpearAction", "buy", c.id)
		if not (ok and okRes(res)) then markFail(key) Log.add("WARN", "Upgrade", c.name .. ": " .. errOf(res)) return false end
		reply = res
	end
	local good = Data.waitFor(function(x) return levelOf(x, c) > before end, 2.5, 0.7)
	if not good and reply then
		local t = c.kind == "Helper" and reply.helper or reply.spear
		good = type(t) == "table" and (tonumber(t[c.id]) or 0) > before
	end
	if good then
		Upgrades.s.bought, Upgrades.s.spent = Upgrades.s.bought + 1, Upgrades.s.spent + c.cost
		Log.add("OK", "Upgrade", string.format("%s -> %d (-%s)", c.name, before + 1, fmtNum(c.cost)))
		return true
	end
	markFail(key)
	Log.add("WARN", "Upgrade", S(c.name .. ": request sent but the level did not change", c.name .. ": đã gửi nhưng cấp độ không đổi"))
	return false
end

function Upgrades.rebirthInfo(d)
	if not FS or type(FS.CanRebirth) ~= "function" then return nil end
	local ok, can, need = pcall(FS.CanRebirth, d)
	if not ok then return nil end
	return { ok = can == true, need = type(need) == "table" and need or {} }
end

-- keep the money when only the cash requirement of the next rebirth is missing (rebirth resets money, upgrades are kept)
function Upgrades.saving(d)
	if not Config.AutoRebirth then return false end
	local info = Upgrades.rebirthInfo(d)
	if not info or info.ok then return false end
	local need = tonumber(info.need.Cash)
	local caughtOk = (tonumber(d.TotalCaught) or 0) >= (tonumber(info.need.Caught) or 0)
	return need ~= nil and caughtOk and (tonumber(d.Cash) or 0) >= need * 0.7
end

function Upgrades.tryRebirth(d)
	if not Config.AutoRebirth then return false end
	local info = Upgrades.rebirthInfo(d)
	local rb = rebirths()
	if not info or not info.ok then Upgrades.s.rbNote = S("not ready", "chưa đủ điều kiện") return false end
	if rb >= ((FS and tonumber(FS.MaxRebirth)) or 60) then Upgrades.s.rbNote = S("max rebirth", "đã tối đa") return false end
	if Core.plan.owner == "turret" or Core.plan.owner == "kraken" or World.s.meg.active or World.s.bloop.active or World.s.boss.active then
		Upgrades.s.rbNote = S("ready, waiting: an event is running", "sẵn sàng, chờ: đang có event") return false
	end
	if Rewards.hasClaimable() or Rewards.nearComplete() then
		Upgrades.s.rbNote = S("ready, waiting: a quest is claimable or nearly done", "sẵn sàng, chờ: quest sắp xong / chưa nhận") return false
	end
	if now() < Upgrades.s.rbAt then return false end
	-- money resets to 0: buy the next net first when cash covers both (the game's own tip)
	local nid = (tonumber(d.NetTier) or 0) + 1
	local nt = FS.Nets and FS.Nets[nid]
	if nt and Config.AutoNet and fsCall("NetRebirthOk", d, nid) ~= false and (tonumber(d.Cash) or 0) - (tonumber(nt.Cost) or math.huge) >= (tonumber(info.need.Cash) or 0) then
		if Upgrades.buy({ kind = "Net", id = nid, cost = nt.Cost, name = tostring(nt.Name or "Net"), lv = nid - 1 }, d) then return true end
	end
	Upgrades.s.rbTry, Upgrades.s.rbAt = Upgrades.s.rbTry + 1, now() + 90
	Net.fireQ(2, "RebirthRequest")
	local good = Data.waitFor(function() return rebirths() > rb end, 10, 1.5)
	if good then
		Upgrades.s.rebirths = Upgrades.s.rebirths + 1
		Upgrades.s.rbNote = S("rebirth done", "rebirth xong")
		Log.add("OK", "Rebirth", S("rebirth confirmed: " .. rb .. " -> " .. rebirths(), "rebirth đã xác nhận: " .. rb .. " -> " .. rebirths()))
		-- a rebirth gives skill points and resets money: restart every spender right away
		Rewards.claimNow()
		for _, name in ipairs({ "Skills", "Gear", "Pets", "Potions", "Boat", "AscPerks", "Tackle", "Upgrades" }) do wakeMod(name) end
		return true
	end
	Upgrades.s.rbNote = S("rebirth sent but the counter did not move", "đã gửi rebirth nhưng bộ đếm không đổi")
	Log.add("WARN", "Rebirth", Upgrades.s.rbNote)
	return false
end

Data.onChange(function() wakeMod("Upgrades") end)
function Upgrades.tick(m)
	if not canRead() then m.status = S("off", "tắt") return end
	local s = Upgrades.s
	local d = Data.refresh(false)
	if not d then m.status = S("no data", "chưa có dữ liệu") return end
	if now() - s.last < 1.5 then return end
	s.last = now()
	s.plan = Upgrades.candidates(d)
	if not canAct() or not tutorialDone() then m.status = S("plan only", "chỉ lập kế hoạch") return end
	local bought, tries = 0, 0
	while canAct() and bought < 25 and tries < 40 do
		tries = tries + 1
		d = Data.t
		if not d then break end
		if Upgrades.tryRebirth(d) then return end
		if Upgrades.saving(d) then m.status = S("saving for the next rebirth", "đang để dành cho rebirth") break end
		local cash, pick = tonumber(d.Cash) or 0, nil
		local list = Upgrades.candidates(d)
		s.plan = list
		for _, c in ipairs(list) do
			if c.cost <= cash - (Config.UpgradeReserve or 0) and c.cost <= cash * (Config.UpgradeBudget or 0.6) and not failed(c.kind .. tostring(c.id)) then pick = c break end
		end
		if not pick then break end
		if Upgrades.buy(pick, d) then bought = bought + 1 m.status = pick.name end
	end
	if bought == 0 and m.status ~= S("saving for the next rebirth", "đang để dành cho rebirth") then
		local l = s.plan
		m.status = #l > 0 and S("saving for " .. l[1].name, "đang để dành cho " .. l[1].name) or S("nothing to buy", "không có gì để mua")
	end
end

function Upgrades.planText()
	local d = Data.t
	if not d then return S("No data yet.", "Chưa có dữ liệu.") end
	local lines = { string.format("%s: $%s  | Rebirth %d  | %s: %s", S("Cash", "Tiền"), fmtNum(d.Cash), rebirths(), S("Preset", "Preset"), tostring(Config.Preset)) }
	local info = Upgrades.rebirthInfo(d)
	if info then
		lines[#lines + 1] = string.format("Rebirth: %s  ($%s / $%s, %s / %s)  %s", info.ok and S("READY", "SẴN SÀNG") or S("not ready", "chưa đủ"),
			fmtNum(d.Cash), fmtNum(info.need.Cash), fmtNum(d.TotalCaught), fmtNum(info.need.Caught), Upgrades.s.rbNote)
		lines[#lines + 1] = S("Rebirth resets money only; fish, cooler, nets, upgrades and journal are kept.", "Rebirth chỉ reset tiền; giữ cá, tủ lạnh, lưới, nâng cấp và journal.")
	end
	local list = Upgrades.s.plan or {}
	for i = 1, math.min(5, #list) do
		lines[#lines + 1] = string.format("%d) %s  Lv%d  $%s", i, list[i].name, list[i].lv or 0, fmtNum(list[i].cost))
	end
	if #list == 0 then lines[#lines + 1] = S("No purchase candidate with the current toggles.", "Không có mục nào để mua với các công tắc hiện tại.") end
	lines[#lines + 1] = string.format("%s %d · %s $%s", S("Bought", "Đã mua"), Upgrades.s.bought, S("spent", "đã chi"), fmtNum(Upgrades.s.spent))
	return table.concat(lines, "\n")
end

function Upgrades.passiveText()
	local d = Data.t
	if not d or not FS then return S("No data yet.", "Chưa có dữ liệu.") end
	local function levels(list, map)
		local parts = {}
		for _, u in ipairs(list or {}) do parts[#parts + 1] = string.format("%s %d/%s", tostring(u.Id), tonumber(type(map) == "table" and map[u.Id]) or 0, tostring(u.Max)) end
		return table.concat(parts, " · ")
	end
	return string.format("%s: %s\n%s: %s\n%s", S("Fisherman", "Fisherman"), levels(FS.Helper and FS.Helper.Upgrades, d.Helper),
		S("Spear Gun", "Spear Gun"), levels(FS.Spear and FS.Spear.Upgrades, d.Spear),
		S("Fisherman, Spear and Boat catch by themselves on the server; this script buys their upgrades.", "Fisherman, Spear và Boat tự bắt cá phía server; script mua nâng cấp cho chúng."))
end

------------------------------------------------------------------------------
-- SKILL TREE  (Remotes.SkillTree RF: "state" -> {skills,earned,free,resetIn}, "buy" id -> {ok,err,state}, "reset")
-- Uses the game's own module (ReplicatedStorage.SkillTree: level / free / unlocked / canBuy) with the bundle
-- {Skills = state.skills, Rebirths = state.earned / PerRebirth}, exactly as SkillTreeMenu does.
-- Planning: every node is a TARGET; its bundle = the prerequisites the chain really needs (each node needs the
-- previous one learned, a capstone needs every earlier node of the branch maxed) + the target maxed. The bundle
-- with the best preset value per point is pursued and its first missing node is bought next, so points are
-- poured into the capstone chain first and into the 10-point abilities last. Legacy nodes win only when their
-- bundle is better than everything else.
------------------------------------------------------------------------------
local Skills, Gear, Pets, Potions, Tackle, Boat, AscPerks = {}, {}, {}, {}, {}, {}, {}
local ST
do
	local ok, m = pcall(function() return require(RS:WaitForChild("SkillTree", 20)) end)
	if ok and type(m) == "table" and m.NodeById and m.ByBranch then ST = m end
end

Skills.s = { state = nil, lastPull = 0, rebirthsSeen = -1, bought = 0, refused = {}, note = "-", resets = 0, resetAskAt = 0, nextNode = nil }

local function skBundle(st, skills)
	return { Skills = skills or (st and st.skills) or {}, Rebirths = (tonumber(st and st.earned) or 0) / ((ST and ST.PerRebirth) or 3) }
end
local nodeValCache = { preset = nil, v = {} }
local function nodeVal(n) -- value of ONE level of the node under the current preset
	if nodeValCache.preset ~= Config.Preset then nodeValCache.preset, nodeValCache.v = Config.Preset, {} end
	local v = nodeValCache.v[n.Id]
	if v == nil then
		v = fxValue(n.Fx)
		if v <= 0 and n.Ability then v = 0.3 end -- an ability with no passive value is still bought, but last
		nodeValCache.v[n.Id] = v
	end
	return v
end
local function chainRequired(list, idx) -- node index -> level the chain demands before list[idx] is bought
	local req, lastCap = {}, 0
	for i = 1, idx do if list[i].Capstone then lastCap = i end end
	for i = 1, idx - 1 do req[i] = (i <= lastCap) and list[i].Max or 1 end
	req[idx] = list[idx].Max
	return req
end

-- the next node to buy (or nil). excl = ids the server refused recently.
function Skills.nextBuy(bundle, excl)
	if not ST then return nil end
	local best, bestRatio, bestCost = nil, -1, math.huge
	for _, list in pairs(ST.ByBranch) do
		for idx, node in ipairs(list or {}) do
			if ST.level(bundle, node.Id) < node.Max then
				local req, cost, value, first, blocked = chainRequired(list, idx), 0, 0, nil, false
				for i = 1, idx do
					local n = list[i]
					local have, want = ST.level(bundle, n.Id), req[i] or 0
					if want > have then
						if excl and excl[n.Id] then blocked = true break end
						cost, value = cost + (want - have) * n.Cost, value + (want - have) * nodeVal(n)
						first = first or n
					end
				end
				if first and not blocked and cost > 0 then
					local ratio = value / cost
					if ratio > bestRatio or (ratio == bestRatio and cost < bestCost) then best, bestRatio, bestCost = first, ratio, cost end
				end
			end
		end
	end
	return best
end

function Skills.buildValue(skills)
	local v = 0
	for id, lv in pairs(skills or {}) do
		local n = ST and ST.NodeById[id]
		if n then v = v + (tonumber(lv) or 0) * nodeVal(n) end
	end
	return v
end
-- what the planner would build from scratch with the same number of points
function Skills.simulate(earned)
	local sk, guard = {}, 0
	local bundle = { Skills = sk, Rebirths = earned / ((ST and ST.PerRebirth) or 3) }
	while guard < 200 do
		guard = guard + 1
		local n = Skills.nextBuy(bundle, nil)
		if not n or not select(1, ST.canBuy(bundle, n.Id)) then break end
		sk[n.Id] = (sk[n.Id] or 0) + 1
	end
	return Skills.buildValue(sk), sk
end

function Skills.pull()
	local ok, res = Net.call(3, "SkillTree", "state")
	local st = ok and unwrap(res) or nil
	if st and type(st.skills) == "table" then Skills.s.state, Skills.s.lastPull = st, now() end
	return Skills.s.state
end

-- buy points until none are left (or the best chain needs more points than we have)
function Skills.spend()
	local s = Skills.s
	local st, guard = s.state, 0
	while st and guard < 40 and canAct() do
		guard = guard + 1
		local bundle = skBundle(st)
		if ST.free(bundle) <= 0 then break end
		local excl = {}
		for id, untilT in pairs(s.refused) do if now() < untilT then excl[id] = true end end
		local node = Skills.nextBuy(bundle, excl)
		s.nextNode = node
		if not node or not select(1, ST.canBuy(bundle, node.Id)) then break end
		local before = tonumber(st.skills[node.Id]) or 0
		local ok, res = Net.call(3, "SkillTree", "buy", node.Id)
		local ns = ok and type(res) == "table" and res.ok ~= false and not res.err and type(res.state) == "table" and res.state or nil
		if ns and type(ns.skills) == "table" and (tonumber(ns.skills[node.Id]) or 0) > before then
			s.state, st, s.bought = ns, ns, s.bought + 1
			Log.add("OK", "Skills", string.format("%s -> %d", tostring(node.Name or node.Id), (tonumber(ns.skills[node.Id]) or 0)))
		else
			local why = ok and type(res) == "table" and tostring(res.err or res.msg or "no change") or tostring(res)
			s.refused[node.Id] = now() + 600 -- may be a server side requirement (Req); try something else
			Log.add("WARN", "Skills", tostring(node.Id) .. ": " .. why)
			Skills.pull()
			st = s.state
		end
	end
end

-- opt-in respec: only when the cooldown is over, the optimal build is clearly better, and the player confirms
function Skills.maybeReset()
	local s, st = Skills.s, Skills.s.state
	if not Config.AutoSkillReset or not st or not UI.ask then return end
	if (tonumber(st.resetIn) or 1) > 0 or now() < s.resetAskAt then return end
	local earned = tonumber(st.earned) or 0
	local cur = Skills.buildValue(st.skills)
	local opt = Skills.simulate(earned)
	if opt < cur * (1 + (Config.SkillResetGain or 25) / 100) then return end
	s.resetAskAt = now() + 1800
	local yes = UI.ask(S("Reset the skill tree?", "Reset cây kỹ năng?"),
		S(string.format("A fresh %s build would be worth %.0f%% more than the current one. Reset (1 hour cooldown) and rebuy everything?", tostring(Config.Preset), (opt / math.max(cur, 1e-6) - 1) * 100),
			string.format("Build %s mới sẽ tốt hơn build hiện tại %.0f%%. Reset (hồi 1 giờ) và mua lại toàn bộ?", tostring(Config.Preset), (opt / math.max(cur, 1e-6) - 1) * 100)))
	if not yes or not canAct() then return end
	local ok, res = Net.call(3, "SkillTree", "reset")
	local ns = ok and type(res) == "table" and res.ok ~= false and not res.err and unwrap(res) or nil
	if ns and type(ns.skills) == "table" and Skills.buildValue(ns.skills) < cur then
		s.state, s.resets, s.refused = ns, s.resets + 1, {}
		Log.add("OK", "Skills", S("skill tree reset, rebuying", "đã reset cây kỹ năng, đang mua lại"))
		Skills.spend()
	else
		Log.add("WARN", "Skills", S("reset was not confirmed by the server", "server không xác nhận reset"))
	end
end

function Skills.tick(m)
	if not ST then m.status = S("SkillTree module missing", "thiếu module SkillTree") return end
	if not canRead() then m.status = S("off", "tắt") return end
	local s = Skills.s
	if rebirths() < 1 then m.status = S("no points yet (rebirth first)", "chưa có điểm (cần rebirth)") return end
	if not s.state or now() - s.lastPull > 30 or s.rebirthsSeen ~= rebirths() then
		Skills.pull()
		s.rebirthsSeen = rebirths()
	end
	local st = s.state
	if not st then m.status = S("no data", "chưa có dữ liệu") return end
	local bundle = skBundle(st)
	s.nextNode = Skills.nextBuy(bundle, nil)
	if not (Config.AutoSkills and canAct() and tutorialDone()) then m.status = S("plan only", "chỉ lập kế hoạch") return end
	Skills.spend()
	Skills.maybeReset()
	bundle = skBundle(s.state)
	m.status = string.format("%s %d", S("points left", "điểm còn"), ST.free(bundle))
end

function Skills.text()
	if not ST then return S("The SkillTree module could not be loaded.", "Không nạp được module SkillTree.") end
	local s = Skills.s
	local st = s.state
	if not st then return S("No skill data yet (needs Rebirth >= 1 and Automation on).", "Chưa có dữ liệu skill (cần Rebirth >= 1 và bật Automation).") end
	local bundle = skBundle(st)
	local earned, free = ST.earned(bundle), ST.free(bundle)
	local lines = { string.format("%s: %s  |  %s: %d / %d  (%s %d)", S("Build", "Build"), tostring(Config.Preset), S("points used", "điểm đã dùng"), earned - free, earned, S("left", "còn"), free) }
	local names = {}
	for id in pairs(ST.ByBranch) do names[#names + 1] = id end
	table.sort(names)
	for _, id in ipairs(names) do
		lines[#lines + 1] = string.format("  %s: %d %s", tostring(id), ST.spentIn(bundle, id), S("pts", "điểm"))
	end
	local n = s.nextNode
	if n then
		local lv = ST.level(bundle, n.Id)
		lines[#lines + 1] = string.format("%s: %s  (Lv%d/%d, %d %s)%s", S("Next", "Kế tiếp"), tostring(n.Name or n.Id), lv, n.Max, n.Cost, S("pts", "điểm"), (n.Capstone and "  [capstone]") or (n.Ability and "  [ability]") or (n.Legacy and "  [legacy]") or "")
	else
		lines[#lines + 1] = S("Next: nothing to buy", "Kế tiếp: không còn gì để mua")
	end
	local ri = tonumber(st.resetIn) or 0
	lines[#lines + 1] = string.format("%s: %s  ·  %s %d  ·  %s %d", S("Reset", "Reset"), ri > 0 and fmtDur(ri) or S("ready", "sẵn sàng"), S("bought", "đã mua"), s.bought, S("resets", "lần reset"), s.resets)
	return table.concat(lines, "\n")
end

------------------------------------------------------------------------------
-- more automatic modules. Each one: read state -> rank candidates by value -> act -> verify with fresh data.
------------------------------------------------------------------------------
for k, v in pairs({ AutoSkills = false, AutoSkillReset = false, SkillResetGain = 25, AutoFuse = true, FuseLimit = 6, AutoGear = false, AutoGearSalvage = false,
	AutoPets = false, AutoPotions = false, PotionBudget = 0.2, AutoTackle = false, AutoBait = false, BaitStock = 30, AutoBoat = false, AutoAscPerks = false }) do
	if Config[k] == nil then Config[k] = v end
end
local function shallow(t) local o = {} for k, v in pairs(t or {}) do o[k] = v end return o end
local function modOff(m) m.status = S("off", "tắt") end

-- GEAR (Remotes.Gear RF, unlocks at Rebirth 9) -------------------------------------------------------
local GD
do
	local ok, m = pcall(function() return require(RS:WaitForChild("GearData", 20)) end)
	if ok and type(m) == "table" then GD = m end
end
Gear.s = { state = nil, lastPull = 0, crafted = 0, equipped = 0, upgraded = 0, salvaged = 0, note = "-", rebirthsSeen = -1 }
local function gearSlots()
	local out = {}
	for k, v in pairs(GD and GD.Slots or {}) do out[#out + 1] = type(v) == "table" and (v.Id or k) or v end
	table.sort(out, function(a, b) return tostring(a) < tostring(b) end)
	return out
end
local function pieceScore(it) return GD.PieceBonus(it.t, it.l or 1) or 0 end
function Gear.pull()
	local ok, res = Net.call(3, "Gear", "state")
	local st = ok and unwrap(res) or nil
	if st and (st.Inv or st.Eq) then Gear.s.state, Gear.s.lastPull = st, now() end
	return Gear.s.state
end
local function gearAct(...)
	local ok, res = Net.call(3, "Gear", ...)
	local good = ok and type(res) == "table" and res.ok ~= false and not res.err
	if good and type(res.state) == "table" then Gear.s.state = res.state end
	return good, res
end
function Gear.equipBest()
	local s, changed = Gear.s, 0
	for _, slot in ipairs(gearSlots()) do
		local st = s.state
		local best, bs = nil, -1
		for _, it in ipairs(st.Inv or {}) do
			if it.s == slot then local sc = pieceScore(it) if sc > bs then best, bs = it, sc end end
		end
		if best and best.u ~= (st.Eq and st.Eq[slot]) then
			local ok, res = gearAct("equip", best.u)
			if ok and s.state.Eq and s.state.Eq[slot] == best.u then
				changed, s.equipped = changed + 1, s.equipped + 1
				Log.add("OK", "Gear", S("equipped the best " .. tostring(slot), "đã mặc đồ tốt nhất cho " .. tostring(slot)))
			else
				Log.add("WARN", "Gear", "equip " .. tostring(slot) .. ": " .. errOf(res))
			end
		end
	end
	return changed
end
function Gear.craft()
	local s, st = Gear.s, Gear.s.state
	local mat, rb = st.Mat or {}, rebirths()
	local maxT = GD.MaxTierFor(rb)
	if not maxT or maxT < 1 or #(st.Inv or {}) >= (GD.InvMax or 60) then return 0 end
	local owned = {}
	for _, it in ipairs(st.Inv or {}) do owned[it.s] = math.max(owned[it.s] or 0, pieceScore(it)) end
	local pick, pickGain
	for _, slot in ipairs(gearSlots()) do
		for t = maxT, 1, -1 do
			local tier = GD.Tiers[t]
			if tier and (tier.Rebirth or 0) <= rb and (tonumber(mat.Scrap) or 0) >= (tier.Scrap or math.huge) and (tonumber(mat.Doub) or 0) >= (tier.Doub or math.huge) then
				local gain = (GD.PieceBonus(t, 1) or 0) - (owned[slot] or 0)
				if gain > 0 and (not pickGain or gain > pickGain) then pick, pickGain = { slot = slot, tier = t }, gain end
				break -- the highest tier this slot can afford
			end
		end
	end
	if not pick then return 0 end
	local n0 = #(st.Inv or {})
	local ok, res = gearAct("craft", pick.slot, pick.tier)
	if ok and (res.item ~= nil or #(s.state.Inv or {}) > n0) then
		s.crafted = s.crafted + 1
		Log.add("OK", "Gear", S("crafted " .. tostring(pick.slot) .. " tier " .. pick.tier, "đã chế " .. tostring(pick.slot) .. " tier " .. pick.tier))
		return 1
	end
	Log.add("WARN", "Gear", "craft: " .. errOf(res))
	return 0
end
function Gear.upgrade()
	local s, st = Gear.s, Gear.s.state
	local mat, best, bestRatio = st.Mat or {}, nil, 0
	for _, uid in pairs(st.Eq or {}) do
		for _, it in ipairs(st.Inv or {}) do
			if it.u == uid and (it.l or 1) < (GD.MaxLevel or 10) then
				local stone, doub = GD.UpgradeCost(it.t, (it.l or 1) + 1)
				if stone and (tonumber(mat.Stone) or 0) >= stone and (tonumber(mat.Doub) or 0) >= (doub or 0) then
					local ratio = ((GD.PieceBonus(it.t, (it.l or 1) + 1) or 0) - pieceScore(it)) / math.max(1, stone + (doub or 0))
					if ratio > bestRatio then best, bestRatio = it, ratio end
				end
			end
		end
	end
	if not best then return 0 end
	local lv0 = best.l or 1
	local ok, res = gearAct("upgrade", best.u)
	local now_ = nil
	for _, it in ipairs(s.state.Inv or {}) do if it.u == best.u then now_ = it end end
	if ok and now_ and (now_.l or 1) > lv0 then
		s.upgraded = s.upgraded + 1
		Log.add("OK", "Gear", S("upgraded a piece to Lv" .. (now_.l or 1), "đã nâng một món lên Lv" .. (now_.l or 1)))
		return 1
	end
	Log.add("WARN", "Gear", "upgrade: " .. errOf(res))
	return 0
end
-- irreversible, therefore opt-in: only pieces strictly weaker than the best piece of their slot, only near the inventory cap
function Gear.salvage()
	local s, st = Gear.s, Gear.s.state
	if #(st.Inv or {}) < (GD.InvMax or 60) - 3 then return 0 end
	local equipped = {}
	for _, uid in pairs(st.Eq or {}) do equipped[uid] = true end
	local top = {}
	for _, it in ipairs(st.Inv or {}) do top[it.s] = math.max(top[it.s] or 0, pieceScore(it)) end
	local weak = {}
	for _, it in ipairs(st.Inv or {}) do
		if not equipped[it.u] and pieceScore(it) < (top[it.s] or 0) then weak[#weak + 1] = it end
	end
	table.sort(weak, function(a, b) return pieceScore(a) < pieceScore(b) end)
	local n = 0
	for i = 1, math.min(5, #weak) do
		local before = #(s.state.Inv or {})
		local ok = gearAct("salvage", weak[i].u)
		if ok and #(s.state.Inv or {}) < before then n, s.salvaged = n + 1, s.salvaged + 1 else break end
	end
	if n > 0 then Log.add("OK", "Gear", S("salvaged " .. n .. " weak piece(s)", "đã tháo " .. n .. " món yếu")) end
	return n
end
function Gear.tick(m)
	if not GD then m.status = S("GearData missing", "thiếu GearData") return end
	if not canRead() then modOff(m) return end
	local s = Gear.s
	if rebirths() < (GD.UnlockRebirth or 9) then m.status = S("unlocks at Rebirth 9", "mở ở Rebirth 9") return end
	if not s.state or now() - s.lastPull > 45 or s.rebirthsSeen ~= rebirths() then Gear.pull() s.rebirthsSeen = rebirths() end
	if not s.state then m.status = S("no data", "chưa có dữ liệu") return end
	if not (Config.AutoGear and canAct() and tutorialDone()) then m.status = S("plan only", "chỉ lập kế hoạch") return end
	local acted = Gear.equipBest()
	for _ = 1, 3 do local c = Gear.craft() acted = acted + c if c == 0 then break end end
	if acted > 0 then Gear.equipBest() end
	for _ = 1, 5 do local u = Gear.upgrade() acted = acted + u if u == 0 then break end end
	if Config.AutoGearSalvage then acted = acted + Gear.salvage() end
	local mat = s.state.Mat or {}
	m.status = string.format("scrap %s · doub %s · stone %s", fmtNum(mat.Scrap), fmtNum(mat.Doub), fmtNum(mat.Stone))
end
function Gear.text()
	local s = Gear.s
	if not GD then return S("GearData could not be loaded.", "Không nạp được GearData.") end
	if rebirths() < (GD.UnlockRebirth or 9) then return S("Gear unlocks at Rebirth 9.", "Gear mở ở Rebirth 9.") end
	local st = s.state
	if not st then return S("No gear data yet.", "Chưa có dữ liệu gear.") end
	local mat, eq = st.Mat or {}, count(st.Eq)
	return string.format("%s %d/%d · %s %d/6\nScrap %s · Doub %s · Stone %s\n%s %d · %s %d · %s %d · %s %d",
		S("Pieces", "Món đồ"), #(st.Inv or {}), GD.InvMax or 60, S("equipped", "đang mặc"), eq, fmtNum(mat.Scrap), fmtNum(mat.Doub), fmtNum(mat.Stone),
		S("crafted", "đã chế"), s.crafted, S("equips", "lần mặc"), s.equipped, S("upgrades", "nâng cấp"), s.upgraded, S("salvaged", "đã tháo"), s.salvaged)
end

-- PETS (Remotes.Pets RF; data d.Pets / d.PetLv / d.PetEquip..4) -------------------------------------------
Pets.s = { equips = 0, levels = 0, note = "-", fail = {} }
function Pets.ranking(d)
	local list = {}
	for id, cnt in pairs(type(d.Pets) == "table" and d.Pets or {}) do
		local pet = FS.PetById and FS.PetById[id]
		if pet and (tonumber(cnt) or 0) > 0 then
			local lv = fsCall("PetLevel", d, id) or 1
			list[#list + 1] = { id = id, pet = pet, lv = lv, count = tonumber(cnt) or 0, score = fsCall("PetMultAt", pet, lv) or tonumber(pet.Mult) or 0 }
		end
	end
	table.sort(list, function(a, b) return a.score > b.score end)
	return list
end
function Pets.tick(m)
	if not FS or not FS.PetById then m.status = S("pet data missing", "thiếu dữ liệu pet") return end
	if not canRead() then modOff(m) return end
	local d = Data.refresh(false)
	if not d then m.status = S("no data", "chưa có dữ liệu") return end
	local list = Pets.ranking(d)
	if #list == 0 then m.status = S("no pets", "chưa có pet") return end
	if not (Config.AutoPets and canAct() and tutorialDone()) then m.status = S("plan only", "chỉ lập kế hoạch") return end
	local slots = fsCall("PetSlotCount", d) or 1
	for i = 1, math.min(slots, #list) do
		local key = fsCall("PetEquipKey", i)
		local want = list[i].id
		local fkey = tostring(i) .. ":" .. tostring(want)
		if key and d[key] ~= want and not (Pets.s.fail[fkey] and now() < Pets.s.fail[fkey]) then
			local ok, res = Net.call(3, "Pets", "equip", want, i)
			if ok and okRes(res) and Data.waitFor(function(x) return x[key] == want end, 2.5, 0.7) then
				Pets.s.equips = Pets.s.equips + 1
				Log.add("OK", "Pets", S("slot " .. i .. " -> " .. tostring(list[i].pet.Name or want), "ô " .. i .. " -> " .. tostring(list[i].pet.Name or want)))
			else
				Pets.s.fail[fkey] = now() + 600 -- refused or not applied: do not retry this slot / pet pair for 10 minutes
				Log.add("WARN", "Pets", "equip: " .. errOf(res))
				break
			end
			d = Data.t or d
		end
	end
	-- level up with SPARE copies only (the game asks 2 x level copies besides the one you keep)
	for _, e in ipairs(Pets.ranking(Data.t or d)) do
		local cost = fsCall("PetLevelCost", e.lv)
		if cost and e.lv < (FS.PetMaxLevel or 10) and e.count - 1 >= cost and not (Pets.s.fail["lv" .. tostring(e.id)] and now() < Pets.s.fail["lv" .. tostring(e.id)]) then
			local ok, res = Net.call(3, "Pets", "levelUp", e.id)
			local lv0, id = e.lv, e.id
			if ok and okRes(res) and Data.waitFor(function(x) return (fsCall("PetLevel", x, id) or lv0) > lv0 end, 2.5, 0.7) then
				Pets.s.levels = Pets.s.levels + 1
				Log.add("OK", "Pets", S(tostring(e.pet.Name or id) .. " -> Lv" .. (lv0 + 1), tostring(e.pet.Name or id) .. " -> Lv" .. (lv0 + 1)))
			else
				Pets.s.fail["lv" .. tostring(id)] = now() + 600
				Log.add("WARN", "Pets", "levelUp: " .. errOf(res))
			end
			break -- one level per pass, the ranking changes after it
		end
	end
	m.status = string.format("%s %d · %s %d", S("equips", "mặc"), Pets.s.equips, S("levels", "cấp"), Pets.s.levels)
end
function Pets.text()
	local d = Data.t
	if not d or not FS or not FS.PetById then return S("No pet data yet.", "Chưa có dữ liệu pet.") end
	local list, out = Pets.ranking(d), {}
	for i = 1, math.min(6, #list) do out[#out + 1] = string.format("%d) %s  Lv%d x%d  (%.2f)", i, tostring(list[i].pet.Name or list[i].id), list[i].lv, list[i].count, list[i].score) end
	if #out == 0 then return S("No pets owned yet.", "Chưa có pet nào.") end
	out[#out + 1] = string.format("%s %s · %s %d · %s %d", S("slots", "ô"), tostring(fsCall("PetSlotCount", d) or 1), S("equips", "lần mặc"), Pets.s.equips, S("level-ups", "lần lên cấp"), Pets.s.levels)
	return table.concat(out, "\n")
end

-- POTIONS (Remotes.Potions RF: state / buy slot / useAll). Bought with cash, "useAll" respects the hour cap. ----------
local POTKEY = { Net = "cap", Cash = "income", Caught = "twins", Size = "size", Mut = "mut" }
Potions.s = { state = nil, lastPull = 0, lastUse = 0, bought = 0, drank = 0, note = "-" }
function Potions.pull()
	local ok, res = Net.call(3, "Potions", "state")
	local st = ok and unwrap(res) or nil
	if st and type(st.stock) == "table" then Potions.s.state, Potions.s.lastPull = st, now() end
	return Potions.s.state
end
function Potions.tick(m)
	if not canRead() then modOff(m) return end
	local s = Potions.s
	if not s.state or now() - s.lastPull > 60 then Potions.pull() end
	local st = s.state
	if not st then m.status = S("no data", "chưa có dữ liệu") return end
	if not (Config.AutoPotions and canAct() and tutorialDone()) then m.status = S("plan only", "chỉ lập kế hoạch") return end
	local d = Data.t
	local cash = tonumber(st.cash) or (d and tonumber(d.Cash)) or 0
	local w, bestI, bestEff = presetW(), nil, 0
	for i, e in ipairs(st.stock) do
		if type(e) == "table" and not e.bought and tonumber(e.price) and e.price > 0 then
			local eff = (w[POTKEY[e.kind] or "qol"] or 0.3) * (tonumber(e.tier) or 1) * 0.05 / e.price
			if e.price <= cash * (Config.PotionBudget or 0.2) - (Config.UpgradeReserve or 0) and eff > bestEff then bestI, bestEff = i, eff end
		end
	end
	if bestI then
		local ok, res = Net.call(3, "Potions", "buy", bestI)
		local ns = ok and okRes(res) and unwrap(res) or nil
		if ns and type(ns.stock) == "table" and ns.stock[bestI] and ns.stock[bestI].bought then
			s.state, s.bought = ns, s.bought + 1
			Log.add("OK", "Potions", S("bought " .. tostring(st.stock[bestI].kind) .. " potion", "đã mua potion " .. tostring(st.stock[bestI].kind)))
		else
			Log.add("WARN", "Potions", "buy: " .. errOf(res))
			Potions.pull()
		end
	end
	-- drink what is in the cooler (the server stops at the hour cap), only while fishing and at most every 90 s
	local inv = d and d.PotionInv
	if type(inv) == "table" and next(inv) ~= nil and Core.plan.owner ~= "idle" and now() - s.lastUse > 90 then
		s.lastUse = now()
		local ok, res = Net.call(3, "Potions", "useAll")
		if ok and okRes(res) then
			s.drank = s.drank + (tonumber(res.drank) or 0)
			if (tonumber(res.drank) or 0) > 0 then Log.add("OK", "Potions", S("drank " .. res.drank .. " potion(s)", "đã uống " .. res.drank .. " potion")) end
		end
	end
	m.status = string.format("%s %d · %s %d", S("bought", "đã mua"), s.bought, S("drank", "đã uống"), s.drank)
end
function Potions.text()
	local st = Potions.s.state
	if not st then return S("No potion data yet.", "Chưa có dữ liệu potion.") end
	local out = {}
	for i, e in ipairs(st.stock or {}) do
		if type(e) == "table" then out[#out + 1] = string.format("%d) %s T%s  $%s  %s", i, tostring(e.kind), tostring(e.tier), fmtNum(e.price), e.bought and S("bought", "đã mua") or "") end
	end
	for kind, a in pairs(type(st.active) == "table" and st.active or {}) do
		if type(a) == "table" then out[#out + 1] = string.format("%s %s: T%s  %s", S("active", "đang chạy"), tostring(kind), tostring(a.t), tonumber(a.left) and fmtDur(a.left) or "") end
	end
	out[#out + 1] = string.format("%s %d · %s %d", S("bought", "đã mua"), Potions.s.bought, S("drank", "đã uống"), Potions.s.drank)
	return table.concat(out, "\n")
end

-- TACKLE (Remotes.Tackle RF: state / equipBait / buyBait / equipRig / buyRig). The preview is the game's own CastStats. ----
Tackle.s = { state = nil, lastPull = 0, equips = 0, buys = 0, note = "-" }
function Tackle.pull()
	local ok, res = Net.call(3, "Tackle", "state")
	local st = ok and unwrap(res) or nil
	if st and (st.baits ~= nil or st.rigs ~= nil or st.bait ~= nil) then Tackle.s.state, Tackle.s.lastPull = st, now() end
	return Tackle.s.state
end
-- throughput proxy of a setup: fish per haul x size / (time + overhead), luck and mutation weighted by the preset (heuristic)
local function tackleScore(d, st, bait, rig)
	local d2 = shallow(d)
	d2.Tackle = { Bait = bait, Baits = st.baits, Rig = rig, Rigs = st.rigs }
	local cs = fsCall("CastStats", d2, bait)
	if type(cs) ~= "table" then return nil end
	local w = presetW()
	local cap, size, time = tonumber(cs.cap) or 1, tonumber(cs.size) or 1, math.max(5, tonumber(cs.time) or 30)
	return (cap * size / (time + 4)) * math.max(0.01, tonumber(cs.luck) or 1) ^ (w.luck or 1) * math.max(0.01, tonumber(cs.mut) or 1) ^ (0.5 * (w.mut or 1)) * (1 + 0.05 * (tonumber(cs.twins) or 0))
end
function Tackle.tick(m)
	if not FS or not FS.Rigs or not FS.Baits then m.status = S("tackle data missing", "thiếu dữ liệu tackle") return end
	if not canRead() then modOff(m) return end
	local s = Tackle.s
	if not s.state or now() - s.lastPull > 60 then Tackle.pull() end
	local st, d = s.state, Data.t
	if not st or not d then m.status = S("no data", "chưa có dữ liệu") return end
	if not (Config.AutoTackle and canAct() and tutorialDone()) then m.status = S("plan only", "chỉ lập kế hoạch") return end
	-- best OWNED rig, then best OWNED bait for that rig; only switch for a >= 3% better score
	local curRig, curBait = st.rig, st.bait
	local baseScore = tackleScore(d, st, curBait, curRig) or 0
	local bestRig, bestRigScore = nil, baseScore * 1.03
	for _, rig in ipairs(FS.Rigs) do
		if rig.Id ~= curRig and (type(st.rigs) == "table" and st.rigs[rig.Id]) then
			local sc = tackleScore(d, st, curBait, rig.Id)
			if sc and sc > bestRigScore then bestRig, bestRigScore = rig.Id, sc end
		end
	end
	if bestRig then
		local ok, res = Net.call(3, "Tackle", "equipRig", bestRig)
		local ns = ok and unwrap(res) or nil
		if ns and ns.rig == bestRig then s.state, s.equips = ns, s.equips + 1 st = ns Log.add("OK", "Tackle", S("equipped rig " .. tostring(bestRig), "đã trang bị cần " .. tostring(bestRig)))
		else Log.add("WARN", "Tackle", "equipRig: " .. errOf(res)) end
	end
	curRig = st.rig
	local cur = tackleScore(d, st, st.bait, curRig) or 0
	local bestBait, bestBaitScore = nil, cur * 1.03
	for _, bait in ipairs(FS.Baits) do
		if bait.Id ~= st.bait and (tonumber(type(st.baits) == "table" and st.baits[bait.Id]) or 0) > 0 then
			local sc = tackleScore(d, st, bait.Id, curRig)
			if sc and sc > bestBaitScore then bestBait, bestBaitScore = bait.Id, sc end
		end
	end
	if bestBait then
		local ok, res = Net.call(3, "Tackle", "equipBait", bestBait)
		local ns = ok and unwrap(res) or nil
		if ns and ns.bait == bestBait then s.state, s.equips = ns, s.equips + 1 Log.add("OK", "Tackle", S("equipped bait " .. tostring(bestBait), "đã trang bị mồi " .. tostring(bestBait)))
		else Log.add("WARN", "Tackle", "equipBait: " .. errOf(res)) end
	end
	-- optional: keep a stock of the best affordable bait (consumed on every cast, so this is opt-in)
	if Config.AutoBait and FS.BaitPack then
		local top, topScore = nil, 0
		for _, bait in ipairs(FS.Baits) do
			if (tonumber(bait.Rebirth) or 0) <= rebirths() then
				local sc = tackleScore(d, st, bait.Id, st.rig)
				if sc and sc > topScore then top, topScore = bait, sc end
			end
		end
		local have = tonumber(top and type(st.baits) == "table" and st.baits[top.Id]) or 0
		local price = top and fsCall("BaitPrice", d, top, FS.BaitPack)
		local cash = tonumber(d.Cash) or 0
		if top and have < (Config.BaitStock or 30) and price and price > 0 and price <= cash * (Config.UpgradeBudget or 0.6) - (Config.UpgradeReserve or 0) and now() >= (s.baitFail or 0) then
			local ok, res = Net.call(3, "Tackle", "buyBait", top.Id, FS.BaitPack)
			local ns = ok and unwrap(res) or nil
			if ns and type(ns.baits) == "table" and (tonumber(ns.baits[top.Id]) or 0) > have then
				s.state, s.buys = ns, s.buys + 1
				Log.add("OK", "Tackle", S("bought a pack of " .. tostring(top.Id), "đã mua gói mồi " .. tostring(top.Id)))
			else
				s.baitFail = now() + 300 -- refused: do not ask again for 5 minutes
				Log.add("WARN", "Tackle", "buyBait: " .. errOf(res))
			end
		end
	end
	m.status = string.format("%s %d · %s %d", S("equips", "lần đổi"), s.equips, S("packs", "gói"), s.buys)
end
function Tackle.text()
	local st = Tackle.s.state
	if not st then return S("No tackle data yet.", "Chưa có dữ liệu tackle.") end
	local d = Data.t
	local sc = d and tackleScore(d, st, st.bait, st.rig)
	return string.format("%s: %s · %s: %s · %s %s\n%s %d · %s %d", S("Bait", "Mồi"), tostring(st.bait or "-"), S("Rig", "Cần"), tostring(st.rig or "-"), S("score", "điểm"), sc and string.format("%.3f", sc) or "?",
		S("switches", "lần đổi"), Tackle.s.equips, S("bait packs", "gói mồi"), Tackle.s.buys)
end

-- BOAT (Remotes.BoatAction RF: buy "Hull" | upgradeId) -------------------------------------------------------
Boat.s = { bought = 0, note = "-", fail = {} }
function Boat.candidates(d)
	local out = {}
	if not FS or not FS.Boat then return out end
	local b = type(d.Boat) == "table" and d.Boat or {}
	local hull, w = tonumber(b.Hull) or 0, presetW()
	local nh = FS.Boat.Hulls and FS.Boat.Hulls[hull + 1]
	if nh and (tonumber(nh.Rebirth) or 0) <= rebirths() and tonumber(nh.Cost) then
		out[#out + 1] = { id = "Hull", cost = nh.Cost, name = "Hull " .. (hull + 1), lv = hull, eff = math.huge }
	end
	if hull > 0 then
		local maxLv = fsCall("BoatMaxLevel", hull) or 0
		for _, u in ipairs(FS.Boat.Upgrades or {}) do
			local lv = tonumber(b[u.Id]) or 0
			local ok = lv < maxLv and (not u.Extra or ((tonumber(u.Max) or 0) > lv and fsCall("ExtraOk", d, u, lv + 1) ~= false))
			if ok then
				local c = fsCall("BoatCost", u.Id, lv)
				if c and c > 0 and c < math.huge then out[#out + 1] = { id = u.Id, cost = c, name = "Boat: " .. tostring(u.Id), lv = lv, eff = (w.boat or 0.5) * 0.06 / c } end
			end
		end
	end
	table.sort(out, function(x, y) return x.eff > y.eff end)
	return out
end
function Boat.tick(m)
	if not FS or not FS.Boat then m.status = S("boat data missing", "thiếu dữ liệu boat") return end
	if not canRead() then modOff(m) return end
	local d = Data.refresh(false)
	if not d then m.status = S("no data", "chưa có dữ liệu") return end
	local list = Boat.candidates(d)
	if not (Config.AutoBoat and canAct() and tutorialDone()) then m.status = #list > 0 and (S("next: ", "kế tiếp: ") .. list[1].name) or S("nothing to buy", "không có gì để mua") return end
	local bought = 0
	while bought < 10 and canAct() do
		d = Data.t
		local cash, pick = tonumber(d.Cash) or 0, nil
		for _, c in ipairs(Boat.candidates(d)) do
			if c.cost <= cash - (Config.UpgradeReserve or 0) and c.cost <= cash * (Config.UpgradeBudget or 0.6) and not (Boat.s.fail[c.id] and now() < Boat.s.fail[c.id]) then pick = c break end
		end
		if not pick then break end
		local before = tonumber(type(d.Boat) == "table" and d.Boat[pick.id]) or 0
		local ok, res = Net.call(3, "BoatAction", "buy", pick.id)
		local good = ok and okRes(res) and Data.waitFor(function(x) return (tonumber(type(x.Boat) == "table" and x.Boat[pick.id]) or 0) > before end, 2.5, 0.7)
		if good then
			bought, Boat.s.bought = bought + 1, Boat.s.bought + 1
			Log.add("OK", "Boat", string.format("%s (-%s)", pick.name, fmtNum(pick.cost)))
		else
			Boat.s.fail[pick.id] = now() + 90
			Log.add("WARN", "Boat", pick.name .. ": " .. (ok and errOf(res) or tostring(res)))
		end
	end
	m.status = string.format("%s %d", S("bought", "đã mua"), Boat.s.bought)
end
function Boat.text()
	local d = Data.t
	if not d or not FS or not FS.Boat then return S("No boat data yet.", "Chưa có dữ liệu boat.") end
	local b = type(d.Boat) == "table" and d.Boat or {}
	local list = Boat.candidates(d)
	return string.format("Hull %s  ·  %s %d\n%s", tostring(b.Hull or 0), S("bought", "đã mua"), Boat.s.bought, #list > 0 and (S("Next: ", "Kế tiếp: ") .. list[1].name .. "  $" .. fmtNum(list[1].cost)) or S("Nothing to buy now.", "Hiện không có gì để mua."))
end

-- ASCENSION STAR PERKS. Ascending itself is RETIRED in this game (AscensionMenu: "Ascension has retired",
-- FS.AscensionRemoved = true), so only the leftover Stars can be spent. "ascend" is never called. ---------------------
AscPerks.s = { state = nil, lastPull = 0, bought = 0 }
function AscPerks.tick(m)
	if not FS or not FS.AscPerks then m.status = S("perk data missing", "thiếu dữ liệu perk") return end
	if not canRead() then modOff(m) return end
	local s = AscPerks.s
	if not s.state or now() - s.lastPull > 90 then
		local ok, res = Net.call(3, "Ascension", "state")
		local st = ok and unwrap(res) or nil
		if st then s.state, s.lastPull = st, now() end
	end
	local st = s.state
	if not st then m.status = S("no data", "chưa có dữ liệu") return end
	local stars = tonumber(st.stars) or 0
	if stars <= 0 then m.status = S("no stars to spend", "không có sao để tiêu") return end
	if not (Config.AutoAscPerks and canAct() and tutorialDone()) then m.status = string.format("%d %s", stars, S("stars (plan only)", "sao (chỉ lập kế hoạch)")) return end
	local w = presetW()
	local KEY = { Luck = "luck", Income = "income", Boat = "boat", Crew = "crewWait", Head = "qol" }
	for _ = 1, 20 do
		local best, bestEff, bestCost
		for _, perk in ipairs(FS.AscPerks) do
			local lv = tonumber(type(st.perks) == "table" and st.perks[perk.Id]) or 0
			local cost = fsCall("AscPerkCost", lv + 1)
			if lv < (tonumber(perk.Max) or 0) and cost and cost <= stars then
				local eff = (w[KEY[perk.Id] or "qol"] or 0.3) * (tonumber(perk.Per) or 0.05) / cost
				if not bestEff or eff > bestEff then best, bestEff, bestCost = perk, eff, cost end
			end
		end
		if not best then break end
		local lv0 = tonumber(type(st.perks) == "table" and st.perks[best.Id]) or 0
		local ok, res = Net.call(3, "Ascension", "buy", best.Id)
		local ns = ok and okRes(res) and unwrap(res) or nil
		if ns and type(ns.perks) == "table" and (tonumber(ns.perks[best.Id]) or 0) > lv0 then
			s.state, st, s.bought = ns, ns, s.bought + 1
			stars = tonumber(ns.stars) or (stars - bestCost)
			Log.add("OK", "Perks", string.format("%s -> %d", tostring(best.Name or best.Id), lv0 + 1))
		else
			Log.add("WARN", "Perks", "buy: " .. errOf(res))
			break
		end
	end
	m.status = string.format("%s %d", S("stars left", "sao còn"), tonumber(st.stars) or 0)
end

------------------------------------------------------------------------------
-- MINI-GAMES (MiniGameClient). Every ~10 min the server offers a bonus round: Perfect Reel, Fish Frenzy or Bait
-- Memory. The server verifies a round by replaying the input log against the seed, so nothing is forged: this bot
-- PLAYS through the game's own UI. It reads the needle / the leaping fish / the bait flashes from the GUI and
-- triggers the same buttons a finger would (DiffX, PlayButton, ReelButton, SpotN, BaitN, Collect).
-- Needs firesignal or getconnections (VirtualInputManager taps are the last fallback).
------------------------------------------------------------------------------
local GuiInput = {}

function GuiInput.shown(o)
	local cur = o
	while cur do
		if cur:IsA("GuiObject") then
			if not cur.Visible then return false end
		elseif cur:IsA("LayerCollector") then
			return cur.Enabled
		end
		cur = cur.Parent
	end
	return false
end

function GuiInput.tap(o)
	local okV, vim = pcall(function() return game:GetService("VirtualInputManager") end)
	if not (okV and vim) then return false end
	local p, sz = o.AbsolutePosition, o.AbsoluteSize
	local x, y = p.X + sz.X / 2, p.Y + sz.Y / 2
	local sg = o:FindFirstAncestorOfClass("ScreenGui")
	if sg and sg.IgnoreGuiInset == false then
		local okI, inset = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
		if okI and typeof(inset) == "Vector2" then x, y = x + inset.X, y + inset.Y end
	end
	local ok1 = pcall(function() vim:SendMouseButtonEvent(x, y, 0, true, game, 1) end)
	task.delay(0.04, function() pcall(function() vim:SendMouseButtonEvent(x, y, 0, false, game, 1) end) end)
	return ok1
end

-- runs the handlers the game connected to a button event (the game's own code records the press itself)
function GuiInput.fire(o, signalName)
	if not (o and o.Parent) then return false end
	if typeof(firesignal) == "function" then
		local ok = pcall(firesignal, o[signalName])
		if ok then return true end
	end
	if typeof(getconnections) == "function" then
		local ok, conns = pcall(getconnections, o[signalName])
		if ok and type(conns) == "table" and #conns > 0 then
			local any = false
			for _, c in ipairs(conns) do
				local okc = pcall(function()
					if c.Fire then c:Fire() elseif c.Function then c.Function() end
				end)
				any = any or okc
			end
			if any then return true end
		end
	end
	return GuiInput.tap(o)
end

Mini.s = {
	phase = "idle", invite = nil, lastGame = nil, played = 0, invites = 0, skipped = 0, tries = 0,
	byGame = { Reel = 0, Jump = 0, Lures = 0 }, lastNote = "-", lastMedal = "-", medals = 0,
	popupAt = nil, popupDelay = 1.5, diffSet = false, diffAt = 0, enterAt = 0, resultAt = 0, clicked = false,
	bot = nil, conn = nil, hooked = false,
}
Mini.AUTO = { Reel = "Extreme", Jump = "Extreme", Lures = "Hard" }
Mini.DIFFS = { Easy = true, Medium = true, Hard = true, Hardcore = true, Extreme = true }
Mini.CFG = { Reel = "MiniReel", Jump = "MiniJump", Lures = "MiniLures" }
Mini.BOOT = "\u{1F462}"
Mini.FISH = { ["\u{1F41F}"] = "fish", ["\u{1F421}"] = "fish", ["\u{1F420}"] = "gold" }

function Mini.gui()
	local pg = LP:FindFirstChildOfClass("PlayerGui")
	return pg and pg:FindFirstChild("MiniGameUI") or nil
end

function Mini.btn(gui, name)
	local o = gui and gui:FindFirstChild(name, true)
	if o and o:IsA("GuiButton") then return o end
	return nil
end

function Mini.enabled(g)
	local k = Mini.CFG[g]
	return k == nil or Config[k] == true
end

function Mini.pickDiff(g)
	local d = Config.MiniDiff
	if not Mini.DIFFS[d] then d = Mini.AUTO[g] or "Hard" end
	return d
end

function Mini.stop()
	local s = Mini.s
	if s.conn then pcall(function() s.conn:Disconnect() end) s.conn = nil end
	s.bot = nil
end

-- the playing UI of each game (names come from MiniGameClient)
function Mini.detectGame(gui)
	local rb = Mini.btn(gui, "ReelButton")
	if rb and GuiInput.shown(rb) then return "Reel" end
	local sp = Mini.btn(gui, "Spot1")
	if sp and GuiInput.shown(sp) then return "Jump" end
	local bt = Mini.btn(gui, "Bait1")
	if bt and GuiInput.shown(bt) then return "Lures" end
	return nil
end

------------------------------------------------------------------------------
-- Perfect Reel: press when the needle is inside the zone centre (the game's sim accepts the last 0.15 s)
------------------------------------------------------------------------------
function Mini.reelFrame(b)
	if not (b.needle and b.needle.Parent and b.zone and b.zone.Parent and b.btn and b.btn.Parent) then
		b.needle, b.zone = nil, nil
		local area = b.gui:FindFirstChild("Area", true)
		if not area then return end
		for _, tr in ipairs(area:GetChildren()) do
			if tr:IsA("Frame") and tr.Size.X.Offset == 640 and tr.Size.Y.Offset == 54 then
				for _, ch in ipairs(tr:GetChildren()) do
					if ch:IsA("Frame") then
						if ch.Size.X.Offset == 8 and ch.Size.Y.Scale == 1 then
							b.needle = ch
						elseif ch:FindFirstChildWhichIsA("Frame") then
							b.zone = ch
						end
					end
				end
			end
		end
		if not b.btn or not b.btn.Parent then
			b.btn = Mini.btn(b.gui, "ReelButton")
			if not b.btn then
				for _, ch in ipairs(area:GetChildren()) do
					if ch:IsA("TextButton") and ch.Size.X.Scale == 1 and ch.Size.Y.Scale == 1 then b.btn = ch break end
				end
			end
		end
		if not (b.needle and b.zone and b.btn) then return end
	end
	local t = now()
	local x = b.needle.Position.X.Scale
	local zc, zw = b.zone.Position.X.Scale, b.zone.Size.X.Scale
	if b.zc ~= zc or b.zw ~= zw then b.zc, b.zw, b.prev = zc, zw, nil end
	local d = x - zc
	local band = math.max(0.006, zw * 0.12)
	local crossed = b.prev ~= nil and b.prev * d <= 0 and math.abs(b.prev) < 0.25
	if (math.abs(d) <= band or crossed) and t - (b.lastPress or 0) >= 0.33 then
		b.lastPress = t
		b.presses = b.presses + 1
		GuiInput.fire(b.btn, "MouseButton1Down")
	end
	b.prev = d
end

------------------------------------------------------------------------------
-- Fish Frenzy: swing at every fish / golden fish, never at a boot (the game allows one swing per 0.2 s)
------------------------------------------------------------------------------
function Mini.jumpFrame(b)
	local t = now()
	if not b.spots then
		local spots = {}
		for i = 1, 5 do spots[i] = Mini.btn(b.gui, "Spot" .. i) end
		if not spots[1] then return end
		b.spots, b.seen, b.queue, b.last = spots, setmetatable({}, { __mode = "k" }), {}, -1
	end
	for i = 1, 5 do
		local sp = b.spots[i]
		if sp and sp.Parent then
			for _, ch in ipairs(sp:GetChildren()) do
				if ch:IsA("TextLabel") and not b.seen[ch] then
					local txt = ch.Text
					local kind = Mini.FISH[txt]
					if txt == Mini.BOOT then
						b.seen[ch] = true
						b.boots = (b.boots or 0) + 1
					elseif kind then
						b.seen[ch] = true
						b.queue[#b.queue + 1] = { spot = i, label = ch, at = t, gold = kind == "gold" }
					end
				end
			end
		end
	end
	for qi = #b.queue, 1, -1 do
		local it = b.queue[qi]
		if t - it.at > 1.6 or not it.label.Parent then table.remove(b.queue, qi) end
	end
	if t - b.last >= 0.215 and #b.queue > 0 then
		local pick, pi, best
		for qi, it in ipairs(b.queue) do
			local urgency = (t - it.at) + (it.gold and 0.3 or 0)
			if not best or urgency > best then pick, pi, best = it, qi, urgency end
		end
		if pick then
			table.remove(b.queue, pi)
			b.last = t
			b.presses = b.presses + 1
			GuiInput.fire(b.spots[pick.spot], "MouseButton1Click")
		end
	end
end

------------------------------------------------------------------------------
-- Bait Memory: record the flashes while the game shows the order, repeat them when it says YOUR TURN.
-- The sequence is cumulative (old order + 1 new bait), so only the newest flash must be caught each round.
------------------------------------------------------------------------------
function Mini.luresLabel(b)
	local area = b.gui:FindFirstChild("Area", true)
	if not area then return nil end
	for _, ch in ipairs(area:GetChildren()) do
		if ch:IsA("TextLabel") and ch.Size.X.Offset == 600 and ch.Size.Y.Offset == 32 then return ch end
	end
	return nil
end

function Mini.luresPlan(b)
	local n = tonumber(string.match(b.label.Text, "(%d+)%s*BAIT")) or #b.cap
	local known, cap, seq = b.known or {}, b.cap, {}
	if #known > 0 and #known <= n then
		for i = 1, #known do seq[i] = known[i] end
		for i = #cap - (n - #seq) + 1, #cap do
			if i >= 1 and #seq < n then seq[#seq + 1] = cap[i] end
		end
	else
		for i = 1, math.min(n, #cap) do seq[i] = cap[i] end
	end
	while #seq < n do seq[#seq + 1] = math.random(1, 4) end -- worst case costs a life: the game repeats the same order
	b.plan, b.tapping = seq, true
	task.spawn(function()
		task.wait(0.14 + math.random() * 0.1)
		for _, v in ipairs(seq) do
			if not Core.alive or Mini.s.bot ~= b or not b.tapping then return end
			local bt = b.baits[v]
			if not (bt and bt.Parent) then return end
			GuiInput.fire(bt, "MouseButton1Click")
			b.presses = b.presses + 1
			task.wait(0.13 + math.random() * 0.08)
		end
		b.tapping = false
	end)
end

function Mini.luresFrame(b)
	local t = now()
	if not b.baits then
		local baits, flash = {}, {}
		for i = 1, 4 do
			local bt = Mini.btn(b.gui, "Bait" .. i)
			baits[i] = bt
			local face = bt and bt:FindFirstChild("Face")
			if face then
				for _, ch in ipairs(face:GetChildren()) do
					if ch:IsA("Frame") and ch.ZIndex == 5 then flash[i] = ch break end
				end
			end
		end
		if not (baits[1] and baits[4] and flash[1] and flash[4]) then return end
		b.baits, b.flash, b.lit, b.cap, b.known, b.phase = baits, flash, { false, false, false, false }, {}, {}, "?"
	end
	if not (b.label and b.label.Parent) then
		if t - (b.labelAt or 0) < 0.2 then return end
		b.labelAt = t
		b.label = Mini.luresLabel(b)
		if not b.label then return end
	end
	local txt = b.label.Text
	if string.find(txt, "^WATCH THE BIG FISH") then
		if b.phase ~= "watch" then
			b.phase, b.cap = "watch", {}
			for i = 1, 4 do b.lit[i] = b.flash[i].BackgroundTransparency < 0.55 end -- a fading tap flash is not a new light
		end
		for i = 1, 4 do
			local lit = b.flash[i].BackgroundTransparency < 0.55
			if lit and not b.lit[i] then b.cap[#b.cap + 1] = i end
			b.lit[i] = lit
		end
	elseif string.find(txt, "^YOUR TURN") then
		if b.phase ~= "turn" then
			b.phase = "turn"
			Mini.luresPlan(b)
		end
	else
		if string.find(txt, "^CHAIN") and b.plan and b.phase == "turn" then b.known = b.plan end
		if b.phase ~= "other" then b.phase, b.tapping = "other", false end
	end
end

function Mini.frame(b)
	if b.g == "Reel" then Mini.reelFrame(b)
	elseif b.g == "Jump" then Mini.jumpFrame(b)
	elseif b.g == "Lures" then Mini.luresFrame(b) end
end

function Mini.startBot(g, gui)
	local s = Mini.s
	if s.bot and s.bot.g == g and s.bot.gui == gui and s.conn then return end
	Mini.stop()
	local bot = { g = g, gui = gui, t0 = now(), presses = 0, errs = 0 }
	s.bot, s.lastGame = bot, g
	s.conn = RunService.Heartbeat:Connect(function()
		if not Core.alive or s.bot ~= bot then return end
		local ok, err = pcall(Mini.frame, bot)
		if not ok then
			bot.errs = bot.errs + 1
			if bot.errs == 1 then Log.add("WARN", "Mini", tostring(err)) end
			if bot.errs >= 8 then
				Mini.stop()
				Log.add("ERR", "Mini", S("bot stopped after repeated errors", "bot dừng vì lỗi lặp lại"))
			end
		end
	end)
	Log.add("INFO", "Mini", S("playing ", "đang chơi ") .. g)
end

function Mini.onPing(p)
	if type(p) ~= "table" then return end
	local s = Mini.s
	if p.kind == "invite" then
		s.invites = s.invites + 1
		s.invite = { game = tostring(p.game), round = p.round, expires = tonumber(p.expires), at = now() }
		s.tries = 0
		Log.add("INFO", "Mini", S("invite: ", "lời mời: ") .. tostring(p.game))
		wakeMod("Mini")
	elseif p.kind == "cancel" then
		if s.invite and s.invite.round == p.round then s.invite = nil end
	end
end

function Mini.hook()
	if Mini.s.hooked then return end
	Mini.s.hooked = true
	Core.connect(LP:GetAttributeChangedSignal("InMiniGame"), function() wakeMod("Mini") end)
	task.spawn(function()
		local r = Net.get("MiniGamePing", 20)
		if r and r:IsA("BaseRemoteEvent") then Core.connect(r.OnClientEvent, function(p) pcall(Mini.onPing, p) end) end
	end)
end

function Mini.medalText(gui)
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("TextLabel") and d.Visible then
			local tx = d.Text
			if string.find(tx, "MEDAL!$") or tx == "NICE TRY!" or tx == "ROUND OVER" then return tx end
		end
	end
	return nil
end

function Mini.tick(m)
	local s = Mini.s
	if not (Config.AutoMini and canAct()) then
		Mini.stop()
		s.phase = "idle"
		m.status = S("off", "tắt")
		return
	end
	if rebirths() < 5 then m.status = S("needs Rebirth 5", "cần Rebirth 5") return end
	local gui = Mini.gui()
	if not gui then m.status = S("waiting for the game UI", "chờ giao diện game") return end
	local inGame = LP:GetAttribute("InMiniGame") == true
	local collect = Mini.btn(gui, "Collect")
	local play = Mini.btn(gui, "PlayButton")

	-- 1) reward screen: take it and close the window
	if collect and GuiInput.shown(collect) then
		Mini.stop()
		if s.phase ~= "result" then
			s.phase, s.resultAt, s.clicked = "result", now(), false
			s.played = s.played + 1
			if s.lastGame then s.byGame[s.lastGame] = (s.byGame[s.lastGame] or 0) + 1 end
			s.lastMedal = Mini.medalText(gui) or "-"
			Log.add("OK", "Mini", S("round finished: ", "xong vòng: ") .. tostring(s.lastGame) .. " · " .. s.lastMedal)
		end
		if not s.clicked and now() - s.resultAt > 1.3 then
			s.clicked = GuiInput.fire(collect, "MouseButton1Click")
			s.resultAt = now()
		elseif s.clicked and now() - s.resultAt > 2.5 then
			s.clicked = false -- still visible: try again
		end
		m.status = S("collecting the reward", "nhận thưởng")
		return
	end

	-- 2) a round is running: drive it
	if inGame then
		local g = Mini.detectGame(gui)
		if g then
			s.phase = "playing"
			Mini.startBot(g, gui)
			local b = s.bot
			m.status = S("playing ", "đang chơi ") .. g .. " · " .. (b and b.presses or 0) .. S(" presses", " lần bấm")
		else
			s.phase = "entering"
			m.status = S("starting", "đang vào")
		end
		return
	end
	Mini.stop()
	if s.phase ~= "idle" then s.phase = "idle" end

	-- 3) the invite popup
	local inv = s.invite
	if inv and inv.expires and snow() > inv.expires + 2 then s.invite, inv = nil, nil end
	if play and GuiInput.shown(play) then
		local g = inv and inv.game or nil
		if g and not Mini.enabled(g) then
			m.status = S("skipping ", "bỏ qua ") .. g
			return
		end
		if not s.popupAt then
			s.popupAt, s.popupDelay, s.diffSet = now(), 1.0 + math.random() * 1.3, false
		end
		if now() - s.popupAt < s.popupDelay then
			m.status = S("invite: ", "lời mời: ") .. tostring(g or "?")
			return
		end
		local want = Mini.pickDiff(g)
		local db = Mini.btn(gui, "Diff" .. want)
		if db and GuiInput.shown(db) and not s.diffSet then
			GuiInput.fire(db, "MouseButton1Click")
			s.diffSet, s.diffAt = true, now()
			return
		end
		if now() - s.diffAt < 0.4 then return end
		if now() - s.enterAt < 3 then return end
		s.tries = s.tries + 1
		if s.tries > 4 then
			m.status = S("could not press PLAY", "không bấm được PLAY")
			return
		end
		GuiInput.fire(play, "MouseButton1Click")
		s.enterAt = now()
		s.lastNote = S("PLAY pressed (", "đã bấm PLAY (") .. want .. ")"
		Log.add("INFO", "Mini", s.lastNote)
		m.status = s.lastNote
		return
	end
	s.popupAt = nil
	m.status = inv and (S("waiting for the popup: ", "chờ popup: ") .. tostring(inv.game)) or S("waiting for an invite", "chờ lời mời")
end

function Mini.text()
	local s = Mini.s
	local parts = {}
	parts[#parts + 1] = S("State: ", "Trạng thái: ") .. s.phase
	parts[#parts + 1] = S("Rounds played: ", "Đã chơi: ") .. s.played
		.. string.format("  (Reel %d · Jump %d · Lures %d)", s.byGame.Reel or 0, s.byGame.Jump or 0, s.byGame.Lures or 0)
	parts[#parts + 1] = S("Invites seen: ", "Lời mời đã thấy: ") .. s.invites .. S("   last result: ", "   kết quả gần nhất: ") .. s.lastMedal
	if typeof(firesignal) ~= "function" and typeof(getconnections) ~= "function" then
		parts[#parts + 1] = S("⚠ no firesignal/getconnections: using virtual taps", "⚠ không có firesignal/getconnections: dùng chạm ảo")
	end
	return table.concat(parts, "\n")
end

Core.onDestroy(Mini.stop)

------------------------------------------------------------------------------
-- MONEY PADS (SatisfyClient). Every showcase pedestal of the base has Collect.Pad. Standing on it (XZ distance
-- < 2.6, feet on the pad) makes the game fire CollectPadReq(slot) by itself; the "Auto Collect" game pass only
-- skips that walk. This module does the walk: it visits the pads that show money, then goes back to the dock.
------------------------------------------------------------------------------
Collect.s = {
	trips = 0, visits = 0, got = 0, gotAt = 0, last = -1e9, running = false, note = "-", pending = 0, pads = 0,
	useAll = false, blindTested = false,
	fails = 0, backoff = 0, hooked = false,
}

local function parseAmount(text)
	local t = string.lower(tostring(text or "")):gsub("[%s,_$+]", "")
	local num, suf = string.match(t, "^([%d%.]+)(%a*)$")
	if not num then return nil end
	local n = tonumber(num)
	if not n then return nil end
	if suf == "" then return n end
	for i, s in ipairs(SUF) do
		if string.lower(s) == suf then return n * 1000 ^ (i - 1) end
	end
	return n
end

function Collect.padList()
	local list = {}
	local base = myBase()
	local peds = base and base:FindFirstChild("Pedestals")
	if not peds then return list end
	for _, ped in ipairs(peds:GetChildren()) do
		local col = ped:FindFirstChild("Collect")
		local pad = col and col:FindFirstChild("Pad")
		if pad and pad:IsA("BasePart") then
			local amt
			local la = col:FindFirstChild("LabelAnchor")
			local ci = la and la:FindFirstChild("CollectInfo")
			local lab = ci and ci:FindFirstChild("Amount")
			if lab and (lab:IsA("TextLabel") or lab:IsA("TextBox")) then
				local tx = tostring(lab.Text or "")
				if string.gsub(tx, "%s", "") == "" then amt = 0 else amt = parseAmount(tx) end
			end
			list[#list + 1] = { ped = ped, pad = pad, amt = amt }
		end
	end
	return list
end

function Collect.hook()
	if Collect.s.hooked then return end
	Collect.s.hooked = true
	task.spawn(function()
		local r = Net.get("CashCollected", 20)
		if r then
			Core.connect(r.OnClientEvent, function(pos, amount)
				if typeof(pos) == "Vector3" then
					local n = tonumber(amount) or 0
					Collect.s.got, Collect.s.gotAt = Collect.s.got + n, now()
				end
			end)
		end
	end)
end

-- why a trip must not start / must stop now
function Collect.blocked()
	if not (Config.AutoCollect and canAct() and tutorialDone()) then return S("off", "tắt") end
	if not alive() then return S("dead", "đã chết") end
	local o = Core.plan.owner
	if o == "turret" or o == "kraken" or o == "pirate" then return S("event: ", "sự kiện: ") .. o end
	if LP:GetAttribute("TurretMode") ~= nil then return S("turret mode", "đang ở chế độ turret") end
	return nil
end

-- walk (or jump) onto one pad; true when the character stands on it
function Collect.walkTo(pad, mode)
	local deadline = now() + 14
	local lastMove, lastPos, stuckAt = 0, nil, now()
	local tried = false
	while Core.alive and now() < deadline do
		local h = hrp()
		local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
		if not (h and hum) or Collect.blocked() or not pad.Parent then return false end
		local dx, dz = pad.Position.X - h.Position.X, pad.Position.Z - h.Position.Z
		if math.sqrt(dx * dx + dz * dz) < 1.1 then return true end
		if mode == "Teleport" or (mode == "Hybrid" and (tried or now() - stuckAt > 3.2)) then
			local lift = (hum.HipHeight or 2) + h.Size.Y / 2 + pad.Size.Y / 2 + 0.2
			h.CFrame = CFrame.new(pad.Position + Vector3.new(0, lift, 0))
			h.AssemblyLinearVelocity = Vector3.zero
			tried = true
			task.wait(0.12)
		else
			if now() - lastMove > 1.0 then hum:MoveTo(pad.Position) lastMove = now() end
			if lastPos == nil or (h.Position - lastPos).Magnitude > 0.7 then lastPos, stuckAt = h.Position, now() end
			if now() - stuckAt > 1.4 then hum.Jump = true end
			task.wait(0.05)
		end
	end
	return false
end

-- visits the pads in order; always runs inside a pcall so Collect.s.running can never stay stuck
function Collect.visit(m, order)
	local s = Collect.s
	local done = 0
	for _, p in ipairs(order) do
		if Collect.blocked() then break end
		m.status = S("collecting ", "đang thu ") .. (done + 1) .. "/" .. #order
		if Collect.walkTo(p.pad, Config.CollectMode) then
			done = done + 1
			s.visits = s.visits + 1
			local t0 = now()
			while Core.alive and now() - t0 < 0.7 and s.gotAt < t0 do task.wait(0.05) end -- the game's CashCollected answer
		end
	end
	return done
end

function Collect.trip(m)
	local s = Collect.s
	local list = Collect.padList()
	s.pads = #list
	if #list == 0 then s.note = S("no pads found", "không thấy pad") s.last = now() - Config.CollectEvery + 30 return end
	local todo, total, unknown = {}, 0, 0
	for _, p in ipairs(list) do
		if s.useAll then todo[#todo + 1] = p total = total + (p.amt or 0)
		elseif p.amt == nil then unknown = unknown + 1 todo[#todo + 1] = p
		elseif p.amt > 0 then total = total + p.amt todo[#todo + 1] = p end
	end
	s.pending = total
	local blind = false
	if #todo == 0 and not s.blindTested then
		-- the pad labels are set by the server (not in the dump): one test trip checks that they tell the whole truth
		for _, p in ipairs(list) do todo[#todo + 1] = p end
		blind = true
	end
	if #todo == 0 then s.note = S("nothing to collect", "chưa có tiền để thu") s.last = now() - Config.CollectEvery + 20 return end
	local minCash = tonumber(Config.CollectMinCash) or 0
	if unknown == 0 and not blind and not s.useAll and total < minCash then
		s.note = S("below the minimum (", "dưới mức tối thiểu (") .. fmtNum(total) .. ")"
		s.last = now() - Config.CollectEvery + 30
		return
	end
	local h = hrp()
	if not h then return end
	-- nearest-neighbour order starting from where the character stands
	local order, pos = {}, h.Position
	while #todo > 0 do
		local bi, bd = 1, math.huge
		for i, p in ipairs(todo) do
			local d = (p.pad.Position - pos).Magnitude
			if d < bd then bi, bd = i, d end
		end
		local p = table.remove(todo, bi)
		order[#order + 1] = p
		pos = p.pad.Position
	end
	s.running, s.trips = true, s.trips + 1
	local gotBefore = s.got
	Log.add("INFO", "Collect", S("trip: ", "chuyến thu: ") .. #order .. S(" pads, ~", " pad, ~") .. fmtNum(total))
	local ok, res = pcall(Collect.visit, m, order)
	s.running = false
	s.last = now()
	if not ok then Log.add("ERR", "Collect", tostring(res)) end
	local done = ok and res or 0
	if blind and ok then
		if s.got - gotBefore > 0 then s.useAll = true else s.blindTested = true end
	end
	local base = myBase()
	if alive() and base and not Fishing.onDock(base) then Net.fire("GoHome") end
	wakeMod("Fishing")
	s.note = S("done: ", "xong: ") .. done .. "/" .. #order .. S(" pads, +", " pad, +") .. fmtNum(s.got - gotBefore)
	Log.add(done > 0 and "OK" or "WARN", "Collect", s.note)
	if done == 0 then s.fails = s.fails + 1 s.backoff = now() + math.min(600, 60 * s.fails) else s.fails = 0 end
end

function Collect.tick(m)
	local s = Collect.s
	if s.running then m.status = S("collecting", "đang thu") return end
	local why = Collect.blocked()
	if why then m.status = why return end
	if now() < s.backoff then m.status = S("backing off", "tạm nghỉ sau lỗi") return end
	local wait = s.last + (tonumber(Config.CollectEvery) or 180) - now()
	if wait > 0 then m.status = S("next trip in ", "chuyến sau còn ") .. fmtDur(wait) return end
	if LP:GetAttribute("InMiniGame") == true or Mini.s.phase ~= "idle" or Mini.s.invite ~= nil then m.status = S("mini-game first", "chờ mini game") return end
	local soon, which = Events.soon(60)
	if soon then m.status = S("event soon: ", "sắp có sự kiện: ") .. tostring(which) return end
	Collect.trip(m)
	m.status = s.note
end

function Collect.text()
	local s = Collect.s
	local nxt = s.running and S("collecting now", "đang thu") or fmtDur(s.last + (tonumber(Config.CollectEvery) or 180) - now())
	return S("Trips: ", "Chuyến: ") .. s.trips .. S("   pads visited: ", "   pad đã ghé: ") .. s.visits
		.. S("\nCollected (game events): ", "\nĐã thu (theo game): ") .. fmtNum(s.got)
		.. S("\nPending on pads: ", "\nCòn trên pad: ") .. fmtNum(s.pending) .. S("   next trip: ", "   chuyến sau: ") .. nxt
		.. "\n" .. s.note
end

------------------------------------------------------------------------------
-- SHOPS. Black Market (BlackMarketMenu): `state` -> { items = {{id, name, price, bought}}, cash, nextIn, ... },
-- `buy`(id) -> { ok, state, msg, err }. The stock rotates every hour (3 of 11 items, one of each per hour).
-- Harvest Market (HarvestClient): `state` -> { corn, owned, daily, ... }, `buy`(id) -> { ok, state, msg }.
------------------------------------------------------------------------------
Market.bm = { st = nil, nextAt = 0, backoff = 0, fails = 0, bought = 0, spent = 0, note = "-", refused = {}, hour = nil }
Market.hv = { st = nil, nextAt = 0, backoff = 0, fails = 0, bought = 0, spent = 0, note = "-", refused = {}, mod = nil }
Market.BM_ORDER = { "Trait", "Pearls", "Crate3", "Crate1", "Potions", "Tonic", "Reroll", "Treat", "Luck15", "Money15", "Lock" }

local function idSet(text)
	local set = {}
	for part in string.gmatch(string.lower(tostring(text or "")), "[^,;%s]+") do set[part] = true end
	return set
end

local function stateOf(res)
	if type(res) ~= "table" then return nil end
	if type(res.state) == "table" then return res.state end
	return res
end

function Market.blackTick()
	local b = Market.bm
	if not (Config.AutoBlackMarket and canAct() and tutorialDone()) then return S("off", "tắt") end
	if now() < b.nextAt then return S("next stock in ", "kho mới sau ") .. fmtDur(b.nextAt - now()) end
	if now() < b.backoff then return S("retry in ", "thử lại sau ") .. fmtDur(b.backoff - now()) end
	local ok, res = Net.call(3, "BlackMarket", "state")
	local st = ok and type(res) == "table" and type(res.items) == "table" and res or nil
	if not st then
		b.fails = b.fails + 1
		b.backoff = now() + math.min(300, 30 * b.fails)
		b.note = S("no answer from the market", "chợ đen không trả lời")
		return b.note
	end
	b.fails, b.st = 0, st
	local skip = idSet(Config.BMSkip)
	local budget = clamp(tonumber(Config.BMBudget) or 0.3, 0.02, 1)
	local reserve = tonumber(Config.BMReserve) or 0
	local hourKey = tostring(math.floor(os.time() / 3600))
	if b.hour ~= hourKey then b.hour, b.refused = hourKey, {} end
	local rank = {}
	for i, id in ipairs(Market.BM_ORDER) do rank[id] = i end
	local bought = 0
	for _ = 1, 6 do
		local pick
		for _, it in ipairs(st.items) do
			local id = tostring(it.id)
			local price = tonumber(it.price) or math.huge
			local cash = tonumber(st.cash) or 0
			if not it.bought and not skip[string.lower(id)] and not b.refused[id] and price <= cash * budget and cash - price >= reserve then
				if not pick or (rank[id] or 99) < (rank[tostring(pick.id)] or 99) then pick = it end
			end
		end
		if not pick then break end
		local ok2, r2 = Net.call(3, "BlackMarket", "buy", pick.id)
		if ok2 and type(r2) == "table" then
			if type(r2.state) == "table" then st = r2.state b.st = st end
			if r2.ok then
				bought = bought + 1
				b.bought, b.spent = b.bought + 1, b.spent + (tonumber(pick.price) or 0)
				Log.add("OK", "BlackMarket", S("bought ", "đã mua ") .. tostring(pick.name or pick.id) .. " (" .. fmtNum(pick.price) .. ")")
			else
				b.refused[tostring(pick.id)] = true
				b.backoff = now() + 90
				b.note = tostring(r2.err or r2.msg or "refused")
				Log.add("WARN", "BlackMarket", tostring(pick.id) .. ": " .. b.note)
				break
			end
		else
			b.fails = b.fails + 1
			b.backoff = now() + 60
			break
		end
	end
	b.nextAt = now() + clamp((tonumber(st.nextIn) or 120) + 2, 10, 3700)
	local left = 0
	for _, it in ipairs(st.items) do if not it.bought and not b.refused[tostring(it.id)] then left = left + 1 end end
	b.note = S("bought ", "đã mua ") .. bought .. S(" now, ", " lần này, ") .. left .. S(" left in stock", " món còn trong kho")
	return b.note
end

-- Harvest Festival market (corn). Daily-limited items first, one-time cosmetics only if switched on.
Market.HV_ORDER = { "HvLuck", "HvMoney", "HvNetPot", "HvCashPot", "HvCaughtPot", "HvMutPot", "HvOcean", "HvTrait", "HvAbyss", "HvPearls", "HvHarvestFish" }

function Market.harvestShop()
	local h = Market.hv
	if h.mod == nil then
		local node = RS:FindFirstChild("HarvestShared")
		local ok, mod = false, nil
		if node then ok, mod = pcall(require, node) end
		h.mod = (ok and type(mod) == "table" and type(mod.Shop) == "table") and mod.Shop or false
	end
	return h.mod or nil
end

function Market.harvestTick()
	local h = Market.hv
	if not (Config.AutoHarvest and canAct() and tutorialDone()) then return S("off", "tắt") end
	if workspace:GetAttribute("HarvestOn") ~= true then return S("festival is not running", "lễ hội đang tắt") end
	if now() < h.nextAt then return S("next check in ", "kiểm tra sau ") .. fmtDur(h.nextAt - now()) end
	if now() < h.backoff then return S("retry in ", "thử lại sau ") .. fmtDur(h.backoff - now()) end
	local shop = Market.harvestShop()
	if not shop then h.note = S("HarvestShared not found", "không thấy HarvestShared") h.nextAt = now() + 300 return h.note end
	local ok, res = Net.call(3, "Harvest", "state")
	local st = ok and type(res) == "table" and res or nil
	if not st or st.corn == nil then
		h.fails = h.fails + 1
		h.backoff = now() + math.min(300, 30 * h.fails)
		h.note = S("no answer from the Harvest market", "chợ Harvest không trả lời")
		return h.note
	end
	h.fails, h.st = 0, st
	local byId, order = {}, {}
	for _, it in ipairs(shop) do byId[tostring(it.Id)] = it end
	for _, id in ipairs(Market.HV_ORDER) do if byId[id] then order[#order + 1] = byId[id] end end
	if Config.HvOnce then
		local once = {}
		for _, it in ipairs(shop) do if it.Once then once[#once + 1] = it end end
		table.sort(once, function(a, c) return (tonumber(a.Price) or 0) < (tonumber(c.Price) or 0) end)
		for _, it in ipairs(once) do order[#order + 1] = it end
	end
	local skip = idSet(Config.HvSkip)
	local reserve = tonumber(Config.HvReserve) or 0
	local bought = 0
	for _ = 1, 12 do
		local pick
		local corn = tonumber(st.corn) or 0
		for _, it in ipairs(order) do
			local id = tostring(it.Id)
			local price = tonumber(it.Price) or math.huge
			local capped = it.Daily and type(st.daily) == "table" and (tonumber(st.daily[id]) or 0) >= it.Daily
			local owned = it.Once and type(st.owned) == "table" and st.owned[id]
			local locked = it.NeedRebirth and rebirths() < it.NeedRebirth
			if not skip[string.lower(id)] and not h.refused[id] and not capped and not owned and not locked and price <= corn - reserve then pick = it break end
		end
		if not pick then break end
		local ok2, r2 = Net.call(3, "Harvest", "buy", pick.Id)
		if ok2 and type(r2) == "table" then
			if type(r2.state) == "table" then st = r2.state h.st = st end
			if r2.ok then
				bought = bought + 1
				h.bought, h.spent = h.bought + 1, h.spent + (tonumber(pick.Price) or 0)
				Log.add("OK", "Harvest", S("bought ", "đã mua ") .. tostring(pick.Name or pick.Id) .. " (" .. fmtNum(pick.Price) .. S(" corn)", " corn)"))
			else
				h.refused[tostring(pick.Id)] = true
				Log.add("WARN", "Harvest", tostring(pick.Id) .. ": " .. tostring(r2.err or r2.msg or "refused"))
			end
		else
			h.fails = h.fails + 1
			h.backoff = now() + 60
			break
		end
	end
	h.nextAt = now() + 120
	h.note = S("corn ", "corn ") .. fmtNum(st.corn) .. S(" · bought ", " · đã mua ") .. bought .. S(" now", " lần này")
	return h.note
end

function Market.tick(m)
	local a = Market.blackTick()
	local b = Market.harvestTick()
	m.status = tostring(a) .. " | " .. tostring(b)
end

function Market.text()
	local bm, hv = Market.bm, Market.hv
	local lines = {}
	lines[#lines + 1] = S("Black Market: ", "Chợ đen: ") .. bm.note .. S("   (bought ", "   (đã mua ") .. bm.bought .. ", " .. fmtNum(bm.spent) .. ")"
	if bm.st and type(bm.st.items) == "table" then
		local names = {}
		for _, it in ipairs(bm.st.items) do names[#names + 1] = (it.bought and "✔ " or "• ") .. tostring(it.name or it.id) .. " " .. fmtNum(it.price) end
		lines[#lines + 1] = table.concat(names, "\n")
	end
	lines[#lines + 1] = S("Harvest market: ", "Chợ Harvest: ") .. hv.note .. S("   (bought ", "   (đã mua ") .. hv.bought .. ")"
	return table.concat(lines, "\n")
end

------------------------------------------------------------------------------
-- master switch / leave / destroy
------------------------------------------------------------------------------
function Events.leave()
	local ts = Events.ts
	if ts.confirmed and ts.mine then
		local def = TURRETS[string.match(ts.key or "", "^(%a+):") or ""]
		if def then Net.fire(def.remote, "leave") end
		ts.confirmed, ts.mine = false, false
	end
end

local function setMaster(on)
	on = on == true
	if on == Core.master then return end
	Core.master = on
	if on then Core.masterAt = now() end
	Log.add("INFO", "Core", on and S("automation ON", "đã bật automation") or S("automation OFF", "đã tắt automation"))
	if on then
		if not tutorialDone() then Log.add("WARN", "Core", S("tutorial not finished: claims and upgrades stay idle", "chưa xong tutorial: nhận thưởng và nâng cấp sẽ chờ")) end
		task.spawn(function() Data.refresh(true) Rewards.claimNow() end)
	else
		Core.setState("Paused")
		pcall(Events.leave)
	end
end
Core.setMaster = setMaster

function Core.Destroy()
	Core.alive, Core.master = false, false
	pcall(Events.leave)
	for _, th in ipairs(Core.threads) do pcall(task.cancel, th) end
	for _, c in ipairs(Core.conns) do pcall(function() c:Disconnect() end) end
	for _, fn in ipairs(Core.cleanups) do pcall(fn) end
	if env.NAF_SMART == Core then env.NAF_SMART = nil end
end

------------------------------------------------------------------------------
-- dashboard texts (pure functions, called by the 1 s UI refresher)
------------------------------------------------------------------------------
local function nextGoal()
	local s, t = World.s, snow()
	local best, bt = nil, math.huge
	local function consider(label, at)
		if type(at) == "number" and at > t and at - t < bt then best, bt = label, at - t end
	end
	consider("Megalodon", s.meg.nextAt) consider("Bloop", s.bloop.nextAt) consider("Bloodmaw", s.bloodmaw.nextAt) consider("Kraken", s.boss.nextAt)
	if s.hv.on then consider("Gobbler", s.hv.bossAt) end
	consider("Pirate", s.pirate.nextAt) consider("Wave Rush", s.wave.nextAt)
	local parts = {}
	if best then parts[#parts + 1] = best .. " " .. S("in", "sau") .. " " .. fmtDur(bt) end
	local st = Rewards.s.contracts
	local top, tr = nil, -1
	for i, c in ipairs(st and st.list or {}) do
		if type(c) == "table" and c.k ~= "wait" then
			local g = tonumber(c.goal) or 0
			local r = g > 0 and (tonumber(c.p) or 0) / g or 0
			if r < 1 and r > tr then top, tr = i, r end
		end
	end
	if top then parts[#parts + 1] = string.format("%s #%d %d%%", S("quest", "quest"), top, math.floor(tr * 100)) end
	return #parts > 0 and table.concat(parts, "  ·  ") or "-"
end

local function dashNow()
	local P, fs = Core.plan, Fishing.s
	local lines = {
		string.format("%s: %s    |    %s: %s", S("State", "Trạng thái"), Core.state, S("Mode", "Chế độ"), Config.Mode),
		string.format("%s: %s%s", S("Activity", "Hoạt động"), tostring(P.owner), (P.reason and P.reason ~= "") and (" (" .. tostring(P.reason) .. ")") or ""),
		S("Next goal: ", "Mục tiêu kế tiếp: ") .. nextGoal(),
	}
	local b = myBase()
	if b then
		lines[#lines + 1] = string.format("%s: %s  %s/%s", S("Net", "Lưới"), tostring(b:GetAttribute("NetState") or "-"), tostring(b:GetAttribute("NetCount") or 0), tostring(b:GetAttribute("NetCap") or 0))
	end
	local mins = math.max((now() - fs.t0) / 60, 0.01)
	lines[#lines + 1] = string.format("%s: %d  (%.1f/min)  ·  %s %d  ·  %s %d  ·  %s %s", S("Fish this session", "Cá phiên này"), fs.fish, fs.fish / mins, S("casts", "ném"), fs.casts, S("reels", "giật"), fs.reels, S("best", "hiếm nhất"), rarityName(fs.best))
	local d = Data.t
	if d then lines[#lines + 1] = string.format("%s: $%s  ·  Rebirth %d  ·  %s %s", S("Cash", "Tiền"), fmtNum(d.Cash), rebirths(), S("total caught", "tổng cá"), fmtNum(d.TotalCaught)) end
	if ST and Skills.s.state then lines[#lines + 1] = string.format("%s: %d  ·  Showcase: %s/s  ·  %s %s", S("Skill points left", "Điểm skill còn"), ST.free(skBundle(Skills.s.state)), fmtNum(d and Cooler.income(d) or 0), S("fish sold", "cá đã bán"), fmtNum(Cooler.s.sold)) end
	lines[#lines + 1] = Rewards.claimedText()
	lines[#lines + 1] = string.format("%s %d · %s %d · %s %d/%d", S("Mini-games", "Mini game"), Mini.s.played, S("pad trips", "chuyến pad"), Collect.s.trips, S("shop buys", "mua cửa hàng"), Market.bm.bought, Market.hv.bought)
	lines[#lines + 1] = string.format("%s %s · %s %d · %s %d", S("Sold", "Đã bán"), fmtNum(Cooler.s.sold), S("upgrades", "nâng cấp"), Upgrades.s.bought, S("remote calls", "lệnh remote"), Net.calls)
	return table.concat(lines, "\n")
end

local function dashModules()
	local names = {}
	for n in pairs(Core.mods) do names[#names + 1] = n end
	table.sort(names)
	local out = {}
	for _, n in ipairs(names) do
		local m = Core.mods[n]
		out[#out + 1] = string.format("%-9s %s%s", n, tostring(m.status), m.errs > 0 and string.format("  (err %d)", m.errs) or "")
	end
	return table.concat(out, "\n")
end

local function hvText()
	local h = World.s.hv
	if not h.on then return S("off", "tắt") end
	local t = snow()
	if tonumber(h.hourEnds) and h.hourEnds > t then return S("HARVEST HOUR, ", "GIỜ VÀNG HARVEST, ") .. fmtDur(h.hourEnds - t) .. S(" left", " còn") end
	if tonumber(h.bossAt) and h.bossAt > t then return S("ON · Gobbler rises in ", "BẬT · Gobbler xuất hiện sau ") .. fmtDur(h.bossAt - t) end
	return S("ON", "BẬT")
end
local function evLine(name, w, extra)
	if w.active then return string.format("%s: %s  (%s %s)%s", name, S("ACTIVE", "ĐANG DIỄN RA"), S("left", "còn"), fmtDur((tonumber(w.ends) or 0) - snow()), extra or "") end
	if tonumber(w.nextAt) then return string.format("%s: %s %s%s", name, S("next in", "tiếp theo sau"), fmtDur(w.nextAt - snow()), extra or "") end
	return name .. ": -" .. (extra or "")
end
local function eventsText()
	local s, ts = World.s, Events.ts
	local function need(c) c = FS and FS[c] if c and c.NeedRebirth and rebirths() < c.NeedRebirth then return "  [Rebirth " .. c.NeedRebirth .. "]" end return "" end
	local out = {
		evLine("Kraken", s.boss, ""),
		"   " .. Events.kr.status,
		evLine("Megalodon", s.meg, need("Megalodon")),
		evLine("Bloop", s.bloop, need("Bloop")),
		evLine("Bloodmaw", s.bloodmaw, need("Bloodmaw")),
		string.format("   %s: %s · %s %d · %s %d · dmg %s", S("Turret", "Turret"), Events.ts.lastStatus, S("shots", "phát"), ts.shots, S("hits", "trúng"), ts.hits, fmtNum(ts.dmg)),
		evLine("Pirate", s.pirate, s.pirate.wave and ("  wave " .. tostring(s.pirate.wave)) or ""),
		"   " .. Events.pr.status,
		string.format("Wave Rush: %s", s.wave.active and S("ACTIVE", "ĐANG DIỄN RA") or (s.wave.rush and S("rush on", "đang rush") or (tonumber(s.wave.nextAt) and (S("next in ", "sau ") .. fmtDur(s.wave.nextAt - snow())) or "-"))),
		string.format("River: %s%s", tostring(s.river.name or "-"), tonumber(s.river.ends) and ("  (" .. fmtDur(s.river.ends - snow()) .. ")") or ""),
		string.format("Halloween: %s", s.hw.on and S("ON", "BẬT") or S("off", "tắt")),
		"Harvest Festival: " .. hvText(),
	}
	if tonumber(s.misc.luckEnds) and s.misc.luckEnds > snow() then out[#out + 1] = S("Server luck ends in ", "Luck server kết thúc sau ") .. fmtDur(s.misc.luckEnds - snow()) end
	return table.concat(out, "\n")
end

local function fishingText()
	local fs = Fishing.s
	local b = myBase()
	local d = Data.t
	local native = d and fsCall("HasPass", d, "AutoThrow") == true
	local lines = {
		string.format("%s: %s", S("Throw loop", "Vòng ném lưới"), Config.AutoThrow and S("ON (macro of the Throw button)", "BẬT (macro nút Throw)") or S("off", "tắt")),
		string.format("%s: %s", S("Game Auto Throw pass", "Pass Auto Throw của game"), native and S("owned (the game throws by itself)", "đã có (game tự ném)") or S("not owned", "chưa có")),
		string.format("%s %d · %s %d · %s %d · %s %d · %s %d", S("casts", "ném"), fs.casts, S("reels", "giật"), fs.reels, S("catches", "mẻ"), fs.catches, S("resolved", "đã xử lý"), fs.resolved, S("throw fails", "ném lỗi"), fs.throwFail),
		string.format("%s %d / %s %d", S("kept", "giữ"), fs.keep, S("to cooler", "vào tủ"), fs.cooler),
	}
	if b then
		local best = tostring(b:GetAttribute("NetBest") or "-")
		lines[#lines + 1] = string.format("NetState %s · %s/%s · NetBest %s", tostring(b:GetAttribute("NetState") or "-"), tostring(b:GetAttribute("NetCount") or 0), tostring(b:GetAttribute("NetCap") or 0), best)
		local reelAt = tonumber(b:GetAttribute("NetReelAt"))
		if reelAt and reelAt > snow() then lines[#lines + 1] = S("Server auto-reel in ", "Server tự giật sau ") .. fmtDur(reelAt - snow()) end
	else
		lines[#lines + 1] = S("Base not found yet.", "Chưa tìm thấy base.")
	end
	return table.concat(lines, "\n")
end

------------------------------------------------------------------------------
-- DeaUI (GitHub)
------------------------------------------------------------------------------
-- DeaUI được tải trực tiếp từ GitHub Raw, không cần đặt DeaUI.lua trong workspace.
-- Cấu hình Source trước khi nạp thư viện để các module/phần mở rộng của DeaUI
-- (nếu có) cũng biết thư mục GitHub tương ứng.
local DEAUI_URL = "https://raw.githubusercontent.com/IDTiK5/Project-Dea/refs/heads/main/DeaUI.lua"

local sourceConfig = {
	Url = DEAUI_URL,
	PreferLocal = false,
	UpdateCache = true,
	Timeout = 15,
}

pcall(function()
	local env = type(getgenv) == "function" and getgenv() or _G
	env.DeaUI_Source = sourceConfig
end)

local httpGet = game and game.HttpGet
assert(type(httpGet) == "function", "[NetAFish] Executor không hỗ trợ game:HttpGet")

local okDownload, deaSource = pcall(function()
	return game:HttpGet(DEAUI_URL, true)
end)
assert(
	okDownload and type(deaSource) == "string" and #deaSource > 1000
		and not string.find(deaSource, "^%s*404"),
	"[NetAFish] Không tải được DeaUI từ GitHub: " .. tostring(deaSource)
)

assert(type(loadstring) == "function", "[NetAFish] Executor không hỗ trợ loadstring")
local compileDea, compileError = loadstring(deaSource, "@DeaUI")
assert(type(compileDea) == "function", "[NetAFish] Lỗi biên dịch DeaUI: " .. tostring(compileError))

local okLibrary, DeaUI = pcall(compileDea)
assert(okLibrary and type(DeaUI) == "table", "[NetAFish] DeaUI không khởi tạo hợp lệ: " .. tostring(DeaUI))
assert(
	type(DeaUI.CreateWindow) == "function" and type(DeaUI.Init) == "function",
	"[NetAFish] Thư viện DeaUI thiếu CreateWindow hoặc Init"
)

------------------------------------------------------------------------------
-- SMART PRESET: one tap switches on the safe bundle. Costly or irreversible choices stay off
-- (rebirth, shuck, skill respec, gear salvage, bait buying).
------------------------------------------------------------------------------
UI.els = {}
local Preset = { snap = nil, on = false }
local PRESET_SET = {
	AutoThrow = true, AutoReel = true, ReelMode = "Full", ReturnToDock = true, AutoResolve = true,
	CoolerMode = "Smart", AutoFuse = true, ProtectMutation = false,
	AutoContracts = true, AutoChallenge = true, AutoPass = true, AutoHalloween = true, AutoDaily = true, AutoGifts = true, AutoSpin = true, AutoIndex = true, AutoMutSets = true,
	AutoKraken = true, AutoTurret = true, TurretMeg = true, TurretBloop = true, TurretBloodmaw = true, AutoPirate = true,
	AutoMini = true, AutoCollect = true, AutoBlackMarket = true, AutoHarvest = true,
	AutoUpgrade = true, AutoNet = true, AutoHelper = true, AutoSpear = true,
	AutoSkills = true, AutoGear = true, AutoPets = true, AutoPotions = true, AutoTackle = true, AutoBoat = true, AutoAscPerks = true,
}
local function uiApply(key, value)
	Config[key] = value
	local el = UI.els[key]
	if el then pcall(function() el:Set(value) end) end
end
function Preset.apply(on)
	if on then
		Preset.snap = {}
		for k in pairs(PRESET_SET) do Preset.snap[k] = Config[k] end
		for k, v in pairs(PRESET_SET) do uiApply(k, v) end
		uiApply("Mode", "Auto")
		setMaster(true)
		if UI.els.__master then pcall(function() UI.els.__master:Set(true) end) end
		Log.add("INFO", "Preset", S("Smart Preset applied, Automation is on", "đã áp dụng Smart Preset, Automation đã bật"))
	else
		for k, v in pairs(Preset.snap or {}) do uiApply(k, v) end
		Preset.snap = nil
		Log.add("INFO", "Preset", S("Smart Preset removed, previous options restored", "đã gỡ Smart Preset, khôi phục lựa chọn trước"))
	end
	Preset.on = on
end
function UI.ask(title, msg)
	if not DeaUI then return false end
	local ok, yes = pcall(DeaUI.Confirm, { Title = title, Message = msg, Confirm = L("Yes", "Có"), Cancel = L("No", "Không") })
	return ok and yes == true
end

local live, hubRef = {}, nil
local function uiSet(obj, text)
	if not obj then return false end
	for _, name in ipairs({ "SetText", "Set", "SetValue" }) do
		local ok = pcall(function() obj[name](obj, text) end)
		if ok then return true end
	end
	return false
end
local function bindLive(obj, fn) live[#live + 1] = { obj = obj, fn = fn, last = nil } end
local function notify(title, msg, kind, secs) if DeaUI then pcall(DeaUI.Notify, title, msg, kind or "info", secs or 3) end end

local function parseIds(text)
	local set, any = {}, false
	for part in string.gmatch(tostring(text or ""), "[^,;%s]+") do set[part] = true any = true end
	return any and set or nil
end
local function parseNumber(text)
	local t = string.lower(tostring(text or "")):gsub("[%s,_$]", "")
	local mult = ({ k = 1e3, m = 1e6, b = 1e9, t = 1e12 })[string.sub(t, -1)]
	if mult then t = string.sub(t, 1, -2) end
	local n = tonumber(t)
	return n and n * (mult or 1) or nil
end

------------------------------------------------------------------------------
-- KIT (v2.3.0): item cards built from plain Instances. They follow the DeaUI theme (Theme tokens through Theme.Bind,
-- a fixed palette when the Theme module is missing) and show the GAME's own art:
--   def.Image -> UIAssets.image(key) -> "rbxassetid://...", else the emoji def.Icon, else the initials of the name.
-- Nothing in here touches the game or the network; every builder is called under pcall so a failure never breaks the rest.
------------------------------------------------------------------------------
local Kit = { Theme = nil, I18n = nil, ready = false, roots = {}, warned = {}, UIA = nil }
Kit.FALLBACK = {
	Base = Color3.fromRGB(18, 18, 22), Panel = Color3.fromRGB(24, 24, 29), Raised = Color3.fromRGB(30, 30, 36),
	Field = Color3.fromRGB(37, 37, 44), Hover = Color3.fromRGB(44, 44, 52), Line = Color3.fromRGB(52, 52, 60),
	LineStrong = Color3.fromRGB(72, 72, 82), Text = Color3.fromRGB(236, 236, 241), Muted = Color3.fromRGB(166, 166, 176),
	Faint = Color3.fromRGB(120, 120, 130), Accent = Color3.fromRGB(229, 36, 59), AccentSoft = Color3.fromRGB(70, 24, 32),
	Danger = Color3.fromRGB(235, 87, 87), Success = Color3.fromRGB(76, 195, 120), Warning = Color3.fromRGB(240, 180, 60),
	Info = Color3.fromRGB(80, 160, 240),
}
Kit.Font = Font.fromEnum(Enum.Font.Gotham)
Kit.FontMedium = Font.fromEnum(Enum.Font.GothamMedium)
Kit.FontBold = Font.fromEnum(Enum.Font.GothamBold)

function Kit.warn(key, msg)
	if Kit.warned[key] then return end
	Kit.warned[key] = true
	Log.add("WARN", "Kit", tostring(key) .. ": " .. tostring(msg))
end

function Kit.init()
	if Kit.ready then return end
	Kit.ready = true
	if type(DeaUI.Import) ~= "function" then
		Kit.warn("init", "DeaUI.Import is missing, fallback palette")
		return
	end
	local okTheme, themeModule = pcall(DeaUI.Import, "Theme/Theme")
	if okTheme and type(themeModule) == "table" then
		Kit.Theme = themeModule
		Kit.Font = themeModule.Font or Kit.Font
		Kit.FontMedium = themeModule.FontMedium or Kit.FontMedium
		Kit.FontBold = themeModule.FontBold or Kit.FontBold
	else
		Kit.warn("init", "Theme module unavailable, fallback palette")
	end
	local okLang, langModule = pcall(DeaUI.Import, "Core/I18n")
	if okLang and type(langModule) == "table" then Kit.I18n = langModule end
end

function Kit.color(token)
	if Kit.Theme and type(Kit.Theme.Get) == "function" then
		local ok, color = pcall(Kit.Theme.Get, token)
		if ok and typeof(color) == "Color3" then return color end
	end
	return Kit.FALLBACK[token] or Color3.fromRGB(255, 0, 255)
end

-- set the colour now and keep it bound to the theme token (a later bind of the same property replaces the earlier one)
function Kit.bind(inst, prop, token)
	inst[prop] = Kit.color(token)
	if Kit.Theme and type(Kit.Theme.Bind) == "function" then pcall(Kit.Theme.Bind, inst, prop, token, true) end
end

-- set a fixed colour (rarity, item colour) and drop the theme binding so a theme change does not overwrite it
function Kit.direct(inst, prop, color)
	if Kit.Theme and type(Kit.Theme.Unbind) == "function" then pcall(Kit.Theme.Unbind, inst, prop) end
	inst[prop] = color
end

function Kit.setText(label, value)
	if type(value) == "table" and Kit.I18n and type(Kit.I18n.Bind) == "function" then
		if pcall(Kit.I18n.Bind, label, "Text", value) then return end
	end
	if type(value) == "table" then value = S(value.en or "", value.vi or value.en or "") end
	label.Text = tostring(value)
end

local KIT_FONT = { regular = "Font", medium = "FontMedium", bold = "FontBold" }
local KIT_SPECIAL = { Corner = true, Stroke = true, Padding = true, Bind = true, List = true, Text = true, Font = true }

-- the DeaUI font that is current now (Theme.Font can change at runtime), else the built-in default
function Kit.face(kind)
	local key = KIT_FONT[kind or "regular"] or "Font"
	local face = Kit.Theme and Kit.Theme[key]
	if typeof(face) == "Font" then return face end
	return Kit[key]
end

-- quick Instance builder. Special props: Corner, Stroke {Color, Thickness}, Padding {t,r,b,l}, Bind {prop = token}, List {Dir, Gap, Wrap}, Text, Font
function Kit.New(class, props, parent)
	props = props or {}
	local inst = Instance.new(class)
	local isText = inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")
	if inst:IsA("GuiObject") then inst.BorderSizePixel = 0 end
	if isText then
		inst.BackgroundTransparency = 1
		inst.FontFace = Kit.face("regular")
		inst.TextSize = 13
		inst.TextXAlignment = Enum.TextXAlignment.Left
		Kit.bind(inst, "TextColor3", "Text")
		if inst:IsA("TextButton") then inst.AutoButtonColor = false end
	elseif inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
		inst.BackgroundTransparency = 1
	end
	for key, value in pairs(props) do
		if not KIT_SPECIAL[key] then
			local ok, err = pcall(function() inst[key] = value end)
			if not ok then Kit.warn(class .. "." .. tostring(key), err) end
		end
	end
	if props.Font then inst.FontFace = Kit.face(props.Font) end
	if props.Corner then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, props.Corner)
		corner.Parent = inst
	end
	if props.Stroke then
		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Thickness = props.Stroke.Thickness or 1
		if typeof(props.Stroke.Color) == "Color3" then stroke.Color = props.Stroke.Color else Kit.bind(stroke, "Color", props.Stroke.Color or "Line") end
		stroke.Parent = inst
	end
	if props.Padding then
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, props.Padding[1] or 0)
		pad.PaddingRight = UDim.new(0, props.Padding[2] or 0)
		pad.PaddingBottom = UDim.new(0, props.Padding[3] or 0)
		pad.PaddingLeft = UDim.new(0, props.Padding[4] or 0)
		pad.Parent = inst
	end
	if props.List then
		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.FillDirection = props.List.Dir == "X" and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
		layout.Padding = UDim.new(0, props.List.Gap or 0)
		if props.List.Wrap then layout.Wraps = true end
		layout.Parent = inst
	end
	if props.Bind then
		for prop, token in pairs(props.Bind) do Kit.bind(inst, prop, token) end
	end
	if props.Text ~= nil and isText then Kit.setText(inst, props.Text) end
	if parent then
		if inst:IsA("GuiObject") and props.ZIndex == nil and parent:IsA("GuiObject") then inst.ZIndex = parent.ZIndex + 1 end
		inst.Parent = parent
	end
	return inst
end

-- ---- game art ------------------------------------------------------------------------------------------------------
function Kit.assets()
	if Kit.UIA == nil then
		Kit.UIA = false
		local node = RS:FindFirstChild("UIAssets")
		if node then
			local ok, mod = pcall(require, node)
			if ok and type(mod) == "table" then Kit.UIA = mod end
		end
	end
	return Kit.UIA or nil
end

-- UIAssets key (or a full asset string) -> image string, or nil when the game has no art for it
function Kit.resolveImage(key)
	if type(key) ~= "string" or key == "" then return nil end
	if string.find(key, "^rbxassetid://") or string.find(key, "^rbxthumb://") or string.find(key, "^https?://") then return key end
	local mod = Kit.assets()
	if mod and type(mod.image) == "function" then
		local ok, img = pcall(mod.image, key)
		if ok and type(img) == "string" and img ~= "" then return img end
	end
	return nil
end

function Kit.initials(name)
	name = tostring(name or "?")
	local a, b = string.match(name, "^(%a)%a*[%s%-_']+(%a)")
	if a then return string.upper(a .. b) end
	local clean = string.gsub(name, "[^%w]", "")
	if clean == "" then return "?" end
	return string.upper(string.sub(clean, 1, 2))
end

-- icon well: the game's image, else an emoji, else initials tinted with the item colour. :Set(item) repaints it
function Kit.icon(parent, props)
	props = props or {}
	local w, h = props.W or 84, props.H or 64
	local well = Kit.New("Frame", {
		Position = props.Position, Size = UDim2.fromOffset(w, h), Corner = props.Corner or 6, ClipsDescendants = true,
		LayoutOrder = props.Order or 0, Bind = { BackgroundColor3 = "Field" }, Stroke = { Color = "Line" },
	}, parent)
	local stroke = well:FindFirstChildOfClass("UIStroke")
	local imgSize = props.Img or 46
	local img = Kit.New("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(imgSize, imgSize),
		ScaleType = Enum.ScaleType.Fit, Visible = false,
	}, well)
	local glyphSize = props.Glyph or 28
	local glyph = Kit.New("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -8, 0, glyphSize + 12),
		TextSize = glyphSize, TextXAlignment = Enum.TextXAlignment.Center, Font = "bold", Visible = false,
	}, well)
	local ctl = { Frame = well, Stroke = stroke, Img = img, Glyph = glyph }
	function ctl.Set(item)
		local image = Kit.resolveImage(item.image)
		local dim = item.dim == true
		if image then
			img.Image = image
			img.ImageTransparency = dim and 0.55 or 0
			img.Visible, glyph.Visible = true, false
		else
			img.Visible = false
			glyph.Visible = true
			local emoji = (type(item.emoji) == "string" and item.emoji ~= "") and item.emoji or nil
			if emoji then
				glyph.Text = emoji
				glyph.TextSize = glyphSize
				glyph.TextTransparency = dim and 0.55 or 0
				Kit.bind(glyph, "TextColor3", "Text")
			else
				glyph.Text = tostring(item.initials or Kit.initials(item.name))
				glyph.TextSize = math.floor(glyphSize * 0.72)
				glyph.TextTransparency = dim and 0.4 or 0
				if typeof(item.color) == "Color3" then Kit.direct(glyph, "TextColor3", item.color) else Kit.bind(glyph, "TextColor3", "Muted") end
			end
		end
		if typeof(item.color) == "Color3" then
			Kit.direct(stroke, "Color", item.color)
			stroke.Thickness = 1.5
		else
			Kit.bind(stroke, "Color", "Line")
			stroke.Thickness = 1
		end
	end
	return ctl
end

-- ---- small parts -----------------------------------------------------------------------------------------------------
local KIT_CHIP = { success = "Success", warn = "Warning", error = "Danger", info = "Info", accent = "Accent", muted = "Muted" }
local KIT_STROKE = { next = "Accent", ok = "Success", warn = "Warning", info = "Info", bad = "Danger" }
local KIT_META = { ok = "Success", warn = "Warning", bad = "Danger", accent = "Accent" }

function Kit.chip(parent, text, kind, order)
	local token = KIT_CHIP[kind or "muted"] or "Muted"
	local chip = Kit.New("Frame", {
		Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, Corner = 10, LayoutOrder = order or 0,
		Bind = { BackgroundColor3 = "Raised" }, Stroke = { Color = "Line" },
	}, parent)
	local label = Kit.New("TextLabel", {
		Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, TextSize = 11, Font = "medium",
		TextXAlignment = Enum.TextXAlignment.Center, Padding = { 0, 8, 0, 8 }, Bind = { TextColor3 = token }, Text = text,
	}, chip)
	return chip, label
end

-- two column key / value list. control.Set({ {label, value}, ... })
function Kit.stats(parent, order)
	local frame = Kit.New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order }, parent)
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.5, -6, 0, 20)
	grid.CellPadding = UDim2.fromOffset(12, 2)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = frame
	local control = { Frame = frame }
	function control.Set(rows)
		for _, child in ipairs(frame:GetChildren()) do
			if child:IsA("Frame") then child:Destroy() end
		end
		for index, row in ipairs(rows) do
			local cell = Kit.New("Frame", { BackgroundTransparency = 1, LayoutOrder = index }, frame)
			Kit.New("TextLabel", { Size = UDim2.new(0.5, 0, 1, 0), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Bind = { TextColor3 = "Muted" }, Text = tostring(row[1]) }, cell)
			Kit.New("TextLabel", {
				Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.5, 1), TextSize = 12, Font = "medium",
				TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Text = tostring(row[2]),
			}, cell)
		end
	end
	return control
end

-- ---- one card ------------------------------------------------------------------------------------------------------------
local function kitSig(item)
	local c = item.color
	return table.concat({
		tostring(item.name), tostring(item.image), tostring(item.emoji), tostring(item.initials), tostring(item.badge), tostring(item.meta),
		tostring(item.state), tostring(item.metaKind), tostring(type(item.progress) == "number" and math.floor(item.progress * 100 + 0.5) or "-"), tostring(item.dim),
		typeof(c) == "Color3" and (math.floor(c.R * 255) .. "," .. math.floor(c.G * 255) .. "," .. math.floor(c.B * 255)) or "-",
	}, "\1")
end

-- card: icon well (badge top-left), progress bar, name (2 lines), one meta line. A click opens the detail dialog.
function Kit.card(holder, cw, ch, index, onClick)
	local ref = { item = nil, sig = nil }
	local frame = Kit.New("Frame", { LayoutOrder = index, Corner = 8, Bind = { BackgroundColor3 = "Raised" }, Stroke = { Color = "Line" } }, holder)
	ref.Frame = frame
	ref.stroke = frame:FindFirstChildOfClass("UIStroke")
	ref.icon = Kit.icon(frame, { Position = UDim2.fromOffset(6, 6), W = cw - 12, H = 64, Img = 46, Glyph = 28 })
	ref.badge = Kit.New("TextLabel", {
		Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(0, 15), AutomaticSize = Enum.AutomaticSize.X, TextSize = 10, Font = "medium",
		Corner = 7, BackgroundTransparency = 0.15, TextXAlignment = Enum.TextXAlignment.Center, Padding = { 0, 5, 0, 5 }, Visible = false,
		Bind = { BackgroundColor3 = "Base", TextColor3 = "Text" },
	}, ref.icon.Frame)
	ref.badge.ZIndex = ref.icon.Frame.ZIndex + 4
	ref.barBack = Kit.New("Frame", { Position = UDim2.fromOffset(6, 74), Size = UDim2.fromOffset(cw - 12, 3), Corner = 2, Visible = false, Bind = { BackgroundColor3 = "Field" } }, frame)
	ref.barFill = Kit.New("Frame", { Size = UDim2.fromScale(0, 1), Corner = 2, Bind = { BackgroundColor3 = "Accent" } }, ref.barBack)
	ref.name = Kit.New("TextLabel", {
		Position = UDim2.fromOffset(6, 80), Size = UDim2.fromOffset(cw - 12, 28), TextSize = 11, Font = "medium", TextWrapped = true,
		TextTruncate = Enum.TextTruncate.AtEnd, TextYAlignment = Enum.TextYAlignment.Top,
	}, frame)
	ref.meta = Kit.New("TextLabel", { Position = UDim2.fromOffset(6, ch - 20), Size = UDim2.fromOffset(cw - 12, 14), TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd, Bind = { TextColor3 = "Muted" } }, frame)
	ref.hit = Kit.New("TextButton", { Size = UDim2.fromScale(1, 1), Text = "" }, frame)
	ref.hit.ZIndex = frame.ZIndex + 10
	ref.hit.Activated:Connect(function()
		if Core.alive and onClick and ref.item then onClick(ref.item) end
	end)
	ref.hit.MouseEnter:Connect(function() frame.BackgroundColor3 = Kit.color("Hover") end)
	ref.hit.MouseLeave:Connect(function() frame.BackgroundColor3 = Kit.color("Raised") end)

	function ref:Apply(item)
		self.item = item
		local sig = kitSig(item)
		if sig == self.sig then return end
		self.sig = sig
		self.icon.Set(item)
		if item.badge ~= nil and tostring(item.badge) ~= "" then
			self.badge.Text = tostring(item.badge)
			self.badge.Visible = true
		else
			self.badge.Visible = false
		end
		if type(item.progress) == "number" then
			self.barBack.Visible = true
			self.barFill.Size = UDim2.fromScale(clamp(item.progress, 0, 1), 1)
			Kit.bind(self.barFill, "BackgroundColor3", item.state == "ok" and "Success" or "Accent")
		else
			self.barBack.Visible = false
		end
		self.name.Text = tostring(item.name or "?")
		self.name.TextTransparency = item.dim == true and 0.4 or 0
		self.meta.Text = tostring(item.meta or "")
		Kit.bind(self.meta, "TextColor3", KIT_META[item.metaKind or ""] or "Muted")
		local token = KIT_STROKE[item.state or ""]
		Kit.bind(self.stroke, "Color", token or "Line")
		self.stroke.Thickness = token and 1.5 or 1
	end
	return ref
end

-- keyed pool of cards: only cards whose content changed are repainted, missing keys are destroyed
function Kit.grid(parent, opts)
	opts = opts or {}
	local cw, ch = opts.CellW or 96, opts.CellH or 132
	local holder = Kit.New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = opts.Order or 0 }, parent)
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.fromOffset(cw, ch)
	layout.CellPadding = UDim2.fromOffset(8, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = holder
	local ctl = { Frame = holder, cards = {}, n = 0 }
	function ctl:Set(items)
		local seen = {}
		for i, item in ipairs(items) do
			local key = tostring(item.key or i)
			local card = self.cards[key]
			if not card then
				card = Kit.card(holder, cw, ch, i, opts.OnClick)
				self.cards[key] = card
			end
			card.Frame.LayoutOrder = i
			card:Apply(item)
			seen[key] = true
		end
		for key, card in pairs(self.cards) do
			if not seen[key] then
				card.Frame:Destroy()
				self.cards[key] = nil
			end
		end
		self.n = #items
		holder.Visible = self.n > 0
	end
	return ctl
end

-- detail dialog of a card (DeaUI.Dialog with a custom body): big icon, name, chips, description, key / value rows
function Kit.detail(item)
	if not Core.alive or type(item) ~= "table" or type(DeaUI.Dialog) ~= "function" then return end
	local ok, err = pcall(DeaUI.Dialog, {
		Title = tostring(item.name or "?"), Width = 380, DismissOnBackdrop = true,
		Actions = { { Text = L("Close", "Đóng"), Variant = "Ghost" } },
		Build = function(body)
			local head = Kit.New("Frame", { Size = UDim2.new(1, 0, 0, 72), BackgroundTransparency = 1, LayoutOrder = 1 }, body)
			local icon = Kit.icon(head, { W = 72, H = 72, Img = 54, Glyph = 34 })
			icon.Set(item)
			local info = Kit.New("Frame", { Position = UDim2.fromOffset(84, 0), Size = UDim2.new(1, -84, 1, 0), BackgroundTransparency = 1, List = { Dir = "Y", Gap = 4 } }, head)
			Kit.New("TextLabel", { Size = UDim2.new(1, 0, 0, 20), TextSize = 16, Font = "bold", TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1, Text = tostring(item.name or "?") }, info)
			if item.sub and tostring(item.sub) ~= "" then
				Kit.New("TextLabel", { Size = UDim2.new(1, 0, 0, 16), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2, Bind = { TextColor3 = "Muted" }, Text = tostring(item.sub) }, info)
			end
			local chips = Kit.New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 3, List = { Dir = "X", Gap = 6, Wrap = true } }, info)
			if item.badge and tostring(item.badge) ~= "" then Kit.chip(chips, tostring(item.badge), "accent", 1) end
			if item.meta and tostring(item.meta) ~= "" then
				Kit.chip(chips, tostring(item.meta), item.metaKind == "ok" and "success" or item.metaKind == "warn" and "warn" or item.metaKind == "bad" and "error" or "muted", 2)
			end
			if item.desc and tostring(item.desc) ~= "" then
				Kit.New("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextSize = 13, TextWrapped = true, LayoutOrder = 2, Bind = { TextColor3 = "Muted" }, Text = tostring(item.desc) }, body)
			end
			if type(item.rows) == "table" and #item.rows > 0 then
				Kit.stats(body, 3).Set(item.rows)
			end
		end,
	})
	if not ok then Kit.warn("detail", err) end
end

-- a Block that holds a chip row, an optional note, and a grid of cards. panel:Set({ chips = {{text, kind}}, items = {...}, empty = "...", note = "..." })
function Kit.panel(group, opts)
	local content = group:Block({ Title = opts.Title, Description = opts.Description })
	local root = Kit.New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, List = { Dir = "Y", Gap = 8 } }, content)
	local chipRow = Kit.New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Visible = false, List = { Dir = "X", Gap = 6, Wrap = true } }, root)
	local note = Kit.New("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 12, LayoutOrder = 2, Visible = false,
		Bind = { TextColor3 = "Muted" }, Text = "",
	}, root)
	local grid = Kit.grid(root, { Order = 3, CellW = opts.CellW, CellH = opts.CellH, OnClick = Kit.detail })
	local panel = { Root = root, Grid = grid, chipsSig = nil }
	function panel:Set(model)
		model = model or {}
		local chips = model.chips or {}
		local parts = {}
		for _, c in ipairs(chips) do parts[#parts + 1] = tostring(c[1]) .. "\1" .. tostring(c[2]) end
		local sig = table.concat(parts, "\2")
		if sig ~= self.chipsSig then
			self.chipsSig = sig
			for _, child in ipairs(chipRow:GetChildren()) do
				if child:IsA("Frame") then child:Destroy() end
			end
			for i, c in ipairs(chips) do Kit.chip(chipRow, tostring(c[1]), c[2], i) end
			chipRow.Visible = #chips > 0
		end
		local items = model.items or {}
		grid:Set(items)
		local msg = (#items == 0) and (model.empty or "") or (model.note or "")
		if note.Text ~= msg then note.Text = msg end
		note.Visible = msg ~= ""
	end
	Kit.roots[#Kit.roots + 1] = root
	return panel
end

-- a Block with a row of stat tiles (big value over a small label). tiles:Set({ {label, value, kind}, ... })
function Kit.tiles(group, opts)
	local content = group:Block({ Title = opts.Title, Description = opts.Description })
	local root = Kit.New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, content)
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.25, -6, 0, 52)
	grid.CellPadding = UDim2.fromOffset(8, 8)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = root
	local cells = {}
	for i = 1, opts.Count or 4 do
		local f = Kit.New("Frame", { LayoutOrder = i, Corner = 8, Bind = { BackgroundColor3 = "Raised" }, Stroke = { Color = "Line" } }, root)
		local value = Kit.New("TextLabel", { Position = UDim2.fromOffset(10, 7), Size = UDim2.new(1, -20, 0, 22), TextSize = 17, Font = "bold", TextTruncate = Enum.TextTruncate.AtEnd, Text = "-" }, f)
		local label = Kit.New("TextLabel", { Position = UDim2.fromOffset(10, 30), Size = UDim2.new(1, -20, 0, 14), TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, Bind = { TextColor3 = "Muted" }, Text = "" }, f)
		cells[i] = { value = value, label = label, sig = nil }
	end
	local ctl = { Root = root }
	function ctl:Set(list)
		for i, c in ipairs(cells) do
			local e = list[i]
			if e then
				local sig = tostring(e[1]) .. "\1" .. tostring(e[2]) .. "\1" .. tostring(e[3])
				if sig ~= c.sig then
					c.sig = sig
					c.label.Text = tostring(e[1])
					c.value.Text = tostring(e[2])
					Kit.bind(c.value, "TextColor3", KIT_META[e[3] or ""] or "Text")
				end
			end
		end
	end
	Kit.roots[#Kit.roots + 1] = root
	return ctl
end

function Kit.destroy()
	for _, r in ipairs(Kit.roots) do pcall(function() r:Destroy() end) end
	Kit.roots = {}
end
Core.onDestroy(Kit.destroy)

------------------------------------------------------------------------------
-- CARDS (v2.3.0): adapters that turn data the modules ALREADY cache into card models. They only read Data.t, the module
-- states and the game's own definition tables: no remote call, no planner call, nothing that can change the game.
------------------------------------------------------------------------------
local Cards = { list = {}, last = 0, dirty = true, lang = nil }
Data.onChange(function() Cards.dirty = true end)

local function cardsNoData()
	return S("No data yet. Switch Automation on (Monitor mode only reads) to load it.", "Chưa có dữ liệu. Bật Automation (chế độ Theo dõi chỉ đọc) để tải.")
end
local function rarityColor(r)
	local t = FS and FS.Rarities and FS.Rarities[tonumber(r) or 0]
	return (t and typeof(t.Color) == "Color3") and t.Color or nil
end
local function whole(v) return math.floor(tonumber(v) or 0) end
local function validCost(c)
	c = tonumber(c)
	if c and c > 0 and c < math.huge then return c end
	return nil
end
local function money(n) return "$" .. fmtNum(n) end

-- one upgrade-like card (Upgrades, Fisherman, Spear Gun, Boat upgrades). flags: prefix, next, locked, lockText, sub
function Cards.upgradeItem(u, lv, max, cost, flags)
	local maxed = max > 0 and lv >= max
	local locked = flags.locked == true and not maxed
	local state = maxed and "ok" or (flags.next and "next") or (locked and "locked") or "normal"
	local meta, metaKind
	if maxed then
		meta, metaKind = S("MAX", "TỐI ĐA"), "ok"
	elseif locked then
		meta, metaKind = flags.lockText or S("locked", "đang khóa"), "warn"
	elseif cost then
		meta = money(cost)
	else
		meta = "-"
	end
	local rows = { { S("Level", "Cấp"), max > 0 and (lv .. "/" .. max) or tostring(lv) } }
	if cost and not maxed then rows[#rows + 1] = { S("Next cost", "Giá kế tiếp"), money(cost) } end
	if flags.next then rows[#rows + 1] = { S("Plan", "Kế hoạch"), S("bought next", "mua kế tiếp") } end
	return {
		key = tostring(flags.prefix) .. tostring(u.Id), name = tostring(u.Name or u.Id), image = u.Image, emoji = u.Icon,
		badge = max > 0 and (lv .. "/" .. max) or ("Lv " .. lv), meta = meta, metaKind = metaKind, state = state,
		progress = max > 0 and (lv / max) or nil, dim = locked and lv == 0, desc = u.Desc, rows = rows, sub = flags.sub,
	}
end

local function nextPlanKey()
	local plan = Upgrades.s.plan or {}
	local first = plan[1]
	return first and (tostring(first.kind) .. ":" .. tostring(first.id)) or nil
end

-- Upgrades of one tab (Fishing / Market): the game's own icons, level bar, price of the next level
function Cards.upgrades(tab)
	return function()
		local d = Data.t
		if not FS or not FS.Upgrades or not d then return { items = {}, empty = cardsNoData() } end
		local nextKey = nextPlanKey()
		local items, got, total = {}, 0, 0
		for _, u in ipairs(FS.Upgrades) do
			if not u.Hidden and (u.Tab or "Fishing") == tab then
				local lv = whole(type(d.Upgrades) == "table" and d.Upgrades[u.Id])
				local max = whole(u.Max)
				local cost = lv < max and validCost(fsCall("UpgradeCost", u.Id, lv)) or nil
				local locked = lv < max and fsCall("UpgradeLevelOk", d, u, lv + 1) == false
				items[#items + 1] = Cards.upgradeItem(u, lv, max, cost, { prefix = "u:", next = nextKey == ("Upgrade:" .. tostring(u.Id)), locked = locked, sub = tab })
				got, total = got + lv, total + max
			end
		end
		return { items = items, chips = { { string.format("%s %d/%d", S("levels", "cấp"), got, total), "muted" } } }
	end
end

-- net tiers: owned / in use / next / locked
function Cards.nets()
	local d = Data.t
	if not FS or not FS.Nets or not d then return { items = {}, empty = cardsNoData() } end
	local tier = whole(d.NetTier)
	if tier < 1 then tier = 1 end
	local items = {}
	for i, nt in ipairs(FS.Nets) do
		local owned, cur, isNext = i <= tier, i == tier, i == tier + 1
		local rbOk = fsCall("NetRebirthOk", d, i) ~= false
		local meta, metaKind
		if cur then meta, metaKind = S("In use", "Đang dùng"), "ok"
		elseif owned then meta = S("Owned", "Đã có")
		elseif not rbOk then meta, metaKind = S("Needs rebirth", "Cần rebirth"), "warn"
		else meta = money(nt.Cost) end
		items[#items + 1] = {
			key = "n:" .. i, name = tostring(nt.Name or ("Net " .. i)), initials = tostring(i), color = typeof(nt.Color) == "Color3" and nt.Color or nil,
			badge = cur and "T" .. i or nil, meta = meta, metaKind = metaKind,
			state = cur and "ok" or ((isNext and rbOk) and "next") or ((not owned) and "locked") or "normal", dim = (not owned) and not isNext,
			sub = S("Net tier ", "Lưới bậc ") .. i,
			rows = {
				{ S("Capacity", "Sức chứa"), tostring(nt.Capacity or "-") }, { S("Reach", "Tầm với"), tostring(nt.Reach or "-") },
				{ S("Luck", "May mắn"), "x" .. tostring(nt.Luck or "-") }, { S("Best rarity", "Độ hiếm tối đa"), rarityName(nt.MaxRarity) },
				{ S("Price", "Giá"), money(nt.Cost) },
			},
		}
	end
	return { items = items, chips = { { string.format("%s %d/%d", S("tier", "bậc"), tier, #FS.Nets), "accent" } } }
end

-- Fisherman / Spear Gun upgrades
function Cards.crew(kind)
	return function()
		local d = Data.t
		local root = FS and FS[kind]
		if not d or not root or not root.Upgrades then return { items = {}, empty = cardsNoData() } end
		local map = type(d[kind]) == "table" and d[kind] or {}
		local nextKey = nextPlanKey()
		local costFn = kind == "Helper" and "HelperCost" or "SpearCost"
		local items = {}
		for _, u in ipairs(root.Upgrades) do
			local lv, max = whole(map[u.Id]), whole(u.Max)
			local cost = lv < max and validCost(fsCall(costFn, u.Id, lv)) or nil
			local locked = kind == "Helper" and lv < max and fsCall("HelperLevelOk", d, u, lv + 1) == false
			items[#items + 1] = Cards.upgradeItem(u, lv, max, cost, { prefix = kind .. ":", next = nextKey == (kind .. ":" .. tostring(u.Id)), locked = locked })
		end
		return { items = items }
	end
end

-- Skill tree: one panel per branch, cards are the nodes (art from UIAssets Skill_<Id>, emoji fallback like the game's menu)
local function nodeEffect(node, lv)
	if type(node.Text) ~= "string" or type(node.Fx) ~= "table" or count(node.Fx) ~= 1 then return nil end
	local per
	for _, v in pairs(node.Fx) do per = tonumber(v) end
	if not per then return nil end
	local total = per * math.max(lv, 1)
	local shown = node.Pct and string.format("%.0f%%", total * 100) or string.format("%g", total)
	local ok, txt = pcall(string.format, node.Text, shown)
	return ok and txt or nil
end
function Cards.skills(branch)
	return function()
		if not ST then return { items = {}, empty = S("The SkillTree module could not be loaded.", "Không nạp được module SkillTree.") } end
		local st = Skills.s.state
		if not st then return { items = {}, empty = S("No skill data yet (needs Rebirth 1+ and Automation on).", "Chưa có dữ liệu skill (cần Rebirth 1+ và bật Automation).") } end
		local bundle = skBundle(st)
		local nextNode = Skills.s.nextNode
		local items = {}
		for _, node in ipairs(ST.ByBranch[branch.Id] or {}) do
			local lv = whole(ST.level(bundle, node.Id))
			local max = math.max(1, whole(node.Max))
			local okc, can = pcall(ST.canBuy, bundle, node.Id)
			can = okc and can == true
			local maxed = lv >= max
			local isNext = nextNode ~= nil and nextNode.Id == node.Id
			local tag = node.Capstone and S("Capstone", "Đỉnh nhánh") or node.Ability and S("Ability", "Kỹ năng chủ động") or node.Legacy and S("Legacy", "Bản cũ") or S("Passive", "Bị động")
			local rows = { { S("Level", "Cấp"), lv .. "/" .. max }, { S("Cost per level", "Điểm mỗi cấp"), tostring(node.Cost or "-") } }
			if tonumber(node.Req) and node.Req > 0 then rows[#rows + 1] = { S("Needs", "Yêu cầu"), tostring(node.Req) .. " " .. S("pts in branch", "điểm trong nhánh") } end
			items[#items + 1] = {
				key = "s:" .. tostring(node.Id), name = tostring(node.Name or node.Id), image = node.Image or ("Skill_" .. tostring(node.Id)), emoji = node.Icon,
				badge = lv .. "/" .. max, progress = lv / max, state = maxed and "ok" or (isNext and "next") or ((lv == 0 and not can) and "locked") or "normal",
				dim = lv == 0 and not can, meta = maxed and S("MAX", "TỐI ĐA") or ((node.Capstone and "★ " or "") .. tostring(node.Cost or "?") .. " " .. S("pts", "điểm")),
				metaKind = maxed and "ok" or nil, sub = tag .. " · " .. tostring(branch.Name or branch.Id), desc = nodeEffect(node, lv), rows = rows,
			}
		end
		local spent = whole(ST.spentIn(bundle, branch.Id))
		local free = whole(ST.free(bundle))
		return { items = items, chips = { { string.format("%s %d", S("used", "đã dùng"), spent), "accent" }, { string.format("%s %d", S("points left", "điểm còn"), free), free > 0 and "success" or "muted" } } }
	end
end

-- Gear: the six slots (what is worn) and the bag
local function gearBonus(t, l)
	local ok, v = pcall(GD.PieceBonus, t, l)
	return ok and tonumber(v) or 0
end
local function gearReady()
	if not GD then return S("GearData could not be loaded.", "Không nạp được GearData.") end
	if rebirths() < (GD.UnlockRebirth or 9) then return S("Gear unlocks at Rebirth 9.", "Gear mở ở Rebirth 9.") end
	if not Gear.s.state then return S("No gear data yet (needs Automation on).", "Chưa có dữ liệu gear (cần bật Automation).") end
	return nil
end
function Cards.gearSlots()
	local why = gearReady()
	if why then return { items = {}, empty = why } end
	local st = Gear.s.state
	local byUid = {}
	for _, it in ipairs(st.Inv or {}) do byUid[it.u] = it end
	local items = {}
	for _, slot in ipairs(GD.Slots or {}) do
		local uid = type(st.Eq) == "table" and st.Eq[slot.Id] or nil
		local it = uid ~= nil and byUid[uid] or nil
		local tier = it and GD.Tiers and GD.Tiers[it.t] or nil
		local lv = it and math.max(1, whole(it.l)) or nil
		local bonus = it and gearBonus(it.t, lv) or nil
		items[#items + 1] = {
			key = "gs:" .. tostring(slot.Id), name = tostring(slot.Name or slot.Id), image = slot.Image, emoji = slot.Icon,
			color = typeof(slot.Color) == "Color3" and slot.Color or nil, badge = it and ("Lv " .. lv) or nil,
			meta = it and string.format("T%d · +%.1f%%", whole(it.t), bonus * 100) or S("empty", "trống"), metaKind = it and "ok" or "warn",
			state = it and "ok" or "normal", dim = it == nil, progress = it and (lv / (GD.MaxLevel or 10)) or nil,
			sub = S("Slot", "Ô") .. " · " .. tostring(slot.StatName or slot.Stat or "-"),
			rows = it and { { S("Tier", "Bậc"), tostring(tier and tier.Name or it.t) }, { S("Level", "Cấp"), lv .. "/" .. (GD.MaxLevel or 10) }, { S("Bonus", "Thưởng"), string.format("+%.1f%%", bonus * 100) }, { S("Stat", "Chỉ số"), tostring(slot.StatName or slot.Stat or "-") } }
				or { { S("Stat", "Chỉ số"), tostring(slot.StatName or slot.Stat or "-") } },
		}
	end
	local mat = st.Mat or {}
	return { items = items, chips = { { "Scrap " .. fmtNum(mat.Scrap), "muted" }, { "Doub " .. fmtNum(mat.Doub), "muted" }, { "Stone " .. fmtNum(mat.Stone), "muted" } } }
end
function Cards.gearBag()
	local why = gearReady()
	if why then return { items = {}, empty = why } end
	local st = Gear.s.state
	local worn = {}
	for _, uid in pairs(type(st.Eq) == "table" and st.Eq or {}) do worn[uid] = true end
	local list = {}
	for _, it in ipairs(st.Inv or {}) do
		list[#list + 1] = { it = it, score = gearBonus(it.t, math.max(1, whole(it.l))) }
	end
	table.sort(list, function(a, b) return a.score > b.score end)
	local items = {}
	for _, e in ipairs(list) do
		local it = e.it
		local slot = GD.SlotById and GD.SlotById[it.s] or {}
		local tier = GD.Tiers and GD.Tiers[it.t] or {}
		local lv = math.max(1, whole(it.l))
		items[#items + 1] = {
			key = "gb:" .. tostring(it.u), name = tostring(slot.Name or it.s) .. " " .. tostring(tier.Name or ("T" .. whole(it.t))), image = slot.Image, emoji = slot.Icon,
			color = rarityColor(tier.Rarity), badge = "Lv " .. lv, meta = worn[it.u] and S("worn", "đang mặc") or string.format("+%.1f%%", e.score * 100), metaKind = worn[it.u] and "ok" or nil,
			state = worn[it.u] and "ok" or "normal", progress = lv / (GD.MaxLevel or 10), sub = S("Slot", "Ô") .. " · " .. tostring(slot.StatName or it.s),
			rows = { { S("Tier", "Bậc"), tostring(tier.Name or it.t) }, { S("Level", "Cấp"), lv .. "/" .. (GD.MaxLevel or 10) }, { S("Bonus", "Thưởng"), string.format("+%.1f%%", e.score * 100) } },
		}
	end
	return { items = items, chips = { { string.format("%s %d/%d", S("pieces", "món"), #(st.Inv or {}), GD.InvMax or 60), "muted" } }, empty = S("The bag is empty.", "Túi đồ trống.") }
end

-- Pets ranked by the same multiplier the pet module uses; worn pets are marked with their slot
function Cards.pets()
	local d = Data.t
	if not d or not FS or not FS.PetById then return { items = {}, empty = cardsNoData() } end
	local list = Pets.ranking(d)
	if #list == 0 then return { items = {}, empty = S("No pets owned yet.", "Chưa có pet nào.") } end
	local slots = math.max(1, whole(fsCall("PetSlotCount", d) or 1))
	local worn = {}
	for i = 1, slots do
		local key = fsCall("PetEquipKey", i)
		local id = key and d[key]
		if id ~= nil then worn[id] = i end
	end
	local maxLv = whole(FS.PetMaxLevel or 10)
	local items = {}
	for _, e in ipairs(list) do
		local pet, slot = e.pet, worn[e.id]
		items[#items + 1] = {
			key = "p:" .. tostring(e.id), name = tostring(pet.Name or e.id) .. (e.count > 1 and (" x" .. e.count) or ""), color = rarityColor(pet.Rarity),
			badge = "Lv " .. e.lv, meta = slot and string.format("%s %d · x%.2f", S("Slot", "Ô"), slot, e.score) or string.format("x%.2f", e.score), metaKind = slot and "ok" or nil,
			state = slot and "ok" or "normal", progress = maxLv > 0 and (e.lv / maxLv) or nil, sub = rarityName(pet.Rarity), desc = pet.Desc,
			rows = { { S("Level", "Cấp"), e.lv .. "/" .. maxLv }, { S("Copies", "Số bản"), tostring(e.count) }, { S("Multiplier", "Hệ số"), string.format("x%.2f", e.score) }, { S("Slot", "Ô"), slot and tostring(slot) or "-" } },
		}
	end
	return { items = items, chips = { { string.format("%s %d/%d", S("slots", "ô"), count(worn), slots), "accent" }, { string.format("%s %d", S("kinds", "loại"), #list), "muted" } } }
end

-- Potions: the ones running now, then the rotating shop stock
function Cards.potions()
	local st = Potions.s.state
	if not st then return { items = {}, empty = S("No potion data yet (needs Automation on).", "Chưa có dữ liệu potion (cần bật Automation).") } end
	local kinds = FS and FS.PotionKinds or {}
	local since = now() - (Potions.s.lastPull or 0)
	local items = {}
	local running = {}
	for kind, a in pairs(type(st.active) == "table" and st.active or {}) do
		if type(a) == "table" then running[#running + 1] = { kind = kind, a = a } end
	end
	table.sort(running, function(x, y) return tostring(x.kind) < tostring(y.kind) end)
	for _, entry in ipairs(running) do
		local kind, a = tostring(entry.kind), entry.a
		local def = kinds[entry.kind] or kinds[kind] or {}
		local left = tonumber(a.left)
		left = left and math.max(0, left - since) or nil
		items[#items + 1] = {
			key = "a:" .. kind, name = tostring(def.Name or kind), image = def.Image, emoji = def.Icon, color = typeof(def.Color) == "Color3" and def.Color or nil,
			badge = "T" .. tostring(a.t), meta = left and fmtDur(left) or S("active", "đang chạy"), metaKind = "ok", state = "ok", sub = S("Active now", "Đang chạy"), desc = def.Effect and (S("Effect: ", "Hiệu ứng: ") .. tostring(def.Effect)) or nil,
			rows = { { S("Tier", "Bậc"), tostring(a.t) }, { S("Time left", "Còn lại"), left and fmtDur(left) or "-" } },
		}
	end
	for i, e in ipairs(st.stock or {}) do
		if type(e) == "table" then
			local def = kinds[e.kind] or {}
			items[#items + 1] = {
				key = "s:" .. i, name = tostring(def.Name or e.kind) .. " T" .. tostring(e.tier), image = def.Image, emoji = def.Icon, color = typeof(def.Color) == "Color3" and def.Color or nil,
				badge = "T" .. tostring(e.tier), meta = e.bought and S("Bought", "Đã mua") or money(e.price), metaKind = e.bought and "ok" or nil, state = e.bought and "ok" or "normal", dim = e.bought == true,
				sub = S("Shop slot ", "Ô cửa hàng ") .. i, desc = def.Effect and (S("Effect: ", "Hiệu ứng: ") .. tostring(def.Effect)) or nil,
				rows = { { S("Tier", "Bậc"), tostring(e.tier) }, { S("Price", "Giá"), money(e.price) }, { S("Status", "Trạng thái"), e.bought and S("bought", "đã mua") or S("for sale", "đang bán") } },
			}
		end
	end
	return { items = items, chips = { { string.format("%s %d · %s %d", S("bought", "đã mua"), Potions.s.bought, S("drank", "đã uống"), Potions.s.drank), "muted" } } }
end

-- Tackle: rigs and baits (the game has emoji + colour for them, no art)
function Cards.rigs()
	local st = Tackle.s.state
	if not FS or not FS.Rigs then return { items = {}, empty = cardsNoData() } end
	if not st then return { items = {}, empty = S("No tackle data yet (needs Automation on).", "Chưa có dữ liệu tackle (cần bật Automation).") } end
	local owned = type(st.rigs) == "table" and st.rigs or {}
	local items = {}
	for _, rig in ipairs(FS.Rigs) do
		local has = owned[rig.Id] and true or false
		local cur = st.rig == rig.Id
		local meta, metaKind
		if cur then meta, metaKind = S("In use", "Đang dùng"), "ok"
		elseif has then meta = S("Owned", "Đã có")
		else meta = tonumber(rig.Price) and money(rig.Price) or "-" end
		items[#items + 1] = {
			key = "r:" .. tostring(rig.Id), name = tostring(rig.Name or rig.Id), emoji = rig.Icon, color = typeof(rig.Color) == "Color3" and rig.Color or nil,
			meta = meta, metaKind = metaKind, state = cur and "ok" or "normal", dim = not has, sub = S("Rig", "Cần câu"),
			desc = (rig.Up and ("+ " .. tostring(rig.Up)) or "") .. (rig.Down and ("\n- " .. tostring(rig.Down)) or ""),
			rows = { { S("Price", "Giá"), tonumber(rig.Price) and money(rig.Price) or "-" }, { S("Status", "Trạng thái"), cur and S("in use", "đang dùng") or has and S("owned", "đã có") or S("not owned", "chưa có") } },
		}
	end
	return { items = items }
end
function Cards.baits()
	local st = Tackle.s.state
	if not FS or not FS.Baits then return { items = {}, empty = cardsNoData() } end
	if not st then return { items = {}, empty = S("No tackle data yet (needs Automation on).", "Chưa có dữ liệu tackle (cần bật Automation).") } end
	local d = Data.t
	local items = {}
	for _, bait in ipairs(FS.Baits) do
		local stock = whole(type(st.baits) == "table" and st.baits[bait.Id])
		local needRb = tonumber(bait.Rebirth) or 0
		local locked = rebirths() < needRb
		local cur = st.bait == bait.Id
		local pack = d and FS.BaitPack and validCost(fsCall("BaitPrice", d, bait, FS.BaitPack)) or nil
		local meta, metaKind
		if cur then meta, metaKind = S("In use", "Đang dùng"), "ok"
		elseif locked then meta, metaKind = "Rebirth " .. needRb, "warn"
		elseif pack then meta = S("pack ", "gói ") .. money(pack)
		else meta = tonumber(bait.Price) and money(bait.Price) or "-" end
		items[#items + 1] = {
			key = "b:" .. tostring(bait.Id), name = tostring(bait.Name or bait.Id), emoji = bait.Icon, color = typeof(bait.Color) == "Color3" and bait.Color or nil,
			badge = stock > 0 and ("x" .. fmtNum(stock)) or nil, meta = meta, metaKind = metaKind, state = cur and "ok" or (locked and "locked") or "normal", dim = locked or (stock == 0 and not cur),
			sub = S("Bait", "Mồi"), desc = bait.Up and ("+ " .. tostring(bait.Up)) or nil,
			rows = { { S("In stock", "Đang có"), tostring(stock) }, { S("Needs", "Yêu cầu"), "Rebirth " .. needRb }, { S("Pack price", "Giá gói"), pack and money(pack) or "-" } },
		}
	end
	return { items = items }
end

-- Boat: hulls, then the upgrades of the current hull
function Cards.hulls()
	local d = Data.t
	if not d or not FS or not FS.Boat then return { items = {}, empty = cardsNoData() } end
	local b = type(d.Boat) == "table" and d.Boat or {}
	local hull = whole(b.Hull)
	local items = {}
	for i, h in ipairs(FS.Boat.Hulls or {}) do
		local owned, cur, isNext = i <= hull, i == hull, i == hull + 1
		local rbOk = rebirths() >= (tonumber(h.Rebirth) or 0)
		local meta, metaKind
		if cur then meta, metaKind = S("In use", "Đang dùng"), "ok"
		elseif owned then meta = S("Owned", "Đã có")
		elseif not rbOk then meta, metaKind = "Rebirth " .. tostring(h.Rebirth), "warn"
		else meta = money(h.Cost) end
		items[#items + 1] = {
			key = "h:" .. tostring(h.Id), name = tostring(h.Name or h.Id), initials = Kit.initials(h.Name), color = rarityColor(h.MaxRarity),
			badge = cur and ("H" .. i) or nil, meta = meta, metaKind = metaKind, state = cur and "ok" or ((isNext and rbOk) and "next") or ((not owned) and "locked") or "normal",
			dim = (not owned) and not isNext, sub = S("Hull ", "Thân tàu ") .. i, desc = h.Tag,
			rows = { { S("Needs", "Yêu cầu"), "Rebirth " .. tostring(h.Rebirth or 0) }, { S("Price", "Giá"), money(h.Cost) }, { S("Best rarity", "Độ hiếm tối đa"), rarityName(h.MaxRarity) } },
		}
	end
	return { items = items }
end
function Cards.boatUpgrades()
	local d = Data.t
	if not d or not FS or not FS.Boat then return { items = {}, empty = cardsNoData() } end
	local b = type(d.Boat) == "table" and d.Boat or {}
	local hull = whole(b.Hull)
	if hull < 1 then return { items = {}, empty = S("Buy the first hull to unlock boat upgrades.", "Mua thân tàu đầu tiên để mở nâng cấp boat.") } end
	local maxLv = whole(fsCall("BoatMaxLevel", hull))
	local cands = Boat.candidates(d)
	local nextId = cands[1] and cands[1].id or nil
	local items = {}
	for _, u in ipairs(FS.Boat.Upgrades or {}) do
		local lv = whole(b[u.Id])
		local max = u.Extra and math.min(maxLv, whole(u.Max)) or maxLv
		local cost = (max == 0 or lv < max) and validCost(fsCall("BoatCost", u.Id, lv)) or nil
		items[#items + 1] = Cards.upgradeItem(u, lv, max, cost, { prefix = "bu:", next = nextId == u.Id, locked = false })
	end
	return { items = items, chips = { { string.format("%s %d", S("max level", "cấp tối đa"), maxLv), "muted" } } }
end

-- Black Market: the 3 items of the current hourly stock (art and text come from the game's BlackMarket module)
function Cards.bmDefs()
	if Cards.bm == nil then
		Cards.bm = false
		local node = RS:FindFirstChild("BlackMarket")
		if node then
			local ok, mod = pcall(require, node)
			if ok and type(mod) == "table" and type(mod.ById) == "table" then Cards.bm = mod.ById end
		end
	end
	return Cards.bm or {}
end
function Cards.blackMarket()
	local bm = Market.bm
	local st = bm.st
	if not st or type(st.items) ~= "table" then
		return { items = {}, empty = S("The stock shows after the first check: switch on \"Auto buy from the Black Market\" and Automation.", "Kho hàng hiện sau lần kiểm tra đầu: bật \"Tự mua ở chợ đen\" và Automation.") }
	end
	local defs, skip = Cards.bmDefs(), idSet(Config.BMSkip)
	local items = {}
	for _, it in ipairs(st.items) do
		local id = tostring(it.id)
		local def = defs[id] or {}
		local skipped = skip[string.lower(id)] == true
		items[#items + 1] = {
			key = "bm:" .. id, name = tostring(it.name or def.Name or id), image = def.Image, emoji = def.Icon,
			meta = it.bought and S("Bought", "Đã mua") or (skipped and S("skipped", "bỏ qua") or money(it.price)), metaKind = it.bought and "ok" or (skipped and "warn" or nil),
			state = it.bought and "ok" or "normal", dim = skipped or it.bought == true, sub = S("Black Market", "Chợ đen"), desc = def.Desc,
			rows = { { S("Price", "Giá"), money(it.price) }, { S("Status", "Trạng thái"), it.bought and S("bought", "đã mua") or S("for sale", "đang bán") }, { "ID", id } },
		}
	end
	local chips = { { string.format("%s %d · %s %s", S("bought", "đã mua"), bm.bought, S("spent", "đã chi"), fmtNum(bm.spent)), "muted" } }
	if bm.nextAt and bm.nextAt > now() then chips[#chips + 1] = { S("next stock ", "kho mới sau ") .. fmtDur(bm.nextAt - now()), "info" } end
	return { items = items, chips = chips }
end

-- Harvest Festival market (corn): the whole shop, with daily limits and one-time items marked
function Cards.harvest()
	local shop = Market.harvestShop()
	if not shop then return { items = {}, empty = S("HarvestShared not found.", "Không thấy HarvestShared.") } end
	local on = workspace:GetAttribute("HarvestOn") == true
	local st = Market.hv.st
	local skip = idSet(Config.HvSkip)
	local items = {}
	for _, it in ipairs(shop) do
		local id = tostring(it.Id)
		local used = (it.Daily and st and type(st.daily) == "table") and whole(st.daily[id]) or nil
		local owned = (it.Once and st and type(st.owned) == "table" and st.owned[id]) and true or false
		local capped = it.Daily ~= nil and used ~= nil and used >= it.Daily
		local locked = it.NeedRebirth ~= nil and rebirths() < it.NeedRebirth
		local skipped = skip[string.lower(id)] == true
		local meta, metaKind
		if owned then meta, metaKind = S("Owned", "Đã có"), "ok"
		elseif capped then meta, metaKind = S("limit reached", "hết lượt"), "warn"
		elseif locked then meta, metaKind = "Rebirth " .. tostring(it.NeedRebirth), "warn"
		elseif skipped then meta, metaKind = S("skipped", "bỏ qua"), "warn"
		else meta = fmtNum(it.Price) .. " corn" end
		items[#items + 1] = {
			key = "hv:" .. id, name = tostring(it.Name or id), image = it.Image, emoji = it.Icon, badge = (it.Daily and used) and (used .. "/" .. it.Daily) or nil,
			meta = meta, metaKind = metaKind, state = owned and "ok" or ((capped or locked) and "locked") or "normal", dim = owned or capped or locked or skipped,
			sub = it.Once and S("One-time item", "Mua một lần") or S("Daily limit ", "Giới hạn ngày ") .. tostring(it.Daily or "-"), desc = it.Desc,
			rows = { { S("Price", "Giá"), fmtNum(it.Price) .. " corn" }, { S("Kind", "Loại"), tostring(it.Kind or "-") }, { "ID", id } },
		}
	end
	local chips = {}
	if st and st.corn ~= nil then chips[#chips + 1] = { "corn " .. fmtNum(st.corn), "accent" } end
	chips[#chips + 1] = { on and S("festival running", "lễ hội đang chạy") or S("festival is off", "lễ hội đang tắt"), on and "success" or "muted" }
	return { items = items, chips = chips, note = (not st) and S("Corn and limits show after the market was read once while the festival runs.", "Corn và giới hạn hiện sau khi chợ được đọc một lần khi lễ hội chạy.") or nil }
end

-- dashboard tiles
function Cards.tiles()
	local d = Data.t
	local fs = Fishing.s
	local mins = math.max((now() - fs.t0) / 60, 0.01)
	local free
	if ST and Skills.s.state then
		local ok, v = pcall(function() return ST.free(skBundle(Skills.s.state)) end)
		if ok then free = whole(v) end
	end
	return {
		{ S("Cash", "Tiền"), d and money(d.Cash) or "-" },
		{ "Rebirth", tostring(rebirths()) },
		{ S("Fish per minute", "Cá mỗi phút"), string.format("%.1f", fs.fish / mins), "accent" },
		{ S("Skill points left", "Điểm skill còn"), free and tostring(free) or "-", (free or 0) > 0 and "ok" or nil },
	}
end

function Cards.add(name, panel, model)
	Cards.list[#Cards.list + 1] = { name = name, panel = panel, model = model }
end
function Cards.refresh()
	for _, e in ipairs(Cards.list) do
		local ok, res = pcall(e.model)
		if ok then
			local ok2, err = pcall(e.panel.Set, e.panel, res)
			if not ok2 then Kit.warn("set." .. e.name, err) end
		else
			Kit.warn("model." .. e.name, res)
		end
	end
end
-- called by the 1 s UI refresher; rebuilds at most every 1.5 s after a data change, every 4 s otherwise, at once after a language change
function Cards.tick()
	if not Core.alive or #Cards.list == 0 then return end
	local t = now()
	if Cards.lang ~= Core.lang or (Cards.dirty and t - Cards.last >= 1.5) or t - Cards.last >= 4 then
		Cards.dirty, Cards.lang, Cards.last = false, Core.lang, t
		Cards.refresh()
	end
end

function UI.build()
	local hub = DeaUI.CreateWindow({
		Title = "Net a Fish", Subtitle = L("Tiểu Văn", "Tiểu Văn"), Icon = "layout-dashboard",
		Size = Vector2.new(660, 470), Footer = "v" .. VERSION,
	})
	hubRef = hub

	-- element helpers (only fields and callbacks that the DeaUI example proves). v2.3.0: rows carry no icon, the cards carry the game's art.
	local function mk(method, group, key, title, desc, gate, extra)
		local el
		local opts = {
			Title = title, Description = desc, Default = Config[key] == true, Flag = "naf_" .. key,
			Callback = function(on)
				on = on == true
				if on and gate and gate() ~= true then
					Config[key] = false
					if el then pcall(function() el:Set(false) end) end
					return
				end
				Config[key] = on
			end,
		}
		if extra then for k, v in pairs(extra) do opts[k] = v end end
		el = group[method](group, opts)
		UI.els[key] = el
		return el
	end
	-- main switch (Toggle) and sub-option (Checkbox)
	local function T(group, key, title, desc, gate, extra) return mk("Toggle", group, key, title, desc, gate, extra) end
	local function CB(group, key, title, desc, gate, extra) return mk("Checkbox", group, key, title, desc, gate, extra) end
	-- short choice list as one pill (Segmented)
	local function SG(group, key, title, desc, opts, width)
		local options = {}
		for _, o in ipairs(opts) do options[#options + 1] = { Text = L(o[1], o[2]), Value = o[3] } end
		local el = group:Segmented({ Title = title, Description = desc, Options = options, Default = Config[key], Width = width or 240, Flag = "naf_" .. key, Callback = function(v) Config[key] = v end })
		UI.els[key] = el
		return el
	end
	local function D(group, key, title, opts)
		local options = {}
		for _, o in ipairs(opts) do options[#options + 1] = { Text = L(o[1], o[2]), Value = o[3] } end
		local el = group:Dropdown({ Title = title, Options = options, Default = Config[key], Flag = "naf_" .. key, Callback = function(v) Config[key] = v end })
		UI.els[key] = el
		return el
	end
	local function SL(group, key, title, mn, mx, step, suffix, scale)
		scale = scale or 1
		local el = group:Slider({
			Title = title, Min = mn, Max = mx, Step = step, Default = math.floor((tonumber(Config[key]) or mn) * scale + 0.5), Suffix = suffix or "", Flag = "naf_" .. key,
			Callback = function(v) Config[key] = (tonumber(v) or mn) / scale end,
		})
		UI.els[key] = el
		return el
	end
	local function confirm(title, msg)
		return function()
			local ok, yes = pcall(DeaUI.Confirm, { Title = title, Message = msg, Confirm = L("Enable", "Bật"), Cancel = L("Cancel", "Hủy"), Danger = true })
			return ok and yes == true
		end
	end
	local function live_p(group, title, fn)
		local p = group:Paragraph({ Title = title, Text = "..." })
		bindLive(p, fn)
		return p
	end
	-- card panel: a Block with the cards of one data set, refreshed by the 1 s loop (Cards.tick)
	local function cardPanel(group, name, title, desc, model, opts)
		local ok, panel = pcall(Kit.panel, group, { Title = title, Description = desc, CellW = opts and opts.CellW, CellH = opts and opts.CellH })
		if not ok then Kit.warn("panel." .. name, panel) return nil end
		Cards.add(name, panel, model)
		return panel
	end
	local hint = L("Tap a card for details", "Chạm vào thẻ để xem chi tiết")
	local maxR = FS and FS.Rarities and #FS.Rarities or 10
	local function section(name, fn)
		local ok, err = pcall(fn)
		if not ok then Log.add("ERR", "UI", name .. ": " .. tostring(err)) end
	end

	-- 1. Dashboard ------------------------------------------------------------------
	section("1. Dashboard", function()
	hub:AddCategory(L("Automation", "Tự động hóa"))
	local dash = hub:AddPage({ Id = "dash", Text = L("Dashboard", "Bảng điều khiển"), Icon = "layout-dashboard", Title = L("Dashboard", "Bảng điều khiển"), Description = L("Control, current activity and module health", "Điều khiển, hoạt động hiện tại và tình trạng module") })
	local gsum = dash:Group(L("Overview", "Tổng quan"))
	local okTiles, tiles = pcall(Kit.tiles, gsum, { Title = L("This session", "Phiên này"), Description = L("Cash, rebirth, fishing speed and unspent skill points", "Tiền, rebirth, tốc độ câu và điểm skill chưa dùng"), Count = 4 })
	if okTiles then Cards.add("tiles", tiles, Cards.tiles) else Kit.warn("tiles", tiles) end
	local gst = dash:Group(L("Status", "Trạng thái"))
	local tagState = gst:Tag({ Title = L("Automation", "Tự động hóa"), Text = "OFF", Kind = "error" })
	local lblPlan = gst:Label({ Title = L("Current task", "Việc đang làm"), Value = "-", Width = 190 })
	local lblUp = gst:Label({ Title = L("Running time", "Thời gian chạy"), Value = "-", Width = 110 })
	local lblData = gst:Label({ Title = L("Game data", "Dữ liệu game"), Value = "-", Width = 110 })
	UI.status = { tag = tagState, plan = lblPlan, up = lblUp, data = lblData }
	local g = dash:Group(L("Control", "Điều khiển"))
	local master = g:Toggle({
		Title = L("Automation", "Tự động hóa"), Description = L("Master switch. Nothing runs while it is off.", "Công tắc chính. Tắt thì không có gì chạy."), Default = false, Flag = "naf_master", Keybind = { Default = Enum.KeyCode.F6, Mode = "Toggle", Flag = "naf_master_key" },
		Callback = function(on) setMaster(on == true) end,
	})
	UI.els.__master = master
	hub:AddAction({ Icon = "power", Tooltip = L("Stop automation", "Dừng tự động"), Callback = function()
		setMaster(false)
		pcall(function() master:Set(false) end)
		notify("Net a Fish", L("Automation stopped", "Đã dừng tự động"), "warn", 2)
	end })
	hub:AddAction({ Icon = "info", Tooltip = L("About", "Giới thiệu"), Callback = function()
		DeaUI.Dialog({
			Title = "Net a Fish v" .. VERSION, Icon = "info", Width = 400, DismissOnBackdrop = true,
			Message = L("Smart automation for Net a Fish. It only uses the game's own remotes, verifies every action and backs off on refusals. Automation breaks Roblox's Terms of Use: the account can be moderated.",
				"Tự động thông minh cho Net a Fish. Chỉ dùng remote của chính game, xác minh mọi hành động và lùi lại khi bị từ chối. Tự động hóa vi phạm Điều khoản của Roblox: tài khoản có thể bị xử lý."),
			Actions = { { Text = L("Close", "Đóng"), Variant = "Ghost" } },
		})
	end })
	local smartEl
	smartEl = g:Toggle({
		Title = L("Smart Preset", "Smart Preset"),
		Description = L("One tap: auto throw, reel, resolve, Smart Cooler, upgrades, skills, gear, pets, potions, tackle, boat, perks, rewards and events, and Automation itself. Rebirth, shuck, skill respec and salvage stay off.", "Một chạm: ném, giật, xử lý cá, Smart Cooler, nâng cấp, skill, gear, pet, potion, tackle, boat, perk, thưởng, event và bật Automation. Rebirth, shuck, reset skill và salvage vẫn tắt."),
		Default = false, Flag = "naf_smartpreset",
		Callback = function(on)
			on = on == true
			if on == Preset.on then return end
			if on then
				task.spawn(function()
					local yes = UI.ask(S("Enable Smart Preset?", "Bật Smart Preset?"), S("This also switches on Smart Cooler (it SELLS every fish that is not kept: starred, special, never-sell, needed by a challenge, contract or index) and the auto throw macro. Continue?", "Việc này bật cả Smart Cooler (BÁN mọi con cá không được giữ: gắn sao, đặc biệt, không-bán, cần cho challenge, contract hoặc index) và macro tự ném lưới. Tiếp tục?"))
					if yes then Preset.apply(true) elseif smartEl then pcall(function() smartEl:Set(false) end) end
				end)
			else
				Preset.apply(false)
			end
		end,
	})
	D(g, "Preset", L("Build preset", "Preset build"), { { "Balanced", "Cân bằng", "Balanced" }, { "Money (Fortune)", "Tiền (Fortune)", "Money" }, { "Luck", "May mắn (Luck)", "Luck" }, { "Net", "Lưới (Net)", "Net" }, { "Crew", "Crew", "Crew" } })
	g:Divider({ Text = L("Behaviour", "Hành vi") })
	SG(g, "Mode", L("Mode", "Chế độ"), L("Monitor only reads, it never acts", "Theo dõi chỉ đọc, không thao tác"), { { "Auto", "Tự động", "Auto" }, { "Monitor", "Theo dõi", "Monitor" } }, 220)
	SG(g, "Priority", L("Priority", "Ưu tiên"), L("What the planner serves first", "Việc planner phục vụ trước"), { { "Event", "Event", "Event" }, { "Quest", "Quest", "Quest" }, { "Progression", "Tiến trình", "Progression" } }, 290)
	T(g, "AntiAFK", L("Anti-AFK", "Chống AFK"), L("Simulates a small input when Roblox marks the client idle", "Gửi thao tác nhỏ khi Roblox đánh dấu người chơi Idle"))
	g:Buttons({
		{ Text = L("Claim all now", "Nhận thưởng ngay"), Variant = "Primary", Callback = function() Rewards.claimNow() notify("Net a Fish", L("All reward checks scheduled", "Đã lên lịch kiểm tra mọi thưởng"), "info", 2) end },
		{ Text = L("Refresh data", "Tải lại dữ liệu"), Callback = function() task.spawn(function() Data.refresh(true) end) end },
		{ Text = L("Stop", "Dừng"), Variant = "Danger", Callback = function() setMaster(false) pcall(function() master:Set(false) end) end },
	})
	live_p(dash:Group(L("Now", "Hiện tại")), L("Activity", "Hoạt động"), dashNow)
	live_p(dash:Group(L("Events", "Sự kiện")), L("Overview", "Tổng quan"), eventsText)
	live_p(dash:Group(L("Modules", "Module"), { Collapsible = true }), L("Status", "Trạng thái"), dashModules)

	end)
	-- 2. Event Center -----------------------------------------------------------------
	section("2. Event Center", function()
	local ev = hub:AddPage({ Id = "events", Text = L("Event Center", "Trung tâm sự kiện"), Icon = "swords", Title = L("Event Center", "Trung tâm sự kiện"), Description = L("Detect, join and follow events", "Phát hiện, tham gia và theo dõi sự kiện") })
	local g2 = ev:Group(L("Boss turrets", "Turret đánh boss"))
	T(g2, "AutoTurret", L("Turrets (Megalodon / Bloop / Bloodmaw)", "Turret (Megalodon / Bloop / Bloodmaw)"), L("Enter the turret, fire at the boss position every cooldown, leave when it ends", "Vào turret, bắn vào vị trí boss mỗi lần hồi chiêu, rời khi kết thúc"))
	g2:Divider({ Text = L("Which bosses", "Boss nào") })
	CB(g2, "TurretMeg", "Megalodon", L("Needs Rebirth 2", "Cần Rebirth 2"))
	CB(g2, "TurretBloop", "Bloop", L("Needs Rebirth 2", "Cần Rebirth 2"))
	CB(g2, "TurretBloodmaw", "Bloodmaw", L("Needs Rebirth 4. Scheduled twice a day and summonable", "Cần Rebirth 4. Xuất hiện hai lần mỗi ngày hoặc khi triệu hồi"))
	local g2b = ev:Group(L("Keep the net in", "Giữ lưới dưới nước"))
	T(g2b, "AutoKraken", L("Kraken: keep the net in", "Kraken: giữ lưới dưới nước"), L("While the boss is at your dock the net is thrown (if idle) and never reeled early", "Khi boss ở dock bạn: ném lưới (nếu rảnh) và không giật sớm"))
	T(g2b, "AutoPirate", L("Pirate raid: keep the net in", "Pirate: giữ lưới khi tàu cập dock"), L("Needs Rebirth 9. The net stays in the water while a ship is near your dock, every ship you hit drops your own chest", "Cần Rebirth 9. Giữ lưới dưới nước khi tàu ở gần dock của bạn, mỗi tàu bạn trúng sẽ rơi rương riêng"))
	SG(g2b, "PirateMode", L("Pirate net timing", "Thời điểm giữ lưới Pirate"), L("Smart: only when a ship is near. Whole: the entire raid", "Thông minh: chỉ khi tàu ở gần. Cả đợt: suốt đợt cướp"), { { "Smart", "Thông minh", "Smart" }, { "Whole raid", "Cả đợt", "Whole" } }, 240)
	local g2c = ev:Group(L("Quest priority", "Ưu tiên quest"))
	SL(g2c, "QuestDefer", L("Quest-first: protect quests above", "Ưu tiên Quest: bảo vệ quest trên"), 50, 99, 1, "%", 100)
	live_p(ev:Group(L("Live", "Trực tiếp")), L("Events", "Sự kiện"), eventsText)
	local gn = ev:Group(L("Notes", "Ghi chú"), { Collapsible = true, Collapsed = true })
	gn:Paragraph({ Title = L("Good to know", "Cần biết"), Text = L(
		"Wave Rush and River events are world buffs: the script keeps fishing and shows their state. Pirate raids and the Kraken only need the net in the water at your dock. Hits on bosses are decided by the server.",
		"Wave Rush và River event là buff thế giới: script giữ vòng câu cá và hiển thị trạng thái. Pirate và Kraken chỉ cần lưới ở dưới nước tại dock của bạn. Việc trúng boss do server quyết định.") })
	end)
	-- 3. Quest Manager ------------------------------------------------------------------
	section("3. Quest Manager", function()
	hub:AddCategory(L("Quests and rewards", "Nhiệm vụ và thưởng"))
	local qp = hub:AddPage({ Id = "quests", Text = L("Quest Manager", "Quản lý quest"), Icon = "list", Title = L("Quest Manager", "Quản lý quest"), Description = L("Contracts: progress, plan and claim", "Contract: tiến độ, kế hoạch và nhận thưởng") })
	local g3 = qp:Group(L("Contracts", "Contract"))
	T(g3, "AutoContracts", L("Auto claim contracts", "Tự nhận contract"), L("Claims only when progress >= goal; never uses the Robux skip of a waiting contract", "Chỉ nhận khi đủ tiến độ; không bao giờ dùng nút Robux của contract đang chờ"))
	g3:Buttons({ { Text = L("Refresh contracts", "Tải lại contract"), Callback = function() task.spawn(function() if canRead() then pcall(Rewards.doContracts) else notify("Net a Fish", L("Turn Automation on first", "Hãy bật Automation trước"), "warn") end end) end } })
	live_p(qp:Group(L("Plan", "Kế hoạch")), L("Contracts", "Contract"), Rewards.contractText)
	qp:Group(L("How it plans", "Cách lập kế hoạch"), { Collapsible = true, Collapsed = true }):Paragraph({ Title = L("Contracts", "Contract"), Text = L(
		"No contract needs a special tool: every catch (net, Fisherman, Spear) advances count, rarity, mutation, species and discovery goals, the daily challenge and pass XP at the same time, so one fishing loop serves them all.",
		"Không contract nào cần công cụ riêng: mọi mẻ cá (lưới, Fisherman, Spear) cùng lúc tăng tiến độ count, rarity, mutation, species, discovery, challenge ngày và XP pass, nên một vòng câu cá phục vụ tất cả.") })

	end)
	-- 4. Challenge and pass ---------------------------------------------------------------
	section("4. Challenge and pass", function()
	local cp = hub:AddPage({ Id = "pass", Text = L("Challenge and Pass", "Challenge và Pass"), Icon = "gem", Title = L("Challenge, pass and rewards", "Challenge, pass và thưởng"), Description = L("Daily challenge, season pass, daily gifts, wheel, index, codes", "Challenge ngày, pass mùa, quà hằng ngày, vòng quay, index, mã") })
	local g4 = cp:Group(L("Daily", "Hằng ngày"))
	local gP = cp:Group(L("Passes", "Pass"))
	local gC = cp:Group(L("Wheel and collections", "Vòng quay và bộ sưu tập"))
	local gT = cp:Group(L("Timing", "Nhịp kiểm tra"))
	T(g4, "AutoChallenge", L("Daily challenge tiers", "Mốc challenge ngày"), L("Claims a tier only when the server says it is done", "Chỉ nhận khi server báo đã xong"))
	T(gP, "AutoPass", L("Season pass (free track)", "Pass mùa (track miễn phí)"), L("Uses claimAll; Gold is only claimed if the account owns it", "Dùng claimAll; Gold chỉ nhận nếu tài khoản đã sở hữu"))
	T(gP, "AutoHalloween", L("Haunted pass (when the event is on)", "Haunted pass (khi event bật)"), L("Same rule as the season pass", "Cùng quy tắc với pass mùa"))
	T(g4, "AutoDaily", L("Daily reward", "Thưởng hằng ngày"), L("claimDaily when claimable", "claimDaily khi có thể nhận"))
	T(g4, "AutoGifts", L("Online gifts", "Quà online"), L("claimGift when ready", "claimGift khi sẵn sàng"))
	T(gC, "AutoSpin", L("Wheel spins", "Vòng quay"), L("Uses spins you already have, never buys any", "Dùng lượt quay đang có, không mua thêm"))
	T(gC, "AutoIndex", L("Fish index pages", "Trang index cá"), L("claimIndex for pages the server marks claimable", "claimIndex cho trang server báo có thể nhận"))
	T(gC, "AutoMutSets", L("Mutation set rewards", "Thưởng bộ đột biến"), L("claimMutSetAll, low frequency", "claimMutSetAll, tần suất thấp"))
	SL(gT, "RewardInterval", L("Check speed (base seconds)", "Tốc độ kiểm tra (giây cơ sở)"), 10, 120, 5, "s")
	live_p(cp:Group(L("Challenge", "Challenge")), L("Daily challenge", "Challenge ngày"), Rewards.challengeText)
	live_p(cp:Group(L("Pass and rewards", "Pass và thưởng")), L("Progress", "Tiến độ"), Rewards.passText)
	local g5 = cp:Group(L("Codes (manual)", "Mã (thủ công)"))
	g5:Button({ Title = L("Redeem a code", "Đổi mã"), Description = L("The code list is server side, so it cannot be automated", "Danh sách mã nằm ở server nên không tự động được"), ButtonText = L("Enter code", "Nhập mã"), Variant = "Primary",
		Callback = function() task.spawn(function()
			local okp, code = pcall(DeaUI.Prompt, { Title = L("Redeem a code", "Đổi mã"), Message = L("Type the code exactly as shown", "Nhập mã đúng như hiển thị"), Placeholder = "CODE", Confirm = L("Redeem", "Đổi") })
			if not okp or code == nil or tostring(code) == "" then return end
			local ok, msg = Rewards.redeem(tostring(code))
			notify("Codes", tostring(msg), ok and "success" or "error", 4)
		end) end })

	end)
	-- 5. Fishing --------------------------------------------------------------------------
	section("5. Fishing", function()
	hub:AddCategory(L("Fishing", "Câu cá"))
	local fp = hub:AddPage({ Id = "fishing", Text = L("Fishing Automation", "Tự động câu cá"), Icon = "zap", Title = L("Fishing Automation", "Tự động câu cá"), Description = L("Throw, reel and resolve every catch", "Ném, giật và xử lý từng mẻ cá") })
	local g6 = fp:Group(L("Net", "Lưới"))
	T(g6, "AutoThrow", L("Auto throw (macro)", "Tự ném lưới (macro)"), L("Presses the Throw button for you using the game's default aim. If you own the game's Auto Throw pass the game does it itself.", "Bấm nút Throw thay bạn với aim mặc định của game. Nếu bạn có pass Auto Throw thì game tự làm."))
	T(g6, "AutoReel", L("Auto reel", "Tự giật lưới"), L("Smart timing: reels when the net is full (or at a chosen fill)", "Giật thông minh: khi lưới đầy (hoặc theo mức đã chọn)"))
	SG(g6, "ReelMode", L("Reel timing", "Thời điểm giật"), L("Full: when the net is full. Fraction: at the fill below. Server: let the server auto-reel", "Đầy: khi lưới đầy. Mức: theo mức đầy bên dưới. Server: để server tự giật"), { { "Full", "Đầy", "Full" }, { "Fraction", "Mức", "Fraction" }, { "Server", "Server", "Timer" } }, 290)
	SL(g6, "ReelFraction", L("Fill fraction", "Mức đầy"), 30, 100, 5, "%", 100)
	T(g6, "ReturnToDock", L("Return to dock if away", "Về dock nếu đứng ngoài"), L("Calls GoHome, at most once every 6 s", "Gọi GoHome, tối đa 6 giây một lần"))
	local g7 = fp:Group(L("Catches", "Mẻ cá"))
	T(g7, "AutoResolve", L("Auto resolve catches", "Tự xử lý mẻ cá"), L("Sends the keep / cooler decision for every fish", "Gửi quyết định giữ / vào tủ cho từng con cá"))
	SG(g7, "ResolveMode", L("Decision rule (ignored in Smart Cooler)", "Quy tắc quyết định (bỏ qua khi dùng Smart Cooler)"), L("Game: keep new, mutated, perfect, rare. Cooler: everything to the cooler (keep only new / never-sell)", "Game: giữ cá mới, đột biến, hoàn hảo, hiếm. Tủ lạnh: tất cả vào tủ (chỉ giữ cá mới / không bán)"), { { "Game default", "Mặc định game", "Game" }, { "All to cooler", "Tất cả vào tủ", "Cooler" } }, 260)
	SL(g7, "KeepRarity", L("Keep from rarity (Game rule, not Smart)", "Giữ từ độ hiếm (quy tắc Game, không áp dụng Smart)"), 1, maxR, 1, "")
	g7:Input({ Title = L("Never sell (names, comma separated)", "Không bao giờ bán (tên, cách nhau bằng dấu phẩy)"), Placeholder = "Anglerfish, Goldfish", Flag = "naf_never", Callback = function(t) Config.NeverSell = tostring(t or "") end })
	live_p(fp:Group(L("Live", "Trực tiếp")), L("Fishing", "Câu cá"), fishingText)

	end)
	-- 6b. Mini-games ----------------------------------------------------------------------
	section("6b. Mini-games", function()
	local mp = hub:AddPage({ Id = "mini", Text = L("Mini-games", "Mini game"), Icon = "sparkles", Title = L("Mini-games", "Mini game"), Description = L("Plays the bonus rounds the game offers", "Tự chơi các vòng bonus mà game mời") })
	local gm = mp:Group(L("Auto play", "Tự chơi"))
	T(gm, "AutoMini", L("Play mini-games for me", "Tự chơi mini game"), L("Presses PLAY on the invite and plays the round through the game's own buttons (needs Rebirth 5)", "Bấm PLAY khi có lời mời và chơi bằng chính các nút của game (cần Rebirth 5)"))
	local miniNames = { ["Perfect Reel"] = "MiniReel", ["Fish Frenzy"] = "MiniJump", ["Bait Memory"] = "MiniLures" }
	local miniDefault = {}
	for name, key in pairs(miniNames) do if Config[key] == true then miniDefault[#miniDefault + 1] = name end end
	gm:Divider({ Text = L("Which games", "Game nào") })
	gm:MultiSelect({ Title = L("Games to play", "Game được chơi"),
		Description = L("Perfect Reel: REEL on the green zone. Fish Frenzy: nets fish and golden fish, never a boot. Bait Memory: watch the order, repeat it", "Perfect Reel: bấm REEL ở vùng xanh. Fish Frenzy: chụp cá và cá vàng, không chụp boot. Bait Memory: xem thứ tự rồi lặp lại"),
		Options = { "Perfect Reel", "Fish Frenzy", "Bait Memory" }, Default = miniDefault, Flag = "naf_minigames",
		Callback = function(list)
			local on = {}
			for _, name in ipairs(list) do on[name] = true end
			for name, key in pairs(miniNames) do Config[key] = on[name] == true end
		end })
	D(gm, "MiniDiff", L("Difficulty", "Độ khó"), {
		{ "Auto (best per game)", "Tự động (tốt nhất mỗi game)", "Auto" }, { "Easy x0.5", "Dễ x0.5", "Easy" }, { "Medium x1", "Vừa x1", "Medium" },
		{ "Hard x1.5", "Khó x1.5", "Hard" }, { "Hardcore x2", "Hardcore x2", "Hardcore" }, { "Extreme x3", "Extreme x3", "Extreme" },
	})
	live_p(mp:Group(L("Status", "Trạng thái")), L("Mini-games", "Mini game"), Mini.text)
	mp:Group(L("How it works", "Cách hoạt động"), { Collapsible = true, Collapsed = true }):Paragraph({ Title = L("Details", "Chi tiết"), Text = L(
		"The server verifies each round from the input log, so the bot plays for real: it reads the needle, the leaping fish or the bait flashes from the game's UI and triggers the same buttons. It needs firesignal or getconnections (taps are the fallback). Rounds stay opt-in per game.",
		"Server kiểm tra từng vòng bằng log thao tác nên bot chơi thật: đọc kim, cá nhảy hoặc đèn mồi từ giao diện của game rồi bấm đúng các nút. Cần firesignal hoặc getconnections (chạm ảo là phương án dự phòng). Có thể tắt từng game riêng.") })
	end)
	-- 6. Passive income --------------------------------------------------------------------
	section("6. Passive income", function()
	hub:AddCategory(L("Income and shops", "Thu nhập và cửa hàng"))
	local pp = hub:AddPage({ Id = "passive", Text = L("Passive Income", "Thu nhập thụ động"), Icon = "layers", Title = L("Passive Income", "Thu nhập thụ động"), Description = L("Fisherman, Spear Gun, Boat and Pets", "Fisherman, Spear Gun, Boat và Pet") })
	local g8 = pp:Group(L("Upgrades", "Nâng cấp"))
	T(g8, "AutoHelper", L("Auto buy Fisherman upgrades", "Tự mua nâng cấp Fisherman"), L("Cheapest first, within the budget set in Progression", "Rẻ nhất trước, trong ngân sách đặt ở Tiến trình"))
	T(g8, "AutoSpear", L("Auto buy Spear Gun upgrades", "Tự mua nâng cấp Spear Gun"), L("Cheapest first, within the budget set in Progression", "Rẻ nhất trước, trong ngân sách đặt ở Tiến trình"))
	local gcr = pp:Group(L("Levels", "Cấp độ"))
	cardPanel(gcr, "helper", "Fisherman", hint, Cards.crew("Helper"))
	cardPanel(gcr, "spear", "Spear Gun", hint, Cards.crew("Spear"))
	live_p(pp:Group(L("Details (text)", "Chi tiết (văn bản)"), { Collapsible = true, Collapsed = true }), L("Passive income", "Thu nhập thụ động"), Upgrades.passiveText)

	end)
	-- 6c. Collect and shops ------------------------------------------------------------------
	section("6c. Collect and shops", function()
	local ip = hub:AddPage({ Id = "income", Text = L("Collect and Shops", "Thu tiền và cửa hàng"), Icon = "layers", Title = L("Collect and Shops", "Thu tiền và cửa hàng"), Description = L("Money pads, Black Market, Harvest market", "Pad thu tiền, chợ đen, chợ Harvest") })
	local gc = ip:Group(L("Money pads", "Pad thu tiền"))
	T(gc, "AutoCollect", L("Collect pad money", "Tự thu tiền trên pad"), L("Walks onto every showcase pad that holds money, then returns to the dock (the game pass Auto Collect does the same without walking)", "Đi bộ lên từng pad showcase có tiền rồi về dock (pass Auto Collect của game làm việc này mà không cần đi)"))
	D(gc, "CollectMode", L("Movement", "Cách di chuyển"), {
		{ "Walk, teleport if stuck", "Đi bộ, kẹt thì dịch chuyển", "Hybrid" }, { "Walk only", "Chỉ đi bộ", "Walk" }, { "Teleport (fastest)", "Dịch chuyển (nhanh nhất)", "Teleport" },
	})
	SL(gc, "CollectEvery", L("Minimum gap between trips", "Khoảng cách tối thiểu giữa các chuyến"), 30, 900, 10, "s")
	gc:Input({ Title = L("Skip a trip below (5k, 2m ...)", "Bỏ qua chuyến nếu dưới (5k, 2m ...)"), Placeholder = "0", Flag = "naf_collectmin",
		Callback = function(t) Config.CollectMinCash = parseNumber(t) or 0 end })
	live_p(ip:Group(L("Pads", "Pad")), L("Money pads", "Pad thu tiền"), Collect.text)
	local gb = ip:Group(L("Black Market", "Chợ đen"))
	T(gb, "AutoBlackMarket", L("Auto buy from the Black Market", "Tự mua ở chợ đen"), L("Checks the stock every hour and buys what fits the budget below (3 of 11 items, one of each per hour)", "Kiểm tra kho mỗi giờ và mua món nằm trong ngân sách bên dưới (3 trong 11 món, mỗi món 1 lần mỗi giờ)"))
	SL(gb, "BMBudget", L("Max share of cash per item", "Tối đa % tiền cho mỗi món"), 2, 100, 1, "%", 100)
	gb:MultiSelect({ Title = L("Never buy", "Không bao giờ mua"), Description = L("Selected items are skipped", "Món được chọn sẽ bị bỏ qua"),
		Options = { "Trait", "Pearls", "Crate1", "Crate3", "Potions", "Tonic", "Reroll", "Treat", "Luck15", "Money15", "Lock" },
		Default = (function() local d = {} for part in string.gmatch(tostring(Config.BMSkip or ""), "[^,;%s]+") do d[#d + 1] = part end return d end)(),
		Flag = "naf_bmskip_list", Callback = function(list) Config.BMSkip = table.concat(list, ",") end })
	gb:Input({ Title = L("Keep this much cash (5m, 2b ...)", "Giữ lại số tiền này (5m, 2b ...)"), Placeholder = "0", Flag = "naf_bmreserve",
		Callback = function(t) Config.BMReserve = parseNumber(t) or 0 end })
	cardPanel(gb, "blackmarket", L("Current stock", "Kho hiện tại"), hint, Cards.blackMarket)
	local gh = ip:Group(L("Harvest Festival market", "Chợ lễ hội Harvest"))
	T(gh, "AutoHarvest", L("Auto buy with corn", "Tự mua bằng corn"), L("Only while the festival runs. Daily-limited boosts, potions, crates, traits and pearls, in that order", "Chỉ khi lễ hội đang chạy. Boost, potion, crate, trait và pearl có giới hạn ngày, theo thứ tự đó"))
	CB(gh, "HvOnce", L("Also buy one-time cosmetics", "Mua cả vật phẩm chỉ mua một lần"), L("Skins, titles, base and the Harvest fish, cheapest first", "Skin, danh hiệu, base và cá Harvest, rẻ nhất trước"))
	gh:Input({ Title = L("Keep this much corn", "Giữ lại số corn này"), Placeholder = "0", Flag = "naf_hvreserve",
		Callback = function(t) Config.HvReserve = parseNumber(t) or 0 end })
	gh:Input({ Title = L("Never buy (item ids, e.g. HvPearls)", "Không bao giờ mua (id vật phẩm, vd HvPearls)"), Placeholder = "HvPearls", Flag = "naf_hvskip",
		Callback = function(t) Config.HvSkip = tostring(t or "") end })
	cardPanel(gh, "harvest", L("Shop", "Cửa hàng"), hint, Cards.harvest)
	live_p(ip:Group(L("Details (text)", "Chi tiết (văn bản)"), { Collapsible = true, Collapsed = true }), L("Shops", "Cửa hàng"), Market.text)
	end)
	-- 7. Cooler ------------------------------------------------------------------------------
	section("7. Cooler", function()
	local cop = hub:AddPage({ Id = "cooler", Text = L("Cooler Manager", "Quản lý tủ lạnh"), Icon = "box", Title = L("Cooler Manager", "Quản lý tủ lạnh"), Description = L("Analyse first; sell or shuck only what is safe", "Phân tích trước; chỉ bán hoặc shuck thứ an toàn") })
	local g9 = cop:Group(L("Rules", "Quy tắc"))
	local selling = confirm(L("Sell from the cooler?", "Bán từ tủ lạnh?"), L("Smart: BestSetup, fuse when the result beats your weakest pedestal fish, then SELL everything that is not kept. Sell: sells by rarity. Starred and locked fish are never sold.", "Smart: BestSetup, fuse khi kết quả vượt cá yếu nhất trên pedestal, rồi BÁN mọi thứ không được giữ. Sell: bán theo độ hiếm. Cá gắn sao và khóa không bao giờ bị bán."))
	local cm
	cm = g9:Dropdown({ Title = L("Cooler mode", "Chế độ tủ lạnh"), Default = Config.CoolerMode, Flag = "naf_CoolerMode",
		Options = { { Text = L("Smart (BestSetup > fuse > sell the rest)", "Smart (BestSetup > fuse > bán phần còn lại)"), Value = "Smart" }, { Text = L("Analyse only", "Chỉ phân tích"), Value = "Analyze" }, { Text = L("Sell by rarity (v1)", "Bán theo độ hiếm (v1)"), Value = "Sell" } },
		Callback = function(v)
			if (v == "Smart" or v == "Sell") and Config.CoolerMode ~= v then
				task.spawn(function()
					if selling() then
						Config.CoolerMode = v
					else
						Config.CoolerMode = "Analyze"
						if cm then pcall(function() cm:Set("Analyze") end) end
						notify("Cooler", L("Stays in analyse-only mode", "Giữ chế độ chỉ phân tích"), "info", 3)
					end
				end)
			else
				Config.CoolerMode = v
			end
		end })
	UI.els.CoolerMode = cm
	g9:Divider({ Text = L("Smart fuse", "Fuse thông minh") })
	T(g9, "AutoFuse", L("Smart fuse (Smart mode)", "Fuse thông minh (chế độ Smart)"), L("Only fuses when the result beats the matching weakest pedestal fish, or is a new Index entry", "Chỉ fuse khi kết quả vượt cá yếu nhất tương ứng trên pedestal, hoặc là mục Index mới"))
	SL(g9, "FuseLimit", L("Max fuses per cycle", "Số lần fuse tối đa mỗi chu kỳ"), 1, 20, 1, "")
	g9:Divider({ Text = L("Sell mode (v1)", "Chế độ Sell (v1)") })
	SL(g9, "SellMaxRarity", L("Sell up to rarity (Sell mode only)", "Bán đến độ hiếm (chỉ chế độ Sell)"), 1, maxR, 1, "")
	SL(g9, "SellMinCount", L("Sell when at least N fish (Sell mode only)", "Bán khi có ít nhất N cá (chỉ chế độ Sell)"), 1, 300, 1, "")
	SL(g9, "SellInterval", L("Scan every (s) (not Smart mode)", "Quét mỗi (giây) (không áp dụng Smart)"), 20, 300, 5, "s")
	g9:Divider({ Text = L("Protection", "Bảo vệ") })
	CB(g9, "ProtectMutation", L("Protect mutated fish", "Bảo vệ cá đột biến"), L("Mutated stacks are never sold or shucked", "Stack đột biến không bao giờ bị bán hoặc shuck"))
	CB(g9, "ProtectSpecial", L("Protect special stacks", "Bảo vệ stack đặc biệt"), L("Stacks that hold individually kept fish", "Stack có cá được giữ riêng"))
	local g10 = cop:Group(L("Shuck (pearls)", "Shuck (ngọc trai)"))
	T(g10, "AutoShuck", L("Auto shuck", "Tự shuck"), L("Turns fish into pearls instead of cash. Opt-in, limited per scan.", "Đổi cá thành ngọc trai thay vì tiền. Phải tự bật, có giới hạn mỗi lần quét."),
		confirm(L("Enable auto shuck?", "Bật tự shuck?"), L("Shucking destroys the fish for pearls. Starred, locked and protected stacks are skipped.", "Shuck sẽ hủy cá để lấy ngọc trai. Stack gắn sao, khóa và được bảo vệ sẽ bị bỏ qua.")))
	SL(g10, "ShuckMinRarity", L("Shuck from rarity", "Shuck từ độ hiếm"), 1, maxR, 1, "")
	SL(g10, "ShuckLimit", L("Max fish per scan", "Số cá tối đa mỗi lần quét"), 1, 30, 1, "")
	live_p(cop:Group(L("Analysis", "Phân tích")), L("Cooler", "Tủ lạnh"), Cooler.report)
	cop:Group(L("Actions", "Hành động")):Button({ Title = L("Scan now", "Quét ngay"), Description = L("Respects the mode above: Analyse never sells", "Theo chế độ ở trên: Phân tích không bao giờ bán"), ButtonText = L("Scan", "Quét"),
		Callback = function() task.spawn(function() if canRead() then Data.refresh(true) Cooler.cycle() else notify("Net a Fish", L("Turn Automation on first", "Hãy bật Automation trước"), "warn") end end) end })

	end)
	-- 8. Progression ---------------------------------------------------------------------------
	section("8. Progression", function()
	hub:AddCategory(L("Progression", "Tiến trình"))
	local pg = hub:AddPage({ Id = "progress", Text = L("Progression", "Tiến trình"), Icon = "sliders-horizontal", Title = L("Progression", "Tiến trình"), Description = L("Upgrades, nets and the rebirth planner", "Nâng cấp, lưới và kế hoạch rebirth") })
	local g11 = pg:Group(L("Spending", "Chi tiêu"))
	T(g11, "AutoUpgrade", L("Auto buy upgrades", "Tự mua nâng cấp"), L("Cheapest eligible upgrade first, one at a time, each purchase verified", "Nâng cấp hợp lệ rẻ nhất trước, từng cái, mỗi lần mua đều được xác minh"))
	T(g11, "AutoNet", L("Auto buy the next net", "Tự mua lưới kế tiếp"), L("Only the next tier, only when its rebirth requirement is met", "Chỉ tier kế tiếp, khi đủ điều kiện rebirth"))
	SL(g11, "UpgradeBudget", L("Max share of cash per purchase", "Tối đa % tiền cho một lần mua"), 10, 100, 5, "%", 100)
	g11:Input({ Title = L("Cash to keep (e.g. 50k, 2m)", "Tiền giữ lại (vd 50k, 2m)"), Placeholder = "0", Flag = "naf_reserve", Callback = function(t) Config.UpgradeReserve = parseNumber(t) or 0 end })
	g11:Input({ Title = L("Only these upgrade IDs (empty = all)", "Chỉ các ID nâng cấp này (trống = tất cả)"), Placeholder = "Luck, Weave", Flag = "naf_upids", Callback = function(t) Config.UpgradeIds = parseIds(t) end })
	local g12 = pg:Group(L("Rebirth", "Rebirth"))
	T(g12, "AutoRebirth", L("Auto rebirth", "Tự rebirth"), L("Waits for events, claimable quests and nearly done quests. Rebirth resets money only.", "Chờ event, quest chưa nhận và quest sắp xong. Rebirth chỉ reset tiền."),
		confirm(L("Enable auto rebirth?", "Bật tự rebirth?"), L("The script will rebirth as soon as the requirements are met and nothing important is running. Money resets to 0; fish, cooler, nets, upgrades and journal are kept.", "Script sẽ rebirth ngay khi đủ điều kiện và không có việc quan trọng. Tiền về 0; giữ cá, tủ lạnh, lưới, nâng cấp và journal.")))
	live_p(pg:Group(L("Plan", "Kế hoạch")), L("Planner", "Kế hoạch"), Upgrades.planText)
	-- cards: the upgrades of every tab the game lists (the Nets tab is the net tier row)
	local TAB_TEXT = { Fishing = L("Fishing upgrades", "Nâng cấp câu cá"), Market = L("Market upgrades", "Nâng cấp chợ") }
	local gup = pg:Group(L("Upgrades", "Nâng cấp"))
	for _, tab in ipairs((FS and FS.UpgradeTabs) or { "Fishing", "Market" }) do
		if tab ~= "Nets" then cardPanel(gup, "up_" .. tostring(tab), TAB_TEXT[tab] or tostring(tab), hint, Cards.upgrades(tab)) end
	end
	cardPanel(gup, "nets", L("Nets", "Lưới"), hint, Cards.nets)
	local gold = pg:Group(L("Details (text)", "Chi tiết (văn bản)"), { Collapsible = true, Collapsed = true })
	if FS and FS.Upgrades then
		local ids = {}
		for _, u in ipairs(FS.Upgrades) do if not u.Hidden then ids[#ids + 1] = tostring(u.Id) end end
		gold:Code({ Title = L("Available IDs", "ID có sẵn"), Text = table.concat(ids, ", "), Editable = false, Height = 70, TextSize = 13 })
	end

	end)
	-- 8b. Skill Tree ---------------------------------------------------------------------------
	section("8b. Skill Tree", function()
		local sk = hub:AddPage({ Id = "skills", Text = L("Skill Tree", "Cây kỹ năng"), Icon = "sparkles", Title = L("Skill Tree", "Cây kỹ năng"), Description = L("Automatic skill points, build presets and respec", "Tự dùng điểm kỹ năng, preset build và reset") })
		local gs = sk:Group(L("Automation", "Tự động"))
		T(gs, "AutoSkills", L("Spend skill points automatically", "Tự dùng điểm kỹ năng"), L("Follows the build preset (Dashboard). Buys until the points are gone; a server refusal is read and that node is skipped for 10 minutes.", "Theo preset build (Bảng điều khiển). Mua đến khi hết điểm; server từ chối thì đọc lỗi và bỏ qua node đó 10 phút."))
		T(gs, "AutoSkillReset", L("Allow respec (asks every time)", "Cho phép reset (luôn hỏi lại)"), L("Only when the 1 hour cooldown is over and a fresh build is clearly better. Off by default.", "Chỉ khi hết cooldown 1 giờ và build mới tốt hơn rõ rệt. Mặc định tắt."),
			confirm(L("Allow skill respec?", "Cho phép reset kỹ năng?"), L("A respec refunds every point and starts a 1 hour cooldown. The script will still ask before each respec.", "Reset trả lại toàn bộ điểm và bắt đầu cooldown 1 giờ. Script vẫn hỏi lại trước mỗi lần reset.")))
		SL(gs, "SkillResetGain", L("Respec only if better by", "Chỉ reset nếu tốt hơn"), 10, 100, 5, "%")
		gs:Buttons({ { Text = L("Refresh skills", "Tải lại kỹ năng"), Callback = function() task.spawn(function() if canRead() then Skills.pull() else notify("Net a Fish", L("Turn Automation on first", "Hãy bật Automation trước"), "warn") end end) end } })
		if ST and type(ST.Branches) == "table" then
			local gbr = sk:Group(L("Branches", "Các nhánh"))
			for _, br in ipairs(ST.Branches) do
				cardPanel(gbr, "skill_" .. tostring(br.Id), tostring(br.Name or br.Id), tostring(br.Desc or ""), Cards.skills(br))
			end
		end
		live_p(sk:Group(L("Details (text)", "Chi tiết (văn bản)"), { Collapsible = true, Collapsed = true }), L("Skill points", "Điểm kỹ năng"), Skills.text)
	end)

	-- 8c. Gear, pets, boat --------------------------------------------------------------------
	section("8c. Gear Pets Boat", function()
		local gp = hub:AddPage({ Id = "crewgear", Text = L("Gear, Pets, Boat", "Gear, Pet, Boat"), Icon = "users", Title = L("Gear, Pets, Boat and more", "Gear, Pet, Boat và hơn nữa"), Description = L("Gear, pets, potions, tackle, boat and star perks", "Gear, pet, potion, tackle, boat và perk sao") })
		local ga = gp:Group(L("Automation", "Tự động"))
		T(ga, "AutoGear", L("Gear (Rebirth 9+)", "Gear (Rebirth 9+)"), L("Equips the best piece per slot, crafts the best affordable tier, upgrades equipped pieces", "Mặc món tốt nhất mỗi slot, chế tier cao nhất đủ tiền, nâng cấp món đang mặc"))
		T(ga, "AutoGearSalvage", L("Salvage weak pieces", "Tháo đồ yếu"), L("Irreversible. Only pieces weaker than the best of their slot, only near the inventory cap.", "Không hoàn tác. Chỉ món yếu hơn món tốt nhất cùng slot, chỉ khi gần đầy túi."),
			confirm(L("Allow gear salvage?", "Cho phép tháo gear?"), L("Salvaging destroys the piece for materials. Equipped pieces and the best piece of each slot are never salvaged.", "Tháo đồ sẽ hủy món để lấy nguyên liệu. Món đang mặc và món tốt nhất mỗi slot không bao giờ bị tháo.")))
		T(ga, "AutoPets", L("Pets", "Pet"), L("Equips the best pets for the free slots and levels up with spare copies", "Mặc pet tốt nhất cho các ô trống và lên cấp bằng bản sao dư"))
		ga:Divider({ Text = L("Consumables", "Vật phẩm tiêu hao") })
		T(ga, "AutoPotions", L("Potions", "Potion"), L("Buys from the rotating shop within the budget, drinks them while fishing (the server keeps the hour cap)", "Mua ở cửa hàng xoay vòng trong ngân sách, uống khi đang câu (server giữ giới hạn giờ)"))
		SL(ga, "PotionBudget", L("Max share of cash per potion", "Tối đa % tiền cho một potion"), 5, 100, 5, "%", 100)
		ga:Divider({ Text = L("Tackle", "Cần và mồi") })
		T(ga, "AutoTackle", L("Tackle (rig and bait)", "Tackle (cần và mồi)"), L("Equips the best owned rig and bait (the game's own CastStats, a 3% margin)", "Trang bị cần và mồi tốt nhất đang có (CastStats của game, biên 3%)"))
		T(ga, "AutoBait", L("Keep a bait stock", "Giữ kho mồi"), L("Buys packs of the best bait when the stock is low. Bait is used on every cast, so this is opt-in.", "Mua gói mồi tốt nhất khi kho thấp. Mồi dùng mỗi lần ném nên phải tự bật."))
		SL(ga, "BaitStock", L("Bait stock target", "Mục tiêu kho mồi"), 5, 100, 5, "")
		ga:Divider({ Text = L("Boat and perks", "Boat và perk") })
		T(ga, "AutoBoat", L("Boat", "Boat"), L("Buys the next hull and the best value upgrades within the budget", "Mua hull kế tiếp và nâng cấp giá trị nhất trong ngân sách"))
		T(ga, "AutoAscPerks", L("Star perks", "Perk sao"), L("Ascending is retired in this game; this only spends leftover Stars. Never ascends.", "Game đã gỡ Ascension; mục này chỉ tiêu Sao còn lại. Không bao giờ ascend."))
		-- cards
		local gg = gp:Group("Gear")
		cardPanel(gg, "gear_slots", L("Worn now", "Đang mặc"), hint, Cards.gearSlots)
		cardPanel(gp:Group(L("Gear bag", "Túi gear"), { Collapsible = true, Collapsed = true }), "gear_bag", L("Every piece, best first", "Mọi món, tốt nhất trước"), hint, Cards.gearBag)
		cardPanel(gp:Group(L("Pets", "Pet")), "pets", L("Best first", "Tốt nhất trước"), hint, Cards.pets)
		cardPanel(gp:Group(L("Potions", "Potion")), "potions", L("Active and shop stock", "Đang chạy và hàng trong shop"), hint, Cards.potions)
		local gtk = gp:Group("Tackle")
		cardPanel(gtk, "rigs", L("Rigs", "Cần câu"), hint, Cards.rigs)
		cardPanel(gtk, "baits", L("Baits", "Mồi"), hint, Cards.baits)
		local gbt = gp:Group("Boat")
		cardPanel(gbt, "hulls", L("Hulls", "Thân tàu"), hint, Cards.hulls)
		cardPanel(gbt, "boatup", L("Upgrades", "Nâng cấp"), hint, Cards.boatUpgrades)
		local gtx = gp:Group(L("Details (text)", "Chi tiết (văn bản)"), { Collapsible = true, Collapsed = true })
		live_p(gtx, "Gear", Gear.text)
		live_p(gtx, L("Best pets", "Pet tốt nhất"), Pets.text)
		live_p(gtx, L("Shop and active", "Cửa hàng và đang chạy"), Potions.text)
		live_p(gtx, L("Tackle setup", "Bộ đồ tackle"), Tackle.text)
		live_p(gtx, "Boat", Boat.text)
	end)

	-- 9. Script settings -------------------------------------------------------------------------
	section("9. Script settings", function()
	hub:AddCategory(L("System", "Hệ thống"))
	local sp = hub:AddPage({ Id = "script", Text = L("Script", "Script"), Icon = "settings", Title = L("Script settings", "Cài đặt script"), Description = L("Language of live texts, cleanup", "Ngôn ngữ chữ động, dọn dẹp") })
	local g13 = sp:Group(L("General", "Chung"))
	UI.els.__lang = g13:Segmented({ Title = L("Language", "Ngôn ngữ"), Description = L("Interface and live texts", "Giao diện và chữ động"), Default = Core.lang, Width = 220, Flag = "naf_lang",
		Options = { { Text = "Tiếng Việt", Value = "vi" }, { Text = "English", Value = "en" } },
		Callback = function(v) Core.lang = v == "en" and "en" or "vi" Cards.dirty = true pcall(DeaUI.SetLanguage, Core.lang) end })
	g13:Button({ Title = L("Unload script", "Gỡ script"), Description = L("Stops every loop and disconnects every listener (the window stays until you rejoin)", "Dừng mọi vòng lặp và ngắt mọi listener (cửa sổ còn đến khi bạn vào lại)"), ButtonText = L("Unload", "Gỡ"),
		Callback = function() Core.Destroy() notify("Net a Fish", L("Script stopped", "Đã dừng script"), "warn", 3) end })
	local gdv = sp:Group(L("Developer", "Nhà phát triển"), { Collapsible = true, Collapsed = true })
	gdv:Label({ Title = L("Script version", "Phiên bản script"), Value = VERSION })
	gdv:Label({ Title = "DeaUI", Value = tostring(DeaUI.Version) })
	gdv:Button({ Title = L("List flags", "Liệt kê flag"), Description = L("Every element with a Flag, as used by configurations", "Mọi phần tử có Flag, dùng cho cấu hình"), ButtonText = L("Print", "In"),
		Callback = function()
			local names = {}
			for name in pairs(DeaUI.GetFlags()) do names[#names + 1] = name end
			table.sort(names)
			print("[NetAFish] flags:\n" .. table.concat(names, "\n"))
			notify("Flags", #names .. " (console)", "info", 3)
		end })

	end)
	-- 10. Logs ---------------------------------------------------------------------------------
	section("10. Logs", function()
	local lp = hub:AddPage({ Id = "logs", Text = L("Logs", "Nhật ký"), Icon = "terminal", Title = L("Logs", "Nhật ký"), Description = L("Latest actions, warnings and errors", "Hành động, cảnh báo và lỗi gần nhất") })
	local lg = lp:Group(L("Latest", "Mới nhất"))
	T(lg, "VerboseLog", L("Verbose log", "Nhật ký chi tiết"), L("Also records routine steps (every catch, every BestSetup)", "Ghi cả các bước thường ngày (mỗi mẻ cá, mỗi lần BestSetup)"))
	lg:Button({ Title = L("More actions", "Thêm thao tác"), Description = L("Context menu: copy, verbose, clear", "Menu: sao chép, chi tiết, xóa"), ButtonText = L("Open", "Mở"),
		Callback = function()
			local mouse = game:GetService("UserInputService"):GetMouseLocation()
			DeaUI.ContextMenu({
				{ Text = L("Copy log", "Sao chép nhật ký"), Icon = "copy", Callback = function()
					if setclipboard then pcall(setclipboard, Log.text(200)) notify("Logs", L("Copied", "Đã sao chép"), "success", 2)
					else notify("Logs", L("setclipboard is not available", "Executor không có setclipboard"), "warn", 3) end
				end },
				{ Text = L("Verbose log", "Nhật ký chi tiết"), Icon = "list", Children = {
					{ Text = L("On", "Bật"), Callback = function() uiApply("VerboseLog", true) end },
					{ Text = L("Off", "Tắt"), Callback = function() uiApply("VerboseLog", false) end },
				} },
				{ Text = L("Clear", "Xóa"), Icon = "trash-2", Danger = true, Callback = function() Log.buf = {} Log.rev = Log.rev + 1 end },
			}, mouse)
		end })
	local logP = lg:Paragraph({ Title = L("Log", "Nhật ký"), Text = "..." })
	bindLive(logP, function() return Log.text(22) end)
	lg:Buttons({
		{ Text = L("Clear", "Xóa"), Callback = function() Log.buf = {} Log.rev = Log.rev + 1 end },
		{ Text = L("Copy", "Sao chép"), Callback = function() if setclipboard then pcall(setclipboard, Log.text(200)) notify("Logs", L("Copied", "Đã sao chép"), "success", 2) else notify("Logs", L("setclipboard is not available", "Executor không có setclipboard"), "warn", 3) end end },
	})
	end)
	-- Settings: language, theme, accent, theme editor, scale, animations, menu key and button, watermark, keybind list, config, unload (all from DeaUI)
	section("settings page", function() hub:AddSettingsPage({ Id = "settings", WatermarkTitle = "Net a Fish", Config = true, Unload = true }) end)
	section("select", function() hub:Select("dash") end)
end

-- watermark entry with the automation state
local markState, markLast
local function buildWatermark()
	local mark = DeaUI.Watermark({ Title = "Net a Fish", Icon = "sparkles", Corner = "TopRight" })
	mark:AddUser() mark:AddFPS() mark:AddPing()
	mark:AddTime("%H:%M:%S")
	markState = mark:AddText({ Icon = "zap", Text = "Paused" })
end

-- language follows DeaUI: the Settings page language switch (and the Script page one) keep Core.lang and the cards in step
local function hookLanguage()
	local i18n = Kit.I18n
	if not (i18n and i18n.Changed and type(i18n.Changed.Connect) == "function") then return end
	local ok, conn = pcall(function()
		return i18n.Changed:Connect(function(code)
			code = code == "en" and "en" or "vi"
			if Core.lang ~= code then
				Core.lang = code
				Cards.dirty = true
				local el = UI.els.__lang
				if el then pcall(function() el:Set(code) end) end
			end
		end)
	end)
	if ok and conn then Core.conns[#Core.conns + 1] = conn end
end

-- 1 s refresher: updates a paragraph only when its text changed, and the cards when their data changed
local function startUiLoop()
	Core.loop("UI", 1, function(m)
		for _, e in ipairs(live) do
			local ok, txt = pcall(e.fn)
			txt = ok and tostring(txt) or ("error: " .. tostring(txt))
			if txt ~= e.last then e.last = txt uiSet(e.obj, txt) end
		end
		local ui = UI.status
		if ui then
			pcall(function()
				local kind, key = "error", "naf.off"
				if Core.master then
					if Core.paused then kind, key = "warn", "naf.paused" else kind, key = "success", "naf.on" end
				end
				local label = DeaUI.T(key)
				if ui.lastTag ~= label then ui.lastTag = label ui.tag:SetText(label) ui.tag:SetKind(kind) end
				local plan = Core.state .. (Core.plan.owner ~= "idle" and (" · " .. Core.plan.owner) or "")
				if ui.lastPlan ~= plan then ui.lastPlan = plan ui.plan:SetValue(plan) end
				local up = Core.master and fmtDur(now() - (Core.masterAt or now())) or "-"
				if ui.lastUp ~= up then ui.lastUp = up ui.up:SetValue(up) end
				local dt = Data.t and (math.floor(now() - Data.at) .. "s") or "-"
				if ui.lastData ~= dt then ui.lastData = dt ui.data:SetValue(dt) end
			end)
		end
		if markState then
			local txt = Core.state .. (Core.plan.owner ~= "idle" and (" · " .. Core.plan.owner) or "")
			if txt ~= markLast then markLast = txt pcall(function() markState:SetText(txt) end) end
		end
		local okc, errc = pcall(Cards.tick)
		if not okc then Kit.warn("tick", errc) end
		m.status = "ok"
	end)
end

------------------------------------------------------------------------------
-- WATCHDOG (recovery): repeated remote failures pause the automation, then a
-- successful GetData is required before it resumes. Nothing loops forever.
------------------------------------------------------------------------------
local Watchdog = {}
function Watchdog.tick(m)
	if not Core.master then m.status = "-" return end
	if not Core.paused then
		if Data.fails >= 4 then
			Core.paused, Core.pausedUntil = true, now() + 30
			Log.add("WARN", "Watchdog", S("GetData failed 4 times in a row, pausing for 30s", "GetData lỗi 4 lần liên tiếp, tạm dừng 30 giây"))
		end
		m.status = "ok"
		return
	end
	if now() >= Core.pausedUntil then
		local ok, res = Net.invoke("GetData")
		if ok and type(res) == "table" then
			Data.ingest(res)
			Core.paused = false
			Data.fails = 0
			Log.add("OK", "Watchdog", S("connection recovered, resuming", "đã phục hồi kết nối, tiếp tục"))
		else
			Core.pausedUntil = now() + 30
		end
	end
	m.status = S("paused", "đang tạm dừng")
end

------------------------------------------------------------------------------
-- BOOT
------------------------------------------------------------------------------
Events.hook()
Mini.hook()
Collect.hook()
Rewards.hookSpin()

Core.connect(LP.CharacterAdded, function()
	baseCache = nil
	Fishing.s.backoff, Fishing.s.pending = now() + 1.5, nil
	Events.ts.confirmed, Events.ts.mine = false, false -- a turret session does not survive a respawn
	Log.add("INFO", "Core", S("character respawned, re-reading the base", "nhân vật hồi sinh, đọc lại base"))
end)

Core.loop("Planner", 0.25, function(m) Planner.run() m.status = Core.state end)
Core.loop("Data", 4, function(m)
	if not canRead() then m.status = S("off", "tắt") return end
	Data.refresh(false)
	m.status = Data.t and (S("synced ", "đồng bộ ") .. math.floor(now() - Data.at) .. "s") or S("no data", "chưa có dữ liệu")
end)
Core.loop("Fishing", 0.5, Fishing.tick) -- heartbeat only: NetState/NetCount/NetCap and the cooldown timers wake it
Core.loop("Events", 0.2, Events.tick)
Core.loop("Rewards", 3, Rewards.tick)
Core.loop("Mini", function() return (Mini.s.phase ~= "idle" or Mini.s.invite ~= nil or LP:GetAttribute("InMiniGame") == true) and 0.12 or 0.8 end, Mini.tick)
Core.loop("Collect", 3, Collect.tick)
Core.loop("Market", 15, Market.tick)
Core.loop("Cooler", 5, Cooler.tick)
Core.loop("Skills", 20, Skills.tick)
Core.loop("Gear", 30, Gear.tick)
Core.loop("Pets", 30, Pets.tick)
Core.loop("Potions", 30, Potions.tick)
Core.loop("Tackle", 45, Tackle.tick)
Core.loop("Boat", 20, Boat.tick)
Core.loop("AscPerks", 60, AscPerks.tick)
Core.loop("Upgrades", function() return Config.Priority == "Progression" and 3 or 6 end, Upgrades.tick)
Core.loop("Watchdog", 2, Watchdog.tick)

if DeaUI then
	local function step(name, fn)
		local ok, err = pcall(fn)
		if not ok then Log.add("ERR", "UI", name .. ": " .. tostring(err)) warn("[NetAFish] " .. name .. ": " .. tostring(err)) end
		return ok
	end
	step("Init", function()
		DeaUI.Init({ Theme = "Crimson", Language = "vi", Persist = true, Folder = "DeaUI", ToggleKey = Enum.KeyCode.RightControl, Scale = 1, Animations = true, Vip = false, ConfigId = "net-a-fish" })
	end)
	step("Kit", Kit.init)
	step("Loader", function()
		DeaUI.Loader({
			Title = "Net a Fish", Subtitle = L("Smart Automation", "Tự động thông minh"), Icon = "sparkles",
			Steps = { L("Reading game data", "Đang đọc dữ liệu game"), L("Building the interface", "Đang dựng giao diện"), L("Ready", "Sẵn sàng") },
			Duration = 1.6, Footer = "v" .. VERSION,
		})
	end)
	step("Phrases", function()
		DeaUI.Define("naf.on", { en = "RUNNING", vi = "ĐANG CHẠY" })
		DeaUI.Define("naf.paused", { en = "PAUSED", vi = "TẠM DỪNG" })
		DeaUI.Define("naf.off", { en = "OFF", vi = "TẮT" })
		DeaUI.OnDestroy(function() pcall(Core.Destroy) end)
	end)
	step("Watermark", buildWatermark)
	step("Window", UI.build)
	step("Language", hookLanguage)
	step("Refresher", startUiLoop)
	step("AutoConfig", function() DeaUI.LoadAutoConfig() end)
	step("Notify", function()
		DeaUI.Notify("Net a Fish v" .. VERSION, L("Open the Dashboard, pick a mode, then switch Automation on. RightControl hides the menu.", "Mở Bảng điều khiển, chọn chế độ rồi bật Automation. RightControl để ẩn menu."), "accent", 6)
	end)
else
	warn("[NetAFish] DeaUI không khởi tạo được. Kiểm tra kết nối GitHub, quyền truy cập raw URL và Logs.")
end

-- handles for console debugging: getgenv().NAF_SMART.debug
Core.debug = { Config = Config, Data = Data, Net = Net, World = World, Log = Log, FS = FS, Rewards = Rewards, Fishing = Fishing, Events = Events, Cooler = Cooler,
	Upgrades = Upgrades, Skills = Skills, Gear = Gear, Pets = Pets, Potions = Potions, Tackle = Tackle, Boat = Boat, AscPerks = AscPerks, Planner = Planner, Preset = Preset, Mini = Mini, Collect = Collect, Market = Market, Kit = Kit, Cards = Cards }
Log.add("INFO", "Core", "Net a Fish Smart Automation v" .. VERSION .. (FS and "" or "  (FishingShared missing: limited mode)"))
return Core
