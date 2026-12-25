extends RefCounted
## The notice board in the Waiting Room, the coat hooks behind it, the clock
## over an outing, the favours between two rounds of the long night, and the
## page that closes it all.
const Map = preload("res://game/chart.gd")
const Text = preload("res://game/saga_script.gd")
const Outing = preload("res://game/outing.gd")
const Book = preload("res://game/wagers.gd")
const Night = preload("res://game/small_hours.gd")
const METAL = [Color("3c3f5c"),Color("d98a55"),Color("cfd8ea"),Color("ffd585")]
const GOOD = Color("9df0b4")
const BAD = Color("ff9a94")
const RUSH = 28
const NIGHT = 29
const ALBUM = 30
const HOOKS = 31
const LEAVE = 32
var saga
var game
var album = preload("res://game/album.gd").new()

func setup(controller):
	saga = controller
	game = saga.game
	album.setup(saga)

func open_hour(h): return saga.done>h

func wager(slot): return Book.of(slot/4)[slot%4-1]

func items(mode):
	match mode:
		"board":
			var list = []
			for i in 28: list.append("notice%d"%i)
			return list+["notice28","notice29","The album","The coat hooks","Leave the board"]
		"coats":
			var list = []
			for i in Book.COATS.size(): list.append("coat%d"%i)
			return list+["Back to the board"]
		"result": return ["Once more","Back to the board"]
		"album": return album.items()
		"favour":
			var list = []
			for i in saga.outing.hand.size(): list.append("favour%d"%i)
			return list
	return []

# Seven rows of four, and five buttons underneath.
func steer(slot,across,down):
	if game.mode=="album": return album.steer(slot,across,down)
	if slot>=RUSH:
		if across: return RUSH+posmod(slot-RUSH+across,5)
		return [0,1,2,3,3][slot-RUSH]+(24 if down<0 else 0)
	if across: return slot/4*4+posmod(slot%4+across,4)
	var row = slot/4+down
	if row<0 or row>6: return [RUSH,NIGHT,ALBUM,LEAVE][slot%4]
	return row*4+slot%4

func activate(choice):
	if game.mode=="album": return album.activate(choice)
	if choice.begins_with("favour"):
		saga.outing.keep_favour(int(choice.trim_prefix("favour")))
		return true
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
		"The album": album.open(game.mode)
		"The coat hooks":
			game.mode = "coats"
			game.slot = saga.coat
			view = Vector2(game.camera.reach,game.camera.orbit)
		"Leave the board": game.mode = "play"
		"Once more","Start again": saga.outing.again()
		"Back to the board":
			var hooks = game.mode=="coats"
			var hour = saga.outing.hour if saga.outing else 0
			if hooks:
				game.camera.reach = view.x
				game.camera.orbit = view.y
			if saga.outing: saga.come_back()
			else: Outing.wear(saga)
			game.mode = "board"
			game.slot = HOOKS if hooks else came_from
			if came_from==ALBUM and not hooks:
				came_from = 0
				album.open("board",album.FOES.size()+hour)
			elif came_from==NIGHT and not hooks and saga.night.has("time"): tell("won",func(): game.mode = "board")
		_: return false
	return true

# The notice that was taken last, so the board opens where it was left.
var came_from = 0
var view = Vector2.ZERO
func take(slot):
	game.slot = slot
	if not ready(slot):
		game.sound.cue("warn",1.4,-12)
		return
	came_from = slot
	if slot==RUSH: Outing.open(saga,"rush",0)
	elif slot==NIGHT: tell("open",func(): Outing.open(saga,"night",0))
	elif slot%4==0: Outing.open(saga,"trial",slot/4)
	else: Outing.open(saga,"wager",slot/4,wager(slot))

# Something is said about the Small Hours once before the first of them, and once
# after the last.
func tell(part,then):
	if saga.night.get(part,false): return then.call()
	saga.night[part] = true
	saga.save()
	saga.play("night_"+part,then)

func lost(n): return "No heart lost" if n==0 else ("One heart lost" if n==1 else "%d hearts lost"%n)

