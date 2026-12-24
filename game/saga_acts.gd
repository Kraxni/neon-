extends RefCounted
## Ground rules and second acts. A cursor sits on the far edge of the last
## platform; each helper leaves a stated gap, so a jump is always a number.
## Below the helpers, every hour gets the act built on its own trick of the
## floor: shown once in safety, then made difficult, then turned round.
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
	var from = w.plats.size()
	var home = w.route.filter(func(r): return r.has("plat")).back()
	builder.call()
	var ground = w.plats.slice(from).filter(func(q): return not q.get("prop",false))
	if home and ground: w.spurs.append({"home":home.plat,"plats":ground})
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

# --- Tricks of the floor: see tricks.gd -----------------------------------

func pans(gap,dy,dx=0.0,across=1.5,shift=0.0,size=3.3):
	step(gap,dy,size,size,dx,{"trick":"pan"})
	var near = w.plats.back()
	step(across,0,size,size,shift,{"trick":"pan"})
	w.tricks.couple(near,w.plats.back())

func belt(gap,dy,width,length,flow,dx=0.0): return step(gap,dy,width,length,dx,{"trick":"belt","flow":flow})

func page(gap,dy,face,dx=0.0,size=3.1): return step(gap,dy,size,size,dx,{"trick":"page","face":face})

# Rises by dy after `gap`, and the cursor goes up with it.
func balloon(gap,climb,dx=0.0,size=3.5):
	var c = step(gap,0,size,size,dx,{"trick":"balloon","climb":climb})
	x += climb.x
	y += climb.y
	z += climb.z
	return c

func star(gap,dy,id,dx=0.0,size=3.0): return step(gap,dy,size,size,dx,{"trick":"star","star":id})

func hue(gap,dy,school,dx=0.0,size=3.2): return step(gap,dy,size,size,dx,{"trick":"hue","school":school})

func rest(gap,dy,r,id,side_=1,dx=0.0):
	var c = isle(gap,dy,r,dx)
	w.lantern(id,c.x+side_*(r-2.4),c.y,c.z+r*.28)
	return c

# --- Six: somebody left the scales out ------------------------------------

func kitchen():
	var c = rest(1.4,.2,5.2,"scales",1)
	w.scene("say_scales0",c.x,c.y,c.z,2.6)
	pans(1.5,0)
	w.coins(x,y,z+7.4,x,y,z+1.4,5,.4)
	c = isle(1.5,.2,3.6)
	w.crate(c.x+2.0,c.y,c.z)
	pans(1.5,.2,-1.0,1.6,1.8)
	pans(1.6,.2,.6,1.7,-1.8)
	w.coins(x+1.8,y,z+8.4,x,y,z+1.4,5,.4)
	c = isle(1.5,.2,4.8,.4)
	w.flagpost("weighed",c.x,c.y,c.z,4.4)
	w.goal("weighed",c.x,c.y+1.8,c.z,"Cross the kitchen scales","pan")
	side(func():
		w.slab(c.x-7.4,c.y+.6,c.z,2.8,2.8)
		w.shroom(c.x-7.4,c.y+.6,c.z,13.4)
		w.slab(c.x-11.4,c.y+3.6,c.z,3,3)
		w.letter(21,c.x-11.4,c.y+3.6,c.z))
	c = ring(1.3,.2,8.2,"toast0",[[[0,-5,13,2]],[[-4,-3,13,2],[3,-4,7,2],[4,-1,7,2]],[[0,-6,13,2],[-4,-2,0,2],[4,-2,0,2],[0,-3,7,2]]],0)
	w.goal("toast0",c.x,c.y+1,c.z,"Turn off the toasters","reload")
	c = rest(1.4,.2,4.4,"crumbs",-1)
	w.scene("say_tiles0",c.x,c.y,c.z,2.4)
	step(1.0,0,3.4,3.0)
	w.trace("tiles0",x,y,z-3.6,["....","..#.","...."])
	w.goal("tiles0",x,y+1.4,z-3.6,"Butter every tile once","trace")
	z -= 7.0
	span("tiles0",3.6)
	c = isle(0,0,4.0)
	for i in 3: step(1.2,.25,2.6,2.6,[1.0,-1.8,.8][i],{"crumble":true})
	w.coins(x,y-.5,z+9,x,y,z+1.2,5,.5)
	c = step(1.3,.2,14,13)
	w.lantern("tray",c.x+5.8,c.y,c.z+4.6)
	w.scene("say_tray0",c.x,c.y,c.z+5.0,3.4)
	w.slider("tray0",c.x,c.y,c.z-.4,["....##","...B..","#.....",".x#...",".#....","......"])
	w.goal("tray0",c.x,c.y+1.6,c.z,"Slide the sugar bowl home","slide")
	span("tray0",4.0)
	c = isle(0,0,3.8)
	pans(1.5,.2,0,1.6,0)
	step(1.7,.3,3.3,3.3,0,{"travel":Vector3(2.4,0,0),"period":5.0})
	c = isle(1.7,.2,4.2)
	w.lantern("marmalade",c.x-2.0,c.y,c.z+1.0)
	c = ring(1.3,.2,8.6,"brunch0",[[[-3,-4,13,2],[3,-4,13,2],[0,-6,7,2]],[[0,-5,8,2],[-4,-3,1,2],[4,-3,1,2]],[[-4,-4,13,2],[4,-4,13,2],[0,-6,0,2],[-3,0,7,2],[3,0,7,2]]],0)
	w.goal("brunch0",c.x,c.y+1,c.z,"Clear the table","plunge")

