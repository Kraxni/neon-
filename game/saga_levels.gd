extends RefCounted
## The hours, laid out front to back. A cursor sits on the far edge of the last
## platform; each helper leaves a stated gap, so a jump is always a number.
const LOOKS = {
	-1:{"turf":"c98a72","trim":"6b3f5c","rock":"5a3d66","path":"e6bf92","stones":["8c5f78","a87684"],"leaf":["e38f6a","f2b46b"],"slab":"b97a63","weak":"9a7484","ghost":"a5d8e8","glow":"ffd27a","banner":"e86f6a","far":"clock"},
	0:{"turf":"8fd0a4","trim":"d78f8b","rock":"8d6f9e","path":"f7dcc4","stones":["b68cae","d3a5b3"],"leaf":["7cc79a","f5a8b4","ffd0a6"],"slab":"f0c3a8","weak":"c99aa6","ghost":"bfe9f2","glow":"ffe0a0","banner":"ff9d8a","far":"kettle"},
	1:{"turf":"74b062","trim":"c9713c","rock":"8c5a45","path":"f3dfb4","stones":["b06f52","cc9068"],"leaf":["8fbf45","e8b83c"],"slab":"e2a052","weak":"b98a58","ghost":"9fe6ee","glow":"fff0a0","banner":"e2553f","far":"gear"},
	2:{"turf":"6f9a76","trim":"8a4f3a","rock":"6d4a4a","path":"efd3b0","stones":["8a5a72","a8747c"],"leaf":["b98b3e","7d9a52"],"slab":"b3714a","weak":"a07a6c","ghost":"ffd9a0","glow":"ffc870","banner":"7f5aa0","far":"book"},
	3:{"turf":"5f8f8a","trim":"46507e","rock":"3f4368","path":"a9b8cc","stones":["59628c","6f7aa3"],"leaf":["5c9a86","7f8fc0"],"slab":"7886b0","weak":"6a6f8c","ghost":"c4e4ff","glow":"ffe67a","banner":"ffb347","far":"sail"},
	4:{"turf":"4a4a8c","trim":"b8874f","rock":"2a2456","path":"8d7cc4","stones":["443a78","5b4c94"],"leaf":["6f5fc0","a86fc0"],"slab":"5d4f9e","weak":"54497e","ghost":"a7a2ff","glow":"ffd98a","banner":"c86fd0","far":"star"},
	5:{"turf":"9d92d0","trim":"5a59a0","rock":"a99dd0","path":"d2c4ea","stones":["8f84bc","b3a8d8"],"leaf":["fff4e2","e8b8d0"],"slab":"e6dcf2","weak":"d8d3cb","ghost":"cfe0ff","glow":"ffe9b8","banner":"e2566c","far":"crane"},
	6:{"turf":"96608c","trim":"7a2f45","rock":"4a2440","path":"f0d9c2","stones":["7d3b52","9a5263"],"leaf":["d9808a","f0b48c"],"slab":"d8a48e","weak":"9d6f77","ghost":"ffd0c0","glow":"ffd27a","banner":"ff5c74","far":"clock"}}
const Gaps = preload("res://game/gaps.gd")
const Ride = preload("res://game/ride.gd")
const Pursuit = preload("res://game/pursuit.gd")
const Voyage = preload("res://game/voyage.gd")
const Moments = preload("res://game/moments.gd")
var w
var x = 0.0
var y = 0.0
var z = 0.0

func isle(gap,dy,r,dx=0.0):
	x += dx
	y += dy
	var c = z-gap-r
	z = c-r
	w.island(x,y,c,r)
	return Vector3(x,y,c)

func step(gap,dy,width,depth,dx=0.0,opts={}):
	x += dx
	y += dy
	var c = z-gap-depth*.5
	z = c-depth*.5
	w.slab(x,y,c,width,depth,opts)
	return Vector3(x,y,c)

func ring(gap,dy,r,id,waves,rank,opts={}):
	y += dy
	var c = z-gap-r
	z = c-r
	w.arena(id,x,y,c,r,waves,rank,opts)
	return Vector3(x,y,c)

func span(flag,length,width=3.2):
	w.bridge(flag,x,y,z+.3,z-length-.3,width)
	z -= length

func side(builder):
	# Optional ground: skipped by objectives and by the route test.
	w.optional = true
	builder.call()
	w.optional = false

# A crack in the hour: see gaps.gd.
func gap(index,px,py,pz): Gaps.new().open(self,index,px,py,pz)

# --- The big moments ------------------------------------------------------

# Something to climb into at the edge, and a long way to the next island.
func ride(id):
	var m = Moments.RIDES[id]
	var start = Vector3(x,y,z+1.1)
	var points = [start]
	var drop = m.drop
	if m.style in ["dream","rewind"]:
		# Out over the edge, straight down a well (or up it), and off at the end.
		var way = -1 if drop>0 else 1
		var tall = absf(drop)
		points += [start+Vector3(0,1.4,-3.5),start+Vector3(0,.6*way+.8,-7.2),start+Vector3(0,5.5*way,-9.4)]
		var n = ceili((tall-24)/12.0)
		for i in n: points.append(start+Vector3(2.0*sin(i*.7),way*(14+(tall-28)*i/n),-10.0+1.5*sin(i*.9)))
		points += [start+Vector3(0,way*(tall-9)+(0 if way<0 else 4),-10.6),start+Vector3(0,way*tall+(3.2 if way<0 else 4.6),-12.4),start+Vector3(0,way*tall+1.5,-15.4)]
		z = start.z-13.2
	else:
		var far = (m.rows if m.has("rows") else Moments.chart(m).size())*m.get("beat",9.0)+48
		var n = ceili(far/11.0)
		for i in range(1,n):
			var u = float(i)/n
			var e = smoothstep(0,.12,u)*(1-smoothstep(.86,1,u))
			points.append(start+Vector3(m.sway*sin(u*TAU*m.bends)*e,-drop*lerpf(u,smoothstep(0,1,u),.45)+(m.get("hump",1.6)*sin(u*TAU*m.bends*1.7+1)-(.6 if i==1 else 0.0))*e+.5*(1-u),-far*u))
		points.append(start+Vector3(0,-drop+1.3,-far))
		z = start.z-far+1.9
	y -= drop
	var one = Ride.new()
	one.name_ = m.title
	one.setup(w,m.style,id,points,Moments.chart(m),m)
	w.goal(id,start.x,start.y+2.0,start.z,m.goal,m.hint)

