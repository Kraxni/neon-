extends RefCounted
## Resolve horizontal movement on the union of walkable discs and bridge strips.
## Keep feet on the same slope as the sloping bridge deck, including both landings.
const Map = preload("res://game/chart.gd")

const West = preload("res://game/west.gd")

static func ground(p,opened,west=0):
	var nearest = Vector3.ZERO
	var best = INF
	for i in mini(opened+1,5):
		var c = Map.CENTERS[i]
		var v = Map.flat(p-c).limit_length(Map.RADII[i]-.49)
		if i==opened and i<4:
			var d = Map.forward(i)
			v -= d*maxf(0.0,v.dot(d)-(Map.RADII[i]-2.34))
		var candidate = Map.on_land(i,c+v)
		var dist = Map.flat(p-candidate).length_squared()
		if dist<best:
			best=dist
			nearest=candidate
	for i in mini(opened,4):
		var pts = Map.path(i)
		var d = Map.forward(i)
		var right = d.cross(Vector3.UP)
		var delta = p-pts[0]
		var t = clampf(delta.dot(d)/(pts[1]-pts[0]).dot(d),0,1)
		var candidate = pts[0].lerp(pts[1],t)+right*clampf(delta.dot(right),-2.05,2.05)
		var dist = Map.flat(p-candidate).length_squared()
		if dist<best:
			best=dist
			nearest=candidate
	for i in range(1,mini(opened,3)+1):
		var c=Map.observatory(i)
		var pts=Map.branch(i)
		var v=Map.side(i)
		var t=clampf((p-pts[0]).dot(v)/(pts[1]-pts[0]).dot(v),0,1)
		var strip=pts[0].lerp(pts[1],t)+Vector3.BACK*clampf(p.z-pts[0].z,-1.24,1.24)
		for q in [c+Map.flat(p-c).limit_length(Map.SIDE_RAD-.44),strip]:
			var dist=Map.flat(p-q).length_squared()
			if dist<best:
				best=dist
				nearest=q
	if opened>0 and p.x>8 and p.z>-6:
		var t = (p.x-Map.DOCK.x)/(Map.PIER.x-Map.DOCK.x)
		var deck = Map.garden_path(t)+Vector3.BACK*clampf(p.z-Map.DOCK.z,-1.12,1.12)
		var garden = Map.HAVEN+Map.flat(p-Map.HAVEN).limit_length(Map.GARDEN_RADIUS-.46)
		for q in [deck,garden]:
			var dist = Map.flat(p-q).length_squared()
			if dist<best:
				best = dist
				nearest = q
	return West.closest(p,west,nearest) if west>0 and opened>0 else nearest

static func resolve(p,opened,blocks,west=0):
	# A gentle funnel inside open arches keeps straight runs clear of posts.
	for i in mini(opened,4):
		var d = Map.forward(i)
		var right = d.cross(Vector3.UP)
		var delta = p-Map.exit_point(i)
		var lateral = delta.dot(right)
		if absf(delta.dot(d))<2.6 and absf(lateral)<2.92:
			p -= right*signf(lateral)*maxf(absf(lateral)-1.56,0)*.17
	for block in blocks:
		var v = Map.flat(p-block[0])
		var margin = block[1]+.32
		if v.length_squared() < margin*margin:
			p = block[0]+(v.normalized() if v.length_squared()>.0001 else Vector3.BACK)*margin
	return ground(p,opened,west)
