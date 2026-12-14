extends Node3D

const Map = preload("res://game/chart.gd")
const SkyPaint = preload("res://art/sky.gdshader")
const ROCK = "484066"
const BRASS = "dc994d"
const GOLD = "ffe59a"
const JADE = "225667"
const TRUNK = "653451"
const BLOOM = [
	["b12e59","ef525e","ff9667"],
	["126d90","17bba4","8be882"],
	["993280","f161a4","ffb1b4"],
	["4c4596","8773d9","f2b9ff"],
	["842647","d95752","ffad55"]
]
var kit
var rng = RandomNumberGenerator.new()
var barriers := []
var runes := []
var sails := []
var lights := []
var blocks := []
var time := 0.0
var bell
var environment = Environment.new()
var sun = DirectionalLight3D.new()
var wonders = preload("res://game/wonders.gd").new()

func build(atelier):
	kit = atelier
	rng.seed = 103268
	var env = environment
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ShaderMaterial.new()
	env.sky.sky_material.shader = SkyPaint
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bac3ff")
	env.ambient_light_energy = 0.62
	var world = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	add_child(sun)
	sun.rotation_degrees = Vector3(-46,-38,0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 50
	sun.shadow_bias = 0.1
	sun.shadow_normal_bias = 1.35
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	skylands()
	for i in 5:
		var c = Map.CENTERS[i]
		terrain(c,Map.RADII[i],i)
		if i < 4:
			bridge(i)
			gate(i)
			for j in Map.HOSTS[i].size():
				chime(c+Map.HOSTS[i][j],i,j)
		else:
			belfry(c)
		kit.flush(self)
	add_child(wonders)
	wonders.build(self)
	particles()

func rnd(lo,hi):
	return rng.randf_range(lo,hi)

func unit(angle):
	return Vector3(cos(angle),0,sin(angle))

func disk(p,diameter,thickness,tint,mode=0):
	kit.add("disc",p,Vector3(diameter,thickness,diameter),tint,mode)

func skylands():
	for j in 50:
		var c = Vector3(rnd(21,48)*(-1 if j%2 else 1),rnd(-10,12),rnd(-194,34))
		if j%6==0: c.x *= .76
		for i in range(1,4):
			if Map.flat(c-Map.observatory(i)).length()<14: c.x += Map.side(i).x*16
		if c.x>12 and absf(c.z-Map.HAVEN.z)<14:
			c.x += 18
			c.y -= 18
		if j>=44: c = Vector3(rnd(-20,20),rnd(4,14),-180-(j-44)*2)
		var r = rnd(1.1,6.0)
		kit.add("stone",c-Vector3.UP*0.34*r,Vector3(2,0.8,2)*r,"635475",0,Vector3(PI,0,0))
		kit.add("peak",c-Vector3.UP*r,Vector3(1.53,1.62,1.53)*r,ROCK,0,Vector3(PI,0,0))
		kit.add("bud",c,Vector3(2,0.35,2)*r,"5cb28c")
		if j%3 == 0:
			for k in 4:
				kit.add("stone",c+unit(k*1.6)*r*.46,Vector3(.27,rnd(1.1,3.2),.27)*r,"95839d")
			waterfall(c+Vector3(0,0,r*.88),0.32*r,0)
		else:
			kit.add("bell",c+Vector3.UP*r*.3,Vector3(.2,.8,.2)*r,TRUNK)
			for k in 5:
				kit.add("bud",c+unit(k*1.26)*r*.34+Vector3.UP*r*rnd(.6,.9),Vector3(1,.6,1)*r,BLOOM[j%5][k%3])
	for j in 120:
		var p = Vector3(rnd(-45,45),-rnd(12,16),rnd(-185,22))
		for k in 4:
			var size = rnd(7,14)
			kit.add("bud",p+unit(k*1.9)*5,Vector3(size,rnd(3,8),size),"ffefe2",1)
	kit.flush(self,true)

func waterfall(p,w,angle):
	for k in 7:
		var q = p+Vector3((k-3)*w*.15,0,rnd(-.1,.1)).rotated(Vector3.UP,angle)
		kit.add("box",q-Vector3.UP*12,Vector3(w*.195,24,.44),["50bada","aaf7ff","7edbef"][k%3],4,Vector3(0,angle,0))
		kit.add("bud",q,Vector3(.58,.39,.6),"e1fffc",1)

func tree(p,h,palette):
	var axis = unit(rnd(0,TAU))
	var base = p+Vector3.DOWN*.14
	var a = base + (Vector3.UP*.33+axis*.09)*h
	var b = base + (Vector3.UP*.58-axis*.04)*h
	kit.beam("bell",base,a,h*.24,TRUNK,6)
	kit.beam("bell",a,b,h*.15,TRUNK,6)
	for i in 6:
		var d = unit(i*TAU/6)
		kit.beam("peak",p+Vector3.UP*h*.14,p+d*h*.26,h*.14,"794354",6)
		var out = d*rnd(.21,.39)*h
		var pos = b if i%2 else a
		var joint = pos+out*.77+Vector3.UP*h*.09
		var crown = pos+out+Vector3.UP*h*rnd(.21,.36)
		kit.beam("bell",pos,joint,h*.105,TRUNK,6)
		kit.beam("bell",joint,crown,h*.072,TRUNK,6)
		for k in 3:
			var q = crown+unit(k*TAU/3)*.102*h+Vector3.UP*h*k*.046
			var s = rnd(.32,.57)*h
			kit.add("bud",q,Vector3(s,s*rnd(.56,.82),s),palette[k],6)
		for j in 6:
			var clump = crown + unit(j*2.4)*.21*h + Vector3.UP*(j%3)*.07*h
			kit.add("pebble",clump,Vector3(.19,.11,.18)*h,palette[j%3],6)
		if i%2 == 1:
			var end = joint-Vector3.UP*rnd(.7,1.5)
			kit.beam("disc",joint,end,.025,BRASS,6)
			kit.add("bell",end,Vector3(.21,.25,.21),GOLD,6)
			kit.add("bud",end-Vector3.UP*.15,Vector3.ONE*.1,"fff8a5",1)
	kit.add("bud",b+Vector3.UP*h*.37,Vector3(.66,.38,.54)*h,palette[2],6)

func terrain(c,r,i):
	kit.add("peak",c-Vector3.UP*9,Vector3(2*r,16,2*r),ROCK,0,Vector3(PI,0,0))
	disk(c-Vector3.UP*.56,r*2,1.12,["79bb57","5cb8a1","93be52","68b897","706891"][i],2)
	disk(c-Vector3.UP*.66,r*2+.06,.15,"b4d369")
	for j in 44:
		var d = unit(j*TAU/44)
		var p = c+d*(r-.83)
		var h = rnd(3,8)
		kit.add("stone",p-Vector3.UP*(h*.5+.35),Vector3(2.7,h,2.9),["534768","665478","544b72"][j%3],0,Vector3(PI,j,0))
		if absf(d.x)<.52: continue
		if i in [1,2,3] and d.dot(Map.side(i))>0 and p.z-c.z>-.36 and p.z-c.z<5.9: continue
		if i==1 and absf(d.z)<.45: continue
		if i==3 and d.z<-.12: continue
		if i==0 and d.x>.82 and p.z>2.2 and p.z<5.2: continue
		if j%4 == 1:
			var height = rnd(4,7.7)
			tree(p,height,BLOOM[i] if j%3 else BLOOM[1])
			blocks.append([p,.8,height])
		elif j%4 == 3:
			var height = rnd(1.6,4.6)
			kit.add("stone",p,Vector3(2.1,height,1.85),"686584",6)
			kit.add("bud",p+Vector3.UP*.85,Vector3(2.3,.75,2.1),"478b71",6)
			blocks.append([p,.9,maxf(1.25,height*.5)])
		else:
			kit.add("bud",p,Vector3(2,1.4,2),"268574",6)
	for side in [-1,1]:
		waterfall(c+Vector3(side*(r+.1),.03,-1),3,PI/2)
		var top = c+Vector3(side*(r+4.2),6.03,-3.7)
		kit.add("stone",top-Vector3.UP*5,Vector3(3.8,10.5,4.1),"777195")
		disk(top,4.5,.56,JADE)
		kit.add("hoop",top+Vector3.UP*.3,Vector3(4,2,4),BRASS)
		waterfall(top+Vector3(-side*1.52,.4,1.15),2.2,-side*.84)
		pylon(top+Vector3.UP*.35,3.6,side)
	var trail = Map.forward(i) if i < 4 else Vector3.FORWARD
	for j in range(-int(r),int(r)):
		var dir = trail if j >= 0 else (Map.forward(i-1) if i else Vector3.FORWARD)
		var mid = c+dir*j+Vector3.RIGHT*sin(j*.48)*.46
		if mid.distance_to(c)>r-.8: continue
		for k in [-1,0,1]:
			var p = mid+Vector3(k*1.1,0,rnd(-.22,.22))
			kit.add("stone",p,Vector3(rnd(1.1,1.75),rnd(.03,.09),rnd(1.1,1.8)),["e5b78f","cf9f78","d8a482","edc395"][rng.randi()%4],2,Vector3(0,rnd(-.5,.5),0))
	for j in 500:
		var p = c+unit(rnd(0,TAU))*sqrt(rng.randf())*(r-.3)
		if absf(p.x-c.x)<1.65: continue
		if i==1 and Vector2(absf(p.x-c.x)-6.25,p.z-c.z+1).length()<3.32: continue
		if j%5 == 0:
			kit.add("stone",p,Vector3(1.8,.027,1.27),["509659","309487","83a545","579981","706b92"][i],2)
		var clr = ["488e67","98cf46","9bc847","36ad8f","69cdcb"][rng.randi()%5]
		for k in 3:
			var s = rnd(.19,.54)
			var d = unit(k*TAU/3+p.x)*s
			kit.beam("needle",p,d*.42+p+Vector3.UP*s,.128,clr,3)
		if j%4 == 0:
			var hue = ["fff0ac","ffa555","ff797d","fef6df","b1caff"][j%5]
			for k in 3:
				var q = p+unit(k*2.09)*.17+Vector3.UP*rnd(.14,.34)
				kit.add("pebble",q,Vector3(.185,.11,.19),hue)
				kit.add("pebble",q+Vector3.UP*.047,Vector3.ONE*.07,GOLD,1)
	for side in [-1,1]:
		if i<3: pylon(c+Vector3(side*7.5,0,-6.3),rnd(2.5,4.7),side)
		var p = c+Vector3(side*7.3,0,4.8)
		disk(p,2.1,.18,JADE)
		disk(p+Vector3.UP*.105,1.92,.12,BRASS)
		disk(p+Vector3.UP*.19,1.61,.11,"347e82")
		kit.add("hoop",p+Vector3.UP*.24,Vector3(1.41,.48,1.41),GOLD,1)
	kit.flush(self)

func pylon(p,h,side):
	blocks.append([p,.64,h+1.38])
	kit.add("stone",p+Vector3.UP*h*.5,Vector3(1.35,h,1.25),"3f516b",6)
	for step in [0.05,.17,.9,1.0]:
		var s = (1.54-step*.43)
		kit.add("stone",p+Vector3.UP*h*step,Vector3(s,.21,s),BRASS if step!=1.0 else GOLD,6)
	kit.add("drop",p+Vector3.UP*(h+.55),Vector3(.87,1.25,.87),"295272",6)
	kit.add("bud",p+Vector3.UP*(h+1.24),Vector3.ONE*.28,"ffcf68",1)
	var q = p+Vector3.UP*h*.81
	kit.beam("disc",q,q+Vector3.RIGHT*side*1.7,.083,BRASS,6)
	for j in 2:
		var start = q+Vector3.RIGHT*side*(.91+j*.47)
		var bottom = start-Vector3.UP*(1.37+j*.42)
		kit.beam("box",start,bottom,.39,"db454f",3,.06)
		kit.beam("box",bottom,bottom-Vector3.UP*.13,.39,GOLD,3,.06)

func bridge(i):
	var pts = Map.path(i)
	var direction = (pts[1]-pts[0]).normalized()
	var right = Map.forward(i).cross(Vector3.UP)
	var base = pts[0]-Map.forward(i)*.34
	var length = pts[0].distance_to(pts[1])+.68
	var rot = Basis(right,direction,right.cross(direction))
	var steps = ceili(length/.59)
	for j in steps:
		var p = base+direction*(j+.5)*length/steps
		kit.add("box",p-Vector3.UP*.13,Vector3(4.87,length/steps-.018,.31),["9e5550","cd805c","bc755a"][j%3],0,rot)
		for side in [-1,1]:
			var q = p+right*side*2.34
			if j%4 == 0:
				kit.add("bell",q,Vector3(.36,1.9,.36),JADE,6)
				kit.add("bud",q+Vector3.UP*.99,Vector3(.28,.35,.28),GOLD,1)
			disk(q-right*side*.45+Vector3.UP*.034,.09,.04,BRASS)
	for side in [-1,1]:
		var q = base+right*side*2.34
		kit.beam("box",q+Vector3.UP*.7,q+direction*length+Vector3.UP*.7,.14,BRASS,6)
		kit.beam("box",q-Vector3.UP*.48,q+direction*length-Vector3.UP*.48,.46,JADE)

func gate(i):
	var c = Map.exit_point(i)
	var d = Map.forward(i)
	var right = d.cross(Vector3.UP)
	for side in [-1,1]:
		pylon(c+right*side*3.08,3.8,side)
		var start = c+right*side*2.85+Vector3.UP*3.4
		for j in 9:
			var t = (j+1)*PI/18
			var end = c+right*side*2.85*cos(t)+Vector3.UP*(3.4+2.3*sin(t))
			kit.beam("box",start,end,.58,"346375",6)
			kit.beam("box",start-d*.31,end-d*.31,.17,BRASS,6)
			start = end
	for j in 7:
		var q = c+right*(j-3)*.52+Vector3.UP*(5.63-abs(j-3)*.12)
		kit.add("drop",q,Vector3(.39,2.3-abs(j-3)*.48,.39),GOLD,6)
	var seal = kit.node(self,c)
	seal.rotation.y = atan2(-d.x,-d.z)
	for j in 11:
		var h = 4.35-abs(j-5)*.23
		kit.part(seal,"drop",Vector3((j-5)*.46,h*.5,0),Vector3(.52,h,.52),"483459",6)
	for y in [.4,1.83,2.1]:
		kit.part(seal,"box",Vector3(0,y,0),Vector3(5.3,.12,.62),"f68258",6)
	kit.part(seal,"hoop",Vector3(0,1.92,.36),Vector3(1.67,1.2,1.67),BRASS,6,Vector3(PI/2,0,0))
	kit.part(seal,"box",Vector3(0,1.92,.47),Vector3(.64,.64,.26),"ffdf88",1,Vector3(0,0,PI/4))
	kit.pack(seal)
	barriers.append(seal)

func chime(p,i,j):
	blocks.append([p,.48,[1.42,2.15,2.0,2.76][i]])
	disk(p,2.44,.13,ROCK)
	disk(p+Vector3.UP*.12,2.14,.13,BRASS)
	disk(p+Vector3.UP*.22,1.96,.14,"326c71")
	var ring = kit.part(self,"line",p+Vector3.UP*.31,Vector3(1.8,1.8,1.8),"fefccc",1)
	var n = kit.node(self,p)
	var obj = kit.node(n,Vector3.UP*1.16)
	if i==0:
		kit.part(n,"bell",Vector3.UP*.57,Vector3(.87,.72,.87),"763f54")
		kit.part(n,"bell",Vector3.UP*.86,Vector3(1.25,.37,1.25),BRASS,0,Vector3(PI,0,0))
		kit.part(obj,"drop",Vector3.ZERO,Vector3(.57,.84,.57),"fc9450",1)
	elif i==1:
		kit.part(obj,"bell",Vector3.ZERO,Vector3(1.24,1.11,1.24),BRASS)
		kit.part(obj,"disc",Vector3.DOWN*.54,Vector3(1.41,.12,1.41),GOLD)
		kit.part(obj,"orb",Vector3.UP*.51,Vector3(.75,.67,.75),BRASS)
		kit.part(obj,"hoop",Vector3.UP*.91,Vector3.ONE*.4,GOLD,0,Vector3(PI/2,0,0))
	elif i==2:
		for k in 7:
			var pos = unit(k*TAU/7)
			kit.part(obj,"bud",pos*.4-Vector3.UP*.24,Vector3(.37,1.49,.52),"528c91",0,Vector3(0,-k*TAU/7,-.81))
		kit.part(obj,"orb",Vector3.ZERO,Vector3.ONE*.86,"efa87c")
	else:
		kit.part(n,"bell",Vector3.UP*.87,Vector3(.51,1.35,.51),JADE)
		obj.position.y = 1.65
		sails.append(obj)
		for k in 4:
			var dir = Vector3.RIGHT.rotated(Vector3.BACK,k*PI/2)
			kit.part(obj,"drop",dir*.64,Vector3(.45,1.18,.12),"ff8952",0,Vector3(0,0,k*PI/2-1.2))
		kit.part(obj,"orb",Vector3.ZERO,Vector3.ONE*.46,GOLD,1)
	kit.pack(obj)
	var flame = kit.node(n,Vector3.UP*1.97)
	kit.part(flame,"bud",Vector3.ZERO,Vector3(.54,.89,.54),"ff9438",1)
	kit.part(flame,"drop",Vector3.UP*.31,Vector3(.46,1,.46),GOLD,1)
	flame.visible = false
	runes.append({"stage":i,"slot":j,"ring":ring,"object":obj,"light":flame,"pos":p})

func belfry(c):
	for s in [21,19.5,17,12.5,11,4]:
		kit.add("line",c+Vector3.UP*.081,Vector3(s,.57,s),GOLD)
	for side in [-1,1]:
		pylon(c+Vector3(side*5,0,-10),9,side)
		kit.beam("bell",c+Vector3(side*5,8,-10),c+Vector3(0,11,-10),1.12,JADE,6)
	bell = kit.node(self,c+Vector3(0,8.3,-10))
	kit.part(bell,"hoop",Vector3.UP*2.1,Vector3.ONE*2.2,BRASS,0,Vector3(PI/2,0,0))
	kit.part(bell,"orb",Vector3.UP*1,Vector3(3.47,2.92,3.47),BRASS)
	kit.part(bell,"bell",Vector3.ZERO,Vector3(5,3.7,5),BRASS)
	for y in [-1.85,-1.35,.7]:
		var s = 4.3-y*.6
		kit.part(bell,"disc",Vector3.UP*y,Vector3(s,.17,s),GOLD)
	kit.part(bell,"orb",Vector3.DOWN*2,Vector3.ONE*1.38,JADE)

func particles():
	for i in 5:
		var dust = MultiMeshInstance3D.new()
		add_child(dust)
		dust.position = Map.CENTERS[i]
		var m = MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.mesh = kit.meshes.pebble
		m.instance_count = 85
		for j in 85:
			var pos = unit(j*1.54)*rnd(1,14)+Vector3.UP*rnd(.3,5.7)
			m.set_instance_transform(j,Transform3D(Basis().scaled(Vector3(.045,.07,.045)),pos))
		dust.multimesh = m
		dust.material_override = kit.material("fff599",5)
		dust.cast_shadow = 0
		dust.visibility_range_end = 31
		lights.append(dust)

func tick(dt,open):
	time += dt
	for i in barriers.size():
		barriers[i].position.y = move_toward(barriers[i].position.y, Map.CENTERS[i].y-(5 if i<open else 0),dt*4)
	for obj in sails:
		obj.rotate_z(dt*1.25)
	for obj in lights:
		obj.rotate_y(dt*.07)
		obj.position.y += dt*.22*cos(time*.76)
	bell.rotation.z = sin(time*2.5)*(.35 if open==5 else .045)