# --- Noon: the bottling plant ---------------------------------------------

func plant():
	var c = rest(1.5,.2,5.2,"belts",-1)
	w.scene("say_belts1",c.x,c.y,c.z,2.6)
	belt(1.4,.1,3.6,9.0,Vector3(0,0,-3.2))
	w.coins(x,y,z+8,x,y,z+1,5)
	belt(1.8,.3,3.6,8.0,Vector3(0,0,3.4))
	w.jet(x,y,z+4.0,.9,3.4,0)
	c = isle(1.6,.2,3.6)
	w.crate(c.x-2.0,c.y,c.z)
	belt(1.5,.2,5.2,3.4,Vector3(3.2,0,0),-.4)
	belt(1.6,.2,5.2,3.4,Vector3(-3.2,0,0),.8)
	belt(1.6,.2,5.2,3.4,Vector3(3.2,0,0),-.8)
	w.coins(x+.4,y-.4,z+13,x,y,z+1,6,.3)
	c = isle(1.6,.2,4.8,.4)
	w.flagpost("bottled",c.x,c.y,c.z,4.4)
	w.goal("bottled",c.x,c.y+1.8,c.z,"Cross the bottling plant","belt")
	side(func():
		w.slab(c.x+8.4,c.y+.5,c.z,5.0,2.8,{"trick":"belt","flow":Vector3(-3.0,0,0)})
		w.slab(c.x+14.0,c.y+1.0,c.z,3,3)
		w.letter(22,c.x+14.0,c.y+1.0,c.z))
	c = ring(1.4,.2,8.8,"boiler1",[[[0,-5,14,0],[-4,-2,7,0],[4,-2,7,0]],[[-4,-4,14,0],[4,-4,14,2],[0,-5,1,0]],[[0,-6,14,0],[-4,-2,13,0],[4,-2,9,0],[0,-3,6,0]]],1)
	w.goal("boiler1",c.x,c.y+1,c.z,"Let off the steam","putout")
	c = rest(1.4,.2,4.4,"corks",1)
	c = step(1.4,.3,16,14)
	w.lantern("crates1",c.x-6.8,c.y,c.z+5.0)
	w.scene("say_bottles1",c.x,c.y,c.z+5.4,3.4)
	w.slider("bottles1",c.x,c.y,c.z-.4,["x...#..","....#B.",".#....x","...#...",".#..B..",".#....."])
	w.goal("bottles1",c.x,c.y+1.6,c.z,"Two bottles, two plates","slide")
	span("bottles1",4.0)
	c = isle(0,0,3.8)
	belt(1.5,.2,3.6,12.0,Vector3(0,0,3.6))
	w.jet(x-.8,y,z+8.6,.8,3.2,0)
	w.jet(x+.8,y,z+5.0,.8,3.2,.35)
	w.jet(x-.8,y,z+1.8,.8,3.2,.7)
	belt(1.7,.3,8.4,6.4,Vector3(0,0,-2.6))
	w.spinner(x,y,z+3.2,3.4,1.5)
	c = rest(1.7,.2,4.4,"labels",-1)
	c = ring(1.4,.2,9.0,"shift1",[[[-4,-3,14,0],[4,-3,14,2],[0,-5,7,0],[0,-2,7,0]],[[0,-6,8,0],[-4,-2,13,0],[4,-2,6,0]],[[0,-6,11,0],[-4,-3,14,0],[4,-3,1,0],[0,-2,6,0]],[[-4,-4,14,0],[4,-4,14,2,"late"],[0,-6,12,0],[-3,0,7,0],[3,0,7,0]]],1)
	w.goal("shift1",c.x,c.y+1,c.z,"Close the night shift","chord")

