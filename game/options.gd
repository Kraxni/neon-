extends RefCounted
## Every preference: what it is called, what it does, and where it is kept.
## The first ten numbers are the game's original settings; saves rely on them.
const Tongue = preload("res://game/tongue.gd")
const Keys = preload("res://game/keys.gd")
enum {CAMERA,SPEED,EFFECTS,QUALITY,SOUND,MUSIC,NOISES,INVERT,IMPACT,MOUSE,LANGUAGE,LEVEL,RUMBLE,TEXT,COLOURS,SHADOWS,EDGES,FRAMES,VSYNC,SCREEN,REBIND,PANELS}
const SHEETS = [["Game",[LANGUAGE,LEVEL,CAMERA,MOUSE]],["Controls",[REBIND,SPEED,INVERT,RUMBLE]],["Picture",[QUALITY,SHADOWS,EDGES,FRAMES,VSYNC,SCREEN]],
	["Sound",[SOUND,MUSIC,NOISES]],["Comfort",[PANELS,TEXT,COLOURS,EFFECTS,IMPACT]]]
const HINTS = ["Choose the height and distance behind the spirit.","Adjust camera speed for mouse and right stick.",
	"Turn off camera shake and changes in field of view.","Light reduces shadows, surface detail, particles and viewing distance.",
	"Mute the whole game without losing your mix.","Adjust the score, including its combat rhythm.",
	"Adjust the world, menus, footsteps and attack cues.","Reverse vertical camera movement on mouse and stick.",
	"Turn off the brief pause on strong hits and perfect dodges.","Free look: move the mouse to look, left click strikes, right click casts.",
	"Choose the language of the whole game.","Gentle: more flames, slower blows, sword hits heal. Balanced: heavy blows cost two flames. Fierce: faster, and no help.",
	"Let the gamepad shake on hits, parries and explosions.","Makes letters and carvings easier to read.",
	"Adds bright outlines and shapes, so no danger is told by colour alone.","Turn shadows off to gain a lot of speed.",
	"Clean, soft edges, as fine as your computer can draw them.","A lower limit keeps the computer cool and quiet.","Stops the picture from tearing.",
	"Play on the whole screen.","Give every action the key you like.",
	"When needed: flames, tools and tasks show up as they change, or when you stand still."]
# Settings drawn as four small bars.
const MIXES = [MUSIC,NOISES]
const RATES = [0,30,60,120]
const MODES = ["Gentle","Balanced","Fierce"]
# How each difficulty bends a fight.
#   hp      foe strength            tell    time to read a blow
#   parry   room to parry           hearts  hearts added
#   mercy   seconds of safety after being hit
#   owed    time to win a heart back, and dear: how much dearer each one gets
#   blows   whether plain hits win it back, or only a parry or a perfect dodge
#   heavy   hearts a heavy blow takes
#   breath  hearts given back when a champion changes its verse
#   pause   seconds of quiet between two attacks
#   crowd   how much of a wave may be on the floor at once
#   rest    how long a champion is out of breath after its phrase
#   tonic   seconds between two hearts won by tricks: flowers, manners, seeds
const TERMS = [
	{"hp":.72,"tell":1.32,"parry":1.55,"hearts":2,"mercy":1.9,"owed":1.5,"breath":2,"dear":0.0,"blows":true,"heavy":1,"pause":.70,"crowd":2.6,"rest":4.4,"tonic":9.0},
	{"hp":1.0,"tell":1.0,"parry":1.0,"hearts":0,"mercy":1.0,"owed":1.0,"breath":0,"dear":1.0,"blows":false,"heavy":2,"pause":.30,"crowd":3.1,"rest":3.5,"tonic":30.0},
	{"hp":1.2,"tell":.84,"parry":.85,"hearts":0,"mercy":.8,"owed":.8,"breath":0,"dear":1.0,"blows":false,"heavy":2,"pause":.12,"crowd":3.8,"rest":2.8,"tonic":45.0}]
