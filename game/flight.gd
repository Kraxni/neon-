extends RefCounted
## Resolve horizontal movement on the union of walkable discs and bridge strips.
## Keep feet on the same slope as the sloping bridge deck, including both landings.
const Map = preload("res://game/chart.gd")

static func ground(p,opened):
	var nearest = Vector3.ZERO
	var best = INF
	for i in mini(opened+1,5):
		var c = Map.CENTERS[i]
		var v = Map.flat(p-c).limit_length(Map.RADII[i]-.49)
		if i==opened and i<4:
			var d = Map.forward(i)
			v -= d*maxf(0.0,v.dot(d)-(Map.RADII[i]-2.34))
		var candidate = c+v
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
	return nearest

static func resolve(p,opened,blocks):
	for block in blocks:
		var v = Map.flat(p-block[0])
		var margin = block[1]+.32
		if v.length_squared() < margin*margin:
			p = block[0]+(v.normalized() if v.length_squared()>.0001 else Vector3.BACK)*margin
	return ground(p,opened)
