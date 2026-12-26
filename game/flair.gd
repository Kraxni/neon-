extends Node3D
## Everything a fight throws off: smoke, sparks, stars, shockwaves, cracks,
## afterimages, the cut of the blade and the last bow of a beaten foe.
## One mesh and one draw call carries all of the small things.
const Map = preload("res://game/chart.gd")
enum {PUFF,GLOW,STAR,RING,FLAME,BEAD,LEAF,CURL,CLOCK,INK,SPARK=10,LINE,CUT,BURST,DIZZY,TICK,WAVE=20,CRACK,STAIN,VINE,DIAL}
const ROOM = 360
const REACH = 6000.0
const HOT = ["ff6f24","37b4dc","93c83e","b3a2e6"]
const PALE = ["ffcf6a","c9f2ff","dff0a0","efeaff"]
const DEEP = ["a82414","0f4f86","27502c","55458f"]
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
var sheets = preload("res://game/sheets.gd").new()
var wreck = preload("res://game/wreck.gd").new()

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
	add_child(sheets)
	sheets.setup(game)
	add_child(wreck)
	wreck.setup(game)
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
	sheets.reset()
	for g in ghosts:
		g.left = 0.0
		g.rig.visible = false
	for entry in leaving: entry.node.queue_free()
	leaving.clear()
	wreck.sweep()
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
	var n = int(4*scale)+2
	for i in n:
		var v = (dir*1.2+Vector3(randf_range(-1,1),randf_range(.1,1.3),randf_range(-1,1))).normalized()*randf_range(2,5)*scale**.5
		match el:
			0:
				if i%2==0: add(FLAME,p+v*.03,HOT[0],randf_range(.14,.28)*scale**.5,randf_range(.24,.42),v*.55+Vector3.UP*1.8,.5,3,-3)
				add(SPARK,p,"ffb14a",randf_range(.022,.040),randf_range(.4,.85),v*1.25+Vector3.UP*1.4,.4,1.1,7.0,2.6)
			1: for k in 2: add(BEAD,p,"8fdcf2" if k else HOT[1],randf_range(.030,.068)*scale**.3,randf_range(.35,.62),v*randf_range(1.0,1.7)+Vector3.UP*.8,.7,.7,14,1.0)
			2:
				if i%2==0: add(LEAF,p,"6f9a34" if i%4 else "b9c25a",randf_range(.07,.12)*scale**.4,randf_range(.6,1.1),v*.85,.85,2.6,3.2)
				add(SPARK,p,"2e241c" if i%3 else HOT[2],randf_range(.028,.050),randf_range(.3,.5),v*1.6,.7,1.6,12.0,3.6)
			3:
				if i%2==0: add(CURL,p+v*.05,HOT[3],randf_range(.24,.44)*scale**.5,randf_range(.28,.46),v*.8,1.6,3)
				add(LINE,p+v*.06,PALE[3],randf_range(.012,.022),randf_range(.14,.26),v*2.6,.5,1.5,0,16)

# One blow landing on one body: a dark sliver with a bright heart along the
# way the blade went, and then whatever the school does to whoever it meets.
func hit(p,el,dir,heavy=false,crisp=false):
	var s = 1.5 if heavy else 1.0
	add(STAR,p,PALE[el],.62*s,.11 if not heavy else .16,Vector3.ZERO,1.25,0)
	hand = -hand
	var flat_ = Map.flat(dir)
	var across = flat_.cross(Vector3.UP).normalized() if flat_.length()>.05 else Vector3.RIGHT
	slit(p,across*hand+Vector3.UP*randf_range(.35,.75),HOT[el],1.75 if heavy else 1.2)
	if heavy: slit(p,across*-hand+Vector3.UP*.5,PALE[el],1.9)
	if crisp: add(CLOCK,p+Vector3.UP*.2,Map.GOLD,.55,.42,Vector3.UP*.6,1.35,1)
	if (heavy or crisp) and clock-last_ring>.05:
		last_ring = clock
		add(RING,p,Map.GOLD if crisp else PALE[el],.35*s,.24,Vector3.ZERO,3.4,0)
	sparks(p,dir+Vector3.UP*.25,8 if heavy else 4,PALE[el],12 if heavy else 9,.6,.036)
	school(p,el,dir,1.5 if heavy else .7)
	flash(p+Vector3.UP*.7,HOT[el],1.3 if heavy else .7)
	if not heavy: return
	var floor_ = p-Vector3.UP*.95
	var way = flat_.normalized() if flat_.length()>.05 else Vector3.BACK
	match el:
		0: sheets.jet(floor_,.62,2.3,.42)
		1: sheets.surge(floor_,.55,1.15,.42,{"grow":Vector3(1.9,.75,1.9)})
		2: for k in 2: sheets.root(p+way*.25+across*(k*2-1)*.45,.62,.02*k,-across*(k*2-1)*.35,.55)
		3: for k in 2: sheets.sickle(p-way*1.4,way,1.9,(k*2-1)*.75,3,.24)
	puff(floor_,2,2.2,"fff2e2",.34)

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
			add(TICK,p+Vector3(cos(turn_)*wide,.10*sin(turn_*2.0+clock*2.0),sin(turn_)*wide),"c99a4e" if k%3 else "ffe9bd",size*(.62 if k%3==0 else .36),.03,Vector3.ZERO,1.0,0)
		return
	for k in 5:
		var a = clock*3.4+k*TAU/5
		add(DIZZY,p+Vector3(cos(a)*wide,.16*sin(a*2.0),sin(a)*wide),"ffd23e" if k%2 else "fff0a0",size*(1.0+.18*sin(clock*9.0+k)),.03,Vector3.ZERO,1.0,0)