func ready(slot):
	if slot==RUSH: return saga.done>saga.LAST
	return saga.done>=Night.NEEDED if slot==NIGHT else open_hour(slot/4)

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
	var x = 74.0
	for i in 5:
		var wide = [286,212,186,212,212][i]
		var p = Vector2(x+wide*.5,655)
		x += wide+6
		var bright = game.slot==RUSH+i
		h.hitboxes.append(Rect2(p-Vector2(wide*.5-2,21),Vector2(wide-4,42)))
		h.band(p,wide,42,h.GOLD if bright else Color("0f1230"),16)
		h.words([Book.ROUND.name,Night.NIGHT.name,"The album","The coat hooks","Leave the board"][i],p+Vector2(0,7),18,h.NIGHT if bright else (h.PAPER if i>1 or ready(RUSH+i) else h.DIM),true,null,0,wide-34)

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
	if slot==ALBUM:
		h.words("Everybody you have ever fought, how to beat them, and an encore from every champion",Vector2(640,543),20,h.PEARL,true,null,0,1060)
		h.words("%d of 25 faces"%album.tally(),Vector2(640,573),18,h.GOLD)
		return
	if not ready(slot):
		h.words({RUSH:"Finish the story first",NIGHT:"Restore three hours first"}.get(slot,"Restore this hour first"),Vector2(640,555),21,h.DIM)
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
	elif slot==NIGHT:
		who = Night.NIGHT.who
		text = Night.NIGHT.text
		rule = Night.NIGHT.rule
		name_ = Night.NIGHT.name
	elif slot%4>0:
		var w = wager(slot)
		who = w.who
		text = w.text
		rule = w.rule
		name_ = w.name
	portrait(h,Vector2(148,548),54,who)
	h.words(name_,Vector2(224,504),23,Color(saga.cast.TINT[who]),false,h.display)
	var rows = saga.page.fold(h.say(text),h.bold,18,860 if slot%4 or slot>=RUSH else 700)
	for i in rows.size(): h.words(rows[i],Vector2(224,532+i*24),18,h.PEARL,false)
	h.words(rule,Vector2(224,532+rows.size()*24+8),18,h.GOLD,false,null,0,880 if slot%4 or slot>=RUSH else 700)
	if slot<RUSH and slot%4==0:
		for k in 3:
			var p = Vector2(1000,510+k*35)
			coin(h,p,12,3-k)
			h.words(Book.clock(Book.TIMES[slot/4][k],false),p+Vector2(28,7),19,h.PAPER,false)
	elif slot==RUSH and saga.rush.get("time",0.0)>0: h.words("Best   "+Book.clock(saga.rush.time),Vector2(1080,506),19,h.GOLD)
	elif slot==NIGHT and saga.night.has("time"): h.words("Best   "+Book.clock(saga.night.time),Vector2(1080,506),19,h.GOLD)
	elif slot==NIGHT and saga.night.get("count",0)>0: h.words("Best   %d of 12"%saga.night.count,Vector2(1080,506),19,h.GOLD)
	elif slot==RUSH and saga.rush.get("count",0)>0: h.words("Best   %d of 7"%saga.rush.count,Vector2(1080,506),19,h.GOLD)

# --- The coat hooks -----------------------------------------------------------

func coats(h):
	h.draw_texture_rect(h.menu_shade,Rect2(Vector2(1280,0),Vector2(-1280,720)),false)
	h.band(Vector2(956,360),560,672,Color("0c1531f0"),40)
	h.words("The coat hooks",Vector2(956,72),34,h.PAPER,true,h.display)
	var mine = Outing.wardrobe(saga)
	for i in Book.COATS.size():
		var p = Vector2(956,112+i*44)
		var bright = game.slot==i
		var have = i in mine
		h.hitboxes.append(Rect2(p-Vector2(250,21),Vector2(500,42)))
		if bright: h.band(p,508,43,h.GOLD,16)
		var tint = Book.COATS[i].tint
		for k in 3:
			var q = p+Vector2(-222+k*17,0)
			h.circle(q,11,h.NIGHT)
			h.circle(q,9,Color(tint[k]) if have else Color("3a3d58"))
		var ink = h.NIGHT if bright else (h.PAPER if have else h.DIM)
		h.words(Book.COATS[i].name,p+Vector2(-158,-1),18,ink,false,null,0,270)
		h.words(Outing.condition(i),p+Vector2(-158,15),13,Color("4a3a20") if bright else h.DIM,false,null,0,390)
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
	var p = Vector2(117,100) if o.duelling() or o.kind=="night" else Vector2(640,44)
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
		"night":
			Night.dial(h,Vector2(66,180),44,o.beaten)
			kept(h,o,Vector2(132,162),15,4)
		"encore":
			coin(h,Vector2(46,146),12,Outing.grade(o.hurts))
			h.words(lost(o.hurts),Vector2(68,152),16,h.PEARL,false,null,5)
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