# --- Half past three: the chapter nobody finished -------------------------

func chapter():
	var c = rest(1.4,.2,5.2,"leaf",1)
	w.scene("say_pages2",c.x,c.y,c.z,2.6)
	for i in 4: page(1.3,.2,(i+1)%2,[.8,-1.4,1.4,-.8][i])
	w.coins(x,y-.6,z+16,x,y,z+1.4,7,.6)
	c = isle(1.4,.2,3.6)
	w.crate(c.x+2.0,c.y,c.z)
	# A firm step in the middle: hop on the spot if the wrong side is up.
	page(1.3,.2,0,-.8)
	page(1.4,.2,1,1.6)
	step(1.3,.2,3.0,3.0,-.8)
	page(1.3,.2,0,1.0)
	page(1.4,.2,1,-1.8)
	page(1.4,.2,0,.8)
	w.coins(x,y-.8,z+24,x,y,z+1.4,9,.4)
	c = isle(1.4,.2,4.8)
	w.flagpost("leafed",c.x,c.y,c.z,4.4)
	w.goal("leafed",c.x,c.y+1.8,c.z,"Turn the pages by jumping","page")
	side(func():
		w.slab(c.x-7.8,c.y+.4,c.z,3.0,3.0,{"trick":"page","face":1})
		w.slab(c.x-12.0,c.y+.8,c.z,3.0,3.0,{"trick":"page","face":0})
		w.slab(c.x-16.2,c.y+1.2,c.z,3,3)
		w.letter(23,c.x-16.2,c.y+1.2,c.z))
	c = ring(1.4,.2,8.8,"margin2",[[[-3,-4,15,3],[3,-4,7,3],[0,-6,7,3]],[[-4,-3,15,3],[4,-3,15,0],[0,-5,1,3]],[[0,-5,15,3],[-4,-2,4,3],[4,-2,9,3],[0,-6,10,3]],[[-4,-4,15,3],[4,-4,15,3],[0,-6,8,3]]],2)
	w.goal("margin2",c.x,c.y+1,c.z,"Find the bookworms","worm")
	c = rest(1.4,.2,4.4,"footnote",-1)
	w.scene("say_worm2",c.x,c.y,c.z,2.4)
	c = step(1.4,.3,15,12)
	w.beam("reading2",c.x,c.y,c.z-.4,["...\\./.","../....","S../...","../..R.","......."])
	w.goal("reading2",c.x,c.y+2,c.z,"Light the last page","mirror")
	span("reading2",4.0)
	c = isle(0,0,3.8)
	page(1.4,.2,1,1.0)
	page(1.4,.3,0,-1.6)
	c = isle(1.5,.3,5.2,.6)
	w.spinner(c.x,c.y,c.z,3.6,1.6)
	w.coins(c.x-2.6,c.y,c.z,c.x+2.6,c.y,c.z,4)
	for i in 4: page(1.4,.2,(i+1)%2,[1.6,-2.0,2.0,-1.6][i],2.9)
	c = rest(1.4,.2,4.4,"spine",1)
	c = ring(1.4,.2,9.2,"stacks2",[[[-4,-3,15,3],[4,-3,15,3],[0,-5,11,0]],[[0,-6,8,3],[-4,-1,1,3],[4,-1,1,3],[0,-3,15,3]],[[-4,-4,15,3],[4,-4,15,3],[0,-6,12,3],[0,-2,5,3]],[[0,-5,15,3,"late"],[-4,-3,4,3],[4,-3,9,3],[0,-1,7,3],[2,-1,7,3]]],2)
	w.goal("stacks2",c.x,c.y+1,c.z,"Shush the stacks","chord")

