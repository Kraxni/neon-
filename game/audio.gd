extends Node
## The exploration piece continues under short, phase-locked arrangements.
## The Keeper's faster score uses its own transport and a crossfade.
const Map = preload("res://game/chart.gd")
const T = preload("res://game/tidemirrors.gd")
const W = preload("res://game/west.gd")
const SCORE = ["isles","guardian","bronze","blossom","kites","returning","procession","tideglass"]
const PARTS = ["bronze","blossom","kites","returning","procession","rill","breeze","tideglass","undercurrent"]
const BASE_DB = [-7.5,-7.5,-20.0,-23.0,-25.0,-23.0,-18.0,-17.0]
const REGION = [-1,2,3,4,5]
# The noises of a fight, made by tools/blows.py. Several takes each: whichever
# was heard last sits the next one out.
const TAKES = {"swing_fire":3,"swing_water":3,"swing_nature":3,"swing_wind":3,"hit_fire":3,"hit_water":3,"hit_nature":3,"hit_wind":3,
	"heavy":3,"parry":3,"block":3,"crack":3,"hurt":3,"pop":3,"slam":3,"slip":1,"rise":1,"tell":1,"back":1}
const TOOLS = ["fire","water","nature","wind"]
var heard = {}
const VOLUMES = [0.0,.25,.50,.75,1.0]
var music
var tracks = []
var levels = [1.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0]
var voices = []
var space = []
var ambient = []
var clips = {}
var voice = 0
var source = 0
var muted = false
var battle = false
var music_level = 4
var effects_level = 4:
	set(value):
		effects_level = clampi(value,0,4)
		# Keep the tail of an already playing chime on the player's fader.
		for fx in voices+space:
			if fx.has_meta("level"): fx.volume_db = fx.get_meta("level")+gain_db(effects_level)
var ending = false
var story
var speech
var duck = 1.0
var silent_driver = false
var region_track = -1
var bird_time = 8.5
var rng = RandomNumberGenerator.new()

# Blows land a little softer while somebody is shouting advice.
func aside(): return 4.5*float(speech!=null and speech.speaking())

func gain_db(level):
	return linear_to_db(VOLUMES[level]) if level>0 else -100.0

func _ready():
	rng.seed = 463501
	silent_driver = DisplayServer.get_name()=="headless"
	# A busy moment is allowed to be loud, never to crackle.
	if AudioServer.get_bus_effect_count(0)==0:
		var ceiling = AudioEffectHardLimiter.new()
		ceiling.ceiling_db = -1.0
		AudioServer.add_bus_effect(0,ceiling)
	for id in ["isles","guardian","fire","water","nature","wind","jump","dash","hit","ouch","warn","foot","fall","chime","seed","shift","open","win"]+["story/clear","story/gift","story/triumph"]:
		clips[id] = load("res://audio/"+id+".ogg")
	for id in PARTS+["soil","timber","cobble","wading","tinkle","answer","plate","downbeat","warble","facet","dive"]:
		var sample = load("res://audio/"+id+".wav")
		if id in PARTS:
			sample.loop_mode = AudioStreamWAV.LOOP_FORWARD
			sample.loop_end = roundi(sample.get_length()*sample.mix_rate)
		clips[id] = sample
	for id in TAKES:
		for i in TAKES[id]: clips["%s_%d"%[id,i]] = load("res://audio/combat/%s_%d.wav"%[id,i])
	clips.isles.loop = true
	clips.guardian.loop = true
	for i in SCORE.size():
		var layer = AudioStreamPlayer.new()
		add_child(layer)
		layer.stream = clips[SCORE[i]]
		layer.volume_db = -80
		tracks.append(layer)
	music = tracks[0]
	for i in 12:
		var fx = AudioStreamPlayer.new()
		add_child(fx)
		voices.append(fx)
	for i in 8: space.append(emitter(8.5,36))
	environment("rill",W.SPRING+Vector3.UP,-17,13)
	environment("breeze",W.RETURN+Vector3.UP,-20,14)
	environment("rill",Vector3(Map.stream_x(-7),.44,-7.2),-19,11.0)
	environment("rill",Vector3(Map.stream_x(4),.23,4),-24,7.0)
	for side in [-1,1]:
		environment("rill",Map.CENTERS[1]+Vector3(8.6*side,.45,-1),-22,12.2)
		environment("breeze",Map.CENTERS[3]+Vector3(8*side,4,-6),-22,14.5)
	environment("breeze",Map.HAVEN+Vector3(2,2,0),-27,12)
	environment("breeze",Map.CENTERS[2]+Vector3(-4,3,3),-27,12)
	environment("undercurrent",T.CENTER+Vector3(-6,4,6),-21,19)
	environment("undercurrent",T.CENTER+Vector3(7,4,-6),-23,19)
	story = preload("res://game/story_sound.gd").new()
	add_child(story)
	story.setup(silent_driver)
	speech = preload("res://game/speech.gd").new()
	add_child(speech)
	speech.setup(silent_driver)
	play_song(false)

