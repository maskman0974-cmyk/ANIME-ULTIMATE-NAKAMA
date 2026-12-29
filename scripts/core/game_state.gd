class_name GameState
extends RefCounted

# ==============================================================================
# RUNTIME STATE, PROGRESSION ENGINE (MAX LV 50), 5-MEMBER PARTY & SAFE SAVE v2
# ==============================================================================
const SAVE_VERSION := 2
const SAVE_PATH := "user://anu_v2_save.json"
const BACKUP_PATH := "user://anu_v2_save.bak"
const LEGACY_V10_PATH := "user://anu_v10_save.json"
const MAX_LEVEL := 50
const MAX_PARTY := 5
const MAX_EQUIPPED_ATTACKS := 4
const BATTLE_SPEED_OPTIONS := [0.75, 1.0, 1.25, 1.5]
const DEFAULT_BATTLE_SPEED := 0.75

var chars_by_id: Dictionary = {}
var attacks_by_id: Dictionary = {}
var enemies_by_id: Dictionary = {}
var locations_by_id: Dictionary = {}
var quests_list: Array = []
var story: StoryManager = null

# Runtime persistent player progress
var current_location: String = "LOC_NEXUS"
var player_pos: Vector3 = Vector3(0, 1.2, 10)
var discovered_locations: Array = ["LOC_NEXUS", "LOC_NAR_KONOHA", "LOC_OP_ARLONG", "LOC_DB_WESTCITY"]
var party: Array = ["CHAR_LUFFY"] # Up to 5 character IDs!
var char_runtime: Dictionary = {} # char_id -> {recruited, level, xp, hp, sp, equipped_attacks, unlocked_attacks}
var discovered_enemies: Array = []
var completed_quests: Array = []
var collected_dbs: Array = []
var completed_minigames: Array = []
var collected_treasures: Array = []
var discovered_landmarks: Array = []
var bonus_hp: int = 0
var bonus_atk: int = 0
var shenron_wished: bool = false
var settings: Dictionary = {"cam_sens": 1.0, "outlines": true, "battle_speed": DEFAULT_BATTLE_SPEED, "audio_on": true, "ctrl_enabled": true, "ctrl_deadzone": 0.18, "ctrl_sens": 1.0, "combat_mode": "CLASSIC"}

static func sanitize_battle_speed(val: float) -> float:
	var best: float = DEFAULT_BATTLE_SPEED
	var best_d: float = 999.0
	for opt in BATTLE_SPEED_OPTIONS:
		var d: float = absf(val - float(opt))
		if d < best_d:
			best_d = d
			best = float(opt)
	return best

static func battle_speed_label(val: float) -> String:
	var s := sanitize_battle_speed(val)
	if is_equal_approx(s, 0.75): return "0.75x — Slow"
	if is_equal_approx(s, 1.0):  return "1.0x — Normal"
	if is_equal_approx(s, 1.25): return "1.25x — Fast"
	return "1.5x — Very Fast"

func get_battle_speed() -> float:
	return sanitize_battle_speed(float(settings.get("battle_speed", DEFAULT_BATTLE_SPEED)))

func set_battle_speed(val: float) -> float:
	var clean := sanitize_battle_speed(val)
	settings["battle_speed"] = clean
	return clean

func cycle_battle_speed() -> float:
	var cur := get_battle_speed()
	var idx := 0
	for i in range(BATTLE_SPEED_OPTIONS.size()):
		if is_equal_approx(cur, float(BATTLE_SPEED_OPTIONS[i])):
			idx = (i + 1) % BATTLE_SPEED_OPTIONS.size()
			break
	return set_battle_speed(float(BATTLE_SPEED_OPTIONS[idx]))

func _init() -> void:
	attacks_by_id = GameDB.get_attacks()
	enemies_by_id = GameDB.get_enemies()
	story = StoryManager.new()
	for eid in story.expansion_enemies.keys():
		enemies_by_id[eid] = story.expansion_enemies[eid]
	locations_by_id = GameDB.get_locations()
	quests_list = GameDB.get_quests()
	for c in GameDB.get_characters():
		chars_by_id[c["id"]] = c
	reset_new_game()

