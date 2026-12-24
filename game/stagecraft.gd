extends Node3D
## What the ring itself does during a champion's fight. Each one has a trick
## that no other fight has, always shown on the floor before it bites.
const Map = preload("res://game/chart.gd")
const TRICKS = {"The Overwinder":"hands","The Hushkeeper":"book","Old Rush Hour":"traffic","The Unfiled":"squares"}
const HINTS = {"hands":"The clock has started. Jump its hands!","book":"The book is closing. Get to the bright page!","traffic":"Rush hour! Keep out of the red lanes.","squares":"It is crossing out days. Stand on a clean one!"}
var game
var kit
var boss
var trick = ""
var center = Vector3.ZERO
var radius = 9.0
var clock = 0.0
var next = 6.0
var told = false
var hands = []
var acts = []

func setup(owner,actor,title,ring):
	game = owner.game
	kit = owner.kit
	boss = actor
	trick = TRICKS.get(title,"")
	center = ring.center
	radius = ring.radius
	position = center

func box(parent,p,size,tint,glow=1,rot=Vector3.ZERO): return kit.part(parent,"box",p,size,tint,glow,rot)

func piece(parent,name,p,size,rot=Vector3.ZERO):
	var n = kit.part(parent,"Prop"+name,p,size,"ffffff",40,rot)
	n.visibility_range_end = 0
	return n

func tick(dt):
	if trick=="": return
	if not is_instance_valid(boss) or boss.hp<=0: return strike_set()
	clock += dt
	for i in range(acts.size()-1,-1,-1):
		var act = acts[i]
		act.age += dt
		if act.age>=0 and act.run.call(act,dt):
			act.node.queue_free()
			acts.remove_at(i)
	if trick=="hands": return sweep(dt)
	# Champions keep the floor to themselves while they are seeing stars.
	if boss.dazed<=0: next -= dt
	if next>0: return
	if not told:
		told = true
		game.shout(HINTS[trick],2.6)
	next = {"book":8.5,"traffic":6.4,"squares":8.0}[trick]-1.1*boss.phase
	match trick:
		"book": close_book()
		"traffic":
			var across = randf()*TAU
			for k in 1+boss.phase: lane(across+PI*.5*(k%2),(k-boss.phase*.5)*2.9+randf_range(-1,1),.55*k)
		"squares": cross_out()

# When the champion falls the scenery goes with them, in a puff of paper.
func strike_set():
	trick = ""
	for old in acts:
		if old.node.visible: game.flair.puff(old.node.global_position,8,4.0,"fff0dc",.6)
		old.node.queue_free()
	acts.clear()
	for h in hands:
		for k in 8: game.flair.puff(center+Vector3.RIGHT.rotated(Vector3.UP,h.angle)*(k-3.5)*2.2,1,.8,"fff0dc",.5)
		h.node.queue_free()
	hands.clear()

# Anything big that swings between the lens and the hero turns to gauze.
func gauze(sheet):
	var inv = sheet.global_transform.affine_inverse()
	var a = inv*game.camera.position
	var b = inv*(game.player.position+Vector3.UP)
	var hides = signf(a.y)!=signf(b.y) or absf(a.y)<1.6
	var now = move_toward(sheet.get_meta("gauze",0.0),1.0 if hides else 0.0,.09)
	if now==sheet.get_meta("gauze",0.0): return
	sheet.set_meta("gauze",now)
	for n in sheet.get_children(): n.set_instance_shader_parameter("veil",now)

func start(age,run,extra={}):
	var act = {"node":kit.node(self),"age":-age,"run":run}
	act.merge(extra)
	act.node.visible = age<=0
	acts.append(act)
	return act

# True when the hero, or where they dodged from, stood in the bad place.
func strike(inside,height=1.6): game.saga.duo.all(caught.bind(inside,height))

func caught(inside,height):
	var low = game.spirit.position.y<height
	var here = inside.call(game.player.position-center) and low
	var there = inside.call(game.dodge_origin-center) and low
	game.test_zone(here,there,boss)

func thud(at,pitch):
	game.sound.cue_at("downbeat",at,pitch,-2)
	if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.13)

# --- The Overwinder: two hands sweep the whole ring -------------------------

