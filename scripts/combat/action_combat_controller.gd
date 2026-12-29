class_name ActionCombatController
extends Node

# ==============================================================================
# ANIME ULTIMATE NAKAMA — REAL-TIME THIRD-PERSON ACTION-RPG COMBAT ENGINE (V25)
# Fights take place directly inside the live 3D world with full player control:
#   - Character-faithful 3D attacks (Luffy Gum-Gum stretching limbs, Zoro 3-sword
#     Santoryu directional slashes, and custom basic/special VFX for all 26 heroes)
#   - Uninterruptible 3-stage Finishing Move state machine (never cut off by KO
#     or callbacks; supports input buffering & Execution Finishers at <=28% HP)
#   - Aggressive, level-scaled multi-pattern Enemy AI (flanking, 2-3 hit combos,
#     AoE ground danger zones, ranged specials, reactive evade-counters, Boss P2/P3)
#   - Dynamic camera shake, FOV kick, hitstop, Combo Rank S/SS/SSS & DualSense
# ==============================================================================

const ARENA_RADIUS := 19.5
const DODGE_IFRAMES := 0.34
const DODGE_COOLDOWN := 0.80
const SP1_COOLDOWN := 3.8
const SP2_COOLDOWN := 6.5
const ULT_COOLDOWN := 10.5
const FINISHER_TOTAL_DUR := 1.30

var app: Node = null
var active: bool = false
var active_quest: Dictionary = {}
var arena_center: Vector3 = Vector3.ZERO
var combat_nodes_root: Node3D = null
var ring_mesh: MeshInstance3D = null
var lock_marker: MeshInstance3D = null

# Active hero state
var party_units: Array = []
var active_hero_idx: int = 0
var hero_node: Node3D = null
var hero_profile: Dictionary = {}
var hero_vel: Vector3 = Vector3.ZERO
var combo_step: int = 0
var combo_reset_timer: float = 0.0
var combo_buffered: bool = false
var atk_lock_timer: float = 0.0
var dodge_timer: float = 0.0
var dodge_cd: float = 0.0
var invuln_timer: float = 0.0
var is_blocking: bool = false
var parry_timer: float = 0.0
var sp1_cd: float = 0.0
var sp2_cd: float = 0.0
var ult_cd: float = 0.0
var hit_combo_count: int = 0
var hit_combo_timer: float = 0.0
var hitstop_timer: float = 0.0
var cam_zoom_boost: float = 0.0
var cam_shake: float = 0.0
var cam_fov_kick: float = 0.0
var total_parries: int = 0
var total_dodges: int = 0
var last_basic_vfx: String = ""

# Bulletproof Uninterruptible Finishing Move State Machine
var finisher_active: bool = false
var finisher_buffered: bool = false
var finisher_timer: float = 0.0
var finisher_stage: int = 0
var finisher_target_idx: int = -1
var finisher_move: Dictionary = {}
var finisher_is_exec: bool = false
var finisher_played_count: int = 0
var finisher_completed_count: int = 0
var victory_hold_timer: float = 0.0
var pending_victory: bool = false

# Enemies & Lock-on
var enemies: Array = []
var locked_enemy_idx: int = -1
var lock_on_enabled: bool = true
var enemy_attack_events: int = 0
var enemy_special_events: int = 0

# Action HUD UI
var hud_root: Control = null
var hero_name_lbl: Label = null
var hero_hp_bar: ProgressBar = null
var hero_sp_bar: ProgressBar = null
var style_lbl: Label = null
var enemy_name_lbl: Label = null
var enemy_hp_bar: ProgressBar = null
var combo_lbl: Label = null
var status_lbl: Label = null
var warn_lbl: Label = null
var btn_atk: Button = null
var btn_sp1: Button = null
var btn_sp2: Button = null
var btn_dodge: Button = null
var btn_block: Button = null
var btn_lock: Button = null
var btn_ult: Button = null
var btn_switch: Button = null

func setup(main_app: Node, ui_layer: CanvasLayer) -> void:
	app = main_app
	_build_hud(ui_layer)

func _make_btn(txt: String, col: Color, cb: Callable, font_sz := 14) -> Button:
	var b := Button.new()
	b.text = txt
	b.add_theme_font_size_override("font_size", font_sz)
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.corner_radius_top_left = 12; sb.corner_radius_top_right = 12
	sb.corner_radius_bottom_left = 12; sb.corner_radius_bottom_right = 12
	sb.border_width_left = 2; sb.border_width_right = 2; sb.border_width_top = 2; sb.border_width_bottom = 2
	sb.border_color = col.lightened(0.35)
	b.add_theme_stylebox_override("normal", sb)
	var sb_p := sb.duplicate() as StyleBoxFlat
	sb_p.bg_color = col.lightened(0.22)
	b.add_theme_stylebox_override("pressed", sb_p)
	b.add_theme_stylebox_override("hover", sb_p)
	b.pressed.connect(cb)
	return b

func _make_bar(col: Color, h := 14.0) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(228, h)
	var bg := StyleBoxFlat.new(); bg.bg_color = Color(0.08, 0.10, 0.16, 0.92)
	bg.corner_radius_top_left = 6; bg.corner_radius_top_right = 6; bg.corner_radius_bottom_left = 6; bg.corner_radius_bottom_right = 6
	var fg := StyleBoxFlat.new(); fg.bg_color = col
	fg.corner_radius_top_left = 6; fg.corner_radius_top_right = 6; fg.corner_radius_bottom_left = 6; fg.corner_radius_bottom_right = 6
	pb.add_theme_stylebox_override("background", bg)
	pb.add_theme_stylebox_override("fill", fg)
	return pb

