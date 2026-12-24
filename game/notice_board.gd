extends RefCounted
## The notice board in the Waiting Room, the coat hooks behind it, the clock
## over an outing and the page that closes it.
const Map = preload("res://game/chart.gd")
const Text = preload("res://game/saga_script.gd")
const Outing = preload("res://game/outing.gd")
const Book = preload("res://game/wagers.gd")
const METAL = [Color("3c3f5c"),Color("d98a55"),Color("cfd8ea"),Color("ffd585")]
const GOOD = Color("9df0b4")
const BAD = Color("ff9a94")
const RUSH = 28
const HOOKS = 29
const LEAVE = 30
var saga
var game

func setup(controller):
	saga = controller
	game = saga.game

func open_hour(h): return saga.done>h

func wager(slot): return Book.of(slot/4)[slot%4-1]

func items(mode):
	match mode:
		"board":
			var list = []
			for i in 28: list.append("notice%d"%i)
			return list+["notice28","The coat hooks","Leave the board"]
		"coats":
			var list = []
			for i in Book.COATS.size(): list.append("coat%d"%i)
			return list+["Back to the board"]
		"result": return ["Once more","Back to the board"]
	return []

# Seven rows of four, and three buttons underneath.
func steer(slot,across,down):
	if slot>=RUSH:
		if across: return RUSH+posmod(slot-RUSH+across,3)
		return [0,1,3][slot-RUSH]+(24 if down<0 else 0)
	if across: return slot/4*4+posmod(slot%4+across,4)
	var row = slot/4+down
	if row<0 or row>6: return [RUSH,HOOKS,HOOKS,LEAVE][slot%4]
	return row*4+slot%4

func activate(choice):
	if choice.begins_with("notice"):
		take(int(choice.trim_prefix("notice")))
		return true
	if choice.begins_with("coat"):
		var i = int(choice.trim_prefix("coat"))
		game.slot = i
		if i in Outing.wardrobe(saga):
			saga.coat = i
			Outing.wear(saga)
			game.spirit.acting.rejoice()
			game.sound.cue("open",1.4,-9)
			saga.save()
		else: game.sound.cue("warn",1.4,-12)
		return true
	match choice:
		"The coat hooks":
			game.mode = "coats"
			game.slot = saga.coat
			view = Vector2(game.camera.reach,game.camera.orbit)
		"Leave the board": game.mode = "play"
		"Once more","Start again": saga.outing.again()
		"Back to the board":
			var hooks = game.mode=="coats"
			if hooks:
				game.camera.reach = view.x
				game.camera.orbit = view.y
			if saga.outing: saga.come_back()
			else: Outing.wear(saga)
			game.mode = "board"
			game.slot = HOOKS if hooks else came_from
		_: return false
	return true

# The notice that was taken last, so the board opens where it was left.
var came_from = 0
var view = Vector2.ZERO
func take(slot):
	game.slot = slot
	if slot==RUSH and saga.done<=saga.LAST or slot<RUSH and not open_hour(slot/4):
		game.sound.cue("warn",1.4,-12)
		return
	came_from = slot
	if slot==RUSH: Outing.open(saga,"rush",0)
	elif slot%4==0: Outing.open(saga,"trial",slot/4)
	else: Outing.open(saga,"wager",slot/4,wager(slot))

# --- The board ---------------------------------------------------------------

func pin(h,p,tint):
	h.circle(p+Vector2(1.5,2.5),6,Color(0,0,0,.35))
	h.circle(p,6,tint)
	h.circle(p+Vector2(-1.8,-1.8),2,Color(1,1,1,.7))

