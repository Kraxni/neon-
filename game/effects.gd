extends Node3D
## Billboard halos share a radial texture; their mesh still participates in depth testing.
var light
var cloth
var drift
var notes = []
var fireflies = []
var game
var ripple
var time = 0.0
var circlets = []
var win_clock = 0.0
var palette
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
	ripple=game.kit.part(game.player,"line",Vector3.UP*.117,Vector3.ONE,"ffca65",1)
	palette=game.island.environment.sky.sky_material
	for j in 32:
		var n=game.kit.part(self,"pebble",Vector3.ZERO,Vector3(.024,.09,.145),["ffbd96","ff91a6","ffcc68","fff0a6"][j%4],1)
		fireflies.append(n)
	for j in 3:
		var ring=game.kit.part(self,"line",Vector3.ZERO,Vector3.ONE,Map.GOLD,1)
		ring.hide()
		circlets.append(ring)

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
	for j in fireflies.size():
		var n=fireflies[j]
		var life=fposmod(time*.16+j*.0317,1.0)
		var center=Map.CENTERS[game.stage]
		n.position=center+Vector3(sin(j*2.48)*9+sin(life*5)+life*5-2,6.6-6.4*life,cos(j*5.42)*8.7)
		n.rotation=Vector3(time*2+j,time*1.56+j*5,time+j)
		n.visible=not game.low
	var shade=clampf((-hero.z-114)/31,0,1) if not game.saved_end else 0.0
	var ambient=Color("bac3ff").lerp(Color("a098f2"),shade)
	game.island.environment.ambient_light_color=ambient
	palette.set_shader_parameter("dusk",shade)
	if game.mode=="won":
		win_clock+=dt
		for i in 3:
			var ring=circlets[i]
			ring.visible=true
			var t=fmod(win_clock+i*.58,1.74)/1.74
			ring.position=Map.CENTERS[4]+Vector3(0,6.35-t*6,-10)
			ring.scale=Vector3.ONE*(1+25*t)