func _build_hud(ui_layer: CanvasLayer) -> void:
	hud_root = Control.new()
	hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.visible = false
	ui_layer.add_child(hud_root)

	# Top-Left: Hero HP / SP / Style
	var tl := PanelContainer.new()
	tl.position = Vector2(18, 16)
	var tsb := StyleBoxFlat.new(); tsb.bg_color = Color(0.06, 0.08, 0.14, 0.84); tsb.set_corner_radius_all(12)
	tsb.border_width_left = 1; tsb.border_width_right = 1; tsb.border_width_top = 1; tsb.border_width_bottom = 1
	tsb.border_color = Color(0.28, 0.56, 0.95, 0.55)
	tl.add_theme_stylebox_override("panel", tsb)
	hud_root.add_child(tl)
	var tl_vb := VBoxContainer.new(); tl_vb.add_theme_constant_override("separation", 4); tl.add_child(tl_vb)
	hero_name_lbl = Label.new(); hero_name_lbl.add_theme_font_size_override("font_size", 15); hero_name_lbl.modulate = Color(1.0, 0.92, 0.36)
	tl_vb.add_child(hero_name_lbl)
	style_lbl = Label.new(); style_lbl.add_theme_font_size_override("font_size", 11); style_lbl.modulate = Color(0.72, 0.92, 1.0)
	tl_vb.add_child(style_lbl)
	hero_hp_bar = _make_bar(Color(0.20, 0.86, 0.42), 14.0); tl_vb.add_child(hero_hp_bar)
	hero_sp_bar = _make_bar(Color(0.20, 0.78, 1.00), 9.0); tl_vb.add_child(hero_sp_bar)
	var tl_row := HBoxContainer.new(); tl_row.add_theme_constant_override("separation", 6); tl_vb.add_child(tl_row)
	btn_switch = _make_btn("SWITCH", Color(0.48, 0.28, 0.80), func(): switch_active_hero(), 12)
	tl_row.add_child(btn_switch)
	tl_row.add_child(_make_btn("FLEE", Color(0.42, 0.24, 0.28), func(): end_action_combat(false), 12))

	# Top-Center: Action Status Banner + Enemy Telegraph Warning
	status_lbl = Label.new()
	status_lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
	status_lbl.offset_top = 14
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.add_theme_font_size_override("font_size", 16)
	status_lbl.modulate = Color(1.0, 0.94, 0.56)
	hud_root.add_child(status_lbl)

	warn_lbl = Label.new()
	warn_lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
	warn_lbl.offset_top = 40
	warn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warn_lbl.add_theme_font_size_override("font_size", 15)
	warn_lbl.modulate = Color(1.0, 0.30, 0.22)
	hud_root.add_child(warn_lbl)

	# Top-Right: Locked Enemy HP + Combo Rank Counter
	var tr := PanelContainer.new()
	tr.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tr.offset_left = -286; tr.offset_right = -18; tr.offset_top = 16; tr.offset_bottom = 118
	tr.add_theme_stylebox_override("panel", tsb)
	hud_root.add_child(tr)
	var tr_vb := VBoxContainer.new(); tr_vb.add_theme_constant_override("separation", 4); tr.add_child(tr_vb)
	enemy_name_lbl = Label.new(); enemy_name_lbl.add_theme_font_size_override("font_size", 14); enemy_name_lbl.modulate = Color(1.0, 0.52, 0.48)
	tr_vb.add_child(enemy_name_lbl)
	enemy_hp_bar = _make_bar(Color(0.94, 0.22, 0.26), 14.0); tr_vb.add_child(enemy_hp_bar)
	combo_lbl = Label.new(); combo_lbl.add_theme_font_size_override("font_size", 19); combo_lbl.modulate = Color(1.0, 0.86, 0.20)
	combo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tr_vb.add_child(combo_lbl)

	# Bottom-Right: Thumb-friendly Action Button Cluster (Android Tablet Ergonomic Arc)
	var br := Control.new()
	br.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	br.offset_left = -354; br.offset_right = -16; br.offset_top = -258; br.offset_bottom = -16
	br.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(br)

	btn_atk = _make_btn("ATK\nCOMBO", Color(0.86, 0.24, 0.22), func(): trigger_basic_attack(), 16)
	btn_atk.position = Vector2(218, 134); btn_atk.size = Vector2(112, 98); br.add_child(btn_atk)

	btn_sp1 = _make_btn("SP1", Color(0.18, 0.54, 0.88), func(): trigger_special(1), 13)
	btn_sp1.position = Vector2(118, 86); btn_sp1.size = Vector2(90, 62); br.add_child(btn_sp1)

	btn_sp2 = _make_btn("SP2", Color(0.58, 0.26, 0.88), func(): trigger_special(2), 13)
	btn_sp2.position = Vector2(226, 52); btn_sp2.size = Vector2(98, 62); br.add_child(btn_sp2)

	btn_ult = _make_btn("FINISHER\n/ TF", Color(0.92, 0.64, 0.10), func(): trigger_ultimate_or_transform(), 13)
	btn_ult.position = Vector2(114, 10); btn_ult.size = Vector2(104, 60); br.add_child(btn_ult)

	btn_dodge = _make_btn("DODGE", Color(0.16, 0.68, 0.42), func(): trigger_dodge(Vector2.ZERO), 13)
	btn_dodge.position = Vector2(108, 164); btn_dodge.size = Vector2(94, 64); br.add_child(btn_dodge)

	btn_block = _make_btn("BLOCK\nPARRY", Color(0.24, 0.42, 0.68), func(): pass, 12)
	btn_block.position = Vector2(8, 152); btn_block.size = Vector2(88, 68)
	btn_block.button_down.connect(func(): set_blocking(true))
	btn_block.button_up.connect(func(): set_blocking(false))
	br.add_child(btn_block)

	btn_lock = _make_btn("LOCK-ON", Color(0.76, 0.34, 0.18), func(): toggle_lock_on(), 12)
	btn_lock.position = Vector2(12, 74); btn_lock.size = Vector2(88, 56); br.add_child(btn_lock)

func _apply_hero_combat_props(h: Dictionary) -> void:
	if hero_node == null or not is_instance_valid(hero_node): return
	var prop: String = str(hero_profile.get("weapon_prop", ""))
	if prop == "santoryu_3blades":
		CombatVFX.attach_santoryu_blades(hero_node, h.get("tf", null) != null)
	else:
		var old_b := hero_node.get_node_or_null("SantoryuBlades")
		if old_b: old_b.queue_free()

func start_action_combat(quest: Dictionary) -> void:
	if app == null: return
	active = true
	active_quest = quest
	app.active_quest = quest
	app._set_mode("ACTION_COMBAT")
	hud_root.visible = true

	# Fight directly inside the current well-lit 3D world
	if combat_nodes_root != null and is_instance_valid(combat_nodes_root):
		combat_nodes_root.queue_free()
	combat_nodes_root = Node3D.new()
	combat_nodes_root.name = "ActionCombatRoot"
	app.add_child(combat_nodes_root)

	arena_center = app.player_node.position if (app.player_node != null and is_instance_valid(app.player_node)) else Vector3(0, 0.2, 10)
	var gp: Dictionary = app._probe_ground(arena_center, arena_center.y + 4.0)
	if bool(gp.get("ok", false)):
		arena_center.y = float(gp["y"])

	# Dedicated bright fill light inside ActionCombatRoot so fights NEVER look dark
	var fill := OmniLight3D.new()
	fill.name = "ActionFillLight"
	fill.position = arena_center + Vector3(0, 9.0, 4.0)
	fill.light_energy = 1.15
	fill.omni_range = 34.0
	combat_nodes_root.add_child(fill)

	# Glowing anime combat perimeter ring on the real world floor
	var tm := TorusMesh.new()
	tm.inner_radius = ARENA_RADIUS - 0.18
	tm.outer_radius = ARENA_RADIUS + 0.18
	ring_mesh = MeshInstance3D.new()
	ring_mesh.mesh = tm
	var rmat := StandardMaterial3D.new()
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.albedo_color = Color(0.24, 0.82, 1.0, 0.55)
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_mesh.material_override = rmat
	ring_mesh.position = arena_center + Vector3(0, 0.12, 0)
	combat_nodes_root.add_child(ring_mesh)

	# Lock-on 3D indicator ring
	var ltm := TorusMesh.new()
	ltm.inner_radius = 0.85; ltm.outer_radius = 1.08
	lock_marker = MeshInstance3D.new()
	lock_marker.mesh = ltm
	var lmat := StandardMaterial3D.new()
	lmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lmat.albedo_color = Color(1.0, 0.84, 0.16, 0.92)
	lmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lock_marker.material_override = lmat
	combat_nodes_root.add_child(lock_marker)

	# Build party units from shared GameState party
	party_units.clear()
	var syn_mult: float = float(app.gs.get_party_synergy().get("mult", 1.0))
	var sum_lv := 0.0
	for cid in app.gs.party:
		var h: Dictionary = app.gs.chars_by_id[cid]
		var st: Dictionary = app.gs.get_char_stats(cid)
		sum_lv += float(st["level"])
		var eff_hp := int(round(float(st["max_hp"]) * syn_mult * 1.40))
		var eff_atk := int(round(float(st["atk"]) * syn_mult))
		party_units.append({
			"cid": cid, "data": h, "level": int(st["level"]),
			"hp": eff_hp, "max_hp": eff_hp, "atk": eff_atk, "def": int(st["def"]), "spd": int(st["spd"]),
			"sp": 55.0, "tf": null, "profile": ActionCharProfiles.get_profile(cid)
		})
	var avg_lv: float = sum_lv / maxf(1.0, float(party_units.size()))

	active_hero_idx = 0
	hero_node = app.player_node
	hero_node.position = arena_center + Vector3(0, 0.02, 5.5)
	hero_profile = party_units[0]["profile"]
	_reset_hero_combat_timers()
	_apply_hero_combat_props(party_units[0])

	# Spawn tougher, level-scaled, active multi-pattern AI enemies
	enemies.clear()
	enemy_attack_events = 0
	enemy_special_events = 0
	var e_ids: Array = quest.get("enemies", ["EN_DUMMY"])
	var flank_offsets: Array[float] = [0.0, 1.22, -1.22, PI, 0.65, -0.65]
	for i in range(e_ids.size()):
		var eid: String = str(e_ids[i])
		if not app.gs.discovered_enemies.has(eid):
			app.gs.discovered_enemies.append(eid)
		var ed: Dictionary = app.gs.enemies_by_id.get(eid, app.gs.enemies_by_id["EN_DUMMY"])
		var en: Node3D = app._load_glb(app._resolve_model_path(ed["model"]), true)
		var ang := -PI * 0.5 + (float(i) - float(e_ids.size() - 1) * 0.5) * 0.65
		var epos := arena_center + Vector3(cos(ang) * 7.6, 0.0, sin(ang) * 7.6)
		var egp: Dictionary = app._probe_ground(epos, arena_center.y + 5.0)
		if bool(egp.get("ok", false)): epos.y = float(egp["y"])
		else: epos.y = arena_center.y
		en.position = epos
		combat_nodes_root.add_child(en)

		var is_boss: bool = bool(ed.get("boss", false)) or ed.has("phase2")
		var hp_scale: float = (3.60 + avg_lv * 0.35) if is_boss else (2.60 + avg_lv * 0.28)
		var atk_scale: float = (1.28 + avg_lv * 0.05) if is_boss else (1.16 + avg_lv * 0.04)
		var sc_hp := int(round(float(ed["hp"]) * hp_scale))
		var sc_atk := int(round(float(ed["atk"]) * atk_scale))
		enemies.append({
			"eid": eid, "data": ed, "node": en,
			"hp": sc_hp, "max_hp": sc_hp,
			"atk": sc_atk, "def": int(round(float(ed["def"]) * 1.15)), "spd": int(ed["spd"]),
			"is_boss": is_boss, "phase": 1, "state": "CHASE",
			"state_timer": 0.28 + float(i) * 0.18,
			"attack_cd": 0.85 + float(i) * 0.32,
			"strafe_dir": 1.0 if i % 2 == 0 else -1.0,
			"flank_angle": flank_offsets[i % flank_offsets.size()],
			"pattern": "MELEE_COMBO", "combo_hits_left": 0, "consecutive_hits_taken": 0,
			"aoe_pos": Vector3.ZERO, "aoe_radius": 4.0,
			"telegraph_node": null, "vel": Vector3.ZERO
		})

	lock_on_enabled = true
	locked_enemy_idx = 0 if not enemies.is_empty() else -1
	warn_lbl.text = ""
	status_lbl.text = "⚡ REAL-TIME ACTION — %s" % str(quest.get("title", "Battle"))
	_refresh_hud()