# --- Five: the regatta ----------------------------------------------------

func regatta():
	var c = rest(2.6,.4,5.4,"regatta",-1)
	w.scene("say_balloon3",c.x,c.y,c.z,2.6)
	balloon(2.2,Vector3(0,4.2,0))
	w.coins(x,y-3.4,z+1.8,x,y+.6,z+1.8,4)
	c = isle(2.2,.4,3.8)
	w.crate(c.x+2.0,c.y,c.z)
	balloon(2.4,Vector3(3.2,2.4,-5.0),-1.6)
	balloon(2.8,Vector3(-3.6,2.8,-4.0),1.2)
	w.coins(x+3,y-2,z+7,x,y+.6,z+1.8,5)
	c = isle(2.6,.4,5.0,1.0)
	w.flagpost("aloft",c.x,c.y,c.z,4.6)
	w.goal("aloft",c.x,c.y+1.8,c.z,"Let the balloons do the climbing","balloon")
	side(func():
		w.slab(c.x+8.6,c.y+.2,c.z,3.2,3.2,{"trick":"balloon","climb":Vector3(1.6,4.6,0)})
		w.slab(c.x+15.2,c.y+5.2,c.z,3,3)
		w.letter(24,c.x+15.2,c.y+5.2,c.z))
	c = ring(2.4,.3,9.2,"vane3",[[[0,-5,16,2]],[[-4,-3,16,2],[4,-3,5,2],[0,-5,7,2]],[[0,-6,16,2],[-5,-2,16,0],[4,-3,11,2],[0,-2,6,2]]],3)
	w.goal("vane3",c.x,c.y+1,c.z,"Turn the weathercocks round","cock")
	c = rest(1.6,.2,4.6,"bunting",1)
	step(1.6,.2,3.2,3.0)
	w.trace("hopscotch3",x,y,z-5.8,[".....","..#..","..#.#",".....","...#."])
	w.goal("hopscotch3",x,y+1.4,z-5.8,"Hopscotch, all the way to supper","trace")
	z -= 11.4
	span("hopscotch3",3.6)
	c = isle(0,0,4.6)
	w.scene("say_home3",c.x,c.y,c.z,2.6)
	balloon(2.6,Vector3(0,3.0,-6.0))
	w.jet(x,y-1.4,z-3.0,1.0,3.4,.2)
	step(2.8,.4,3.0,3.0,1.6)
	balloon(2.8,Vector3(-4.0,3.4,-3.0),1.0)
	step(3.0,.6,3.0,3.0,1.0,{"crumble":true})
	c = rest(2.8,.4,4.6,"harbour",-1,1.0)
	c = ring(2.0,.3,9.6,"gale3",[[[-4,-3,16,2],[4,-3,16,2],[0,-5,12,2]],[[0,-6,8,2],[-5,-2,5,2],[5,-2,5,3],[0,-3,14,0]],[[-4,-4,16,2],[4,-4,16,3],[0,-6,10,2],[-3,0,7,2],[3,0,7,2]],[[0,-6,16,2,"late"],[-4,-3,13,0],[4,-3,13,2],[0,-2,9,2]]],3)
	w.goal("gale3",c.x,c.y+1,c.z,"Finish the race","switch")

# --- Nearly midnight: the observatory -------------------------------------