# Every step laid between chase() and close() belongs to what is coming.
func chase(id):
	var m = Moments.CHASES[id]
	var one = Pursuit.new()
	one.setup(w,m.kind,id,Vector3(x,y,z+1.4),m)
	w.goal(id,x,y+1.6,z-3,m.goal,m.hint)
	return one

# A deck that leaves with the fight on it and stops at the next island.
func ferry(id):
	var m = Moments.DECKS[id]
	var from = Vector3(x,y,z+1.6)
	# Far enough off that nobody mistakes it for a jump.
	var to = Vector3(x,y+m.rise,z-m.gap-5.4)
	w.optional = true
	var ring = w.arena(id,-170.0,y,to.z,m.radius,m.waves,m.rank,{"deck":m.deck})
	w.optional = false
	var one = Voyage.new()
	one.setup(w,m.kind,id,ring,from,to,m.text)
	w.route.append({"arena":ring})
	w.goal(id,from.x,from.y+2.0,from.z,m.goal,m.hint)
	return isle(m.gap,m.rise,5.4)

func build(world,index):
	w = world
	w.look = LOOKS[index]
	w.land = "Land"+("Hub" if index<0 else str(index))
	w.kit.learn("res://art/story/land_%s.glb"%("hub" if index<0 else str(index)),w.land)
	w.kit.learn("res://art/story/props.glb","Prop")
	if index>=0: w.kit.learn("res://art/story/rides.glb","Ride")
	match index:
		-1: hub()
		0: morning()
		1: noon()
		2: afternoon()
		3: storm()
		4: midnight()
		5: thirteenth()
		6: tower()

func hub():
	var done = w.saga.done
	w.island(0,0,0,12.5)
	w.spawn = w.O+Vector3(0,0,7.5)
	# A station floor: two rings of worn tiles round the clock, and a border.
	for band in [[7.3,30,.92,["d9a184","c4846e","e6bf92"]],[8.35,36,.86,["a8605a","b8736a"]],[11.55,64,.5,["6b3f5c","e6bf92"]]]:
		for i in band[1]:
			var a = TAU*(i+.5*(band[1]%4))/band[1]
			if band[0]<9 and absf(angle_difference(a,PI))<.1: continue
			w.put("Tile",w.O+Vector3(sin(a)*band[0],.006,cos(a)*band[0]),Vector3(TAU*band[0]/band[1]*.94,.7,band[2]),band[3][i%band[3].size()],a)
	w.lounge()
	for i in 7:
		var a = lerpf(-1.32,1.32,i/6.0)
		w.door(i,sin(a)*10.2,0,-cos(a)*10.2,a)
	w.shop(4.4,0,7.6)
	# While Tuesday is missing, only the Evening is left to mind the counter.
	if done!=5:
		w.person("bombazine",-7.6,0,4.2,1.2,"")
		w.person("nettle",7.6,0,4.0,-1.2,"")
		w.person("tock",6.0,0,7.0,-1.6,"")
	if done in [2,3] or done>6: w.person("almanac",-4.6,0,7.2,2.2,"")
	if done==5: w.person("vesper",6.0,0,7.0,-1.6,"")
	elif done>5: w.person("vesper",-2.6,0,-4.2,.3,"")
	if "gold" in w.saga.endings: w.person("morning",-.6,0,-4.6,-.3,"")
	side(func():
		w.slab(-14.6,0,6.4,4.0,3.4)
		w.slab(-19.0,0,6.4,3.6,3.0)
		w.arena("queue",-29.6,0,6.4,8.6,[[]],1,{"endless":true}))

