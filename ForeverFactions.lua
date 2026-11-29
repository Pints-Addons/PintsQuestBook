-- Pint's Quest Book: which faction can take each of WoW Forever's own quests, from Wowhead's WoW Forever quest lists
-- (November 21, 2026), where the first pull had it wrong (Venom Maws is Alliance-only, not for both). 0 both, 1 Horde,
-- 2 Alliance. Forever only.
if not (PintsQuestWowhead and PintsQuestWowhead.new) then return end
local N = PintsQuestWowhead.new
for id, fac in pairs({
[86746]=0,[86777]=1,[86791]=1,[86792]=1,[86796]=1,[86797]=1,[87295]=2,[87492]=0,[90750]=2,[91882]=2,
[92842]=2,[92844]=1,[92847]=1,[92873]=1,[92893]=1,[92894]=1,[93035]=1,[93037]=1,[93044]=2,[93058]=1,
[93062]=1,[93122]=1,[93125]=1,[93188]=1,[93196]=1,[93341]=0,[93450]=0,[94253]=0,[94256]=0,[94262]=0,
[94278]=2,[94291]=1,[94327]=1,[94352]=2,[94356]=2,[95753]=0,[95771]=2,[95819]=1,[96784]=1,[96785]=1,
[96786]=1,[96830]=1,[96833]=2,[96996]=0,[97029]=0,[97169]=2,[97178]=1,[97821]=0,[98096]=2,[98205]=0,
[98215]=0,[98231]=0,[98889]=1,[98890]=1,[98891]=1,[98897]=2,[98898]=2,[98899]=2,[98901]=2,[98904]=2,
[98905]=2,[98907]=1,[98908]=1,[99194]=2,[99435]=2,
}) do if N[id] then N[id][4] = fac end end

-- Classic quests whose faction the book had wrong for Forever (Wowhead's quest lists, every level, November 21, 2026):
-- quests the book had open to both that are one faction's only, and a few it had on the wrong side. Applied as a Forever
-- fix, so Classic Era keeps the book as it was.
local F = PintsQuestWowhead.fix
if F then
	for id, fac in pairs({
[26]=2,[27]=1,[558]=2,[779]=2,[1370]=2,[1373]=2,[1380]=2,[1581]=2,[3741]=2,[4118]=1,
[4222]=1,[4736]=2,[4737]=1,[4967]=1,[4968]=2,[5057]=1,[5234]=1,[5401]=2,[5402]=2,[5403]=2,
[5404]=2,[5405]=1,[5406]=1,[5407]=1,[5408]=1,[7142]=1,[7162]=2,[7163]=1,[7164]=1,[7166]=1,
[7167]=1,[7168]=2,[7169]=2,[7170]=2,[7171]=2,[7172]=2,[7281]=1,[7282]=2,[7501]=2,[7505]=1,
[8053]=2,[8054]=2,[8055]=2,[8056]=1,[8074]=1,[8075]=1,[8149]=2,[8150]=1,[8271]=2,[8272]=1,
[8303]=1,[8305]=1,[8492]=2,[8493]=2,[8494]=2,[8495]=2,[8499]=2,[8503]=2,[8504]=2,[8505]=2,
[8506]=2,[8509]=2,[8510]=2,[8511]=2,[8512]=2,[8513]=2,[8514]=2,[8515]=2,[8516]=2,[8517]=2,
[8518]=2,[8520]=2,[8521]=2,[8522]=2,[8523]=2,[8524]=2,[8525]=2,[8526]=2,[8527]=2,[8528]=2,
[8529]=2,[8532]=1,[8533]=1,[8542]=1,[8543]=1,[8545]=1,[8546]=1,[8549]=1,[8550]=1,[8580]=1,
[8581]=1,[8582]=1,[8583]=1,[8588]=1,[8589]=1,[8590]=1,[8591]=1,[8600]=1,[8601]=1,[8604]=1,
[8605]=1,[8607]=1,[8608]=1,[8609]=1,[8610]=1,[8611]=1,[8612]=1,[8613]=1,[8614]=1,[8615]=1,
[8616]=1,[8751]=1,[8756]=1,[8795]=2,[8796]=2,[8797]=2,[8980]=1,[9026]=2,[9044]=2,[9046]=2,
[9047]=2,[9048]=2,[9049]=2,[9068]=1,[9069]=1,[9070]=1,[9071]=1,[9072]=1,[9073]=1,[9074]=1,
[9075]=1,[9197]=2,[9238]=2,[9239]=2,[9240]=2,[9250]=1,[9251]=1,[9259]=1,[9261]=2,[9262]=2,
[9263]=1,[9264]=1,[9266]=1,[9267]=1,[9268]=1,[9339]=2,[9365]=1,
	}) do
		if F[id] then F[id][4] = fac else F[id] = { nil, nil, nil, fac, "" } end
	end
end

-- Barkskin Burrow (Mount Hyjal): its furbolgs only offer their quests once the Burrow is at least neutral to you - work
-- your way up with Brerufa's and the Matriarch's quests first (Windswept Wards showed while still hostile)
local R = PintsQuestReqs
if R and R.q then
	for _, id in ipairs({ 91697, 93825, 93826, 93827, 93828, 93830, 93831, 93832, 93833, 93834, 94504, 95107, 95108, 95273, 96666 }) do
		R.q[id] = R.q[id] or { 0, 0, 2747, 0, 0, 0, 0 }
	end
end

-- quests a profession opens (Wowhead's WoW Forever pages and comments): A Pain in the Neck (Pa'zula, Sen'jin Village)
-- only appears to enchanters
if R and R.q then
	for id, need in pairs({ [96873] = { 333, 1 } }) do
		R.q[id] = R.q[id] or { need[1], need[2], 0, 0, 0, 0, 0 }
	end
end

-- quests offered once another is in your log (or done): Challenger of the Gods (the Bookshelf, Mount Hyjal) only once
-- you have Ve'han's Fall (Wowhead comments)
if R and R.q and R.c then
	local n = 900000
	for id, host in pairs({ [93521] = 92833 }) do
		n = n + 3
		R.c[n + 1] = { 9, host, 0, 0, 0, 0 }            -- in your log
		R.c[n + 2] = { 8, host, 0, 0, 0, 0 }            -- or handed in
		R.c[n] = { -2, n + 1, n + 2, 0, 0, 0 }
		if not R.q[id] then R.q[id] = { 0, 0, 0, 0, 0, 0, n } end
	end
end
