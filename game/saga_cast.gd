extends RefCounted
## The people of the missing Tuesday. Sculpted by tools/blender/cast.py: every
## face shares the same joints, so moods and speech work on all of them.
const CLAY = preload("res://art/clay.gdshader")
const SURFACES = preload("res://art/surfaces.png")
const Speech = preload("res://game/speech.gd")
# How far the jaw drops for each shape of the mouth.
const WIDE = {"rest":0.0,"grin":.35,"round":.65,"open":1.0}
const NAMES = {"wick":"Wick","bombazine":"Bombazine","nettle":"Dame Nettle","tock":"Tock","vesper":"The Evening","almanac":"Miss Almanac","morning":"The Morning","hero":"You","shadow":"A Shadow"}
const TITLES = {"wick":"A very important spark","bombazine":"Explorer (not lost)","nettle":"Champion of Noon","tock":"Clock, mostly accurate","vesper":"Collector of the last light","almanac":"Keeper of the Calendar","morning":"Early, always","shadow":"Forty years late"}
const TINT = {"wick":"ffcf5c","bombazine":"7fd4ff","nettle":"a8ed80","tock":"ffa766","vesper":"cf9dff","almanac":"ff7f94","morning":"ffd9a8","hero":"fff2cd","shadow":"b9a6ff"}
const VOICE = {"wick":1.4,"bombazine":.62,"nettle":.86,"tock":1.55,"vesper":.74,"almanac":1.32,"morning":1.18,"hero":1.2,"shadow":.7}
# brow angle, brow lift, eye opening, resting mouth, head pitch, head tilt
const MOODS = {
	"":[0.0,0.0,1.0,"rest",0.0,0.0],
	"happy":[-.12,.02,.92,"grin",-.05,.06],
	"sad":[-.42,.012,.78,"sad",.17,-.07],
	"angry":[.46,-.03,.86,"sad",.05,0.0],
	"shock":[-.16,.06,1.2,"round",-.1,0.0],
	"sly":[.2,-.012,.58,"grin",.04,.1],
	"soft":[-.2,.012,.82,"rest",.07,.08],
	"proud":[.06,.03,.66,"rest",-.13,0.0],
	"scared":[-.44,.045,1.14,"open",.02,-.05]}
# What a mood does to a flame: how tall, how spread, how far it leans back, how
# fast it flickers, and its colour (less alpha, less of its own gold).
const FLARE = {
	"":[1.0,0.0,0.0,9.0,Color(1,1,1,1)],
	"happy":[1.2,.12,0.0,12.0,Color(1.06,1.04,1,1)],
	"sad":[.48,.62,.30,4.5,Color(.82,.66,.84,.74)],
	"angry":[1.5,-.14,-.10,23.0,Color(1.3,.52,.36,.85)],
	"shock":[1.8,-.22,0.0,30.0,Color(1.10,1.08,1.08,.72)],
	"scared":[.64,.34,.50,34.0,Color(.84,.96,1.16,.60)],
	"sly":[.95,.06,-.22,8.0,Color(1.0,.88,.78,1)],
	"soft":[.80,.14,.06,6.0,Color(1.0,.93,.88,1)],
	"proud":[1.36,.02,-.12,9.0,Color(1.12,1.05,.92,1)]}
