extends Node3D
## Everything a fight throws off: smoke, sparks, stars, shockwaves, cracks,
## afterimages, the cut of the blade and the last bow of a beaten foe.
## One mesh and one draw call carries all of the small things.
const Map = preload("res://game/chart.gd")
enum {PUFF,GLOW,STAR,RING,FLAME,BEAD,LEAF,CURL,CLOCK,INK,SPARK=10,LINE,CUT,BURST,DIZZY,TICK,WAVE=20,CRACK,STAIN,VINE,DIAL}
const ROOM = 360
const REACH = 6000.0
const HOT = ["ff7a2e","35c4f0","86d83a","b99bff"]
const PALE = ["ffd35a","c9f6ff","eaffa0","f3ecff"]
const DEEP = ["d8391f","1478c8","2f9a4a","7a54d6"]
var game
var bits
var shards = []
var cut
var cut_mesh = ImmediateMesh.new()
var trails = [[],[],[],[]]
# The same kind of cut, drawn by whoever is trying to hit you.
var swipes = {}
var travelled = 0.0
var ghosts = []
var ghost_clock = 0.0
var leaving = []
var lamp
var lamp_life = 0.0
var screen
var power = 0.0
var hush = 0.0
var clock = 0.0
var last_ring = 0.0
var hand = 1.0

func setup(world):
	game = world
	bits = MultiMeshInstance3D.new()
	var m = MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = true
	m.use_custom_data = true
	var quad = QuadMesh.new()
	quad.size = Vector2(2,2)
	m.mesh = quad
	m.instance_count = ROOM
	m.visible_instance_count = 0
	bits.multimesh = m
	add_child(bits)
	dress(bits,"res://art/flair.gdshader")
	# One mesh serves every hour, and the furthest rings are over a kilometre out.
	bits.custom_aabb = AABB(Vector3.ONE*-REACH,Vector3.ONE*REACH*2)
	cut = MeshInstance3D.new()
	cut.mesh = cut_mesh
	cut.extra_cull_margin = 6
	add_child(cut)
	dress(cut,"res://art/slash.gdshader")
	lamp = OmniLight3D.new()
	lamp.omni_range = 6.5
	lamp.shadow_enabled = false
	lamp.light_energy = 0
	lamp.visible = false
	add_child(lamp)
	for i in 5:
		var rig = Skeleton3D.new()
		for b in game.spirit.rig.get_bone_count():
			rig.add_bone(game.spirit.rig.get_bone_name(b))
			rig.set_bone_parent(b,game.spirit.rig.get_bone_parent(b))
			rig.set_bone_rest(b,game.spirit.rig.get_bone_rest(b))
		var body = MeshInstance3D.new()
		body.mesh = game.spirit.skin.mesh
		rig.add_child(body)
		add_child(rig)
		body.skin = game.spirit.skin.skin
		body.skeleton = NodePath("..")
		dress(body,"res://art/ghost.gdshader")
		body.extra_cull_margin = 2
		rig.visible = false
		rig.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		ghosts.append({"rig":rig,"mat":body.material_override,"left":0.0})
	var layer = CanvasLayer.new()
	layer.layer = 0
	add_child(layer)
	screen = ColorRect.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.material = ShaderMaterial.new()
	screen.material.shader = preload("res://art/focus.gdshader")
	screen.visible = false
	layer.add_child(screen)

func dress(n,path):
	n.material_override = ShaderMaterial.new()
	n.material_override.shader = load(path)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

func reset():
	shards.clear()
	bits.multimesh.visible_instance_count = 0
	trails = [[],[],[],[]]
	swipes.clear()
	cut_mesh.clear_surfaces()
	for g in ghosts:
		g.left = 0.0
		g.rig.visible = false
	for entry in leaving: entry.node.queue_free()
	leaving.clear()
	lamp_life = 0
	lamp.visible = false
	power = 0
	hush = 0
	screen.visible = false

# --- Small things -------------------------------------------------------------
func add(kind,p,tint,size,life,velocity=Vector3.ZERO,grow=1.0,drag=2.0,fall=0.0,stretch=1.0,alpha=1.0):
	if shards.size()>=(200 if game.low else ROOM): return
	var c = Color(tint)
	c.a = alpha
	shards.append([kind,p,velocity,size,size*grow,0.0,life,c,randf(),randf()*TAU,drag,fall,stretch,randf_range(-2,2)])

