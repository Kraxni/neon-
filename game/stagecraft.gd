extends Node3D
## What the ring itself does during a champion's fight. Each one has a trick
## that no other fight has, always shown on the floor before it bites. The
## trick is a move in the champion's phrase like any other: it comes when the
## score says so, and nothing else happens until it is over.
const Map = preload("res://game/chart.gd")
const TRICKS = {"The Gnomon":"hands","The Hush":"book","The Procession":"traffic","The Omission":"squares"}
const HINTS = {"hands":"The hands are going round. Jump them!","book":"The book is closing. Get to the bright page!","traffic":"They are coming through. Keep out of the red lanes.","squares":"It is striking out the hours. Stand on a clean one!"}
var game
var kit
var boss
var trick = ""
var center = Vector3.ZERO
var radius = 9.0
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

func busy(): return not hands.is_empty() or acts.any(func(a): return not a.get("spent",false))

func perform(what):
	if not told and not game.saga.scored():
		told = true
		game.shout(HINTS[what],2.6)
	match what:
		"hands": wind_up()
		"book":
			close_book(0.0,1)
			# In the last verse it reads on to the other side.
			if boss.phase>1: close_book(1.45,-1)
		"traffic":
			var gap = Map.flat(game.player.position-boss.position)
			var line = atan2(gap.x,gap.z)
			# Across, then along, then across again a little further on.
			for k in 1+mini(2,boss.phase): lane(line+(PI*.5 if k%2==0 else 0.0),.62*k,k)
		"squares": cross_out()

func tick(dt):
	if trick=="" and acts.is_empty() and hands.is_empty(): return
	if not is_instance_valid(boss) or boss.hp<=0: return strike_set()
	for i in range(acts.size()-1,-1,-1):
		var act = acts[i]
		act.age += dt
		if act.age>=0 and act.run.call(act,dt):
			act.node.queue_free()
			acts.remove_at(i)
	sweep(dt)

# When the champion falls the scenery goes with them, in a puff of paper.
func strike_set():
	trick = ""
	sweep_away()

func sweep_away():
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

# A mark over the whole floor of the ring, cut out of its real shape.
func print_on(parent,shape,values={}):
	var mat = game.battle.refrain.overlay(parent,center,shape,boss.stage)
	for key in values: mat.set_shader_parameter(key,values[key])
	return mat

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
# Once round the dial. In the last verse they stop, tick, and come back.
const RISE = .95

func wind_up():
	var n = kit.node(self,Vector3.UP*.5)
	piece(n,"Hub",Vector3.ZERO,Vector3.ONE*1.2)
	for s in [0,PI]: piece(n,"Hand",Vector3.ZERO,Vector3(radius-.4,1.4,2.0),Vector3(0,s,0))
	var away = Map.flat(game.player.position-center)
	var late = boss.phase>1
	# They start a quarter turn from the hero, so the first jump is never a guess.
	hands.append({"node":n,"angle":atan2(-away.z,away.x)+PI*.5,"age":0.0,"rate":-1.62 if late else -1.38,"arms":2,"left":PI*2.0 if late else TAU,"back":late,"wait":0.0})
	n.rotation.y = hands[0].angle
	game.sound.cue_at("plate",center,.6,-3)