func reset_new_game() -> void:
	current_location = "LOC_NEXUS"
	player_pos = Vector3(0, 1.2, 10)
	discovered_locations = ["LOC_NEXUS", "LOC_NAR_KONOHA", "LOC_OP_ARLONG", "LOC_DB_WESTCITY"]
	party = ["CHAR_LUFFY"]
	discovered_enemies = []
	completed_quests = []
	collected_dbs = []
	completed_minigames = []
	collected_treasures = []
	discovered_landmarks = []
	bonus_hp = 0
	bonus_atk = 0
	shenron_wished = false
	if story != null:
		story.reset()
	char_runtime.clear()
	for cid in chars_by_id.keys():
		var def: Dictionary = chars_by_id[cid]
		var rec: bool = (cid == "CHAR_LUFFY")
		var atks: Array = def["attacks"].duplicate()
		var unlocked: Array = []
		for aid in atks:
			var adef: Dictionary = attacks_by_id.get(aid, {})
			if int(adef.get("unlock_lv", 1)) <= 1:
				unlocked.append(aid)
		var equipped: Array = unlocked.slice(0, min(MAX_EQUIPPED_ATTACKS, unlocked.size()))
		char_runtime[cid] = {
			"recruited": rec,
			"level": 1,
			"xp": 0,
			"hp": get_stat_for_level(cid, "hp", 1),
			"sp": 45,
			"evolved": false,
			"unlocked_attacks": unlocked,
			"equipped_attacks": equipped
		}
	pending_evolutions.clear()

var pending_evolutions: Array = []
const RESERVE_XP_RATIO := 0.55

func is_evolved(cid: String) -> bool:
	return char_runtime.has(cid) and bool(char_runtime[cid].get("evolved", false))

func get_character_model_path(cid: String) -> String:
	var def: Dictionary = chars_by_id.get(cid, {})
	if is_evolved(cid):
		var evo := EvolutionDB.get_evolution_for(cid)
		var ep: String = str(evo.get("evolved_scene", ""))
		if ep != "" and ResourceLoader.exists(ep):
			return ep
	var mk: String = str(def.get("model", "hero_luffy"))
	return mk if mk.begins_with("res://") else ("res://models/%s.glb" % mk)

func get_character_form_name(cid: String) -> String:
	var evo := EvolutionDB.get_evolution_for(cid)
	if is_evolved(cid) and not evo.is_empty():
		return str(evo.get("evolved_form", "Evolved"))
	return str(evo.get("base_form", "Base Form")) if not evo.is_empty() else "Base Form"

func get_party_synergy() -> Dictionary:
	var franchises := {}
	var evo_cnt := 0
	for cid in party:
		if chars_by_id.has(cid):
			franchises[str(chars_by_id[cid].get("franchise", ""))] = true
		if is_evolved(cid):
			evo_cnt += 1
	var bonus_pct := 0.0
	var label := "Solo Squad"
	if franchises.size() >= 3:
		bonus_pct = 0.10
		label = "Multiverse Trinity (+10%)"
	elif franchises.size() == 2:
		bonus_pct = 0.06
		label = "Crossover Bond (+6%)"
	if evo_cnt > 0:
		bonus_pct += float(evo_cnt) * 0.04
		label += " + %d Evolved (+%d%%)" % [evo_cnt, evo_cnt * 4]
	return {"franchises": franchises.size(), "evolved_count": evo_cnt, "mult": 1.0 + bonus_pct, "label": label}

func check_and_unlock_evolutions(in_combat := false) -> Array:
	# HARD RULE: Permanent evolutions NEVER activate during active combat!
	if in_combat:
		return []
	var newly_evolved: Array = []
	for cid in char_runtime.keys():
		var rt: Dictionary = char_runtime[cid]
		if not bool(rt.get("recruited", false)) or bool(rt.get("evolved", false)):
			continue
		var evo := EvolutionDB.get_evolution_for(cid)
		if evo.is_empty():
			continue
		if int(rt.get("level", 1)) >= int(evo.get("req_lv", 99)):
			rt["evolved"] = true
			var st := get_char_stats(cid)
			rt["hp"] = int(st["max_hp"])
			newly_evolved.append(cid)
			if not pending_evolutions.has(cid):
				pending_evolutions.append(cid)
	return newly_evolved

func pop_pending_evolutions() -> Array:
	var out := pending_evolutions.duplicate()
	pending_evolutions.clear()
	return out