const NIGHTLIGHT = [.34,.55,.12,2.2,Color(.74,.62,.74,.7)]
# A flame a long way from the hand that lit it burns blue.
const COLD = [.58,.40,.18,6.0,Color(.40,.72,1.55,.12)]
# How each of them walks: steps a second, bounce, sway and lean.
const GAIT = {"nettle":[9.5,.055,.085,.05],"bombazine":[7.4,.075,.13,.02],"tock":[12.0,.10,.12,.04],"vesper":[2.6,.03,.025,.12],"almanac":[15.0,.018,.018,.05],"morning":[6.0,.07,.04,.09]}
# Width, opening, smile and roundness of the mouth that is drawn on Wick.
const LIPS = {"rest":Vector4(.046,0,.62,0),"grin":Vector4(.084,.62,1.0,0),"round":Vector4(.036,.62,0,1),"open":Vector4(.062,1.0,.5,0),"sad":Vector4(.050,0,-1.0,0)}
# How much the eyes smile with it.
const ARCH = {"happy":1.0,"soft":.35,"sly":.25,"proud":.7}
# The faces that art/face.gdshaderinc draws: see there for what each one means.
# "wide" and "talk" stretch the shapes of the mouth; the rest are uniforms.
const FACES = {
	"nettle":{"front":.12,"eye":Vector4(.172,.075,.092,.096),"pupil":Vector4(.74,.42,.10,-.04),"iris":Color("e09a26"),"lid":Color("9cc65a"),"cover":Vector4(.36,.16,.06,.0085),"ink":Color("24331a"),
		"bite":Vector4(-.118,1.5,.0055,0),"lip":Color("35491f"),"throat":Color("5b1f30"),"tongue":Color("f0828a"),"cheek":Vector4(.250,-.075,.060,.040),"blush":Color("ff9a62",.42),
		"dots":[Vector3(.040,.012,.0135),Vector3(.262,.010,.0135),Vector3(.292,-.030,.0105),Vector3(.236,-.026,.0085)],"dot_ink":Color("4c7030")},
	"bombazine":{"front":.15,"eye":Vector4(.25,.150,.118,.132),"pupil":Vector4(.76,.46,.08,0),"iris":Color("3f9cc4"),"lid":Color("a37d8a"),"cover":Vector4(.17,-.12,.04,.0105),"ink":Color("33202c"),
		"bite":Vector4(-.415,2.1,.006,0),"lip":Color("5a2f3c"),"throat":Color("4a1a2c"),"tongue":Color("f0808a"),"cheek":Vector4(.365,-.030,.070,.045),"blush":Color("f08a90",.60)},
	"tock":{"front":.18,"eye":Vector4(.21,.030,.158,.158),"pupil":Vector4(.72,.46,.16,0),"iris":Color("f08a34"),"lid":Color("b8643c"),"cover":Vector4(.05,0,.0,.010),"ink":Color("35182a"),"lip":Color(0,0,0,0),"cheek":Vector4(.330,-.165,.045,.028),"blush":Color("ff8a70",.75)},
	"vesper":{"front":.05,"eye":Vector4(.130,.006,.068,.100),"lantern":1.0,"iris":Color("b89aff"),"lid":Color("a492d2"),"cover":Vector4(.22,-.13,.05,.0062),"ink":Color("20163f"),
		"stroke":Vector4(.135,.158,.070,.0125),"bow":4.0,"lean_brow":-.42,"brow_ink":Color("33246c"),"bite":Vector4(-.226,1.0,.0055,0),"lip":Color("4a2a63"),"throat":Color("341448"),"tongue":Color("d070a0"),"cheek":Vector4(.200,-.100,.050,.028),"blush":Color("e08cc8",.62)},
	"almanac":{"front":.05,"eye":Vector4(.122,.004,.072,.060),"pupil":Vector4(.54,.24,.05,.10),"white":Color("fbf2ee"),"iris":Color("d22a4c"),"lid":Color("9c6ca6"),"cover":Vector4(.24,.26,.10,.0070),"ink":Color("2a1233"),"lashes":.030,
		"stroke":Vector4(.128,.138,.072,.0088),"bow":8.0,"brow_ink":Color("3a0f2a"),"bite":Vector4(-.212,.86,.0085,1),"lip":Color("b8203f"),"throat":Color("4a1230"),"tongue":Color("e0607a"),"cheek":Vector4(.176,-.105,.050,.032),"blush":Color("e87a9a",.34)},
	"morning":{"front":.05,"eye":Vector4(.135,.014,.084,.097),"pupil":Vector4(.80,.46,.06,0),"iris":Color("ee8a22"),"lid":Color("c07a56"),"cover":Vector4(.06,-.05,.02,.0072),"ink":Color("4a1f1e"),"lashes":.030,
		"stroke":Vector4(.142,.176,.060,.0125),"bow":6.0,"lean_brow":-.14,"brow_ink":Color("c8702c"),"bite":Vector4(-.205,1.25,.0060,0),"lip":Color("8f2f34"),"throat":Color("5b1830"),"tongue":Color("f0707c"),"cheek":Vector4(.212,-.108,.056,.034),"blush":Color("ff8660",.50),
		"dots":[Vector3(.105,-.082,.0062),Vector3(.135,-.108,.0068),Vector3(.168,-.086,.0058),Vector3(.155,-.138,.0062),Vector3(.198,-.112,.0058),Vector3(.115,-.140,.0055),Vector3(.072,-.100,.0055)],"dot_ink":Color("8c4128",.9)},
}
var kit
var game
static var skins = {}

