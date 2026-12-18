-- Pint's Quest Book: going into a dungeon with a group - a window of the quests in your log for that dungeon that can
-- be shared, which of your party already have each one, and a Share button (or Share all) to hand them out.
-- It comes up once each time you enter a dungeon in a group; /qb share brings it back. /qb shareoff turns it off.
local ADDON, NS = ...

local function DB() return NS.DB and NS.DB() end
local function Secret(v) return type(issecretvalue) == "function" and issecretvalue(v) end
local function ZoneName(id)
	if not id then return nil end
	local Z = NS.ZONES and NS.ZONES[id]
	if id > 0 and C_Map and C_Map.GetAreaInfo then local n = C_Map.GetAreaInfo(id); if n and n ~= "" then return n end end
	return Z and Z[1]
end
local function Norm(s) return s and s:lower():gsub("^the ", ""):gsub("[^%a]", "") end

-- the quests in your log: { id, title, index, header, level }
local function LogQuests()
	local out, header = {}, nil
	if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
		for i = 1, C_QuestLog.GetNumQuestLogEntries() do
			local q = C_QuestLog.GetInfo(i)
			if q then
				if q.isHeader then header = q.title
				elseif q.questID and q.questID > 0 and not q.isHidden then out[#out + 1] = { id = q.questID, title = q.title, index = i, header = header, level = q.level } end
			end
		end
	elseif GetNumQuestLogEntries then
		for i = 1, GetNumQuestLogEntries() do
			local title, level, _, isHeader, _, _, _, id = GetQuestLogTitle(i)
			if isHeader then header = title elseif id then out[#out + 1] = { id = id, title = title, index = i, header = header, level = level } end
		end
	end
	return out
end
local function Pushable(q)
	if C_QuestLog and C_QuestLog.IsPushableQuest then local ok, p = pcall(C_QuestLog.IsPushableQuest, q.id); if ok and not Secret(p) then return p end end
	if SelectQuestLogEntry and GetQuestLogPushable then SelectQuestLogEntry(q.index); return GetQuestLogPushable() end
	return true
end
local function UnitOn(unit, q)
	if C_QuestLog and C_QuestLog.IsUnitOnQuest then local ok, on = pcall(C_QuestLog.IsUnitOnQuest, unit, q.id); if ok and not Secret(on) then return on end end
	if IsUnitOnQuest then local ok, on = pcall(IsUnitOnQuest, q.index, unit); if ok and not Secret(on) then return on and on ~= 0 end end
end
local function Party()
	local out = {}
	local n = (GetNumSubgroupMembers and GetNumSubgroupMembers()) or (GetNumPartyMembers and GetNumPartyMembers()) or 0
	for k = 1, n do
		local u = "party" .. k
		local name = UnitName(u)
		if name and not Secret(name) then out[#out + 1] = { unit = u, name = name } end
	end
	return out
end
-- this dungeon's quests from your log: by the book's zone for the quest, or the log's own heading
local function ForDungeon(name)
	local D = NS.Data and NS.Data()
	local want, out = Norm(name), {}
	for _, q in ipairs(LogQuests()) do
		local dq = D and D.quests and D.quests[q.id]
		local z = dq and dq[4]
		if z and NS.REMAP and NS.REMAP[z] then z = NS.REMAP[z] end
		local zn = ZoneName(z)
		local hit = (zn and Norm(zn) == want) or (q.header and Norm(q.header) == want)
		-- (a quest whose zone is a dungeon that shares this one's start: Blackrock Spire for upper and lower)
		if not hit and zn and want and #want > 6 and (Norm(zn):find(want, 1, true) or want:find(Norm(zn), 1, true)) then hit = true end
		if hit then q.shareable = Pushable(q); out[#out + 1] = q end
	end
	table.sort(out, function(a, b) return (a.level or 0) < (b.level or 0) end)
	return out
end

local function Push(q)
	if C_QuestLog and C_QuestLog.SetSelectedQuest then C_QuestLog.SetSelectedQuest(q.id)
	elseif SelectQuestLogEntry then SelectQuestLogEntry(q.index) end
	if QuestLogPushQuest then QuestLogPushQuest() end
end

local win, rows = nil, {}
local function Build()
	win = CreateFrame("Frame", "PintsQuestBookShare", UIParent, "BackdropTemplate")
	win:SetSize(460, 120); win:SetPoint("TOP", 0, -150); win:SetFrameStrata("DIALOG"); win:SetClampedToScreen(true)
	win:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border", tile = true, tileSize = 32, edgeSize = 24, insets = { left = 6, right = 6, top = 6, bottom = 6 } })
	win:SetMovable(true); win:EnableMouse(true); win:RegisterForDrag("LeftButton")
	win:SetScript("OnDragStart", win.StartMoving); win:SetScript("OnDragStop", win.StopMovingOrSizing)
	win.title = win:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"); win.title:SetPoint("TOP", 0, -16)
	win.sub = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); win.sub:SetPoint("TOP", win.title, "BOTTOM", 0, -4)
	local close = CreateFrame("Button", nil, win, "UIPanelCloseButton"); close:SetPoint("TOPRIGHT", -4, -4)
	win.all = CreateFrame("Button", nil, win, "UIPanelButtonTemplate"); win.all:SetSize(110, 22); win.all:SetPoint("BOTTOMLEFT", 16, 14)
	win.all:SetText("Share all")
	win.later = CreateFrame("Button", nil, win, "UIPanelButtonTemplate"); win.later:SetSize(110, 22); win.later:SetPoint("BOTTOMRIGHT", -16, 14)
	win.later:SetText("Not now"); win.later:SetScript("OnClick", function() win:Hide() end)
	tinsert(UISpecialFrames, "PintsQuestBookShare")
end
local function Row(i)
	local r = rows[i]
	if r then return r end
	r = CreateFrame("Frame", nil, win); r:SetSize(428, 34)
	r.t = r:CreateFontString(nil, "OVERLAY", "GameFontNormal"); r.t:SetPoint("TOPLEFT", 0, 0); r.t:SetWidth(330); r.t:SetJustifyH("LEFT")
	r.p = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); r.p:SetPoint("TOPLEFT", r.t, "BOTTOMLEFT", 8, -2); r.p:SetWidth(330); r.p:SetJustifyH("LEFT")
	r.b = CreateFrame("Button", nil, r, "UIPanelButtonTemplate"); r.b:SetSize(80, 22); r.b:SetPoint("RIGHT", 0, 0); r.b:SetText("Share")
	rows[i] = r
	return r
end
function NS.ShareWindow(force)
	local db = DB()
	if not force and db and db.dungeonShare == false then return end
	local inside, kind = IsInInstance()
	if not inside or (kind ~= "party" and kind ~= "raid") then if force then print("|cffd4a24cQuest Book|r: not in a dungeon.") end return end
	local name = GetInstanceInfo()
	if not name or Secret(name) then return end
	local quests = ForDungeon(name)
	local party = Party()
	if #quests == 0 then if force then print("|cffd4a24cQuest Book|r: none of your quests are for " .. name .. ".") end return end
	if #party == 0 and not force then return end
	if not win then Build() end
	win.title:SetText("Quests for " .. name)
	win.sub:SetText(#party > 0 and "Share them with your party - names in green already have it" or "You're not in a group - nobody to share with yet")
	local y, toShare = -56, {}
	for i, q in ipairs(quests) do
		local r = Row(i)
		r:ClearAllPoints(); r:SetPoint("TOPLEFT", 16, y)
		r.t:SetText(("|cff8a7050[%s]|r %s"):format(q.level or "?", q.title or ("Quest " .. q.id)))
		local has, lacks = {}, {}
		for _, m in ipairs(party) do
			local on = UnitOn(m.unit, q)
			if on then has[#has + 1] = "|cff40ff40" .. m.name .. "|r"
			elseif on == false then lacks[#lacks + 1] = "|cffff8060" .. m.name .. "|r"
			else lacks[#lacks + 1] = "|cffaaaaaa" .. m.name .. "?|r" end
		end
		local ptxt = (#has > 0 and ("Has it: " .. table.concat(has, ", ")) or "") .. ((#has > 0 and #lacks > 0) and "   " or "") .. (#lacks > 0 and ("Needs it: " .. table.concat(lacks, ", ")) or "")
		if not q.shareable then ptxt = "|cff888888Can't be shared|r" .. (ptxt ~= "" and ("   " .. ptxt) or "") end
		r.p:SetText(ptxt)
		local can = q.shareable and #party > 0 and #lacks > 0
		r.b:SetEnabled(can and true or false)
		r.b:SetScript("OnClick", function(self) Push(q); self:SetText("Shared"); self:Disable() end)
		r.b:SetText("Share")
		if can then toShare[#toShare + 1] = { q = q, b = r.b } end
		r:Show()
		y = y - 38
	end
	for i = #quests + 1, #rows do rows[i]:Hide() end
	win.all:SetEnabled(#toShare > 0)
	win.all:SetScript("OnClick", function()
		-- one at a time, a moment apart (the game drops shares sent all at once)
		for k, t in ipairs(toShare) do
			C_Timer.After((k - 1) * 1.2, function() Push(t.q); t.b:SetText("Shared"); t.b:Disable() end)
		end
		win.all:Disable()
	end)
	win:SetHeight(-y + 46)
	win:Show()
end

-- once per dungeon entry (not again for a reload or a death run inside the same one)
local lastKey
local f = CreateFrame("Frame"); NS.PF("DungeonShare:156", f)
f:RegisterEvent("PLAYER_ENTERING_WORLD"); f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:SetScript("OnEvent", function()
	local inside, kind = IsInInstance()
	if not inside or (kind ~= "party" and kind ~= "raid") then lastKey = nil; return end
	local name, _, _, _, _, _, _, id = GetInstanceInfo()
	local key = tostring(id or name)
	if key == lastKey then return end
	lastKey = key
	C_Timer.After(4, function() pcall(NS.ShareWindow) end)
end)
