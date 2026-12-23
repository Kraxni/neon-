extends RefCounted

const CENTERS = [Vector3(0,0,0),Vector3(-5,2,-35),Vector3(3,3,-72),Vector3(-4,5,-110),Vector3(1,7,-149)]
const RADII = [12.0,12.0,13.0,13.0,15.0]
const PLACES = ["Lantern Rise","The Copper Baths","Orchard of Glass","Kitewatch","The Silent Belfry"]
const ELEMENTS = ["Fire","Water","Nature","Wind"]
const COLORS = ["ff8052","54dcff","a8ed60","d2afff"]
const GOLD = "ffda83"
const WIDTH = 2.4
const HOSTS = [
	[Vector3(-4,0,-1),Vector3(4,0,-4)],
	[Vector3(5,0,2),Vector3(-5,0,-3)],
	[Vector3(-6,0,1),Vector3(5,0,3),Vector3(2,0,-6)],
	[Vector3(-5,0,-4),Vector3(5,0,-4),Vector3(0,0,2)]
]
# Each stanza names a target and the element that sets it ringing.
const SCORES = [[[0,0],[1,0]],[[0,1],[1,1],[1,0]],[[0,1],[0,2],[1,2],[2,2]],[[2,0],[0,3],[1,3],[2,3]]]
const VERSES = [
	["Kindle the west lantern","Kindle the east lantern"],
	["Cool the bronze bell","Cool the cracked bell","Temper it in flame"],
	["Water the sleeping root","Call forth its shoots","Wake the second bud","Bloom the crown"],
	["Light the sky kiln","Fill the west sail","Fill the east sail","Lift the last ember"]
]
const STORY = [
	"The sky ray is lost. Light the lanterns to guide her home.",
	"Rain once tuned these bells. The last one needs a little heat.",
	"Under the glass, a seed still remembers the sun.",
	"One spark and a little wind can lift an entire island.",
	"The keeper swallowed her final note. Sing it free."
]

# Story arenas are flat discs registered at run time. They follow the five
# islands in the index, so the same enemies and hazards fight on either.
const STORY_BASE = 5
static var arenas = []

static func center(i):
	return CENTERS[i] if i<STORY_BASE else arenas[i-STORY_BASE].center

static func radius(i):
	return RADII[i] if i<STORY_BASE else arenas[i-STORY_BASE].radius

static func rank(i):
	return i if i<STORY_BASE else arenas[i-STORY_BASE].rank

static func flat(v):
	return Vector3(v.x,0,v.z)

static func forward(i):
	return flat(CENTERS[i+1]-CENTERS[i]).normalized()

static func exit_point(i):
	return CENTERS[i]+forward(i)*(RADII[i]-1.7)

static func landing(i):
	if i == 0: return Vector3(0,0,6.5)
	return CENTERS[i]-forward(i-1)*(RADII[i]-3.5)

static func path(i):
	var start = CENTERS[i]+forward(i)*(RADII[i]-0.92)
	var end = CENTERS[i+1]-forward(i)*(RADII[i+1]-0.92)
	return [start,end]

# The optional observatories are reached by narrow paths of floating glass.
const SIDE_RAD = 6.35
static func side(i):
	return Vector3.RIGHT if i==2 else Vector3.LEFT

static func observatory(i):
	return CENTERS[i]+side(i)*26+Vector3(0,1.8,2.6)

static func branch(i):
	var d = side(i)
	return [CENTERS[i]+d*(RADII[i]-1.62)+Vector3.BACK*2.6, observatory(i)-d*(SIDE_RAD-1)]

const HAVEN = Vector3(25,1.5,3.7)
const DOCK = Vector3(10,0,3.7)
const PIER = HAVEN-Vector3.RIGHT*5.7
const GARDEN_RADIUS = 6.5

static func garden_path(t):
	return DOCK.lerp(PIER,clampf(t,0,1))

# Walkable relief and rendered terrain use this same heightfield. Bridge ends
# and the central arcade stay level so the existing paths meet their decks.
static func stream_x(z:float) -> float:
	return 5.8+sin(z*.61)*.8+sin(z*.29)*.49

static func relief(i:int,x:float,z:float) -> float:
	if i>=4 or absf(x)<1.45: return 0.0
	var edge = RADII[i]-sqrt(x*x+z*z)
	if edge<=.65: return 0.0
	var gain = smoothstep(.65,3.4,edge)*smoothstep(1.45,4.65,absf(x))
	var undulation = .37+.23*sin(x*.74+z*.24+i*1.42)+.21*cos(z*.71-x*.31)
	var h = gain*undulation
	if i==0:
		var creek = absf(x-stream_x(z))
		var wet = 1-smoothstep(8.7,10.1,absf(z))
		h = lerpf(h,-.156,(1-smoothstep(.66,1.4,creek))*wet)
		if absf(z-DOCK.z)<2.0 and absf(x)>8: h *= 1-smoothstep(8,10,absf(x))
	if i==1:
		h *= smoothstep(3.4,4.15,Vector2(absf(x)-6.25,z+1).length())
	return h

static func on_land(i:int,p:Vector3) -> Vector3:
	if i>=STORY_BASE: return p
	var q = p-CENTERS[i]
	return p+Vector3.UP*relief(i,q.x,q.z)

static func wet_feet(i:int,p:Vector3) -> bool:
	if i>1: return false
	var q = p-CENTERS[i]
	if i==0: return absf(q.z)<9.2 and absf(q.x-stream_x(q.z))<.85
	if i==1: return Vector2(absf(q.x)-6.25,q.z+1).length()<2.94
	return false