func _reset_hero_combat_timers() -> void:
	hero_vel = Vector3.ZERO
	combo_step = 0
	combo_reset_timer = 0.0
	combo_buffered = false
	atk_lock_timer = 0.0
	dodge_timer = 0.0
	dodge_cd = 0.0
	invuln_timer = 0.0
	is_blocking = false
	parry_timer = 0.0
	sp1_cd = 0.0
	sp2_cd = 0.0
	ult_cd = 0.0
	hit_combo_count = 0
	hit_combo_timer = 0.0
	hitstop_timer = 0.0
	cam_zoom_boost = 0.0
	cam_shake = 0.0
	cam_fov_kick = 0.0
	finisher_active = false
	finisher_buffered = false
	finisher_timer = 0.0
	finisher_stage = 0
	finisher_target_idx = -1
	finisher_move = {}
	finisher_is_exec = false
	victory_hold_timer = 0.0
	pending_victory = false
	last_basic_vfx = ""

func _active_hero() -> Dictionary:
	if party_units.is_empty(): return {}
	return party_units[clampi(active_hero_idx, 0, party_units.size() - 1)]

func _locked_enemy() -> Dictionary:
	if locked_enemy_idx >= 0 and locked_enemy_idx < enemies.size() and int(enemies[locked_enemy_idx]["hp"]) > 0:
		return enemies[locked_enemy_idx]
	return {}

func _select_nearest_alive_enemy() -> int:
	if hero_node == null: return -1
	var best_i := -1
	var best_d := 1e9
	for i in range(enemies.size()):
		if int(enemies[i]["hp"]) <= 0: continue
		var d: float = hero_node.position.distance_to(enemies[i]["node"].position)
		if d < best_d:
			best_d = d; best_i = i
	return best_i

func toggle_lock_on() -> void:
	if not active: return
	if lock_on_enabled:
		var alive: Array[int] = []
		for i in range(enemies.size()):
			if int(enemies[i]["hp"]) > 0: alive.append(i)
		if alive.size() > 1:
			var cur_pos := alive.find(locked_enemy_idx)
			locked_enemy_idx = alive[(cur_pos + 1) % alive.size()]
		else:
			lock_on_enabled = false
			locked_enemy_idx = -1
	else:
		lock_on_enabled = true
		locked_enemy_idx = _select_nearest_alive_enemy()
	_refresh_hud()

func switch_active_hero() -> void:
	if not active or finisher_active or party_units.size() <= 1: return
	for step in range(1, party_units.size()):
		var nxt := (active_hero_idx + step) % party_units.size()
		if int(party_units[nxt]["hp"]) > 0:
			active_hero_idx = nxt
			var h: Dictionary = party_units[nxt]
			hero_profile = h["profile"]
			var cur_pos := hero_node.position
			var cur_rot := hero_node.rotation.y
			var cid_new: String = str(h["cid"])
			var p_idx: int = app.gs.party.find(cid_new)
			if p_idx > 0:
				app.gs.party.remove_at(p_idx)
				app.gs.party.insert(0, cid_new)
			app._spawn_party_in_world(cur_pos)
			hero_node = app.player_node
			hero_node.position = cur_pos
			hero_node.rotation.y = cur_rot
			_apply_hero_combat_props(h)
			if h["tf"] != null:
				CombatVFX.attach_aura(hero_node, h["tf"].get("aura", h["data"]["color"]), true)
			status_lbl.text = "🔄 Switched to %s (%s)!" % [h["data"]["name"], hero_profile["style"]]
			_refresh_hud()
			return

func set_blocking(val: bool) -> void:
	if not active or finisher_active: return
	if val and not is_blocking:
		parry_timer = float(hero_profile.get("parry_win", 0.30))
		if is_instance_valid(hero_node):
			CharAnimController.play_clip(hero_node, "guard", 0.06)
	is_blocking = val
	if not val and is_instance_valid(hero_node) and atk_lock_timer <= 0.0:
		CharAnimController.play_clip(hero_node, "idle", 0.10)

func trigger_dodge(input_dir: Vector2) -> void:
	if not active or finisher_active or dodge_cd > 0.0 or hero_node == null: return
	is_blocking = false
	atk_lock_timer = 0.0
	dodge_timer = 0.24
	dodge_cd = DODGE_COOLDOWN
	invuln_timer = DODGE_IFRAMES
	total_dodges += 1
	var h := _active_hero()
	var col: Color = h["data"]["color"]
	var d_dir := Vector3.ZERO
	if input_dir.length() > 0.1:
		var fwd := Vector3(-sin(app.cam_yaw), 0, -cos(app.cam_yaw))
		var right := Vector3(cos(app.cam_yaw), 0, -sin(app.cam_yaw))
		d_dir = (right * input_dir.x - fwd * input_dir.y).normalized()
	else:
		d_dir = Vector3(sin(hero_node.rotation.y), 0, cos(hero_node.rotation.y)).normalized()
	var dist: float = float(hero_profile.get("dodge_dist", 5.6))
	hero_vel = d_dir * (dist / 0.24)
	CombatVFX.spawn_afterimage(app, app.vfx_root, hero_node.position, hero_node.rotation.y, col)
	CharAnimController.play_clip(hero_node, "dodge", 0.04, true, 1.35)
	if app.audio: app.audio.play_sfx("click", -6.0)

func trigger_basic_attack() -> void:
	if not active or finisher_active or pending_victory or hero_node == null: return
	if atk_lock_timer > 0.08:
		combo_buffered = true
		return
	var h := _active_hero()
	if h.is_empty() or int(h["hp"]) <= 0: return
	is_blocking = false
	var steps: Array = hero_profile.get("combo", [])
	if steps.is_empty(): return
	var step: Dictionary = steps[combo_step % steps.size()]
	var is_tf: bool = (h["tf"] != null)
	var tf_mult: float = float(hero_profile.get("tf_bonus", {}).get("atk_speed", 1.0)) if is_tf else 1.0
	var reach_add: float = float(hero_profile.get("tf_bonus", {}).get("reach_add", 0.0)) if is_tf else 0.0
	var spd_f: float = float(hero_profile.get("atk_speed", 1.15)) * tf_mult
	var dur: float = clampf(float(step.get("dur", 0.26)) / maxf(0.65, spd_f), 0.16, 0.42)
	atk_lock_timer = dur
	combo_reset_timer = 1.15
	var is_combo_finisher: bool = (combo_step == steps.size() - 1)
	combo_step = (combo_step + 1) % steps.size()
	combo_buffered = false

	# Face locked or nearest enemy & smart micro-lunge (ranged/elastic heroes keep spacing cleanly)
	var tgt_idx := locked_enemy_idx if (locked_enemy_idx >= 0 and locked_enemy_idx < enemies.size() and int(enemies[locked_enemy_idx]["hp"]) > 0) else _select_nearest_alive_enemy()
	var reach: float = float(step.get("reach", 4.5)) + reach_add
	var aim_pos := hero_node.position + Vector3(sin(hero_node.rotation.y), 0, cos(hero_node.rotation.y)) * minf(reach, 6.5)
	if tgt_idx >= 0:
		var tpos: Vector3 = enemies[tgt_idx]["node"].position
		aim_pos = tpos
		var to_t := tpos - hero_node.position; to_t.y = 0.0
		if to_t.length() > 0.1:
			hero_node.rotation.y = atan2(to_t.x, to_t.z)
			if to_t.length() > 2.4 and reach < 6.5:
				hero_vel = to_t.normalized() * 9.0

	CharAnimController.play_clip(hero_node, str(step.get("clip", "attack_basic")), 0.04, true, spd_f)
	var step_vfx: String = str(step.get("vfx", "impact"))
	last_basic_vfx = step_vfx
	CombatVFX.spawn_action_basic_vfx(app, app.vfx_root, hero_node.position, aim_pos, step_vfx, h["data"]["color"], is_tf)
	if is_combo_finisher:
		cam_shake = maxf(cam_shake, 0.35)
		cam_fov_kick = -3.5

	var hit_any := _apply_hero_aoe_hit(reach, float(step.get("mult", 1.0)), float(step.get("kb", 3.2)), str(step.get("fx", "punch")), str(step.get("name", "Strike")), bool(step.get("aoe", false)), false)
	if hit_any:
		h["sp"] = minf(100.0, float(h["sp"]) + (14.0 if is_combo_finisher else 10.0))
	status_lbl.text = "%s — %s!" % [h["data"]["name"], str(step.get("name", "Attack"))]
	_refresh_hud()

