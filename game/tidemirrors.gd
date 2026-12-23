extends RefCounted
## The archive was built as a physical light table. Cell indices count west
## to east on the near row, then west to east on the far row.
const CENTER = Vector3(192,0,-35)
const POOL = Vector3(1.25,2,-36)
const LANDING = Vector3(-1.39,0,10.72)
const FERRY = Vector3(0,0,12.96)
const GUIDE = Vector3(3.17,0,8.87)
const SOURCE = Vector2(0,8.32)
const WEST = 6
const EAST = 7
const NORTH = 8
const CLOSED = -1
const LOCATIONS = [
	Vector2(-5,4),Vector2(0,4),Vector2(5,4),
	Vector2(-5,-4),Vector2(0,-4),Vector2(5,-4),
	Vector2(-11,-4),Vector2(11,-4),Vector2(0,-12.52)]
# North, east, south and west neighbors. A reflected ray can pass through
# the same mirror twice, so track incident directions, not just positions.
const LINKS = [[3,1,-1,-1],[4,2,-1,0],[5,-1,-1,1],
	[-1,4,0,WEST],[NORTH,5,1,3],[-1,EAST,2,4]]
const MOVE = [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]
const REFLECT = [[0,1,2,3],[1,0,3,2],[3,2,1,0]]
const DEFAULT = [0,2,0,0,2,0]
const COUNT = 729
var facets = DEFAULT.duplicate()
var path = []
var length = 0.
var endpoint = CLOSED
var memories = 0
var visited = false
var pearl = false

static func height(z):
	return 1.32*clampf((-z-8.6)/3.,0.,1.)

static func point(v):
	return Vector3(v.x,height(v.y),v.y)

static func position_at(i):
	return point(LOCATIONS[i])

static func ground(p,unlocked,props):
	var local = p-CENTER
	local.y = .0
	for j in 2:
		local=local.limit_length(14.37)
		if not unlocked: local.z=maxf(-8.04,local.z)
		for block in props:
			var gap = local-block[0]
			gap.y=0
			var radius = block[1]+.32
			if gap.length_squared()<radius*radius:
				local += (gap.normalized() if gap.length_squared()>.0001 else Vector3.BACK)*(radius-gap.length())
	local.y = height(local.z)
	return CENTER+local

func encode():
	var packed = 0
	for i in range(5,-1,-1): packed=packed*3+facets[i]
	return packed

func restore(packed,flags):
	visited = (flags&1)!=0
	memories = ((flags>>1)&3) if visited else 0
	pearl = memories==3 and (flags&8)!=0
	if packed<0 or packed>=COUNT or not visited:
		facets=DEFAULT.duplicate()
	else:
		for i in 6:
			facets[i]=packed%3
			packed=floori(packed/3.0)
	trace()

func encode_flags():
	return int(visited)|(memories<<1)|(int(pearl)<<3)

func turn(index,element):
	if index<0 or index>5 or not element in [0,1] or pearl: return false
	facets[index]=posmod(facets[index]+(1 if element==0 else -1),3)
	trace()
	return true

func trace():
	path=[SOURCE]
	var at=1
	var direction=0
	var seen=0
	endpoint=CLOSED
	while at>=0:
		var p=LOCATIONS[at]
		path.append(p)
		if at>=WEST:
			endpoint=at
			break
		var flag=1<<(4*at+direction)
		if seen&flag: break
		seen|=flag
		direction=REFLECT[facets[at]][direction]
		at=LINKS[at][direction]
		if at==CLOSED: path.append(p+MOVE[direction]*3.12)

	length=0.
	for j in range(1,path.size()): length+=point(path[j-1]).distance_to(point(path[j]))

func settle():
	if endpoint in [WEST,EAST]:
		var bit = 1<<(endpoint-WEST)
		if (memories&bit)==0:
			memories|=bit
			return endpoint
	return CLOSED

func open():
	return pearl or (memories==3 and endpoint==NORTH)

func claim():
	if not open() or pearl: return false
	pearl=true
	return true