func grant_party_xp(amount: int, in_combat := false) -> Dictionary:
	var leveled_active: Array = []
	var leveled_reserve: Array = []
	var reserve_xp := maxi(1, int(round(float(amount) * RESERVE_XP_RATIO)))
	for cid in char_runtime.keys():
		if not is_recruited(cid):
			continue
		if party.has(cid):
			var r := grant_xp(cid, amount)
			if bool(r.get("leveled_up", false)):
				leveled_active.append({"cid": cid, "new_lv": r["new_lv"]})
		else:
			var r2 := grant_xp(cid, reserve_xp)
			if bool(r2.get("leveled_up", false)):
				leveled_reserve.append({"cid": cid, "new_lv": r2["new_lv"]})
	var evos := check_and_unlock_evolutions(in_combat)
	return {
		"leveled_active": leveled_active,
		"leveled_reserve": leveled_reserve,
		"reserve_xp": reserve_xp,
		"newly_evolved": evos
	}

# --- EXACT PROGRESSION FORMULA ---
# Stat(level) = BaseStat + floor((level - 1) * GrowthRate) + milestone_bonus(level)
func get_milestone_bonus(stat_name: String, level: int) -> int:
	var milestones := 0
	for m in [10, 20, 30, 40, 50]:
		if level >= m:
			milestones += 1
	if stat_name == "hp": return milestones * 35
	if stat_name == "atk": return milestones * 6
	if stat_name == "def": return milestones * 4
	if stat_name == "spd": return milestones * 3
	return 0

func get_stat_for_level(cid: String, stat_name: String, level: int) -> int:
	var def: Dictionary = chars_by_id.get(cid, {})
	if def.is_empty(): return 10
	var lv := clampi(level, 1, MAX_LEVEL)
	var base_v := float(def.get("base_" + stat_name, 10))
	var grow_v := float(def.get("growth_" + stat_name, 1.0))
	var total := int(base_v) + int(floor(float(lv - 1) * grow_v)) + get_milestone_bonus(stat_name, lv)
	if stat_name == "hp": total += bonus_hp
	elif stat_name == "atk": total += bonus_atk
	return total

func get_char_stats(cid: String) -> Dictionary:
	var rt: Dictionary = char_runtime.get(cid, {"level": 1, "xp": 0, "recruited": false, "evolved": false})
	var lv: int = int(rt["level"])
	var evo_flag := bool(rt.get("evolved", false))
	var evo := EvolutionDB.get_evolution_for(cid) if evo_flag else {}
	return {
		"level": lv,
		"xp": int(rt["xp"]),
		"xp_next": xp_for_next_level(lv),
		"max_hp": get_stat_for_level(cid, "hp", lv) + int(evo.get("bonus_hp", 0)),
		"atk": get_stat_for_level(cid, "atk", lv) + int(evo.get("bonus_atk", 0)),
		"def": get_stat_for_level(cid, "def", lv) + int(evo.get("bonus_def", 0)),
		"spd": get_stat_for_level(cid, "spd", lv) + int(evo.get("bonus_spd", 0)),
		"recruited": bool(rt["recruited"]),
		"evolved": evo_flag
	}

func xp_for_next_level(level: int) -> int:
	return 100 + (level - 1) * 65

func grant_xp(cid: String, amount: int) -> Dictionary:
	if not char_runtime.has(cid): return {"leveled_up": false}
	var rt: Dictionary = char_runtime[cid]
	var old_lv: int = int(rt["level"])
	rt["xp"] = int(rt["xp"]) + amount
	var new_unlocks: Array = []
	while int(rt["level"]) < MAX_LEVEL and int(rt["xp"]) >= xp_for_next_level(int(rt["level"])):
		rt["xp"] = int(rt["xp"]) - xp_for_next_level(int(rt["level"]))
		rt["level"] = int(rt["level"]) + 1
		var lv: int = int(rt["level"])
		var def: Dictionary = chars_by_id[cid]
		for aid in def["attacks"]:
			var adef: Dictionary = attacks_by_id.get(aid, {})
			if int(adef.get("unlock_lv", 1)) <= lv and not rt["unlocked_attacks"].has(aid):
				rt["unlocked_attacks"].append(aid)
				new_unlocks.append(adef.get("name", aid))
				if rt["equipped_attacks"].size() < MAX_EQUIPPED_ATTACKS:
					rt["equipped_attacks"].append(aid)
	var new_lv: int = int(rt["level"])
	if new_lv > old_lv:
		rt["hp"] = get_char_stats(cid)["max_hp"]
	return {"leveled_up": new_lv > old_lv, "old_lv": old_lv, "new_lv": new_lv, "unlocks": new_unlocks}

