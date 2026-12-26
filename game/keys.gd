extends RefCounted
## Which key does what. The game is written for the default keys; a player's own
## choice is translated to them on the way in, and back on the way to the screen.
const Tongue = preload("res://game/tongue.gd")
const ACTIONS = [["Forward",KEY_W],["Backward",KEY_S],["Step left",KEY_A],["Step right",KEY_D],["Jump",KEY_SPACE],["Dodge roll",KEY_SHIFT],
	["Strike",KEY_H],["Weapon’s own art",KEY_G],["Cast",KEY_J],["Charged cast",KEY_L],["Nova",KEY_R],["Use, read",KEY_F],
	["Lock",KEY_T],["Next target",KEY_X],["Ring for another of you",KEY_Z],["Map, hold the minute",KEY_V],["Mastery",KEY_P],["Turn left",KEY_Q],["Turn right",KEY_E],
	["Reset camera",KEY_C],["Sprint",KEY_K],["Walk",KEY_CTRL],["Mute",KEY_M]]
const FIXED = [KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER,KEY_TAB,KEY_1,KEY_2,KEY_3,KEY_4,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_F11,KEY_F3]
const NAMED = {KEY_SPACE:"Space",KEY_SHIFT:"Shift",KEY_CTRL:"Ctrl",KEY_ALT:"Alt",KEY_ENTER:"Enter"}
static var bound = {}
static var owner = {}

static func _static_init(): reset()

static func reset():
	bound = {}
	for a in ACTIONS: bound[a[1]] = a[1]
	index()

static func index():
	owner = {}
	for code in bound: owner[bound[code]] = code

# The default key a pressed key stands for. Unbound defaults do nothing.
static func source(code):
	if owner.has(code): return owner[code]
	return 0 if bound.has(code) else code

static func down(code): return Input.is_physical_key_pressed(bound.get(code,code))

# Two actions never share a key: the old owner takes the key that came free.
static func bind(code,fresh):
	if fresh in FIXED or fresh==0 or not bound.has(code): return false
	if owner.has(fresh): bound[owner[fresh]] = bound[code]
	bound[code] = fresh
	index()
	return true

static func load_from(table):
	reset()
	for code in table:
		if bound.has(int(code)) and int(table[code])>0: bound[int(code)] = int(table[code])
	# An action newer than the save may want a key the player has given to
	# another. It takes one that nobody is using instead.
	for a in ACTIONS:
		if bound[a[1]]!=a[1] or bound.values().count(a[1])<2: continue
		var spare = ACTIONS.filter(func(q): return not bound.values().has(q[1]))
		if not spare.is_empty(): bound[a[1]] = spare[0][1]
	index()
	if owner.size()!=bound.size(): reset()

static func changed():
	var out = {}
	for code in bound: if bound[code]!=code: out[code] = bound[code]
	return out

# What is printed on the key, on this keyboard.
static func label(code):
	var real = bound.get(code,code)
	if NAMED.has(real): return NAMED[real]
	var shown = DisplayServer.keyboard_get_label_from_physical(real) if DisplayServer.get_name()!="headless" else real
	return OS.get_keycode_string(shown if shown!=0 else real)

# "{H}" in a sentence becomes the key that strikes.
static func fill(s):
	if not "{" in s: return s
	for a in ACTIONS:
		var token = "{"+(NAMED[a[1]] if NAMED.has(a[1]) else OS.get_keycode_string(a[1]))+"}"
		if token in s: s = s.replace(token,Tongue.of(label(a[1])))
	return s