func board(h):
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("0b0d26b4"))
	h.band(h.MID,1180,690,Color("241a34f6"),34)
	h.words("The notice board",Vector2(640,66),36,h.PAPER,true,h.display)
	var marks = 0
	for i in 7: marks += Outing.marks(saga,i)
	h.star(Vector2(1006,60),13,h.GOLD)
	h.words("%d of 28 marks"%marks,Vector2(1026,67),18,h.PEARL,false)
	for row in 7:
		var y = 117+row*53
		var open = open_hour(row)
		h.words(Text.CHAPTERS[row].name if open else "An hour still to come",Vector2(74,y+6),19,h.PAPER if open else h.DIM,false,h.display,0,238)
		for col in 4:
			var slot = row*4+col
			var p = Vector2(424+col*210,y)
			var bright = game.slot==slot
			h.hitboxes.append(Rect2(p-Vector2(100,24),Vector2(200,48)))
			var paper = Color("fff1d6") if open else Color("4a3f5c")
			if bright: h.draw_rect(Rect2(p-Vector2(102,25),Vector2(204,50)),h.GOLD)
			h.draw_rect(Rect2(p-Vector2(98,21),Vector2(196,42)),paper if not bright else paper.lightened(.4))
			if not open:
				h.words(". . .",p+Vector2(0,5),17,Color("8f84a4"))
				continue
			var ink = Color("3b2545")
			if col==0:
				var best = saga.trials.get(str(row))
				var medal = Outing.rating(row,best.time) if best else 0
				pin(h,p+Vector2(-84,-13),Color("6fb7d8"))
				h.words("Against the clock" if best==null else Book.clock(best.time),p+Vector2(-66,7),17 if best==null else 20,ink,false,null,0,120)
				if best: coin(h,p+Vector2(74,0),15,medal)
			else:
				var w = wager(slot)
				var won = w.id in saga.dares
				pin(h,p+Vector2(-84,-13),Color(saga.cast.TINT[w.who]))
				h.words(w.name,p+Vector2(-66,6),16,ink,false,null,0,122 if won else 154)
				if won: stamp(h,p+Vector2(76,0))
	details(h)
	for i in 3:
		var p = Vector2(300+i*340,655)
		var bright = game.slot==RUSH+i
		h.hitboxes.append(Rect2(p-Vector2(160,21),Vector2(320,42)))
		h.band(p,324,42,h.GOLD if bright else Color("0f1230"),16)
		var ready = i>0 or saga.done>saga.LAST
		h.words([Book.ROUND.name,"The coat hooks","Leave the board"][i],p+Vector2(0,7),19,h.NIGHT if bright else (h.PAPER if ready else h.DIM),true,null,0,290)

# The face keeps breathing while nothing else moves.
func portrait(h,p,r,who):
	if saga.page.shown!=who or not saga.page.faces.has(who):
		saga.page.portrait(who)
		saga.page.tick(.02)
		saga.page.portrait(who)
	saga.page.tick(1/60.0)
	saga.page.face(h,p,r,who)

func coin(h,p,r,medal):
	h.circle(p,r+2.5,h.NIGHT)
	h.circle(p,r,METAL[medal])
	h.star(p,r*.8,h.NIGHT if medal else Color("5c5b73"))

func stamp(h,p):
	h.draw_arc(p,14,0,TAU,32,Color("c23a4e"),2.6,true)
	h.star(p,11,Color("c23a4e"))

# Who pinned it up, in their own words, and what they are asking.
func details(h):
	var slot = game.slot
	h.band(Vector2(640,548),1120,146,Color("0c1531f2"),22)
	if slot==HOOKS or slot==LEAVE:
		var n = Outing.wardrobe(saga).size()
		h.words("%d of %d coats are yours"%[n,Book.COATS.size()] if slot==HOOKS else "Every hour stays the way you left it",Vector2(640,555),21,h.PEARL)
		return
	if slot==RUSH and saga.done<=saga.LAST or slot<RUSH and not open_hour(slot/4):
		h.words("Finish the story first" if slot==RUSH else "Restore this hour first",Vector2(640,555),21,h.DIM)
		return
	var who = "wick"
	var text = "Same hour, only FASTER! The puzzles have already been solved! By you! You’re very organised!"
	var rule = "Reach the champion’s ring. Golden clocks give back eight seconds"
	var name_ = "Against the clock"
	if slot==RUSH:
		who = Book.ROUND.who
		text = Book.ROUND.text
		rule = Book.ROUND.rule
		name_ = Book.ROUND.name
	elif slot%4>0:
		var w = wager(slot)
		who = w.who
		text = w.text
		rule = w.rule
		name_ = w.name
	portrait(h,Vector2(148,548),54,who)
	h.words(name_,Vector2(224,504),23,Color(saga.cast.TINT[who]),false,h.display)
	var rows = saga.page.fold(h.say(text),h.bold,18,860 if slot%4 or slot==RUSH else 700)
	for i in rows.size(): h.words(rows[i],Vector2(224,532+i*24),18,h.PEARL,false)
	h.words(rule,Vector2(224,532+rows.size()*24+8),18,h.GOLD,false,null,0,880 if slot%4 or slot==RUSH else 700)
	if slot<RUSH and slot%4==0:
		for k in 3:
			var p = Vector2(1000,510+k*35)
			coin(h,p,12,3-k)
			h.words(Book.clock(Book.TIMES[slot/4][k],false),p+Vector2(28,7),19,h.PAPER,false)
	elif slot==RUSH and saga.rush.get("time",0.0)>0: h.words("Best   "+Book.clock(saga.rush.time),Vector2(1080,506),19,h.GOLD)
	elif slot==RUSH and saga.rush.get("count",0)>0: h.words("Best   %d of 7"%saga.rush.count,Vector2(1080,506),19,h.GOLD)

