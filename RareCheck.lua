-- Pint's Quest Book: dungeon rare check. Entering a dungeon, a small window lists the rare spawns that can be in it (from
-- the rare list: every rare whose spawn points are in this instance). The game only lets /target run from a key press or a
-- click, so the window's button does it: each press tries the next rare by its exact name and marks it Here or Not here.
-- Rares you see any other way - a nameplate, your mouse over one, your target - are marked as you see them.
-- /qb rares shows or hides the window.
local ADDON, NS = ...
local function db() return NS.DB and NS.DB() end
local function Say(msg) print("|cffd4a24cQuest Book|r: " .. msg) end
local function Hidden(v) return type(issecretvalue) == "function" and issecretvalue(v) end

local list, state, instKey = {}, {}, nil     -- names to check; state[name] = "here" / "dead" / "no"; which dungeon visit
local nextI = 1
local win, btn

-- the rares that spawn in this instance (the rare list's spawn points: map id, x, y, map id, x, y ...)
local function RaresHere(instanceID)
	local out, seen = {}, {}
	local D = _G.PintsRareData
	if not (D and D.rares and instanceID) then return out end
	for _, r in pairs(D.rares) do
		local pts = r[7] or {}
		for i = 1, #pts, 3 do
			if pts[i] == instanceID then
				if not seen[r[1]] then seen[r[1]] = true; out[#out + 1] = r[1] end
				break
			end
		end
	end
	-- names you've added yourself for this dungeon (/qb rares add Name)
	local d = db()
	for _, n in ipairs(d and d.rareAdd and d.rareAdd[instanceID] or {}) do if not seen[n] then seen[n] = true; out[#out + 1] = n end end
	table.sort(out)
	return out
end

local function Mark(name, how)
	if not name or Hidden(name) or not state[name] then return end
	if state[name] == how or (state[name] == "dead" and how == "here") then return end
	local was = state[name]
	state[name] = how
	if was ~= "here" and was ~= "dead" and (how == "here" or how == "dead") then
		Say(("rare in this dungeon: |cffff8040%s|r%s"):format(name, how == "dead" and " (dead)" or ""))
	end
	if NS.RareCheckRefresh then NS.RareCheckRefresh() end
end
local function Look(unit)
	if not UnitExists(unit) then return end
	local n = UnitName(unit)
	if Hidden(n) or not n or not state[n] then return end
	local dead = UnitIsDead(unit)
	Mark(n, (not Hidden(dead) and dead) and "dead" or "here")
end

-- the button: /targetexact the next unchecked rare (exact name, so "Skul" never finds "Skullsplitter")
local function SetNext()
	if not btn or InCombatLockdown() then return end
	while list[nextI] and state[list[nextI]] ~= "?" do nextI = nextI + 1 end
	local n = list[nextI]
	if n then
		btn:SetAttribute("type", "macro")
		btn:SetAttribute("macrotext", "/cleartarget\n/targetexact " .. n)
		btn.text:SetText(("Check: %s"):format(n))
		btn:Enable()
	else
		btn:SetAttribute("macrotext", "/cleartarget")
		btn.text:SetText("All checked")
	end
end

local function Refresh()
	if not win then return end
	local rows = win.rows
	for i, n in ipairs(list) do
		local r = rows[i]
		if not r then
			r = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			r:SetPoint("TOPLEFT", 10, -26 - (i - 1) * 14); r:SetJustifyH("LEFT"); r:SetWidth(240)
			rows[i] = r
		end
		local st = state[n]
		local tag = (st == "here" and "|cff40ff40here|r") or (st == "dead" and "|cff888888here (dead)|r") or (st == "no" and "|cff888888not here|r") or "|cffaaaaaa?|r"
		r:SetText(n .. "  " .. tag); r:Show()
	end
	for i = #list + 1, #rows do rows[i]:Hide() end
	win:SetHeight(64 + #list * 14)
	SetNext()
end
NS.RareCheckRefresh = Refresh

local function Build()
	win = CreateFrame("Frame", "PintsQuestBookRareCheck", UIParent, "BackdropTemplate")
	win:SetSize(260, 80); win:SetFrameStrata("MEDIUM"); win:SetClampedToScreen(true)
	win:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		tile = true, tileSize = 16, edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
	win:SetBackdropColor(0.05, 0.04, 0.03, 0.9); win:SetBackdropBorderColor(0.8, 0.65, 0.3, 1)
	win:SetMovable(true); win:EnableMouse(true); win:RegisterForDrag("LeftButton")
	win:SetScript("OnDragStart", win.StartMoving)
	win:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local p, _, rp, x, y = self:GetPoint(); local d = db(); if d then d.rarePos = { p, rp, x, y } end
	end)
	local d = db()
	if d and d.rarePos then win:SetPoint(d.rarePos[1], UIParent, d.rarePos[2], d.rarePos[3], d.rarePos[4]) else win:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 300, -200) end
	win.title = win:CreateFontString(nil, "OVERLAY", "GameFontNormal"); win.title:SetPoint("TOPLEFT", 10, -8)
	local x = CreateFrame("Button", nil, win, "UIPanelCloseButton"); x:SetSize(22, 22); x:SetPoint("TOPRIGHT", 0, 0)
	win.rows = {}
	-- (secure: it runs /targetexact - made out of a fight)
	btn = CreateFrame("Button", "PintsQuestBookRareButton", win, "SecureActionButtonTemplate, BackdropTemplate")
	btn:SetSize(240, 22); btn:SetPoint("BOTTOMLEFT", 10, 8)
	btn:RegisterForClicks("AnyUp", "AnyDown"); btn:SetAttribute("useOnKeyDown", false)
	btn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
	btn:SetBackdropColor(0.3, 0.12, 0.05, 0.9); btn:SetBackdropBorderColor(0.8, 0.65, 0.3, 1)
	btn:SetHighlightTexture("Interface\\Buttons\\UI-Listbox-Highlight2", "ADD")
	btn.text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); btn.text:SetPoint("CENTER")
	-- after the /targetexact: did it find them?
	btn:SetScript("PostClick", function()
		local n = list[nextI]
		if not n then return end
		local tn = UnitExists("target") and UnitName("target")
		if tn and not Hidden(tn) and tn == n then Look("target") else state[n] = "no" end
		nextI = nextI + 1
		Refresh()
	end)
	btn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
		GameTooltip:AddLine("Check the next rare")
		GameTooltip:AddLine("Each press targets the next rare on the list by its exact name, if it's anywhere near enough for the game to find - the same as typing /tar yourself. Your target is cleared while checking.", 1, 1, 1, true)
		GameTooltip:AddLine("Key binding: Key Bindings > AddOns > Pint's Quest Book.", 0.6, 0.6, 0.6, true)
		GameTooltip:Show()
	end)
	btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
	win:Hide()
