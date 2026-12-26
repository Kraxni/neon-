extends RefCounted
## What is done in one hour and found in another. There is one for each corner,
## and each goes the way that its element goes through time:
##   Fire   what is over goes on burning     lit in hour 1, still alight in 5
##   Water  what goes down comes round       filled in 2, run over in 6
##   Root   what is to come has to be sown   planted in 3, a tree in 7
##   Wind   what passes can be gone already  turned in 4, felt in 1
## At the end of each of them somebody is standing who does not walk away.
const Map = preload("res://game/chart.gd")
const Likeness = preload("res://game/likeness.gd")
const TINT = ["ff8a4a","62c0dc","9ccf6a","b8a4f0"]
const NAMES = ["The corner of what is over","The corner of what returns","The corner of what is to come","The corner of what is passing"]
const DO = ["Light it","Fill it","Plant the seed","Turn the vane"]
const DONE = ["It catches. It will be a long time going out","It fills, and goes on filling","Nothing happens. It is much too early","It swings round. Something has already left"]
const GRAVE = ["Cold. Nobody ever lit it","Dry. Nobody ever filled it","Bare. Nothing was ever sown here"]
var saga
var game

func setup(owner):
	saga = owner
	game = saga.game

func whole(): return saga.corners==15

func done(el): return el in saga.left

# --- Building ---------------------------------------------------------------

func vessel(w,el,p,full):
	var node = w.kit.node(w,p)
	match el:
		0:
			w.put("Brazier",p,Vector3.ONE*1.05)
			if full:
				w.kit.part(node,"drop",Vector3(0,1.42,0),Vector3(.62,1.15,.62),"ffb45a",13)
				game.effects.halo(node,Vector3.UP*1.4,5.0,"ff9a4a")
		1:
			w.put("Basin",p)
			if full:
				w.kit.part(node,"disc",Vector3(0,.40,0),Vector3(2.16,.02,2.16),"8fd8ea",1)
				game.effects.halo(node,Vector3.UP*.7,4.0,"7fd0ea")
		2:
			w.put("Plot",p)
			if full: w.kit.part(node,"bud",Vector3(0,.30,0),Vector3(.15,.2,.15),"d8e8a0",1)
		3:
			w.put("Vane",p)
			var top = w.kit.node(node,Vector3.UP*2.25)
			w.fix(top,"VaneTop")
			top.rotation.y = 2.4 if full else -.7
			node.set_meta("top",top)
	return node

# The first half: something to be done, for no reason that anybody gives.
func first(w,el,x,y,z):
	var p = w.O+Vector3(x,y,z)
	w.block(p,.9 if el!=1 else 1.7,.5,.9 if el!=1 else 1.7,"")
	w.prop("relic",p,{"el":el,"node":vessel(w,el,p,done(el)),"age":9.0})

# The second half: the same thing, a long time after or a little before, at the
# edge of a gap, and somebody standing on the other side of it.
func later(l,el,c,r,way):
	var w = l.w
	var ready = done(el)
	var brink = c+Vector3(way*(r-1.5),0,1.2)
	var p = w.O+brink
	if el<3:
		w.block(p,1.2,.5,1.2,"")
		vessel(w,el,p,ready)
		if not ready: w.prop("grave",p,{"el":el})
	else:
		w.put("Stand",p)
		if not ready:
			var node = w.kit.node(w,p+Vector3.UP*.92)
			w.fix(node,"Bird",Vector3.ZERO,1.1)
			game.effects.halo(node,Vector3.ZERO,2.0,"d8ccff")
			w.prop("bird",p,{"node":node})
	var far = c+Vector3(way*(r+14.0),1.2,0)
	var build = func():
		match el:
			0,1: for k in 2: w.slab(c.x+way*(r+2.9+4.4*k),c.y+.4*(k+1),c.z,3.0,3.0)
			2:
				w.slab(c.x+way*(r+2.9),c.y+.7,c.z,2.8,2.8)
				w.slab(c.x+way*(r+7.3),c.y+1.0,c.z,2.8,2.8)
			3:
				w.updraft(c.x+way*(r+2.4),c.y-1,c.z,1.7,7.0)
				w.slab(c.x+way*(r+7.0),c.y+2.4,c.z,3.0,3.0)
		w.island(far.x,far.y,far.z,2.9)
	if ready: l.side(build)
	else:
		# In sight, and out of reach.
		w.optional = true
		w.island(far.x,far.y,far.z,2.9)
	w.optional = true
	if ready: trim(w,el,c,r,way)
	if (saga.corners>>el)&1==0:
		var one = Likeness.new()
		w.add_child(one)
		one.setup(game,TINT[el],el)
		one.position = w.O+far
		one.rotation.y = -PI*.5*way
		one.want = .10
		one.gone = .10
		w.prop("corner",one.position,{"el":el,"node":one,"wait":0.0})
	w.optional = false