func puff(p,count=4,force=1.6,tint="fff2e2",size=.42):
	# In the story it is the dust of whatever is being stood on, and it hangs.
	var dust = game.saga.active and game.saga.world!=null
	if dust: tint = Color(tint).lerp(Color(game.saga.world.look.path),.78).to_html(false)
	for i in count:
		var a = TAU*(i+randf()*.6)/count
		add(PUFF,p+Vector3(cos(a),.1,sin(a))*.2,tint,size*randf_range(.7,1.15)*(1.25 if dust else 1.0),randf_range(.38,.62)*(1.5 if dust else 1.0),Vector3(cos(a)*force,randf_range(.4,1.3),sin(a)*force),1.9 if dust else 1.7,3.2,0,1,.42 if dust else 1.0)

func sparks(p,dir,count,tint,force=9.0,spread=.7,size=.055):
	for i in count:
		var v = (dir+Vector3(randf_range(-1,1),randf_range(-.6,1.1),randf_range(-1,1))*spread).normalized()*force*randf_range(.45,1.2)
		add(SPARK,p,tint,size*randf_range(.8,1.6),randf_range(.16,.34),v,.4,2.6,13.0,randf_range(5,9))

func wave(p,tint,size,life=.42): add(WAVE,p+Vector3.UP*.07,tint,size*.25,life,Vector3.ZERO,4.0,0)
func crack(p,tint,size): add(CRACK,p+Vector3.UP*.045,tint,size,1.5,Vector3.ZERO,1.0,0)
func stain(p,tint,size,life=1.6): add(STAIN,p+Vector3.UP*.035,tint,size,life,Vector3.ZERO,1.08,0,0,1,.75)

func flash(p,tint,energy=2.4,life=.16):
	if game.low: return
	lamp.visible = true
	lamp.position = p
	lamp.light_color = Color(tint)
	lamp.light_energy = energy
	lamp_life = life

func rush(amount):
	if not game.camera.still_view: power = maxf(power,amount)

# What each school leaves behind when it strikes.
func school(p,el,dir,scale=1.0):
	var n = int(5*scale)+2
	for i in n:
		var v = (dir*1.2+Vector3(randf_range(-1,1),randf_range(.1,1.3),randf_range(-1,1))).normalized()*randf_range(2,5)*scale**.5
		match el:
			0: add(FLAME,p,HOT[0],randf_range(.16,.34)*scale**.5,randf_range(.28,.5),v*.7+Vector3.UP*1.6,.5,3,-3)
			1: add(BEAD,p,HOT[1],randf_range(.06,.15)*scale**.5,randf_range(.35,.6),v*1.2,.6,1,14)
			2: add(LEAF,p,HOT[2] if i%3 else "ffe27a",randf_range(.10,.18)*scale**.5,randf_range(.5,.85),v,.8,3,4)
			3: add(CURL,p+v*.05,HOT[3],randf_range(.2,.42)*scale**.5,randf_range(.28,.46),v*.8,1.5,3)

# One blow landing on one body.
func hit(p,el,dir,heavy=false,crisp=false):
	var s = 1.55 if heavy else 1.0
	add(STAR,p,"fffdf0",.46*s,.10 if not heavy else .15,Vector3.ZERO,1.35,0)
	# The sliver shows which way the blow went, one after another in a cross.
	hand = -hand
	var across = dir.cross(Vector3.UP).normalized() if Map.flat(dir).length()>.05 else Vector3.RIGHT
	slit(p,across*hand+Vector3.UP*randf_range(.35,.75),HOT[el],1.75 if heavy else 1.15)
	if heavy:
		slit(p,across*-hand+Vector3.UP*.5,PALE[el],1.9)
		add(BURST,p,HOT[el],1.05,.20,Vector3.ZERO,1.5,0)
	elif crisp: add(BURST,p,Map.GOLD,.62,.16,Vector3.ZERO,1.45,0)
	if (heavy or crisp) and clock-last_ring>.05:
		last_ring = clock
		add(RING,p,PALE[el],.35*s,.26,Vector3.ZERO,3.6,0)
	if crisp: add(CLOCK,p+Vector3.UP*.2,Map.GOLD,.55,.42,Vector3.UP*.6,1.35,1)
	sparks(p,dir+Vector3.UP*.25,11 if heavy else 6,PALE[el],12 if heavy else 9)
	school(p,el,dir,1.7 if heavy else .8)
	flash(p+Vector3.UP*.7,HOT[el],1.3 if heavy else .7)
	if heavy: puff(p-Vector3.UP*.7,2,2.2,"fff2e2",.34)

func slit(p,way,tint,size=1.2,life=.15): add(CUT,p,tint,size*.42,life,way.normalized()*1.4,1.15,1.0,0,2.6)

