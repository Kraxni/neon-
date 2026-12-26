extends RefCounted
## What is worth a look just now. The screen belongs to the hour: hearts, tools
## and news come up when something about them changes, stay long enough to be
## read, and slip away again. Standing still for a moment brings them all back.
const Map = preload("res://game/chart.gd")
const Tongue = preload("res://game/tongue.gd")
const EDGE = 1238.0
var saga
var game
var seen = {}
var hold = {}
var was = {}
var fuss = 0.0
var rest = 0.0
var label = ""
var soft = GradientTexture2D.new()

func setup(controller):
	saga = controller
	game = saga.game
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(.5,.5)
	soft.fill_to = Vector2(1,.5)
	soft.width = 128
	soft.height = 128
	soft.gradient = Gradient.new()
	soft.gradient.offsets = PackedFloat32Array([0.0,.35,1.0])
	soft.gradient.colors = PackedColorArray([Color(1,1,1,1),Color(1,1,1,.72),Color(1,1,1,0)])

func changed(id,what,seconds):
	if was.has(id) and was[id]==what: return false
	was[id] = what
	hold[id] = maxf(hold.get(id,0.0),seconds)
	return true

func fresh(): return saga.done<1

func attend(dt):
	var b = game.battle
	var fight = saga.arena!=null or b.enemies.any(func(e): return e.hp>0)
	fuss = 2.2 if fight else maxf(0,fuss-dt)
	rest = 0.0 if fuss>0 or not game.move_input().is_zero_approx() or game.dash>0 else rest+dt
	for id in hold: hold[id] = maxf(0,hold[id]-dt)
	changed("hearts",[game.health,game.max_hearts()],3.4)
	changed("name",game.element,1.5)
	changed("steel",game.blade.tool,3.2)
	# What was picked up in a fight is counted when the fight is over.
	if fuss<=0: changed("purse",[saga.wallet,saga.letters],2.8)
	changed("task",[saga.place().name,task()],6.0)
	if saga.arena: changed("wave",[saga.arena.id,saga.wave],1.2)
	var c = saga.company
	if changed("nova",b.surge>=1,2.6 if b.surge>=1 else 0.0) and b.surge>=1: label = "nova"
	var warm = c.now()!="" and c.charge>=1 and c.part==""
	if changed("friend",warm,2.6 if warm else 0.0) and warm: label = "friend"
	var look = rest>1.7 or not game.options.quiet
	var busy = fuss>0
	var want = {"hearts":busy or game.health<game.max_hearts() or due("hearts"),"purse":due("purse"),"task":due("task") and not busy,
		"count":saga.arena!=null and saga.boss==null,"schools":busy or due("name"),"name":due("name"),"steel":due("steel") or busy and fresh(),
		"powers":busy or c.part!="","label":busy and (due("nova") or due("friend")),"keys":fresh() and saga.level_time<40 or rest>3.4 or not game.options.quiet}
	for id in want:
		var on = want[id] or look and not id in ["count","name","keys","label"]
		seen[id] = move_toward(seen.get(id,0.0),1.0 if on else 0.0,dt*(7.0 if on else 2.4))

func due(id): return hold.get(id,0.0)>0

func task():
	var goal = saga.page.next_goal()
	var text = goal.text if goal else ("Choose an hour" if saga.level<0 else "")
	return saga.board.task() if saga.outing and text=="" else text

# Runs a painter at the strength its panel has just now.
func show(h,id,painter):
	h.ink = smoothstep(0.0,1.0,seen.get(id,0.0))
	if h.ink>.01: painter.call(h)
	h.ink = 1.0

func pool(h,p,wide,tall,dark=.30):
	h.draw_texture_rect(soft,Rect2(p-Vector2(wide,tall)*.5,Vector2(wide,tall)),false,h.tone(Color(.04,.04,.07,dark)))

func right(h,s,p,px,tint,f=null,wide=0):
	while wide>0 and px>11 and h.measure(s,px,f)>wide: px -= 1
	h.words(s,p-Vector2(h.measure(s,px,f),0),px,tint,false,f,5)

# --- Corners ----------------------------------------------------------------

func corner(h):
	show(h,"hearts",hearts)
	show(h,"purse",purse)
	if saga.outing: saga.board.clock(h)
	show(h,"task",news)
	if saga.arena: show(h,"count",count)
	if game.save_failed: right(h,"Save unavailable",Vector2(EDGE,124),16,h.PAPER)