end

-- a new dungeon (or a new visit to one): the list for it, all unknown
local function Enter()
	local inInst, kind = IsInInstance()
	local d = db()
	if not inInst or (kind ~= "party" and kind ~= "raid") or (d and d.rareCheck == false) then
		if win and not InCombatLockdown() then win:Hide() end
		instKey = nil
		return
	end
	local name, _, _, _, _, _, _, instanceID = GetInstanceInfo()
	local key = tostring(instanceID) .. ":" .. tostring(name)
	if key == instKey then return end
	instKey = key
	list = RaresHere(instanceID)
	wipe(state); for _, n in ipairs(list) do state[n] = "?" end
	nextI = 1
	if #list == 0 then if win and not InCombatLockdown() then win:Hide() end; return end
	if not win then Build() end
	win.title:SetText("Rares in " .. (name or "this dungeon"))
	Refresh()
	if not InCombatLockdown() then win:Show() end
	-- anything already in sight
	for _, u in ipairs({ "target", "mouseover", "focus" }) do Look(u) end
	if C_NamePlate and C_NamePlate.GetNamePlates then
		for _, p in ipairs(C_NamePlate.GetNamePlates() or {}) do if p.namePlateUnitToken then Look(p.namePlateUnitToken) end end
	end
end

local ev = CreateFrame("Frame"); NS.PF("RareCheck:163", ev)
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "NAME_PLATE_UNIT_ADDED", "UPDATE_MOUSEOVER_UNIT",
	"PLAYER_TARGET_CHANGED", "PLAYER_REGEN_ENABLED" }) do pcall(ev.RegisterEvent, ev, e) end
ev:SetScript("OnEvent", function(_, e, unit)
	if e == "PLAYER_ENTERING_WORLD" or e == "ZONE_CHANGED_NEW_AREA" then C_Timer.After(1.5, Enter); return end
	if not instKey then return end
	if e == "NAME_PLATE_UNIT_ADDED" then Look(unit)
	elseif e == "UPDATE_MOUSEOVER_UNIT" then Look("mouseover")
	elseif e == "PLAYER_TARGET_CHANGED" then Look("target")
	elseif e == "PLAYER_REGEN_ENABLED" then SetNext() end
end)

-- /qb rares: show or hide;  /qb rares off|on: the window when entering a dungeon;  /qb rares add Name: one more to check here
function NS.RareCheckCommand(rest)
	local d = db()
	rest = rest or ""
	local add = rest:match("^add%s+(.+)$")
	if add then
		local _, _, _, _, _, _, _, id = GetInstanceInfo()
		if not (d and id and IsInInstance()) then Say("go into the dungeon first, then add its rare."); return end
		d.rareAdd = d.rareAdd or {}; d.rareAdd[id] = d.rareAdd[id] or {}
		table.insert(d.rareAdd[id], add)
		instKey = nil; Enter(); Say(add .. " added to this dungeon's rare check.")
		return
	end
	if rest == "off" or rest == "on" then
		if d then d.rareCheck = (rest == "on") end
		Say("rare check when you enter a dungeon: " .. rest .. ".")
		instKey = nil; Enter()
		return
	end
	if InCombatLockdown() then Say("not in a fight."); return end
	if win and win:IsShown() then win:Hide()
	elseif #list > 0 then if not win then Build() end; Refresh(); win:Show()
	else Say("no rares known for this place - /qb rares add Name adds one.") end
end
