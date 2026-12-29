class_name PortraitLibrary
extends RefCounted

# ==============================================================================
# ANIME ULTIMATE NAKAMA — Lazy-Loaded Character Portrait Library (Android Safe)
# Maps 28 characters x 7 emotions (196 portraits, 256x256 PNG) with an LRU cache
# capped at MAX_CACHED textures to keep mobile VRAM usage minimal (~4 MB peak).
# Also auto-resolves legacy dialogue speakers & emotions for existing quests.
# ==============================================================================

const BASE_DIR := "res://assets/portraits"
const VALID_EXPRS := ["neutral", "happy", "angry", "surprised", "serious", "worried", "determined", "sad"]
const MAX_CACHED := 16

static var _cache: Dictionary = {}   # path -> Texture2D
static var _lru: Array[String] = []  # oldest -> newest

const SPEAKER_MAP := {
	"luffy": "luffy", "monkey d. luffy": "luffy",
	"zoro": "zoro", "roronoa zoro": "zoro",
	"sanji": "sanji", "vinsmoke sanji": "sanji",
	"nami": "nami",
	"shanks": "shanks",
	"whitebeard": "whitebeard", "edward newgate": "whitebeard",
	"law": "law", "trafalgar law": "law",
	"naruto": "naruto", "naruto uzumaki": "naruto",
	"kakashi": "kakashi", "kakashi hatake": "kakashi",
	"sasuke": "sasuke", "sasuke uchiha": "sasuke",
	"sakura": "sakura", "sakura haruno": "sakura",
	"itachi": "itachi", "itachi uchiha": "itachi",
	"gaara": "gaara",
	"madara": "madara", "madara uchiha": "madara",
	"goku": "goku", "son goku": "goku",
	"vegeta": "vegeta",
	"gohan": "gohan", "son gohan": "gohan",
	"piccolo": "piccolo",
	"frieza": "frieza",
	"trunks": "trunks", "future trunks": "trunks",
	"android 18": "a18", "a18": "a18", "18": "a18",
	"lucci": "lucci", "rob lucci": "lucci", "cp9": "lucci",
	"cell": "cell", "perfect cell": "cell", "omega": "cell",
	"buggy": "buggy",
	"arlong": "arlong",
	"zabuza": "zabuza",
	"shenron": "shenron",
	"ichigo": "ichigo", "ichigo kurosaki": "ichigo", "hollow zangetsu": "ichigo", "zangetsu": "ichigo",
	"aizen": "aizen", "sosuke aizen": "aizen",
	"grimmjow": "grimmjow", "grimmjow jaegerjaquez": "grimmjow",
	"urahara": "urahara", "kisuke urahara": "urahara",
	"kenpachi": "kenpachi", "kenpachi zaraki": "kenpachi", "captain kenpachi": "kenpachi",
	"scout": "scout", "informant": "scout", "technician": "scout", "makino": "nami", "sparring": "scout",
}

static func resolve_key(speaker: String, explicit_portrait := "") -> String:
	if explicit_portrait != "":
		var ep := explicit_portrait.to_lower().strip_edges()
		if SPEAKER_MAP.has(ep):
			return SPEAKER_MAP[ep]
		if ResourceLoader.exists("%s/%s/neutral.png" % [BASE_DIR, ep]):
			return ep
	var low := speaker.to_lower().strip_edges()
	if SPEAKER_MAP.has(low):
		return SPEAKER_MAP[low]
	for k in SPEAKER_MAP.keys():
		if low.contains(k):
			return SPEAKER_MAP[k]
	return "scout"

static func infer_expression(text: String, explicit_expr := "") -> String:
	var e := explicit_expr.to_lower().strip_edges()
	if VALID_EXPRS.has(e):
		return e
	var low := text.to_lower()
	if low.contains("?!") or low.contains("whoa") or low.contains("what?!") or low.contains("impossible"):
		return "surprised"
	if low.contains("crush") or low.contains("destroy") or low.contains("fool") or low.contains("dare") or low.contains("pay for"):
		return "angry"
	if low.contains("careful") or low.contains("danger") or low.contains("trap") or low.contains("hurry") or low.contains("worried"):
		return "worried"
	if low.contains("haha") or low.contains("great") or low.contains("welcome") or low.contains("thank") or low.contains("celebrate") or low.contains("nakama"):
		return "happy"
	if low.contains("let's go") or low.contains("won't lose") or low.contains("ready") or low.contains("stop them") or low.contains("promise"):
		return "determined"
	if low.contains("rift") or low.contains("anchor") or low.contains("mission") or low.contains("intel") or low.contains("plan"):
		return "serious"
	return "neutral"

static func get_portrait_path(speaker: String, text := "", explicit_portrait := "", explicit_expr := "") -> String:
	var key := resolve_key(speaker, explicit_portrait)
	var expr := infer_expression(text, explicit_expr)
	var p := "%s/%s/%s.png" % [BASE_DIR, key, expr]
	if ResourceLoader.exists(p):
		return p
	var fb := "%s/%s/neutral.png" % [BASE_DIR, key]
	return fb if ResourceLoader.exists(fb) else ""

static func get_portrait_texture(speaker: String, text := "", explicit_portrait := "", explicit_expr := "") -> Texture2D:
	var path := get_portrait_path(speaker, text, explicit_portrait, explicit_expr)
	if path == "":
		return null
	if _cache.has(path):
		_lru.erase(path)
		_lru.append(path)
		return _cache[path] as Texture2D
	var tex := load(path) as Texture2D
	if tex == null:
		return null
	_cache[path] = tex
	_lru.append(path)
	while _lru.size() > MAX_CACHED:
		var evict: String = _lru.pop_front()
		_cache.erase(evict)
	return tex

static func clear_cache() -> void:
	_cache.clear()
	_lru.clear()

static func get_cached_count() -> int:
	return _cache.size()
