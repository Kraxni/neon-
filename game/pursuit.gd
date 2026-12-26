extends Node3D
## Something is coming, and the floor goes with it. A stretch of ordinary
## platforms with a front behind it that never tires: the lens swings round so
## that both the spirit and the trouble stay in view.
const Map = preload("res://game/chart.gd")
const O = Vector3(420,0,0)
# Sheets of the dark, one under the other.
const DEPTHS = 3
# pace of the front, how far behind it starts, and how the lens stands.
const KINDS = {
	"alarm":{"pace":5.4,"lead":9.5,"yaw":1.18,"pitch":.21,"boom":14.6,"side":true,"sound":"rumble","slack":6.2},
	"press":{"pace":4.9,"lead":10.0,"yaw":1.02,"pitch":.27,"boom":14.0,"slack":6.6,"side":true,"sound":"rumble"},
	"shelves":{"pace":5.5,"lead":9.0,"yaw":1.18,"pitch":.24,"boom":14.6,"side":true,"sound":"rumble","slack":5.0},
	"dark":{"slack":4.6,"pace":.92,"lead":6.5,"yaw":0.0,"pitch":.62,"boom":10.8,"side":false,"sound":"rush"},
	"eraser":{"pace":5.2,"lead":9.5,"yaw":0.0,"pitch":.98,"boom":15.5,"slack":4.6,"side":false,"sound":"grind"}}
var w
var saga
var game
var kit
var id = ""
var name_ = ""
var kind = ""
var style = {}
var plats = []
var extras = []
var home = Vector3.ZERO
var posts = []
var post = 0
var state = "wait"
var front = 0.0
var age = 0.0
var hold = 0.0
var tries = 0
var hits = 0
var safe_plat = null
var body = null
var parts = []
var from = 0.0
var to = 0.0
var old_view = Vector2.ZERO
var player = null
var turn = 0.0
var hop = 0.0
var hop_speed = 0.0
var strikes = 0

func setup(world,kind_name,tag,point,opts={}):
	w = world
	saga = w.saga
	game = w.game
	kit = w.kit
	kind = kind_name
	id = tag
	name_ = opts.get("title","")
	style = KINDS[kind_name]
	home = O+point
	w.add_child(self)
	w.runs.append(self)
	w.loose = self

func up(): return kind=="dark"

# Called by the level when the next island is solid ground again.
func close():
	w.loose = null
	posts.append({"index":0,"p":w.nearest(plats[0],plats[0].p+Vector3(0,0,.6),.8)})
	for i in plats.size():
		if plats[i].get("post",false): posts.append({"index":i,"p":plats[i].p})
	from = home.y if up() else home.z
	to = plats[-1].p.y if up() else plats[-1].p.z-plats[-1].size.y
	make()
	if saga.has(id): state = "over"
	rest()

func piece(parent,mesh,p=Vector3.ZERO,size=Vector3.ONE,rot=Vector3.ZERO):
	var n = kit.part(parent,mesh,p,size if size is Vector3 else Vector3.ONE*size,"ffffff",40,rot)
	n.visibility_range_end = 140
	return n