func morning():
	var c = isle(0,0,7.0)
	w.spawn = w.O+c+Vector3(0,0,3.5)
	w.scene("prologue",c.x,c.y,c.z+3.5,3)
	w.scene("arrive1",c.x,c.y,c.z-2.5,2.6)
	w.coins(0,y,c.z,0,y,z+1,4)
	step(.8,0,3.6,3.2)
	step(1.7,.35,3.4,3.2,.8)
	c = isle(1.6,.35,6.4,-.8)
	w.coins(0,y-.35,z+14.6,0,y,z+12,3,1.0)
	w.person("nettle",c.x+2.8,c.y,c.z-1.6,-.6,"nettle1")
	w.scene("nettle1",c.x,c.y,c.z+2.4,3.4)
	for i in 3: w.crate(c.x-3+i*1.7,c.y,c.z-2.4-.5*(i%2),"crates")
	w.scene("nettle1b",c.x,c.y,c.z,9,"crates")
	w.goal("crates",c.x-1.3,c.y+1,c.z-2.4,"Dame Nettle’s lesson","blade")
	side(func(): 
		w.slab(-10.0,y+.6,c.z,3,3)
		w.letter(0,-10.0,y+.6,c.z))
	span("crates",4.0)
	c = ring(0,0,8.0,"husks1",[[[-3,-3,7,2],[3,-3,7,2],[0,-5,7,2],[0,-2,7,2]],[[-3,-4,0,2],[3,-4,0,2],[0,-6,1,2],[0,-2,7,2]]],0,{"intro":"husks1"})
	w.goal("husks1",c.x,c.y+1,c.z,"Clear the emptied hour","parry")
	step(1.6,.4,3.2,3.2,1.6)
	step(1.8,.7,3.0,3.0,-2.0)
	step(1.8,.7,3.0,3.0,2.0)
	w.coins(-.4,y-.7,z+7.5,1.6,y,z+1.5,5,.8)
	c = isle(1.6,.4,6.6,-1.6)
	w.lantern("dew",c.x+2.6,c.y,c.z+2.4)
	w.crystal("dewfire",c.x-4.0,c.y+1.7,c.z-2.2,0)
	w.crystal("dewfire",c.x+4.2,c.y+1.7,c.z-2.4,0)
	w.scene("tock_tease",c.x,c.y,c.z+1.2,2.6)
	w.goal("dewfire",c.x,c.y+2,c.z-2.4,"Wake the two crystals","fire")
	w.crate(c.x-4.4,c.y,c.z+2.6)
	w.crate(c.x-3.0,c.y,c.z+3.6)
	span("dewfire",4.6)
	c = isle(0,0,4.0)
	w.shroom(c.x,c.y,c.z-1.4,12.6)
	w.scene("mem1",c.x,c.y,c.z+2.4,2.6)
	w.goal("bounce",c.x,c.y+1.6,c.z-1.4,"Up you go","bounce")
	c = isle(1.4,2.7,5.0)
	w.flagpost("bounce",c.x,c.y,c.z,4.6)
	side(func():
		w.shroom(c.x+3.4,c.y,c.z,13.2)
		w.slab(c.x+7.6,c.y+2.9,c.z,3,3)
		w.letter(1,c.x+7.6,c.y+2.9,c.z)
		w.coins(c.x+6.8,c.y+2.9,c.z-1,c.x+8.4,c.y+2.9,c.z-1,3))
	w.scene("say_ride0",c.x,c.y,c.z-1.2,2.4,"bounce")
	ride("ride0")
	c = isle(0,0,5.4)
	w.lantern("saucer",c.x-2.8,c.y,c.z+.6)
	step(1.8,0,3.4,3.4,0,{"travel":Vector3(2.6,0,0),"period":5.0})
	step(1.8,.3,3.4,3.4,0,{"travel":Vector3(-2.6,0,0),"period":5.0,"phase":.25})
	w.coins(-1.5,y,z+1.7,1.5,y,z+1.7,3)
	c = isle(1.6,.2,4.6)
	w.lantern("toast",c.x-2.4,c.y,c.z+1.4)
	for i in 4:
		step(1.0 if i else 1.2,.2,2.5,2.5,[-.9,1.2,-1.2,.9][i],{"crumble":true})
	w.coins(0,y-.6,z+13,0,y,z+1,7,.4)
	c = ring(1.3,.2,8.4,"husks2",[[[-3,-3,0,2],[3,-3,0,2],[0,-5,1,2],[-4,1,7,2],[4,1,7,2]],[[0,-5,4,2],[-4,-2,7,2],[4,-2,7,2],[0,-2,7,2]],[[0,-5,8,2],[-4,-3,7,2],[4,-3,7,2]]],0)
	w.goal("husks2",c.x,c.y+1,c.z,"Clear the emptied hour","plunge")
	side(func():
		w.slab(c.x-11.6,c.y+.8,c.z,3,3)
		w.letter(2,c.x-11.6,c.y+.8,c.z))
	c = isle(1.4,.2,4.2)
	w.lantern("early",c.x-2.0,c.y,c.z+1.2)
	w.scene("say_late0",c.x,c.y,c.z,2.4)
	var run = chase("late0")
	for q in [[1.4,.2,0],[1.7,.3,.5],[1.8,.3,-.6],[2.2,.0,.3],[1.8,.5,.4],[2.4,-.2,-.6]]: step(q[0],q[1],3.4,4.4,q[2])
	w.coins(x,y,z+2,x,y,z+.6,2)
	step(2.0,.5,5.0,5.0,0,{"post":true})
	for q in [[1.8,.4,.5],[2.4,.4,-.5],[2.0,-.3,.6],[2.5,.3,-.6],[1.8,.5,.3],[2.4,.2,-.3],[2.2,.4,0]]: step(q[0],q[1],3.2,4.0,q[2])
	run.close()
	c = isle(1.8,.3,4.4)
	w.lantern("glove",c.x+2.2,c.y,c.z+1.0)
	gap(0,c.x-2.5,c.y,c.z-.4)
	c = ring(1.3,.2,9.4,"duel1",[[[0,-4,3,2,1]]],0,{"intro":"duel1","boss":"Dame Nettle","actor":"nettle","outro":"duel1b"})
	w.goal("duel1",c.x,c.y+1,c.z,"Dame Nettle’s examination","parry")
	c = isle(1.4,.2,6.0)
	w.person("bombazine",c.x-3.2,c.y,c.z-1.2,.9,"end1")
	w.finish(c.x,c.y,c.z-3.4)
	w.goal("done",c.x,c.y+2,c.z-3.4,"Step through six o’clock","")

