extends Node3D
## Billboard halos share a radial texture; their mesh still participates in depth testing.
var light
var cloth
var drift
var notes = []
var fireflies = []
var game
var contact
var ripple
var time = 0.0
var circlets = []
var win_clock = 0.0
var palette
var last_height = 0.0
var last_forge = -1.0
var last_band = -1.0
const PETAL = Vector3(.024,.09,.145)
const HAZE = ["ffddbe","a3fff6","ffd5db","ffd38a","fea992","fffac3"]
const HIGH = ["286cc8","175aab","755ec8","695ac6","3d2463","2684ce"]
const AMBIENCE = ["bac3ff","b3dcfa","e4c8f6","d8cbff","a098f2","ffdfde"]
const Map = preload("res://game/chart.gd")

func halo(parent, p, radius, tint):
	var plane = MeshInstance3D.new()
	plane.mesh = light
	plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plane.material_override = cloth.duplicate()
	plane.material_override.albedo_color=Color(tint)
	parent.add_child(plane)
	plane.position=p
	plane.scale=Vector3.ONE*radius
	plane.visibility_range_end=36
	return plane

func setup(world):
	game=world
	light=QuadMesh.new()
	var radial=GradientTexture2D.new()
	radial.width=96
	radial.height=96
	radial.fill=GradientTexture2D.FILL_RADIAL
	radial.fill_from=Vector2(.5,.5)
	radial.fill_to=Vector2(.5,1)
	radial.gradient=Gradient.new()
	radial.gradient.colors=PackedColorArray([Color(1,1,1,.63),Color(1,1,1,.195),Color(1,1,1,0)])
	radial.gradient.offsets=PackedFloat32Array([0,.39,1])
	cloth=StandardMaterial3D.new()
	cloth.albedo_texture=radial
	cloth.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	cloth.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	cloth.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	cloth.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	drift=halo(game.spirit.spark,Vector3.ZERO,1.33,"ffdd85")
	for gem in game.gems: halo(gem[0],Vector3.ZERO,1.75,"ffca35")
	for rune in game.island.runes: halo(rune.light,Vector3.ZERO,3.6,"ff8f34")
	for pair in game.loom.towers: halo(pair[0],Vector3.ZERO,4.6,"7cf6ff")
	halo(game.hollow.geode,Vector3.ZERO,2.62,"965acc")
	halo(game.hollow.lens,Vector3.ZERO,3.06,"ff9924")
	for spout in game.hollow.jets: halo(spout,Vector3.ZERO,2.19,"44ffdf")
	halo(game.hollow.sapling,Vector3.UP*.57,1.8,"72d949")
	contact = shadow_pad(game.player)
	ripple=game.kit.part(game.player,"line",Vector3.UP*.117,Vector3.ONE,"ffca65",1)
	palette=game.island.environment.sky.sky_material
	for j in 32:
		var n=game.kit.part(self,"pebble",Vector3.ZERO,PETAL,["ffbd96","ff91a6","ffcc68","fff0a6"][j%4],1)
		fireflies.append(n)
	for j in 3:
		var ring=game.kit.part(self,"line",Vector3.ZERO,Vector3.ONE,Map.GOLD,1)
		ring.hide()
		circlets.append(ring)

func shadow_pad(parent):
	var pad = MeshInstance3D.new()
	pad.mesh = PlaneMesh.new()
	pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var surface = StandardMaterial3D.new()
	surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	surface.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	surface.albedo_texture = cloth.albedo_texture
	surface.albedo_color = Color(.08,.03,.16,.76)
	pad.material_override = surface
	parent.add_child(pad)
	return pad

func chime(pos,tint):
	var n=game.kit.node(self,pos)
	game.kit.part(n,"box",Vector3.ZERO,Vector3(.25,.25,.25),tint,1,Vector3(.59,0,PI/4))
	game.kit.part(n,"line",Vector3.ZERO,Vector3.ONE*.75,"ffe4ac",1,Vector3(PI/2,0,0))
	halo(n,Vector3.ZERO,2.88,tint)
	notes.append([n,pos,0.0])

func reset():
	for n in notes: n[0].queue_free()
	notes.clear()
	win_clock=0.0
	for ring in circlets: ring.hide()