# A blow into the ground. The floor answers in the voice of the school.
func quake(p,el,size=1.0):
	wave(p,HOT[el],3.9*size,.50)
	crack(p,HOT[el] if el==0 else DEEP[el],1.75*size)
	puff(p,int(7*size),4.6*size,"f4e4d2",.5*size**.5)
	school(p+Vector3.UP*.3,el,Vector3.UP,2.0*size)
	flash(p+Vector3.UP*1.3,HOT[el],1.9,.24)
	if size>=.8: wreck.kick(p,size)
	match el:
		0:
			sheets.blaze(p,.75*size,1.25*size**.7,.46,{"grow":Vector3(2.1,.9,2.1)})
			stain(p,"2a0c08",1.5*size,1.4)
		1:
			sheets.surge(p,.70*size,1.15*size**.7,.52,{"grow":Vector3(2.6,.55,2.6)})
			stain(p,DEEP[1],1.8*size,1.1)
		2:
			var n = mini(12,int(4+3*size))
			for i in n:
				var a = TAU*i/n+randf()*.4
				var out = Vector3(cos(a),0,sin(a))
				sheets.root(p+out*randf_range(.75,1.35)*size,randf_range(.62,.95)*size**.5,.03+randf()*.06,out*.42,.7)
		3:
			sheets.funnel(p,1.7*size,1.5*size**.6,.5,{"grow":Vector3(1.7,.8,1.7)})

# Something let go of all at once, above the floor or on it.
func release(p,el,size,bright=false):
	var at = sheets.floor_under(p)
	if at==null: at = p
	flash(p+Vector3.UP*.4,HOT[el],1.6,.2)
	add(RING,p,Map.GOLD if bright else PALE[el],.45*size,.32,Vector3.ZERO,3.0,0)
	school(p,el,Vector3.UP,1.1*size)
	match el:
		0:
			sheets.blaze(at,.55*size,.95*size**.8,.44,{"grow":Vector3(1.8,1.1,1.8)})
			if size>1.5: sheets.jet(at,.42*size,1.5*size,.48)
		1: sheets.surge(at,.55*size,.85*size**.8,.50,{"grow":Vector3(2.3,.6,2.3)})
		2:
			var n = mini(11,int(3+2*size))
			for i in n:
				var a = TAU*i/n+randf()*.5
				var out = Vector3(cos(a),0,sin(a))
				sheets.root(at+out*.48*size,randf_range(.6,.8)*size**.5,randf()*.05,out*.4,.6)
		3:
			sheets.funnel(at,.95*size,1.5*size**.8,.5,{"grow":Vector3(1.7,.9,1.7),"turn":-4.0})
			for i in 3:
				var way = Vector3.BACK.rotated(Vector3.UP,TAU*i/3+randf())
				sheets.sickle(p,way,.8*size,randf_range(-.6,.6),3,.3,{"push":way*5*size**.5})