# Somebody steps out of an hour that is already over.
func entrance(p,tint,size=1.0):
	add(DIAL,p+Vector3.UP*.06,tint,1.45*size,.8,Vector3.ZERO,1.12,0)
	add(GLOW,p+Vector3.UP*.8*size,tint,1.5*size,.34,Vector3.ZERO,.6,0)
	for i in 9:
		var a = TAU*i/9+randf()*.4
		var out = Vector3(cos(a),0,sin(a))*randf_range(.35,1.05)*size
		add(LINE,p+out,"fff3dc" if i%2 else tint,.045*size,randf_range(.26,.46),Vector3.UP*randf_range(3.5,7.0),.5,1.2,0,8)

# Round and round the head of a champion that has run out of breath.
func dizzy(p,wide,size=.17):
	if game.saga.active:
		# Twelve marks and a gap that runs round them: it has lost its place.
		var gone = int(clock*9.0)%12
		for k in 12:
			if k==gone or k==(gone+11)%12: continue
			var turn_ = k*TAU/12-clock*.5
			add(TICK,p+Vector3(cos(turn_)*wide,.10*sin(turn_*2.0+clock*2.0),sin(turn_)*wide),Map.GOLD if k%3 else "fff3d0",size*(.95 if k%3==0 else .6),.03,Vector3.ZERO,1.0,0)
		return
	for k in 5:
		var a = clock*3.4+k*TAU/5
		add(DIZZY,p+Vector3(cos(a)*wide,.16*sin(a*2.0),sin(a)*wide),"ffd23e" if k%2 else "fff0a0",size*(1.0+.18*sin(clock*9.0+k)),.03,Vector3.ZERO,1.0,0)

# A blow into the ground.
func quake(p,el,size=1.0):
	wave(p,PALE[el],4.6*size,.46)
	wave(p,HOT[el],3.2*size,.60)
	crack(p,HOT[el],1.75*size)
	add(STAR,p+Vector3.UP*.4,"fff8de",1.2*size,.2,Vector3.ZERO,1.2,0)
	puff(p,int(9*size),5.2*size,"f4e4d2",.55*size**.5)
	school(p+Vector3.UP*.3,el,Vector3.UP,2.6*size)
	flash(p+Vector3.UP*1.3,HOT[el],1.9,.24)
	if el==2: add(VINE,p+Vector3.UP*.05,HOT[2],minf(2.8,2.5*size),1.1,Vector3.ZERO,1.0,0)
	if el==1: stain(p,HOT[1],2.0*size,1.0)
	if el==0: stain(p,DEEP[0],1.5*size,1.2)

# --- The cut ------------------------------------------------------------------
func slice(j,base,tip,tint,el,strength=1.0):
	j += 2*game.saga.duo.side
	var path = trails[j]
	if not path.is_empty() and path[0]!=null: travelled += path[0][1].distance_to(tip)*.28
	path.push_front([base,tip,0.0,Color(tint),el,strength,travelled])
	if path.size()>46: path.pop_back()

func sever(j):
	# The next sample starts a new cut instead of joining the last one.
	j += 2*game.saga.duo.side
	if not trails[j].is_empty() and trails[j][0]!=null: trails[j].push_front(null)

# A thrust has no arc to draw, so it leaves a streak of light and rings of
# parted air down its whole length.
func lance(from,front,reach,element):
	var side = front.cross(Vector3.UP)
	# Two crossed ribbons, so the streak has width from behind and from the side.
	for flat in 2:
		var path = []
		for k in 9:
			var u = k/8.0
			var wide = (side if flat==0 else Vector3.UP)*(.62 if flat==0 else .34)*sin(PI*clampf(u*.86+.08,0,1))
			var p = from+front*(.5+(reach+.5)*(1.0-u))
			path.append([p-wide,p+wide,SPAN*.62*u-.06,Color(HOT[element]),element,1.0,clock*3.0])
		swipes["lance%d"%flat] = path
	for k in 3: add(RING,from+front*reach*(.45+.3*k),HOT[element] if k==1 else PALE[element],.26+.06*k,.2+.04*k,front*2.0,2.2,2.0)
	add(STAR,from+front*reach*1.05,"fffaf0",.42,.16,Vector3.ZERO,1.5,0)