func hearts(h):
	var most = game.max_hearts()
	pool(h,Vector2(34+17*most,46),110+44*most,118)
	for i in most:
		# The last one beats.
		var beat = 1.18+(.14*maxf(0,sin(game.elapsed*7)) if game.health==1 and i==0 else 0.0)
		h.draw_set_transform(Vector2(48+33*i,46),0,Vector2.ONE*beat)
		h.heart(Vector2.ZERO,i<game.health)
	h.draw_set_transform(Vector2.ZERO)
	if saga.owed<=0 or game.health>=most: return
	# The heart just lost can still be won back while its ring lasts.
	var q = Vector2(48+33*game.health,46)
	var part = saga.repaid/saga.price()
	var glow = Color("ffd59a")
	for k in 5: h.diamond(q+Vector2.from_angle(-PI/2+TAU*k/5)*22,4,glow if k<part*5-.01 else h.NIGHT)
	h.circle(q+Vector2(0,1),7*part+1.5*sin(game.elapsed*14)*(1-part)+2,glow)
	h.draw_arc(q,17,-PI/2,-PI/2+TAU*saga.owed/saga.OWED,32,h.tone(glow),2.6,true)
	h.words("Hit back",Vector2(48+33*most,52),16,glow,false,null,5)

func purse(h):
	if saga.outing: return
	pool(h,Vector2(110,88),260,76,.24)
	saga.page.shard(h,Vector2(48,86),8)
	var text = str(saga.wallet)
	h.words(text,Vector2(64,93),19,h.PAPER,false,null,5)
	if saga.level<0: return
	var x = 90+h.measure(text,19)
	for i in 4:
		var p = Vector2(x+27*i,86)
		var got = (saga.letters>>saga.post(saga.level,i))&1
		h.poly(p,[[-11,-8],[11,-8],[11,8],[-11,8]],h.NIGHT)
		h.poly(p,[[-9,-6],[9,-6],[9,6],[-9,6]],h.GOLD if got else Color("55525c"))
		h.line(p+Vector2(-9,-6),p+Vector2(0,1),h.NIGHT,1.6)
		h.line(p+Vector2(0,1),p+Vector2(9,-6),h.NIGHT,1.6)

func news(h):
	pool(h,Vector2(EDGE-130,58),470,120)
	right(h,saga.place().name,Vector2(EDGE,50),20,h.GOLD,h.display,380)
	right(h,task(),Vector2(EDGE,76),17,h.PEARL,null,400)

# Which wave this is, and one mark for everybody still to beat.
func count(h):
	if saga.outing and saga.outing.kind=="trial": return
	pool(h,Vector2(EDGE-66,54),300,104,.26)
	var endless = saga.arena.endless
	# A new wave lands with a bump, and needs no banner.
	var px = 18+roundi(8*smoothstep(.7,1.2,hold.get("wave",0.0)))
	if endless: right(h,"Wave %d     Best %d"%[saga.wave+1,saga.queue_best],Vector2(EDGE,48),px,h.GOLD)
	elif saga.arena.waves.size()>1: right(h,"Wave %d of %d"%[mini(saga.wave+1,saga.arena.waves.size()),saga.arena.waves.size()],Vector2(EDGE,48),px,h.GOLD)
	var left = game.battle.enemies.filter(func(e): return e.hp>0).size()+saga.understudies.size()
	for i in mini(left,14):
		var p = Vector2(EDGE-6-17*i,68)
		h.diamond(p,8,h.NIGHT)
		h.diamond(p,5.4,h.PEARL)

# --- What is in your hands --------------------------------------------------

func tools(h):
	show(h,"schools",schools)
	show(h,"steel",steel)
	show(h,"powers",powers)
	show(h,"keys",keys)
	var b = game.battle
	if b.counter>0:
		var p = Vector2(640,500)
		h.words("Perfect   /   %s  Counter"%("RT" if game.pad else "J"),p+Vector2(0,4),19,h.GOLD,true,null,7)
		h.line(p+Vector2(-80,15),p+Vector2(-80+160*b.counter/.95,15),h.GOLD,3)