func make():
	body = Node3D.new()
	add_child(body)
	match kind:
		"alarm":
			parts.append(piece(body,"RideAlarm",Vector3.UP*2.5,2.5))
			for k in [-1,1]: parts.append(piece(body,"RideBell",Vector3(k*.9,5.0,0),1.5,Vector3(0,0,-.35*k)))
		"press":
			# A head of steam behind, and a hammer hung over every plate.
			for i in 22:
				var n = kit.part(body,"orb",Vector3(sin(i*2.4)*3.2,-.4+i%5*1.05,cos(i*1.9)*1.3+1.2),Vector3.ONE,"ffffff",0)
				n.material_override = ShaderMaterial.new()
				n.material_override.shader = preload("res://art/steam.gdshader")
				n.material_override.set_shader_parameter("tint",Color(["9db4b2","84a09f","b6c6c0"][i%3]))
				n.material_override.set_shader_parameter("seed",i*.37)
				n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				n.set_meta("rest",n.position)
				n.set_meta("big",2.3+.5*(i%4))
				parts.append(n)
			for plat in plats:
				var n = Node3D.new()
				add_child(n)
				n.position = plat.p+Vector3.UP*5.4
				piece(n,"RidePiston",Vector3.ZERO,Vector3(1.55,1.3,1.55))
				var ring = kit.part(self,"thread",plat.p+Vector3.UP*.08,Vector3(3.0,6,3.0),"ff8864",1)
				ring.hide()
				extras.append({"node":n,"plat":plat,"ring":ring,"fall":0.0,"y":5.4,"down":false})
		"shelves":
			for plat in plats:
				var n = Node3D.new()
				add_child(n)
				n.position = plat.p+Vector3(-plat.size.x-.75,-.4,0)
				piece(n,"PropShelf",Vector3.ZERO,Vector3(1.9,1.75,maxf(1.2,plat.size.y*.78)))
				extras.append({"node":n,"plat":plat,"fall":0.0,"home":n.position})
				kit.add(w.land+"IsleS",n.position-Vector3.UP*.05,Vector3(1.5,1.6,1.8),"ffffff",40)
			parts.append(piece(body,"RideTome",Vector3(0,.5,0),1.2))
		"dark":
			for i in DEPTHS:
				var n = MeshInstance3D.new()
				n.mesh = PlaneMesh.new()
				n.mesh.size = Vector2.ONE*(74-i*8)
				n.material_override = ShaderMaterial.new()
				n.material_override.shader = preload("res://art/gloom.gdshader")
				n.material_override.set_shader_parameter("level",1.0-i/float(DEPTHS-1))
				# The lowest of it is drawn first.
				n.material_override.render_priority = -1-i
				n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				body.add_child(n)
				parts.append(n)
			for i in 16:
				var a = i*2.399
				var d = 4+i*.85
				var n = piece(body,"RideBlot",Vector3(cos(a)*d,-.5,sin(a)*d),1.5+.5*(i%3))
				parts.append(n)
		"eraser":
			var n = piece(body,"RideRubber",Vector3.ZERO,Vector3.ONE*3.2,Vector3.ZERO)
			# The lens never cuts a window in the thing that is chasing.
			n.material_override = kit.material("ffffff",40).duplicate()
			n.material_override.set_shader_parameter("scenery",false)
			parts.append(n)
	body.hide()

func rest():
	body.visible = false
	for e in extras:
		e.fall = 0.0
		if kind=="press":
			e.y = 5.4
			e.down = false
			e.node.position.y = e.plat.p.y+5.4
			e.ring.hide()
		if kind=="shelves":
			e.node.rotation.z = 0
			e.node.position = e.home
	for plat in plats:
		plat.ruin = 0.0
		plat.on = true
		plat.wear = 0.0
		if plat.node:
			plat.node.visible = true
			plat.node.rotation = Vector3.ZERO
			plat.node.position = plat.p

func along(p): return p.y if up() else p.z

# How far the front still has to come.
func gap():
	var h = game.player.position
	return h.y+game.spirit.position.y-front if up() else front-h.z

func pace(): return style.pace*[.80,1.0,1.1][game.options.level]*maxf(.7,1.0-.07*maxi(0,tries-1))

func tick(dt):
	age += dt
	match state:
		"wait":
			lurk(dt)
			if saga.grounded() and saga.stand==plats[0] and game.mode=="play" and saga.arena==null: wake()
		"wake":
			hold -= dt
			lead_in(dt)
			if hold<=0:
				state = "run"
				saga.flight = null
				game.shout("Run!",1.1)
		"run": run(dt)
		"over":
			if body.visible: crash(dt)

# Until then it is simply there, beside the island, trying to look asleep.
func lair(): return plats[0].p+{"alarm":Vector3(-7.8,-.8,-3.5),"dark":Vector3(0,-6.0,0),"eraser":Vector3(8.6,.2,-3.0)}.get(kind,Vector3.ZERO)

func lurk(dt):
	if tries>0 or not kind in ["alarm","dark","eraser"]: return
	body.visible = Map.flat(game.player.position-plats[0].p).length()<26
	if not body.visible: return
	body.position = lair()+Vector3.UP*.18*sin(age*1.3)
	match kind:
		"alarm":
			parts[0].position.y = 2.5
			parts[0].rotation = Vector3(0,-.95,.06*sin(age*1.3))
			for k in 2: parts[k+1].position = Vector3([-.9,.9][k],5.1,0)
		"eraser": body.rotation = Vector3(0,.5,.06*sin(age))
		"dark": swell()