func sweep(dt):
	for i in range(hands.size()-1,-1,-1):
		var h = hands[i]
		h.age += dt
		h.node.rotation.y = h.angle
		var live = h.age>RISE
		h.node.scale = Vector3(minf(1,h.age/(RISE*.8)),1,1 if live else .3+.2*sin(h.age*30))
		if not live: continue
		if h.wait>0:
			h.wait -= dt
			h.node.rotation.y = h.angle+.05*sin(h.wait*46)
			continue
		var turn = minf(h.left,absf(h.rate)*dt)
		h.angle += turn*signf(h.rate)
		h.left -= turn
		if int(h.age*60)%3==0:
			for s in [0,PI]:
				var tip = center+Vector3.RIGHT.rotated(Vector3.UP,h.angle+s)*(radius-1.2)
				game.flair.add(game.flair.PUFF,tip+Vector3.UP*.3,"c7ecf7",.3,.3,Vector3.UP,1.4,1)
		game.saga.duo.all(brushed.bind(h))
		if h.left>0: continue
		if h.back:
			h.back = false
			h.rate = -h.rate
			h.left = PI
			h.wait = .55
			game.sound.cue_at("block",center,.6,-2)
			continue
		for s in [0,PI]:
			for k in 5: game.flair.puff(center+Vector3.RIGHT.rotated(Vector3.UP,h.angle+s)*(k+.5)*radius*.18,1,.9,"d8f2ff",.5)
		h.node.queue_free()
		hands.remove_at(i)

func brushed(h):
	var hero = Map.flat(game.player.position-center)
	if hero.length()<1.0 or hero.length()>radius or game.spirit.position.y>.42: return
	var part = TAU/h.arms
	var off = fposmod(atan2(-hero.z,hero.x)-h.angle+part*.5,part)-part*.5
	# Thinner towards the middle, where it passes more slowly.
	if absf(sin(off))*hero.length()<minf(.42,hero.length()*.15) and absf(off)<1.2: game.test_zone(true,true,boss)

# --- The Hushkeeper: half the ring is a page about to be turned ------------

var spine = Vector3.RIGHT

func close_book(delay,side):
	if side>0:
		# Always the half the hero is reading.
		var at = Map.flat(game.player.position-center)
		spine = at.normalized() if at.length()>.6 else Vector3.RIGHT.rotated(Vector3.UP,boss.rotation.y)
	var axis = spine*side
	var act = start(delay,turn_page,{"axis":axis,"hit":false})
	act.node.rotation.y = atan2(-axis.z,axis.x)
	act.mark = print_on(act.node,4,{"axis":Vector2(axis.x,axis.z),"cell":radius})
	act.plate = act.node.get_child(act.node.get_child_count()-1)
	var cover = kit.node(act.node,Vector3(0,.2,0))
	box(cover,Vector3(radius*.5,0,0),Vector3(radius,.28,radius*1.62),"6b4553",0)
	box(cover,Vector3(radius*.5,-.2,0),Vector3(radius*.94,.18,radius*1.52),"fff3db",0)
	for k in 8: box(cover,Vector3(radius*.5,-.31,-radius*.6+k*radius*.17),Vector3(radius*.74,.02,.09),"beafca",0)
	act.cover = cover
	cover.rotation.z = 2.3
	game.sound.cue_at("shift",center,.5,-3)

func turn_page(act,_dt):
	const SHUT = 1.6
	act.node.show()
	var u = act.age/SHUT
	act.plate.visible = act.age<SHUT
	act.mark.set_shader_parameter("travel",clampf(u,0,1))
	# The page itself only swings down at the very end, and is thin enough to
	# read the fight through. The floor does the warning.
	act.cover.visible = u>.62 and act.age<SHUT+.22
	act.cover.rotation.z = 1.9*(1-pow(clampf((u-.62)/.38,0,1),1.8))
	for n in act.cover.get_children(): n.set_instance_shader_parameter("veil",.62+.38*smoothstep(SHUT,SHUT+.22,act.age))
	if act.age>=SHUT and not act.hit:
		act.hit = true
		act.spent = true
		thud(center,.55)
		game.flair.puff(center+act.axis*radius*.45,14,8.0,"fff0dc",.8)
		game.battle.pulse(center+act.axis*radius*.4+Vector3.UP*.4,"fff3db",radius*1.4)
		for k in 9: game.burst(center+act.axis*radius*randf_range(.2,.9)+Vector3(randf_range(-3,3),.5,randf_range(-3,3)),"fff3dc",7,4)
		strike(func(v): return v.dot(act.axis)>.15,2.2)
	return act.age>SHUT+.3

# --- Old Rush Hour: the five o'clock goes straight through -----------------