func recruit_character(cid: String) -> bool:
	if not char_runtime.has(cid): return false
	var rt: Dictionary = char_runtime[cid]
	if bool(rt["recruited"]): return false
	rt["recruited"] = true
	if party.size() < MAX_PARTY and not party.has(cid):
		party.append(cid)
	return true

func is_recruited(cid: String) -> bool:
	return char_runtime.has(cid) and bool(char_runtime[cid]["recruited"])

func get_recruited_count() -> int:
	var n := 0
	for cid in char_runtime.keys():
		if bool(char_runtime[cid]["recruited"]): n += 1
	return n

func set_leader(cid: String) -> void:
	if not is_recruited(cid): return
	if party.has(cid): party.erase(cid)
	party.push_front(cid)
	while party.size() > MAX_PARTY:
		party.pop_back()

func cycle_leader() -> String:
	if party.size() <= 1: return party[0] if not party.is_empty() else "CHAR_LUFFY"
	var first = party.pop_front()
	party.append(first)
	return party[0]

func add_to_party(cid: String) -> bool:
	if not is_recruited(cid) or party.has(cid) or party.size() >= MAX_PARTY: return false
	party.append(cid)
	return true

func remove_from_party(cid: String) -> bool:
	if party.size() <= 1 or not party.has(cid): return false
	party.erase(cid)
	return true

func discover_location(loc_id: String) -> void:
	if locations_by_id.has(loc_id) and not discovered_locations.has(loc_id):
		discovered_locations.append(loc_id)

func get_quest_by_id(qid: String) -> Dictionary:
	for q in quests_list:
		if q["id"] == qid: return q
	return {}

func is_quest_available(q: Dictionary) -> bool:
	var pre: String = q.get("prereq", "")
	return pre == "" or completed_quests.has(pre)

func get_next_active_quest() -> Dictionary:
	for q in quests_list:
		if not completed_quests.has(q["id"]) and is_quest_available(q):
			return q
	return {}

static func calc_damage(atk: float, power: float, def_val: float, guarding: bool, crit_chance := 0.12) -> Dictionary:
	var raw := maxf(0.0, atk) * maxf(0.0, power)
	var def_factor := 100.0 / (100.0 + 1.5 * maxf(0.0, def_val))
	var is_crit := randf() < crit_chance
	var dmg := raw * def_factor * randf_range(0.95, 1.07)
	if is_crit: dmg *= 1.55
	if guarding: dmg *= 0.45
	return {"dmg": max(1, int(round(dmg))), "crit": is_crit}

# ================= SAFE VERSIONED SAVE / LOAD + RECOVERY =================
func to_save_dict() -> Dictionary:
	return {
		"save_version": SAVE_VERSION,
		"current_location": current_location,
		"player_pos": [player_pos.x, player_pos.y, player_pos.z],
		"discovered_locations": discovered_locations,
		"party": party,
		"char_runtime": char_runtime,
		"discovered_enemies": discovered_enemies,
		"completed_quests": completed_quests,
		"collected_dbs": collected_dbs,
		"completed_minigames": completed_minigames,
		"collected_treasures": collected_treasures,
		"discovered_landmarks": discovered_landmarks,
		"bonus_hp": bonus_hp,
		"bonus_atk": bonus_atk,
		"shenron_wished": shenron_wished,
		"settings": settings,
		"story_expansion": story.to_dict() if story != null else {}
	}

func save_game(path := SAVE_PATH) -> bool:
	var json_str := JSON.stringify(to_save_dict())
	# Write backup copy first if primary exists
	if path == SAVE_PATH and FileAccess.file_exists(SAVE_PATH):
		var old_f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if old_f:
			var bak := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
			if bak: bak.store_string(old_f.get_as_text())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null: return false
	f.store_string(json_str)
	f.flush()
	return true

func has_save_file(path := SAVE_PATH) -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(BACKUP_PATH) or FileAccess.file_exists(LEGACY_V10_PATH)

func load_game(path := SAVE_PATH) -> Dictionary:
	# Try primary -> backup -> legacy v10 migration -> clean recovery
	if _try_load_v2(path):
		return {"ok": true, "source": "primary"}
	if path == SAVE_PATH and _try_load_v2(BACKUP_PATH):
		return {"ok": true, "source": "backup_recovered"}
	if path == SAVE_PATH and _try_migrate_v10():
		save_game()
		return {"ok": true, "source": "migrated_v10"}
	reset_new_game()
	return {"ok": false, "source": "fresh_default"}

