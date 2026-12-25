extends RefCounted
## The Small Hours: one night of twelve rounds, a clock face long. Three rounds
## to a place, somebody with a crown on at three and at nine, a champion at six
## and at twelve. Hearts stay lost. After every round one of three favours may
## be kept until the night is over. The rounds are written down here, not
## thrown together: what changes from night to night is which of them turn up.
const NIGHT = {"name":"The Small Hours","who":"tock",
	"text":"I found twelve hours behind the boiler. Very small ones. I believe they are the ones people lie awake in. Somebody ought to go through them, and I have a bad knee.",
	"rule":"Twelve rounds in one night. Hearts stay lost. Keep one favour after every round",
	"win":"All twelve! Then it is morning. I had better wind something.",
	"lose":"Nobody gets through all of them. One simply notices, at some point, that the birds have started."}
const HOURS = ["One o’clock","Two o’clock","Three o’clock","Four o’clock","Five o’clock","Six o’clock","Seven o’clock","Eight o’clock","Nine o’clock","Ten o’clock","Eleven o’clock","Twelve o’clock"]
const ROUNDS = 12
const NEEDED = 3
# The ring a night goes to in each hour, and the hours whose champion may turn
# up half way and at the end.
const RINGS = ["husks2","bombs2","margin2","gulls","shadows","shadow6","noon7"]
const HALFWAY = [0,1,3]
const LAST = [2,4,5,6]
# The hour somebody comes from. Nobody turns up before the story has had them.
const HOME = {0:0,1:0,4:0,7:0,8:0,13:0,6:1,9:1,12:1,14:1,5:2,10:2,11:2,15:2,16:3,17:4,18:5,19:6}
const CROWN = 100
# Rounds from easy to hard. Each is a list of waves, each wave a list of roles.
# CROWN+role is one who works late.
const DECK = [
	[[[0,7,7],[0,0]],[[1,7,7],[1,0]],[[13,7,7],[13,0]],[[4,7,7],[4,1]]],
	[[[7,7,7],[CROWN+0,7,7]],[[0,7],[CROWN+9,7,7]],[[7,7,7],[CROWN+13,1]],[[0,1],[CROWN+4,0]]],
	[[[6,6,0],[12,7,7],[12,6,0]],[[9,0],[7,7,7],[9,1]],[[14,7,7],[6,6],[14,0]],[[5,5],[1,0],[5,5,0]],[[8,7,7],[0,0],[8,1]]],
	[[[10,9,0],[7,7,7],[8,10]],[[11,1],[0,0],[11,0,0]],[[15,15],[7,7,1],[15,9]],[[16,0],[5,5],[16,5]],[[17,7,7],[17,17],[17,14]]],
	[[[0,1,7],[CROWN+8,7,7]],[[9,9],[CROWN+15,10]],[[5,5],[CROWN+16,1]],[[6,6,7],[CROWN+17,12]],[[7,7,7,7],[CROWN+18,0]]],
	[[[18,9],[7,7,7,7],[18,17]],[[19,9],[14,1],[19,14]],[[10,11,9],[5,5],[8,5,10]],[[17,16],[15,1],[17,15,16]],[[15,14],[12,6,6],[11,15]],[[8,10],[7,7,7,7],[9,9,1]]]]
# Which of those lists a round is dealt from. The two champions have none.
const TIER = [0,0,1,2,2,-1,3,3,4,5,5,-1]
# How much a champion can take by six, and by twelve.
const STAMINA = [4600,7000]
const PLACES = [[],[[0,-5]],[[-3.4,-4],[3.4,-4]],[[0,-5.4],[-4,-3],[4,-3]],[[0,-5.6],[-4,-3.4],[4,-3.4],[0,-2.4]]]