func emitter(unit:float,reach:float):
	var speaker = AudioStreamPlayer3D.new()
	add_child(speaker)
	speaker.unit_size = unit
	speaker.max_distance = reach
	speaker.max_db = -3
	speaker.panning_strength = 1.34
	return speaker

func environment(id,pos,volume,reach):
	var speaker = emitter(reach*.42,reach*1.61)
	speaker.position = pos
	speaker.stream = clips[id]
	ambient.append([speaker,volume,rng.randf()*speaker.stream.get_length()])

func play_song(fight):
	battle = fight

func _process(dt):
	if ending or not is_inside_tree(): return
	mix(dt,get_parent())

func mix(dt,game):
	var menu = game.mode in ["shop","smith","tally","board","coats","album","favour","photo","result","pause","settings","guide","help","atlas","loom","mastery","lost"]
	var title = game.mode in ["title","bonus","story","story_confirm","stories"] or (game.mode in ["guide","help","settings","keys"] and game.previous in ["title","bonus"])
	var combat = not title and not game.battle.enemies.is_empty()
	var boss = battle and combat
	region_track = -1 if title else REGION[game.stage]
	if game.garden.inside: region_track = 5
	if game.hollow.inside and not title: region_track = 2 if game.player.position.x> -42 else 4
	if game.stage==4 and not game.quiet: region_track = -1
	var tale = game.saga.active and not title
	if tale: region_track = -1
	if game.archive.inside: region_track=7
	var music_gain = VOLUMES[music_level]*(.62 if menu else 1.0)
	# The band leans back while somebody is talking.
	if title or game.mode=="lost": speech.hush()
	var held = not game.mode in ["play","talk"]
	speech.tick(dt,held)
	duck = move_toward(duck,(.26 if combat else .5) if speech.speaking() and not held else 1.0,dt*2.6)
	story.mix(dt,game,music_gain*duck if tale or title else 0.0)
	for i in tracks.size():
		var goal = 0.0
		if i==0: goal = 0.0 if boss else (.77 if region_track>=0 else 1.0)
		if i==0 and region_track==7: goal=.21
		if i==1 and boss: goal = 1.0
		if i==region_track: goal = 1.0
		if i==6 and combat and not boss and not menu: goal = 1.0 if game.guarding else .73
		if tale or title: goal = 0.0
		levels[i] = move_toward(levels[i],goal,dt*(1.24 if i==6 else .76))
		if silent_driver: continue
		var layer = tracks[i]
		if levels[i]<=0 and i>0:
			if layer.playing: layer.stop()
			continue
		layer.volume_db = BASE_DB[i]+linear_to_db(maxf(.0001,music_gain*sin(levels[i]*PI*.5)))
		if not layer.playing:
			var beat = 0.0
			if i>1: beat = fposmod(music.get_playback_position(),layer.stream.get_length())
			layer.play(beat)
	if silent_driver: return
	for item in ambient:
		var speaker = item[0]
		var distance = game.camera.position.distance_to(speaker.position)
		if distance>speaker.max_distance+2 or title:
			if speaker.playing: speaker.stop()
		else:
			speaker.volume_db = item[1]+gain_db(effects_level)-(6.0 if menu else 0.0)
			if not speaker.playing: speaker.play(item[2])
	if combat or menu or title or game.archive.inside: return
	bird_time -= dt
	if bird_time<=0:
		bird_time = rng.randf_range(7.2,15)
		var side = Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)
		cue_at("warble",game.player.position+side*7+Vector3.UP*3.25,rng.randf_range(.73,1.35),-24)