# --- The coat hooks -----------------------------------------------------------

func coats(h):
	h.draw_texture_rect(h.menu_shade,Rect2(Vector2(1280,0),Vector2(-1280,720)),false)
	h.band(Vector2(956,360),560,672,Color("0c1531f0"),40)
	h.words("The coat hooks",Vector2(956,72),34,h.PAPER,true,h.display)
	var mine = Outing.wardrobe(saga)
	for i in Book.COATS.size():
		var p = Vector2(956,119+i*51)
		var bright = game.slot==i
		var have = i in mine
		h.hitboxes.append(Rect2(p-Vector2(250,24),Vector2(500,48)))
		if bright: h.band(p,508,48,h.GOLD,16)
		var tint = Book.COATS[i].tint
		for k in 3:
			var q = p+Vector2(-222+k*17,0)
			h.circle(q,12,h.NIGHT)
			h.circle(q,10,Color(tint[k]) if have else Color("3a3d58"))
		var ink = h.NIGHT if bright else (h.PAPER if have else h.DIM)
		h.words(Book.COATS[i].name,p+Vector2(-158,-1),19,ink,false,null,0,270)
		h.words(Outing.condition(i),p+Vector2(-158,17),14,Color("4a3a20") if bright else h.DIM,false,null,0,390)
		if have and saga.coat==i: h.words("Worn",p+Vector2(222,2),16,ink)
	var q = Vector2(956,655)
	h.hitboxes.append(Rect2(q-Vector2(160,21),Vector2(320,42)))
	var last = game.slot==Book.COATS.size()
	h.band(q,324,42,h.GOLD if last else Color("0f1230"),16)
	h.words("Back to the board",q+Vector2(0,7),19,h.NIGHT if last else h.PAPER)

# --- While it is on -------------------------------------------------------------

func clock(h):
	var o = saga.outing
	var limit = o.card.get("limit",0)
	# A champion's own bar has the middle of the page.
	var p = Vector2(117,100) if o.kind=="rush" else Vector2(640,44)
	var shown = Book.clock(maxf(0,limit-o.time) if limit else o.time)
	var hurry = limit and limit-o.time<10
	h.band(p,196,54,h.GLASS,18)
	h.words(shown,p+Vector2(0,11),32,BAD if hurry and int(o.time*4)%2 else (h.GOLD if o.kind=="trial" else h.PAPER),true,h.display)
	match o.kind:
		"trial":
			# The three times, and where this run stands among them.
			var medal = Outing.rating(o.hour,o.time)
			if medal>0:
				coin(h,Vector2(568,44),10,medal)
				h.words(Book.clock(Book.TIMES[o.hour][3-medal],false),Vector2(640,88),17,METAL[medal],true,null,6)
			if o.gap_time>0 and o.gap!=null:
				var fade = minf(1,o.gap_time*2)
				h.words(("+%.1f" if o.gap>=0 else "%.1f")%o.gap,Vector2(764,54),26,Color(GOOD if o.gap<0 else BAD,fade),true,h.display,7)
		"rush":
			for i in 7: h.diamond(Vector2(45+i*24,142),8 if i==o.beaten else 6,h.GOLD if i<o.beaten else (h.PAPER if i==o.beaten else h.NIGHT))
	tally(h,o)
	# What was agreed, long enough to read it twice.
	if o.beaten==0 and o.raw<7 and not o.over:
		var y = 206
		var lines = saga.page.fold(h.say(o.terms()),h.bold,19,620)
		h.band(Vector2(640,y+lines.size()*12-12),720,lines.size()*25+22,Color(h.NIGHT,.86),16)
		for i in lines.size(): h.words(lines[i],Vector2(640,y+7+i*25-6),19,h.GOLD)

