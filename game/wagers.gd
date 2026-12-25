extends RefCounted
## Reasons to go back in: a clock on every hour, three wagers in each, all
## seven champions without a break, and an encore from each of them. The rules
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
	{"id":"spill","hour":0,"who":"nettle","kind":"ring","at":"husks1","hurts":0,"name":"Not a Drop",
		"text":"Three rounds, before breakfast. You will not spill anything. YOU are the anything.",
		"rule":"Clear three waves without losing a heart",
		"win":"Hm. Dry as a biscuit. I am not smiling. This is my face at rest.","lose":"You are leaking. Again, from the top, and this time keep all of you inside.",
		"waves":[[[-3,-3,7,2],[3,-3,7,2],[0,-5,0,2]],[[0,-5,1,2],[-4,-2,7,2],[4,-2,7,2],[0,-2,0,2]],[[-3,-4,0,2],[3,-4,0,2],[0,-5,4,2],[0,-2,7,2]]]},
	{"id":"pouffe","hour":0,"who":"wick","kind":"gap","at":"goal","limit":48,"falls":1,"name":"Bouncy, Bouncy",
		"text":"I found the crack and I timed it! Well, I counted. Well, I hummed. Beat my hum!",
		"rule":"Reach the far end in 48 seconds, with one fall at most",
		"win":"You beat the HUM! Nobody beats the hum! I have to make a longer hum!","lose":"The hum won. It’s a very good hum. It’s got a chorus."},
	{"id":"milk","hour":0,"who":"bombazine","kind":"ride","at":"ride0","knocks":1,"haste":1.1,"name":"No Use Crying",
		"text":"I once rode a saucer down the Milk Falls of Upper Crockery and touched ONE lump of sugar! It touched ME! There were no witnesses!",
		"rule":"Ride the milk to the end with one knock at most. It runs faster today",
		"win":"MAGNIFICENT! Now there has been a witness! It was me! Well done, US!","lose":"The sugar moved! I saw it! It LUNGED!"},
	{"id":"return","hour":1,"who":"tock","kind":"ring","at":"bombs2","by":"blast","limit":100,"name":"Return to Sender",
		"text":"Everything I ever sent out came back broken. For once, I would like it to come back broken at somebody else.",
		"rule":"Only the Fusewicks’ bangs do any harm. Bat them at the others",
		"win":"Delivered! Every one! I will need you to sign here, here, and there is no here any more.","lose":"Return to sender. I am the sender. Oh dear.",
		"waves":[[[-3,-4,6,0],[3,-4,6,0],[0,-6,7,0]],[[-4,-3,6,0],[4,-3,6,0],[0,-3,6,0],[-2,-6,7,0],[2,-6,7,0]],[[-4,-2,6,0],[4,-2,6,0],[0,-3,6,0],[-2,-3,6,0],[0,-6,0,0],[3,-6,7,0]]]},
	{"id":"spring","hour":1,"who":"tock","kind":"ride","at":"ride1","knocks":1,"haste":1.22,"name":"Two More Turns",
		"text":"I gave the key two more turns than the label recommends. I wrote the label. I was younger then, and more careful.",
		"rule":"Take the cart to the end at a run, with one knock at most",
		"win":"It stopped! At the end! Where the end is! I have never had that happen!","lose":"Yes. That is what the label says will happen. Almost word for word."},
	{"id":"stamp","hour":1,"who":"nettle","kind":"chase","at":"hammer1","knocks":0,"name":"Hold Your Nerve",
		"text":"A press drops. You are under it, or you are not. I have students who found that difficult.",
		"rule":"Cross the Noon Press without being caught, flattened or dropped",
		"win":"You did not flinch. I flinched. You will tell nobody.","lose":"Flat. The word for that is flat. Up you get."},
	{"id":"hush","hour":2,"who":"almanac","kind":"ring","at":"sleepers","by":"cast","hurts":3,"name":"Library Voice",
		"text":"No clanging. No clattering. You may be as magical as you like, provided I cannot hear it from my desk.",
		"rule":"Only casts do any harm. Lose three hearts at most",
		"win":"I heard nothing. I filed nothing. It is the nicest thing I have not written all week.","lose":"I could hear that from the calendar tower. In another month.",
		"waves":[[[-3,-4,1,3],[3,-4,0,3],[0,-6,7,3]],[[0,-6,11,0],[-4,-3,4,3],[4,-3,7,3]],[[-4,-4,9,3],[4,-4,1,3],[0,-6,10,3],[0,-3,7,3]]]},
	{"id":"doze","hour":2,"who":"bombazine","kind":"gap","at":"goal","limit":62,"falls":0,"name":"Expert Sleepwalking",
		"text":"Half the floor is asleep! So was I! I crossed it in one go, and woke up in a hat I do NOT own!",
		"rule":"Reach the far end in 62 seconds without one fall",
		"win":"BRAVO! You may keep the hat! It has never been comfortable!","lose":"Down you went! Like me! Like the FIRST me, before the hat!"},
	{"id":"hoops","hour":2,"who":"wick","kind":"ride","at":"ride2","knocks":2,"gather":.6,"name":"Read Every Word",
		"text":"There’s seconds between the lines! Hundreds! Not hundreds. LOTS! Don’t skip!",
		"rule":"Fall through the book and bring back six seconds out of every ten",
		"win":"You read ALL of it! What happens at the end? Don’t tell me! TELL me!","lose":"You skipped! I saw you skip! There was a good bit with a duck!"},
	{"id":"heads","hour":3,"who":"bombazine","kind":"ring","at":"gulls","by":"plunge","limit":140,"name":"The Floor Is Weather",
		"text":"In a storm, a gentleman travels by HEAD! Other people’s! One simply steps from one to the next!",
		"rule":"Only plunges and bounces do any harm",
		"win":"You never so much as wet your boots! I shall put that in the book! Under ME!","lose":"The heads were moving, I grant you! Heads DO!",
		"waves":[[[-3,-3,7,2],[3,-3,7,2],[0,-4,7,2]],[[-3,-3,0,2],[3,-3,7,2],[0,-5,1,2]],[[-4,-2,7,2],[4,-2,7,2],[-2,-4,0,2],[2,-4,0,2],[0,-2,7,2]]]},
	{"id":"breath","hour":3,"who":"nettle","kind":"gap","at":"goal","hearts":1,"limit":75,"falls":0,"name":"One Breath",
		"text":"One heart. One try. I will be at the far end with a towel, and no opinion.",
		"rule":"Reach the far end with one heart, no falls, in 75 seconds",
		"win":"Here is your towel. It is a good towel. Do not make me say more than that.","lose":"I brought the towel for nothing. It is a dry towel. It is disappointed."},
	{"id":"bridge","hour":3,"who":"wick","kind":"deck","at":"deck3","hurts":2,"haste":1.15,"name":"Mind Your Head",
		"text":"The 5:05’s running LATE, so it’s running FAST! Low bridges! LOTS of low bridges! I ducked and I’m the size of a THUMB!",
		"rule":"Clear the 5:05 while everyone hurries. Lose two hearts at most",
		"win":"We’re on TIME! We’re EARLY! We’re at yesterday’s stop!","lose":"This service terminates here. That’s what the sign says. It’s a bit rude."},
	{"id":"feather","hour":4,"who":"vesper","kind":"ring","at":"shadows","heft":.42,"limit":95,"hurts":3,"name":"Light Reading",
		"text":"I have taken the weight out of the air. One forgets, at this hour, how much of the day was only heaviness.",
		"rule":"You weigh next to nothing. Clear the ring in 95 seconds, losing three hearts at most",
		"win":"You came down so gently. I had quite forgotten that it could be done.","lose":"There. I have put the weight back. It was kind of you to lift it for a while.",
		"waves":[[[-4,-3,0,0],[4,-3,9,1],[0,-5,7,2]],[[-4,-4,8,0],[4,-4,7,1],[0,-6,11,3]],[[-5,-2,5,3],[5,-2,5,2],[0,-5,9,1],[0,-2,7,2]]]},
	{"id":"candle","hour":4,"who":"vesper","kind":"ring","at":"dark4","candle":9.0,"name":"Both Ends",
		"text":"The candle is you, I am afraid. It burns whether or not you are using it. Do try to be quick.",
		"rule":"A heart burns down every 9 seconds. Every foe gives one back",
		"win":"And still alight. I have known whole evenings with less in them.","lose":"Out. No, do not get up. The dark is only the light having a rest.",
		"waves":[[[-3,-3,7,0],[3,-3,7,1],[0,-5,0,2]],[[-4,-3,1,1],[4,-3,7,3],[0,-5,9,2],[0,-2,7,0]],[[-4,-4,8,0],[4,-4,7,1],[0,-6,12,3],[-2,-2,7,2]],[[0,-6,11,3],[-4,-2,7,0],[4,-2,7,1],[0,-3,9,2]]]},
	{"id":"stairs","hour":4,"who":"wick","kind":"chase","at":"night4","knocks":0,"name":"Don’t Look Down",
		"text":"I looked down once. It looked UP. Let’s do the stairs again but BETTER.",
		"rule":"Climb out of the dark without being caught or falling once",
		"win":"HA! It didn’t even get my tail! I haven’t GOT a tail! It must be FURIOUS!","lose":"I said DON’T look down! I know I said it LOUDLY! Loudly makes people look!"},
	{"id":"manners","hour":5,"who":"shadow","kind":"ring","at":"shadow6","by":"riposte","hearts":8,"name":"After You",
		"text":"Nobody down here will be struck first. We were all struck first, once. You may answer, though.",
		"rule":"Blows count for a moment after a parry or a perfect dodge. You have eight hearts",
		"win":"You waited for every one of them. Nobody has waited for us in forty years.","lose":"You were in a hurry. People are. We are not going anywhere.",
		"waves":[[[-3,-3,7,1],[3,-3,7,3]],[[0,-5,0,2],[-3,-3,7,0],[3,-3,7,2]],[[-4,-3,0,1],[4,-3,0,3],[0,-5,4,2]]]},
	{"id":"line","hour":5,"who":"almanac","kind":"ride","at":"ride5","knocks":1,"haste":1.15,"name":"Sign Here",
		"text":"One signature. One line. I can overlook one blot. If there are two, I am obliged to ask for it in triplicate.",
		"rule":"Ride the pencil to the full stop with one knock at most. It writes faster today",
		"win":"Legible. LEGIBLE! Do you know how long it has been? I am going to have it framed.","lose":"Two blots. That is form nine. Then nine B. Then the form to apologise for nine B."},
	{"id":"crayons","hour":5,"who":"tock","kind":"ring","at":"paper5","turn":5.0,"late":true,"name":"Who Moved My Colours",
		"text":"I sorted your elements for you. Alphabetically. In an alphabet I am not finished with. They may wander.",
		"rule":"Your element changes by itself every 5 seconds, and everyone works overtime",
		"win":"You used all of them! Even the one I lost! I found it, it was you!","lose":"I shall put them back the way they were. How were they?",
		"waves":[[[-3,-4,0,1],[3,-4,7,2],[0,-6,7,3]],[[-4,-3,9,0],[4,-3,1,2],[0,-6,7,1]],[[0,-6,8,3],[-4,-3,0,1],[4,-3,9,2],[0,-2,7,0]]]},
	{"id":"overtime","hour":6,"who":"almanac","kind":"ring","at":"parade6","late":true,"limit":150,"name":"Everyone Stays Late",
		"text":"The whole week has been asked to work on. Nobody was asked nicely. I did the asking, and I should like to see it go badly for me.",
		"rule":"Clear the ring in 150 seconds while everyone works overtime",
		"win":"Then we can all go home. I believe I have one. I shall look it up.","lose":"See me on Monday. You always do. That is rather the trouble with Monday.",
		"waves":[[[-4,-3,0,0],[4,-3,9,1],[0,-6,1,2]],[[-5,-2,5,3],[5,-2,5,1],[0,-6,8,2]],[[-4,-4,12,1],[4,-4,9,0],[0,-6,11,3],[0,-3,7,2]]]},
	{"id":"double","hour":6,"who":"nettle","kind":"ring","at":"noon7","haste":1.4,"hurts":3,"name":"Double Time",
		"text":"Everything I taught you, at the speed I was taught it. My teacher was a wasp.",
		"rule":"Everybody else moves faster. Lose three hearts at most",
		"win":"The wasp would have been proud. The wasp was never proud. Sit with that.","lose":"Too slow. That is not an insult. That is simply what a wasp would say.",
		"waves":[[[-3,-3,7,2],[3,-3,7,0],[0,-5,0,1]],[[-4,-3,9,1],[4,-3,0,2],[0,-6,4,3]],[[0,-6,8,2],[-4,-3,7,1],[4,-3,9,3],[0,-2,7,0]]]},
	{"id":"birthday","hour":6,"who":"wick","kind":"gap","at":"goal","hearts":1,"limit":85,"falls":0,"name":"One Candle, One Puff",
		"text":"It’s my birthday today! It’s Tuesday so it’s ALWAYS my birthday! All the way there on ONE heart! That’s your present!",
		"rule":"Reach the far end with one heart, no falls, in 85 seconds",
		"win":"BEST. BIRTHDAY. EVER. I’m seven! I’ve been seven for WEEKS! Now I’m SEVEN AND A BIT!","lose":"That’s all right. We can have it again tomorrow. Tomorrow’s my birthday."}]

