-- Pint's Quest Book: chains among WoW Forever's own quests, worked out from Wowhead's quest givers (November 18, 2026):
-- when a quest is handed in to the very NPC who gives the next quest number, that next quest is its follow-up
-- (Premiere Parts, handed in to Nami, opens her Crate Expectations). chain[id] = the step before it. Forever only.
if not PintsQuestWowhead then return end
local C = PintsQuestWowhead.chain or {}
PintsQuestWowhead.chain = C
for id, prev in pairs({
[86792]=86791,[86797]=86796,[86798]=86797,[86813]=86812,[86926]=86925,[86927]=86926,[88758]=88757,[88813]=88812,[89038]=89037,[91209]=91208,
[91548]=91547,[91569]=91568,[91611]=91610,[91755]=91754,[91859]=91858,[91860]=91859,[91861]=91860,[91862]=91861,[91921]=91920,[92009]=92008,
[92015]=92014,[92017]=92016,[92110]=92109,[92329]=92328,[92458]=92457,[92459]=92458,[92461]=92460,[92463]=92462,[92465]=92464,[92472]=92471,
[92644]=92643,[92683]=92682,[92684]=92683,[92685]=92684,[92745]=92744,[92748]=92747,[92749]=92748,[92750]=92749,[92752]=92751,[92753]=92752,
[92847]=92846,[92881]=92880,[92894]=92893,[93035]=93034,[93160]=93159,[93465]=93464,[93679]=93678,[93685]=93684,[93787]=93786,[93927]=93926,
[94481]=94480,[94485]=94484,[94486]=94485,[94487]=94486,[94488]=94487,[94489]=94488,[94491]=94490,[94533]=94532,[94614]=94613,[94615]=94614,
[94618]=94617,[94669]=94668,[94670]=94669,[94679]=94678,[94734]=94733,[94745]=94744,[94793]=94792,[94818]=94817,[94843]=94842,[94886]=94885,
[94889]=94888,[94890]=94889,[94891]=94890,[94893]=94892,[94897]=94896,[94925]=94924,[94928]=94927,[94947]=94946,[94974]=94973,[94981]=94980,
[94998]=94997,[95108]=95107,[95119]=95118,[95123]=95122,[95124]=95123,[95126]=95125,[95148]=95147,[95163]=95162,[95261]=95260,[95264]=95263,
[95284]=95283,[95285]=95284,[95295]=95294,[95317]=95316,[95319]=95318,[95326]=95325,[95327]=95326,[95350]=95349,[95379]=95378,[95425]=95424,
[95432]=95431,[95433]=95432,[95495]=95494,[95569]=95568,[95602]=95601,[95643]=95642,[95787]=95786,[95788]=95787,[95885]=95884,[95925]=95924,
[95984]=95983,[96082]=96081,[96083]=96082,[96084]=96083,[96085]=96084,[96104]=96103,[96105]=96104,[96108]=96107,[96109]=96108,[96126]=96125,
[96139]=96138,[96302]=96301,[96392]=96391,[96603]=96602,[96629]=96628,[96773]=96772,[96775]=96774,[96782]=96781,[96783]=96782,[96784]=96783,
[96785]=96784,[96786]=96785,[96798]=96797,[96898]=96897,[96899]=96898,[96931]=96930,[96999]=96998,[97001]=97000,[97007]=97006,[97010]=97009,
[97048]=97047,[97169]=97168,[97175]=97174,[97178]=97177,[97179]=97178,[97282]=97281,[97332]=97331,[98070]=98069,[98095]=98094,[98156]=98155,
[98190]=98189,[98246]=98245,[98252]=98251,[98299]=98298,[98341]=98340,[98418]=98417,[98477]=98476,[99047]=99046,[99049]=99048,[99128]=99127,
[99129]=99128,[99130]=99129,[99131]=99130,[99159]=99158,[99160]=99159,[99162]=99161,[99192]=99191,[99193]=99192,[99194]=99193,[99197]=99196,
[99198]=99197,[99199]=99198,[99258]=99257,
}) do if not C[id] then C[id] = prev end end
-- steps found from guides rather than the givers (wow-professions.com: Threading a Solution needs Blight No More done;
-- Executor Arren's The Adventurer comes after his The Scarlet Crusade, as its text says)
-- Gorn One Eye's Timbermaw chain (Wowhead's series): Timbermaw Reinforcements > Chieftain Bloodmaw > Blackmaw
-- Counter-Offensive > Blackmaw Reclamation
for id, prev in pairs({ [95769] = 95026, [96656] = 381, [87346] = 86798, [86814] = 87346, [92065] = 86814,
	[97009] = 91877, [96003] = 92960, [96025] = 96003,
	[93422] = 93127 }) do if not C[id] then C[id] = prev end end