func trigger_special(slot: int) -> void:
	if not active or finisher_active or pending_victory or hero_node == null or atk_lock_timer > 0.14: return
	var h := _active_hero()
	if h.is_empty(): return
	if slot == 1 and sp1_cd > 0.0: return
	if slot == 2 and sp2_cd > 0.0: return
	var aid: String = str(hero_profile.get("sp1" if slot == 1 else "sp2", ""))
	if aid == "" or not app.gs.attacks_by_id.has(aid): return
	var mv: Dictionary = app.gs.attacks_by_id[aid]
	var sp_cost: float = float(mv.get("sp", 24))
	if float(h["sp"]) < sp_cost:
		status_lbl.text = "Need %d SP for %s!" % [int(sp_cost), mv["name"]]
		return
	h["sp"] = maxf(0.0, float(h["sp"]) - sp_cost)
	if slot == 1: sp1_cd = SP1_COOLDOWN
	else: sp2_cd = SP2_COOLDOWN
	atk_lock_timer = 0.42
	cam_zoom_boost = 2.6
	cam_shake = maxf(cam_shake, 0.55)
	cam_fov_kick = -5.5
	is_blocking = false

	var tgt_idx := _select_nearest_alive_enemy() if locked_enemy_idx < 0 else locked_enemy_idx
	var aim_pos := hero_node.position + Vector3(sin(hero_node.rotation.y), 0, cos(hero_node.rotation.y)) * 6.8
	if tgt_idx >= 0 and tgt_idx < enemies.size() and int(enemies[tgt_idx]["hp"]) > 0:
		aim_pos = enemies[tgt_idx]["node"].position
		var to_t := aim_pos - hero_node.position; to_t.y = 0.0
		if to_t.length() > 0.1: hero_node.rotation.y = atan2(to_t.x, to_t.z)

	CharAnimController.play_clip(hero_node, "attack_heavy", 0.04, true, 1.2)
	CombatSequencer._spawn_signature_vfx(app, app.vfx_root, app.audio, hero_node.position, aim_pos, mv, str(mv.get("fx", "beam")), h["data"]["color"])
	var reach: float = float(hero_profile.get("reach", 4.8)) + 4.2
	_apply_hero_aoe_hit(reach, float(mv.get("power", 2.1)), float(hero_profile.get("knockback", 4.2)) * 1.45, str(mv.get("fx", "beam")), str(mv["name"]), str(mv.get("target", "SINGLE")) == "AOE", false)
	status_lbl.text = "🔥 %s unleashes %s!!" % [h["data"]["name"], mv["name"]]
	_refresh_hud()

func _can_execution_finisher() -> bool:
	var le := _locked_enemy()
	if le.is_empty(): return false
	return float(le["hp"]) <= float(le["max_hp"]) * 0.28

func trigger_ultimate_or_transform() -> void:
	if not active or pending_victory or hero_node == null: return
	if finisher_active:
		return
	# Buffer input if currently mid-swing so finisher NEVER gets dropped!
	if atk_lock_timer > 0.14:
		finisher_buffered = true
		return
	finisher_buffered = false
	var h := _active_hero()
	if h.is_empty(): return

	var is_exec := _can_execution_finisher()
	# 1. Transform first (unless Execution Finisher is available on a low-HP target!)
	var tfs: Array = h["data"].get("transforms", [])
	if not is_exec and h["tf"] == null and not tfs.is_empty():
		var tf: Dictionary = tfs[tfs.size() - 1]
		var cost: float = float(tf.get("sp_cost", 40))
		if float(h["sp"]) >= cost:
			h["sp"] = maxf(0.0, float(h["sp"]) - cost)
			h["tf"] = tf
			h["atk"] = int(round(float(h["atk"]) * float(tf.get("atk_mult", 1.35))))
			atk_lock_timer = 0.52
			invuln_timer = 0.85
			cam_zoom_boost = 3.6
			cam_shake = 0.72
			cam_fov_kick = -7.0
			var col: Color = tf.get("aura", h["data"]["color"])
			CombatVFX.attach_aura(hero_node, col, true)
			_apply_hero_combat_props(h)
			CombatVFX.spawn_ko_shockwave(app, app.vfx_root, hero_node.position, col)
			CharAnimController.play_clip(hero_node, "victory", 0.06, true, 1.35)
			if app.audio: app.audio.play_sfx("transform", -4.0)
			if app.fx_overlay: app.fx_overlay.trigger_flash(col.lightened(0.35), 0.22)
			var bonus_lbl: String = str(hero_profile.get("tf_bonus", {}).get("label", tf["name"]))
			status_lbl.text = "⚡ TRANSFORMED: %s (%s Moveset Active!)" % [tf["name"], bonus_lbl]
			_refresh_hud()
			return

	# 2. Start Uninterruptible 3-Stage Finishing Move!
	if ult_cd > 0.0 and not is_exec:
		status_lbl.text = "Finisher recharging (%.1fs)..." % ult_cd
		return
	var aid: String = str(h["tf"].get("bonus_atk", "")) if (h["tf"] != null and h["tf"].has("bonus_atk")) else str(hero_profile.get("ult", ""))
	if aid == "" or not app.gs.attacks_by_id.has(aid):
		aid = str(hero_profile.get("sp2", ""))
	if aid == "" or not app.gs.attacks_by_id.has(aid): return
	var mv: Dictionary = app.gs.attacks_by_id[aid]
	var cost2: float = 25.0 if is_exec else minf(50.0, float(mv.get("sp", 48)))
	if float(h["sp"]) < cost2:
		status_lbl.text = "Need %d SP for Finisher: %s!" % [int(cost2), mv["name"]]
		return

	var tgt_idx := locked_enemy_idx if (locked_enemy_idx >= 0 and locked_enemy_idx < enemies.size() and int(enemies[locked_enemy_idx]["hp"]) > 0) else _select_nearest_alive_enemy()
	if tgt_idx < 0: return

	h["sp"] = maxf(0.0, float(h["sp"]) - cost2)
	ult_cd = ULT_COOLDOWN
	is_blocking = false
	finisher_active = true
	finisher_stage = 0
	finisher_timer = FINISHER_TOTAL_DUR
	finisher_target_idx = tgt_idx
	finisher_move = mv.duplicate(true)
	finisher_is_exec = is_exec
	finisher_played_count += 1
	invuln_timer = FINISHER_TOTAL_DUR + 0.35
	atk_lock_timer = FINISHER_TOTAL_DUR
	cam_zoom_boost = -2.2
	cam_fov_kick = -10.5
	cam_shake = 0.60

	# Face target & lock target during finisher so it NEVER vanishes or wanders
	var en: Node3D = enemies[tgt_idx]["node"]
	var to_t := en.position - hero_node.position; to_t.y = 0.0
	if to_t.length() > 0.1: hero_node.rotation.y = atan2(to_t.x, to_t.z)
	enemies[tgt_idx]["state"] = "STAGGERED"
	enemies[tgt_idx]["state_timer"] = FINISHER_TOTAL_DUR + 0.35
	_clear_telegraph(enemies[tgt_idx])

	var col: Color = h["data"]["color"]
	CharAnimController.play_clip(hero_node, "attack_heavy", 0.04, true, 0.85)
	CombatVFX.spawn_impact_burst(app, app.vfx_root, hero_node.position, col, 1.35)
	if app.audio: app.audio.play_sfx("transform", -4.0)
	if app.fx_overlay:
		if app.fx_overlay.has_method("trigger_dokkan_cutin"):
			app.fx_overlay.trigger_dokkan_cutin(str(h["data"]["name"]), str(mv["name"]), col, true, 0.52)
		else:
			app.fx_overlay.trigger_flash(col.lightened(0.35), 0.22)
	status_lbl.text = "💥 %sFINISHER: %s!!" % [("EXECUTION " if is_exec else ""), mv["name"]]
	_refresh_hud()