func observatory():
	var c = rest(1.6,.3,5.6,"observatory",1)
	w.scene("say_stars4",c.x,c.y,c.z,2.8)
	w.tricks.lamp("dipper",c.x-2.4,c.y+1.7,c.z-2.6,8.0)
	for i in 3: star(1.8,.3,"dipper",[1.2,-2.0,1.4][i])
	w.coins(x,y-.6,z+13,x,y,z+1.4,6,.5)
	c = isle(1.8,.3,4.2)
	w.tricks.lamp("swan",c.x+2.2,c.y+1.7,c.z-1.8,8.5)
	for i in 5: star([1.8,2.4,2.6,2.6,2.4][i],.8,"swan",[-1.4,2.4,-2.4,2.2,-1.2][i],2.9)
	w.coins(x,y-2.6,z+22,x,y,z+1.4,8,.6)
	c = isle(2.2,.5,5.0)
	w.flagpost("charted",c.x,c.y,c.z,4.6)
	w.goal("charted",c.x,c.y+1.8,c.z,"Cross while the star is lit","star")
	side(func():
		w.tricks.lamp("lost",c.x+3.2,c.y+1.7,c.z+1.8,6.0)
		w.slab(c.x+9.0,c.y+.8,c.z,2.8,2.8,{"trick":"star","star":"lost"})
		w.slab(c.x+13.6,c.y+1.8,c.z,2.8,2.8,{"trick":"star","star":"lost"})
		w.slab(c.x+18.2,c.y+2.8,c.z,3,3)
		w.letter(25,c.x+18.2,c.y+2.8,c.z))
	c = ring(1.8,.3,9.2,"dark4",[[[0,-5,17,0]],[[-4,-3,17,0],[4,-3,17,1],[0,-5,1,2]],[[0,-6,17,2],[-4,-2,9,0],[4,-2,8,1],[0,-3,7,3]]],3)
	w.goal("dark4",c.x,c.y+1,c.z,"Leave a candle on","snuffer")
	c = rest(1.5,.3,4.6,"wick",-1)
	w.scene("say_dark4",c.x,c.y,c.z,2.6)
	c = step(1.6,.4,16,14)
	w.slider("drawers4",c.x,c.y,c.z-.4,[".....#.","....#..","......#","xB##...","..#.B..",".#...x."])
	w.goal("drawers4",c.x,c.y+1.6,c.z,"Put the stars away for the night","slide")
	span("drawers4",4.0)
	c = isle(0,0,4.6)
	w.lantern("almanack",c.x+2.4,c.y,c.z+1.0)
	w.tricks.lamp("comet",c.x-2.2,c.y+1.7,c.z-2.0,9.5)
	star(1.8,.6,"comet",1.2)
	step(2.0,.6,2.9,2.9,-2.0,{"beat":4.4,"phase":0.0})
	star(2.2,.6,"comet",2.2)
	star(2.4,.8,"comet",-2.4)
	step(2.2,.6,2.9,2.9,1.6,{"crumble":true})
	star(2.4,.8,"comet",-.8)
	w.coins(x,y-2.4,z+24,x,y,z+1.4,8,.6)
	c = rest(2.0,.4,4.8,"dome",1,.2)
	c = ring(1.6,.3,9.6,"vigil4",[[[-4,-3,17,0],[4,-3,17,1],[0,-5,11,2]],[[-4,-4,8,0],[4,-4,16,1],[0,-6,10,3]],[[-4,-3,17,1],[4,-3,17,2],[0,-6,12,3],[0,-2,5,0]],[[0,-5,17,0,"late"],[-4,-3,9,1],[4,-3,15,2],[-3,1,7,3],[3,1,7,0]]],3)
	w.goal("vigil4",c.x,c.y+1,c.z,"Keep the last watch","chord")
	return c

# --- Thirteen: the paint cupboard -----------------------------------------