# --- The cut ------------------------------------------------------------------
func slice(j,base,tip,tint,el,strength=1.0):
	j += 2*game.saga.duo.side
	var path = trails[j]
	if not path.is_empty() and path[0]!=null: travelled += path[0][1].distance_to(tip)*.28
	path.push_front([base,tip,0.0,Color(tint),el,strength,travelled])
	if path.size()>120: path.pop_back()

func sever(j):
	# The next sample starts a new cut instead of joining the last one.
	j += 2*game.saga.duo.side
	if not trails[j].is_empty() and trails[j][0]!=null: trails[j].push_front(null)

# A thrust has no arc to draw, so it leaves a streak of light and rings of
# parted air down its whole length.
func lance(from,front,reach,element):
	var side = front.cross(Vector3.UP)
	# Two crossed ribbons, so the streak has width from behind and from the side.
	for flat in 4:
		var path = []
		for k in 9:
			var u = k/8.0
			var wide = [side,-side,Vector3.UP,Vector3.DOWN][flat]*(.42 if flat<2 else .30)*sin(PI*clampf(u*.86+.08,0,1))
			var p = from+front*(.5+(reach+.5)*(1.0-u))
			path.append([p-wide*.2,p+wide,SPAN*.62*u-.06,Color(HOT[element]),element,1.0,2.0*(1.0-u)])
		swipes["lance%d"%flat] = path
	for k in 3: add(RING,from+front*reach*(.45+.3*k),HOT[element] if k==1 else PALE[element],.26+.06*k,.2+.04*k,front*2.0,2.2,2.0)
	add(STAR,from+front*reach*1.05,"fffaf0",.42,.16,Vector3.ZERO,1.5,0)

const SPAN = .19
func draw_cuts(dt):
	cut_mesh.clear_surfaces()
	for id in swipes.keys():
		if swipes[id].is_empty(): swipes.erase(id)
	for path in trails+swipes.values():
		for s in path:
			if s: s[2] += dt
		while not path.is_empty() and (path.back()==null or path.back()[2]>SPAN): path.pop_back()
		var i = 0
		while i<path.size():
			var n = i
			while n<path.size() and path[n]!=null: n += 1
			if n-i>1: crescent(path,i,n)
			i = n+1

# Full at the blade, and drawn out to nothing behind it and where it began.
func crescent(path,from,to):
	cut_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var start = path[to-1][6]
	for i in range(from,to):
		var s = path[i]
		var t = clampf(s[2]/SPAN,0,1)
		var thin = maxf(pow(t,.8)*.90,1.0-smoothstep(0.0,.30,absf(s[6]-start)) if s[4]<8.5 and to-from>3 else 0.0)
		var c = s[3]
		c.a = s[5]
		for side in 2:
			cut_mesh.surface_set_color(c)
			cut_mesh.surface_set_uv(Vector2(t,side))
			cut_mesh.surface_set_uv2(Vector2(s[4],s[6]))
			cut_mesh.surface_add_vertex(s[0].lerp(s[1],thin) if side==0 else s[1])
	cut_mesh.surface_end()

func swipe(id,base,tip,tint,strength=.8,el=4):
	if not swipes.has(id): swipes[id] = []
	var path = swipes[id]
	path.push_front([base,tip,0.0,Color(tint),el,strength,0.0 if path.is_empty() else path[0][6]+path[0][1].distance_to(tip)*.28])
	if path.size()>30: path.pop_back()

# --- The throw -----------------------------------------------------------------
# Drawn into the palm, from all round, for the few moments it takes.
func gather(p,el,size):
	add(GLOW,p,HOT[el],size,.075,Vector3.ZERO,.8,0)
	for i in 2:
		var off = Vector3(randf_range(-1,1),randf_range(-1,1),randf_range(-1,1)).normalized()*size*1.5
		add(SPARK,p+off,PALE[el],.020+.03*size,.075,-off/.075,.5,0,0,2.4)