func noon():
	var c = isle(0,0,7.0)
	w.spawn = w.O+c+Vector3(0,0,4)
	w.person("tock",c.x+2.6,c.y,c.z-.6,-.5,"arrive2")
	w.scene("arrive2",c.x,c.y,c.z+1.4,2.8)
	w.crate(-4.2,0,c.z-1)
	w.crate(-4.6,0,c.z+.6)
	w.weapon(1,c.x,c.y,c.z-3.6)
	c = isle(1.7,.3,6.0)
	w.spinner(c.x,c.y,c.z,4.2,1.35)
	w.coins(-3.4,c.y,c.z,3.4,c.y,c.z,5)
	step(1.5,.3,3.2,3.2)
	w.jet(x,y,z+1.6,1.0,3.6,0)
	step(1.6,.3,3.2,3.2)
	w.jet(x,y,z+1.6,1.0,3.6,.4)
	c = isle(1.4,.2,6.2)
	w.lantern("fig",c.x-3.2,c.y,c.z+2.4)
	gap(1,c.x+3.8,c.y,c.z+2.0)
	w.crystal("coolant",c.x-4.0,c.y+1.7,c.z-2,1)
	w.crystal("coolant",c.x,c.y+1.7,c.z-4.2,1)
	w.crystal("coolant",c.x+4.0,c.y+1.7,c.z-2,1)
	w.goal("coolant",c.x,c.y+2,c.z-2,"Cool the three crystals","water")
	side(func():
		w.slab(c.x+9.6,c.y+.5,c.z,3,3,{"travel":Vector3(0,1.0,0),"period":4.5})
		w.slab(c.x+13.6,c.y+1.4,c.z,3,3)
		w.letter(3,c.x+13.6,c.y+1.4,c.z))
	span("coolant",4.4)
	c = ring(0,0,8.6,"bombs2",[[[-3,-4,6,0],[3,-4,6,0],[0,-5,0,0],[0,-2,7,0]],[[0,-5,8,0],[-4,-3,6,0],[4,-3,6,0]],[[0,-6,12,1],[-3,-3,0,0],[3,-3,7,0]],[[-3,-4,9,0],[3,-4,0,0],[0,-6,1,0],[0,-3,6,0]],[[0,-5,9,0],[-4,-4,4,0],[-4,1,7,0],[4,1,7,0],[4,-4,7,0]]],1,{"intro":"bombs2"})
	w.goal("bombs2",c.x,c.y+1,c.z,"Clear the Fusewicks","swat")
	c = isle(1.4,.2,4.2)
	w.lantern("stamp",c.x-2.0,c.y,c.z+1.2)
	w.scene("say_hammer1",c.x,c.y,c.z,2.4)
	var run = chase("hammer1")
	var beats = [-1,-1,.0,-1,.45,-1,.1,-1,-1,.3,.75,-1,.15,-1,.6,-1]
	for i in beats.size():
		var opts = {"post":true} if i==8 else {}
		if beats[i]>=0: opts.stamp = beats[i]
		step([1.3,1.6,1.8][i%3],[.2,.3,-.1,.3][i%4],3.6 if i!=8 else 5.0,3.8,[.4,-.5,.3,-.2][i%4],opts)
	run.close()
	c = isle(1.6,.3,5.0)
	w.lantern("noonpress",c.x+2.4,c.y,c.z+1.2)
	step(1.6,.3,3.2,3.2,0,{"travel":Vector3(3.0,0,0),"period":4.6})
	step(1.7,.5,3.2,3.2,0,{"travel":Vector3(0,1.1,0),"period":4.2})
	w.coins(0,y-.5,z+5,0,y+.8,z+1.5,4)
	c = step(1.8,.7,15,14)
	w.lantern("press",c.x+6.2,c.y,c.z+4.8)
	w.slider("press1",c.x,c.y,c.z-.4,[".#x...","....##","......","......","..#...","..B.#."])
	w.goal("press1",c.x,c.y+1.6,c.z,"Slide the block onto the plate","slide")
	span("press1",4.0)
	c = isle(0,0,5.6)
	w.spinner(c.x,c.y,c.z,4.4,-1.6,2)
	w.coins(-3,c.y,c.z-1,3,c.y,c.z-1,4)
	for i in 3: step(1.2,.3,2.6,2.6,[1.4,-1.8,.4][i],{"crumble":true})
	c = step(1.3,.2,15,12)
	w.lantern("mirror",c.x-6.2,c.y,c.z+3.6)
	w.beam("mirrors2",c.x,c.y,c.z-.6,["./.../.",".......",".R.....","S....\\.","......."])
	w.goal("mirrors2",c.x,c.y+2,c.z,"Turn the mirrors to guide the light","mirror")
	side(func():
		w.slab(c.x-10.6,c.y+.8,c.z,2.8,2.8,{"crumble":true})
		w.slab(c.x-14.4,c.y+1.2,c.z,3,3)
		w.letter(4,c.x-14.4,c.y+1.2,c.z))
	span("mirrors2",4.0)
	c = isle(0,0,5.0)
	w.lantern("cart",c.x-2.4,c.y,c.z+1.2)
	w.scene("say_ride1",c.x,c.y,c.z-.6,2.6)
	ride("ride1")
	c = isle(0,0,5.4)
	w.lantern("spring",c.x+2.6,c.y,c.z+.6)
	step(.4,.3,3.4,3.4)
	w.jet(x,y,z+1.7,1.0,3.2,.2)
	step(1.5,.4,3.2,3.2,0,{"travel":Vector3(3.2,0,0),"period":4.0})
	step(1.6,.4,3.4,3.4)
	w.jet(x,y,z+1.7,1.0,3.2,.6)
	c = isle(1.4,.2,4.6)
	w.lantern("key",c.x+2.2,c.y,c.z+1.0)
	w.person("almanac",c.x+1.8,c.y,c.z-1.8,-.5,"tall2")
	w.scene("tall2",c.x,c.y,c.z+1.2,2.8)
	side(func():
		w.shroom(c.x-3.0,c.y,c.z-.4,13.0)
		w.slab(c.x-7.0,c.y+2.8,c.z-.4,3,3)
		w.letter(5,c.x-7.0,c.y+2.8,c.z-.4))
	c = ring(1.4,.2,10.5,"overwinder",[[[0,-5,3,0,1]]],1,{"intro":"boss2","boss":"The Overwinder"})
	w.goal("overwinder",c.x,c.y+1,c.z,"Stop the Overwinder","weak")
	c = isle(1.2,0,6.0)
	w.person("tock",c.x+2.8,c.y,c.z-.6,-.6,"end2")
	w.person("nettle",c.x-2.8,c.y,c.z-.6,.6,"end2")
	w.finish(c.x,c.y,c.z-3.4)
	w.goal("done",c.x,c.y+2,c.z-3.4,"Step through noon","")