func lane(angle,delay,k):
	# Straight through wherever the hero is standing when the bell goes.
	var act = start(delay,mark_lane,{"angle":angle,"k":k,"set":false})
	act.node.rotation.y = angle

func mark_lane(act,_dt):
	var across = Basis(Vector3.UP,act.angle)*Vector3.RIGHT
	road(act.angle,clampf(Map.flat(game.player.position-center).dot(across),-radius*.72,radius*.72))
	return true

func road(angle,offset):
	var act = start(0,drive,{"angle":angle,"offset":offset,"hurt":[],"gone":false})
	act.node.rotation.y = angle
	var half = sqrt(radius*radius-offset*offset)
	act.half = half
	var way = Basis(Vector3.UP,angle)*Vector3.BACK
	act.mark = print_on(act.node,5,{"axis":Vector2(way.x,way.z),"gap":Vector3(-way.z,0,way.x).dot(Basis(Vector3.UP,angle)*Vector3.RIGHT)*offset,"opening":1.12})
	act.plate = act.node.get_child(act.node.get_child_count()-1)
	game.sound.cue_at("warn",center,.7,-4)
	var car = kit.node(act.node,Vector3(offset,.0,-half-9))
	piece(car,"Trunk",Vector3(0,.35,.3),Vector3(1.25,1.0,1.7))
	piece(car,"Barrel",Vector3(0,1.55,-.1),Vector3.ONE*.8,Vector3(PI/2,0,0))
	for s in [-1,1]:
		for z in [-.75,1.2]: piece(car,"Wheel",Vector3(.86*s,.5,z),Vector3.ONE*1.05)
		box(car,Vector3(.42*s,1.0,1.42),Vector3(.32,.32,.08),"fff8c0")
	act.car = car
	car.hide()

func drive(act,_dt):
	const WARN = 1.15
	const SPAN = .85
	act.mark.set_shader_parameter("travel",clampf(act.age/WARN,0,.999))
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
		game.burst(foe.position+Vector3.UP,"ffdb95",14,4)
	act.plate.visible = u<.75
	act.spent = u>.8
	return u>=1

# --- The Unfiled: nine days, and some of them are being crossed out --------

func cross_out():
	var size = radius*1.9/3.0
	# The clean days are always next door to the one the hero stands in.
	var at = Map.flat(game.player.position-center)
	var x = clampi(roundi(at.x/size)+1,0,2)
	var y = clampi(roundi(at.z/size)+1,0,2)
	var near = range(9).filter(func(c): return absi(c%3-x)+absi(c/3-y)==1)
	near.shuffle()
	var bad = range(9).filter(func(c): return not c in near.slice(0,1 if boss.phase>1 else 2))
	var mask = 0
	for c in bad: mask |= 1<<c
	var act = start(0,erase,{"bad":bad,"size":size,"hit":false})
	act.mark = print_on(act.node,3,{"mask":mask,"cell":size})
	game.sound.cue_at("tinkle",center,.6,-2)

func erase(act,_dt):
	const DUE = 1.7
	act.mark.set_shader_parameter("travel",clampf(act.age/DUE,0,1))
	if act.age>=DUE and not act.hit:
		act.hit = true
		act.spent = true
		thud(center,.8)
		for c in act.bad:
			var at = center+Vector3((c%3-1)*act.size,0,(c/3-1)*act.size)
			if Map.flat(at-center).length()>radius: at = center+Map.flat(at-center).limit_length(radius-1.5)
			game.burst(at+Vector3.UP*.5,"f2ecff",12,5)
			game.battle.pulse(at+Vector3.UP*.3,"fff6ff",act.size)
			game.flair.puff(at,6,4.0,"efe8ff",.7)
		strike(func(v): return day(v,act.size) in act.bad)
	return act.age>DUE+.12

# Which of the nine this spot belongs to, right out to the edge of the ring.
func day(v,size): return clampi(roundi(v.x/size)+1,0,2)+3*clampi(roundi(v.z/size)+1,0,2)
