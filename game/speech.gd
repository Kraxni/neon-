extends Node
## Who says what out loud. The recordings live in audio/voices, one bank for
## each person and language: a length, a table of contents in JSON, and the
## takes one after another. tools/voices makes them, and packs an actor's
## recordings just as happily.
const Tongue = preload("res://game/tongue.gd")
const Script_ = preload("res://game/saga_script.gd")
const Moments = preload("res://game/moments.gd")
const Wagers = preload("res://game/wagers.gd")
const FOLDER = "res://audio/voices/%s_%s.bank"
const PEOPLE = ["wick","bombazine","nettle","tock","vesper","almanac","morning","shadow"]
# The most falls anybody is still counting out loud.
const COUNTED = 30
# How the mouth sits for each letter of a take's outline: see perform.py.
const SHAPES = {"0":"rest","1":"grin","2":"round","3":"open"}
const BEAT = .05
# What the keepers of the shop say, wherever they stand.
const SHOP = [["tock","You are %d seconds short. I counted twice, and got two answers."],["vesper","You are %d seconds short. I counted twice, and got two answers."],
	["tock","Sold! There is a ninety-nine percent chance you will adore it."],["vesper","I believe that is the correct amount. Tock left a note. It is mostly percentages."],
	["wick","Psst! There’s a crack in the minute. I came out of one JUST like that. Something’s glinting in there!"],
	["wick","Again? Right. Take some of mine. I was only using it to be warm."],["wick","WIND! The purple one! It jumps twice! I keep SAYING!"],
	["tock","That hour has not been restored yet. There is a waiting list."],["wick","Shh! It is going to sing. Watch the order."],
	["wick","THERE you are! Everybody, this is Dally. Dally was invited to yesterday."]]
# Prices change all the time, so nobody reads the figure aloud.
const ALOUD = {"You are %d seconds short. I counted twice, and got two answers.":"You are a few seconds short. I counted twice, and got two answers."}
# The one in charge, for faces that want to know how to hold their mouths.
static var live
var level = 4
var banks = {}
var digits = RegEx.create_from_string("\\d+")
var player
var who = ""
var outline = ""
var length = 0.0
var left = 0.0
var muted = false
# Lines nobody has recorded, for the tests.
var unread = {}

# --- The script ------------------------------------------------------------

static func key(speaker,text): return (speaker+"|"+text).md5_text().substr(0,12)

static func gather(list,out):
	for item in list:
		if item is Dictionary:
			if item.has("say"): gather(item.say,out)
			for o in item.get("options",[]): gather(o[2],out)
		elif item[0]!="hero":
			var mood = item[2] if item.size()>2 else ""
			if "{total}" in item[1]:
				for n in range(0,60,2): out.append([item[0],item[1],mood,str(n)])
			else: out.append([item[0],item[1],mood])

static func script():
	var out = []
	for list in Script_.SCENES.values()+Script_.ASIDES.values()+Script_.BANTER.values()+[Script_.COLD]+Script_.TAUNTS.values(): gather(list,out)
	for speaker in Script_.CHAT:
		for page in Script_.CHAT[speaker]:
			for text in page: out.append([speaker,text,""])
	for ride in Moments.RIDES.values()+Moments.CHASES.values()+Moments.DECKS.values():
		for item in ride.get("says",[]): out.append([item[1],item[2],"shock" if item[1]!="vesper" else ""])
	for text in Script_.CHEERS+Script_.PARRIES+Wagers.NEXT: out.append(["wick",text,"happy"])
	for speaker in Script_.CALLS:
		for page in Script_.CALLS[speaker]:
			for text in page: out.append([speaker,text,{"nettle":"proud","tock":"scared","bombazine":"happy","vesper":"soft","almanac":"happy"}[speaker]])
	for speaker in Script_.JOINS: out.append([speaker,Script_.JOINS[speaker][0],Script_.JOINS[speaker][1]])
	for text in Script_.MEETINGS.values(): out.append(["wick",text,"scared"])
	for n in range(1,COUNTED+1):
		out.append(["wick",Script_.FALLS[n%Script_.FALLS.size()]%n,"sly"])
		out.append(["wick",Script_.COLD_FALLS[n%Script_.COLD_FALLS.size()]%n,"sad"])
		out.append(["vesper",Script_.QUIET_FALLS[n%Script_.QUIET_FALLS.size()]%n,"soft"])
	for item in SHOP: out.append([item[0],item[1],"shock" if item[1].begins_with("THERE") or item[1].begins_with("Psst") else ""])
	# A look is not a line.
	var letters = RegEx.create_from_string("[A-Za-z]")
	return out.filter(func(q): return letters.search(q[1])!=null)

# The same words with today's sum written in.
static func filled(item,text): return text.replace("{total}",item[3]) if item.size()>3 else text

# --- The recordings --------------------------------------------------------

func setup(quiet):
	muted = quiet
	live = self
	player = AudioStreamPlayer.new()
	add_child(player)

func bank(speaker):
	var id = Tongue.lang+"_"+speaker
	if banks.has(id): return banks[id]
	var book = {}
	var f = FileAccess.open(FOLDER%[Tongue.lang,speaker],FileAccess.READ)
	if f:
		var size = f.get_32()
		book = JSON.parse_string(f.get_buffer(size).get_string_from_utf8())
		for k in book: book[k][0] = int(book[k][0])+4+size
	banks[id] = book
	return book

# Word for word, or else with the figure left out.
func take(speaker,text):
	var book = bank(speaker)
	return book.get(key(speaker,text),book.get(key(speaker,digits.sub(text,"%d",true))))

func stream(speaker,text):
	var t = take(speaker,text)
	if t==null: return null
	var f = FileAccess.open(FOLDER%[Tongue.lang,speaker],FileAccess.READ)
	f.seek(t[0])
	return AudioStreamOggVorbis.load_from_buffer(f.get_buffer(int(t[1])))

# Says it, and tells how long it takes. Nothing recorded, or voices off: 0.
func say(speaker,text,db=0.0):
	hush()
	if level==0 or speaker=="hero": return 0.0
	var t = take(speaker,text)
	if t==null:
		unread[speaker+": "+text] = true
		return 0.0
	who = speaker
	length = t[2]
	left = length
	outline = t[3]
	if not muted:
		player.stream = stream(speaker,text)
		player.volume_db = db+get_parent().gain_db(level)
		player.play()
	return length

func hush():
	left = 0.0
	outline = ""
	who = ""
	if player and player.playing: player.stop()

func speaking(): return left>0

func _exit_tree():
	if live==self: live = null

func tick(dt,held):
	if player.stream_paused!=held: player.stream_paused = held
	if held or left<=0: return
	left -= dt
	if left<=0:
		outline = ""
		who = ""

# The mouth right now, or "" for somebody who is not the one talking.
static func lips(speaker): return live.mouth(speaker) if is_instance_valid(live) else ""

func mouth(speaker):
	if left<=0 or speaker!=who or outline=="": return ""
	return SHAPES[outline[clampi(int((length-left)/BEAT),0,outline.length()-1)]]
