-- Pints Quest Book: quest objective areas drawn as soft, see-through shading on the world map and the minimap,
-- each quest in its own colour (see Areas.lua). Overlapping spots run together into one area.
local ADDON, NS = ...
-- Compatibility: WoW Forever runs on the modern game client, where these older functions moved or were renamed.
local MouseIsOver = MouseIsOver or function(f, top, bottom, left, right)
	if not (f and f.IsMouseOver) then return false end
	-- (the modern client refuses to measure some frames, and may answer "secret": both count as "no")
	local ok, r = pcall(f.IsMouseOver, f, top or 0, bottom or 0, left or 0, right or 0)
	if not ok or (type(issecretvalue) == "function" and issecretvalue(r)) then return false end
	return r and true or false
end
local GetMouseFocus = GetMouseFocus or function() local t = GetMouseFoci and GetMouseFoci(); return t and t[1] end

local function db() return NS.DB and NS.DB() end
local R_YARDS = 42          -- radius of each spot (cells are ~45 yards apart, so neighbours merge)
local MAP_ALPHA, MINI_ALPHA = 0.45, 0.2       -- (minimap: soft - the spots overlap and add up)
local DISC = "Interface\\CHARACTERFRAME\\TempPortraitAlphaMask"

local function On()
  local d = db(); local m = d and d.map
  return m and m.enabled and m.qareas
end

