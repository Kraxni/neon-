extends RefCounted
## Between the minutes. Every hour has a crack in it, and behind the crack a
## short course that takes the hour's own idea and asks it three times, harder
## each time. Something that fell out of the day is waiting at the far end. All
## of it is yours. You have not lost most of it yet.
const FAR = 92.0
const LIFT = 16.0
# The light of each hour, as it looks from outside.
const BEYOND = ["e08a55","58b8b4","b8b45c","6f8ee0","8f78d8","dcd8e4","e0694a"]
# What fell out, and what carrying it does.
const KEEPS = [
	{"name":"A glove for the left hand","perk":"Parries are easier to time."},
	{"name":"A gear with one tooth too many","perk":"Weapon arts return sooner."},
	{"name":"A ribbon that kept a place","perk":"The first fall in every hour is forgiven."},
	{"name":"A map of these stairs","perk":"Every foe drops one more second."},
	{"name":"A button, still warm","perk":"A held minute lasts longer."},
	{"name":"A piece of red chalk","perk":"Strokes on the dot hit harder."},
	{"name":"The end of a candle","perk":"One more flame."}]
var l
var w

func open(levels,index,px,py,pz):
	l = levels
	w = l.w
	var saga = w.saga
	var back = [l.x,l.y,l.z]
	var main = w.route
	var optional = w.optional
	w.route = []
	w.optional = false
	w.look = w.look.duplicate()
	l.x = FAR
	l.y = py+LIFT
	l.z = pz+6
	var c = l.isle(0,0,4.6)
	var inside = w.O+c+Vector3(0,0,1.6)
	var outside = w.O+Vector3(px,py,pz)
	w.optional = true
	crack("in",outside,inside,index)
	crack("out",w.O+c+Vector3(-2.8,0,2.2),outside+Vector3(0,0,1.6),index)
	w.optional = false
	match index:
		0: morning(c)
		1: noon()
		2: afternoon(c)
		3: storm()
		4: midnight()
		5: thirteenth()
		6: tower()
	c = l.isle(1.4,.2,4.8)
	w.optional = true
	keep(index,w.O+c+Vector3(0,0,-1.0))
	crack("out",w.O+c+Vector3(2.7,0,-1.9),outside+Vector3(0,0,1.6),index)
	w.secret = w.route
	w.route = main
	w.optional = optional
	l.x = back[0]
	l.y = back[1]
	l.z = back[2]
	return saga

func crack(way,p,to,index):
	var node = w.kit.node(w,p+Vector3.UP*1.35)
	var tear = MeshInstance3D.new()
	tear.mesh = QuadMesh.new()
	tear.mesh.size = Vector2(2.3,4.1)
	var skin = ShaderMaterial.new()
	skin.shader = preload("res://art/rift.gdshader")
	skin.set_shader_parameter("seed",index*1.7+(.6 if way=="out" else 0.0))
	# Through it you see the hour that comes next, or the one you left.
	skin.set_shader_parameter("far",Color(BEYOND[index if way=="out" else (index+1)%BEYOND.size()]))
	tear.material_override = skin
	tear.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(tear)
	tear.position.y = .45
	w.game.effects.halo(node,Vector3.ZERO,3.0,"b9b4cc")
	w.prop("gap",p,{"node":node,"way":way,"to":to,"index":index})

func keep(index,p):
	w.put("Stand",p,Vector3(1.35,1.0,1.35))
	if w.saga.kept(index) or w.saga.outing: return
	var node = w.kit.node(w,p+Vector3.UP*1.7)
	node.scale = Vector3.ONE*1.7
	model(w.kit,node,index)
	w.game.effects.halo(node,Vector3.ZERO,3.4,"cbb07c")
	w.prop("keep",p,{"node":node,"index":index})