var game
var sheet = 0
var level = 1
var rumble = true
var large = false
var aid = false
var quiet = true
var shadows = true
var edges = true
var frames = 0
var vsync = true
var waiting = -1
var clarity = preload("res://game/clarity.gd").new()

func terms(): return TERMS[level]

func read(key,fallback): return game.config.get_value("prefs",key,fallback)

func restore():
	Tongue.choose(read("language",Tongue.native()))
	level = clampi(read("level",1),0,2)
	rumble = read("rumble",true)
	large = read("large",false)
	aid = read("colour_aid",false)
	quiet = read("quiet",true)
	shadows = read("shadows",true)
	edges = read("edges",true)
	frames = clampi(read("frames",0),0,3)
	vsync = read("vsync",true)
	Keys.load_from(read("keys",{}))
	game.sound.mute(read("mute",false))
	game.sensitivity = read("sensitivity",1.0)
	game.invert_y = read("invert_y",false)
	game.impact_pause = read("impact_pause",true)
	game.sound.music_level = clampi(read("music_level",4),0,4)
	game.sound.effects_level = clampi(read("effects_level",4),0,4)
	game.low = read("lite",game.low)
	game.free_look = read("free_look",true)
	game.camera.still_view = read("still",false)
	game.camera.preset = clampi(read("camera",0),0,2)
	if DisplayServer.get_name()!="headless":
		if read("full_screen",false): game.get_window().mode = Window.MODE_FULLSCREEN
		elif opens_small(): game.get_window().mode = Window.MODE_MAXIMIZED
	clarity.setup(game)
	picture()

# Nobody has chosen a size yet: a window of its own takes the room there is.
# Inside the editor, and for whoever asked for a size, it is left alone.
func opens_small():
	var args = OS.get_cmdline_args()
	return not Engine.is_embedded_in_editor() and not "-s" in args and not "--resolution" in args and game.get_window().mode==Window.MODE_WINDOWED

func store():
	for pair in [["language",Tongue.lang],["level",level],["rumble",rumble],["large",large],["colour_aid",aid],["quiet",quiet],["shadows",shadows],["edges",edges],
		["frames",frames],["vsync",vsync],["keys",Keys.changed()],["mute",game.sound.muted],["sensitivity",game.sensitivity],["invert_y",game.invert_y],
		["impact_pause",game.impact_pause],["music_level",game.sound.music_level],["effects_level",game.sound.effects_level],["lite",game.low],
		["free_look",game.free_look],["still",game.camera.still_view],["camera",game.camera.preset],["full_screen",is_full()]]:
		game.config.set_value("prefs",pair[0],pair[1])
	game.save_failed = game.config.save(game.save_path)!=OK

func is_full(): return game.get_window().mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN]

func full(on): game.get_window().mode = Window.MODE_FULLSCREEN if on else Window.MODE_WINDOWED

func picture():
	var low = game.low
	game.island.sun.shadow_enabled = shadows and not low
	game.island.light_mode = low
	if game.island.environment.adjustment_enabled:
		game.island.environment.glow_enabled = not low
	RenderingServer.global_shader_parameter_set("story_relief",0.0 if low else 1.0)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW if low else RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	clarity.use(edges and not low)
	game.camera.far = 58 if low else 99
	Engine.max_fps = RATES[frames]
	if DisplayServer.get_name()!="headless": DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)