func _try_load_v2(path: String) -> bool:
	if not FileAccess.file_exists(path): return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null: return false
	var parsed = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary): return false
	if int(parsed.get("save_version", 0)) < 2: return false

	reset_new_game()
	var loc: String = str(parsed.get("current_location", "LOC_NEXUS"))
	current_location = loc if locations_by_id.has(loc) and bool(locations_by_id[loc].get("playable_3d", false)) else "LOC_NEXUS"
	var pp = parsed.get("player_pos", [0, 1.2, 10])
	if pp is Array and pp.size() == 3:
		player_pos = Vector3(float(pp[0]), float(pp[1]), float(pp[2]))
	var dlocs = parsed.get("discovered_locations", [])
	if dlocs is Array:
		for l in dlocs: discover_location(str(l))
	var rt_in = parsed.get("char_runtime", {})
	if rt_in is Dictionary:
		for cid in rt_in.keys():
			if char_runtime.has(cid) and rt_in[cid] is Dictionary:
				var src: Dictionary = rt_in[cid]
				char_runtime[cid]["recruited"] = bool(src.get("recruited", cid == "CHAR_LUFFY"))
				char_runtime[cid]["level"] = clampi(int(src.get("level", 1)), 1, MAX_LEVEL)
				char_runtime[cid]["xp"] = max(0, int(src.get("xp", 0)))
				char_runtime[cid]["evolved"] = bool(src.get("evolved", false))
				char_runtime[cid]["hp"] = int(src.get("hp", get_char_stats(cid)["max_hp"]))
				var ua = src.get("unlocked_attacks", char_runtime[cid]["unlocked_attacks"])
				var ea = src.get("equipped_attacks", char_runtime[cid]["equipped_attacks"])
				if ua is Array and not ua.is_empty(): char_runtime[cid]["unlocked_attacks"] = ua
				if ea is Array and not ea.is_empty(): char_runtime[cid]["equipped_attacks"] = ea.slice(0, MAX_EQUIPPED_ATTACKS)
	var pin = parsed.get("party", ["CHAR_LUFFY"])
	if pin is Array and not pin.is_empty():
		party.clear()
		for cid in pin:
			if is_recruited(str(cid)) and party.size() < MAX_PARTY and not party.has(str(cid)):
				party.append(str(cid))
	if party.is_empty(): party = ["CHAR_LUFFY"]
	discovered_enemies = parsed.get("discovered_enemies", [])
	completed_quests = parsed.get("completed_quests", [])
	collected_dbs = parsed.get("collected_dbs", [])
	completed_minigames = parsed.get("completed_minigames", [])
	collected_treasures = parsed.get("collected_treasures", [])
	discovered_landmarks = parsed.get("discovered_landmarks", [])
	bonus_hp = int(parsed.get("bonus_hp", 0))
	bonus_atk = int(parsed.get("bonus_atk", 0))
	shenron_wished = bool(parsed.get("shenron_wished", false))
	var st = parsed.get("settings", {})
	if st is Dictionary:
		for k in st.keys(): settings[k] = st[k]
	settings["battle_speed"] = sanitize_battle_speed(float(settings.get("battle_speed", DEFAULT_BATTLE_SPEED)))
	if story != null:
		var se = parsed.get("story_expansion", {})
		if se is Dictionary:
			story.from_dict(se)
	return true

func _try_migrate_v10() -> bool:
	if not FileAccess.file_exists(LEGACY_V10_PATH): return false
	var f := FileAccess.open(LEGACY_V10_PATH, FileAccess.READ)
	if f == null: return false
	var d = JSON.parse_string(f.get_as_text())
	if not (d is Dictionary): return false
	reset_new_game()
	var old_map := {"LUFFY": "CHAR_LUFFY", "ZORO": "CHAR_ZORO", "NAMI": "CHAR_NAMI", "NARUTO": "CHAR_NARUTO", "KAKASHI": "CHAR_KAKASHI", "SASUKE": "CHAR_SASUKE", "GOKU": "CHAR_GOKU", "A18": "CHAR_A18", "VEGETA": "CHAR_VEGETA"}
	for oh in d.get("unlocked", ["LUFFY"]):
		var nid: String = old_map.get(str(oh), "")
		if nid != "": recruit_character(nid)
	bonus_hp = int(d.get("bonus_hp", 0))
	bonus_atk = int(d.get("bonus_atk", 0))
	collected_dbs = d.get("dbs", [])
	return true
