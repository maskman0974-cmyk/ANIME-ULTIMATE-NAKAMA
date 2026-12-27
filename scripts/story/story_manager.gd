class_name StoryManager
extends RefCounted

# ==============================================================================
# ANIME ULTIMATE NAKAMA — Data-Driven Story Expansion Runtime Manager
# Manages multi-objective missions (INVESTIGATE, EXPLORE, PUZZLE, STEALTH,
# ESCORT, COMBAT, RIVAL, BOSS, CHOICE), narrative flags, active playtime
# tracking (excluding menus/loading), and Save v2 backward-compatible state.
# ==============================================================================

var arcs: Array = []
var missions: Array = []
var missions_by_id: Dictionary = {}
var expansion_enemies: Dictionary = {}

# Persisted runtime state (serialized inside Save v2 "story_expansion")
var active_mission_id: String = ""
var completed_missions: Array = []          # Array[String]
var objective_progress: Dictionary = {}     # mission_id -> Array[String] (done obj ids)
var optional_done: Array = []               # Array[String] (optional obj ids)
var story_flags: Dictionary = {}            # flag_key -> true / value
var active_play_sec: float = 0.0            # Active engagement seconds (EXPLORE/CUTSCENE/COMBAT)
var mission_play_sec: Dictionary = {}       # mission_id -> float seconds spent actively playing

func _init() -> void:
	arcs = StoryDB.get_arcs() + StoryDBV2.get_v2_arcs() + StoryDBWorldOverhaul.get_overhaul_arcs() + StoryDBBleach.get_bleach_arcs()
	missions = StoryDB.get_missions() + StoryDBV2.get_v2_missions() + StoryDBWorldOverhaul.get_overhaul_missions() + StoryDBBleach.get_bleach_missions()
	missions_by_id.clear()
	for m in missions:
		missions_by_id[m["id"]] = m
	expansion_enemies = StoryDB.get_expansion_enemies()
	var v2e := StoryDBV2.get_v2_enemies()
	for eid in v2e.keys():
		expansion_enemies[eid] = v2e[eid]
	var woe := StoryDBWorldOverhaul.get_overhaul_enemies()
	for eid in woe.keys():
		expansion_enemies[eid] = woe[eid]

func reset() -> void:
	active_mission_id = ""
	completed_missions.clear()
	objective_progress.clear()
	optional_done.clear()
	story_flags.clear()
	active_play_sec = 0.0
	mission_play_sec.clear()

func is_mission_completed(mid: String) -> bool:
	return completed_missions.has(mid)

func is_mission_available(mid: String) -> bool:
	if not missions_by_id.has(mid):
		return false
	if is_mission_completed(mid):
		return false
	var m: Dictionary = missions_by_id[mid]
	var pre: String = str(m.get("prereq", ""))
	return pre == "" or is_mission_completed(pre)

func get_active_mission() -> Dictionary:
	if active_mission_id != "" and missions_by_id.has(active_mission_id):
		return missions_by_id[active_mission_id]
	return {}

func get_next_recommended_mission() -> Dictionary:
	if active_mission_id != "" and missions_by_id.has(active_mission_id) and not is_mission_completed(active_mission_id):
		return missions_by_id[active_mission_id]
	for m in missions:
		if not bool(m.get("optional", false)) and is_mission_available(m["id"]):
			return m
	for m in missions:
		if is_mission_available(m["id"]):
			return m
	return {}

func start_mission(mid: String) -> bool:
	if not is_mission_available(mid):
		return false
	active_mission_id = mid
	if not objective_progress.has(mid):
		objective_progress[mid] = []
	return true

func is_objective_done(mid: String, oid: String) -> bool:
	if not objective_progress.has(mid):
		return false
	return (objective_progress[mid] as Array).has(oid)

func get_remaining_objectives(mid: String) -> Array:
	var out: Array = []
	if not missions_by_id.has(mid):
		return out
	var m: Dictionary = missions_by_id[mid]
	for obj in m.get("objectives", []):
		if not is_objective_done(mid, str(obj["id"])):
			out.append(obj)
	return out