func sweep(dt):
	while hands.size()<mini(2,boss.phase):
		var n = kit.node(self,Vector3.UP*.5)
		piece(n,"Hub",Vector3.ZERO,Vector3.ONE*1.2)
		for s in [0,PI] if hands.size()==0 else [0.0]: piece(n,"Hand",Vector3.ZERO,Vector3(radius-.4,1.4,2.0),Vector3(0,s,0))
		var away = Map.flat(game.player.position-center)
		hands.append({"node":n,"angle":atan2(-away.z,away.x)+PI*.5,"age":0.0,"rate":[.62,-.95][hands.size()],"arms":2 if hands.size()==0 else 1,"last":0.0})
		game.shout(HINTS.hands,2.4)
		game.sound.cue_at("plate",center,.6,-3)
	for h in hands:
		h.age += dt
		var live = h.age>1.6
		if live and boss.dazed<=0: h.angle += h.rate*dt
		h.node.rotation.y = h.angle
		h.node.scale = Vector3(minf(1,h.age/1.4),1,1 if live else .3+.2*sin(h.age*30))
		if not live: continue
		game.saga.duo.all(brushed.bind(h))

func brushed(h):
	var hero = Map.flat(game.player.position-center)
	if hero.length()<1.0 or hero.length()>radius or game.spirit.position.y>.78: return
	var part = TAU/h.arms
	var off = fposmod(atan2(-hero.z,hero.x)-h.angle+part*.5,part)-part*.5
	if absf(sin(off))*hero.length()<.42 and absf(off)<1.2: game.test_zone(true,true,boss)

# --- The Hushkeeper: half the ring is a page about to be turned ------------

func close_book():
	var axis = Vector3.RIGHT.rotated(Vector3.UP,randf()*TAU)
	if axis.dot(Map.flat(game.player.position-center))<0: axis = -axis
	var act = start(0,turn_page,{"axis":axis,"hit":false})
	act.node.rotation.y = atan2(-axis.z,axis.x)
	for i in 7:
		var x = radius*(i+.5)/7
		var half = sqrt(maxf(.1,radius*radius-x*x))
		box(act.node,Vector3(x,.1,0),Vector3(radius/7-.12,.03,half*2-.3),"ff5a72")
	var cover = kit.node(act.node,Vector3(0,.2,0))
	box(cover,Vector3(radius*.5,0,0),Vector3(radius,.28,radius*1.62),"6e2440",0)
	box(cover,Vector3(radius*.5,-.2,0),Vector3(radius*.94,.18,radius*1.52),"fff0d2",0)
	for k in 8: box(cover,Vector3(radius*.5,-.31,-radius*.6+k*radius*.17),Vector3(radius*.74,.02,.09),"b99ad0",0)
	act.cover = cover
	cover.rotation.z = 2.3
	game.sound.cue_at("shift",center,.5,-3)

func turn_page(act,_dt):
	const SHUT = 1.75
	var u = act.age/SHUT
	for i in 7: act.node.get_child(i).visible = act.age<SHUT and (act.age<1.1 or int(act.age*14)%2==0)
	act.cover.rotation.z = 2.3*(1-smoothstep(.55,1.0,u)) if act.age<SHUT else 2.3*smoothstep(SHUT+.45,SHUT+1.2,act.age)
	gauze(act.cover)
	if act.age>=SHUT and not act.hit:
		act.hit = true
		thud(center,.55)
		game.flair.puff(center+act.axis*radius*.45,14,8.0,"fff0dc",.8)
		game.battle.pulse(center+act.axis*radius*.4+Vector3.UP*.4,"fff0d2",radius*1.4)
		for k in 6: game.burst(center+act.axis*radius*randf_range(.2,.9)+Vector3(randf_range(-3,3),.5,randf_range(-3,3)),"fff3dc",7,4)
		strike(func(v): return v.dot(act.axis)>.15,2.2)
	return act.age>SHUT+1.25

# --- Old Rush Hour: the five o'clock goes straight through -----------------