func swell():
	for i in DEPTHS:
		parts[i].position.y = -.2-i*.9+.12*sin(age*2+i)
		parts[i].material_override.set_shader_parameter("clock",age)

func wake():
	state = "wake"
	hold = 1.55 if tries==0 else .55
	saga.pursuit = self
	saga.flight = {"rush":self}
	game.speed = Vector3.ZERO
	game.dash = 0
	old_view = Vector2(game.camera.orbit,game.camera.reach)
	game.battle.cancel_charge()
	game.blade.reset()
	place(posts[post].p)
	body.show()
	if tries==0:
		game.shout(name_,1.5)
		game.sound.cue("warn",.6,-3)
		if kind=="alarm": noise("ringing",-10)
	noise(style.sound,-9)
	if style.side: saga.latched = PI/2

func place(p):
	var h = along(p)
	front = h-style.lead if up() else h+style.lead
	hop = 0
	show_front(0)

func noise(clip,db):
	if game.sound.silent_driver: return
	var n = AudioStreamPlayer.new()
	add_child(n)
	n.stream = load("res://audio/story/%s.wav"%clip)
	n.volume_db = db+game.sound.gain_db(game.sound.effects_level)
	n.play()
	if clip=="ringing": get_tree().create_timer(1.5).timeout.connect(n.queue_free)
	else:
		if player: player.queue_free()
		player = n

# The first look at it. Nobody has to steer while the lens turns round.
func lead_in(dt):
	var cam = game.camera
	var p = game.player.position
	RenderingServer.global_shader_parameter_set("story_floor",p.y)
	view(dt)
	var mid = p.lerp(body.position+Vector3.UP*1.0,.45*smoothstep(0,.4,hold))
	cam.follow(dt,mid,0,false,false)
	game.spirit.facing = Vector3.FORWARD if hold<.7 else Vector3.BACK
	game.spirit.animate(dt,Vector3.ZERO,0,0)
	show_front(dt)
	if tries==0 and kind in ["alarm","dark","eraser"]:
		var u = smoothstep(1.55,.75,hold)
		body.position = lair().lerp(body.position,u)
		if kind=="alarm":
			parts[0].rotation.y = lerpf(-.95,0.0,u)
			parts[0].rotation.z = 0
	if tries==0 and hold>.75: cam.shake = maxf(cam.shake,.05)

func view(dt):
	var cam = game.camera
	cam.heading = style.yaw
	cam.orbit = lerpf(cam.orbit,style.pitch,1-exp(-dt*4))
	cam.reach = lerpf(cam.reach,style.boom,1-exp(-dt*4))
	cam.alone = 0.0

func run(dt):
	if game.mode!="play": return
	var calm = dt*saga.flow()
	view(dt)
	var g = gap()
	var v = pace()
	var slack = style.slack
	# Close enough to feel, never so far that it is only a rumour.
	if g>slack: v += (g-slack)*(.5 if up() else 1.1)
	elif g<(2.0 if up() else slack*.62): v *= .84
	front += v*calm*(1 if up() else -1)
	show_front(calm)
	var h = along(game.player.position)
	var done = clampf((h-from)/(to-from),0,1)
	for i in range(1,posts.size()):
		if i>post and saga.stand==plats[posts[i].index]:
			post = i
			game.sound.cue("chime",1.2,-8)
			game.burst(posts[i].p+Vector3.UP,Map.GOLD,18,3)
	for plat in plats:
		if plat.ruin>0: continue
		var edge = plat.p.y+1.0 if up() else plat.p.z-plat.size.y*.2+(1.0 if kind=="shelves" else 0.0)
		if (edge<front if up() else edge>front): ruin(plat)
	if player: player.pitch_scale = clampf(1.25-g*.03,.75,1.3)
	game.camera.shake = maxf(game.camera.shake,.055*smoothstep(9.0,2.5,g))
	if kind=="press": stamps(calm)
	if g<(.25 if up() else 1.1): return caught()
	if saga.duo.on:
		# Whoever trails behind is carried out of harm's way.
		var other = saga.duo.at(1)
		if (other.y-front if up() else front-other.z)<(.25 if up() else 1.1): saga.duo.fetch()
	if saga.grounded() and saga.stand and not saga.stand in plats and (done>.97 or h<to-.3 and not up()): escaped()