# The moment it leaves the hand.
func let_go(p,el,dir,heavy):
	var s = 1.5 if heavy else 1.0
	flash(p,HOT[el],1.1*s,.12)
	add(STAR,p,PALE[el],.34*s,.09,dir*2,1.5,0)
	add(RING,p+dir*.1,PALE[el],.13*s,.14,dir*3.0,2.1,1.0)
	match el:
		0:
			sheets.show_sheet(sheets.JET,p-dir*.1,Basis(Quaternion(Vector3.UP,dir)).scaled_local(Vector3(.17,.85,.17)*s),.13,"ff7a2e")
			sparks(p,dir,int(5*s),"ffb14a",9*s,.45,.032)
		1:
			for i in int(8*s): add(BEAD,p,"8fdcf2" if i%2 else HOT[1],randf_range(.025,.055),randf_range(.25,.45),(dir+Vector3(randf_range(-.6,.6),randf_range(.1,.8),randf_range(-.6,.6)))*randf_range(2.5,5.0),.7,.9,13,1.0)
		2:
			for i in int(4*s): add(LEAF,p,"6f9a34" if i%2 else "b9c25a",randf_range(.07,.11),randf_range(.5,.9),(dir+Vector3(randf_range(-.7,.7),randf_range(.1,.9),randf_range(-.7,.7)))*randf_range(1.5,4.0),.85,2.4,3.2)
			sparks(p,dir,3,"3c2f24",7,.6,.045)
		3:
			sheets.sickle(p-dir*.2,dir,.75*s,randf_range(-.5,.5),3,.18,{"push":dir*6})
			for i in int(4*s): add(LINE,p,PALE[3],.014,randf_range(.14,.24),(dir+Vector3(randf_range(-.3,.3),randf_range(-.2,.3),randf_range(-.3,.3)))*7,.5,1.5,0,16)

# What a shot leaves in the air behind it.
func shed(p,el,dir):
	var v = -dir*1.6+Vector3(randf_range(-.8,.8),randf_range(-.3,.9),randf_range(-.8,.8))
	match el:
		0: add(SPARK,p,"ffb14a",randf_range(.020,.036),randf_range(.22,.42),v+Vector3.UP,.4,1.2,5.0,2.4)
		1: add(BEAD,p,"8fdcf2",randf_range(.022,.046),randf_range(.24,.40),v,.7,.9,12.0,1.0)
		2: add(LEAF,p,"6f9a34" if randf()<.6 else "b9c25a",randf_range(.05,.09),randf_range(.4,.7),v*.7,.85,2.4,3.0)
		3: add(LINE,p+Vector3(randf_range(-.3,.3),randf_range(-.4,.4),randf_range(-.3,.3)),PALE[3],.011,randf_range(.12,.2),v,.5,1.5,0,14)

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
	var blow = Map.flat(dir)
	blow = blow.normalized()*(4.6 if not foe.heavyweight() else 1.8) if blow.length()>.01 else Vector3.ZERO
	if wreck.fall_apart("foe_"+foe.ROLES[foe.role][0],foe.joints,foe.size,blow,Vector3(foe.position.x,game.player.position.y,foe.position.z)):
		give_back(foe.position+Vector3.UP*.9*foe.size,foe.size,tint)
		return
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

# A minute that was used too often has been given back.
func give_back(p,size,tint):
	add(STAR,p,"fff6d8",.8*size,.16,Vector3.ZERO,1.3,0)
	add(CLOCK,p,Map.GOLD,.40*minf(1.3,size),.7,Vector3.UP*1.5,1.35,1,0,1,.85)
	puff(p,4,3.4,"d8cfe2",.42*size)
	for k in 6: add(INK,p,tint,randf_range(.08,.2)*size,randf_range(.35,.6),Vector3(randf_range(-1,1),randf_range(.4,1.5),randf_range(-1,1))*4.0,.7,1,15)
	game.sound.cue_at("crack",p,randf_range(1.15,1.4)-.12*size,-13)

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
		if game.saga.active: add(CLOCK,p,Map.GOLD,.40*minf(1.3,e.size),.6,Vector3.UP*1.3,1.35,1,0,1,.85)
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
		elif s[0] in [SPARK,LINE,CUT,BEAD]:
			var v = s[2]
			var long = size*(s[12] if s[0]!=BEAD else 1.0+minf(2.6,v.length()*.28))
			var up = v.normalized() if v.length()>.05 else Vector3.UP
			basis_ = Basis(Vector3.RIGHT*size,-up*long,Vector3.BACK)
		m.set_instance_transform(i,Transform3D(basis_,s[1]))
		m.set_instance_color(i,s[7])
		m.set_instance_custom_data(i,Color(s[0],t,s[8],angle))
		i += 1
	m.visible_instance_count = shards.size()
	draw_cuts(dt)
	sheets.tick(dt)
	curtain(dt)
	wreck.tick(dt)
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
