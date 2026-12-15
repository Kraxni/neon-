extends RefCounted
## Cinderhollow is west of the first island. The coast, lift destinations
## and channels are authored once for collision, interaction and scenery.
const DOCK = Vector3(-10,0,3.82)
const RAMP = Vector3(-10.77,0,3.82)
const PIER = Vector3(-19.86,-1.44,3.82)
const LANDING = Vector3(-21.36,-1.44,3.82)
const CALDERA = Vector3(-29.35,-1.44,3.82)
const ROCK = Vector3(-48,1.12,3.82)
const AERIE = Vector3(-53,7.4,-9.22)
const FOOT = Vector3(-39.08,-1.44,3.82)
const TIP = Vector3(-43.72,1.12,3.82)
const RADII = [10.38,4.93,5.93]
const CENTERS = [CALDERA,ROCK,AERIE]
const BRIN = Vector3(-23.54,-1.44,6.59)
const WHEELS = [Vector3(-25.1,-1.44,3.82),Vector3(-29.12,-1.44,-.36)]
const SEED = Vector3(-34.36,-1.44,2.58)
const VENT = Vector3(-48.33,1.12,3.65)
const RETURN = Vector3(-51.44,7.4,-6.78)
const ALTAR = Vector3(-54.16,7.4,-10.89)
const GEODE = Vector3(-29.32,-1.44,10.39)
const OUTLETS = [
	[Vector3(-23.98,-1.44,.73),GEODE,WHEELS[1]],
	[Vector3(-32.17,-1.44,-2.24),SEED,Vector3(-26.36,-1.44,-2.28)]]
const SPRING = Vector3(-25.73,-1.44,-4.23)

static func flat(p):
	return Vector3(p.x,0,p.z)

static func deck(p,from,to,half):
	var axis = flat(to-from).normalized()
	var side = axis.cross(Vector3.UP)
	var u = clampf((p-from).dot(axis)/flat(to-from).length(),0.0,1.0)
	return from.lerp(to,u)+side*clampf((p-from).dot(side),-half,half)

static func closest(p,progress,other):
	if progress<1 or p.x>-8.5 or p.z>17 or p.z< -17: return other
	var nearest = other
	var best = flat(other-p).length_squared()
	var candidates = [deck(p,DOCK,RAMP,1.31),deck(p,RAMP,PIER,1.31)]
	if progress>=3: candidates.append(deck(p,FOOT,TIP,1.32))
	# Prefer the top of the deck at the small geometric overlaps on shore.
	for bridge in candidates:
		if flat(bridge-p).length_squared()<.0000001: return bridge
	var reached = 3 if progress>=4 else (2 if progress>=3 else 1)
	for i in reached:
		var c = CENTERS[i]
		candidates.append(c+flat(p-c).limit_length(RADII[i]-.52))
	for q in candidates:
		var dist = flat(p-q).length_squared()
		if dist<best:
			best = dist
			nearest = q
	return nearest

static func destination(p):
	if p.distance_to(AERIE)<RADII[2]+.88: return 2
	return 1 if p.x< -41.0 else 0

static func flight(t):
	var eased = smoothstep(0.0,1.0,t)
	var p = VENT.lerp(RETURN,eased)
	return p+Vector3.UP*2.83*sin(t*PI)+Vector3.LEFT*1.52*sin(t*PI)
