extends Camera3D
## A trailing perspective boom. Moving the mouse is optional and never steers the actor.
const DEFAULT_PITCH = 0.31
const DEFAULT_RANGE = 7.45
var focus = Vector3.ZERO
var yaw = 0.0
var heading = 0.0
var pitch = DEFAULT_PITCH
var orbit = DEFAULT_PITCH
var reach = DEFAULT_RANGE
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

func follow(dt,ground,air,burst,boss,snap=false):
	var spring = 1.0 if snap else 1-exp(-dt*11)
	var center = ground+Vector3.UP*(1.84+air*.36)
	focus = focus.lerp(center,spring)
	yaw = lerp_angle(yaw,heading,spring)
	pitch = lerpf(pitch,orbit+(.115 if boss else 0.0),spring)
	distance = lerpf(distance,reach+(1.8 if boss else 0.0),spring)
	RenderingServer.global_shader_parameter_set("view_arm",distance)
	shake = maxf(0,shake-dt*.69)
	fov_boost = lerpf(fov_boost,4.0 if burst else 0.0,spring)
	clock += dt
	if still_view: shake = 0
	fov = 54 if still_view else 54+fov_boost
	rotation = Vector3(-pitch,yaw,0)
	position = focus+basis.z*distance+Vector3(sin(clock*81),cos(clock*93),0)*shake
