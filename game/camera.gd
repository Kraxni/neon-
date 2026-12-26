extends Camera3D
## A trailing perspective boom. In a story fight it climbs, steps back until the
## company fits, and sets the hero low so whatever is in front stays in view.
const DEFAULT_PITCH = 0.265
const DEFAULT_RANGE = 7.45
# Angles from the middle of the picture to where a fight has to fit.
const FEET = .30
const HEAD = .235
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
# A champion in the ring: how tall it stands, where it is from the hero, and
# how much of the framing is worked out from the two of them.
var tall = 0.0
var rival = Vector3.ZERO
var standing = 0.0
var there = Vector3.ZERO
var stature = 3.2
# Extra room so that two players fit.
var wide = 0.0
var framing = 0.0
var angular_velocity = 0.0
var shoulder = 0.0
var near_turn = 0.0
var zoom_velocity = 0.0
var clock = 0.0
var still_view = false
var kick = Vector3.ZERO
var kick_speed = Vector3.ZERO
var squeeze = 0.0
var preset = 0
# Written by saga.gd: how much of a fight this is, where the company stands
# from the hero, and how wide it is spread.
var duel = 0.0
# Only the story asks for a camera that steers itself.
var helpful = false
var brawl = 0.0
var company = Vector3.ZERO
var crowd = Vector3.ZERO
var spread = 0.0
var room = 0.0
# Whoever is being looked at instead of the hero, for as long as it takes to
# learn its name, or to see it go: {p, tall, age, over, from, title, fallen}.
var sitter = null
var portrait = 0.0
# An hour seen for the first time: what hangs over it, and then who is in it.
var opening = null
var overture = 0.0
# Seconds since the player last turned the lens. It only helps when left alone.
var alone = 9.0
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

# A blow pushes the lens the way it went, and a spring brings it back.
func punch(dir,amount):
	if still_view: return
	kick_speed += dir*amount*9.0
	squeeze = maxf(squeeze,amount)

func present(p,tall,seconds,title,fallen=false):
	if still_view: return
	var from = (focus-p)*Vector3(1,0,1)
	from = from.normalized()
	if from==Vector3.ZERO: from = Vector3.BACK
	opening = null
	overture = 0.0
	sitter = {"p":p,"tall":tall,"age":0.0,"over":seconds,"from":from,"title":title,"fallen":fallen}

# Low, close and drifting: a figure is only this big from down here.
func sit(dt):
	sitter.age += dt
	var left = sitter.over-sitter.age
	if left<=0:
		sitter = null
		portrait = 0.0
		return
	portrait = smoothstep(0,.42,sitter.age)*smoothstep(0,.5,left)
	var t = sitter.age/sitter.over
	# Beside whoever did it, when it falls: both of them belong in that picture.
	var way = sitter.from.rotated(Vector3.UP,lerpf(.98,.72,t) if sitter.fallen else lerpf(.62,.22,t))
	var eye = sitter.p+way*sitter.tall*lerpf(2.2,1.95,t)+Vector3.UP*sitter.tall*.22
	var at = sitter.p+Vector3.UP*sitter.tall*.57
	var there_ = Basis.looking_at(at-eye)
	var shaken = position-(focus+basis.z*distance)
	position = position.lerp(eye+shaken*.6,portrait)
	quaternion = quaternion.slerp(there_.get_rotation_quaternion(),portrait)
	fov = lerpf(fov,44.0,portrait)
	RenderingServer.global_shader_parameter_set("view_arm",lerpf(distance,.4,portrait))

func open_on(way,name_,line):
	if still_view: return
	opening = {"way":way.normalized(),"age":0.0,"title":name_,"line":line,"rate":1.0}
	overture = 1.0

# Somebody would rather be playing.
func hurry():
	if opening==null or opening.age<.45: return
	opening.age = maxf(opening.age,2.5)
	opening.rate = 3.0