const HANDS = Vector2(640,664)
func schools(h):
	var n = game.chapter+1
	var b = game.battle
	var hint = b.aim.weak if is_instance_valid(b.aim) and b.aim.hp>0 and b.aim.guardian==null else -1
	pool(h,HANDS,90+62*n,112,.36)
	for i in n:
		var active = game.element==i
		var p = HANDS+Vector2((i-(n-1)*.5)*58,-3 if active else 2)
		var r = 25.0 if active else 17.0
		var tint = Color(Map.COLORS[i])
		h.circle(p,r+2,h.NIGHT)
		h.rim(p,r,h.GOLD if active else Color(tint,.75),2.6 if active else 1.8)
		h.emblem(p,r*.80,i,tint)
		if active and game.recovery>0: h.draw_arc(p,r,-PI*.5,TAU*(1-clampf(game.recovery/game.recovery_length,0,.9999))-PI*.5,48,h.tone(h.PEARL),2.8,true)
		if saga.armed(i):
			# The outer ring is the weapon, and how rested its own art is.
			var ratio = 1-game.blade.rest_ratio(i)
			h.draw_arc(p,r+6,PI*.75,PI*2.25,40,h.tone(h.NIGHT),5,true)
			if ratio>0: h.draw_arc(p,r+6,PI*.75,PI*.75+PI*1.5*ratio,40,h.tone(h.GOLD if ratio>=1 else tint),2.8,true)
		if n>1 and i==hint and not active:
			# What the foe in front of you cannot stand.
			var q = p-Vector2(0,34+2.5*sin(game.elapsed*7))
			h.poly(q,[[-8,-6],[8,-6],[0,6]],h.NIGHT,1.4)
			h.poly(q,[[-8,-6],[8,-6],[0,6]],h.GOLD)
		if not game.pad and n>1: h.words(str(i+1),p+Vector2(0,r+(20 if active else 19)),13,h.GOLD if active else h.DIM,true,null,4)
	var over = HANDS-Vector2(0,48)
	var fraction = b.charge_time/b.WINDUP
	if b.charging or b.heavy_ready:
		var full = fraction>=1 or b.heavy_ready
		h.line(over+Vector2(-62,0),over+Vector2(62,0),h.NIGHT,9)
		h.line(over+Vector2(-60,0),over+Vector2(-60+120*clampf(fraction,.01,1),0),h.GOLD if full else Color(Map.COLORS[game.element]),5)
		if full: h.words("Release",over-Vector2(0,12),17,h.GOLD,true,null,6)
	elif seen.get("name",0.0)>.02:
		var ink = h.ink
		h.ink *= seen.name
		h.words(Map.ELEMENTS[game.element],over+Vector2(0,5),19,Color(Map.COLORS[game.element]).lerp(h.PAPER,.4),true,h.display,6)
		h.ink = ink
	elif b.combo>0 and not b.enemies.is_empty():
		var tint = Color(Map.COLORS[b.last_element])
		for i in 3:
			var q = over+Vector2((i-1)*21,0)
			h.diamond(q,8,h.NIGHT)
			h.diamond(q,5.4,tint if i<b.combo else Color(h.DIM,.35))
		if b.combo==3: h.star(over+Vector2(21,0),11,h.PAPER)

func steel(h):
	var blade = game.blade
	var tool = blade.tool
	if not saga.armed(tool): return
	pool(h,Vector2(EDGE-86,660),330,100,.28)
	right(h,blade.Arsenal.NAMES[tool],Vector2(EDGE,656),19,h.PAPER,h.display,260)
	right(h,("Hold X   " if game.pad else "{G}   ")+Tongue.of(blade.Arsenal.ARTS[tool]),Vector2(EDGE,680),15,h.GOLD if blade.rests[tool]<=0 else h.DIM,null,260)

# Three things that fill up, side by side: a friend, the nova, the minute.
func powers(h):
	var x = 62.0
	if saga.company.now()!="" or saga.company.part!="":
		friend(h,Vector2(x,652))
		x += 66
	var b = game.battle
	if b.surge>0:
		var full = b.surge>=1
		var p = Vector2(x,652)
		h.circle(p,24,h.NIGHT)
		h.rim(p,21,Color("4c4854"),2.4)
		h.draw_arc(p,21,-PI/2,minf(b.surge,1)*TAU-PI/2,56,h.tone(h.GOLD),3.4,true)
		h.star(p,15.0+(2.4*sin(game.elapsed*6) if full else 0.0),h.GOLD if full else Color("a99c94"))
		if full: h.words("LS" if game.pad else "{R}",p+Vector2(0,42),14,h.GOLD,true,null,4)
		x += 60
	if "hold" in saga.bonds: minute(h,Vector2(x,652))
	if seen.get("label",0.0)>.02:
		var ink = h.ink
		h.ink *= seen.label
		if label=="nova": h.words("Nova",Vector2(36,612),17,h.GOLD,false,null,5)
		elif saga.company.now()!="": h.words(saga.company.NAMES[saga.company.now()],Vector2(36,612),17,h.GOLD,false,null,5)
		h.ink = ink

