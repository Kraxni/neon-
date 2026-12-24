extends RefCounted
## The game thinks in English and speaks whatever the player reads. Every string
## that reaches the screen passes through of(): first as a whole, then with its
## numbers set aside, then piece by piece around the separators.
const LANGUAGES = {"en":"English","fr":"Français"}
const BOOKS = {"fr":preload("res://game/tongue_fr.gd").LINES}
# Sentences built around a name. {} is the name, itself translated.
const MOULDS = {"fr":[
	["Talk to ","","Parler à {}"],["Enter ","","Entrer : {}"],["This crystal wants ","","Ce cristal veut : {}"],
	["This crystal wants ",".","Ce cristal veut : {}"],
	[""," has put ten seconds by for you","{} t’a mis dix secondes de côté"],[""," returns in a later hour","{} : dans une heure prochaine"],
	["Cross to ","","Va vers : {}"],["Switch to "," first","Passe d’abord à : {}"],["Switch to ","","Passe à : {}"],["Use ","","Utilise : {}"],
	[""," awakened","{} : éveil"],["Release ","","Relâche {}"],[""," ready","{} : prêt"],["Find ","","Trouve : {}"],
	[""," verse","{} couplet"],["Play ","","Joue : {}"],["Attune ","","Accorder : {}"],[""," mastery","{} : maîtrise"],
	[""," coat","Manteau : {}"],["Turn with ","","Tourner avec : {}"],["Light the far "," shell. Start with the mirror by the source.","Éclaire la coquille : {}. Commence par le miroir près de la source."]]}
static var lang = "en"
static var memo = {}
static var missing = {}
static var digits = RegEx.create_from_string("\\d+")
# Wide gaps part a line first; a lone slash only when nothing wider is left.
static var joints = [RegEx.create_from_string("\\s{2,}(?:[/•:]\\s+)?"),RegEx.create_from_string("\\s+[/•:]\\s+")]

static func choose(code):
	lang = code if LANGUAGES.has(code) else "en"
	memo.clear()

# The language of the player's own machine, when the game speaks it.
static func native():
	var here = OS.get_locale_language()
	return here if LANGUAGES.has(here) else "en"

static func of(s):
	if lang=="en" or not s is String or s=="": return s
	if memo.has(s): return memo[s]
	var out = render(s)
	if out==null:
		if s.length()>3: missing[s] = true
		out = s
	if memo.size()>900: memo.clear()
	memo[s] = out
	return out

static func exact(s):
	var book = BOOKS[lang]
	if book.has(s): return book[s]
	var found = digits.search_all(s)
	if found.is_empty(): return null
	var shape = digits.sub(s,"#",true)
	if not book.has(shape): return s if shape.strip_edges().replace("#","").strip_edges() in ["","/",":","%"] else null
	var parts = book[shape].split("#")
	var out = parts[0]
	for i in range(1,parts.size()): out += (found[i-1].get_string() if i<=found.size() else "")+parts[i]
	return out

static func render(s):
	var whole = exact(s)
	if whole!=null: return whole
	var bare = s.strip_edges()
	if bare!=s:
		var inner = render(bare)
		if inner==null: return null
		return s.substr(0,s.find(bare))+inner+s.substr(s.find(bare)+bare.length())
	var cuts = joints[0].search_all(s)
	if cuts.is_empty(): cuts = joints[1].search_all(s)
	if cuts.size()>0:
		var out = ""
		var at = 0
		var known = false
		for cut in cuts:
			var piece = render(s.substr(at,cut.get_start()-at))
			known = known or piece!=null
			out += (piece if piece!=null else s.substr(at,cut.get_start()-at))+cut.get_string()
			at = cut.get_end()
		var tail = render(s.substr(at))
		if tail==null and not known: return null
		return out+(tail if tail!=null else s.substr(at))
	for m in MOULDS[lang]:
		if s.length()>m[0].length()+m[1].length() and s.begins_with(m[0]) and s.ends_with(m[1]):
			var name = s.substr(m[0].length(),s.length()-m[0].length()-m[1].length())
			var inside = render(name)
			return join(m[2],inside if inside!=null else name)
	return null

# "à Le Soir" is "au Soir".
static func join(mould,name):
	var out = mould.replace("{}",name).replace(" :","\u00a0:")
	return out.replace("à Le ","au ").replace("à L’","à l’")
