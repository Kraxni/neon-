extends Camera3D
## A trailing perspective boom. Moving the mouse is optional and never steers the actor.
const DEFAULT_PITCH = 0.265
const DEFAULT_RANGE = 7.45
var lead = Vector3.ZERO
var focus = Vector3.ZERO
var yaw = 0.0
var heading = 0.0
var pitch = DEFAULT_PITCH
var orbit = DEFAULT_PITCH
var reach = DEFAULT_RANGE
var obstacles = []
var boom = DEFAULT_RANGE
var distance = DEFAULT_RANGE
var shake = 0.0
var fov_boost = 0.0
var framing = 0.0
var clock = 0.0
var still_view = false
var preset = 0
const VIEWS = ["Adventure","Close","High"]


func _ready():
	fov = 54
	near = .08
	far = 99
	current = true

func reset_view():
	heading = 0
	orbit = [DEFAULT_PITCH,.203,.57][preset]
	reach = [DEFAULT_RANGE,5.95,9.58][preset]

func collectible_scale(p,hero):
	# A near gem must never fill the screen while the player rotates past it.
	var delta = p-position
	var axis = hero+Vector3.UP-position
	if delta.length_squared()>axis.length_squared(): return 1.0
	var proximity = smoothstep(1.28,3.42,delta.length())
	var along = clampf(delta.dot(axis)/maxf(.001,axis.length_squared()),0.0,1.0)
	var clearance = (delta-axis*along).length()
	var cutaway = smoothstep(.48,1.23,clearance)
	return maxf(.006,proximity*lerpf(cutaway,1.0,smoothstep(.66,.94,along)))

func adjust(dx,dy):
	heading -= dx
	orbit = clampf(orbit+dy,.105,.81)

# Swept horizontal boom against tree trunks, stones and gate pillars.
# Near geometry uses the existing dither cutaway below the minimum range.
func safe_range(anchor,back,requested):
	var planar = Vector3(back.x,0,back.z)
	var axis = planar.normalized()
	var result = requested
	for block in obstacles:
		var gap = block[0]-anchor
		var along = gap.dot(axis)
		if along<.8 or along>requested+2.0: continue
		var radius = block[1]+.28
		var side = absf(gap.x*axis.z-gap.z*axis.x)
		# The outer band begins compressing the boom before the camera hits
		# a silhouette. Ease out when the near-field cutaway takes over.
		var feather = .96
		if side>=radius+feather: continue
		var entry = (along-sqrt(maxf(0,radius*radius-side*side)))/maxf(.1,planar.length())
		var height = anchor.y+entry*back.y-block[0].y
		var top = block[2] if block.size()>2 else 5.0
		var weight = smoothstep(.8,2.35,along)*(1-smoothstep(radius,radius+feather,side))
		weight *= smoothstep(-.55,-.05,height)*(1-smoothstep(top,top+.68,height))
		result = minf(result,lerpf(requested,maxf(3.85,entry-.16),weight))
	return result

func follow(dt,ground,air,burst,boss,snap=false,velocity=Vector3.ZERO,target_gap=Vector3.ZERO):
	var spring = 1.0 if snap else 1-exp(-dt*11)
	if snap:
		lead = Vector3.ZERO
		fov_boost = 0.0
		shake = 0.0
		framing = 0.0
	var anticipation = Vector3.ZERO if still_view else velocity.limit_length(6)*.14
	framing = lerpf(framing,smoothstep(1.0,7.0,target_gap.length()),1-exp(-dt*6))
	if target_gap.length()>1.0:
		var desired = atan2(-target_gap.x,-target_gap.z)
		var turn = angle_difference(heading,desired)
		heading += clampf(turn*(1-exp(-dt*9.5)),-dt*3.6,dt*3.6)
		anticipation = target_gap.limit_length(5)*.16
	lead = lead.lerp(anticipation,1-exp(-dt*5.8))
	var close = 1.0-smoothstep(3.85,6.15,distance)
	var center = ground+lead+Vector3.UP*(1.74-.43*close+air*(.31+.25*close))
	var vertical = lerpf(focus.y,center.y,1.0 if snap else 1-exp(-dt*7))
	focus = focus.lerp(center,spring)
	focus.y = vertical
	yaw = heading if snap else yaw+clampf(angle_difference(yaw,heading)*(1-exp(-dt*16)),-6.2*dt,6.2*dt)
	pitch = lerpf(pitch,orbit+(.115 if boss else .044*framing),spring)
	rotation = Vector3(-pitch,yaw,0) # Camera local +Z points toward the boom end.
	boom = lerpf(boom,reach+(1.8 if boss else framing*.94),spring)
	var safe = safe_range(focus,basis.z,boom)
	if snap:
		distance = safe
	else:
		# A damped approach bounds the speed of lateral collisions and avoids
		# the one-frame zoom caused by hard snaps on trunk edges.
		var response = 17.0 if safe<distance else 5.1
		var delta_range = (safe-distance)*(1-exp(-dt*response))
		distance += clampf(delta_range,-dt*14.0,dt*6.75)
	RenderingServer.global_shader_parameter_set("view_arm",distance)
	shake = maxf(0,shake-dt*.69)
	fov_boost = lerpf(fov_boost,3.2 if burst else 1.9*smoothstep(6.0,8.55,velocity.length()),spring)
	clock += dt
	if still_view: shake = 0
	fov = 54.0 if still_view else 54+fov_boost
	position = focus+basis.z*distance+basis*Vector3(sin(clock*51),cos(clock*59),0)*shake*.82