func _tick_finisher_sequence(delta: float) -> void:
	if not finisher_active: return
	finisher_timer -= delta
	var elapsed: float = FINISHER_TOTAL_DUR - finisher_timer
	var h := _active_hero()
	var col: Color = h["data"]["color"] if not h.is_empty() else Color(1.0, 0.75, 0.2)

	# Stage 1 (0.28s): Unleash signature 3D VFX + full Finisher Damage + Hitstop!
	if finisher_stage == 0 and elapsed >= 0.28:
		finisher_stage = 1
		var aim_pos := hero_node.position + Vector3(sin(hero_node.rotation.y), 0, cos(hero_node.rotation.y)) * 8.0
		if finisher_target_idx >= 0 and finisher_target_idx < enemies.size() and is_instance_valid(enemies[finisher_target_idx]["node"]):
			aim_pos = enemies[finisher_target_idx]["node"].position
		CharAnimController.play_clip(hero_node, "attack_heavy", 0.04, true, 1.25)
		CombatSequencer._spawn_signature_vfx(app, app.vfx_root, app.audio, hero_node.position, aim_pos, finisher_move, str(finisher_move.get("fx", "beam")), col)
		# Add Luffy/Zoro signature basic burst on top for unmistakable identity
		var steps: Array = hero_profile.get("combo", [])
		if not steps.is_empty():
			var fin_vfx: String = str(steps[steps.size() - 1].get("vfx", "impact"))
			CombatVFX.spawn_action_basic_vfx(app, app.vfx_root, hero_node.position, aim_pos, fin_vfx, col, true)
		if app.fx_overlay: app.fx_overlay.trigger_flash(col.lightened(0.45), 0.22)
		cam_shake = 1.0
		cam_zoom_boost = 3.8
		cam_fov_kick = -8.0
		var pwr: float = float(finisher_move.get("power", 3.1)) * (2.20 if finisher_is_exec else 1.25)
		_apply_hero_aoe_hit(13.5, pwr, 9.2, str(finisher_move.get("fx", "beam")), str(finisher_move.get("name", "Finisher")), true, true)
		hitstop_timer = 0.09

	# Stage 2 (0.85s): K.O. Showcase Launch if target reached 0 HP!
	elif finisher_stage == 1 and elapsed >= 0.85:
		finisher_stage = 2
		for e in enemies:
			if int(e["hp"]) <= 0 and is_instance_valid(e["node"]) and e["node"].visible:
				CombatVFX.spawn_ko_shockwave(app, app.vfx_root, e["node"].position, col)
				var en: Node3D = e["node"]
				var tw := app.create_tween()
				tw.tween_property(en, "position", en.position + Vector3(0, 6.5, -5.5), 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(en, "rotation", Vector3(4.5, 6.0, -3.2), 0.36)

	# Stage 3 (1.30s): Guaranteed Clean Completion & Return to Normal Combat (or Victory!)
	if finisher_timer <= 0.0:
		finisher_active = false
		finisher_stage = 0
		finisher_completed_count += 1
		atk_lock_timer = 0.0
		cam_zoom_boost = 0.0
		for e in enemies:
			if int(e["hp"]) <= 0 and is_instance_valid(e["node"]):
				e["node"].visible = false
		if enemies.all(func(x): return int(x["hp"]) <= 0):
			end_action_combat(true)
			return
		locked_enemy_idx = _select_nearest_alive_enemy()
		CharAnimController.play_clip(hero_node, "idle", 0.12)
		status_lbl.text = "✨ %s completed!" % str(finisher_move.get("name", "Finisher"))
		_refresh_hud()

func _apply_hero_aoe_hit(reach: float, power_mult: float, kb_force: float, fx_kind: String, move_name: String, is_aoe: bool, defer_victory: bool) -> bool:
	var h := _active_hero()
	var col: Color = h["data"]["color"]
	var hit_any := false
	for e in enemies:
		if int(e["hp"]) <= 0: continue
		var en: Node3D = e["node"]
		var d: float = hero_node.position.distance_to(en.position)
		if d > reach: continue
		# Enemy reactive block check (non-AOE only)
		var blocked_by_enemy: bool = (str(e["state"]) == "BLOCK" and not is_aoe)
		var res := GameState.calc_damage(float(h["atk"]), power_mult, float(e["def"]), blocked_by_enemy, 0.18)
		var dmg: int = int(res["dmg"])
		if blocked_by_enemy:
			dmg = max(1, int(round(float(dmg) * 0.45)))
		e["hp"] = max(0, int(e["hp"]) - dmg)
		hit_any = true
		hit_combo_count += 1
		hit_combo_timer = 3.0
		if not defer_victory:
			hitstop_timer = maxf(hitstop_timer, 0.055 if is_aoe else 0.032)
			cam_shake = maxf(cam_shake, 0.42 if is_aoe else 0.20)

		# Knockback + hit reaction + reactive combo breakout tracking
		var push_dir := en.position - hero_node.position; push_dir.y = 0.0
		if push_dir.length() < 0.05: push_dir = Vector3(0, 0, -1)
		e["vel"] = push_dir.normalized() * kb_force
		e["consecutive_hits_taken"] = int(e.get("consecutive_hits_taken", 0)) + 1

		var has_super_armor: bool = (bool(e["is_boss"]) and int(e["phase"]) >= 2 and str(e["state"]) == "TELEGRAPH" and not defer_victory)
		if not has_super_armor and str(e["state"]) != "STAGGERED":
			e["state"] = "STAGGERED"
			e["state_timer"] = 0.30 if bool(e["is_boss"]) else 0.38
			_clear_telegraph(e)
		CharAnimController.play_clip(en, "knockdown" if int(e["hp"]) <= 0 else "hit_react", 0.05, true, 1.15)
		CombatVFX.spawn_impact_burst(app, app.vfx_root, en.position, col, 1.35 if is_aoe else 0.92)
		if app.audio: app.audio.play_sfx("slash" if fx_kind == "slash" else "hit", -4.0)
		if app.fx_overlay:
			app.fx_overlay.add_damage_text(("CRIT! -%d" % dmg) if bool(res["crit"]) else ("-%d" % dmg), Color(1.0, 0.94, 0.22) if bool(res["crit"]) else Color(1.0, 0.78, 0.26), Vector2(0.64 + randf_range(-0.06, 0.06), 0.38))

		# Boss Phase 2 (<= 55% HP) & Phase 3 Desperation (<= 25% HP)
		if bool(e["is_boss"]) and int(e["hp"]) > 0:
			var hp_ratio: float = float(e["hp"]) / maxf(1.0, float(e["max_hp"]))
			if int(e["phase"]) == 1 and hp_ratio <= 0.55:
				e["phase"] = 2
				e["atk"] = int(round(float(e["atk"]) * 1.25))
				e["attack_cd"] = 0.45
				var p2 = e["data"].get("phase2", null)
				var p2_col: Color = p2.get("aura", Color(1.0, 0.24, 0.18)) if p2 != null else Color(1.0, 0.24, 0.18)
				var p2_name: String = str(p2["name"]) if p2 != null else (str(e["data"]["name"]) + " Full Power")
				CombatVFX.attach_aura(en, p2_col, true)
				CombatVFX.spawn_ko_shockwave(app, app.vfx_root, en.position, p2_col)
				status_lbl.text = "🔥 BOSS PHASE 2: %s!!" % p2_name
				cam_shake = 0.75
				if app.audio: app.audio.play_sfx("boss_roar", -3.0)
			elif int(e["phase"]) == 2 and hp_ratio <= 0.25:
				e["phase"] = 3
				e["atk"] = int(round(float(e["atk"]) * 1.15))
				e["attack_cd"] = 0.35
				CombatVFX.spawn_ko_shockwave(app, app.vfx_root, en.position, Color(1.0, 0.12, 0.35))
				status_lbl.text = "💀 DESPERATION PHASE! Use FINISHER (ULT/R2)!"
				cam_shake = 0.85
				if app.audio: app.audio.play_sfx("boss_roar", -2.0)

		if int(e["hp"]) <= 0:
			e["state"] = "KO"
			_clear_telegraph(e)
			CombatVFX.spawn_ko_shockwave(app, app.vfx_root, en.position, col)
			if not defer_victory:
				en.visible = false
		if not is_aoe:
			break

	if not defer_victory:
		if enemies.all(func(x): return int(x["hp"]) <= 0):
			pending_victory = true
			victory_hold_timer = 0.55
			status_lbl.text = "🏆 K.O.! All enemies defeated!"
		elif locked_enemy_idx >= 0 and (locked_enemy_idx >= enemies.size() or int(enemies[locked_enemy_idx]["hp"]) <= 0):
			locked_enemy_idx = _select_nearest_alive_enemy()
	return hit_any

func _clear_telegraph(e: Dictionary) -> void:
	var tn = e.get("telegraph_node", null)
	if tn != null and is_instance_valid(tn):
		tn.queue_free()
	e["telegraph_node"] = null

func update_action_combat(delta: float, move_inp: Vector2, look_inp: Vector2) -> void:
	if not active or hero_node == null: return

	# Camera shake & FOV kick decay always run smoothly
	cam_shake = maxf(0.0, cam_shake - delta * 2.8)
	cam_fov_kick = lerpf(cam_fov_kick, 0.0, clampf(delta * 6.0, 0.0, 1.0))
	cam_zoom_boost = lerpf(cam_zoom_boost, 0.0, clampf(delta * 4.0, 0.0, 1.0))

	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - delta)
		_update_action_camera(delta, look_inp)
		return

	# Clean delayed victory hold (never vanishes on frame 0!)
	if pending_victory:
		victory_hold_timer -= delta
		_update_action_camera(delta, look_inp)
		if victory_hold_timer <= 0.0:
			end_action_combat(true)
		return

	# Uninterruptible Finisher State Machine takes priority
	if finisher_active:
		_tick_finisher_sequence(delta)
		_update_action_camera(delta, Vector2.ZERO)
		_refresh_hud()
		return

	# Tick cooldowns & passive SP regeneration
	var h := _active_hero()
	if not h.is_empty():
		h["sp"] = minf(100.0, float(h["sp"]) + delta * 5.2)
	atk_lock_timer = maxf(0.0, atk_lock_timer - delta)
	dodge_timer = maxf(0.0, dodge_timer - delta)
	dodge_cd = maxf(0.0, dodge_cd - delta)
	invuln_timer = maxf(0.0, invuln_timer - delta)
	parry_timer = maxf(0.0, parry_timer - delta)
	sp1_cd = maxf(0.0, sp1_cd - delta)
	sp2_cd = maxf(0.0, sp2_cd - delta)
	ult_cd = maxf(0.0, ult_cd - delta)

	if combo_reset_timer > 0.0:
		combo_reset_timer -= delta
		if combo_reset_timer <= 0.0: combo_step = 0
	if hit_combo_timer > 0.0:
		hit_combo_timer -= delta
		if hit_combo_timer <= 0.0: hit_combo_count = 0

	# Fire buffered finisher or buffered combo step cleanly!
	if finisher_buffered and atk_lock_timer <= 0.04:
		trigger_ultimate_or_transform()
		if finisher_active: return
	elif combo_buffered and atk_lock_timer <= 0.02:
		trigger_basic_attack()

	# 1. Hero Movement inside real 3D world
	var move_spd: float = float(hero_profile.get("tf_bonus", {}).get("move_speed", hero_profile.get("move_speed", 11.2))) if (not h.is_empty() and h["tf"] != null) else float(hero_profile.get("move_speed", 11.2))
	if is_blocking:
		move_spd *= 0.35
	if dodge_timer <= 0.0:
		if move_inp.length() > 0.08 and atk_lock_timer <= 0.08:
			var fwd := Vector3(-sin(app.cam_yaw), 0, -cos(app.cam_yaw))
			var right := Vector3(cos(app.cam_yaw), 0, -sin(app.cam_yaw))
			var mdir := (right * move_inp.x - fwd * move_inp.y).normalized()
			hero_vel = hero_vel.lerp(mdir * move_spd, clampf(delta * 14.0, 0.0, 1.0))
			hero_node.rotation.y = lerp_angle(hero_node.rotation.y, atan2(mdir.x, mdir.z), delta * 12.0)
			CharAnimController.play_clip(hero_node, "run" if move_spd > 11.0 else "walk", 0.08)
		else:
			hero_vel = hero_vel.lerp(Vector3.ZERO, clampf(delta * 14.0, 0.0, 1.0))
			if atk_lock_timer <= 0.0 and not is_blocking:
				CharAnimController.play_clip(hero_node, "idle", 0.12)

	var next_p := hero_node.position + hero_vel * delta
	var off_c := Vector2(next_p.x - arena_center.x, next_p.z - arena_center.z)
	if off_c.length() > ARENA_RADIUS - 1.2:
		off_c = off_c.normalized() * (ARENA_RADIUS - 1.2)
		next_p.x = arena_center.x + off_c.x
		next_p.z = arena_center.z + off_c.y
	var step_res: Dictionary = app._can_step_to(hero_node.position, next_p)
	if bool(step_res.get("ok", false)):
		hero_node.position = Vector3(next_p.x, lerpf(hero_node.position.y, float(step_res["y"]), clampf(delta * 18.0, 0.0, 1.0)), next_p.z)

	# 2. Aggressive Multi-Pattern Enemy AI Loop
	_update_enemies(delta)

	# 3. Dynamic Third-Person Action Camera (Lock-on + Shake + FOV Kick + Wall Raycast)
	_update_action_camera(delta, look_inp)

	# 4. Update 3D Lock-on ring & HUD
	var le := _locked_enemy()
	if lock_marker != null and is_instance_valid(lock_marker):
		lock_marker.visible = (lock_on_enabled and not le.is_empty())
		if lock_marker.visible:
			lock_marker.position = le["node"].position + Vector3(0, 0.18, 0)
			lock_marker.rotate_y(delta * 3.4)
	_refresh_hud()