# What may be kept: how it is known, and how often it can be taken.
const FAVOURS = [
	{"id":"heart","name":"A Spare Heart","text":"One heart more, and it comes full","most":3},
	{"id":"edge","name":"A Sharper Minute","text":"Your blows hit 15% harder","most":4},
	{"id":"voice","name":"A Raised Voice","text":"Your casts hit 30% harder","most":3},
	{"id":"boots","name":"Soft Slippers","text":"You run faster, and you are ready to roll again sooner","most":2},
	{"id":"blink","name":"A Longer Blink","text":"More time for a perfect dodge, and for a parry","most":2},
	{"id":"air","name":"Thick Air","text":"Everybody else moves 8% slower","most":2},
	{"id":"echo","name":"Said Twice","text":"Every fifth blow lands twice","most":1},
	{"id":"first","name":"First Light","text":"The first blow on anybody counts three times","most":1},
	{"id":"bell","name":"Last Orders","text":"A heart back after every second round","most":1},
	{"id":"candle","name":"A Spare Candle","text":"Once, you get up again with two hearts","most":2},
	{"id":"match","name":"The Last Match","text":"With two hearts or fewer you hit half as hard again","most":1},
	{"id":"stone","name":"A Heavy Landing","text":"Plunges hit twice as hard","most":1},
	{"id":"manners","name":"A Civil Answer","text":"A parry or a perfect dodge stings everybody near you","most":2},
	{"id":"art","name":"Nothing Else to Do","text":"Your weapon’s own art is ready a third sooner","most":2},
	{"id":"bargain","name":"A Poor Bargain","text":"One heart less until morning. All you do hits 35% harder","most":2}]

static func favour(id):
	for f in FAVOURS:
		if f.id==id: return f
	return null

# The whole night, decided before it begins: where each round is, and who is in it.
static func plan(done,arms,rng):
	var open = range(mini(7,maxi(1,done)))
	var half = pick(HALFWAY.filter(func(h): return h in open),rng)
	var last = pick(LAST.filter(func(h): return h in open and h!=half),rng)
	if last==null: last = open.back()
	var spare = open.filter(func(h): return h!=half and h!=last)
	if spare.is_empty(): spare = open.duplicate()
	var places = []
	for i in 4: places.append([null,half,null,last][i])
	for i in [0,2]:
		places[i] = pick(spare,rng)
		if spare.size()>1: spare.erase(places[i])
	var night = []
	var dealt = []
	for i in ROUNDS:
		var hour = places[i/3]
		if TIER[i]<0:
			night.append({"hour":hour,"champion":true})
			continue
		var deck = DECK[TIER[i]].filter(func(r): return not r in dealt and r.all(func(w): return w.all(func(k): return HOME[k%CROWN] in open)))
		var card = pick(deck,rng)
		dealt.append(card)
		night.append({"hour":hour,"champion":false,"at":RINGS[hour],"waves":card.map(func(w): return seat(w,arms,rng))})
	return night

static func pick(list,rng): return null if list.is_empty() else list[rng.randi()%list.size()]

# Roles to places on the floor, in the form the rings are written in.
static func seat(wave,arms,rng):
	var out = []
	for i in wave.size():
		var p = PLACES[wave.size()][i]
		var e = [p[0],p[1],wave[i]%CROWN,arms[rng.randi()%arms.size()]]
		if wave[i]>=CROWN: e.append("late")
		out.append(e)
	return out

# Three different ones, none of them already had as often as it can be.
static func deal(have,rng):
	var left = FAVOURS.filter(func(f): return have.get(f.id,0)<f.most)
	var hand = []
	while hand.size()<3 and not left.is_empty():
		var f = pick(left,rng)
		left.erase(f)
		hand.append(f.id)
	return hand

# --- How it looks ---------------------------------------------------------------

const TINTS = {"heart":"ff6f86","edge":"ffd27a","voice":"c79bff","boots":"8ff0c0","blink":"8ed8ff","air":"b7c4ff","echo":"ffb36b","first":"fff0a8","bell":"ff9ec4","candle":"ffc46b","match":"ff7a4d","stone":"c9b49a","manners":"9df0b4","art":"7fe6ff","bargain":"ff5a6a"}