func can_complete_objective(mid: String, oid: String) -> Dictionary:
	if not missions_by_id.has(mid):
		return {"ok": false, "reason": "Unknown mission"}
	if is_objective_done(mid, oid):
		return {"ok": false, "reason": "Already completed"}
	var m: Dictionary = missions_by_id[mid]
	if bool(m.get("ordered_puzzle", false)):
		var target_order := -1
		for obj in m.get("objectives", []):
			if str(obj["id"]) == oid:
				target_order = int(obj.get("order", -1))
				break
		if target_order > 1:
			for obj in m.get("objectives", []):
				var oord := int(obj.get("order", -1))
				if oord > 0 and oord < target_order and not is_objective_done(mid, str(obj["id"])):
					return {"ok": false, "reason": "Activate Seal/Totem #%d first!" % oord}
	return {"ok": true, "reason": ""}

func complete_objective(mid: String, oid: String) -> Dictionary:
	var chk := can_complete_objective(mid, oid)
	if not bool(chk["ok"]):
		return chk
	if not objective_progress.has(mid):
		objective_progress[mid] = []
	var arr: Array = objective_progress[mid]
	if not arr.has(oid):
		arr.append(oid)
	var rem := get_remaining_objectives(mid)
	return {"ok": true, "mission_ready_to_finish": rem.is_empty(), "remaining": rem.size()}

func complete_optional_objective(opt_id: String) -> bool:
	if opt_id == "" or optional_done.has(opt_id):
		return false
	optional_done.append(opt_id)
	return true

func finish_active_mission() -> Dictionary:
	var m := get_active_mission()
	if m.is_empty():
		return {}
	var mid: String = m["id"]
	if not completed_missions.has(mid):
		completed_missions.append(mid)
	active_mission_id = ""
	return m

func set_flag(flag_key: String, val = true) -> void:
	if flag_key != "":
		story_flags[flag_key] = val

func has_flag(flag_key: String) -> bool:
	return bool(story_flags.get(flag_key, false))

func tick_active_playtime(delta: float, is_active_gameplay: bool) -> void:
	if not is_active_gameplay or delta <= 0.0:
		return
	var dt := minf(delta, 1.0)
	active_play_sec += dt
	if active_mission_id != "":
		mission_play_sec[active_mission_id] = float(mission_play_sec.get(active_mission_id, 0.0)) + dt

func get_formatted_playtime() -> String:
	var total_s := int(round(active_play_sec))
	var mins := total_s / 60
	var secs := total_s % 60
	return "%02d:%02d" % [mins, secs]

func get_completion_summary() -> Dictionary:
	var main_done := 0
	var main_total := 0
	var opt_done := 0
	var opt_total := 0
	for m in missions:
		if bool(m.get("optional", false)):
			opt_total += 1
			if is_mission_completed(m["id"]): opt_done += 1
		else:
			main_total += 1
			if is_mission_completed(m["id"]): main_done += 1
	return {
		"main_done": main_done, "main_total": main_total,
		"opt_done": opt_done, "opt_total": opt_total,
		"total_done": main_done + opt_done, "total_missions": main_total + opt_total,
		"active_play_sec": active_play_sec
	}

func to_dict() -> Dictionary:
	return {
		"active_mission_id": active_mission_id,
		"completed_missions": completed_missions.duplicate(),
		"objective_progress": objective_progress.duplicate(true),
		"optional_done": optional_done.duplicate(),
		"story_flags": story_flags.duplicate(true),
		"active_play_sec": active_play_sec,
		"mission_play_sec": mission_play_sec.duplicate(true),
	}

func from_dict(d: Dictionary) -> void:
	reset()
	if d.is_empty():
		return
	var aid := str(d.get("active_mission_id", ""))
	active_mission_id = aid if missions_by_id.has(aid) else ""
	var cm = d.get("completed_missions", [])
	if cm is Array:
		for mid in cm:
			var s := str(mid)
			if missions_by_id.has(s) and not completed_missions.has(s):
				completed_missions.append(s)
	var op = d.get("objective_progress", {})
	if op is Dictionary:
		for k in op.keys():
			if missions_by_id.has(str(k)) and op[k] is Array:
				objective_progress[str(k)] = (op[k] as Array).duplicate()
	var od = d.get("optional_done", [])
	if od is Array:
		for x in od: optional_done.append(str(x))
	var sf = d.get("story_flags", {})
	if sf is Dictionary:
		story_flags = sf.duplicate(true)
	active_play_sec = maxf(0.0, float(d.get("active_play_sec", 0.0)))
	var mp = d.get("mission_play_sec", {})
	if mp is Dictionary:
		for k in mp.keys():
			mission_play_sec[str(k)] = maxf(0.0, float(mp[k]))