func _choose_enemy_pattern(e: Dictionary, dist: float) -> String:
	var is_boss: bool = bool(e["is_boss"])
	var phase: int = int(e["phase"])
	if dist > 6.4:
		return "RANGED_SPECIAL"
	var r := randf()
	if is_boss or phase >= 2:
		if r < 0.34: return "MELEE_COMBO"
		elif r < 0.62: return "AOE_ZONE"
		elif r < 0.82: return "HEAVY_SLAM"
		else: return "RANGED_SPECIAL"
	else:
		if r < 0.50: return "MELEE_COMBO"
		elif r < 0.72: return "HEAVY_SLAM"
		elif r < 0.88: return "AOE_ZONE"
		else: return "RANGED_SPECIAL"

func _update_enemies(delta: float) -> void:
	var any_warning := ""
	for e in enemies:
		if int(e["hp"]) <= 0: continue
		var en: Node3D = e["node"]
		e["state_timer"] = maxf(0.0, float(e["state_timer"]) - delta)
		e["attack_cd"] = maxf(0.0, float(e["attack_cd"]) - delta)

		# Knockback velocity decay
		if (e["vel"] as Vector3).length_squared() > 0.02:
			var np: Vector3 = en.position + (e["vel"] as Vector3) * delta
			var oc := Vector2(np.x - arena_center.x, np.z - arena_center.z)
			if oc.length() <= ARENA_RADIUS - 1.2:
				en.position.x = np.x; en.position.z = np.z
			e["vel"] = (e["vel"] as Vector3).lerp(Vector3.ZERO, clampf(delta * 9.0, 0.0, 1.0))

		var to_h := hero_node.position - en.position; to_h.y = 0.0
		var dist := to_h.length()
		var dir_h := to_h.normalized() if dist > 0.05 else Vector3(0, 0, 1)
		en.rotation.y = lerp_angle(en.rotation.y, atan2(dir_h.x, dir_h.z), delta * 9.5)

		var is_boss: bool = bool(e["is_boss"])
		var phase: int = int(e["phase"])
		var speed_mult: float = 1.0 + (0.18 if phase >= 2 else 0.0) + (0.14 if phase >= 3 else 0.0)

		match str(e["state"]):
			"STAGGERED":
				if float(e["state_timer"]) <= 0.0:
					# Reactive Combo Breakout: after 3+ hits, enemy backsteps or guards & counters!
					if int(e.get("consecutive_hits_taken", 0)) >= 3:
						e["consecutive_hits_taken"] = 0
						if randf() < 0.55:
							e["state"] = "EVADE"
							e["state_timer"] = 0.28
							e["vel"] = (-dir_h + Vector3(-dir_h.z, 0, dir_h.x) * float(e["strafe_dir"])).normalized() * 11.0
							e["attack_cd"] = 0.35
							CombatVFX.spawn_afterimage(app, app.vfx_root, en.position, en.rotation.y, Color(1.0, 0.35, 0.25), 0.22)
						else:
							e["state"] = "BLOCK"
							e["state_timer"] = 0.55
							e["attack_cd"] = 0.28
							CharAnimController.play_clip(en, "guard", 0.06)
					else:
						e["state"] = "CHASE"
						e["state_timer"] = 0.45
			"EVADE":
				if float(e["state_timer"]) <= 0.0:
					e["state"] = "CHASE"
			"BLOCK":
				if float(e["state_timer"]) <= 0.0:
					e["state"] = "CHASE"
			"TELEGRAPH":
				var pat: String = str(e.get("pattern", "MELEE_COMBO"))
				if pat == "AOE_ZONE": any_warning = "⚠ INCOMING AOE ZONE — DODGE OUT!"
				elif pat == "HEAVY_SLAM": any_warning = "⚠ HEAVY SLAM — PARRY OR DODGE!"
				elif pat == "RANGED_SPECIAL": any_warning = "⚠ INCOMING ENERGY BLAST!"
				else: any_warning = "⚠ ENEMY COMBO INCOMING!"
				if float(e["state_timer"]) <= 0.0:
					_clear_telegraph(e)
					_execute_enemy_pattern_strike(e, dist)
					var hits_left: int = int(e.get("combo_hits_left", 0))
					if hits_left > 0 and int(e["hp"]) > 0:
						e["combo_hits_left"] = hits_left - 1
						e["state"] = "TELEGRAPH"
						e["state_timer"] = 0.28 / speed_mult
						e["vel"] = dir_h * 7.5
						CharAnimController.play_clip(en, "attack_basic", 0.04, true, 1.35)
					else:
						e["state"] = "STRAFE"
						e["state_timer"] = 0.48 / speed_mult
						var base_cd := (0.95 if is_boss else 1.25) / speed_mult
						e["attack_cd"] = base_cd + randf_range(-0.15, 0.22)
			_:
				# Active flanking pursuit (surround from multiple directions!)
				var flank_ang: float = float(e.get("flank_angle", 0.0))
				var desired_d := 2.8 if not is_boss else 3.3
				var target_slot := hero_node.position + Vector3(sin(flank_ang), 0, cos(flank_ang)) * desired_d
				var to_slot := target_slot - en.position; to_slot.y = 0.0
				var move_v := Vector3.ZERO
				if to_slot.length() > 0.85:
					move_v = to_slot.normalized() * (6.8 * speed_mult)
				else:
					var side := Vector3(-dir_h.z, 0, dir_h.x) * float(e["strafe_dir"])
					move_v = side * (4.4 * speed_mult)
				var np2 := en.position + move_v * delta
				var oc2 := Vector2(np2.x - arena_center.x, np2.z - arena_center.z)
				if oc2.length() <= ARENA_RADIUS - 1.4:
					en.position.x = np2.x; en.position.z = np2.z
				CharAnimController.play_clip(en, "run" if move_v.length() > 5.5 else "walk", 0.10)

				# Aggressive attack trigger (never passively waits!)
				if float(e["attack_cd"]) <= 0.0 and dist <= 13.5:
					var pat := _choose_enemy_pattern(e, dist)
					e["pattern"] = pat
					e["state"] = "TELEGRAPH"
					match pat:
						"MELEE_COMBO":
							e["combo_hits_left"] = 2 if (is_boss or phase >= 2) else 1
							e["state_timer"] = 0.42 / speed_mult
							e["vel"] = dir_h * 6.5
							CombatVFX.spawn_telegraph_ring(app, app.vfx_root, en.position, Color(1.0, 0.24, 0.18))
							CharAnimController.play_clip(en, "attack_basic", 0.06, true, 1.1)
						"HEAVY_SLAM":
							e["combo_hits_left"] = 0
							e["state_timer"] = 0.62 / speed_mult
							CombatVFX.spawn_telegraph_ring(app, app.vfx_root, en.position, Color(1.0, 0.62, 0.12))
							CharAnimController.play_clip(en, "attack_heavy", 0.06, true, 0.85)
						"AOE_ZONE":
							e["combo_hits_left"] = 0
							e["aoe_pos"] = hero_node.position
							e["aoe_radius"] = 4.6 if is_boss else 3.8
							var dur: float = 0.76 / speed_mult
							e["state_timer"] = dur
							e["telegraph_node"] = CombatVFX.spawn_aoe_danger_zone(app, app.vfx_root, e["aoe_pos"], float(e["aoe_radius"]), dur, Color(1.0, 0.16, 0.14))
							CharAnimController.play_clip(en, "attack_heavy", 0.06, true, 0.8)
						"RANGED_SPECIAL":
							e["combo_hits_left"] = 0
							e["state_timer"] = 0.52 / speed_mult
							CombatVFX.spawn_telegraph_ring(app, app.vfx_root, en.position, Color(0.75, 0.22, 1.0))
							CharAnimController.play_clip(en, "attack_heavy", 0.06, true, 1.0)

	if warn_lbl != null:
		warn_lbl.text = any_warning