-- (Maerion's Misery: Maerion Thaelemaches isn't at his spot on Mount Hyjal until Demon Hunter's Hunter sends you to him)
-- (Elaena Moonwhisper, Mount Hyjal: Siphoned Ephemeral Essence > Drawing Down the Malevolent > As the Crow Flies -
-- "Thank you for your help")
-- (Blackthorne Blackout, Rhylin Stonethorn: after Summit Sentries - Wowhead comments)

-- Tarren Mill: Scout Support (and Valuable Vantages after it) opens once the second Battle of Hillsbrad (the peasants)
-- is done (Wowhead comments, Nov 2026)
C[98094] = C[98094] or 528
C[98095] = C[98095] or 98094
-- Dalaran: Shrewd Negotiations comes after Heart of Disruption, after Blood in the Streets, after Key to the City
C[97287] = C[97287] or 96984
C[96984] = C[96984] or 92434
C[92434] = C[92434] or 93680
-- ...and Blood in the Streets also waits for Dalaran Patrols (Wordeen's step after Prison Break In) - "with you having
-- dealt with their patrols" (Wowhead's Horde attunement guide: Key to the City and Dalaran Patrols both, then Blood)
do
	local R = PintsQuestReqs
	if R and R.c and R.q then
		R.c[90007] = R.c[90007] or { 8, 93680, 0, 0, 0, 0 }
		R.c[90008] = R.c[90008] or { 8, 545, 0, 0, 0, 0 }
		R.c[90009] = R.c[90009] or { -1, 90007, 90008, 0, 0, 0 }
		R.q[92434] = R.q[92434] or { 0, 0, 0, 0, 0, 0, 90009 }
	end
end
-- Zephras Isle: each quest's place in its Wowhead quest series (December 2026), where the chains above don't have it
for id, prev in pairs({
[92461]=92460,[92465]=92464,[92467]=92466,[92470]=92469,[92472]=92470,[92517]=92514,[92528]=92529,[92529]=93036,[92550]=92528,[92579]=92550,[92640]=94568,[92682]=92679,[92703]=92693,[92834]=92840,[92840]=99260,[92850]=92849,[92860]=92834,[92947]=93065,[93065]=92640,[93089]=94369,[93090]=93836,[93161]=93173,[93738]=93737,[93836]=92646,[93927]=93926,[94369]=93835,[94568]=92644,[94946]=93089,[94947]=94946,[95349]=93090,[95350]=95349,[96996]=97205,[99260]=92850
}) do C[id] = C[id] or prev end
-- Badlands: Warlord Goretooth's Blood and Thunder (WoW Forever's own) comes before his Warlord's Command (Onyxia's attunement)
C[4903] = C[4903] or 98325
-- from each quest's Wowhead page (December 2026): its place in its quest series, and prerequisites players named in the
-- comments ("requires quest X", "available after completing X"). Where a chain above already says, it wins.
for id, prev in pairs({
[86747]=86746,[86791]=86752,[86804]=86799,[86812]=86927,[86925]=86804,[90865]=94782,[91497]=3505,[91500]=91497,[91531]=91500,[91547]=91538,
[91685]=91569,[92008]=96796,[92011]=92009,[92169]=90647,[92171]=93773,[92317]=96939,[92328]=92011,[92335]=96931,[92343]=92346,[92422]=99156,
[92500]=92171,[92515]=93461,[92519]=97539,[92612]=96131,[92743]=1369,[92833]=92169,[92841]=92743,[92844]=92841,[92849]=92699,[92873]=92847,
[92893]=92873,[93016]=96018,[93034]=1373,[93041]=93035,[93044]=93041,[93045]=93044,[93066]=92893,[93072]=93066,[93122]=93058,[93128]=93122,
[93188]=93072,[93196]=93188,[93269]=93406,[93341]=93394,[93394]=93016,[93404]=93594,[93406]=93197,[93546]=93450,[93547]=93407,[93567]=92102,
[93601]=93404,[93604]=93601,[93684]=93679,[93773]=95006,[93831]=92111,[93848]=92833,[94727]=94680,[94733]=94964,[94737]=94734,[94739]=94670,
[94744]=95428,[94962]=94739,[94963]=94961,[94964]=94962,[94965]=94737,[94971]=97022,[95006]=96209,[95034]=96204,[95036]=95034,[95063]=94965,
[95111]=95036,[95125]=95111,[95183]=95424,[95288]=93976,[95293]=95288,[95296]=95294,[95309]=95285,[95312]=95383,[95321]=95312,[95322]=95295,
[95325]=95322,[95383]=95296,[95417]=95424,[95418]=95427,[95420]=95418,[95427]=95601,[95472]=95321,[95483]=96369,[95561]=95951,[95601]=95417,
[95682]=95663,[95774]=4921,[95817]=95816,[95818]=95817,[95820]=95819,[95883]=95884,[96003]=92960,[96010]=92914,[96018]=96010,[96026]=95183,
[96060]=93546,[96131]=96321,[96204]=91862,[96209]=92612,[96255]=96435,[96322]=96255,[96369]=95454,[96558]=93567,[96796]=94479,[96930]=93773,
[96983]=96959,[97176]=97177,[97177]=97175,[97289]=97288,[97290]=97289,[97291]=97290,[97292]=97291,[97328]=97329,[97986]=8152,[97987]=98109,
[98109]=97986,[98342]=98341,[98362]=98739,[98738]=98404,[98739]=98342,[98823]=95664,[99187]=93030,
}) do C[id] = C[id] or prev end
-- Grom'gol, Kin'weelay's Drowned City chain (Warcraft Tavern and Conquest Capped guides, Dec 2026): The Vile Reef >
-- The Gurubashi Legends of Old > Locating the Lost City > The Drowned City > A Tale Spun Around the Fire; Commander
-- Aggro'gosh's The Only Good Brinescale... after his Enemies in the Water. (The Gurubashi Legends of Old isn't in
-- Wowhead's Forever list, so it's added here.)
local N, G = PintsQuestWowhead.new, PintsQuestWowhead.giv
if N and not N[95748] then N[95748] = { "The Gurubashi Legends of Old", 40, 30, 1, 33, 0 } end
if G and not G[95748] then G[95748] = { "Kin'weelay", "Stranglethorn Vale", 32.2, 27.8, "Kin'weelay", "Stranglethorn Vale", 32.2, 27.8 } end
for id, prev in pairs({ [95748] = 629, [95770] = 95748, [95775] = 95770, [96078] = 95775, [95776] = 95773 }) do
	C[id] = C[id] or prev