const SPAN = .17
func draw_cuts(dt):
	cut_mesh.clear_surfaces()
	for id in swipes.keys():
		if swipes[id].is_empty(): swipes.erase(id)
	for path in trails+swipes.values():
		for s in path:
			if s: s[2] += dt
		while not path.is_empty() and (path.back()==null or path.back()[2]>SPAN): path.pop_back()
		var open = false
		for i in path.size():
			var s = path[i]
			if s==null:
				if open: cut_mesh.surface_end()
				open = false
				continue
			if not open:
				if i+1>=path.size() or path[i+1]==null: continue
				cut_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
				open = true
			var t = clampf(s[2]/SPAN,0,1)
			var c = s[3]
			c.a = s[5]
			for side in 2:
				cut_mesh.surface_set_color(c)
				cut_mesh.surface_set_uv(Vector2(t,side))
				cut_mesh.surface_set_uv2(Vector2(s[4],s[6]))
				cut_mesh.surface_add_vertex(s[0] if side==0 else s[1].lerp(s[0],t*.12))
		if open: cut_mesh.surface_end()

func swipe(id,base,tip,tint,strength=.8):
	if not swipes.has(id): swipes[id] = []
	var path = swipes[id]
	path.push_front([base,tip,0.0,Color(tint),0,strength,clock*3.0])
	if path.size()>30: path.pop_back()

# --- The other side's half of the conversation ---------------------------------
# Every foe tells the same way: it gathers, it gleams, it goes. The gleam is
# the moment to jump, dash or parry, whatever the body behind it looks like.
const GLEAM = .20
const THREAT = "ff5a5f"
func watch(foe,height,eye,reach=1.0):
	var cue = foe.cue
	var state = foe.state
	var at = foe.position
	var front = Vector3.BACK.rotated(Vector3.UP,foe.rotation.y)
	if state=="tell" and foe.lift<=0:
		if not cue.gleamed and foe.timer<=GLEAM:
			cue.gleamed = true
			var p = at+Vector3.UP*height+front*eye
			add(STAR,p,"fff0dc",(.34 if foe.guardian else .36)*reach,.2,Vector3.ZERO,1.5,0)
			add(RING,p,THREAT,(.11 if foe.guardian else .12)*reach,.22,Vector3.ZERO,3.4,0)
			game.sound.cue_at("tinkle",p,1.55,-13)
		elif not cue.gleamed and randf()<(.5 if foe.guardian else .22):
			var a = randf()*TAU
			var out = Vector3(cos(a),randf_range(-.4,.8),sin(a))*1.5*reach
			add(LINE,at+Vector3.UP*height*.75+out,THREAT if randf()<.6 else "ffd28a",.03*reach,.2,-out*4.6,.4,0,0,7)
	elif state!="tell": cue.gleamed = false
	if (state=="winded" or foe.dazed>0) and foe.hp>0 and foe.lift<=0: dizzy(at+Vector3.UP*(height*(.88 if foe.guardian else 1.0)+(.3 if foe.guardian else .72)*reach)+front*(.7 if foe.guardian else 0.0),(.62 if foe.guardian else .5)*reach,.30 if foe.guardian else .19)
	if state!=cue.state:
		if state in ["charge","swoop","leap"]:
			puff(at,5,2.2*reach,"f6e6d6",.34*reach)
			for i in 6: add(LINE,at+Vector3.UP*randf_range(.3,height)+front.cross(Vector3.UP)*randf_range(-.6,.6)*reach,"fff4e4",.03,.2,-front*randf_range(5,9),.4,1,0,9)
		elif cue.state=="leap" and foe.hp>0: puff(at,7,3.0*reach,"f6e6d6",.36*reach)
		cue.state = state
	if state in ["charge","swoop"]:
		cue.dust += .017
		if cue.dust>.055:
			cue.dust = 0.0
			puff(at-front*.3,1,.9,"f6e6d6",.30*reach)

# --- Afterimages --------------------------------------------------------------
func echo(tint,strength=.6,life=.26):
	if game.low: return
	var g = ghosts.pop_front()
	ghosts.append(g)
	g.left = life
	g.life = life
	g.strength = strength
	g.mat.set_shader_parameter("tint",Color(tint))
	g.rig.global_transform = game.spirit.rig.global_transform
	for b in g.rig.get_bone_count(): g.rig.set_bone_pose(b,game.spirit.rig.get_bone_pose(b))
	g.rig.visible = true

# --- Curtain calls -------------------------------------------------------------
# A beaten foe spins off along the last blow, then bursts into ink.
func farewell(foe,dir,tint):
	if not foe.model or not is_instance_valid(foe.model): return
	var body = foe.model
	var at = body.global_transform
	foe.remove_child(body)
	add_child(body)
	body.global_transform = at
	body.reset_physics_interpolation()
	foe.model = null
	var push = Map.flat(dir)
	push = push.normalized()*(6.5 if not foe.heavyweight() else 2.5) if push.length()>.01 else Vector3.ZERO
	leaving.append({"node":body,"v":push+Vector3.UP*(5.2 if not foe.heavyweight() else 3.0),"age":0.0,"life":.42,"tint":tint,"size":body.scale.x,"spin":Vector3(randf_range(-9,-5),randf_range(-6,6),0)})