func _execute_enemy_realtime_strike(e: Dictionary, dist: float) -> void:
	_execute_enemy_pattern_strike(e, dist)

func _execute_enemy_pattern_strike(e: Dictionary, dist: float) -> void:
	var h := _active_hero()
	if h.is_empty() or int(h["hp"]) <= 0: return
	enemy_attack_events += 1
	var pat: String = str(e.get("pattern", "MELEE_COMBO"))
	var en: Node3D = e["node"]
	var in_range := false
	var dmg_mult := 1.0

	match pat:
		"AOE_ZONE":
			enemy_special_events += 1
			var zpos: Vector3 = e.get("aoe_pos", hero_node.position)
			var rad: float = float(e.get("aoe_radius", 4.0))
			CombatVFX.spawn_ko_shockwave(app, app.vfx_root, zpos, Color(1.0, 0.24, 0.14))
			if app.audio: app.audio.play_sfx("hit", -3.0)
			in_range = (hero_node.position.distance_to(zpos) <= rad)
			dmg_mult = 1.45
		"RANGED_SPECIAL":
			enemy_special_events += 1
			CombatVFX.spawn_energy_beam(app, app.vfx_root, en.position, hero_node.position, Color(1.0, 0.72, 1.0), Color(0.85, 0.26, 1.0), 0.36)
			if app.audio: app.audio.play_sfx("beam", -4.0)
			in_range = (dist <= 15.0)
			dmg_mult = 1.28
		"HEAVY_SLAM":
			enemy_special_events += 1
			CombatVFX.spawn_impact_burst(app, app.vfx_root, en.position.lerp(hero_node.position, 0.6), Color(1.0, 0.55, 0.12), 1.45)
			in_range = (dist <= 5.4)
			dmg_mult = 1.40
		_:
			CombatVFX.spawn_impact_burst(app, app.vfx_root, en.position.lerp(hero_node.position, 0.65), Color(1.0, 0.32, 0.24), 0.95)
			in_range = (dist <= 5.2)
			dmg_mult = 0.96

	if not in_range: return
	# 1. Dodge i-frames check!
	if invuln_timer > 0.0:
		status_lbl.text = "✨ PERFECT DODGE! (%s +18 SP)" % str(hero_profile.get("dodge_style", "Dash")).replace("_", " ").capitalize()
		h["sp"] = minf(100.0, float(h["sp"]) + 18.0)
		return
	# 2. Timed Perfect Parry / Counter check!
	if is_blocking and parry_timer > 0.0:
		total_parries += 1
		hitstop_timer = 0.095
		cam_shake = 0.65
		h["sp"] = minf(100.0, float(h["sp"]) + 28.0)
		e["state"] = "STAGGERED"
		e["state_timer"] = 1.85
		e["combo_hits_left"] = 0
		e["vel"] = (en.position - hero_node.position).normalized() * 7.2
		CombatVFX.spawn_impact_burst(app, app.vfx_root, hero_node.position, Color(1.0, 0.94, 0.35), 1.65)
		if app.fx_overlay: app.fx_overlay.trigger_flash(Color(1.0, 0.98, 0.72), 0.15)
		if app.audio: app.audio.play_sfx("slash", -2.0)
		status_lbl.text = "⚡ PERFECT PARRY & COUNTER! (+28 SP, Enemy Staggered!)"
		return
	# 3. Normal Block or Direct Hit
	var phase_m: float = 1.0 + (0.18 if int(e["phase"]) >= 2 else 0.0)
	var res := GameState.calc_damage(float(e["atk"]), dmg_mult * phase_m, float(h["def"]), is_blocking, 0.10)
	var dmg: int = int(res["dmg"])
	if is_blocking:
		dmg = max(1, int(round(float(dmg) * (1.0 - float(hero_profile.get("block_mit", 0.72))))))
		status_lbl.text = "🛡 Blocked %s! (-%d HP)" % [pat.replace("_", " "), dmg]
	else:
		cam_shake = maxf(cam_shake, 0.45)
		CharAnimController.play_clip(hero_node, "hit_react", 0.05, true, 1.2)
		status_lbl.text = "💥 %s hit you for -%d HP!" % [e["data"]["name"], dmg]
	h["hp"] = max(0, int(h["hp"]) - dmg)
	if app.fx_overlay:
		app.fx_overlay.add_damage_text("-%d" % dmg, Color(1.0, 0.32, 0.28), Vector2(0.32, 0.42))
	if int(h["hp"]) <= 0:
		if party_units.all(func(p): return int(p["hp"]) <= 0):
			end_action_combat(false)
		else:
			switch_active_hero()