static func model(kit,n,index):
	match index:
		0:
			kit.part(n,"bud",Vector3.ZERO,Vector3(.5,.5,.26),"4a2f2a")
			for i in 4: kit.part(n,"bud",Vector3(-.17+.115*i,.34-.03*absf(i-1.5),0),Vector3(.13,.34,.15),"563831")
			kit.part(n,"bud",Vector3(.29,.08,0),Vector3(.15,.3,.15),"563831",0,Vector3(0,0,-.8))
			kit.part(n,"disc",Vector3(0,-.27,0),Vector3(.5,.16,.3),"8f7040")
		1:
			kit.part(n,"disc",Vector3.ZERO,Vector3(.6,.15,.6),"8f7040",0,Vector3(PI/2,0,0))
			kit.part(n,"disc",Vector3(0,0,.03),Vector3(.24,.16,.24),"26222a",0,Vector3(PI/2,0,0))
			for i in 8: kit.part(n,"box",Vector3(cos(TAU*i/8)*.35,sin(TAU*i/8)*.35,0),Vector3(.15,.15,.14),"8f7040",0,Vector3(0,0,TAU*i/8))
		2:
			kit.part(n,"box",Vector3.ZERO,Vector3(.28,.9,.04),"6e2a30")
			kit.part(n,"box",Vector3(0,.12,.03),Vector3(.16,.3,.02),"cbb07c",1)
			for i in 3: kit.part(n,"drop",Vector3(-.09+.09*i,-.58,0),Vector3(.07,.3,.05),"cbb07c",0,Vector3(PI,0,0))
		3:
			kit.part(n,"box",Vector3.ZERO,Vector3(.8,.58,.04),"b9a67e",0,Vector3(0,0,.08))
			for i in 5: kit.part(n,"box",Vector3(-.26+.12*i,-.1+.1*sin(i*1.9),.035),Vector3(.07,.035,.02),"4a2f2a",1,Vector3(0,0,.6*cos(i)))
			kit.part(n,"needle",Vector3(.29,.14,.05),Vector3(.12,.2,.05),"4a2f2a",1)
		4:
			kit.part(n,"disc",Vector3.ZERO,Vector3(.6,.12,.6),"33303f",0,Vector3(PI/2,0,0))
			kit.part(n,"disc",Vector3(0,0,.02),Vector3(.46,.12,.46),"d98a55",1,Vector3(PI/2,0,0))
			for s in [-1,1]:
				for t in [-1,1]: kit.part(n,"bud",Vector3(.08*s,.08*t,.08),Vector3.ONE*.075,"141218")
		5:
			# A stub, broken off, and rubbed flat along one side of the end.
			kit.part(n,"disc",Vector3(.05,-.09,0),Vector3(.23,.52,.23),"9c4a40",0,Vector3(0,0,.5))
			kit.part(n,"disc",Vector3(-.10,.18,0),Vector3(.215,.14,.20),"a8574b",0,Vector3(.16,0,.72))
			kit.part(n,"box",Vector3(.17,-.31,.02),Vector3(.13,.09,.14),"8a3d35",0,Vector3(.4,.5,.9))
			for i in 4: kit.part(n,"box",Vector3([-.26,.30,-.02,.36][i],[-.30,.04,-.44,-.24][i],.06),Vector3.ONE*[.07,.05,.06,.04][i],"a8574b",0,Vector3(i,i*.7,i*1.9))
		6:
			kit.part(n,"disc",Vector3.DOWN*.1,Vector3(.17,.7,.17),"cfc4ae")
			for i in 3: kit.part(n,"disc",Vector3(0,-.34+.22*i,0),Vector3(.185,.06,.185),"b8a588",0,Vector3(.35,0,0))
			kit.part(n,"drop",Vector3(0,.42,0),Vector3(.18,.34,.18),"f0a050",13)

func den(index,rank,wave):
	var c = l.ring(1.4,.2,8.2,"gap%d"%index,[wave],rank)
	return c

# Caps that throw you: one, then two in the air, then one you must earn.
func morning(c):
	w.shroom(c.x,c.y,c.z-2.6,12.8)
	c = l.isle(1.6,2.8,3.4,1.0)
	w.shroom(c.x,c.y,c.z-1.6,13.2)
	c = l.isle(1.6,3.0,3.4,-2.0)
	w.coins(c.x,c.y+.5,c.z-1.6,c.x,c.y+2.8,c.z-4.6,4,.8)
	w.shroom(c.x,c.y,c.z-1.6,13.2)
	c = l.isle(1.6,3.0,3.6,1.0)
	den(0,0,[[-3,-4,0,2,"late"],[3,-4,7,2],[0,-5,7,2],[-3,1,7,2]])
	for i in 3: l.step(1.2,.3,2.6,2.6,[1.2,-1.6,.6][i],{"crumble":true})
	c = l.isle(1.4,.2,3.6)
	w.shroom(c.x,c.y,c.z-1.7,13.2)
	l.isle(1.6,3.0,3.4)

