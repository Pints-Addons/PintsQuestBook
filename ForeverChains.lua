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
-- Zephras Isle: each quest's place in its Wowhead quest series (December 2026), where the chains above don't have it
for id, prev in pairs({
[92461]=92460,[92465]=92464,[92467]=92466,[92470]=92469,[92472]=92470,[92517]=92514,[92528]=92529,[92529]=93036,[92550]=92528,[92579]=92550,[92640]=94568,[92682]=92679,[92703]=92693,[92834]=92840,[92840]=99260,[92850]=92849,[92860]=92834,[92947]=93065,[93065]=92640,[93089]=94369,[93090]=93836,[93161]=93173,[93738]=93737,[93836]=92646,[93927]=93926,[94369]=93835,[94568]=92644,[94946]=93089,[94947]=94946,[95349]=93090,[95350]=95349,[96996]=97205,[99260]=92850
}) do C[id] = C[id] or prev end
-- Badlands: Warlord Goretooth's Blood and Thunder (WoW Forever's own) comes before his Warlord's Command (Onyxia's attunement)
C[4903] = C[4903] or 98325