func ruin(plat):
	plat.ruin = .001
	plat.on = false
	game.sound.cue_at("cobble",plat.p,randf_range(.6,.8),-3)
	for k in 5: game.battle.mote(plat.p+Vector3(randf_range(-1.4,1.4),0,randf_range(-1.4,1.4)),"fff2e2" if kind!="dark" else "847ca3",Vector3(randf_range(-2,2),randf_range(1,5),randf_range(-1,3)),.16,.8)
	if kind=="eraser": game.flair.puff(plat.p,7,3.0,"e6e0ea",.6)
	for e in extras:
		if e.plat==plat and e.fall==0:
			e.fall = .001
			game.camera.shake = maxf(game.camera.shake,.10)

# Hammers that keep their own time, further ahead than the front.
func stamps(dt):
	for e in extras:
		var plat = e.plat
		if plat.ruin>0 or not plat.has("stamp"): continue
		var u = beat(plat)
		var was = e.down
		e.down = u>.80
		e.ring.visible = u>.48
		e.ring.scale = Vector3.ONE*3.0*(1.0 if u>.8 else .55+.45*smoothstep(.48,.8,u))
		e.ring.scale.y = 6
		var y = 1.55 if e.down else lerpf(5.4,5.9,smoothstep(.48,.78,u))
		e.y = move_toward(e.y,y,dt*(42.0 if e.down else 9.0))
		e.node.position.y = plat.p.y+e.y
		if e.down and not was:
			game.sound.cue_at("plate",plat.p,.7,0)
			game.flair.puff(plat.p+Vector3.UP*.1,8,3.4,"fff0dc",.5)
			saga.duo.all(func(): if saga.stand==plat or w.over(plat,game.player.position,-.2) and absf(game.player.position.y+game.spirit.position.y-plat.p.y)<2.2: squash())

func beat(plat): return fposmod(w.clock/2.7+plat.stamp,1.0)

func squash():
	if game.invincible>0 or game.dash>0: return
	hits += 1
	if game.health>1: game.hurt_player(Vector3.FORWARD)
	else: game.invincible = 1.0

func show_front(dt):
	var hero = game.player.position
	match kind:
		"alarm":
			var p = Vector3(O.x,0,front+2.4)
			for plat in plats:
				if absf(plat.p.z-front)<absf(p.z-2.4-front)+plat.size.y+1.5: p.x = lerpf(body.position.x if body.visible else plat.p.x,plat.p.x,.06)
			var floor_ = level_at(front)
			hop_speed -= dt*26
			hop = maxf(0,hop+hop_speed*dt)
			if hop<=0 and dt>0:
				hop_speed = 6.4
				if state=="run":
					game.sound.cue_at("plate",body.position,.55,-3)
					game.camera.shake = maxf(game.camera.shake,.07)
					game.flair.puff(body.position,6,3.0,"fff0dc",.5)
			body.position = Vector3(p.x,lerpf(body.position.y,floor_,1.0 if dt==0 else 1-exp(-dt*8))+0.0,p.z)
			parts[0].position.y = 2.5+hop
			parts[0].rotation.x -= dt*pace()/2.5*1.15
			for k in 2:
				parts[k+1].position = Vector3([-.9,.9][k],5.1+hop+.12*absf(sin(age*40+k)),0)
				parts[k+1].rotation.z = [.35,-.35][k]+.22*sin(age*44+k*2)
		"press":
			body.position = Vector3(hero.x,level_at(front),front+3.0)
			for i in parts.size():
				# It boils: every puff climbs, swells and starts again.
				var u = fposmod(age*.9+i*.37,1.0)
				parts[i].position = parts[i].get_meta("rest")+Vector3(0,u*1.7,u*1.2)
				parts[i].scale = Vector3.ONE*parts[i].get_meta("big")*sin(PI*minf(1,.15+u))
			for e in extras:
				if e.fall<=0: continue
				e.fall += dt
				e.y = maxf(.3-4*maxf(0,e.fall-.35),e.y-dt*46)
				e.node.position.y = e.plat.p.y+e.y
				e.ring.hide()
		"shelves":
			body.position = Vector3(hero.x*.0+O.x,level_at(front)+1.2,front+1.0)
			parts[0].visible = false
			for e in extras:
				# The next one always leans first, to say so.
				var close = e.plat.p.z-front
				if e.fall<=0:
					e.node.rotation.z = -.10*smoothstep(-6,-1,close)*(1+.4*sin(age*23))
					continue
				e.fall += dt
				var t = minf(1,e.fall/.42)
				e.node.rotation.z = -.1-1.62*t*t
				if e.fall>.42:
					e.node.position.y = e.plat.p.y-.4-9*pow(e.fall-.42,2)
					if e.fall-dt<=.42:
						game.sound.cue_at("plate",e.plat.p,.5,1)
						for k in 9: game.battle.mote(e.plat.p+Vector3(randf_range(-2,2),.6,randf_range(-1.5,1.5)),["c96872","689097","dcac5e","fff2dc"][k%4],Vector3(randf_range(-3,3),randf_range(3,8),randf_range(-4,2)),.24,1.0)
		"dark":
			body.position = Vector3(hero.x,front,hero.z)
			for i in range(DEPTHS,parts.size()):
				parts[i].position.y = -.7+.75*sin(age*1.4+i*1.1)
				parts[i].rotation.y = age*.2*(1 if i%2 else -1)+i
			swell()
		"eraser":
			var x = sin(age*3.1)*4.6
			var floor_ = level_at(front)
			body.position = Vector3(hero.x*.5+O.x*.5+x,floor_+.15+.35*absf(sin(age*6.2)),front+2.3)
			body.rotation = Vector3(-.10,.16*cos(age*3.1),-.14*cos(age*3.1))
			if state=="run" and int(age*26)!=int((age-dt)*26):
				game.battle.mote(body.position+Vector3(randf_range(-3,3),0,-2.4),["d8d2dc","f4f0f4","8d8698"][randi()%3],Vector3(randf_range(-4,4),randf_range(2,6),randf_range(-1,5)),.2,.9)

