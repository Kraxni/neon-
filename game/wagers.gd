extends RefCounted
## Reasons to go back in: a clock on every hour, three wagers in each, all
## seven champions without a break, and each of them again with more to say. The rules
## themselves are in outing.gd, and the long night has its own page in
## small_hours.gd.

# Seconds for gold, silver and bronze.
const TIMES = [[155,205,280],[185,245,335],[170,225,310],[160,210,290],[190,250,345],[215,285,390],[210,280,385]]
# What stands in the way of a run and has nothing to do with running. In a
# time trial all of this has already been solved.
const PUZZLES = [
	["crates","dewfire","tiles0","tray0"],
	["coolant","press1","mirrors2","bottles1"],
	["lullaby","shelf","dream","reading2"],
	["rods","mirrors4","hopscotch3"],
	["vault5","nocturne","constellation","drawers4"],
	["unwind","file6","signature","prism5","primer"],
	["gears7b","lastsong","sorting6","diary6"]]

# kind: ring (a fight), gap (the hidden course), ride, chase or deck.
# at: the ring, ride, chase or deck it happens in.
# The rest are the terms, each read by outing.gd:
#   hurts   hearts that may be lost        knocks  knocks or stumbles allowed
#   hearts  hearts to start with           falls   falls allowed
#   limit   seconds                        only    the one element allowed
#   by      what counts: plunge, cast, blast or riposte
#   heft    weight of the spirit           haste   pace of everybody else
#   late    everyone works overtime        candle  seconds until a heart burns down
#   turn    seconds until the element changes by itself
const WAGERS = [
	{"id":"spill","hour":0,"kind":"ring","at":"husks1","hurts":0,"name":"Nothing Lost",
		"rule":"Clear three waves without being touched",
		"waves":[[[-3,-3,7,2],[3,-3,7,2],[0,-5,0,2]],[[0,-5,1,2],[-4,-2,7,2],[4,-2,7,2],[0,-2,0,2]],[[-3,-4,0,2],[3,-4,0,2],[0,-5,4,2],[0,-2,7,2]]]},
	{"id":"pouffe","hour":0,"kind":"gap","at":"goal","limit":48,"falls":1,"name":"The Near Way",
		"rule":"Reach the far end in 48 seconds, with one fall at most"},
	{"id":"milk","hour":0,"kind":"ride","at":"ride0","knocks":1,"haste":1.1,"name":"A Narrow Fire",
		"rule":"Ride the ash to the end with one knock at most. It runs faster now"},
	{"id":"return","hour":1,"kind":"ring","at":"bombs2","by":"blast","limit":100,"name":"Returned",
		"rule":"Only what goes off does any harm. Send it at the others",
		"waves":[[[-3,-4,6,0],[3,-4,6,0],[0,-6,7,0]],[[-4,-3,6,0],[4,-3,6,0],[0,-3,6,0],[-2,-6,7,0],[2,-6,7,0]],[[-4,-2,6,0],[4,-2,6,0],[0,-3,6,0],[-2,-3,6,0],[0,-6,0,0],[3,-6,7,0]]]},
	{"id":"spring","hour":1,"kind":"ride","at":"ride1","knocks":1,"haste":1.22,"name":"Downhill",
		"rule":"Take the cart to the end at a run, with one knock at most"},
	{"id":"stamp","hour":1,"kind":"chase","at":"hammer1","knocks":0,"name":"Under the Press",
		"rule":"Cross the Noon Press without being caught, flattened or dropped"},
	{"id":"hush","hour":2,"kind":"ring","at":"sleepers","by":"cast","hurts":3,"name":"Below a Whisper",
		"rule":"Only casts do any harm. Lose three flames at most",
		"waves":[[[-3,-4,1,3],[3,-4,0,3],[0,-6,7,3]],[[0,-6,11,0],[-4,-3,4,3],[4,-3,7,3]],[[-4,-4,9,3],[4,-4,1,3],[0,-6,10,3],[0,-3,7,3]]]},
	{"id":"doze","hour":2,"kind":"gap","at":"goal","limit":62,"falls":0,"name":"Asleep on Your Feet",
		"rule":"Reach the far end in 62 seconds without one fall"},
	{"id":"hoops","hour":2,"kind":"ride","at":"ride2","knocks":2,"gather":.6,"name":"Every Line",
		"rule":"Fall to the end and bring back six seconds out of every ten"},
	{"id":"heads","hour":3,"kind":"ring","at":"gulls","by":"plunge","limit":140,"name":"Never the Ground",
		"rule":"Only plunges and bounces do any harm",
		"waves":[[[-3,-3,7,2],[3,-3,7,2],[0,-4,7,2]],[[-3,-3,0,2],[3,-3,7,2],[0,-5,1,2]],[[-4,-2,7,2],[4,-2,7,2],[-2,-4,0,2],[2,-4,0,2],[0,-2,7,2]]]},
	{"id":"breath","hour":3,"kind":"gap","at":"goal","hearts":1,"limit":75,"falls":0,"name":"One Flame",
		"rule":"Reach the far end with one flame, no falls, in 75 seconds"},
	{"id":"bridge","hour":3,"kind":"deck","at":"deck3","hurts":2,"haste":1.15,"name":"The Turning Stone",
		"rule":"Clear the turning stone while everything hurries. Lose two flames at most"},
	{"id":"feather","hour":4,"kind":"ring","at":"shadows","heft":.42,"limit":95,"hurts":3,"name":"Without Weight",
		"rule":"You weigh next to nothing. Clear the ring in 95 seconds, losing three flames at most",
		"waves":[[[-4,-3,0,0],[4,-3,9,1],[0,-5,7,2]],[[-4,-4,8,0],[4,-4,7,1],[0,-6,11,3]],[[-5,-2,5,3],[5,-2,5,2],[0,-5,9,1],[0,-2,7,2]]]},
	{"id":"candle","hour":4,"kind":"ring","at":"dark4","candle":9.0,"name":"Both Ends",
		"rule":"A flame burns down every 9 seconds. Every foe gives one back",
		"waves":[[[-3,-3,7,0],[3,-3,7,1],[0,-5,0,2]],[[-4,-3,1,1],[4,-3,7,3],[0,-5,9,2],[0,-2,7,0]],[[-4,-4,8,0],[4,-4,7,1],[0,-6,12,3],[-2,-2,7,2]],[[0,-6,11,3],[-4,-2,7,0],[4,-2,7,1],[0,-3,9,2]]]},
	{"id":"stairs","hour":4,"kind":"chase","at":"night4","knocks":0,"name":"Do Not Look Down",
		"rule":"Climb out of the dark without being caught or falling once"},
	{"id":"manners","hour":5,"kind":"ring","at":"shadow6","by":"riposte","hearts":8,"name":"After You",
		"rule":"Blows count for a moment after a parry or a perfect dodge. You have eight flames",
		"waves":[[[-3,-3,7,1],[3,-3,7,3]],[[0,-5,0,2],[-3,-3,7,0],[3,-3,7,2]],[[-4,-3,0,1],[4,-3,0,3],[0,-5,4,2]]]},
	{"id":"line","hour":5,"kind":"ride","at":"ride5","knocks":1,"haste":1.15,"name":"One Stroke",
		"rule":"Follow the line to its end with one knock at most. It is drawn faster now"},
	{"id":"crayons","hour":5,"kind":"ring","at":"paper5","turn":5.0,"late":true,"name":"The Loose Corner",
		"rule":"Your element changes by itself every 5 seconds, and nothing here flinches",
		"waves":[[[-3,-4,0,1],[3,-4,7,2],[0,-6,7,3]],[[-4,-3,9,0],[4,-3,1,2],[0,-6,7,1]],[[0,-6,8,3],[-4,-3,0,1],[4,-3,9,2],[0,-2,7,0]]]},
	{"id":"overtime","hour":6,"kind":"ring","at":"parade6","late":true,"limit":150,"name":"Long Past",
		"rule":"Clear the ring in 150 seconds. Nothing in it flinches",
		"waves":[[[-4,-3,0,0],[4,-3,9,1],[0,-6,1,2]],[[-5,-2,5,3],[5,-2,5,1],[0,-6,8,2]],[[-4,-4,12,1],[4,-4,9,0],[0,-6,11,3],[0,-3,7,2]]]},
	{"id":"double","hour":6,"kind":"ring","at":"noon7","haste":1.4,"hurts":3,"name":"Twice as Soon",
		"rule":"Everything else moves faster. Lose three flames at most",
		"waves":[[[-3,-3,7,2],[3,-3,7,0],[0,-5,0,1]],[[-4,-3,9,1],[4,-3,0,2],[0,-6,4,3]],[[0,-6,8,2],[-4,-3,7,1],[4,-3,9,3],[0,-2,7,0]]]},
	{"id":"birthday","hour":6,"kind":"gap","at":"goal","hearts":1,"limit":85,"falls":0,"name":"One Breath",
		"rule":"Reach the far end with one flame, no falls, in 85 seconds"}]