# Godot thins a mesh out as it gets smaller on screen, and eyes go ragged first. Figures keep their detail for longer.
const DETAIL = 6.0

static func skin(scenery=false):
	if not skins.has(scenery):
		var mat = ShaderMaterial.new()
		mat.shader = CLAY
		mat.set_shader_parameter("scenery",scenery)
		mat.set_shader_parameter("surfaces",SURFACES)
		skins[scenery] = mat
	return skins[scenery]

static func fire(wing=false):
	var key = "wing" if wing else "fire"
	if not skins.has(key):
		var mat = ShaderMaterial.new()
		mat.shader = load("res://art/wing.gdshader") if wing else load("res://art/flame.gdshader")
		if wing:
			mat.set_shader_parameter("kind",4)
			mat.set_shader_parameter("root",Color("fff0b8"))
			mat.set_shader_parameter("tip",Color("ffb27a"))
		skins[key] = mat
	return skins[key]

static func face(who):
	if not skins.has("face_"+who):
		var mat = skin().duplicate()
		mat.shader = load("res://art/visage.gdshader")
		for key in FACES[who]:
			var v = FACES[who][key]
			if key=="dots": v = v+range(8-v.size()).map(func(_i): return Vector3.ZERO)
			mat.set_shader_parameter(key,PackedVector3Array(v) if v is Array else v)
		skins["face_"+who] = mat
	return skins["face_"+who]

# The same clay for a figure that brings its own painted texture.
static func painted(texture):
	if not skins.has(texture):
		var mat = ShaderMaterial.new()
		mat.shader = CLAY
		mat.set_shader_parameter("textured",true)
		mat.set_shader_parameter("surfaces",SURFACES)
		mat.set_shader_parameter("picture",texture)
		skins[texture] = mat
	return skins[texture]