func lane(angle,offset,delay):
	offset = clampf(offset,-radius*.72,radius*.72)
	var act = start(delay,drive,{"angle":angle,"offset":offset,"hurt":[],"gone":false})
	act.node.rotation.y = angle
	var half = sqrt(radius*radius-offset*offset)
	act.half = half
	for k in int(half*2/1.5):
		var z = -half+(k+.5)*1.5
		box(act.node,Vector3(offset,.1,z),Vector3(1.9,.03,.24),"ff6a4a")
		box(act.node,Vector3(offset,.1,z+.4),Vector3(.24,.03,.6),"ffd05a")
	var car = kit.node(act.node,Vector3(offset,.0,-half-9))
	piece(car,"Trunk",Vector3(0,.35,.3),Vector3(1.25,1.0,1.7))
	piece(car,"Barrel",Vector3(0,1.55,-.1),Vector3.ONE*.8,Vector3(PI/2,0,0))
	for s in [-1,1]:
		for z in [-.75,1.2]: piece(car,"Wheel",Vector3(.86*s,.5,z),Vector3.ONE*1.05)
		box(car,Vector3(.42*s,1.0,1.42),Vector3(.32,.32,.08),"fff6b0")
	act.car = car
	car.hide()

func drive(act,_dt):
	const WARN = 1.15
	const SPAN = .85
	act.node.visible = true
	if act.age-_dt<0: game.sound.cue_at("warn",center,.7,-4)
	if act.age<WARN: return false
	var u = (act.age-WARN)/SPAN
	var from = -act.half-7
	var z = lerpf(from,-from,u)
	act.car.show()
	act.car.position = Vector3(act.offset,.05*absf(sin(act.age*40)),z)
	if not act.gone:
		act.gone = true
		game.sound.cue_at("plate",center,.45,-1)
	var turn = Basis(Vector3.UP,act.angle)
	var at = turn*Vector3(act.offset,0,z)
	var ahead = turn*Vector3.BACK
	var inside = func(v):
		var gap = Map.flat(v-at)
		return absf(gap.dot(ahead))<1.7 and absf(gap.cross(ahead).y)<1.12
	game.saga.duo.all(func():
		var who = "hero%d"%game.saga.duo.side
		if who in act.hurt or not inside.call(game.player.position-center) or game.spirit.position.y>=1.9: return
		act.hurt.append(who)
		caught(inside,1.9))
	# The traffic does not care whose side anybody is on.
	for foe in game.battle.enemies:
		if foe.hp<=0 or foe in act.hurt or not inside.call(foe.position-center): continue
		act.hurt.append(foe)
		foe.blasted(90 if foe.guardian else 60,ahead)
		game.burst(foe.position+Vector3.UP,"ffd27a",14,4)
	return u>=1

# --- The Unfiled: nine days, and some of them are being crossed out --------

func cross_out():
	var spare = [2,2,1][mini(2,boss.phase)]
	var cells = range(9)
	cells.shuffle()
	var size = radius*1.36/3.0
	var act = start(0,erase,{"bad":cells.slice(spare),"size":size,"hit":false,"marks":[]})
	for c in 9:
		var p = Vector3((c%3-1)*size,.1,(c/3-1)*size)
		var bad = c in act.bad
		var n = kit.node(act.node,p)
		var tint = "e0405c" if bad else "7ff0c8"
		for s in [-1,1]:
			box(n,Vector3(0,0,size*.46*s),Vector3(size*.92,.03,.1),tint)
			box(n,Vector3(size*.46*s,0,0),Vector3(.1,.03,size*.92),tint)
			if bad: box(n,Vector3.UP*.01,Vector3(.3,.03,size*1.05),tint,1,Vector3(0,PI*.25*s,0))
		if not bad: kit.part(n,"line",Vector3.UP*.02,Vector3(size*.6,1,size*.6),tint,1)
		act.marks.append(n)
	game.sound.cue_at("tinkle",center,.6,-2)

func erase(act,_dt):
	const DUE = 1.9
	for c in act.bad:
		act.marks[c].scale = Vector3.ONE*(1.0 if act.age<1.2 else .94+.06*sin(act.age*40))
	if act.age>=DUE and not act.hit:
		act.hit = true
		thud(center,.8)
		for c in act.bad: game.burst(center+act.marks[c].position+Vector3.UP*.5,"f2ecff",12,5)
		for c in act.bad: game.battle.pulse(center+act.marks[c].position+Vector3.UP*.3,"fff6ff",act.size)
		strike(func(v):
			var cell = Vector2i(roundi(v.x/act.size)+1,roundi(v.z/act.size)+1)
			return cell.x>=0 and cell.y>=0 and cell.x<3 and cell.y<3 and (cell.x+cell.y*3) in act.bad)
	if act.age>DUE:
		for c in 9: act.marks[c].scale = Vector3.ONE*maxf(.01,1-(act.age-DUE)/.35)
	return act.age>DUE+.35