# The favours in hand, each once, with how often it was taken.
func kept(h,o,p,r,row):
	var i = 0
	for f in Night.FAVOURS:
		var n = o.gift(f.id)
		if n==0: continue
		var q = p+Vector2(i%row,i/row)*(r*2+7)
		Night.icon(h,f.id,q,r)
		if n>1:
			h.circle(q+Vector2(r*.7,r*.7),8,h.NIGHT)
			h.words(str(n),q+Vector2(r*.7,r*.7+5),13,h.PAPER)
		i += 1

# Between two rounds: three cards on the table, and only one of them comes along.
func favour(h):
	var o = saga.outing
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("090a20c4"))
	Night.dial(h,Vector2(640,92),54,o.beaten,1.0)
	h.words("Keep one of these until morning",Vector2(640,190),32,h.PAPER,true,h.display,6,900)
	h.words("%d of %d hearts left"%[game.health,saga.max_hearts()],Vector2(640,220),19,h.PEARL)
	for i in o.hand.size():
		var f = Night.favour(o.hand[i])
		var bright = game.slot==i
		var p = Vector2(640+(i-(o.hand.size()-1)*.5)*310,392-(12 if bright else 0))
		var tint = Color(Night.TINTS[f.id])
		h.hitboxes.append(Rect2(p-Vector2(140,146),Vector2(280,292)))
		h.band(p,288,300,h.GOLD if bright else Color("4a4478"),26)
		h.band(p,280,292,Color("2c2a5a") if bright else Color("191a3a"),24)
		h.band(p+Vector2(0,-120),190,3,tint)
		Night.icon(h,f.id,p+Vector2(0,-66),44)
		h.words(f.name,p+Vector2(0,16),24,h.PAPER if bright else h.PEARL,true,h.display,0,256)
		var rows = Array(saga.page.fold(h.say(f.text),h.bold,18,236))
		for k in rows.size(): h.words(rows[k],p+Vector2(0,48+k*24),18,h.PEARL if bright else h.DIM)
		var n = o.gift(f.id)
		if n>0: h.words("You have this once" if n==1 else "You have this %d times"%n,p+Vector2(0,132),14,tint)
	if not o.gifts.is_empty(): kept(h,o,Vector2(640-(o.gifts.values().filter(func(n): return n>0).size()-1)*20.5,590),17,14)
	h.words("D-pad    Choose      /      A    Keep" if game.pad else "Arrows    Choose      /      Enter    Keep",Vector2(640,668),16,h.DIM,true,null,3)

func task():
	var o = saga.outing
	if o.kind=="night": return Night.HOURS[mini(o.beaten,11)]
	if o.kind=="encore": return "Encore"
	if o.kind=="wager": return o.card.name
	return "Against the clock" if o.kind=="trial" else "%d of 7 champions"%o.beaten

# --- And after --------------------------------------------------------------------

func result(h):
	var o = saga.outing
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("0b0d26a8"))
	h.band(Vector2(640,356),860,600,Color("0c1531f2"),50)
	h.words(o.title(),Vector2(640,116),36,h.PAPER,true,h.display,0,760)
	if o.kind=="encore": h.words(h.say(Book.ENCORES[o.hour].title)+"      "+h.say("Won" if o.won else "Lost"),Vector2(640,150),20,GOOD if o.won else BAD)
	elif o.kind=="trial": h.words(Text.CHAPTERS[o.hour].name,Vector2(640,147),18,h.DIM)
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
	elif o.kind=="night":
		Night.dial(h,Vector2(468,222),52,o.beaten)
		h.words("%d of 12"%o.beaten,Vector2(690,224),46,h.GOLD,true,h.display)
		h.words(Book.clock(o.time),Vector2(690,256),20,h.PEARL)
		if o.record: h.words("Best night",Vector2(690,284),18,GOOD)
	elif o.kind=="encore":
		coin(h,Vector2(468,216),36,o.medal)
		h.words(Outing.NAMES[o.medal] if o.won else "Not this time",Vector2(468,276),18,METAL[o.medal] if o.won else h.DIM)
		h.words(lost(o.hurts),Vector2(690,216),32,h.GOLD if o.won else h.DIM,true,h.display,0,330)
		h.words(Book.clock(o.time),Vector2(690,250),20,h.PEARL)
		if o.won and o.medal<3: h.words("Gold for not losing any" if o.medal==2 else "Silver for losing two at most",Vector2(690,278),17,h.DIM)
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
	if o.kind=="night" and not o.gifts.is_empty(): kept(h,o,Vector2(640-(o.gifts.values().filter(func(n): return n>0).size()-1)*18.5,434),14,16)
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