# Steam: beside you, under you, and on something that moves.
func noon():
	for i in 3:
		l.step(1.5,.3,3.2,3.2)
		w.jet(l.x,l.y,l.z+1.6,1.0,3.4,[0.0,.4,.8][i])
	var c = l.isle(1.4,.2,5.4)
	w.spinner(c.x,c.y,c.z,4.2,1.7,2)
	w.coins(c.x-3,c.y,c.z,c.x+3,c.y,c.z,5)
	den(1,1,[[-3,-4,6,0],[3,-4,6,0],[0,-5,12,1],[0,-2,7,0]])
	l.step(1.6,.3,3.2,3.2,0,{"travel":Vector3(3.0,0,0),"period":4.4})
	l.step(1.6,.4,3.2,3.2)
	w.jet(l.x,l.y,l.z+1.6,1.0,2.8,.3)
	l.step(1.6,.4,3.2,3.2,0,{"travel":Vector3(-3.0,0,0),"period":3.8})
	l.step(1.6,.3,3.2,3.2)
	w.jet(l.x,l.y,l.z+1.6,1.0,2.6,.7)

# Floors that are only sometimes there.
func afternoon(c):
	for i in 3: l.step(1.4,.3,3.0,3.0,[-1.0,2.0,-1.0][i],{"beat":4.4,"phase":[0.0,.78,.56][i]})
	c = l.isle(1.4,.3,3.8)
	w.shroom(c.x,c.y,c.z-1.7,13.0)
	c = l.isle(1.6,2.9,3.6)
	den(2,2,[[0,-5,11,0],[-3,-3,4,3],[3,-3,1,3],[0,-2,7,3]])
	for i in 5: l.step(1.3,.25,2.9,2.9,[1.6,-1.8,1.6,-1.6,.2][i],{"beat":4.4,"phase":[0.0,.78,.56,.34,.12][i]})
	w.coins(l.x,l.y-1,l.z+16,l.x,l.y,l.z+1,6,.5)

# Weather going up.
func storm():
	l.step(4.0,1.2,3.2,3.2)
	var c = l.isle(3.6,.8,4.4)
	w.updraft(c.x,c.y,l.z-2.4,1.9,8.0)
	c = l.isle(4.8,6.2,5.0)
	den(3,3,[[-4,-3,5,2],[4,-3,5,2],[0,-5,9,2,"late"],[0,-2,7,2]])
	c = l.isle(1.4,.2,4.0)
	w.updraft(c.x,c.y,l.z-2.4,1.9,8.0)
	c = l.isle(4.8,6.2,4.4)
	for i in 3: l.step([2.6,3.0,3.0][i],.5,2.8,2.8,[1.6,-2.6,1.0][i],{"crumble":true})

# Slabs that keep an irregular beat.
func midnight():
	for i in 4: l.step([1.6,2.4,2.4,2.4][i],.6,2.9,2.9,[-1.4,2.4,-2.4,1.4][i],{"beat":4.4,"phase":[0.0,.78,.56,.34][i]})
	var c = l.isle(2.0,.4,5.2)
	w.spinner(c.x,c.y,c.z,4.0,2.0,2)
	den(4,3,[[0,-5,8,0,"late"],[-4,-3,12,1],[4,-3,9,2],[0,-2,7,3]])
	c = l.isle(1.4,.2,4.0)
	w.orbiter(c.x,c.y+.4,l.z-6.4,3.2,3.4,5.4,0.0)
	w.orbiter(c.x,c.y+.4,l.z-6.4,3.2,3.4,5.4,.5)
	l.z -= 12.4
	l.y += .5

# The floor is still being drawn.
func thirteenth():
	for i in 4: l.step(1.5,.35,2.9,2.9,[1.6,-2.0,2.0,-1.2][i],{"drawn":true,"travel":Vector3([0,1.4,0,-1.4][i],0,0),"period":3.8})
	den(5,3,[[0,-6,10,3,"late"],[-4,-3,11,1],[4,-3,5,2],[0,-2,7,0]])
	for i in 5: l.step(1.5,.4,2.8,2.8,[-1.8,2.2,-2.0,1.8,-.4][i],{"drawn":true,"crumble":i%2==1})
	w.coins(l.x,l.y-1.6,l.z+17,l.x,l.y,l.z+1,7,.5)

# Everything at once.
func tower():
	l.step(1.6,.5,3.2,3.2,0,{"travel":Vector3(3.0,0,0),"period":3.4})
	l.step(1.6,.6,3.2,3.2)
	w.jet(l.x,l.y,l.z+1.6,1.0,2.8,.3)
	for i in 3: l.step([1.6,2.4,2.4][i],.6,2.9,2.9,[-1.4,2.4,-1.0][i],{"beat":4.4,"phase":[0.0,.78,.56][i]})
	den(6,3,[[-4,-4,9,0,"late"],[4,-4,8,1],[0,-6,11,3],[0,-3,12,2]])
	for i in 4: l.step(1.6,.5,2.9,2.9,[1.8,-2.4,2.2,-1.2][i],{"crumble":true})
	var c = l.isle(1.5,.3,4.6)
	w.spinner(c.x,c.y,c.z,3.8,2.2,2)