# The wager's terms, each with what is left of it.
func tally(h,o):
	if o.kind!="wager": return
	var c = o.card
	var bits = []
	if c.has("hurts"): bits.append(["Hearts you may lose",maxi(0,c.hurts-o.hurts)])
	if c.has("knocks"): bits.append(["Knocks left",maxi(0,c.knocks-o.knocks())])
	if c.has("falls"): bits.append(["Falls left",maxi(0,c.falls-o.fallen())])
	if c.has("gather"): bits.append(["Seconds",str(o.gathered())+" / "+str(o.wanted())])
	if c.has("by"): bits.append([{"plunge":"Only plunges count","cast":"Only casts count","blast":"Only bangs count","riposte":"Parry or dodge, then strike"}[c.by],""])
	if c.has("candle"): bits.append(["Next heart",ceili(c.candle-o.burnt)])
	if c.has("turn"): bits.append(["Next colour",ceili(c.turn-o.turned)])
	for i in bits.size():
		var y = 88+i*30
		var text = h.say(bits[i][0])+("" if str(bits[i][1])=="" else "   "+str(bits[i][1]))
		h.band(Vector2(640,y),h.measure(text,16)+44,27,Color(h.GLASS,.8),10)
		h.words(text,Vector2(640,y+6),16,h.PEARL)

func task():
	var o = saga.outing
	if o.kind=="wager": return o.card.name
	return "Against the clock" if o.kind=="trial" else "%d of 7 champions"%o.beaten

# --- And after --------------------------------------------------------------------

func result(h):
	var o = saga.outing
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("0b0d26a8"))
	h.band(Vector2(640,356),860,600,Color("0c1531f2"),50)
	h.words(o.title(),Vector2(640,116),36,h.PAPER,true,h.display,0,760)
	if o.kind=="trial": h.words(Text.CHAPTERS[o.hour].name,Vector2(640,147),18,h.DIM)
	else: h.words("Won" if o.won else "Lost",Vector2(640,150),22,GOOD if o.won else BAD)
	var y = 214
	if o.kind=="trial":
		coin(h,Vector2(468,216),36,o.medal)
		h.words(Book.clock(o.time),Vector2(660,222),50,h.GOLD,true,h.display)
		var line = Outing.NAMES[o.medal]
		if o.before: h.words(("+%.1f" if o.time>=o.before.time else "%.1f")%(o.time-o.before.time),Vector2(660,254),20,GOOD if o.time<o.before.time else BAD)
		elif o.medal<3: h.words("Next medal at "+Book.clock(Book.TIMES[o.hour][2-o.medal],false),Vector2(660,254),18,h.DIM)
		if line!="": h.words(line,Vector2(468,276),18,METAL[o.medal])
		if o.record: h.words("Best run",Vector2(836,222),20,GOOD)
	elif o.kind=="rush":
		for i in 7:
			var p = Vector2(640+(i-3)*62,214)
			h.star(p,24,h.GOLD if i<o.beaten else Color("3c3f5c"))
		h.words(Book.clock(o.time),Vector2(640,268),26,h.GOLD if o.won else h.DIM,true,h.display)
	else:
		stamp_big(h,Vector2(640,214),o.won)
		h.words(o.card.rule,Vector2(640,270),17,h.DIM,true,null,0,760)
	var who = o.speaker()
	var tint = Color(saga.cast.TINT[who])
	h.band(Vector2(640,356),780,112,Color("1a2348"),18)
	portrait(h,Vector2(316,356),46,who)
	h.words(saga.cast.NAMES[who],Vector2(384,330),18,tint,false,h.display)
	var rows = saga.page.fold(h.say(o.verdict()),h.bold,19,610)
	for i in rows.size(): h.words(rows[i],Vector2(384,358+i*25),19,h.PEARL,false)
	if o.kind=="trial":
		for k in 3:
			var p = Vector2(504+k*112,446 if o.prize==0 else 438)
			coin(h,p,11,3-k)
			h.words(Book.clock(Book.TIMES[o.hour][k],false),p+Vector2(20,7),18,h.PAPER if o.time<=Book.TIMES[o.hour][k] else h.DIM,false)
	if o.prize>0:
		saga.page.shard(h,Vector2(560,468),9)
		h.words("+%d seconds"%o.prize,Vector2(580,475),20,h.PEARL,false)
	for i in o.fresh.size(): h.words(h.say("New coat on the hooks")+"  •  "+h.say(Book.COATS[o.fresh[i]].name),Vector2(640,500+i*22),19,h.GOLD)
	saga.page.buttons(h,items("result"),Vector2(640,566))

func stamp_big(h,p,won):
	var c = Color("e2566c") if won else Color("3c3f5c")
	h.draw_arc(p,36,0,TAU,64,c,5,true)
	h.star(p,29,c)
