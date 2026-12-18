-- /qbperf: which part of the Quest Book is using the time and making the junk. Times every event and update script of
-- the book's own frames and every NS.* / PintsQuestBook.* function for a while, then lists the heaviest.
--   /qbperf        measure the next 10 seconds
--   /qbperf login  measure the first 30 seconds after your next login or /reload (the heavy time)
local ADDON, NS = ...
local frames = {}
function NS.PF(label, f) frames[#frames + 1] = { label, f } end

local stats, undo, running = {}, {}, false
local clock = debugprofilestop
local function mem() return collectgarbage("count") end
local function Wrap(label, fn)
  local s = stats[label] or { 0, 0, 0 }; stats[label] = s
  return function(...)
    local t0, m0 = clock(), mem()
    local a, b, c, d, e, f, g, h = fn(...)
    s[1] = s[1] + clock() - t0
    local dm = mem() - m0; if dm > 0 then s[2] = s[2] + dm end
    s[3] = s[3] + 1
    return a, b, c, d, e, f, g, h
  end
end
local function Start()
  if running then return end
  running = true; wipe(stats); wipe(undo)
  for _, e in ipairs(frames) do
    local label, f = e[1], e[2]
    for _, script in ipairs({ "OnUpdate", "OnEvent" }) do
      local old = f:GetScript(script)
      if old then
        local w = Wrap(label .. " " .. script, old)
        f:SetScript(script, w)
        undo[#undo + 1] = function() if f:GetScript(script) == w then f:SetScript(script, old) end end
      end
    end
  end
  for _, tbl in ipairs({ { "NS.", NS }, { "QB.", _G.PintsQuestBook } }) do
    local prefix, t = tbl[1], tbl[2]
    if type(t) == "table" then
      for k, v in pairs(t) do
        if type(v) == "function" and k ~= "PF" then
          local w = Wrap(prefix .. k, v)
          t[k] = w
          undo[#undo + 1] = function() if t[k] == w then t[k] = v end end
        end
      end
    end
  end
end
local function Stop(secs)
  for _, u in ipairs(undo) do u() end
  wipe(undo); running = false
  local list = {}
  for k, s in pairs(stats) do if s[3] > 0 then list[#list + 1] = { k, s[1], s[2], s[3] } end end
  local P = function(m) print("|cffffd100Quest Book perf:|r " .. m) end
  P(("heaviest over %d seconds (time, junk made, calls; functions inside others count in both):"):format(secs))
  table.sort(list, function(a, b) return a[2] > b[2] end)
  P("by time")
  for i = 1, math.min(8, #list) do local e = list[i]; print(("  %s  %.0f ms  %.0f KB  x%d"):format(e[1], e[2], e[3], e[4])) end
  table.sort(list, function(a, b) return a[3] > b[3] end)
  P("by junk made")
  for i = 1, math.min(8, #list) do local e = list[i]; print(("  %s  %.0f KB  %.0f ms  x%d"):format(e[1], e[3], e[2], e[4])) end
end
local function Measure(secs)
  Start()
  print(("|cffffd100Quest Book perf:|r measuring for %d seconds..."):format(secs))
  C_Timer.After(secs, function() Stop(secs) end)
end

SLASH_PINTSQBPERF1 = "/qbperf"
SlashCmdList.PINTSQBPERF = function(msg)
  if (msg or ""):lower():find("login") then
    PintsQuestBookDB = PintsQuestBookDB or {}
    PintsQuestBookDB.perfAtLogin = true
    print("|cffffd100Quest Book perf:|r will measure the first 30 seconds after your next login or /reload.")
  else
    Measure(10)
  end
end
-- (registered in the book's first file, so it starts before the rest of the book does its login work)
local lf = CreateFrame("Frame")
lf:RegisterEvent("PLAYER_LOGIN")
lf:SetScript("OnEvent", function()
  if PintsQuestBookDB and PintsQuestBookDB.perfAtLogin then
    PintsQuestBookDB.perfAtLogin = nil
    Measure(30)
  end
end)
