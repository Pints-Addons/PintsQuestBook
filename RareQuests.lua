-- Pint's Quest Book: creatures whose drop starts a quest (Owatanka's Tailspike, Harvester's Head, Sharptalon's Claw...),
-- from the CMaNGOS Classic world database (https://github.com/cmangos/classic-db, GPL). The rare finder lists them with
-- the rares, and their page says which quest the drop starts. add[id] = { name, subname, minLevel, maxLevel, elite (1/0),
-- creature type, { map, worldX, worldY, ... }, { itemID, drop%, ... } }; qitem[itemID] = { quest, quality, name }.
local ADDON, NS = ...
local D = _G.PintsRareData
if not D then return end
D.qitem = D.qitem or {}
local ADD = {
[100]={"Gruff Swiftbite","",12,12,0,7,{0,-9930.9,573.5,0,-9945.9,621.0,0,-9981.2,566.1,0,-10017.0,654.1,0,-10082.8,635.4},{1307,80.0}},
[1493]={"Mok'rash","",50,50,1,5,{0,-14236.2,737.0},{3985,86.5}},
[3204]={"Gazz'uz","",14,14,0,7,{1,1454.2,-4701.8,1,1497.5,-4744.1,1,1470.5,-4706.1,1,1465.8,-4683.7},{4903,100.0}},
[3253]={"Silithid Harvester","",24,24,0,10,{1,-3122.2,-1741.9},{5138,100.0}},
[3472]={"Washte Pawne","",25,25,0,1,{1,-3849.8,-1749.8,1,-3716.8,-1917.6,1,-3449.9,-1917.6,1,-3783.5,-2184.3},{5103,100.0}},
[3473]={"Owatanka","",24,24,0,1,{1,-2515.5,-2383.8,1,-2379.9,-2383.3,1,-2616.6,-2017.2,1,-2584.9,-1849.9},{5102,100.0}},
[3474]={"Lakota'mani","",22,22,0,1,{1,-1852.7,-2181.0,1,-1950.4,-1950.0,1,-1981.6,-2452.5,1,-1716.9,-2051.6},{5099,100.0}},
[4130]={"Silithid Searcher","",32,33,0,10,{1,-6489.5,-3590.5,1,-6416.3,-3413.2,1,-6353.7,-3414.1,1,-6386.2,-3509.2,1,-6410.9,-3589.9},{5877,100.0}},
[4132]={"Silithid Ravager","",36,36,0,10,{1,-6381.5,-3442.1},{5877,100.0}},
[5477]={"Noboru the Cudgel","",39,39,0,7,{0,-10146.4,-3500.4},{6196,100.0}},
[5797]={"Aean Swiftriver","Alliance Outrunner",25,25,1,7,{1,-3771.2,-2292.3},{10621,100.0}},
[5833]={"Margol the Rager","",48,48,1,1,{0,-7324.4,-1963.3},{10000,100.0}},
[9046]={"Scarshield Quartermaster","Scarshield Legion",55,55,1,7,{0,-7575.1,-1290.0},{18987,100.0}},
[10617]={"Galak Messenger","",26,26,0,7,{1,-4937.5,-2168.1},{12564,100.0}},
[10648]={"Xavaric","",55,55,0,3,{1,6276.5,-604.8},{11668,100.0}},
[10738]={"High Chief Winterfall","",59,59,1,7,{1,6726.3,-5276.1},{12842,100.0}},
[12676]={"Sharptalon","",31,31,0,1,{1,1979.8,-2624.1},{16305,100.0}},
[12677]={"Shadumbra","",28,28,0,1,{1,2518.4,-1615.7},{16304,100.0}},
[12678]={"Ursangous","",25,25,0,1,{1,2166.5,-592.9},{16303,100.0}},
[12759]={"Tideress","",27,27,0,4,{1,1958.4,-945.9},{16408,100.0}},
[14475]={"Rex Ashil","",57,57,1,10,{1,-6611.2,943.3},{20944,100.0}},
}
local QITEM = {
[1307]={123,1,"Gold Pickup Schedule"},
[3985]={8552,2,"Monogrammed Sash"},
[4903]={832,1,"Eye of Burning Shadow"},
[5138]={897,1,"Harvester's Head"},
[5103]={885,1,"Washte Pawne's Feather"},
[5102]={884,1,"Owatanka's Tailspike"},
[5099]={883,1,"Hoof of Lakota'mani"},
[5877]={1148,1,"Cracked Silithid Carapace"},
[6196]={1392,0,"Noboru's Cudgel"},
[10621]={3513,1,"Runed Scroll"},
[10000]={3181,1,"Margol's Horn"},
[18987]={7761,1,"Blackhand's Command"},
[12564]={4881,1,"Assassination Note"},
[11668]={939,1,"Flute of Xavaric"},
[12842]={5123,1,"Crudely-written Log"},
[16305]={2,2,"Sharptalon's Claw"},
[16304]={24,2,"Shadumbra's Head"},
[16303]={23,2,"Ursangous's Paw"},
[16408]={1918,2,"Befouled Water Globe"},
[20944]={8740,2,"Tactical Task Briefing IX"},
}
for item, t in pairs(QITEM) do
	D.qitem[item] = t
	if D.items and not D.items[item] then D.items[item] = { t[3], t[2] } end
end
for id, a in pairs(ADD) do
	local r = D.rares[id]
	if not r then D.rares[id] = { a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], qs = "added" }   -- (a named creature, not a rare)
	else r.qs = r.qs or "rare" end
end
-- quest -> the creature whose drop starts it (for showing where it roams when you hover its "!")
D.qnpc = D.qnpc or {}
for id, a in pairs(ADD) do
	for k = 1, #a[8], 2 do local qi = QITEM[a[8][k]]; if qi then D.qnpc[qi[1]] = id end end
end
-- the quest item stays on the rare's loot list (WoW Forever's drop lists, put in at login, leave quest items out)
local function KeepQuestDrops()
	for id, a in pairs(ADD) do
		local r = D.rares[id]
		if r then
			r[8] = r[8] or {}
			for k = 1, #a[8], 2 do
				local has = false
				for j = 1, #r[8], 2 do if r[8][j] == a[8][k] then has = true end end
				if not has then table.insert(r[8], 1, a[8][k + 1]); table.insert(r[8], 1, a[8][k]) end
			end
		end
	end
end
KeepQuestDrops()
local f = CreateFrame("Frame"); NS.PF("RareQuests:83", f)
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function() C_Timer.After(0, KeepQuestDrops) end)