func clip(id):
	if not TAKES.has(id): return clips[id]
	var i = 0
	if TAKES[id]>1: i = (heard.get(id,0)+1+rng.randi()%(TAKES[id]-1))%TAKES[id]
	heard[id] = i
	return clips["%s_%d"%[id,i]]

func cue(id,pitch=1.0,volume=-8.0):
	if ending or effects_level==0 or silent_driver: return
	var fx = voices[voice]
	voice = (voice+1)%voices.size()
	fx.stream = clip(id)
	fx.pitch_scale = pitch
	fx.set_meta("level",volume)
	fx.volume_db = volume+gain_db(effects_level)-aside()
	fx.play()

# A flourish belongs to the score: the tune steps back and it lands in key.
func flourish(id,level=9):
	cue("story/"+id,pow(2.0,story.TUNING.get(level,0)/12.0),-4.0)
	story.hush = 3.0

func cue_at(id,p,pitch=1.0,volume=-8.0):
	if ending or effects_level==0 or silent_driver: return
	var fx = space[source]
	source = (source+1)%space.size()
	fx.position = p
	fx.reset_physics_interpolation()
	fx.stream = clip(id)
	fx.pitch_scale = pitch
	fx.set_meta("level",volume)
	fx.volume_db = volume+gain_db(effects_level)-aside()
	fx.play()

func surface(stage,p):
	if p.distance_squared_to(T.CENTER)<16.*16.: return "tinkle"
	if stage==0 and p.x< -19 and p.z> -17:
		if p.x< -38 and p.x> -44: return "soil"
		return "tinkle" if p.y>6 else "cobble"
	if Map.wet_feet(stage,p): return "wading"
	if p.distance_to(Map.HAVEN)<Map.GARDEN_RADIUS: return "soil"
	var v = Map.flat(p-Map.CENTERS[stage])
	if v.length()>Map.RADII[stage]-.93:
		if stage in [1,2,3] and v.dot(Map.side(stage))>Map.RADII[stage]-1.2: return "tinkle"
		return "timber"
	return "cobble" if absf(v.x)<1.58 or stage==4 else "soil"

func step(id,landing,speed):
	var pitch = rng.randf_range(.93,1.11)*(.72 if landing else 1.0)
	cue(id,pitch,(-14 if landing else -22)+minf(2.0,speed*.26))

func mute(value):
	muted = value
	AudioServer.set_bus_mute(0,muted)

func stop_all():
	ending = true
	for fx in tracks+voices+space+story.players.values()+story.talkers+[speech.player]:
		fx.stop()
		fx.stream = null
	for item in ambient:
		item[0].stop()
		item[0].stream = null

func _exit_tree():
	# Window closes normally drain in leave(). A direct tree exit can coincide
	# with a pending mix. Release the voices before the audio server shuts down.
	if ending: return
	stop_all()
	if not silent_driver and not OS.has_feature("web"):
		var tail = clampf(AudioServer.get_time_to_next_mix()+AudioServer.get_output_latency()*2,.025,.09)
		OS.delay_msec(ceili(tail*1000))