func friend(h,p):
	var c = saga.company
	var here = c.part!=""
	var who = c.who if here else c.now()
	var full = c.charge>=1 and not here
	var tint = Color(c.TINT[who])
	var r = 23.0+(1.3*sin(game.elapsed*6) if full else 0.0)+5.0*c.glow
	h.circle(p,r+5,h.NIGHT)
	h.circle(p,r,tint.darkened(.55 if full or here else .72))
	var i = c.ORDER.find(who)
	var bright = tint.lightened(.25) if full or here else Color(tint,.6)
	if i<4: h.emblem(p,r*.72,i,bright)
	else:
		# The fifth has a line to each of the four.
		for k in 4: h.line(p,p+Vector2.from_angle(PI*.25+PI*.5*k)*r*.62,bright,2.0)
		for k in 4: h.circle(p+Vector2.from_angle(PI*.25+PI*.5*k)*r*.62,3.0,bright)
		h.circle(p,4.6,bright)
	h.rim(p,r+3,Color("4c4854"),2.4)
	var part = clampf(1-c.since/c.STAY[who],0,1) if c.part=="act" else (float(here) if here else c.charge)
	if part>0: h.draw_arc(p,r+3,-PI/2,part*TAU-PI/2,60,h.tone(tint if here else h.GOLD if full else tint.lerp(h.PEARL,.35)),3.6,true)
	if full: h.words("D-pad left" if game.pad else "{Z}",p+Vector2(0,42),14,h.GOLD,true,null,4)

func minute(h,p):
	var ready = saga.held_rest<=0 and saga.held<=0
	h.circle(p,22,h.NIGHT)
	h.draw_arc(p,19,-PI/2,-PI/2+TAU*(1-saga.held_rest/saga.HOLD_REST),40,h.tone(h.GOLD if ready else h.DIM),3.2,true)
	h.line(p,p+Vector2(0,-12),h.PAPER,2.8)
	h.line(p,p+Vector2(8,3),h.PAPER,2.8)
	if ready: h.words("Back" if game.pad else "{V}",p+Vector2(0,42),14,h.GOLD,true,null,4)

func keys(h):
	if h.ink<.05: return
	var text = "X   Blade   /   RT   Cast   /   Y   Use" if game.pad else ("Click   Strike   /   Right click   Cast   /   {F}   Use" if game.own_mouse() else "Click   Cast   /   {H}   Blade   /   {F}   Use")
	h.words(text,Vector2(36,708),15,h.PEARL,false,null,5)
	right(h,"Menu   Pause" if game.pad else "Esc   Pause",Vector2(EDGE,708),15,h.PEARL)

# --- How it is going --------------------------------------------------------

func flair(h):
	var brawl = game.battle.brawl
	var r = brawl.rank()
	var b = game.blade
	var y = 122.0
	if r>0:
		var tint = Color([h.PEARL,h.PEARL,Color("9fe8c8"),Color("8fd4ff"),Color("ffb0d8"),h.GOLD][r])
		right(h,brawl.RANKS[r],Vector2(EDGE,y),roundi(22*(1+.8*brawl.pop)),tint,h.display,230)
		h.line(Vector2(EDGE-110,y+11),Vector2(EDGE,y+11),h.NIGHT,6)
		h.line(Vector2(EDGE-110*fposmod(brawl.style,1.0),y+11),Vector2(EDGE,y+11),tint,3.4)
		y += 36
	if b.streak>=4: right(h,"%d hits"%b.streak,Vector2(EDGE,y),roundi(18*(1.0+.25*maxf(0,b.streak_time-2.35))),h.GOLD)
	var ripe = brawl.ripe()
	for foe in game.battle.enemies:
		var p = foe.position+Vector3.UP*(foe.body.position.y+1.1)
		if foe.hp<=0 or game.camera.is_position_behind(p) or not game.camera.is_position_in_frustum(p): continue
		var q = game.camera.unproject_position(p)
		if foe==ripe:
			var text = ("X" if game.pad else "Click" if game.own_mouse() else "{H}")+"   Finish"
			h.band(q-Vector2(0,58),h.measure(text,17)+40,31,h.NIGHT,12)
			h.words(text,q-Vector2(0,52),17,h.GOLD)
		elif foe.daze>.05 and foe.guardian==null:
			for i in 4: h.diamond(q+Vector2(-21+14*i,-34),5,h.GOLD if foe.daze>i*.25 else h.NIGHT)
