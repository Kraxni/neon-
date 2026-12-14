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
		var radius = block[1]+.28
		if along<1.0 or along>requested+radius: continue
		var side = gap.x*axis.z-gap.z*axis.x
		if absf(side)>=radius: continue
		var entry = (along-sqrt(radius*radius-side*side))/planar.length()
		var height = anchor.y+entry*back.y-block[0].y
		if height<-.2 or height>(5.0 if block[1]<.9 else 2.0): continue
		result = minf(result,maxf(3.75,entry-.16))
	return result

func follow(dt,ground,air,burst,boss,snap=false,velocity=Vector3.ZERO,target_gap=Vector3.ZERO):
	var spring = 1.0 if snap else 1-exp(-dt*11)
	if snap:
		lead = Vector3.ZERO
		fov_boost = 0.0
		shake = 0.0
	var anticipation = Vector3.ZERO if still_view else velocity.limit_length(6)*.14
	var framing = smoothstep(1.0,7.0,target_gap.length())
	if target_gap.length()>1.0:
		var desired = atan2(-target_gap.x,-target_gap.z)
		heading += clampf(angle_difference(heading,desired),-dt*3.6,dt*3.6)
		anticipation = target_gap.limit_length(5)*.16
	lead = lead.lerp(anticipation,1-exp(-dt*5.8))
	var center = ground+lead+Vector3.UP*(1.84+air*.31)
	var vertical = lerpf(focus.y,center.y,1.0 if snap else 1-exp(-dt*7))
	focus = focus.lerp(center,spring)
	focus.y = vertical
	yaw = lerp_angle(yaw,heading,1.0 if snap else 1-exp(-dt*16))
	pitch = lerpf(pitch,orbit+(.115 if boss else 0.0),spring)
	rotation = Vector3(-pitch,yaw,0)
	boom = lerpf(boom,reach+(1.8 if boss else framing*.94),spring)
	var safe = safe_range(focus,basis.z,boom)
	distance = safe if snap or safe<distance else lerpf(distance,safe,1-exp(-dt*5.0))
	RenderingServer.global_shader_parameter_set("view_arm",distance)
	shake = maxf(0,shake-dt*.69)
	fov_boost = lerpf(fov_boost,3.2 if burst else 1.9*smoothstep(6.0,8.55,velocity.length()),spring)
	clock += dt
	if still_view: shake = 0
	fov = 54.0 if still_view else 54+fov_boost
	position = focus+basis.z*distance+Vector3(sin(clock*81),cos(clock*93),0)*shake