func open_up(dt):
	opening.age += dt*opening.rate
	if opening.age>=5.4:
		opening = null
		overture = 0.0
		return
	overture = 1-smoothstep(2.5,5.4,opening.age)
	var eye = focus+basis.z*(distance*.35)+Vector3.UP*(2.6-.18*opening.age)
	var way = Basis.looking_at(opening.way)
	position = position.lerp(eye,overture)
	quaternion = quaternion.slerp(way.get_rotation_quaternion(),overture)
	fov = lerpf(fov,35.0+1.2*opening.age,overture)
	RenderingServer.global_shader_parameter_set("view_arm",lerpf(distance,.4,overture))

func adjust(dx,dy):
	if absf(dx)+absf(dy)>.0004: alone = 0.0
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

# Swing gently towards the fight, or round behind a run, if nobody is steering.
func attend(dt,velocity):
	alone += dt
	if still_view: return
	if brawl>.4:
		if alone<.7 or crowd.length()<1.3: return
		var off = angle_difference(heading,atan2(-crowd.x,-crowd.z))
		var slack = .30
		if absf(off)<slack: return
		# Somebody that size has gone past: be quicker about it.
		var rate = (2.5+3.4*standing*smoothstep(.7,1.5,absf(off)))*smoothstep(slack,1.5,absf(off))*smoothstep(1.3,3.0,crowd.length())*smoothstep(.7,1.3,alone)
		heading += clampf(off-signf(off)*slack,-rate*dt,rate*dt)
	elif alone>1.6 and velocity.length()>2.0:
		var side = velocity.dot(Vector3.RIGHT.rotated(Vector3.UP,yaw))
		heading -= side*.115*dt*smoothstep(1.6,2.6,alone)

