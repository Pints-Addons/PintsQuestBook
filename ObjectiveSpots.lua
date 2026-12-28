-- Pint's Quest Book - objective spots you find yourself.
-- Some objectives have no spot in the book (Wowhead has none either: Briny Seafood Stew, Rotflesh Mushroom, Eastsea
-- Powder Keg in the Riverglades...). Whenever one of your objectives goes up - an item looted, a mushroom picked, a
-- mob killed - where you're standing is written down, and from then on that spot is shaded on the map and minimap
-- for that objective, for every character. Objectives the book already has spots for are left as they are.
-- Saved in PintsQuestBookDB.objSpots[questID][objective] = { map, y, x, ... }.   /qb spots clear forgets them.
local ADDON, NS = ...
local MAXPTS, NEAR = 40, 25          -- up to 40 spots per objective; a new one only if 25+ yards from the others

local function DB() local d = _G.PintsQuestBookDB; if not d then return end; d.objSpots = d.objSpots or {}; return d.objSpots end
local function Secret(v) return type(issecretvalue) == "function" and issecretvalue(v) end
-- "0/8 Rotflesh Mushroom", "Rotflesh Mushroom: 0/8", "Eastsea Raider slain: 3/8" -> the objective, and the count
local function Parse(t)
	if type(t) ~= "string" or Secret(t) then return end
	local n, name = t:match("^(%d+)/%d+%s+(.+)$")
	if not n then name, n = t:match("^(.-):%s*(%d+)/%d+") end
	if not (n and name) then return end
	return (name:gsub("%s+$", "")), tonumber(n)
end
-- the book's own spots for this quest already cover that objective
local function Covered(qid, name)
	local A = _G.PintsQuestAreas and _G.PintsQuestAreas[qid]
	local ln = name:lower()
	for _, o in ipairs(A or {}) do
		if not o.learned then
			local base = (o[1] or ""):gsub("%s*%b()%s*$", ""):lower()
			if base ~= "" and ln:find(base, 1, true) then return true end
		end
	end
	return false
end
-- put what you've found into the objective areas (replacing what was put there before)
local function Merge(qid)
	local S = DB(); local A = _G.PintsQuestAreas
	if not (S and A) then return end
	local list = A[qid] or {}
	for i = #list, 1, -1 do if list[i].learned then table.remove(list, i) end end
	for name, pts in pairs(S[qid] or {}) do
		if #pts >= 3 and not Covered(qid, name) then
			local e = { name .. " (where you found it before)", learned = true }
			for _, v in ipairs(pts) do e[#e + 1] = v end
			list[#list + 1] = e
		end
	end
	if #list > 0 then A[qid] = list end
end
local function MergeAll() local S = DB(); for qid in pairs(S or {}) do Merge(qid) end end

local last = {}          -- [qid] = { [objective] = count } as last seen
local function Scan()
	if not (NS.LogQuests and GetNumQuestLeaderBoards and GetQuestLogLeaderBoard) then return end
	local y, x, _, inst = UnitPosition("player")
	local here = y and x and inst and not Secret(y) and not Secret(x) and not Secret(inst)
	local S, changed = DB(), false
	if not S then return end
	for qid, q in pairs(NS.LogQuests()) do
		local prev, now = last[qid], {}
		for j = 1, GetNumQuestLeaderBoards(q.index) or 0 do
			local name, n = Parse((GetQuestLogLeaderBoard(j, q.index)))
			if name then
				now[name] = n
				if here and prev and prev[name] and n > prev[name] then
					local pts = S[qid] and S[qid][name]
					local far = true
					for k = 1, #(pts or {}), 3 do
						if pts[k] == inst and (pts[k + 1] - y) ^ 2 + (pts[k + 2] - x) ^ 2 < NEAR * NEAR then far = false; break end
					end
					if far and (not pts or #pts < MAXPTS * 3) then
						S[qid] = S[qid] or {}; S[qid][name] = pts or {}
						local t = S[qid][name]
						t[#t + 1] = inst; t[#t + 1] = math.floor(y * 10 + 0.5) / 10; t[#t + 1] = math.floor(x * 10 + 0.5) / 10
						Merge(qid); changed = true
					end
				end
			end
		end
		last[qid] = now
	end
	if changed then
		if NS.RefreshAreaSpots then NS.RefreshAreaSpots() end
		if NS.RefreshMap then NS.RefreshMap() end
		if NS.RefreshMinimap then NS.RefreshMinimap(true) end
	end
end

local f = CreateFrame("Frame"); if NS.PF then NS.PF("ObjectiveSpots:93", f) end
f:RegisterEvent("PLAYER_LOGIN"); f:RegisterEvent("QUEST_LOG_UPDATE")
local pending
f:SetScript("OnEvent", function(_, e)
	if e == "PLAYER_LOGIN" then
		-- (after the Forever spots are added at login)
		C_Timer.After(2, function() MergeAll(); Scan() end)
		return
	end
	if pending then return end
	pending = true
	C_Timer.After(0.3, function() pending = nil; pcall(Scan) end)
end)
function NS.ClearObjectiveSpots()
	local S = DB(); local n = 0
	for qid in pairs(S or {}) do n = n + 1; S[qid] = nil; Merge(qid) end
	return n
end