# Champions in the order of their hours.
const ROUND = {"name":"All Seven",
	"rule":"Your flames stay lost. Two come back with every hand you stop"}

# The champions again, one at a time and with nobody to help them, each with a
# longer piece to play. The last move of a phrase is still the one that leaves
# it out of breath. Pages are lists of moves, see guardian.gd.
const G = preload("res://game/guardian.gd")
const HURRY = 1.1
const ENCORES = [
	{"title":"The Second Hand","hp":5200,"name":"Never Late",
		"pages":[[G.RUSH,G.FAN,G.PULSE,G.RUSH],[G.FAN,G.DOUBLE,G.RUSH,G.FAN,G.RUSH]]},
	{"title":"The Gnomon","hp":6800,"name":"No Shadow",
		"pages":[[G.HANDS,G.RAIN,G.RUSH],[G.CROSS,G.RUSH,G.HANDS,G.RUSH],[G.RAIN,G.HANDS,G.CROSS,G.PULSE,G.RUSH]]},
	{"title":"The Hush","hp":7800,"name":"Not a Word",
		"pages":[[G.STAFF,G.FAN,G.BOOK],[G.DOUBLE,G.BOOK,G.FAN,G.BOOK],[G.WHEEL,G.STAFF,G.DOUBLE,G.FAN,G.BOOK]]},
	{"title":"The Procession","hp":7200,"name":"Still Carrying",
		"pages":[[G.TRAFFIC,G.PULSE,G.TRAFFIC],[G.RUSH,G.DOUBLE,G.TRAFFIC,G.RUSH],[G.TRAFFIC,G.STAFF,G.PULSE,G.TRAFFIC,G.RUSH]]},
	{"title":"The Minute Hand","hp":5600,"name":"One Minute Left",
		"pages":[[G.RAIN,G.VOLLEY,G.RUSH],[G.RUSH,G.CROSS,G.FAN,G.VOLLEY],[G.FAN,G.STAFF,G.DOUBLE,G.RUSH],[G.WHEEL,G.DOUBLE,G.VOLLEY,G.STAFF]]},
	{"title":"The Omission","hp":8000,"name":"Nothing There",
		"pages":[[G.SQUARES,G.PULSE,G.SQUARES],[G.FAN,G.SQUARES,G.DOUBLE,G.RUSH],[G.WHEEL,G.SQUARES,G.DOUBLE,G.SQUARES,G.RUSH]]},
	{"title":"The Hour Hand","hp":8000,"name":"Further Along",
		"pages":[[G.CUT,G.FAN,G.CUT],[G.RAIN,G.CUT,G.PULSE,G.CUT],[G.VOLLEY,G.STAFF,G.FAN,G.CUT],[G.WHEEL,G.CUT,G.DOUBLE,G.RAIN,G.CUT]]}]