func tick(dt):
	time+=dt
	var el = game.element
	drift.material_override.albedo_color=Color(Map.COLORS[el])
	drift.scale=Vector3.ONE*(1.24+.16*sin(time*4))
	var hero=game.player.position
	var air=game.spirit.position.y
	for entry in game.gems:
		var gem = entry[0]
		if gem.visible:
			gem.scale = Vector3.ONE*game.camera.collectible_scale(gem.position,hero)
	var water = Map.wet_feet(game.stage,hero)
	var center = Map.flat(hero)+Vector3.UP*(hero.y-1.4) if game.saga.active or game.saga.foyer.on else Map.CENTERS[game.stage]
	var q = hero-center
	var height_now = Map.relief(game.stage,q.x,q.z)
	var slope = Vector3(height_now-Map.relief(game.stage,q.x+.16,q.z),.16,height_now-Map.relief(game.stage,q.x,q.z+.16))
	contact.quaternion = Quaternion(Vector3.UP,slope.normalized())
	contact.position.y = .092 if absf(q.x)<2.45 else .066
	contact.visible = not water and game.hollow.riding==0 and (not game.saga.active or game.saga.over_ground) and not game.saga.foyer.on
	contact.scale = Vector3(1,.1,.84)*(.78-.1*air)
	ripple.visible=air>.02 or game.dash>0
	ripple.material_override=game.kit.material(Map.COLORS[el],1)
	ripple.scale=Vector3.ONE*(1.19+air*.23)
	for j in range(notes.size()-1,-1,-1):
		var item=notes[j]
		var n=item[0]
		item[2]+=dt
		var t=minf(1,item[2]/1.08)
		var destination=hero+Vector3.UP
		if game.chapter<4: destination=Map.exit_point(game.chapter)+Vector3.UP*1.92
		n.position=item[1].lerp(destination,t)+Vector3.UP*sin(t*PI)*2.37
		n.rotate_y(dt*6)
		if t==1:
			game.burst(n.position,Map.GOLD,12,1.85)
			n.queue_free()
			notes.remove_at(j)
	# A petal right in front of the lens would cover a whole face, so it thins out before it gets there.
	var lens = get_viewport().get_camera_3d()
	for j in fireflies.size():
		var n=fireflies[j]
		var life=fposmod(time*.16+j*.0317,1.0)
		n.position=center+Vector3(sin(j*2.48)*9+sin(life*5)+life*5-2,6.6-6.4*life,cos(j*5.42)*8.7)
		n.rotation=Vector3(time*2+j,time*1.56+j*5,time+j)
		var near = smoothstep(2.0,4.5,n.global_position.distance_to(lens.global_position)) if lens else 1.0
		n.scale=PETAL*maxf(.001,near*minf(1,minf(life,1-life)*9))
		n.visible=not game.low and near>0
	if game.saga.active or game.saga.foyer.on:
		game.saga.paint_sky(self)
		return
	# Blend the light of adjacent islands while crossing their bridge.
	var band = 0.0
	for i in 4: band += smoothstep(-Map.CENTERS[i].z+11.0,-Map.CENTERS[i+1].z-10.0,-hero.z)
	if game.saved_end: band += clampf(band-3,0,1)*smoothstep(0,2.4,win_clock)
	var forge = smoothstep(11,26,-hero.x)*smoothstep(-20,-14,hero.z)
	var height = smoothstep(1.5,7.4,hero.y)
	if absf(last_band-band)>.002 or absf(forge-last_forge)>.002 or (forge>0 and absf(height-last_height)>.002):
		var lo = int(band)
		var hi = mini(5,lo+1)
		var fraction = band-lo
		if last_band>=90:
			palette.set_shader_parameter("story",0.0)
			game.island.grade()
			game.island.sun.light_color = Color.WHITE
			game.island.sun.light_energy = 1.0
			game.island.sun.rotation_degrees = Vector3(-46,-38,0)
		palette.set_shader_parameter("horizon",Color(HAZE[lo]).lerp(Color(HAZE[hi]),fraction).lerp(Color("fc9974").lerp(Color("ffe3c5"),height),forge))
		palette.set_shader_parameter("zenith",Color(HIGH[lo]).lerp(Color(HIGH[hi]),fraction).lerp(Color("47336a").lerp(Color("6671bb"),height),forge))
		game.island.environment.ambient_light_color=Color(AMBIENCE[lo]).lerp(Color(AMBIENCE[hi]),fraction).lerp(Color("ffccc7").lerp(Color("ffe5e4"),height),forge)
		palette.set_shader_parameter("dusk",clampf(1-absf(4.0-band),0,1))
		last_band = band
		last_forge = forge
		last_height = height
	if game.mode=="won":
		win_clock+=dt
		for i in 3:
			var ring=circlets[i]
			ring.visible=true
			var t=fmod(win_clock+i*.58,1.74)/1.74
			ring.position=Map.CENTERS[4]+Vector3(0,6.35-t*6,-10)
			ring.scale=Vector3.ONE*(1+25*t)
