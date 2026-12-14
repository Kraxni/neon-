extends Node
var music = AudioStreamPlayer.new()
var voices = []
var clips = {}
var voice = 0
var muted = false
var battle = false

func _ready():
	add_child(music)
	for i in 12:
		var fx = AudioStreamPlayer.new()
		add_child(fx)
		voices.append(fx)
	for id in ["isles","guardian","fire","water","nature","wind","jump","dash","hit","ouch","warn","foot","fall","chime","seed","shift","open","win"]:
		clips[id] = load("res://audio/"+id+".ogg")
	play_song(false)

func play_song(fight):
	battle = fight
	music.stream = clips.guardian if battle else clips.isles
	music.stream.loop = true
	music.volume_db = -13
	if DisplayServer.get_name()!="headless": music.play()

func cue(id, pitch=1.0, volume=-8.0):
	var fx = voices[voice]
	voice = (voice+1)%voices.size()
	fx.stream = clips[id]
	fx.pitch_scale = pitch
	fx.volume_db = volume
	if DisplayServer.get_name()!="headless": fx.play()

func mute(value):
	muted = value
	AudioServer.set_bus_mute(0,muted)

func stop_all():
	music.stop()
	for fx in voices: fx.stop()