# What the years have made of it.
func trim(w,el,c,r,way):
	for k in 2:
		var p = w.O+c+Vector3(way*(r+2.9+4.4*k),.4*(k+1),0)
		match el:
			0:
				for s in [-1,1]:
					w.put("Brazier",p+Vector3(0,0,1.15*s),Vector3.ONE*.42)
					w.kit.part(w,"drop",p+Vector3(0,.58,1.15*s),Vector3(.24,.5,.24),"ffb45a",13)
			1:
				w.kit.part(w,"disc",p+Vector3(0,.03,0),Vector3(3.3,.03,3.3),"c4eef8",1)
				for s in [-1,1]: w.kit.part(w,"needle",p+Vector3(1.3*s,-.6,1.2),Vector3(.3,1.7,.3),"d8f4fc",1,Vector3(PI,0,0))
	if el==2:
		# It has had four hours to grow in.
		var root = w.O+c+Vector3(way*(r+5.1),-9.0,-.4)
		var bark = "6a5644"
		w.kit.beam("stone",root,root+Vector3(way*.4,11.0,0),2.0,bark)
		w.kit.beam("stone",root+Vector3(way*.4,10.0,0),root+Vector3(-way*.8,17.0,-1.6),1.2,bark)
		w.kit.beam("stone",root+Vector3(way*.4,10.0,0),root+Vector3(way*3.0,15.6,-2.2),.9,bark)
		w.kit.beam("stone",root+Vector3(way*.3,8.6,0),root+Vector3(-way*2.0,10.0,.4),.8,bark)
		w.kit.beam("stone",root+Vector3(way*.3,8.8,0),root+Vector3(way*2.4,10.4,.4),.8,bark)
		for q in [[-1.0,17.6,-1.8,3.4],[1.2,18.6,-2.4,3.0],[3.4,16.6,-2.6,3.1],[-2.8,16.0,-2.6,2.4],[5.0,15.0,-3.4,2.2]]:
			w.kit.add("orb",root+Vector3(way*q[0],q[1],q[2]),Vector3(q[3],q[3]*.62,q[3]),"8fa05a",6)

# --- Every tick --------------------------------------------------------------

func label(item):
	match item.kind:
		"relic": return DO[item.el] if not done(item.el) else ""
		"grave": return "Look closer"
		"bird": return "Unfold it"
	return ""

func use(item):
	match item.kind:
		"relic": plant(item)
		"grave": saga.note(GRAVE[item.el],4.0)
		"bird": saga.open_page("",["Thank you for turning the vane."],"B")

func plant(item):
	if done(item.el): return
	if game.element!=item.el:
		saga.note("It needs "+Map.ELEMENTS[item.el])
		game.sound.cue("warn",1.4,-14)
		return
	saga.left.append(item.el)
	item.node.queue_free()
	item.node = vessel(saga.world,item.el,item.p,true)
	item.age = 0.0
	game.burst(item.p+Vector3.UP,TINT[item.el],22,2.6)
	game.sound.cue(["fire","water","nature","wind"][item.el],.8,-6)
	game.camera.shake = maxf(game.camera.shake,.05)
	saga.note(DONE[item.el],5.0)
	saga.save()

func tick(dt):
	if saga.world==null: return
	for item in saga.world.props:
		if not item.on: continue
		match item.kind:
			"self": stand(item,dt)
			"corner": wait_for(item,dt)
			"kin":
				item.node.want = .06 if saga.company.now()==item.who else .44
				item.node.tick(dt)
			"gathered": item.node.tick(dt)

# Somebody further along the same line. They are there until you are.
func stand(item,dt):
	var hero = game.player.position+Vector3.UP*game.spirit.position.y
	var gap = item.p-hero
	var far = gap.length()
	if far>46 and item.node.gone>.98: return
	if item.far:
		item.node.want = .22
		item.node.tick(dt)
		mirror(item.node)
		return
	if far<4.7 and not item.met and game.mode=="play":
		item.met = true
		item.node.pace = .75
		game.sound.cue_at("tinkle",item.p,.62,-12)
		saga.flags["self:"+item.id] = true
	item.node.want = 1.0 if item.met or far>30 else .14
	if not item.met and far<16: item.node.rotation.y = lerp_angle(item.node.rotation.y,atan2(-gap.x,-gap.z),1-exp(-dt*1.6))
	item.node.tick(dt)
	if item.met and item.node.gone>.99:
		item.on = false
		item.node.queue_free()

# The one across the gap does what you do, at the same moment, facing you.
func mirror(one):
	var s = game.spirit
	for i in s.controls.size(): one.s.controls[i].transform = s.controls[i].transform
	one.s.sync_rig()
	one.s.position.y = s.position.y
	one.rotation.y = 0
	one.s.rotation.y = PI-s.rotation.y

func wait_for(item,dt):
	var hero = game.player.position+Vector3.UP*game.spirit.position.y
	var gap = Map.flat(hero-item.p)
	item.node.tick(dt)
	if gap.length()<9: item.node.rotation.y = lerp_angle(item.node.rotation.y,atan2(gap.x,gap.z),1-exp(-dt*3))
	if gap.length()<2.9 and absf(hero.y-item.p.y)<1.4 or item.wait>0:
		if item.wait==0: item.node.hold("rest")
		item.wait += dt
		item.node.bowing = 1.0
		if item.wait>1.9 and (saga.corners>>item.el)&1==0: corner(item)
		if item.wait>2.6: item.node.want = 1.0
		if item.wait>4.6:
			item.on = false
			item.node.queue_free()

func corner(item):
	saga.corners |= 1<<item.el
	saga.pay(60,item.p+Vector3.UP)
	for i in 4: game.battle.pulse(item.p+Vector3.UP*(.3+.5*i),TINT[item.el],7.0+2*i)
	game.burst(item.p+Vector3.UP,TINT[item.el],44,4.4)
	game.sound.flourish("gift",maxi(0,saga.level))
	game.health = saga.max_hearts()
	game.shout(NAMES[item.el]+"    •    "+("Four of them, and you" if whole() else "%d of 4"%preload("res://game/simplex.gd").bits(saga.corners)),5.0)
	saga.save()