func afternoon():
	var c = isle(0,0,7.0)
	w.spawn = w.O+c+Vector3(0,0,4)
	w.scene("arrive3",c.x,c.y,c.z+2.2,3)
	w.weapon(2,c.x-2.8,c.y,c.z-.8)
	w.shroom(c.x,c.y,c.z-4.6,12.4)
	w.coins(c.x,c.y+1.5,c.z-4.6,c.x,c.y+3.2,c.z-7.6,4,.6)
	c = isle(1.8,2.6,5.2)
	step(1.6,.3,3.0,3.0,-1.0,{"beat":4.4,"phase":0.0})
	step(1.4,.3,3.0,3.0,2.0,{"beat":4.4,"phase":.8})
	step(1.4,.3,3.0,3.0,-1.0,{"beat":4.4,"phase":.6})
	c = isle(1.4,.3,7.0)
	w.lantern("nap",c.x+4.2,c.y,c.z+2.4)
	w.scene("echo3",c.x,c.y,c.z+2.0,2.8)
	w.echo("lullaby",c.x,c.y,c.z-2.6,[3,4,5])
	w.goal("lullaby",c.x,c.y+2.4,c.z-3,"Sing the lullaby back","echo")
	side(func():
		w.shroom(c.x-5.2,c.y,c.z+1.4,13.0)
		w.slab(c.x-9.4,c.y+2.9,c.z+1.4,3,3)
		w.letter(6,c.x-9.4,c.y+2.9,c.z+1.4))
	span("lullaby",4.4)
	c = ring(0,0,8.6,"sleepers",[[[-3,-4,1,3],[3,-4,1,3],[0,-5,4,3],[0,-2,7,3]],[[0,-5,11,0],[-3,-3,0,3],[3,-3,0,3]],[[0,-6,10,3],[-3,-3,0,3],[3,-3,9,3]],[[-4,-2,5,3],[4,-2,5,3],[0,-4,6,3],[-3,1,7,3],[3,1,7,3]],[[0,-6,10,3],[-3,-4,9,3,"late"],[4,-4,4,3],[0,-2,7,3]]],2)
	w.goal("sleepers",c.x,c.y+1,c.z,"Wake the reading room","chord")
	c = isle(1.4,.2,4.2)
	w.lantern("overdue",c.x-2.0,c.y,c.z+1.2)
	w.scene("say_topple2",c.x,c.y,c.z,2.4)
	var run = chase("topple2")
	for q in [[1.4,.2,0],[1.6,.3,.4],[2.0,.3,-.5],[2.2,.2,.4],[1.8,-.2,.4],[2.4,.4,-.7]]: step(q[0],q[1],3.4,4.2,q[2])
	step(1.8,.4,5.0,5.0,.2,{"post":true})
	for q in [[2.2,.3,.4],[2.5,.0,-.5],[1.8,.6,.3],[2.4,.3,.3],[2.2,-.3,-.5],[2.6,.3,.3],[1.8,.4,-.2],[2.4,.3,0]]: step(q[0],q[1],3.2,3.9,q[2])
	run.close()
	c = isle(1.6,.3,4.6)
	w.lantern("returns",c.x+2.2,c.y,c.z+1.2)
	c = step(1.6,.3,12,13)
	w.scene("library3",c.x,c.y,c.z+3.6,4)
	w.lectern(c.x+3.6,c.y,c.z+3.2)
	w.lantern("index",c.x-3.6,c.y,c.z+3.8)
	w.shelves(c.x,c.y,c.z)
	w.crystal("shelf",c.x-4.4,c.y+1.7,c.z-3.6,2)
	w.crystal("shelf",c.x+4.4,c.y+1.7,c.z-3.6,2)
	w.crystal("shelf",c.x,c.y+4.6,c.z-5.4,2)
	w.goal("shelf",c.x,c.y+2.2,c.z-3.6,"Wake the reading lamps","nature")
	span("shelf",3.6)
	w.trace("dream",x,y,z-4.8,["....","....",".#..","...."])
	w.goal("dream",x,y+1.4,z-4.8,"Cross every tile exactly once","trace")
	z -= 9.2
	span("dream",3.6)
	c = isle(0,0,5.0)
	w.lantern("nine",c.x+2.4,c.y,c.z+1.4)
	w.scene("say_ride2",c.x,c.y,c.z-.4,2.6)
	ride("ride2")
	c = isle(0,0,5.0)
	w.lantern("page",c.x-2.4,c.y,c.z+1.6)
	gap(2,c.x+2.9,c.y,c.z+.4)
	w.shroom(c.x,c.y,c.z-2.8,12.8)
	w.scene("sketch3",c.x,c.y,c.z+1.6,2.6)
	c = isle(1.6,2.8,3.4,1.0)
	w.shroom(c.x,c.y,c.z-1.6,13.2)
	c = isle(1.6,3.0,3.4,-2.0)
	side(func():
		w.slab(c.x-6.0,c.y+.4,c.z,2.8,2.8,{"beat":4.4,"phase":0.0})
		w.slab(c.x-10.0,c.y+.8,c.z,3,3)
		w.letter(7,c.x-10.0,c.y+.8,c.z))
	for i in 4: step(1.3,.2,2.9,2.9,[1.6,-1.4,1.6,-.8][i],{"beat":4.4,"phase":[0.0,.78,.56,.34][i]})
	w.coins(0,y-.6,z+15,0,y,z+1,6,.5)
	c = isle(1.4,.2,5.0)
	w.lantern("late",c.x+2.4,c.y,c.z+1.6)
	side(func():
		w.crate(c.x-3.4,c.y,c.z)
		w.slab(c.x-7.8,c.y+.9,c.z,2.8,2.8)
		w.letter(8,c.x-7.8,c.y+.9,c.z))
	c = ring(1.4,.2,10.5,"hushkeeper",[[[0,-5,3,3,2]]],2,{"intro":"boss3","boss":"The Hushkeeper"})
	w.goal("hushkeeper",c.x,c.y+1,c.z,"Let the stories finish","weak")
	c = isle(1.2,0,6.0)
	w.person("nettle",c.x+2.9,c.y,c.z-.4,-.6,"end3")
	w.person("bombazine",c.x-3.1,c.y,c.z-.8,.7,"end3")
	w.finish(c.x,c.y,c.z-3.4)
	w.goal("done",c.x,c.y+2,c.z-3.4,"Step through half past three","")

func storm():
	var c = isle(0,0,7.0)
	w.spawn = w.O+c+Vector3(0,0,4)
	w.scene("arrive4",c.x,c.y,c.z+1.8,3)
	w.weapon(3,c.x,c.y,c.z-2.6)
	w.storm = [c.z-6,0.0,2.7]
	step(4.2,1.2,3.4,3.4)
	w.coins(0,.6,z+7.6,0,y,z+2,5,1.6)
	c = isle(3.8,1.0,5.0)
	w.updraft(c.x,c.y,z-2.4,1.9,8.0)
	w.goal("rise",c.x,c.y+1.5,z-2.4,"Ride the updraft","draft")
	c = isle(4.8,6.4,5.4)
	w.flagpost("rise",c.x,c.y,c.z,5.0)
	w.lantern("mast",c.x+2.6,c.y,c.z+1.6)
	gap(3,c.x-3.0,c.y,c.z+.6)
	side(func():
		w.slab(c.x-9.8,c.y+1.4,c.z,3,3)
		w.letter(9,c.x-9.8,c.y+1.4,c.z))
	w.orbiter(c.x,c.y+.3,z-6.2,3.2,3.3,6.4,0.0)
	w.orbiter(c.x,c.y+.3,z-6.2,3.2,3.3,6.4,.5)
	w.coins(-1.5,y+.3,z-6.2,1.5,y+.3,z-6.2,3)
	z -= 12.2
	c = ring(0,.3,8.8,"gulls",[[[-4,-3,5,2],[4,-3,5,2],[0,-5,6,2],[0,-2,7,2]],[[-4,-4,9,2],[4,-4,9,2],[0,-6,5,2]],[[0,-6,11,2],[-4,-3,8,2],[4,-3,12,2],[0,-2,6,2]],[[-5,-1,7,2],[5,-1,7,2],[-3,-5,7,2],[3,-5,7,2],[0,-6,5,2,"late"],[0,-3,0,2]]],3)
	w.goal("gulls",c.x,c.y+1,c.z,"Clear the evening traffic","switch")
	w.tube("post1",c.x,c.y,c.z-6.2,c.x,c.y+4.0,c.z-26.0,"gulls")
	w.goal("posted",c.x,c.y+1.6,c.z-6.2,"Post yourself","tube")
	y += 4.0
	z = c.z-20.5
	c = isle(0,0,5.5)
	w.flagpost("posted",c.x,c.y,c.z,5.0)
	w.lantern("post",c.x-2.8,c.y,c.z+1.2)
	w.person("bombazine",c.x+2.4,c.y,c.z-1.6,-.4,"bomb4")
	w.scene("bomb4",c.x,c.y,c.z,3.0)
	w.scene("say_ride3",c.x,c.y,c.z-2.4,2.2,"seen:bomb4")
	ride("ride3")
	c = isle(0,0,5.4)
	w.lantern("brolly",c.x+2.6,c.y,c.z+.8)
	step(3.6,.8,3.0,3.0,2.0)
	step(3.8,1.4,3.0,3.0,-4.0)
	step(3.8,1.0,3.0,3.0,2.0)
	w.coins(-2,y-1,z+8,0,y,z+2,5,1.2)
	side(func():
		w.updraft(x+4.4,y-1,z+1.5,1.7,7.0)
		w.slab(x+9.2,y+4.6,z+1.5,3,3)
		w.letter(10,x+9.2,y+4.6,z+1.5))
	c = isle(3.4,.6,7.0)
	w.lantern("rod",c.x+4.4,c.y,c.z+2.6)
	w.scene("mem4",c.x,c.y,c.z+3.4,2.8)
	w.crystal("rods",c.x-4.8,c.y+1.7,c.z+1.0,3,{"limit":13.0})
	w.crystal("rods",c.x+4.8,c.y+1.7,c.z-2.0,0,{"limit":13.0})
	w.crystal("rods",c.x,c.y+1.7,c.z-4.8,1,{"limit":13.0})
	w.goal("rods",c.x,c.y+2.4,c.z,"Light all three before they fade","timed")
	span("rods",4.2)
	c = step(0,0,13,12)
	w.beam("mirrors4",c.x,c.y,c.z-.4,["R..../..","........","../..\\..","..../...","S.\\.....","........"])
	w.goal("mirrors4",c.x,c.y+2,c.z,"Carry the light across","mirror")
	side(func():
		w.slab(c.x+11.4,c.y+1.0,c.z,3,3)
		w.letter(11,c.x+11.4,c.y+1.0,c.z))
	w.updraft(x,y-1.0,z-2.6,1.9,8.0,"mirrors4")
	c = isle(5.0,5.6,5.0)
	w.lantern("eye",c.x+2.4,c.y,c.z+1.4)
	w.scene("say_deck3",c.x,c.y,c.z+.4,2.8)
	c = ferry("deck3")
	w.lantern("terminus",c.x-2.6,c.y,c.z-.6)
	for i in 3: step([2.6,3.0,3.0][i],.5,2.8,2.8,[1.6,-2.6,1.0][i],{"crumble":true})
	c = ring(2.8,.4,10.5,"rushhour",[[[0,-5,3,2,3]]],3,{"intro":"boss4","boss":"Old Rush Hour"})
	w.goal("rushhour",c.x,c.y+1,c.z,"Clear the jam","weak")
	w.storm[1] = c.z+11.5
	c = isle(1.2,0,6.0)
	w.finish(c.x,c.y,c.z-3.0)
	w.goal("done",c.x,c.y+2,c.z-3.0,"Step through five o’clock","")