# A drawing for each, on a round about as wide as r*2.
static func icon(h,id,p,r,lit=true):
	var c = Color(TINTS[id]) if lit else Color("6a6f92")
	h.circle(p,r,h.NIGHT)
	h.circle(p,r-3,c.darkened(.66))
	h.rim(p,r-1.5,c,2.6)
	var k = r/40.0
	var P = func(x,y): return p+Vector2(x,y)*k
	match id:
		"heart","bell":
			h.poly(P.call(0,2),[[-17,0],[-18,-9],[-12,-16],[-5,-16],[0,-11],[5,-16],[12,-16],[18,-9],[17,0],[0,19]],c,k)
			if id=="heart":
				h.line(P.call(0,-6),P.call(0,10),h.NIGHT,5*k)
				h.line(P.call(-8,2),P.call(8,2),h.NIGHT,5*k)
			else:
				h.poly(P.call(0,2),[[-7,5],[-5,-4],[0,-9],[5,-4],[7,5]],h.NIGHT,k)
				h.circle(P.call(0,9),2.4*k,h.NIGHT)
		"edge","bargain":
			h.poly(p,[[14,-20],[18,-16],[-4,8],[-9,3]],c,k)
			h.line(P.call(-14,2),P.call(-3,13),c,5*k)
			h.line(P.call(-9,8),P.call(-17,16),c,5*k)
			if id=="bargain":
				h.line(P.call(5,7),P.call(17,19),h.PAPER,4*k)
				h.line(P.call(17,7),P.call(5,19),h.PAPER,4*k)
		"voice":
			h.poly(p,[[-17,-5],[-9,-5],[2,-14],[2,14],[-9,5],[-17,5]],c,k)
			for i in 2: h.draw_arc(P.call(3,0),(9+7*i)*k,-.8,.8,18,c,3.4*k,true)
		"boots":
			h.poly(p,[[-12,-15],[-2,-15],[-1,0],[13,5],[17,13],[-12,13]],c,k)
			for i in 3: h.line(P.call(-22,-8+8*i),P.call(-16,-8+8*i),c,2.6*k)
		"blink":
			h.poly(p,[[-20,0],[-10,-9],[0,-12],[10,-9],[20,0],[10,9],[0,12],[-10,9]],c,k)
			h.circle(p,7.5*k,h.NIGHT)
			h.circle(P.call(2,-2),2.6*k,h.PAPER)
		"air":
			for i in 3:
				var y = -10+10*i
				h.line(P.call(-17,y),P.call(9-4*(i%2),y),c,3.6*k)
				h.draw_arc(P.call(9-4*(i%2),y-4),4*k,-PI/2,PI/2,12,c,3.6*k,true)
		"echo":
			for i in 2: h.star(P.call(-7+14*i,5-10*i),(15-4*i)*k,Color(c,1.0-.35*i))
		"first":
			h.draw_arc(P.call(0,9),11*k,PI,TAU,22,c,5*k,true)
			h.line(P.call(-20,11),P.call(20,11),c,3.4*k)
			for i in 5:
				var a = PI+PI*(i+.5)/5
				h.line(P.call(0,9)+Vector2.from_angle(a)*17*k,P.call(0,9)+Vector2.from_angle(a)*24*k,c,3.2*k)
		"candle","match":
			if id=="candle": h.poly(p,[[-7,-1],[7,-1],[7,19],[-7,19]],c,k)
			else: h.line(P.call(0,-2),P.call(0,20),c,4*k)
			h.poly(P.call(0,-10),[[0,-13],[6,-3],[5,5],[0,9],[-5,5],[-6,-3]],Color("fff3c0") if lit else c,k)
		"stone":
			h.poly(p,[[-4,-19],[4,-19],[4,-4],[11,-4],[0,8],[-11,-4],[-4,-4]],c,k)
			h.line(P.call(-17,14),P.call(17,14),c,4.4*k)
		"manners":
			h.rim(p,6*k,c,4*k)
			for i in 8:
				var v = Vector2.from_angle(TAU*i/8)
				h.line(p+v*11*k,p+v*(19 if i%2==0 else 16)*k,c,3*k)
		"art":
			h.draw_arc(p,14*k,-PI*.4,PI*1.35,40,c,4.4*k,true)
			h.poly(P.call(-1,-14),[[-7,0],[4,-8],[4,8]],c,k)
			h.star(p,9*k,c)

# A round face with twelve marks: what is behind, and where the hand points now.
static func dial(h,p,r,at,wake=0.0):
	h.circle(p,r+3,h.NIGHT)
	h.circle(p,r,Color("1b2550"))
	h.rim(p,r,h.GOLD,2)
	for i in ROUNDS:
		var v = Vector2.from_angle(-PI/2+TAU*(i+1)/ROUNDS)
		var big = TIER[i]<0
		var q = p+v*(r-9)
		if big: h.star(q,7,h.GOLD if i<at else Color("8d98c8"))
		elif i%3==2: h.diamond(q,4.6,h.GOLD if i<at else Color("8d98c8"))
		else: h.circle(q,2.6,h.GOLD if i<at else Color("6a78b0"))
	var v = Vector2.from_angle(-PI/2+TAU*(at+wake)/ROUNDS)
	h.line(p-v*4,p+v*(r-19),h.PAPER,3.2)
	h.circle(p,3.4,h.PAPER)
