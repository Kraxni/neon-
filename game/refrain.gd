extends Node3D
## Echoes persist beyond the casting pose. Shadows and wave fronts reuse the
## island's actual terrain mesh and cannot be hidden by a slope.
const Map = preload("res://game/chart.gd")
const Wall = preload("res://game/score_wall.gd")
const ECHO = preload("res://art/echo.gdshader")
const RED = "ff475c"
const LAVA = "ff9d4d"
var kit
var game
var rings = []
var rain = []
var volleys = []
var walls = []

func setup(world):
	game = world
	kit = world.kit

func reset():
	for entry in rings+rain: entry.node.queue_free()
	for wall in walls: wall.queue_free()
	rings.clear()
	rain.clear()
	volleys.clear()
	walls.clear()

func overlay(parent,point,shape,index):
	var mat = ShaderMaterial.new()
	mat.shader = ECHO
	mat.set_shader_parameter("shape",shape)
	mat.set_shader_parameter("center",Vector2(point.x,point.z))
	var plate = MeshInstance3D.new()
	parent.add_child(plate)
	plate.mesh = game.saga.floor_mesh(index) if index>=Map.STORY_BASE else game.island.landscape.surfaces[index]
	# The parent may be turned. The floor is not.
	plate.global_transform = Transform3D(Basis(),Map.center(index)+Vector3.UP*.147)
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plate.material_override = mat
	return mat

func score_wall(source,dir,side):
	var wall = Wall.new()
	add_child(wall)
	wall.setup(self,source,dir,side)
	walls.append(wall)
	return wall

func ring(at,delay=0.0,source=null):
	var n = kit.node(self,at)
	var island = source.stage if source else game.saga.arena_index()
	var mat = overlay(n,at,0,island)
	n.visible = delay<=0
	rings.append({"node":n,"age":-delay,"hit":false,"mat":mat,"owner":source,"island":island})

func rain_at(point,delay,source=null):
	var index = source.stage if source else game.saga.arena_index()
	var center = Map.center(index)
	var ground = Map.on_land(index,center+Map.flat(point-center).limit_length(Map.radius(index)-1.29))
	var n = kit.node(self,ground)
	var mat = overlay(n,ground,2,index)
	# In the story it is a minute that comes down, point first.
	var minute = game.saga.active
	var shard = kit.part(n,"PropNeedle",Vector3.UP*4,Vector3.ONE,"ffffff",40) if minute else kit.part(n,"Prism",Vector3.UP*4,Vector3(.31,1.19,.31),RED,1,Vector3(PI,0,0))
	if not minute: kit.part(shard,"line",Vector3.ZERO,Vector3(1.4,.2,1.4),"ffea73",1)
	rain.append({"node":n,"age":-delay,"mat":mat,"shard":shard,"size":Vector3.ONE*1.7 if minute else Vector3(.31,1.19,.31),"owner":source})
	n.hide()

func fan(at,dir,source=null,rows=3):
	for j in rows:
		volleys.append({"pos":at,"dir":dir,"delay":.295*j,"row":j,"owner":source})

func tick(dt):
	for i in range(walls.size()-1,-1,-1):
		if walls[i].tick(dt):
			walls[i].queue_free()
			walls.remove_at(i)
	for i in range(rings.size()-1,-1,-1):
		var entry = rings[i]
		var prev = entry.age
		entry.age += dt
		if entry.age<0: continue
		var radius = entry.age*6.1+.22
		var n = entry.node
		n.show()
		if prev<0: game.sound.cue_at("downbeat",n.position,1.24,-10)
		entry.mat.set_shader_parameter("travel",radius)
		game.saga.duo.all(func():
			# A ring passes each player once.
			var mark = "hit" if game.saga.duo.side==0 else "hit_two"
			if entry.get(mark,false) or game.spirit.position.y>=.45: return
			var inside = Map.flat(game.player.position-Map.center(entry.island)).length()<Map.radius(entry.island)
			if inside and game.contact(n.position,.48,INF,radius,entry.owner): entry[mark] = true)
		if radius>Map.radius(entry.island)+Map.flat(n.position-Map.center(entry.island)).length()+.7:
			n.queue_free()
			rings.remove_at(i)
	for i in range(rain.size()-1,-1,-1):
		var r = rain[i]
		r.age += dt
		if r.age<0: continue
		r.node.show()
		r.mat.set_shader_parameter("travel",r.age)
		r.shard.position.y = 4.65-3.88*pow(r.age,3)
		r.shard.rotation.y += dt*5
		var view = game.camera.position.distance_to(r.shard.global_position)
		r.shard.scale = r.size*(.14+.86*smoothstep(1.42,4.56,view))
		if r.age>=1:
			var p = r.node.position
			game.test_hit(p,1.78,INF,0,r.owner)
			game.burst(p,RED,15,3.7)
			game.sound.cue_at("plate",p,.77,-12)
			r.node.queue_free()
			rain.remove_at(i)
	for i in range(volleys.size()-1,-1,-1):
		var v = volleys[i]
		v.delay -= dt
		if v.delay>0: continue
		for j in range(-2,3):
			var angle = j*.28+[0.0,-.17,.17][v.row]
			game.hostile_shot(v.pos,v.dir.rotated(Vector3.UP,angle),false)
			game.battle.shots.back().owner = v.owner
		volleys.remove_at(i)