# Blank paper. The way ahead is drawn a moment before you need it.
func thirteenth():
	var c = isle(0,0,7.0)
	w.spawn = w.O+c+Vector3(0,0,4)
	w.person("vesper",c.x-2.4,c.y,c.z-.4,.5,"arrive6")
	w.scene("arrive6",c.x,c.y,c.z+1.6,3)
	for i in 5: step(1.5,.25,2.9,2.9,[1.2,-1.8,1.6,-1.4,.6][i],{"drawn":true})
	w.coins(0,y-1,z+17,0,y,z+1,7,.5)
	c = isle(1.5,.3,5.4)
	w.lantern("margin",c.x+2.8,c.y,c.z+1.8)
	gap(5,c.x-3.0,c.y,c.z+.4)
	side(func():
		w.slab(c.x-8.6,c.y+.5,c.z,2.8,2.8,{"drawn":true})
		w.slab(c.x-12.8,c.y+1.2,c.z,3,3)
		w.letter(15,c.x-12.8,c.y+1.2,c.z))
	c = isle(1.4,.2,6.4)
	w.person("nettle",c.x+1.8,c.y,c.z-1.4,-.5,"")
	w.person("shadow",c.x-1.8,c.y,c.z-1.4,.5,"")
	w.scene("nettle6",c.x,c.y,c.z+2.0,3.4)
	c = ring(1.4,.2,9.6,"shadow6",[[[-3,-3,7,1],[3,-3,7,3],[0,-5,9,2],[-4,0,5,0],[4,0,5,2]],[[0,-6,8,3],[-4,-3,12,1],[4,-3,1,0],[0,-5,11,2]],[[-4,-4,9,0,"late"],[4,-4,9,1],[0,-6,10,3],[-3,1,7,2],[3,1,7,2]]],3,{"intro":"shadow6"})
	w.goal("shadow6",c.x,c.y+1,c.z,"Put them down gently","switch")
	c = isle(1.4,.2,4.4)
	w.lantern("smudge",c.x-2.2,c.y,c.z+1.2)
	w.scene("say_rub5",c.x,c.y,c.z,2.4)
	var run = chase("rub5")
	for i in 7: step([1.4,1.8,2.1][i%3],.2,3.4,4.0,[1.6,-2.2,1.4,-1.0][i%4])
	step(1.6,.3,5.0,4.8,0,{"post":true})
	for i in 8: step([1.8,2.2,2.4][i%3],.2,3.2,3.8,[-1.8,2.4,-2.0,1.6][i%4])
	run.close()
	c = isle(1.6,.2,4.6)
	w.lantern("indelible",c.x+2.2,c.y,c.z+1.0)
	for i in 3: step(1.5,.45,2.9,2.9,[-1.8,2.2,-1.6][i],{"drawn":true,"crumble":i==1})
	c = isle(1.5,.3,7.0)
	w.lantern("resting",c.x-4.0,c.y,c.z+2.6)
	w.person("tock",c.x+3.2,c.y,c.z+.4,-.6,"")
	w.scene("tock6",c.x,c.y,c.z+2.6,3.2)
	w.crystal("unwind",c.x-4.6,c.y+1.7,c.z-1.6,2)
	w.crystal("unwind",c.x,c.y+1.7,c.z-5.0,3)
	w.crystal("unwind",c.x+4.6,c.y+1.7,c.z-1.8,0)
	w.goal("unwind",c.x,c.y+2.2,c.z-2,"Give the bridge its colours back","switch")
	side(func():
		w.shroom(c.x+5.4,c.y,c.z+2.2,13.2)
		w.slab(c.x+9.8,c.y+2.9,c.z+2.2,3,3)
		w.letter(16,c.x+9.8,c.y+2.9,c.z+2.2))
	span("unwind",4.4)
	c = isle(0,0,4.8)
	w.scene("hold6",c.x,c.y,c.z+1.6,3.0)
	w.goal("held",c.x,c.y+1.6,c.z-4.0,"Hold the minute, then cross","hold")
	step(1.6,.2,3.2,3.2,0,{"travel":Vector3(3.6,0,0),"period":1.5})
	step(1.6,.2,3.2,3.2,0,{"travel":Vector3(-3.6,0,0),"period":1.3})
	c = isle(1.6,.2,4.6)
	w.lantern("breath",c.x+2.2,c.y,c.z+1.0)
	c = step(1.4,.2,15,14)
	w.slider("file6",c.x,c.y,c.z-.6,["#.....","......","....#.","......","x...##","##...B"])
	w.goal("file6",c.x,c.y+1.6,c.z,"File it somewhere it will be found","slide")
	span("file6",4.0)
	c = isle(0,0,6.0)
	w.person("bombazine",c.x+2.2,c.y,c.z-1.0,-.4,"bomb6")
	w.scene("bomb6",c.x,c.y,c.z+1.6,3.2)
	side(func():
		w.slab(c.x-9.0,c.y+.6,c.z,2.8,2.8,{"drawn":true,"travel":Vector3(0,1.2,0),"period":4.4})
		w.slab(c.x-13.2,c.y+1.8,c.z,3,3)
		w.letter(17,c.x-13.2,c.y+1.8,c.z))
	w.trace("signature",x,y,z-4.8,["....", "...#", "....", "#..."])
	w.goal("signature",x,y+1.4,z-4.8,"Sign the page in one line","trace")
	z -= 9.2
	span("signature",3.6)
	c = isle(0,0,4.6)
	w.lantern("fold",c.x-2.2,c.y,c.z+1.0)
	w.scene("say_ride5",c.x,c.y,c.z-.8,2.2)
	ride("ride5")
	c = isle(0,0,5.0)
	w.lantern("fullstop",c.x+2.4,c.y,c.z+.8)
	for i in 4: step(1.5,.35,2.9,2.9,[1.6,-2.0,2.0,-1.2][i],{"drawn":true,"travel":Vector3([0,1.4,0,-1.4][i],0,0),"period":3.8})
	w.coins(0,y-1,z+15,0,y,z+1,6,.5)
	c = ring(1.6,.3,11.0,"unfiled",[[[0,-6,3,3,1]]],3,{"intro":"boss6","boss":"The Unfiled"})
	w.goal("unfiled",c.x,c.y+1,c.z,"Let the lost days rest","weak")
	c = isle(1.3,0,6.0)
	w.finish(c.x,c.y,c.z-3.0)
	w.goal("done",c.x,c.y+2,c.z-3.0,"Climb to the calendar tower","")