# The height of the nearest floor to a given line across the way.
func level_at(z):
	var best = plats[0]
	for plat in plats:
		if absf(plat.p.z-z)<absf(best.p.z-z): best = plat
	return best.p.y

func caught():
	hits += 1
	game.sound.cue("plate",.6,2)
	game.camera.shake = .3
	game.dash = 0
	game.invincible = 0
	if game.health>1: game.hurt_player(Vector3.FORWARD)
	restart()

func restart():
	tries += 1
	game.fading = .45
	rest()
	game.spirit.position.y = 0
	saga.place_hero(posts[post].p)
	game.invincible = 1.6
	wake()
	game.camera.heading = style.yaw
	game.camera.orbit = style.pitch
	game.camera.reach = style.boom
	game.camera.follow(.01,game.player.position,0,false,false,true)
	game.camera.reset_physics_interpolation()

# A fall during a chase counts as a fall, and starts the bend again.
func slipped():
	saga.falls += 1
	saga.level_falls += 1
	hits += 1
	if game.health>1: game.health -= 1
	game.sound.cue("fall",1.3,-8)
	restart()

func escaped():
	state = "over"
	turn = .001
	let_go()
	var first = not saga.has(id)
	saga.earn(id,"")
	if first:
		var prize = 4+(12 if hits==0 else 0)
		saga.pay(prize,game.player.position+Vector3.UP*2)
		saga.report = {"rank":0,"clean":hits==0,"time":0.0,"prize":prize,"left":3.6}
		game.sound.flourish("clear",saga.level)
	game.spirit.acting.rejoice()

func let_go():
	if saga.pursuit==self: saga.pursuit = null
	if saga.flight and saga.flight.get("rush")==self: saga.flight = null
	saga.unlatch = true
	game.camera.orbit = old_view.x
	game.camera.reach = old_view.y
	game.camera.heading = 0.0
	if player: player.queue_free()
	player = null

# The story moved on without us.
func leave():
	if state in ["wake","run"]:
		let_go()
		saga.latched = null
		post = 0
		tries += 1
		state = "wait"
		rest()

# It cannot follow onto solid ground, and takes it badly.
func crash(dt):
	turn += dt
	match kind:
		"alarm":
			body.position += Vector3(0,3.5-turn*13,-1.5)*dt
			body.rotation.z += dt*1.6
			parts[0].rotation.x -= dt*9
		"dark": body.position.y -= dt*(1+turn*5)
		"eraser":
			body.position += Vector3(2,2-turn*12,1)*dt
			body.rotation += Vector3(.8,1.1,1.4)*dt
		_: for n in parts: n.scale *= exp(-dt*3)
	for e in extras:
		if e.fall>0:
			e.fall += dt
			e.node.position.y -= dt*6*e.fall
	if turn>2.4: body.hide()