-- Quest givers who walk a beat (Gordo, on the road to Brill): while one of their quests is waiting for you, the path
-- they walk is shaded in the "!" gold; the same for one who takes a quest you've finished. (Data: Patrols.lua.)
local PATROL_YARDS = 14
local function Patrols()
  local out = {}
  local P, d = _G.PintsQuestPatrols, db()
  local m = d and d.map
  if not (P and On() and NS.Status and NS.Valid) then return out end
  local D = NS.Data and NS.Data()
  local function add(t, give)
    for qid, i in pairs(t) do
      if NS.Valid[qid] and P.paths[i] then
        local st, q = NS.Status(qid), D and D.quests[qid]
        local ok
        if give then ok = m.qavail and st == "available" and (m.qlow or not (q and NS.IsTrivial and NS.IsTrivial(q[2])))
        else ok = m.qturn and st == "ready" end
        if ok then
          local o = out[i]
          if not o then o = { path = P.paths[i], quests = {} }; out[i] = o end
          local drop = give and P.drop and P.drop[qid]
          o.quests[#o.quests + 1] = ("[%d] %s"):format(q and q[2] or 0, (q and q[1]) or ("quest " .. qid))
            .. (drop and "  |cffa0a0a0(its drop starts the quest)|r" or give and "  |cffa0a0a0(to pick up)|r" or "  |cffa0a0a0(to hand in)|r")
        end
      end
    end
  end
  add(P.give, true); add(P.take, false)
  for _, o in pairs(out) do
    table.sort(o.quests)
    o.tip = { qid = "patrol:" .. o.path[1], title = o.path[1] .. " walks this gold path", obj = "", lines = o.quests,
      note = "Follow it to find them.", r = 1, g = 0.82, b = 0 }
  end
  return out
end

-- hovering a "!" (or "?") on the map: the path of the one who gives (or takes) its quests, shown while you hover -
-- even with quest-area shading off
local hoverPaths, hoverRoam
local ROAM_YARDS = 38
function NS.HoverPaths(quests, kind)
  local P, R, list, roam = _G.PintsQuestPatrols, _G.PintsRareData, nil, nil
  if quests then
    for _, qid in ipairs(quests) do
      local i = P and ((kind == "qturn" and P.take[qid]) or (kind ~= "qturn" and P.give[qid]))
      if i and P.paths[i] then list = list or {}; list[i] = true
      elseif kind ~= "qturn" and R and R.qnpc and R.qnpc[qid] and R.rares[R.qnpc[qid]] then
        -- no set route (it wanders): every place it's been seen, as a soft area
        roam = roam or {}; roam[R.qnpc[qid]] = true
      end
    end
  end
  if not list and not hoverPaths and not roam and not hoverRoam then return end
  hoverPaths, hoverRoam = list, roam
  if WorldMapFrame and WorldMapFrame:IsShown() and NS.DrawMapAreas then NS.DrawMapAreas() end
end

---------------------------------------------------------------- world map
local overlay, mapTex, mapBlobs = nil, {}, {}
local function Canvas()
  if not WorldMapFrame then return end
  return (WorldMapFrame.GetCanvas and WorldMapFrame:GetCanvas()) or (WorldMapFrame.ScrollContainer and WorldMapFrame.ScrollContainer.Child)
end
-- yards across and down a zone map
local sizeCache = {}
local function ZoneYards(mapID)
  if sizeCache[mapID] then return sizeCache[mapID][1], sizeCache[mapID][2] end
  local w, h
  if NS.MapToWorld then
    local c1, a1, b1 = NS.MapToWorld(mapID, 0, 0)
    local c2, a2, b2 = NS.MapToWorld(mapID, 100, 100)
    if c1 and c2 then h, w = math.abs(a1 - a2), math.abs(b1 - b2) end   -- (north, west) order
  end
  if not (w and w > 0) and C_Map.GetMapWorldSize then w, h = C_Map.GetMapWorldSize(mapID) end
  if w and w > 0 then sizeCache[mapID] = { w, h } end
  return w, h
end

local function MapTex(i)
  local t = mapTex[i]
  if t then return t end
  t = overlay:CreateTexture(nil, "ARTWORK")
  t:SetTexture(DISC)
  mapTex[i] = t
  return t
end

function NS.DrawMapAreas()
  local canvas = Canvas()
  if not canvas then return end
  if not overlay then
    overlay = CreateFrame("Frame", nil, canvas)
    overlay:SetAllPoints(canvas)
    overlay:SetFrameLevel(canvas:GetFrameLevel() + 1)
    overlay.t = 0
    -- hover: name the quests under the cursor (the shading itself can't take the mouse)
    overlay:SetScript("OnUpdate", function(self, el)
      self.t = self.t + el
      if self.t < 0.1 then return end
      self.t = 0
      -- (measured by hand: the modern client won't always say whether the mouse is over the map)
      local s = self:GetEffectiveScale()
      local cx, cy = GetCursorPosition()
      local L, T = self:GetLeft(), self:GetTop()
      local inside = false
      if L and T and self:IsVisible() and #mapBlobs > 0 then
        cx, cy = cx / s - L, T - cy / s
        inside = cx >= 0 and cy >= 0 and cx <= self:GetWidth() and cy <= self:GetHeight()
        -- and only within the part of the map you can see (it can be zoomed in)
        local sc = WorldMapFrame.ScrollContainer
        if inside and sc and sc.GetLeft and sc:GetLeft() then
          local x, y = select(1, GetCursorPosition()) / sc:GetEffectiveScale(), select(2, GetCursorPosition()) / sc:GetEffectiveScale()
          inside = x >= sc:GetLeft() and x <= sc:GetRight() and y >= sc:GetBottom() and y <= sc:GetTop()
        end
      end
      if not inside then
        if self.tip then if GameTooltip:GetOwner() == self then GameTooltip:Hide() end; self.tip = nil end
        return
      end
      local hits, seen = {}, {}
      for _, b in ipairs(mapBlobs) do
        local dx, dy = (cx - b[1]) / b[3], (cy - b[2]) / b[4]
        if dx * dx + dy * dy <= 1 then
          local key = b[5].qid .. b[5].obj
          if not seen[key] then seen[key] = true; hits[#hits + 1] = b[5] end
        end
      end
      local focus = GetMouseFoci and GetMouseFoci()[1] or (GetMouseFocus and GetMouseFocus())
      -- our own ! ? icons have their own tooltip; a tooltip something else is showing (the game's quest areas) wins
      local busy = focus and focus.pinTemplate == "PintsStorybookPinTemplate"
      if not busy and GameTooltip:IsShown() and GameTooltip:GetOwner() ~= self then busy = true end
      if #hits == 0 or busy then
        if self.tip then if GameTooltip:GetOwner() == self then GameTooltip:Hide() end; self.tip = nil end
        return
      end
      GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
      local last
      for _, p in ipairs(hits) do
        if p.title ~= last then GameTooltip:AddLine(p.title, p.r, p.g, p.b); last = p.title end
        if p.lines then
          for _, l in ipairs(p.lines) do GameTooltip:AddLine("     - " .. l, 1, 1, 1) end
          if p.note then GameTooltip:AddLine("     " .. p.note, 0.6, 0.6, 0.6) end
        else
          local txt = p.obj
          -- ("Smuggled Goods (Eastsea Buccaneer)": the objective's line, then who drops it)
          local base, from = (p.obj or ""):match("^(.-)%s*(%b())%s*$")
          base = base or p.obj
          for j = 1, (p.index and GetNumQuestLeaderBoards and GetNumQuestLeaderBoards(p.index) or 0) do
            local t = GetQuestLogLeaderBoard(j, p.index)
            if type(t) == "string" and base and t:find(base, 1, true) then txt = t .. (from and ("  |cff9a9a9a" .. from .. "|r") or ""); break end
          end
          if txt then GameTooltip:AddLine("     - " .. txt, 1, 1, 1) end
        end
      end
      GameTooltip:Show()
      self.tip = true
    end)
  end
  wipe(mapBlobs)
  local n = 0
  local mapID = WorldMapFrame:GetMapID()
  local info = mapID and C_Map.GetMapInfo(mapID)
  if On() and info and (info.mapType or 0) >= 3 and NS.AreaPins then
    local zw, zh = ZoneYards(mapID)
    local w, h = canvas:GetWidth(), canvas:GetHeight()
    if zw and zw > 0 and w > 0 then
      local rx, ry = R_YARDS / zw * w, R_YARDS / zh * h
      for _, p in ipairs(NS.AreaPins(mapID)) do
        n = n + 1
        local t = MapTex(n)
        local x, y = p.x * w, p.y * h
        t:ClearAllPoints(); t:SetPoint("CENTER", overlay, "TOPLEFT", x, -y)
        t:SetSize(rx * 2, ry * 2)
        t:SetVertexColor(p.r, p.g, p.b, MAP_ALPHA)
        t:Show()
        mapBlobs[n] = { x, y, rx, ry, p }
      end
      -- patrolling quest givers' paths
      local px, py = PATROL_YARDS / zw * w, PATROL_YARDS / zh * h
      for _, o in pairs(Patrols()) do
        local p = o.path
        for k = 3, #p - 1, 2 do
          local _, mid, x, y = NS.Locate(p[2], p[k], p[k + 1])
          if mid and mid ~= mapID and NS.MapProject then x, y = NS.MapProject(mid, x, y, mapID); mid = x and mapID end
          if mid == mapID then
            n = n + 1
            local t = MapTex(n)
            x, y = x / 100 * w, y / 100 * h
            t:ClearAllPoints(); t:SetPoint("CENTER", overlay, "TOPLEFT", x, -y)
            t:SetSize(px * 2, py * 2)
            t:SetVertexColor(1, 0.82, 0, MAP_ALPHA)
            t:Show()
            mapBlobs[n] = { x, y, px, py, o.tip }
          end
        end
      end
    end
  end
  -- the hovered "!"'s wanderer: where it's been seen
  if hoverRoam and info and (info.mapType or 0) >= 3 and NS.Locate then
    local zw, zh = ZoneYards(mapID)
    local w, h = canvas:GetWidth(), canvas:GetHeight()
    if zw and zw > 0 and w > 0 then
      local rx, ry = ROAM_YARDS / zw * w, ROAM_YARDS / zh * h
      for id in pairs(hoverRoam) do
        local sp = _G.PintsRareData.rares[id][7] or {}
        for k = 1, #sp - 2, 3 do
          local _, mid, x, y = NS.Locate(sp[k], sp[k + 1], sp[k + 2])
          if mid and mid ~= mapID and NS.MapProject then x, y = NS.MapProject(mid, x, y, mapID); mid = x and mapID end
          if mid == mapID then
            n = n + 1
            local t = MapTex(n)
            x, y = x / 100 * w, y / 100 * h
            t:ClearAllPoints(); t:SetPoint("CENTER", overlay, "TOPLEFT", x, -y)
            t:SetSize(rx * 2, ry * 2)
            t:SetVertexColor(1, 0.82, 0, MAP_ALPHA * 0.8)
            t:Show()
          end
        end
      end
    end
  end
  -- the hovered "!"'s path (unless it's shaded already)
  if hoverPaths and info and (info.mapType or 0) >= 3 and NS.Locate then
    local zw, zh = ZoneYards(mapID)
    local w, h = canvas:GetWidth(), canvas:GetHeight()
    local shown = On() and Patrols() or {}
    if zw and zw > 0 and w > 0 then
      local px, py = PATROL_YARDS / zw * w, PATROL_YARDS / zh * h
      for i in pairs(hoverPaths) do
        local p = _G.PintsQuestPatrols.paths[i]
        if p and not shown[i] then
          for k = 3, #p - 1, 2 do
            local _, mid, x, y = NS.Locate(p[2], p[k], p[k + 1])
            if mid and mid ~= mapID and NS.MapProject then x, y = NS.MapProject(mid, x, y, mapID); mid = x and mapID end
            if mid == mapID then
              n = n + 1
              local t = MapTex(n)
              x, y = x / 100 * w, y / 100 * h
              t:ClearAllPoints(); t:SetPoint("CENTER", overlay, "TOPLEFT", x, -y)
              t:SetSize(px * 2, py * 2)
              t:SetVertexColor(1, 0.82, 0, MAP_ALPHA)
              t:Show()
            end
          end
        end
      end
    end
  end
  for i = n + 1, #mapTex do mapTex[i]:Hide() end
end

---------------------------------------------------------------- minimap
local mini, miniTex, mask = nil, {}, nil
-- holes in the shading where you and your party are, so the game's arrow and party dots (drawn under add-ons) show through
local HOLE = "Interface\\AddOns\\PintsQuestBook\\Hole"
local holes = {}
local spots, spotsAt = {}, nil
local spotsGen, A = 0, {}   -- (the last minimap shading: redrawn only when something changed)
local MINI_YARDS = {
  outdoor = { [0] = 466.67, 400, 333.33, 266.67, 200, 133.33 },
  indoor  = { [0] = 300, 240, 180, 120, 80, 50 },
}

-- all unfinished-objective spots of your quests on this continent (refreshed as the quest log changes)
local function Collect(cont)
  spotsGen = spotsGen + 1
  wipe(spots)
  for _, o in pairs(Patrols()) do
    local p = o.path
    if p[2] == cont then
      for k = 3, #p - 1, 2 do
        spots[#spots + 1] = { p[k], p[k + 1], 1, 0.82, 0, title = o.tip.title, obj = o.tip.obj, lines = o.tip.lines, note = o.tip.note, rad = PATROL_YARDS }
      end
    end
  end
  if not On() or not NS.LogQuests then return end
  local A = _G.PintsQuestAreas; if not A then return end
  for qid, q in pairs(NS.LogQuests()) do
    local objs = A[qid]
    if objs and not q.complete then
      local r, g, b = NS.QuestColor(qid)
      for _, o in ipairs(objs) do
        if not NS.ObjectiveDone or not NS.ObjectiveDone(q.index, o[1]) then
          for k = 2, #o, 3 do
            if o[k] == cont then spots[#spots + 1] = { o[k + 1], o[k + 2], r, g, b, title = q.title, obj = o[1], index = q.index } end
          end
        end
      end
    end
  end
end
function NS.RefreshAreaSpots() spotsAt = nil end
-- /qb areas: where the nearest quest-area spots are, worked out both ways (for checking the map against the minimap)
-- /qb areas <part of a quest's name>: that quest alone - whether the book has areas for it, and where each one lands
function NS.AreaDebug(filter)
  local P = function(m) print("|cffd4a24cQuest Book areas:|r " .. m) end
  if filter then
    local found = false
    for qid, q in pairs(NS.LogQuests and NS.LogQuests() or {}) do
      if type(q.title) == "string" and q.title:lower():find(filter, 1, true) then
        found = true
        local objs = _G.PintsQuestAreas and _G.PintsQuestAreas[qid]
        P(("%s (%d): %s, %d objective area%s%s"):format(q.title, qid, q.complete and "complete" or "not complete", objs and #objs or 0,
          (objs and #objs == 1) and "" or "s", objs and "" or " - the book has none"))
        for _, o in ipairs(objs or {}) do
          local done = NS.ObjectiveDone and NS.ObjectiveDone(q.index, o[1])
          local zn, mid, x, y = NS.Locate(o[2], o[3], o[4])
          P(("  %s: %s, %d spots; first %s/%.0f/%.0f -> %s %s %.1f, %.1f"):format(tostring(o[1]), done and "DONE (hidden)" or "shown",
            math.floor((#o - 1) / 3), tostring(o[2]), o[3] or 0, o[4] or 0, tostring(mid), tostring(zn), x or -1, y or -1))
        end
        for j = 1, (GetNumQuestLeaderBoards and GetNumQuestLeaderBoards(q.index) or 0) do
          local t, _, fin = GetQuestLogLeaderBoard(j, q.index)
          P(("  objective %d: %s%s"):format(j, tostring(t), fin and " (finished)" or ""))
        end
      end
    end
    if not found then P("no quest in your log matches \"" .. filter .. "\".") end
    return
  end
  local py, px, _, cont = UnitPosition("player")
  if not py or (issecretvalue and (issecretvalue(py) or issecretvalue(px))) then P("the game won't give your position here."); return end
  local mapID = C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
  local pos = mapID and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(mapID, "player")
  local mx, my = pos and pos:GetXY()
  P(("you: world %.0f, %.0f (cont %s)  map %s %.1f, %.1f  minimap radius %s yards"):format(py, px, tostring(cont), tostring(mapID), (mx or 0) * 100, (my or 0) * 100,
    tostring(NS.MinimapRadius and math.floor(NS.MinimapRadius() + 0.5))))
  Collect(cont); spotsAt = nil
  local list = {}
  for _, s in ipairs(spots) do
    local dn, dw = s[1] - py, s[2] - px
    list[#list + 1] = { s, math.sqrt(dn * dn + dw * dw), dn, dw }
  end
  table.sort(list, function(a, b) return a[2] < b[2] end)
  for i = 1, math.min(4, #list) do
    local s, d, dn, dw = list[i][1], list[i][2], list[i][3], list[i][4]
    local zn, mid, x, y = NS.Locate(cont, s[1], s[2])
    P(("%s - %s: %.0f yd away (%.0f north, %.0f west)  -> map %s %s %.1f, %.1f"):format(s.title or "?", s.obj or "?", d, dn, dw, tostring(mid), tostring(zn), x or -1, y or -1))
  end
  if #list == 0 then P("no quest areas on this continent.") end
end

local function MiniTex(i)
  local t = miniTex[i]
  if t then return t end
  t = mini:CreateTexture(nil, "ARTWORK")
  t:SetTexture(DISC)
  if mask then t:AddMaskTexture(mask) end
  for _, h in ipairs(holes) do pcall(t.AddMaskTexture, t, h) end
  miniTex[i] = t
  return t
end

-- the minimap's hover tooltip (our own, so nothing else that holds the game's tooltip can block it)
local MT = CreateFrame("GameTooltip", "PintsQuestBookMiniTip", UIParent, "GameTooltipTemplate")
MT:SetFrameStrata("TOOLTIP")
-- tracking herbs or minerals? The game draws its gathering dots under add-on graphics (they can't be put on top), so
-- while you track either, the quest shading on the minimap goes much fainter and the dots show through it
local TRACK_NAMES
local function TrackingNodes()
  if not TRACK_NAMES then
    TRACK_NAMES = {}
    local GSI = GetSpellInfo or function(id) local i = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(id); return i and i.name end
    for _, id in ipairs({ 2383, 2580 }) do local n = GSI(id); if n then TRACK_NAMES[n] = true end end
  end
  if C_Minimap and C_Minimap.GetNumTrackingTypes and C_Minimap.GetTrackingInfo then
    for i = 1, (C_Minimap.GetNumTrackingTypes() or 0) do
      local info = C_Minimap.GetTrackingInfo(i)
      local name, active
      if type(info) == "table" then name, active = info.name, info.active else name, _, active = C_Minimap.GetTrackingInfo(i) end
      if active and name and TRACK_NAMES[name] then return true end
    end
  elseif GetTrackingTexture then
    local tex = GetTrackingTexture()
    return tex == 133939 or tex == 136025 or (type(tex) == "string" and (tex:find("Herb") or tex:find("Mining") or tex:find("Ore")) and true) or false
  end
  return false
end
local trackAt, tracking = 0, false

local function DrawMini()
  if not Minimap or not Minimap:IsVisible() then return end
  if not mini then
    mini = CreateFrame("Frame", nil, Minimap)
    mini:SetAllPoints(Minimap)
    mini:SetFrameLevel(Minimap:GetFrameLevel() + 2)
    -- keep the shading inside the round minimap
    if mini.CreateMaskTexture then
      mask = mini:CreateMaskTexture()
      mask:SetTexture(DISC, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
      mask:SetAllPoints(Minimap)
      -- (the game allows 3 masks per texture: the round minimap edge, you, and the nearest party member)
      for k = 1, 2 do
        local h = mini:CreateMaskTexture()
        h:SetTexture(HOLE, "CLAMPTOWHITE", "CLAMPTOWHITE")
        h:SetSize(1, 1); h:SetPoint("CENTER", UIParent, "BOTTOMLEFT", -500, -500)
        holes[k] = h
      end
    end
  end
  local n = 0
  local px, py, _, cont = UnitPosition("player")
  if issecretvalue and (issecretvalue(px) or issecretvalue(py)) then px, py = nil, nil end   -- (WoW Forever can hide your position)
  local d = db()
  if px and On() and d.map.minimap then
    if not spotsAt or spotsAt ~= cont then Collect(cont); spotsAt = cont end
    local radius = NS.MinimapRadius and NS.MinimapRadius() or 133
    local half = Minimap:GetWidth() / 2
    local rot = GetCVar("rotateMinimap") == "1" and GetPlayerFacing and (GetPlayerFacing() or 0) or nil
    if rot and issecretvalue and issecretvalue(rot) then rot = nil end
    local cs, sn = rot and math.cos(rot) or 1, rot and math.sin(rot) or 0
    local size = R_YARDS / radius * half * 2
    local alpha = MINI_ALPHA * (d.map.miniAlpha or 1)
    if GetTime() - trackAt > 1 then trackAt = GetTime(); local ok, t = pcall(TrackingNodes); tracking = ok and t end
    if tracking and d.map.nodeFade ~= false then alpha = alpha * 0.35 end
    -- you: always the middle of the minimap; party members: where they are (when the game says)
    if holes[1] then
      holes[1]:ClearAllPoints(); holes[1]:SetSize(24, 24); holes[1]:SetPoint("CENTER", Minimap, "CENTER", 0, 0)
      -- the nearest party member on the minimap
      local bx, by, bd
      for k = 1, 4 do
        local qy, qx = UnitPosition("party" .. k)
        if qy and qx and not (issecretvalue and (issecretvalue(qy) or issecretvalue(qx))) and UnitExists("party" .. k) then
          local x, y = -(qx - py), qy - px
          local dd = x * x + y * y
          if dd < radius * radius and (not bd or dd < bd) then bx, by, bd = x, y, dd end
        end
      end
      local h = holes[2]
      h:ClearAllPoints()
      if bx then
        if rot then bx, by = bx * cs + by * sn, -bx * sn + by * cs end
        h:SetSize(16, 16); h:SetPoint("CENTER", Minimap, "CENTER", bx / radius * half, by / radius * half)
      else
        h:SetSize(1, 1); h:SetPoint("CENTER", UIParent, "BOTTOMLEFT", -500, -500)
      end
    end
    if A.x == px and A.y == py and A.rot == rot and A.r == radius and A.h == half and A.a == alpha and A.g == spotsGen then
      n = A.n
    else
    for _, s in ipairs(spots) do
      local north, west = s[1] - px, s[2] - py
      if math.abs(north) < radius + R_YARDS and math.abs(west) < radius + R_YARDS then
        local x, y = -west, north
        if rot then x, y = x * cs + y * sn, -x * sn + y * cs end
        n = n + 1
        local t = MiniTex(n)
        t:ClearAllPoints(); t:SetPoint("CENTER", Minimap, "CENTER", x / radius * half, y / radius * half)
        local sz = s.rad and size * s.rad / R_YARDS or size
        t:SetSize(sz, sz)
        t:SetVertexColor(s[3], s[4], s[5], s.rad and math.min(1, alpha * 1.5) or alpha)
        t.sp = s
        t:Show()
      end
    end
    A.x, A.y, A.rot, A.r, A.h, A.a, A.g, A.n = px, py, rot, radius, half, alpha, spotsGen, n
    end
  else A.x = nil end
  for i = n + 1, #miniTex do miniTex[i]:Hide() end
  -- hovering a spot: which quest it's for and what to do there. (Worked out from the drawn shading itself: each disc
  -- under the cursor, measured as a circle - no map maths to go wrong.)
  local over = false
  local cx, cy = GetCursorPosition()
  if n > 0 then
    -- the cursor inside the round minimap (measured, as the modern client won't always say whether the mouse is over it)
    local mx, my = Minimap:GetCenter()
    local msc = Minimap:GetEffectiveScale()
    if mx then
      local dx, dy, mr = cx / msc - mx, cy / msc - my, Minimap:GetWidth() / 2
      over = dx * dx + dy * dy <= mr * mr
    end
  end
  if over then
    local list, seen = {}, {}
    for i = 1, n do
      local t = miniTex[i]
      local sp = t.sp
      local tx, ty = t:GetCenter()
      if sp and sp.title and tx then
        local sc = t:GetEffectiveScale()
        local r = t:GetWidth() / 2
        local dx, dy = cx / sc - tx, cy / sc - ty
        if dx * dx + dy * dy <= r * r then
          local key = sp.title .. "\0" .. (sp.obj or "")
          if not seen[key] then seen[key] = true; list[#list + 1] = sp end
        end
      end
    end
    if #list > 0 then
      -- (our own tooltip: the game's can be held by the minimap itself, which kept ours from showing)
      local busy = GameTooltip:IsShown() and GameTooltip:GetOwner() ~= Minimap and GameTooltip:GetOwner() ~= mini and GameTooltip:NumLines() > 0
      if not busy then
        MT:SetOwner(mini, "ANCHOR_CURSOR")
        local last
        for _, sp in ipairs(list) do
          if sp.title ~= last then MT:AddLine(sp.title, sp[3], sp[4], sp[5]); last = sp.title end
          -- a walker's path: who and which quests; otherwise the objective with its progress, from your quest log
          if sp.lines then
            for _, l in ipairs(sp.lines) do MT:AddLine("     - " .. l, 1, 1, 1) end
            if sp.note then MT:AddLine("     " .. sp.note, 0.6, 0.6, 0.6) end
          end
          local txt = (not sp.lines) and sp.obj
          for j = 1, (sp.index and GetNumQuestLeaderBoards and GetNumQuestLeaderBoards(sp.index) or 0) do
            local t = GetQuestLogLeaderBoard(j, sp.index)
            if type(t) == "string" and sp.obj and t:find(sp.obj, 1, true) then txt = t; break end
          end
          if txt then MT:AddLine("     - " .. txt, 1, 1, 1) end
        end
        MT:Show()
        mini.tip = true
      elseif mini.tip then mini.tip = nil; MT:Hide() end
      return
    end
  end
  if mini and mini.tip then mini.tip = nil; MT:Hide() end
end

local f = CreateFrame("Frame"); NS.PF("AreaOverlay:513", f)
f.t = 0
f:SetScript("OnUpdate", function(self, el)
  self.t = self.t + el
  if self.t < 0.1 then return end
  self.t = 0
  if PintsQuestBookDB then DrawMini() end
end)
for _, e in ipairs({ "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD", "PLAYER_LEVEL_UP" }) do f:RegisterEvent(e) end
f:SetScript("OnEvent", function()
  C_Timer.After(0.5, function()
    spotsAt = nil
    if WorldMapFrame and WorldMapFrame:IsShown() then NS.DrawMapAreas() end
  end)
end)

---------------------------------------------------------------- minimap tooltip: objectives indented under their quest
-- The game's minimap tooltip lists each quest's name with its objectives below as "- 0/1 ..." lines, all flush left.
-- Indent the objective lines so only the quest names line up on the left.
do
  local function OnMinimap(owner)
    local p, n = owner, 0
    while p and n < 4 do
      if p == Minimap or p == MinimapCluster then return true end
      p = p.GetParent and p:GetParent(); n = n + 1
    end
  end
  local function Secret(v) return type(issecretvalue) == "function" and issecretvalue(v) end
  local busy
  local function Indent(tt)
    if busy or not tt.GetOwner then return end
    local owner = tt:GetOwner()
    if not owner or not OnMinimap(owner) then return end
    local name, changed = tt:GetName(), false
    for i = 1, tt:NumLines() do
      local fs = _G[name .. "TextLeft" .. i]
      local t = fs and fs:GetText()
      if type(t) == "string" and not Secret(t) and t:find("%- ") then
        local s = "\n" .. t
        s = s:gsub("\n(|c%x%x%x%x%x%x%x%x)%- ", "\n%1     - ")
        s = s:gsub("\n%- ", "\n     - ")
        s = s:sub(2)
        if s ~= t then fs:SetText(s); changed = true end
      end
    end
    if changed then busy = true; tt:Show(); busy = false end
  end
  GameTooltip:HookScript("OnShow", Indent)
  hooksecurefunc(GameTooltip, "SetText", Indent)
  hooksecurefunc(GameTooltip, "AddLine", Indent)
end