# Champions in the order of their hours, and what Wick makes of the queue.
const ROUND = {"name":"All Seven, No Sitting Down","who":"almanac",
	"text":"All seven champions, one after another, with nothing between them but a door. I have booked the room. I have not booked an ambulance.",
	"rule":"Your hearts stay lost. Two come back with every champion you beat",
	"win":"Seven for seven. I had a form for if you lost. I am going to fold it into something nice.",
	"lose":"The room is free all week. It has been a very long week."}
const NEXT = ["One down! Six! That’s nearly NONE!","Two! Your sleeve’s on FIRE! It suits you!","Three! I’m not tired! Are YOU tired?","FOUR! That’s most of them! That’s SCIENCE!","Five! I’ve stopped looking! Tell me when!","SIX! Oh no. Oh no, it’s HER. Hello, Miss Almanac!"]

# The champions again, one at a time and with nobody to help them, each with a
# longer piece to play. The last move of a phrase is still the one that leaves
# it out of breath. Pages are lists of moves, see guardian.gd.
const G = preload("res://game/guardian.gd")
const HURRY = 1.1
const ENCORES = [
	{"title":"Dame Nettle","hp":5200,"who":"nettle","name":"Waltz for One Wasp",
		"pages":[[G.RUSH,G.FAN,G.PULSE,G.RUSH],[G.FAN,G.DOUBLE,G.RUSH,G.FAN,G.RUSH]],
		"win":"That was the whole of it. There is no more politeness in this house.","lose":"You looked at my sword. Everybody looks at the sword. Look at my shoulders."},
	{"title":"The Overwinder","hp":6800,"who":"tock","name":"Two Hundred Percent",
		"pages":[[G.HANDS,G.RAIN,G.RUSH],[G.CROSS,G.RUSH,G.HANDS,G.RUSH],[G.RAIN,G.HANDS,G.CROSS,G.PULSE,G.RUSH]],
		"win":"It has unwound! All of it! There is a great deal of it, and it is on my foot.","lose":"It was at a hundred and ninety when I last looked. I had hoped that was all of them."},
	{"title":"The Hushkeeper","hp":7800,"who":"nettle","name":"Unabridged",
		"pages":[[G.STAFF,G.FAN,G.BOOK],[G.DOUBLE,G.BOOK,G.FAN,G.BOOK],[G.WHEEL,G.STAFF,G.DOUBLE,G.FAN,G.BOOK]],
		"win":"All the way to the index. Nobody has ever got as far as the index.","lose":"You skipped to the end. The end is where it keeps its elbows."},
	{"title":"Old Rush Hour","hp":7200,"who":"wick","name":"The Last Bus Home",
		"pages":[[G.TRAFFIC,G.PULSE,G.TRAFFIC],[G.RUSH,G.DOUBLE,G.TRAFFIC,G.RUSH],[G.TRAFFIC,G.STAFF,G.PULSE,G.TRAFFIC,G.RUSH]],
		"win":"It’s parked! It’s PARKED! It’s across two spaces but it’s PARKED!","lose":"There’s always another one! That’s the good thing about buses! That’s also the bad thing!"},
	{"title":"The Evening","hp":5600,"who":"vesper","name":"The Long Way Down",
		"pages":[[G.RAIN,G.VOLLEY,G.RUSH],[G.RUSH,G.CROSS,G.FAN,G.VOLLEY],[G.FAN,G.STAFF,G.DOUBLE,G.RUSH],[G.WHEEL,G.DOUBLE,G.VOLLEY,G.STAFF]],
		"win":"One plays it for years, hoping that somebody will stay until the end.","lose":"No matter. I am here every day. It is rather what I am for."},
	{"title":"The Unfiled","hp":8000,"who":"tock","name":"Everything Else",
		"pages":[[G.SQUARES,G.PULSE,G.SQUARES],[G.FAN,G.SQUARES,G.DOUBLE,G.RUSH],[G.WHEEL,G.SQUARES,G.DOUBLE,G.SQUARES,G.RUSH]],
		"win":"I found a drawer that it fits in! It is all of them. I have had to take out the socks.","lose":"It is not cross with you. It is cross with the alphabet."},
	{"title":"Miss Almanac","hp":8000,"who":"almanac","name":"In Triplicate",
		"pages":[[G.CUT,G.FAN,G.CUT],[G.RAIN,G.CUT,G.PULSE,G.CUT],[G.VOLLEY,G.STAFF,G.FAN,G.CUT],[G.WHEEL,G.CUT,G.DOUBLE,G.RAIN,G.CUT]],
		"win":"Received, stamped and countersigned. I have run out of things to be right about. It is restful.","lose":"Incomplete. I shall keep your place in the queue. You are the queue."}]