func cupboard():
	var c = rest(1.5,.2,5.4,"palette",-1)
	w.scene("say_paint5",c.x,c.y,c.z,2.8)
	hue(1.6,.2,0,1.0)
	hue(1.6,.2,0,-1.4)
	step(1.5,.2,3.0,3.0,.8)
	hue(1.6,.2,1,-1.2)
	hue(1.6,.2,2,1.6)
	w.coins(x,y-.8,z+21,x,y,z+1.4,8,.4)
	c = isle(1.6,.2,3.8)
	w.crate(c.x-2.0,c.y,c.z)
	for i in 5: hue(1.7,.25,[3,0,2,1,3][i],[1.2,-1.8,1.8,-1.8,1.0][i])
	w.coins(x,y-1.0,z+22,x,y,z+1.4,8,.6)
	c = isle(1.6,.2,5.0)
	w.flagpost("tinted",c.x,c.y,c.z,4.6)
	w.goal("tinted",c.x,c.y+1.8,c.z,"Wear the colour you stand on","hue")
	side(func():
		w.slab(c.x-8.4,c.y+.4,c.z,2.8,2.8,{"trick":"hue","school":2})
		w.slab(c.x-12.8,c.y+.9,c.z,2.8,2.8,{"trick":"hue","school":0})
		w.slab(c.x-17.2,c.y+1.4,c.z,3,3)
		w.letter(26,c.x-17.2,c.y+1.4,c.z))
	c = ring(1.6,.2,9.2,"paper5",[[[0,-5,18,2]],[[-4,-3,18,0],[4,-3,18,1],[0,-5,1,3]],[[0,-6,18,3],[-4,-2,17,0],[4,-2,9,2],[0,-3,7,1]]],3)
	w.goal("paper5",c.x,c.y+1,c.z,"Fold the paper dolls away","doll")
	c = rest(1.5,.2,4.6,"scissors",1)
	w.scene("say_doll5",c.x,c.y,c.z,2.6)
	c = step(1.5,.3,16,13)
	w.beam("prism5",c.x,c.y,c.z-.4,[".\\...\\/.","./..../.","S....\\\\R","........","....\\...","........"])
	w.goal("prism5",c.x,c.y+2,c.z,"Give the page some light","mirror")
	span("prism5",4.0)
	c = isle(0,0,6.0)
	w.lantern("inkwell",c.x-3.4,c.y,c.z+2.4)
	w.crystal("primer",c.x-4.0,c.y+1.7,c.z-.6,0,{"limit":15.0})
	w.crystal("primer",c.x+4.0,c.y+1.7,c.z+.6,1,{"limit":15.0})
	w.crystal("primer",c.x-2.6,c.y+1.7,c.z-4.0,2,{"limit":15.0})
	w.crystal("primer",c.x+2.8,c.y+1.7,c.z-4.0,3,{"limit":15.0})
	w.goal("primer",c.x,c.y+2.2,c.z-2,"All four, before the paint dries","dry")
	span("primer",3.8)
	c = isle(0,0,3.8)
	for i in 6: hue(1.8,.3,[0,1,2,3,1,0][i],[1.6,-2.0,2.0,-2.0,2.0,-1.0][i],3.0)
	w.coins(x,y-1.4,z+27,x,y,z+1.4,9,.6)
	c = rest(1.7,.2,4.6,"varnish",-1)
	c = ring(1.5,.2,9.6,"fold5",[[[-4,-3,18,0],[4,-3,18,2],[0,-5,10,1]],[[0,-6,8,3],[-4,-2,15,2],[4,-2,16,0]],[[-4,-4,18,1],[4,-4,18,3],[0,-6,12,0],[0,-2,11,2]],[[0,-5,18,0,"late"],[-4,-3,18,2],[4,-3,9,1],[-3,1,7,3],[3,1,7,2]]],3)
	w.goal("fold5",c.x,c.y+1,c.z,"Smooth out the creases","switch")

# --- The tower: a floor for every day but one ------------------------------