func follow(dt,ground,air,burst,boss,snap=false,velocity=Vector3.ZERO,target_gap=Vector3.ZERO):
	var spring = 1.0 if snap else 1-exp(-dt*11)
	if snap:
		lead = Vector3.ZERO
		fov_boost = 0.0
		shake = 0.0
		framing = 0.0
		angular_velocity = 0.
		shoulder = 0.
		near_turn = 0.
		zoom_velocity = 0.
		kick = Vector3.ZERO
		kick_speed = Vector3.ZERO
		squeeze = 0.0
		sitter = null
		portrait = 0.0
		opening = null
		overture = 0.0
	var settle = 1.0 if snap else 1-exp(-dt*2.6)
	brawl = lerpf(brawl,duel,settle)
	crowd = crowd.lerp(company,1.0 if snap else 1-exp(-dt*(3.4+5.0*standing)))
	room = lerpf(room,spread,settle)
	var anticipation = Vector3.ZERO if still_view else velocity.limit_length(6)*.14
	var separation = target_gap.length()
	var tracking = separation>.01
	var following = smoothstep(.26,1.86,separation)
	var lateral = .0 if still_view else .86*following
	shoulder = lerpf(shoulder,lateral,1-exp(-dt*7.2))
	framing = lerpf(framing,smoothstep(.6,5.4,separation),1-exp(-dt*6.4))
	if tracking:
		# Keep the shoulder on the same side through a sidestep. Ease off the
		# swivel as a charging foe crosses the player, then reacquire.
		var bias = .0 if still_view else lerpf(.267,.139,smoothstep(3.8,9.6,separation))
		var desired = atan2(-target_gap.x,-target_gap.z)+bias*following
		var turn = angle_difference(heading,desired)
		if absf(turn)>2.92 and absf(near_turn)>.02 and signf(turn)!=signf(near_turn):
			turn -= signf(turn)*TAU
		near_turn = clampf(turn*(1-exp(-dt*9.5)),-dt*3.78,dt*3.78)*following
		heading += near_turn
		anticipation = target_gap.limit_length(5)*.18+velocity.limit_length(6)*.044
	else: near_turn = 0.
	if helpful and not tracking and not snap: attend(dt,velocity)
	lead = lead.lerp(anticipation,1-exp(-dt*5.8))
	var stage = (crowd.limit_length(7)*.27+Vector3.FORWARD.rotated(Vector3.UP,yaw)*.95)*brawl
	var close = 1.0-smoothstep(3.85,6.15,distance)
	var center = ground+lead+stage+Vector3.RIGHT.rotated(Vector3.UP,yaw)*shoulder+Vector3.UP*(1.74-.43*close+air*(.31+.25*close)-.55*brawl)
	var tip = orbit+(.107 if boss else .045*framing)+.15*brawl+.017*wide
	var arm = reach+(1.8 if boss else framing*.94)+(.55+.42*room)*brawl+wide
	standing = lerpf(standing,1.0 if tall>0 else 0.0,1.0 if snap else 1-exp(-dt*3.2))
	if tall>0:
		there = there.lerp(rival,1.0 if snap else 1-exp(-dt*4.5))
		stature = lerpf(stature,tall,settle)
	if standing>.002:
		# Feet of the one above the lower panels, head of the other below the
		# upper ones, whatever the distance between them.
		var out = Vector3.FORWARD.rotated(Vector3.UP,yaw)
		var side = Vector3.RIGHT.rotated(Vector3.UP,yaw)
		var lean = orbit+.115+.017*wide
		var low = tan(minf(1.35,lean+FEET))
		var high = tan(lean-HEAD)
		var back = clampf((stature+clampf(there.dot(out),0,15)*high)/(low-high),4.9,12.5)*maxf(1,reach/DEFAULT_RANGE)
		var aside = side*((lead+stage).dot(side)+shoulder)
		center = center.lerp(ground+aside+Vector3.UP*(back*(low-tan(lean))+air*.31),standing)
		tip = lerpf(tip,lean,standing)
		arm = lerpf(arm,back/cos(lean)+wide,standing)
	var vertical = lerpf(focus.y,center.y,1.0 if snap else 1-exp(-dt*7))
	focus = focus.lerp(center,spring)
	focus.y = vertical
	if snap: yaw = heading
	else:
		# Critically damped angular error. Integrate analytically so a small
		# mouse correction settles at the same rate across physics settings.
		var error = angle_difference(heading,yaw)
		var response = 27. if tracking else 31.
		var c = angular_velocity+response*error
		var decay = exp(-dt*response)
		var offset = (error+c*dt)*decay-error
		angular_velocity = clampf((angular_velocity-response*c*dt)*decay,-6.2,6.2)
		yaw += clampf(offset,-6.2*dt,6.2*dt)
	pitch = lerpf(pitch,tip,spring)
	rotation = Vector3(-pitch,yaw,0) # Camera local +Z points toward the boom end.
	boom = lerpf(boom,arm,1.0 if snap else 1-exp(-dt*3.2) if tall>0 else spring)
	var safe = safe_range(focus,basis.z,boom)
	if snap:
		distance = safe
	else:
		# A damped approach bounds the speed of lateral collisions and avoids
		# the one-frame zoom caused by hard snaps on trunk edges.
		var frequency = 29.0 if safe<distance else 9.7
		var delta_range = distance-safe
		var c = zoom_velocity+frequency*delta_range
		var decay = exp(-dt*frequency)
		var displacement = (delta_range+c*dt)*decay-delta_range
		zoom_velocity = clampf((zoom_velocity-frequency*c*dt)*decay,-14.,6.75)
		if signf(displacement)==signf(delta_range):
			zoom_velocity=0.0
		else:
			distance += clampf(displacement,-dt*14.0,dt*6.75)
	RenderingServer.global_shader_parameter_set("view_arm",distance)
	RenderingServer.global_shader_parameter_set("story_floor",ground.y)
	shake = maxf(0,shake-dt*.69)
	fov_boost = lerpf(fov_boost,3.2 if burst else 1.9*smoothstep(6.0,8.55,velocity.length()),spring)
	clock += dt
	if still_view: shake = 0
	kick_speed += (-kick*240.0-kick_speed*19.0)*dt
	kick += kick_speed*dt
	squeeze = maxf(0,squeeze-dt*2.6)
	fov = 54.0 if still_view else 54+fov_boost-5.0*squeeze
	position = focus+basis.z*distance+basis*Vector3(sin(clock*51),cos(clock*59),0)*shake*.82+kick
	if sitter: sit(dt)
	elif opening: open_up(dt)