# Every coat, and what somebody has to do before it is theirs. The first
# number of a colour is the cloth, then the sleeves and the lining.
const COATS = [
	{"name":"Night Post","tint":["233c79","304d90","142753"]},
	{"name":"Spilt Milk","tint":["e9d6c4","f7ebdd","c98a7c"]},
	{"name":"Boiler Copper","tint":["a5502c","c87a3c","5a2430"]},
	{"name":"Reading Room","tint":["2f6a54","4a8a6c","173a3a"]},
	{"name":"Oilskin","tint":["d9a92c","efc75a","4a4a6c"]},
	{"name":"Last Light","tint":["5b3a94","8258b8","2a1650"]},
	{"name":"Blank Page","tint":["c9c2e6","efeaff","6f66a8"]},
	{"name":"Calendar Red","tint":["b22f48","d85a62","571a34"]},
	{"name":"Champion’s Velvet","tint":["1d1a2e","3a3354","d99a2e"]},
	{"name":"Tuesday Best","tint":["1f8f9c","ffcf66","ff7f94"]},
	{"name":"Not a Scratch","tint":["f4c64a","fff1c2","b8472e"]},
	{"name":"Four in the Morning","tint":["18344a","2f6f86","f7e2a8"]}]

static func of(hour):
	return WAGERS.filter(func(q): return q.hour==hour)

static func find(id):
	for q in WAGERS:
		if q.id==id: return q
	return null

static func clock(t,fine=true):
	var whole = int(t)
	return "%d:%02d"%[whole/60,whole%60]+(".%d"%(int(t*10)%10) if fine else "")