func curtain(dt):
	for i in range(leaving.size()-1,-1,-1):
		var e = leaving[i]
		e.age += dt
		e.v += Vector3.DOWN*16*dt
		var n = e.node
		n.position += e.v*dt
		n.rotation += e.spin*dt
		var t = e.age/e.life
		n.scale = Vector3.ONE*e.size*(1.0+.22*sin(t*PI))*(1.0-smoothstep(.82,1.0,t)*.5)
		if t<1: continue
		var p = n.global_position+Vector3.UP*.5*e.size
		add(STAR,p,"fff6d8",(.7 if game.saga.active else 1.15)*e.size,.2,Vector3.ZERO,1.2,0)
		# In the story, a minute that was used too often has been given back.
		if game.saga.active: add(CLOCK,p,Map.GOLD,.62*e.size,.7,Vector3.UP*1.1,1.5,1)
		else: add(RING,p,"fff6d8",.4*e.size,.3,Vector3.ZERO,3.8,0)
		puff(p,6,3.0,"fdeedd",.5*e.size)
		for k in 9: add(INK,p,e.tint,randf_range(.1,.26)*e.size,randf_range(.4,.75),Vector3(randf_range(-1,1),randf_range(.4,1.5),randf_range(-1,1))*4.4,.7,1,15)
		stain(Vector3(p.x,game.player.position.y,p.z),e.tint,.8*e.size)
		n.queue_free()
		leaving.remove_at(i)

func tick(dt):
	clock += dt
	var m = bits.multimesh
	var i = 0
	while i<shards.size():
		var s = shards[i]
		s[5] += dt
		if s[5]>=s[6]:
			shards[i] = shards.back()
			shards.pop_back()
			continue
		var t = s[5]/s[6]
		s[2] = s[2]*exp(-s[10]*dt)+Vector3.DOWN*s[11]*dt
		s[1] += s[2]*dt
		var size = lerpf(s[3],s[4],1.0-(1.0-t)*(1.0-t))
		var basis_ = Basis.IDENTITY.scaled(Vector3.ONE*size)
		var angle = s[9]+s[13]*s[5]*(1.0 if s[0] in [LEAF,CURL] else 0.0)
		if s[0]==PUFF: angle = 0.0
		if s[0]==TICK: angle = 0.0
		if s[0]==DIZZY: angle = .35*sin(clock*5.0+s[1].x)
		if s[0] in [FLAME,CLOCK,STAR,BURST]: angle = s[13]*.12
		if s[0]>=WAVE: basis_ = Basis(Vector3(cos(s[9]),0,sin(s[9])),Vector3(-sin(s[9]),0,cos(s[9])),Vector3.UP).scaled_local(Vector3(size,size,1))
		elif s[0] in [SPARK,LINE,CUT]:
			var v = s[2]
			var long = size*s[12]
			var up = v.normalized() if v.length()>.05 else Vector3.UP
			basis_ = Basis(Vector3.RIGHT*size,-up*long,Vector3.BACK)
		m.set_instance_transform(i,Transform3D(basis_,s[1]))
		m.set_instance_color(i,s[7])
		m.set_instance_custom_data(i,Color(s[0],t,s[8],angle))
		i += 1
	m.visible_instance_count = shards.size()
	draw_cuts(dt)
	curtain(dt)
	for g in ghosts:
		if g.left<=0: continue
		g.left = maxf(0,g.left-dt)
		g.mat.set_shader_parameter("strength",g.strength*g.left/g.life)
		g.rig.visible = g.left>0
	if lamp_life>0:
		lamp_life -= dt
		lamp.light_energy = maxf(0,lamp.light_energy-dt*10)
		if lamp_life<=0: lamp.visible = false
	overlay(dt)

func overlay(dt):
	power = maxf(0,power-dt*3.6)
	hush = move_toward(hush,.75 if game.battle.brawl.warp>0 and not game.camera.still_view else 0.0,dt*5)
	screen.visible = power>.01 or hush>.01
	if screen.visible:
		screen.material.set_shader_parameter("power",minf(1,power))
		screen.material.set_shader_parameter("hush",hush)

# Even while time stands still for a blow, the thing that was struck shivers.
func shiver(dt):
	overlay(dt)
	for foe in game.battle.enemies:
		if foe.has_method("shudder") and foe.flash>.02: foe.shudder()