func change(id,step=1):
	match id:
		CAMERA:
			game.camera.preset = posmod(game.camera.preset+step,3)
			game.camera.reset_view()
		SPEED:
			var rates = [.7,1.0,1.38]
			var current = 1 if game.sensitivity==1 else (2 if game.sensitivity>1 else 0)
			game.sensitivity = rates[posmod(current+step,3)]
		EFFECTS: game.camera.still_view = not game.camera.still_view
		QUALITY: game.low = not game.low
		SOUND: game.sound.mute(not game.sound.muted)
		MUSIC: game.sound.music_level = posmod(game.sound.music_level+step,5)
		NOISES: game.sound.effects_level = posmod(game.sound.effects_level+step,5)
		INVERT: game.invert_y = not game.invert_y
		IMPACT: game.impact_pause = not game.impact_pause
		MOUSE: game.free_look = not game.free_look
		LANGUAGE:
			var all = Tongue.LANGUAGES.keys()
			Tongue.choose(all[posmod(all.find(Tongue.lang)+step,all.size())])
		LEVEL:
			level = posmod(level+step,3)
			game.health = mini(game.health,game.max_hearts())
		RUMBLE:
			rumble = not rumble
			shake(.5,.5,.25)
		TEXT: large = not large
		COLOURS: aid = not aid
		PANELS: quiet = not quiet
		SHADOWS: shadows = not shadows
		EDGES: edges = not edges
		FRAMES: frames = posmod(frames+step,4)
		VSYNC: vsync = not vsync
		SCREEN: full(not is_full())
	if id in [QUALITY,SHADOWS,EDGES,FRAMES,VSYNC]: picture()
	store()

func rows(): return SHEETS[sheet][1]

func turn_page(step):
	sheet = posmod(sheet+step,SHEETS.size())
	game.slot = 0

func volume(id): return {MUSIC:game.sound.music_level,NOISES:game.sound.effects_level}[id]

func label(id):
	var yes = func(on): return "On" if on else "Off"
	match id:
		CAMERA: return "Camera   /   "+game.camera.VIEWS[game.camera.preset]
		SPEED: return "Turn speed   /   "+("Normal" if game.sensitivity==1 else "Fast" if game.sensitivity>1 else "Slow")
		EFFECTS: return "Camera effects   /   "+yes.call(not game.camera.still_view)
		QUALITY: return "Graphics   /   "+("Light" if game.low else "Full")
		SOUND: return "Sound   /   "+yes.call(not game.sound.muted)
		MUSIC: return "Music   /   %d%%"%(25*game.sound.music_level)
		NOISES: return "Effects   /   %d%%"%(25*game.sound.effects_level)
		INVERT: return "Invert vertical look   /   "+yes.call(game.invert_y)
		IMPACT: return "Impact pause   /   "+yes.call(game.impact_pause)
		MOUSE: return "Story mouse   /   "+("Free look" if game.free_look else "Hold to turn")
		LANGUAGE: return "Language   /   "+Tongue.LANGUAGES[Tongue.lang]
		LEVEL: return "Difficulty   /   "+MODES[level]
		RUMBLE: return "Vibration   /   "+yes.call(rumble)
		TEXT: return "Text size   /   "+("Large" if large else "Normal")
		PANELS: return "On screen   /   "+("When needed" if quiet else "Always")
		COLOURS: return "Colour aid   /   "+yes.call(aid)
		SHADOWS: return "Shadows   /   "+yes.call(shadows and not game.low)
		EDGES: return "Smooth edges   /   "+yes.call(edges and not game.low)
		FRAMES: return "Frame limit   /   "+("None" if frames==0 else str(RATES[frames]))
		VSYNC: return "Steady picture (V-Sync)   /   "+yes.call(vsync)
		SCREEN: return "Full screen   /   "+yes.call(is_full())
	return "Change the keys"

func items():
	var list = []
	for id in rows(): list.append(label(id))
	return list+["Back"]

# --- Keys -----------------------------------------------------------------

func key_items():
	var list = []
	for a in Keys.ACTIONS: list.append(a[0])
	return list+["Restore every key","Back"]

func pick_key(i):
	if i<Keys.ACTIONS.size(): waiting = i
	elif i==Keys.ACTIONS.size():
		Keys.reset()
		store()

func give_key(code):
	var i = waiting
	waiting = -1
	if code!=KEY_ESCAPE and Keys.bind(Keys.ACTIONS[i][1],code):
		store()
		return true
	return false

# --- Gamepad --------------------------------------------------------------

func shake(weak,strong,seconds):
	if rumble and game.pad: Input.start_joy_vibration(game.port,weak,strong,seconds)