class Figure extends Node3D:
	var who = ""
	var body
	var head
	var eyes = []
	var brows = []
	var limbs = []
	var joints = {}
	var mouths = {}
	var meshes = []
	var clock = 0.0
	# Knocked about by a blow, on a spring, and lit by one.
	var rocked = Vector3.ZERO
	var rocked_speed = Vector3.ZERO
	var lit = 0.0
	var posture = 0.0
	var stoop = .09
	var talking = 0.0
	var jaw = 0.0
	var bounce = .035
	var turn = true
	var mood = ""
	var felt = Vector4(0,0,1,0)
	var tilt = 0.0
	# Named gestures ease in and out over whatever the idle pose is doing.
	var pose = ""
	var reach = [Vector3.ZERO,Vector3.ZERO]
	var still = false
	var asleep = false
	var glance = Vector3.ZERO
	# Walking, and which way to face when it is not the hero.
	var stride = 0.0
	var paces = 0.0
	var going = 0.0
	var heading = Vector3.ZERO
	var nodding = 0.0
	var blade = 0.0
	static var SHEATHED = Quaternion(Vector3(.46,.62,.60).normalized(),Vector3(.34,-.40,-.85).normalized())
	# How far the hat stands above the eyes.
	var crown = .5
	# Wick only: 0 at your shoulder, 1 when he would rather be elsewhere.
	var cold = 0.0
	var fire = []
	var skin = null
	var shape = "rest"
	var lips = LIPS.rest
	var arch = 0.0
	var gaze = Vector2.ZERO
	var flare = Vector4(1,0,0,9)
	var hue = Color.WHITE
	var burn = 0.0
	var rest = {}
	var sinew = load("res://game/sinew.gd").new()

	# Elbows for each gesture: bend, then how far the forearms turn inward.
	const ELBOWS = {"point":[[.35,.0],[.05,0.0]],"shrug":[[1.15,-.25],[1.15,-.25]],"hips":[[.5,1.35],[.5,1.35]],"cheer":[[.35,.15],[.35,.15]],"clasp":[[.95,.35],[.95,.35]],"salute":[[.5,.9],[.95,.75]],"offer":[[.55,-.1],[.35,0.0]],"cut":[[.7,.2],[.5,.2]],"hide":[[1.15,.25],[1.15,.25]],"slump":[[.06,0.0],[.06,0.0]],"bow":[[.3,.2],[1.1,.4]],
		"reach":[[.12,0.0],[.05,0.0]],"still":[[.10,0.0],[.10,0.0]],"think":[[1.35,1.1],[1.75,.35]],"heart":[[.10,0.0],[1.45,1.0]],"hold":[[1.25,.75],[1.25,.75]],"crossed":[[1.35,1.25],[1.45,1.25]],"away":[[1.35,1.15],[1.35,1.15]]}

	func wear(model):
		add_child(model)
		for n in model.find_children("*","Node3D",true,false):
			var key = String(n.name)
			joints[key] = n
			rest[key] = n.position
			if n is MeshInstance3D:
				n.material_override = load("res://game/saga_cast.gd").skin()
				n.lod_bias = load("res://game/saga_cast.gd").DETAIL
				meshes.append(n)
				if key.begins_with("mouth_"): mouths[key.trim_prefix("mouth_")] = n
		body = joints.body
		head = joints.head
		for side in ["l","r"]:
			eyes.append(joints["eye_"+side])
			brows.append(joints["brow_"+side])
			limbs.append(joints["arm_"+side])
		if who=="wick":
			var kind = load("res://game/saga_cast.gd")
			skin = joints.head_mesh
			for n in meshes:
				if String(n.name).begins_with("wing"):
					n.material_override = kind.fire(true)
					n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				elif n==skin or String(n.name).begins_with("arm_"):
					n.material_override = kind.fire()
					fire.append(n)
			skin.set_instance_shader_parameter("face",1.0)
			skin.extra_cull_margin = 1.0
		elif load("res://game/saga_cast.gd").FACES.has(shape_of(who)):
			skin = joints.head_mesh
			skin.material_override = load("res://game/saga_cast.gd").face(shape_of(who))
		for n in head.find_children("*","MeshInstance3D",true,false):
			var box = global_transform.affine_inverse()*n.global_transform*n.get_aabb() if is_inside_tree() else n.get_aabb()
			if String(n.name).begins_with("ribbon"): continue
			crown = maxf(crown,box.end.y-(global_transform.affine_inverse()*head.global_position).y)
		say("rest")
		sinew.wear(shape_of(who),joints)

	static func shape_of(name): return "nettle" if name=="shadow" else name

	func say(id):
		shape = id
		if mouths.is_empty(): return
		if not mouths.has(id): id = "rest"
		for key in mouths: mouths[key].visible = key==id

	func colour(wash,flash=0.0):
		for n in meshes:
			n.set_instance_shader_parameter("wash",wash)
			n.set_instance_shader_parameter("flash",flash)

	func shine(v):
		if v==lit: return
		lit = v
		for n in meshes: n.set_instance_shader_parameter("flash",v)

	func jolt(dir,amount):
		rocked_speed += dir.rotated(Vector3.UP,-get_parent().rotation.y)*amount*4.6

	func feel(name):
		mood = name

	func gesture(speak):
		# Shoulder targets for [left, right]: x swings forward, z lifts outward.
		match pose:
			"point": return [Vector3.ZERO,Vector3(-1.5,-.15,.1)]
			"shrug": return [Vector3(-.5,0,-.75),Vector3(-.5,0,.75)]
			"hips": return [Vector3(.25,0,-.55),Vector3(.25,0,.55)]
			"cheer": return [Vector3(-2.7,0,-.4+.16*sin(clock*9)),Vector3(-2.7,0,.4-.16*sin(clock*9))]
			"clasp": return [Vector3(-.85,.55,0),Vector3(-.85,-.55,0)]
			"salute": return [Vector3.ZERO,Vector3(-2.35,-.4,.5)]
			"offer": return [Vector3(-1.15,.25,-.05),Vector3.ZERO]
			"cut": return [Vector3(-1.2,.3,-.2),Vector3(-1.4+.5*sin(clock*8),-.2,.2)]
			"hide": return [Vector3(-1.9,.6,0),Vector3(-1.9,-.6,0)]
			"slump": return [Vector3(-.16,0,.05),Vector3(-.16,0,-.05)]
			"bow": return [Vector3(.5,0,-.3),Vector3(-1.0,-.7,.2)]
			"reach": return [Vector3(-1.05,.1,-.1),Vector3(-1.45,-.08,.08)]
			"still": return [Vector3(0,0,-.03),Vector3(0,0,.03)]
			"think": return [Vector3(-.55,.55,-.05),Vector3(-.86,-.45,.05)]
			"heart": return [Vector3(0,0,-.05),Vector3(-.78,-.55,.1)]
			"hold": return [Vector3(-.75,.35,-.12),Vector3(-.75,-.35,.12)]
			"crossed": return [Vector3(-.62,.5,-.12),Vector3(-.70,-.5,.12)]
			"away": return [Vector3(-.6,.5,-.05),Vector3(-.6,-.5,.05)]
		var a = clock*5.2+who.length()
		return [Vector3(-.32*speak*(1+sin(a)),0,-.1-.16*speak*sin(a*.7)),Vector3(-.42*speak*(1+sin(a*.83+2)),0,.1+.2*speak*sin(a*.6+1))]

	# The flame is the face he cannot control.
	func blaze(dt):
		var kind = load("res://game/saga_cast.gd")
		var a = kind.NIGHTLIGHT if asleep else kind.FLARE.get(mood,kind.FLARE[""])
		var b = kind.COLD
		var k = 1-exp(-dt*7)
		flare = flare.lerp(Vector4(lerpf(a[0],b[0]*lerpf(1,a[0],.5),cold),lerpf(a[1],b[1],cold),lerpf(a[2],b[2],cold),lerpf(a[3],b[3],cold)),k)
		burn += dt*flare.w
		var tone = hue.lerp(a[4].lerp(b[4],cold),k)
		if tone!=hue:
			hue = tone
			for n in fire: n.set_instance_shader_parameter("wash",hue)
		skin.set_instance_shader_parameter("flare",Vector4(flare.x,flare.y,flare.z,burn))
		express(dt)
		joints.tail.rotation = Vector3(.22*sin(clock*1.7)+.1,0,.16*sin(clock*1.2+1))

	# The face, with every change drawn between one shape and the next.
	func express(dt):
		var kind = load("res://game/saga_cast.gd")
		var said = kind.LIPS.get(shape,kind.LIPS.rest)
		if mood in ["sad","scared","angry"]: said.z = minf(said.z,-.55)
		lips = lips.lerp(said,1-exp(-dt*24))
		arch = lerpf(arch,kind.ARCH.get(mood,0.0),1-exp(-dt*7))
		gaze = gaze.lerp(Vector2(clampf(glance.y*1.4,-1,1)+.5*sin(clock*.61)*float(sin(clock*.37)>.3),.35*sin(clock*.43)),1-exp(-dt*6))
		skin.set_instance_shader_parameter("mouth",lips)
		skin.set_instance_shader_parameter("look",Vector4(eyes[0].scale.y*(1-.45*arch*float(mood=="happy" and who=="wick")),arch,gaze.x,gaze.y))
		skin.set_instance_shader_parameter("brow",Vector4(brows[1].rotation.z,brows[1].position.y-rest.brow_r.y,1.0+.5*arch,0))

	func tick(dt,gap=Vector3.ZERO):
		if still: return
		clock += dt
		talking = maxf(0,talking-dt)
		var lips = Speech.lips(who)
		if lips!="": talking = maxf(talking,.3)
		var speak = minf(1,talking*4)
		jaw = lerpf(jaw,WIDE.get(lips,absf(sin(clock*13))*speak),1-exp(-dt*26))
		var m = load("res://game/saga_cast.gd").MOODS.get(mood,[0.0,0.0,1.0,"rest",0.0,0.0])
		if asleep: m = [-.1,-.01,0.0,"rest",.32,.2]
		felt = felt.lerp(Vector4(m[0],m[1],m[2],m[4]),1-exp(-dt*9))
		tilt = lerpf(tilt,m[5],1-exp(-dt*7))
		var hop = absf(sin(clock*9)) if mood=="happy" and pose=="cheer" else 0.0
		var breath = sin(clock*2.1)
		body.position.y = bounce*(1+breath)*.5+.03*speak*absf(sin(clock*7.5))+.14*hop
		body.scale = Vector3(1-.007*breath,1+.011*breath,1-.007*breath)
		body.rotation.z = .018*sin(clock*1.3)
		going = lerpf(going,stride,1-exp(-dt*10))
		var gait = load("res://game/saga_cast.gd").GAIT.get(who,[7.0,.05,.06,.05])
		paces += dt*gait[0]*maxf(going,.2)
		body.position.y += gait[1]*going*absf(sin(paces))
		body.rotation.z += gait[2]*going*sin(paces)
		posture = lerpf(posture,{"bow":.42,"slump":stoop,"hold":.08,"away":.10,"reach":.12,"crossed":-.05}.get(pose,0.0),1-exp(-dt*6))
		rocked_speed += (-rocked*150.0-rocked_speed*11.0)*minf(dt,.03)
		rocked = (rocked+rocked_speed*minf(dt,.03)).limit_length(.32)
		body.rotation.x = posture+rocked.z*.55+gait[3]*going
		body.rotation.z -= rocked.x*.55
		var nod = speak*(.05*sin(clock*6.1)+.035*sin(clock*9.7))
		nodding = maxf(0,nodding-dt)
		if nodding>0: nod += .15*sin((.9-nodding)*TAU/.9)*float(nodding<.9)
		head.rotation.x = felt.w+nod-.02*breath
		head.rotation.z = tilt+.03*sin(clock*1.1)+speak*.045*sin(clock*4.3)
		var flat = Vector3(gap.x,0,gap.z)
		if turn and heading.length()>.1: rotation.y = lerp_angle(rotation.y,atan2(heading.x,heading.z),1-exp(-dt*(8.0 if stride>0 else 4.0)))
		elif turn and flat.length()>.4 and flat.length()<8: rotation.y = lerp_angle(rotation.y,atan2(flat.x,flat.z),1-exp(-dt*5))
		head.rotation.y = lerpf(head.rotation.y,clampf(glance.y,-.7,.7)+.09*sin(clock*.61+who.length()),1-exp(-dt*5))
		var wave = fposmod(clock*.27+who.length()*.13,1.0)
		var blink = 1.0-smoothstep(0,.018,absf(wave-.5)) if mood!="shock" else 0.0
		var moves = gesture(speak)
		var bent = ELBOWS.get(pose)
		# Nettle keeps her sword hand for the sword, and does the rest with the other.
		var armed = who in ["nettle","shadow"]
		if armed and pose in ["heart","think"]:
			moves = [moves[1]*Vector3(1,-1,-1),moves[0]*Vector3(1,-1,-1)]
			bent = [bent[1],bent[0]]
		if armed and pose in ["heart","think","hold"]:
			moves[1] = Vector3(.03,0,.06)
			bent = [bent[0],[.16,0.0]]
		for i in 2:
			var s = i*2-1
			eyes[i].scale.y = maxf(.07,felt.z*(1-.94*blink))
			brows[i].rotation.z = s*felt.x+.05*speak*sin(clock*3.7+i*.4)
			brows[i].position.y = rest[String(brows[i].name)].y+felt.y+.012*speak*sin(clock*4.4)-.02*blink
			reach[i] = reach[i].lerp(moves[i],1-exp(-dt*8))
			limbs[i].rotation = reach[i]+Vector3(.03*breath+s*.42*going*sin(paces),0,s*.022*breath)
		if lips!="": say(m[3] if lips=="rest" else lips)
		elif speak>.1 and talking>.12:
			var beat = int(clock*10.5)
			say(["open","round","rest","open","grin","round","open","rest"][(beat*5+who.length()+beat/3)%8])
		else: say(m[3])
		match who:
			"wick":
				var flutter = sin(clock*(34.0 if mood in ["shock","scared","angry"] else 21.0))
				joints.wing_l.rotation.y = -.55*flutter
				joints.wing_r.rotation.y = .55*flutter
				body.position.y += .05*sin(clock*2.6)
				blaze(dt)
			"tock":
				joints.key.rotation.z = clock*(4.5 if mood in ["shock","scared"] else 1.4)
				joints.hand_m.rotation.z = -clock*.5
				joints.hand_h.rotation.z = -clock*.5/12
				joints.jaw.rotation.x = .38*jaw
			"vesper","morning":
				for i in 2:
					var cape = joints["cape_"+["l","r"][i]]
					cape.rotation = Vector3(.06+.05*sin(clock*1.6+i),(i*2-1)*(.1+.07*sin(clock*1.1+i*.7)),(i*2-1)*.05*sin(clock*1.4))
				body.position.y += .06+.05*sin(clock*1.3)
			"nettle","shadow":
				# Up when she means it, down and behind her when she is listening.
				blade = lerpf(blade,float(turn and pose in ["","still","slump","hips","offer","heart","think","hold"]),1-exp(-dt*7))
				joints.rapier.quaternion = Quaternion.IDENTITY.slerp(SHEATHED,smoothstep(0,1,blade))
			"almanac":
				var snip = maxf(0,sin(clock*2.4))*.5 if speak>0 or mood in ["angry","sly"] else .12
				joints.blade_a.rotation.x = -snip*.5
				joints.blade_b.rotation.x = snip*.5
				joints.ribbon.rotation.z = .12*sin(clock*1.7)
		if skin and who!="wick": express(dt)
		for i in 2:
			sinew.fold[i] = bent[i][0] if bent else .28+.5*speak*(.5+.5*sin(clock*(4.7+.6*i)+i*2))+.04*breath
			sinew.tuck[i] = bent[i][1] if bent else .12
		sinew.tick(dt)

func make(who,parent):
	var f = Figure.new()
	f.who = who
	parent.add_child(f)
	var shape = "nettle" if who=="shadow" else who
	f.wear(load("res://art/story/%s.glb"%shape).instantiate())
	if who=="shadow": f.colour(Color(.42,.3,.78))
	return f

# Guardians borrow the sentry rig and are dressed for the hour they swallowed.
func dress(foe,title):
	foe.guardian.name_tag = title
	var b = foe.body
	match title:
		"The Overwinder","The Hushkeeper","Old Rush Hour","The Unfiled":
			for n in b.get_children(): n.visible = false
			var model = load("res://game/champion.gd").new()
			foe.add_child(model)
			model.setup(foe,title)
			foe.set_meta("figure",model)
		"The Evening","Dame Nettle","Miss Almanac":
			for n in b.get_children(): n.visible = false
			var model = make({"The Evening":"vesper","Dame Nettle":"nettle","Miss Almanac":"almanac"}[title],foe)
			model.turn = false
			model.scale = Vector3.ONE*{"The Evening":1.45,"Dame Nettle":1.35,"Miss Almanac":1.6}[title]
			foe.set_meta("figure",model)