func week():
	var c = rest(1.6,.4,5.6,"weekdays",-1)
	w.scene("say_week6",c.x,c.y,c.z,2.8)
	# Monday, weighed.
	pans(1.7,.2,.8,1.8,-1.6)
	pans(1.9,.2,1.2,1.9,-1.2)
	c = ring(1.7,.3,9.2,"tempo6",[[[0,-5,19,2],[-3,-3,7,0],[3,-3,7,1]],[[0,-6,19,0],[-4,-3,9,1],[4,-3,18,3]],[[-4,-4,19,1],[4,-4,19,3],[0,-6,14,0],[0,-2,1,2]]],3)
	w.goal("tempo6",c.x,c.y+1,c.z,"Stop the metronomes","tempo")
	# Tuesday, which nobody has drawn.
	c = rest(1.6,.3,5.0,"blank",1)
	w.scene("say_blank6",c.x,c.y,c.z,2.8)
	for i in 6: step(1.7,.25,2.9,2.9,[1.4,-2.0,1.8,-1.6,1.8,-1.4][i],{"drawn":true})
	w.coins(x,y-1.4,z+27,x,y,z+1.4,9,.5)
	c = isle(1.6,.3,4.6)
	# Wednesday, on its way to work.
	belt(1.8,.2,3.6,10.0,Vector3(0,0,4.0))
	w.jet(x-.7,y,z+7.0,.8,3.0,.1)
	w.jet(x+.7,y,z+3.0,.8,3.0,.55)
	belt(1.9,.3,5.2,3.4,Vector3(3.6,0,0),-.6)
	belt(1.9,.3,5.2,3.4,Vector3(-3.6,0,0),.8)
	c = rest(1.8,.3,4.8,"wednesday",-1)
	w.flagpost("midweek",c.x,c.y,c.z,4.4)
	w.goal("midweek",c.x,c.y+1.8,c.z,"Climb through the week","")
	side(func():
		w.slab(c.x+8.6,c.y+.4,c.z,3.2,3.2,{"trick":"balloon","climb":Vector3(1.4,5.0,0)})
		w.slab(c.x+15.0,c.y+5.6,c.z,3,3)
		w.letter(27,c.x+15.0,c.y+5.6,c.z))
	c = step(1.6,.3,16,14)
	w.slider("sorting6",c.x,c.y,c.z-.4,["x...#..",".#..B..","..#.#..",".......",".#...B.","x....#."])
	w.goal("sorting6",c.x,c.y+1.6,c.z,"Sort the week’s post","slide")
	span("sorting6",4.0)
	# Thursday turns over, Friday floats off early.
	c = rest(0,0,4.8,"thursday",1)
	for i in 4: page(1.7,.3,(i+1)%2,[1.6,-2.0,2.0,-1.4][i],3.0)
	c = isle(1.7,.3,4.0)
	balloon(2.4,Vector3(0,4.4,-3.0),1.0)
	balloon(2.6,Vector3(3.0,3.0,-4.0),-2.0)
	c = rest(2.4,.4,5.0,"friday",-1,-1.0)
	w.scene("say_friday6",c.x,c.y,c.z,2.8)
	w.trace("diary6",x,y,z-6.0,["......","##....","..##..","......","......"])
	w.goal("diary6",x,y+1.4,z-6.0,"Fill in every day once","trace")
	z -= 11.6
	span("diary6",3.6)
	c = isle(0,0,4.8)
	w.lantern("encore",c.x+2.4,c.y,c.z+1.0)
	w.tricks.lamp("weekend",c.x-2.4,c.y+1.7,c.z-2.0,9.0)
	star(1.8,.4,"weekend",1.4)
	hue(1.8,.4,0,-2.0)
	star(2.0,.4,"weekend",2.0)
	hue(1.8,.4,2,-1.8)
	star(2.0,.4,"weekend",1.2)
	w.coins(x,y-1.4,z+22,x,y,z+1.4,8,.6)
	c = rest(1.8,.3,4.8,"parade",-1)
	c = ring(1.6,.3,10.4,"parade6",[[[-4,-3,13,2],[4,-3,14,0],[0,-6,7,1]],[[-4,-3,15,3],[4,-3,16,2],[0,-6,11,0]],[[-4,-3,17,0],[4,-3,18,1],[0,-6,10,3]],[[0,-6,19,2,"late"],[-5,-2,13,0],[5,-2,18,3],[-3,-5,8,1],[3,1,7,2]]],3)
	w.goal("parade6",c.x,c.y+1,c.z,"One of each, please","chord")