func _update_action_camera(delta: float, look_inp: Vector2) -> void:
	if app.cam == null or hero_node == null: return
	if look_inp.length_squared() > 0.001:
		app.cam_yaw -= look_inp.x * 2.2 * delta
		app.cam_pitch = clampf(app.cam_pitch + look_inp.y * 1.4 * delta, 0.16, 0.78)
	var le := _locked_enemy()
	var focus := hero_node.position + Vector3(0, 1.45, 0)
	var alive_e := 0
	for e in enemies:
		if int(e["hp"]) > 0: alive_e += 1
	var dist := 7.6 + float(max(0, alive_e - 1)) * 1.1 + cam_zoom_boost
	if finisher_active and finisher_target_idx >= 0 and finisher_target_idx < enemies.size() and is_instance_valid(enemies[finisher_target_idx]["node"]):
		var tpos: Vector3 = enemies[finisher_target_idx]["node"].position
		focus = hero_node.position.lerp(tpos, 0.42) + Vector3(0, 1.45, 0)
		dist = clampf(6.2 + cam_zoom_boost, 4.8, 11.5)
	elif lock_on_enabled and not le.is_empty():
		var epos: Vector3 = le["node"].position
		var to_e := epos - hero_node.position; to_e.y = 0.0
		if to_e.length() > 0.2:
			var target_yaw := atan2(-to_e.x, -to_e.z)
			app.cam_yaw = lerp_angle(app.cam_yaw, target_yaw, clampf(delta * 4.8, 0.0, 1.0))
		focus = hero_node.position.lerp(epos, 0.34) + Vector3(0, 1.45, 0)
		dist = clampf(maxf(dist, hero_node.position.distance_to(epos) * 0.72 + 4.8), 7.4, 15.0)
	var off := Vector3(sin(app.cam_yaw) * cos(app.cam_pitch), sin(app.cam_pitch), cos(app.cam_yaw) * cos(app.cam_pitch)) * dist
	var desired := focus + off
	var space: PhysicsDirectSpaceState3D = app.get_world_3d().direct_space_state
	if space != null:
		var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(focus, desired))
		if hit and hit.has("position"):
			desired = focus.lerp(hit["position"], 0.84)
	desired.y = maxf(desired.y, arena_center.y + 0.85)
	if cam_shake > 0.01:
		desired += Vector3(randf_range(-1, 1), randf_range(-0.6, 0.6), randf_range(-1, 1)) * cam_shake * 0.38
	app.cam.position = app.cam.position.lerp(desired, clampf(delta * 11.0, 0.0, 1.0))
	app.cam.fov = lerpf(app.cam.fov, clampf(60.0 + cam_fov_kick, 46.0, 72.0), clampf(delta * 10.0, 0.0, 1.0))
	app.cam.look_at(focus, Vector3.UP)

func _combo_rank(cnt: int) -> String:
	if cnt >= 24: return "SSS"
	if cnt >= 16: return "SS"
	if cnt >= 11: return "S"
	if cnt >= 7:  return "A"
	if cnt >= 4:  return "B"
	if cnt >= 2:  return "C"
	return ""

func _refresh_hud() -> void:
	if not active or hud_root == null: return
	var h := _active_hero()
	if not h.is_empty():
		var tf_s := (" [" + str(h["tf"]["name"]) + "]") if h["tf"] != null else ""
		hero_name_lbl.text = "%s Lv.%d%s" % [h["data"]["name"], int(h["level"]), tf_s]
		style_lbl.text = "%s | HP %d/%d | SP %d" % [hero_profile["style"], int(h["hp"]), int(h["max_hp"]), int(h["sp"])]
		hero_hp_bar.max_value = float(h["max_hp"]); hero_hp_bar.value = float(h["hp"])
		hero_sp_bar.max_value = 100.0; hero_sp_bar.value = float(h["sp"])
	var le := _locked_enemy()
	if not le.is_empty():
		var p_tag := ""
		if int(le["phase"]) == 2: p_tag = " [P2 ENRAGED]"
		elif int(le["phase"]) >= 3: p_tag = " [P3 DESPERATION]"
		enemy_name_lbl.text = "🎯 %s%s (%d/%d)" % [le["data"]["name"], p_tag, int(le["hp"]), int(le["max_hp"])]
		enemy_hp_bar.max_value = float(le["max_hp"]); enemy_hp_bar.value = float(le["hp"])
	else:
		enemy_name_lbl.text = "No Target Locked"
		enemy_hp_bar.value = 0.0
	var rnk := _combo_rank(hit_combo_count)
	combo_lbl.text = ("%d HIT [%s]" % [hit_combo_count, rnk]) if hit_combo_count >= 2 else ""

	var pad_on: bool = (app.gamepad != null and app.gamepad.prompt_mode == "CONTROLLER")
	btn_atk.text = "[□] ATK\nCOMBO" if pad_on else "ATK\nCOMBO"
	btn_sp1.text = ("SP1 (%.0fs)" % sp1_cd) if sp1_cd > 0.1 else ("[△] SP1" if pad_on else "SP1")
	btn_sp2.text = ("SP2 (%.0fs)" % sp2_cd) if sp2_cd > 0.1 else ("[R1] SP2" if pad_on else "SP2")
	btn_dodge.text = ("DODGE\n%.1fs" % dodge_cd) if dodge_cd > 0.1 else ("[○] DODGE" if pad_on else "DODGE")
	btn_block.text = "[L1] BLOCK\nPARRY" if pad_on else "BLOCK\nPARRY"
	btn_lock.text = ("LOCK: ON" if lock_on_enabled else "LOCK: OFF")

	var exec_ready := _can_execution_finisher() and not h.is_empty() and float(h["sp"]) >= 25.0
	var ult_ready := ult_cd <= 0.1 and not h.is_empty() and float(h["sp"]) >= 45.0
	if exec_ready:
		btn_ult.text = "★ EXECUTE!\nFINISHER"
		btn_ult.modulate = Color(1.2, 1.05, 0.65)
	elif ult_ready:
		btn_ult.text = "★ FINISHER\nREADY!" if not pad_on else "★ [R2]\nFINISHER!"
		btn_ult.modulate = Color(1.15, 1.0, 0.70)
	else:
		btn_ult.text = ("ULT %.0fs" % ult_cd) if ult_cd > 0.1 else ("[R2] ULT/TF" if pad_on else "ULT / TF")
		btn_ult.modulate = Color.WHITE

func end_action_combat(won: bool) -> void:
	if not active: return
	active = false
	finisher_active = false
	pending_victory = false
	is_blocking = false
	hud_root.visible = false
	if app.cam != null:
		app.cam.fov = 60.0
	if hero_node != null and is_instance_valid(hero_node):
		var old_b := hero_node.get_node_or_null("SantoryuBlades")
		if old_b: old_b.queue_free()
	for e in enemies:
		_clear_telegraph(e)
	enemies.clear()
	if combat_nodes_root != null and is_instance_valid(combat_nodes_root):
		combat_nodes_root.queue_free()
	combat_nodes_root = null
	app._finish_combat(won)