# Every coat, and what somebody has to do before it is theirs. The first
# number of a colour is the cloth, then the sleeves and the lining.
const COATS = [
	{"name":"As You Woke","tint":["2b3046","3b415c","171826"]},
	{"name":"Ash","tint":["a89f94","c4bbae","5f4a48"]},
	{"name":"Drowned Copper","tint":["5e3626","7a4c34","2c161c"]},
	{"name":"Undergrowth","tint":["2c4238","41594c","142424"]},
	{"name":"Held Rain","tint":["6b5a30","857244","2a2838"]},
	{"name":"No Hands","tint":["3a2e54","54456f","1a1230"]},
	{"name":"Unwritten","tint":["bdb9c6","dcd9e2","4a465e"]},
	{"name":"The Keeper’s","tint":["5c2230","7a3640","2a101a"]},
	{"name":"Seven Hands","tint":["17161f","2c2a38","7a5a2a"]},
	{"name":"All Four","tint":["2a4c54","8a7a50","5c3a44"]},
	{"name":"Not Once Touched","tint":["b08a4a","d9c79c","5a2a20"]},
	{"name":"Until Morning","tint":["18283a","34505e","cbb98a"]}]

static func of(hour):
	return WAGERS.filter(func(q): return q.hour==hour)

static func find(id):
	for q in WAGERS:
		if q.id==id: return q
	return null

static func clock(t,fine=true):
	var whole = int(t)
	return "%d:%02d"%[whole/60,whole%60]+(".%d"%(int(t*10)%10) if fine else "")