# Up through the machinery of the week, with a friend at every gate.
func tower():
	var c = isle(0,0,7.0)
	w.spawn = w.O+c+Vector3(0,0,4)
	w.person("almanac",c.x,c.y,c.z-3.6,0,"")
	w.scene("arrive7",c.x,c.y,c.z+1.4,2.8)
	step(1.6,.5,3.2,3.2,0,{"travel":Vector3(3.0,0,0),"period":3.6})
	step(1.6,.7,3.2,3.2)
	w.jet(x,y,z+1.6,1.0,3.0,.3)
	step(1.6,.5,3.2,3.2,0,{"travel":Vector3(0,1.3,0),"period":3.4})
	c = isle(1.6,.8,5.0)
	w.lantern("monday",c.x+2.6,c.y,c.z+1.4)
	gap(6,c.x-2.8,c.y,c.z+.2)
	c = ring(1.4,.2,9.6,"noon7",[[[-3,-4,9,0],[3,-4,9,1],[0,-6,1,2],[0,-2,7,3]],[[0,-6,8,2],[-5,-2,5,3],[5,-2,5,1],[-3,1,7,0],[3,1,7,0]],[[0,-6,11,3],[-4,-4,8,0,"late"],[4,-4,12,1],[0,-3,6,2]]],3)
	w.goal("noon7",c.x,c.y+1,c.z,"Take the noon gate","chord")
	c = isle(1.4,.2,5.6)
	w.person("nettle",c.x+2.4,c.y,c.z-.8,-.5,"")
	w.scene("gate7",c.x,c.y,c.z+1.6,3.2)
	side(func():
		w.updraft(c.x-4.0,c.y-1,c.z,1.6,7.0)
		w.slab(c.x-8.6,c.y+4.2,c.z,3,3)
		w.letter(18,c.x-8.6,c.y+4.2,c.z))
	w.lantern("rope",c.x-2.6,c.y,c.z+1.6)
	w.scene("say_lift6",c.x,c.y,c.z-2.2,1.9,"seen:gate7")
	c = ferry("lift6")
	w.lantern("landing",c.x-2.6,c.y,c.z-.6)
	for i in 4: step([1.6,2.4,2.4,2.4][i],.7,2.9,2.9,[-1.4,2.4,-2.4,1.4][i],{"beat":4.4,"phase":[0.0,.78,.56,.34][i]})
	w.coins(0,y-2,z+15,0,y,z+1,6,.6)
	c = isle(2.2,.5,6.2)
	w.lantern("gearbox",c.x+3.2,c.y,c.z+2.0)
	w.spinner(c.x,c.y,c.z-1.0,4.2,2.1,2)
	c = step(1.4,.3,15,12)
	w.beam("gears7b",c.x,c.y,c.z-.4,["S../....","........","...../.R","./......",".../.\\..","/......."])
	w.goal("gears7b",c.x,c.y+2,c.z,"Show the gears some light","mirror")
	side(func():
		w.slab(c.x+11.2,c.y+.9,c.z,3,3)
		w.letter(19,c.x+11.2,c.y+.9,c.z))
	span("gears7b",4.0)
	c = isle(0,0,5.4)
	w.person("tock",c.x-2.2,c.y,c.z-.6,.5,"")
	w.scene("gears7",c.x,c.y,c.z+1.4,3.2)
	step(1.6,.4,3.2,3.2,0,{"travel":Vector3(3.8,0,0),"period":1.4})
	step(1.6,.4,3.2,3.2,0,{"travel":Vector3(-3.8,0,0),"period":1.2})
	c = isle(1.6,.4,6.6)
	w.lantern("nightshift",c.x+3.6,c.y,c.z+2.4)
	w.echo("lastsong",c.x,c.y,c.z-2.4,[4,5,6,7])
	w.goal("lastsong",c.x,c.y+2.4,c.z-3,"Play all of Tuesday back","echo")
	w.tube("post7b",c.x,c.y,c.z-5.0,c.x,c.y+5.0,c.z-25.0,"lastsong")
	y += 5.0
	z = c.z-19.5
	c = isle(0,0,5.5)
	w.person("bombazine",c.x+2.4,c.y,c.z-1.2,-.4,"")
	w.scene("post7",c.x,c.y,c.z+.6,3.4)
	w.lantern("desk",c.x-2.8,c.y,c.z+1.2)
	side(func():
		w.slab(c.x-9.0,c.y+.9,c.z,2.8,2.8,{"crumble":true})
		w.slab(c.x-13.2,c.y+1.8,c.z,3,3)
		w.letter(20,c.x-13.2,c.y+1.8,c.z))
	w.scene("say_ride6",c.x,c.y,c.z-2.0,2.2,"seen:post7")
	ride("ride6")
	c = isle(0,0,5.4)
	w.lantern("ceiling",c.x+2.6,c.y,c.z+.8)
	for i in 3: step(1.6,.6,2.9,2.9,[1.8,-2.4,1.0][i],{"crumble":true})
	c = isle(1.5,.4,5.0)
	w.lantern("saturday",c.x+2.4,c.y,c.z+1.2)
	c = ring(1.4,.3,12.5,"almanac",[[[0,-6,3,3,2]]],3,{"intro":"boss7","finale":true,"boss":"Miss Almanac","actor":"almanac","outro":"fall7"})
	w.goal("almanac",c.x,c.y+1,c.z,"It was always personal","weak")
	w.great_clock(c.x,c.y-1,c.z-19)