end
-- The Cozy Sleeping Bag chain (level 14+; Wowhead's quest pages and its Cozy Sleeping Bag guide, Dec 2026): none of
-- it is in Wowhead's Forever quest list, so the quests, where each step is and what to do are added here. Horde start
-- in The Barrens and Alliance in Westfall (the same two spots, reversed); Stepping Stones is on a Nailed Plank where
-- that first quest ends.
do
	local W = PintsQuestWowhead
	local N, G = W.new, W.giv
	W.text = W.text or {}
	local T = W.text
	local horde = UnitFactionGroup and UnitFactionGroup("player") ~= "Alliance"
	local BAR, WF = { "The Barrens", 46.7, 74.3 }, { "Westfall", 37.0, 50.0 }
	local STEPS = {
		-- id, title, level, min level, faction (0 both/1 Horde/2 Alliance), zone, start, start spot, end, end spot
		{ 79007, "... and that note you found", 22, 14, 1, 17, "Burned-Out Remains", BAR, "Burned-Out Remains", WF },
		{ 79008, "... and that note you found", 22, 14, 2, 40, "Burned-Out Remains", WF, "Burned-Out Remains", BAR },
		{ 79192, "Stepping Stones", 24, 14, 0, 406, "Nailed Plank", horde and WF or BAR, "Pocket Litter", { "Stonetalon Mountains", 40.6, 52.4 } },
		{ 79980, "Scramble", 24, 14, 0, 406, "Pocket Litter", { "Stonetalon Mountains", 40.6, 52.4 }, "Mound of Dirt", { "Stonetalon Mountains", 39.6, 49.8 } },
		{ 79974, "Wet Job", 32, 14, 0, 406, "Mound of Dirt", { "Stonetalon Mountains", 39.6, 49.8 }, "Eagle Figurine", { "Loch Modan", 49.4, 12.9 } },
		{ 79975, "Eagle's Fist", 32, 14, 0, 38, "Eagle Figurine", { "Loch Modan", 49.4, 12.9 }, "Messenger Bag", { "Hillsbrad Foothills", 87.3, 49.6 } },
		{ 79976, "This Must Be The Place", 32, 14, 0, 267, "Messenger Bag", { "Hillsbrad Foothills", 87.3, 49.6 }, "Hastily Rolled-Up Satchel", { "Hillsbrad Foothills", 87.3, 49.6 } },
	}
	for _, s in ipairs(STEPS) do
		if N and not N[s[1]] then N[s[1]] = { s[2], s[3], s[4], s[5], s[6], 0 } end
		if G and not G[s[1]] then G[s[1]] = { s[7], s[8][1], s[8][2], s[8][3], s[9], s[10][1], s[10][2], s[10][3] } end
	end
	T[79007] = { "Find the Burned-Out Remains in the cart wreckage at the Alexston Farmstead in Westfall (37, 50). (Horde: the chain starts at the burnt tower south of Camp Taurajo in The Barrens, 46.7, 74.3.)",
		"\"Not all that burns is lost. Find the twin land, find the place.\"" }
	T[79008] = { "Find the Burned-Out Remains at the burnt tower south of Camp Taurajo in The Barrens (46.7, 74.3). (Alliance: the chain starts at the Alexston Farmstead in Westfall, 37, 50.)",
		"\"Not all that burns is lost. Find the twin land, find the place.\"" }
	T[79192] = { "Take the path northeast of Sun Rock Retreat in Stonetalon Mountains (50.9, 52.3) up to the abandoned camp (40.6, 52.4) and click the Pocket Litter on top of a box. Optional there: light the campfire (Rekindle) with the Simple Wood and Flint and Tinder." }
	T[79980] = { "From the abandoned camp, climb the hill straight north, then jump across from the edge to the Mound of Dirt (39.6, 49.8) and click it." }
	T[79974] = { "Loch Modan Dam (49.4, 12.9): jump onto the carved heads facing the Wetlands to reach the Eagle Figurine and click it. Horde: Alliance guards on the roads in - a potion of invisibility or a careful route helps." }
	T[79975] = { "Thoradin's Wall, on the Hillsbrad/Arathi border: from the cart on the Hillsbrad side (87.3, 49.6) climb into the wall (a jumping puzzle - turn speed boosts off), go through the room in the wall and look outside to the right for the hanging Messenger Bag." }
	T[79976] = { "Click the Hastily Rolled-Up Satchel just below the Messenger Bag in Thoradin's Wall for the Cozy Sleeping Bag (lie in it for up to +3% experience for two hours)." }
	-- the chain, step by step (Stepping Stones after either faction's first quest)
	for id, prev in pairs({ [79980] = 79192, [79974] = 79980, [79975] = 79974, [79976] = 79975 }) do C[id] = C[id] or prev end
	local R = PintsQuestReqs
	if R and R.c and R.q then
		R.c[90104] = R.c[90104] or { 8, 79007, 0, 0, 0, 0 }
		R.c[90105] = R.c[90105] or { 8, 79008, 0, 0, 0, 0 }
		R.c[90106] = R.c[90106] or { -2, 90104, 90105, 0, 0, 0 }
		R.q[79192] = R.q[79192] or { 0, 0, 0, 0, 0, 0, 90106 }
	end
end

-- Hilda the Breaker (As Above, So Below) and Ephram Barbaro (The One That Got Away), west of Brill in Tirisfal Glades,
-- only turn up once Bandarion Keep and A Righteous Cause are both done (seen in game, December 2026)
do
	local R = PintsQuestReqs
	if R and R.c and R.q then
		R.c[90010] = R.c[90010] or { 8, 96899, 0, 0, 0, 0 }
		R.c[90011] = R.c[90011] or { 8, 96896, 0, 0, 0, 0 }
		R.c[90012] = R.c[90012] or { -1, 90010, 90011, 0, 0, 0 }
		R.q[99152] = R.q[99152] or { 0, 0, 0, 0, 0, 0, 90012 }
		R.q[99153] = R.q[99153] or { 0, 0, 0, 0, 0, 0, 90012 }
	end
end

-- Riverglades (Horde), checked against the Series on each quest's Wowhead page (December 26, 2026). These replace
-- the steps guessed from the givers, some of which were wrong or missing - quests showed on the map before the game
-- would give them (Clugfist's Decree, Might Makes Right, Rumblings of Discontent, Stick 'Em...).
--   Twilight Missives > Digging for Answers > The Purple Ones > (Purple Ones at Clubtoe + Sickening Lights) >
--   Twilight No More! > Spread the Word > Land of Giants > (Might Makes Right + Unworthy Champion) > Clugfist's Decree >
--   The Wayward Warrior > Rumblings of Discontent > Rise Up! > Death to the Executioner
--   Borrowed Blades > The Goblin Trader > Smuggler's Paradise > Smuggler's Special;  Fetch 'n' Fletch > Stick 'Em
-- From Da'grosh (no series on Wowhead; the Alliance side's twin chain is Carving a Path > Bring Me His Head):
-- Break Their Chains after The Wayward Warrior, Bring Me His Head after Carving a Path. The Monster Surfaces (the
-- sea monster) after It Takes Guts.
for id, prev in pairs({
	[93976] = 93788, [95417] = 94727, [95601] = 95417, [95602] = 95417, [95427] = 95601, [95424] = 95420, [95425] = 95420,
	[95428] = 95424, [95431] = 94744, [95955] = 95951, [94748] = 94744, [94768] = 94745, [95267] = 95261,
}) do C[id] = prev end
do
	local R = PintsQuestReqs
	if R and R.c and R.q then
		-- both side quests before the next step: Twilight No More! needs Sickening Lights too, Clugfist's Decree needs
		-- Unworthy Champion too
		R.c[90020] = R.c[90020] or { 8, 95602, 0, 0, 0, 0 }
		R.q[95427] = R.q[95427] or { 0, 0, 0, 0, 0, 0, 90020 }
		R.c[90021] = R.c[90021] or { 8, 95425, 0, 0, 0, 0 }
		R.q[95428] = R.q[95428] or { 0, 0, 0, 0, 0, 0, 90021 }
	end
end

-- givers Wowhead places that players don't find offering the quest there: off the map until the game offers it to you
-- (Recorder.lua). State Secrets has a Horde (Nazgrel, Orgrimmar) and an Alliance (Renzik, Stormwind) version; Rix
-- Xizzix's own one in Booty Bay isn't offered to a Horde player there (seen in game, December 2026).
PintsQuestWowhead.unseen = PintsQuestWowhead.unseen or {}
for _, id in ipairs({ 96379 }) do table.insert(PintsQuestWowhead.unseen, id) end
