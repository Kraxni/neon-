extends Node3D
## Echoes left on the ground by the three sentries and the Keeper's phase changes.
const RED = "ff475c"
const LAVA = "ff9d4d"
var kit
var game
var rings = []
var rain = []
var volleys = []

func setup(world):
	game=world
	kit=world.kit

func reset():
	for entry in rings+rain:
		entry.node.queue_free()
	rings.clear()
	rain.clear()
	volleys.clear()

func ring(at):
	var n=kit.node(self,at+Vector3.UP*.18)
	for j in 3:
		var diameter=2.0-j*.045
		kit.part(n,"line",Vector3.UP*(.09*j),Vector3(diameter,1.5,diameter),RED if j!=1 else LAVA,1)
	n.scale=Vector3(.13,1,.13)
	rings.append({"node":n,"age":0.0,"hit":false})

func rain_at(point,delay):
	var n=kit.node(self,point)
	kit.part(n,"line",Vector3.UP*.134,Vector3(3.42,1,3.42),RED,1)
	var clock=kit.part(n,"hoop",Vector3.UP*.132,Vector3(.01,.32,.01),LAVA,1)
	var shard=kit.part(n,"needle",Vector3.UP*4,Vector3(.68,1.6,.68),RED,1,Vector3(PI,0,0))
	rain.append({"node":n,"age":-delay,"clock":clock,"shard":shard})
	n.hide()

func fan(at,dir):
	for j in 3:
		volleys.append({"pos":at,"dir":dir,"delay":.24*j,"row":j})

func tick(dt):
	for i in range(rings.size()-1,-1,-1):
		var entry=rings[i]
		entry.age+=dt
		var radius=entry.age*6.1+.22
		var n=entry.node
		n.scale=Vector3(radius,1,radius)
		var d=game.player.position.distance_to(n.position)
		if not entry.hit and absf(d-radius)<.48 and game.spirit.position.y<.45:
			game.hurt_player()
			entry.hit=true
		if radius>19.6:
			n.queue_free()
			rings.remove_at(i)
	for i in range(rain.size()-1,-1,-1):
		var r=rain[i]
		r.age+=dt
		if r.age<0: continue
		r.node.show()
		var diameter=maxf(.04,r.age*3.39)
		r.clock.scale=Vector3(diameter,.55,diameter)
		r.shard.position.y=4.65-3.88*pow(r.age,3)
		r.shard.rotation.y+=dt*5
		if r.age>=1:
			var p=r.node.position
			if p.distance_to(game.player.position)<1.78: game.hurt_player()
			game.burst(p,RED,15,3.7)
			game.sound.cue("hit",.77,-12)
			r.node.queue_free()
			rain.remove_at(i)
	for i in range(volleys.size()-1,-1,-1):
		var v=volleys[i]
		v.delay-=dt
		if v.delay>0: continue
		for j in range(-2,3):
			var angle=j*.28+(v.row-1)*.17
			game.hostile_shot(v.pos,v.dir.rotated(Vector3.UP,angle),false)
		volleys.remove_at(i)