func midnight():
	var c = isle(0,0,7.0)
	w.spawn = w.O+c+Vector3(0,0,4)
	w.person("vesper",c.x,c.y,c.z-3.4,0,"arrive5")
	w.scene("arrive5",c.x,c.y,c.z+1.4,2.8)
	for i in 4: step([1.6,2.6,2.6,2.6][i],.7,2.9,2.9,[-1.4,2.6,-2.6,1.4][i],{"beat":4.4,"phase":[0.0,.78,.56,.34][i]})
	w.coins(0,y-2,z+16,0,y,z+1,6,.6)
	c = isle(2.4,.5,6.0)
	w.lantern("eleven",c.x+3.0,c.y,c.z+2.0)
	w.spinner(c.x,c.y,c.z-1.2,3.9,1.9,2)
	side(func():
		w.slab(c.x-9.6,c.y+1.4,c.z,3,3)
		w.letter(12,c.x-9.6,c.y+1.4,c.z))
	c = ring(1.6,.3,9.0,"shadows",[[[-4,-3,0,0],[4,-3,9,1],[0,-5,5,2],[0,-2,6,3]],[[-4,-4,8,0],[4,-4,12,1],[0,-6,11,3],[0,-2,7,2]],[[-5,-2,5,3],[5,-2,5,2],[-3,-5,9,1],[3,-5,9,0],[0,-3,6,0]],[[-4,-3,0,1,"late"],[4,-3,8,2],[0,-6,10,3],[0,-1,7,0],[-2,-1,7,3],[2,-1,7,2]]],3)
	w.goal("shadows",c.x,c.y+1,c.z,"Clear the shadows","chord")
	c = isle(1.4,.2,4.4)
	w.lantern("switch",c.x-2.2,c.y,c.z+1.2)
	w.scene("say_night4",c.x,c.y,c.z,2.4)
	var run = chase("night4")
	for i in 9: step([1.0,1.4,1.2][i%3],1.05,3.4,3.4,[1.3,-1.6,1.8,-1.4][i%4],{"crumble":true} if i in [5,7] else {})
	step(1.2,.9,4.8,4.4,0,{"post":true})
	for i in 10: step([1.2,1.6,1.3][i%3],1.1,3.2,3.2,[-1.5,1.8,-1.8,1.4][i%4],{"crumble":true} if i in [3,6,8] else {})
	run.close()
	c = isle(1.4,.8,4.6)
	w.lantern("candle",c.x+2.2,c.y,c.z+1.0)
	c = step(1.6,.4,15,14)
	w.lantern("vault",c.x+6.2,c.y,c.z+4.6)
	w.person("nettle",c.x-6.0,c.y,c.z+4.8,.8,"mid5")
	w.scene("mid5",c.x,c.y,c.z+5.2,4)
	w.slider("vault5",c.x,c.y,c.z-1.0,[".#....","#.....","x.....","..##..","#..B..",".#...."])
	w.goal("vault5",c.x,c.y+1.6,c.z,"Open the vault of minutes","slide")
	span("vault5",4.0)
	c = isle(0,0,5.0)
	w.updraft(c.x,c.y,z-2.4,1.9,8.0)
	c = isle(4.8,6.2,6.6)
	w.lantern("stars",c.x+3.6,c.y,c.z+2.4)
	w.echo("nocturne",c.x,c.y,c.z-2.4,[4,5,6])
	w.goal("nocturne",c.x,c.y+2.4,c.z-3,"Play the nocturne back","echo")
	side(func():
		w.shroom(c.x-5.0,c.y,c.z+1.6,13.2)
		w.slab(c.x-9.4,c.y+3.0,c.z+1.6,3,3)
		w.letter(13,c.x-9.4,c.y+3.0,c.z+1.6))
	span("nocturne",3.6)
	w.trace("constellation",x,y,z-4.8,[".....",".#...","...#.","....."])
	w.goal("constellation",x,y+1.4,z-4.8,"Draw the constellation","trace")
	z -= 9.2
	span("constellation",3.6)
	c = isle(0,0,4.4)
	w.lantern("hands",c.x+2.2,c.y,c.z+1.2)
	gap(4,c.x-2.5,c.y,c.z+.2)
	w.scene("say_ride4",c.x,c.y,c.z-1.6,2.2)
	ride("ride4")
	c = isle(0,0,5.0)
	w.lantern("banister",c.x+2.4,c.y,c.z+.8)
	w.orbiter(c.x,c.y+.4,z-6.4,3.2,3.4,5.6,0.0)
	w.orbiter(c.x,c.y+.4,z-6.4,3.2,3.4,5.6,.5)
	z -= 12.4
	y += .5
	c = isle(0,0,4.6)
	w.lantern("last",c.x-2.4,c.y,c.z+1.0)
	side(func():
		w.slab(c.x+8.0,c.y+1.2,c.z,2.8,2.8,{"crumble":true})
		w.slab(c.x+12.4,c.y+2.0,c.z,3,3)
		w.letter(14,c.x+12.4,c.y+2.0,c.z))
	c = ring(1.4,.3,12.5,"evening",[[[0,-6,2,2,4]]],3,{"intro":"boss5","finale":true,"boss":"The Evening","actor":"vesper","outro":"ending"})
	w.goal("evening",c.x,c.y+1,c.z,"Let the day end","weak")
	w.great_clock(c.x,c.y-1,c.z-19)
