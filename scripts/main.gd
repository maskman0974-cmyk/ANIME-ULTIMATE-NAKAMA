extends Node3D

const OUTLINE_SHADER := preload("res://shaders/anime_outline.gdshader")
const MINIMAP_SCRIPT := preload("res://scripts/minimap.gd")
const FX_SCRIPT := preload("res://scripts/fx_overlay.gd")

# --- Core Architecture Singletons ---
var gs: GameState
var audio: AudioMgr

# --- Mode & Clock ---
var mode := "TITLE" # TITLE, EXPLORE, CUTSCENE, COMBAT, MINIGAME
var clock := 0.0

# --- 3D Nodes ---
var world_env: WorldEnvironment
var sun: DirectionalLight3D
var cam: Camera3D
var world_root: Node3D
var combat_root: Node3D
var vfx_root: Node3D
var player_node: Node3D
var follower_nodes: Array = []
var leader_trail: Array = []
var world_npcs: Array = []
var world_portals: Array = []
var world_dbs: Array = []
var world_treasures: Array = []
var world_landmarks: Array = []
var world_solid_zones: Array = []
var combat_cam: CombatCamera = null
var world_anim_items: Array = []
var active_world_scene: Node3D = null
var active_nav_region: NavigationRegion3D = null
var outline_mat: ShaderMaterial

# --- Third-Person Physics & Movement ---
var vel_xz := Vector2.ZERO
var vel_y := 0.0
var is_grounded := true
var is_sprinting := false
var step_timer := 0.0
var world_water_y := -1.2
var world_bound_x := 42.0
var world_bound_z := 42.0
var current_spawn_pos := Vector3(0, 1.2, 10)

# --- Camera & Touch ---
var cam_yaw := 0.0
var cam_pitch := 0.34
var cam_dist := 10.2
var joy_touch_id := -1
var joy_origin := Vector2.ZERO
var joy_vec := Vector2.ZERO
var joy_last_msec := 0
var cam_touch_id := -1
var _interaction_busy := false

# Dynamic Combat Camera
var combat_cam_target_pos := Vector3(0, 5.4, 14.4)
var combat_cam_target_look := Vector3(0, 1.5, 0)
var cam_shake := 0.0
var combat_anim_override := {}

# --- UI Nodes ---
var ui: CanvasLayer
var title_panel: Control
var explore_hud: Control
var combat_hud: Control
var cutscene_panel: Control
var party_panel: PanelContainer
var quest_log_panel: PanelContainer
var dex_panel: PanelContainer
var map_panel: PanelContainer
var settings_panel: PanelContainer
var minigame_panel: PanelContainer
var banner_panel: PanelContainer
var banner_lbl: Label
var banner_timer := 0.0

var world_lbl: Label
var leader_hud_lbl: Label
var quest_tracker_lbl: Label
var db_counter_lbl: Label
var action_btn: Button
var sprint_btn: Button
var minimap: Control
var fx_overlay: Control

# Cutscene & Portrait Dialogue UI
var cs_bg_rect: TextureRect
var cs_portrait_rect: TextureRect
var cs_mood_lbl: Label
var cs_speaker_lbl: Label
var cs_text_lbl: Label
var cs_choice_box: VBoxContainer
var cs_next_btn: Button
var cs_lines: Array = []
var cs_idx := 0
var cs_on_done: Callable

# Story Expansion 3D Runtime State
var world_story_objs: Array = []
var world_stealth_patrols: Array = []
var world_escort_node: Node3D = null
var world_escort_cfg: Dictionary = {}
var world_escort_wp_idx := 0
var nearby_story_obj = null
var active_story_combat_obj: Dictionary = {}
var stealth_alert_cd := 0.0
var _world_load_seq: int = 0

# Combat UI
var combat_party_box: VBoxContainer
var combat_enemy_box: VBoxContainer
var combat_moves_box: HBoxContainer
var combat_status_lbl: Label
var combat_banner_lbl: Label

# Minigame runtime
var mg_active_type := ""
var mg_timer := 0.0
var mg_score := 0
var mg_needle := 0.0
var mg_dir := 1.0
var mg_bar_ctrl: ProgressBar
var mg_info_lbl: Label
var mg_action_btn: Button
var mg_quiz_idx := 0

# Interaction & Combat Runtime
var nearby_npc = null
var nearby_portal = null
var active_quest = null
var party_combat: Array = []
var enemies_combat: Array = []
var turn_order: Array = []
var turn_cursor := 0
var selected_enemy_idx := 0
var combat_busy := false
var combat_session_id := 0
var combat_busy_elapsed := 0.0
var combat_move_idx := 0
var gamepad: GamepadController = null
var action_combat: ActionCombatController = null
var dex_filter := "ALL"
var dex_selected_id := "CHAR_LUFFY"

func _ready() -> void:
	gs = GameState.new()
	gs.load_game()
	audio = AudioMgr.new()
	add_child(audio)
	audio.enabled = bool(gs.settings.get("audio_on", true))
	gamepad = GamepadController.new()
	add_child(gamepad)
	gamepad.configure(
		bool(gs.settings.get("ctrl_enabled", true)),
		float(gs.settings.get("ctrl_deadzone", 0.18)),
		float(gs.settings.get("ctrl_sens", 1.0))
	)
	gamepad.connection_changed.connect(func(is_conn: bool, dname: String):
		if banner_panel != null:
			_show_banner(("🎮 Controller Connected: %s" % (dname if dname != "" else "DualSense")) if is_conn else "📱 Controller Disconnected — Touch Controls Active", 3.5)
	)

	outline_mat = ShaderMaterial.new()
	outline_mat.shader = OUTLINE_SHADER

	_setup_scene_tree()
	_build_ui()
	action_combat = ActionCombatController.new()
	add_child(action_combat)
	action_combat.setup(self, ui)
	_load_location("LOC_NEXUS", Vector3(0, 1.2, 10))
	_set_mode("TITLE")

func _setup_scene_tree() -> void:
	world_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var smat := ProceduralSkyMaterial.new()
	smat.sky_top_color = Color(0.18, 0.52, 0.94)
	smat.sky_horizon_color = Color(0.86, 0.95, 1.0)
	smat.ground_bottom_color = Color(0.14, 0.24, 0.42)
	sky.sky_material = smat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.84, 0.88, 0.94)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.86
	env.tonemap_white = 1.48
	env.glow_enabled = false
	world_env.environment = env
	add_child(world_env)

	sun = DirectionalLight3D.new()
	sun.light_energy = 1.02
	sun.light_color = Color(1.0, 0.96, 0.89)
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.directional_shadow_max_distance = 58.0
	add_child(sun)

	cam = Camera3D.new()
	combat_cam = CombatCamera.new()
	add_child(combat_cam)
	combat_cam.setup(cam)
	cam.fov = 56.0
	cam.far = 650.0
	add_child(cam)

	world_root = Node3D.new(); add_child(world_root)
	combat_root = Node3D.new(); add_child(combat_root)
	vfx_root = Node3D.new(); add_child(vfx_root)

# ================= UI STYLE HELPERS =================
func _make_style(bg: Color, border := Color(0.95, 0.80, 0.25, 0.78), radius := 12, bw := 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg; sb.border_color = border
	sb.set_border_width_all(bw); sb.set_corner_radius_all(radius)
	sb.content_margin_left = 12; sb.content_margin_right = 12
	sb.content_margin_top = 8; sb.content_margin_bottom = 8
	return sb

func _make_panel(bg: Color, border := Color(0.95, 0.80, 0.25, 0.78)) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _make_style(bg, border))
	return p

func _make_btn(txt: String, col: Color, cb: Callable, font_sz := 15) -> Button:
	var b := Button.new()
	b.text = txt
	b.add_theme_font_size_override("font_size", font_sz)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_stylebox_override("normal", _make_style(col, col.lightened(0.35), 10, 2))
	b.add_theme_stylebox_override("hover", _make_style(col.lightened(0.14), Color.WHITE, 10, 2))
	b.add_theme_stylebox_override("pressed", _make_style(col.darkened(0.18), Color.WHITE, 10, 2))
	b.add_theme_stylebox_override("disabled", _make_style(Color(0.18, 0.20, 0.24, 0.72), Color(0.35, 0.35, 0.4), 10, 1))
	b.pressed.connect(func(): audio.play_sfx("click", -12.0); cb.call())
	return b

func _make_bar(val: float, max_val: float, fill_col: Color, h := 16.0) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.min_value = 0.0; pb.max_value = maxf(1.0, max_val)
	pb.value = clampf(val, 0.0, maxf(1.0, max_val))
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(150, h)
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.10, 0.16, 0.95); bg.border_color = Color(0.85, 0.90, 1.0, 0.35)
	bg.set_border_width_all(1); bg.set_corner_radius_all(6)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill_col; fg.set_corner_radius_all(5)
	pb.add_theme_stylebox_override("background", bg)
	pb.add_theme_stylebox_override("fill", fg)
	return pb

func _show_banner(msg: String, dur := 4.0) -> void:
	banner_lbl.text = msg
	banner_panel.visible = true
	banner_timer = dur

# ================= BUILD UNIFIED ANIME RPG UI =================
func _build_ui() -> void:
	ui = CanvasLayer.new(); add_child(ui)

	fx_overlay = Control.new()
	fx_overlay.set_script(FX_SCRIPT)
	fx_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	fx_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(fx_overlay)

	# ---------- 1. TITLE SCREEN ----------
	title_panel = Control.new()
	title_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(title_panel)

	var tbg := TextureRect.new()
	tbg.set_anchors_preset(Control.PRESET_FULL_RECT)
	tbg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tbg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var tbg_tex = load("res://art/title_bg.jpg")
	if tbg_tex is Texture2D: tbg.texture = tbg_tex
	title_panel.add_child(tbg)

	var tvig := ColorRect.new(); tvig.set_anchors_preset(Control.PRESET_FULL_RECT); tvig.color = Color(0.03, 0.05, 0.12, 0.44)
	title_panel.add_child(tvig)

	var t_hbox := HBoxContainer.new()
	t_hbox.set_anchors_preset(Control.PRESET_CENTER)
	t_hbox.offset_left = -430; t_hbox.offset_right = 430; t_hbox.offset_top = -200; t_hbox.offset_bottom = 200
	t_hbox.add_theme_constant_override("separation", 26)
	title_panel.add_child(t_hbox)

	var badge_card := _make_panel(Color(0.05, 0.08, 0.16, 0.90), Color(1.0, 0.82, 0.18, 0.95))
	badge_card.custom_minimum_size = Vector2(365, 0); t_hbox.add_child(badge_card)
	var bvb := VBoxContainer.new(); bvb.add_theme_constant_override("separation", 10); bvb.alignment = BoxContainer.ALIGNMENT_CENTER
	badge_card.add_child(bvb)

	var logo_rect := TextureRect.new()
	logo_rect.custom_minimum_size = Vector2(148, 148); logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var logo_tex = load("res://art/icon_192.png")
	if logo_tex is Texture2D: logo_rect.texture = logo_tex
	bvb.add_child(logo_rect)

	var t_title := Label.new(); t_title.text = "ANIME: ULTIMATE\nNAKAMA"
	t_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t_title.add_theme_font_size_override("font_size", 32); t_title.modulate = Color(1.0, 0.90, 0.24)
	bvb.add_child(t_title)

	var t_sub := Label.new()
	t_sub.text = "One Piece × Naruto × Dragon Ball Z × Bleach\n26 Heroes • 27 Worlds • Classic & Real-Time Action Mode"
	t_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t_sub.add_theme_font_size_override("font_size", 13); t_sub.modulate = Color(0.84, 0.94, 1.0)
	bvb.add_child(t_sub)

	var menu_card := _make_panel(Color(0.05, 0.08, 0.16, 0.90), Color(0.28, 0.84, 1.0, 0.9))
	menu_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL; t_hbox.add_child(menu_card)
	var mvb := VBoxContainer.new(); mvb.add_theme_constant_override("separation", 12); mvb.alignment = BoxContainer.ALIGNMENT_CENTER
	menu_card.add_child(mvb)

	var btn_cont := _make_btn("▶  CONTINUE ADVENTURE", Color(0.14, 0.68, 0.36), func():
		gs.load_game()
		_enter_explore(gs.current_location, gs.player_pos)
	, 19)
	btn_cont.custom_minimum_size = Vector2(0, 54); btn_cont.disabled = not gs.has_save_file()
	mvb.add_child(btn_cont)

	var btn_new := _make_btn("★  NEW GAME", Color(0.92, 0.44, 0.10), func():
		_start_new_game()
	, 19)
	btn_new.custom_minimum_size = Vector2(0, 54); mvb.add_child(btn_new)

	var btn_mode_t: Button = null
	btn_mode_t = _make_btn("⚔  MODE: " + ("REAL-TIME ACTION ⚡" if str(gs.settings.get("combat_mode", "CLASSIC")) == "ACTION" else "CLASSIC TURN-BASED"), Color(0.82, 0.24, 0.26), func():
		gs.settings["combat_mode"] = "CLASSIC" if str(gs.settings.get("combat_mode", "CLASSIC")) == "ACTION" else "ACTION"
		gs.save_game()
		btn_mode_t.text = "⚔  MODE: " + ("REAL-TIME ACTION ⚡" if str(gs.settings["combat_mode"]) == "ACTION" else "CLASSIC TURN-BASED")
	, 16)
	btn_mode_t.custom_minimum_size = Vector2(0, 46); mvb.add_child(btn_mode_t)

	var btn_dex_t := _make_btn("📖  NAKAMA-DEX (26 HEROES)", Color(0.56, 0.24, 0.86), _open_dex, 17)
	btn_dex_t.custom_minimum_size = Vector2(0, 48); mvb.add_child(btn_dex_t)

	var btn_set_t := _make_btn("⚙  SETTINGS", Color(0.22, 0.40, 0.72), _open_settings, 17)
	btn_set_t.custom_minimum_size = Vector2(0, 48); mvb.add_child(btn_set_t)

	# ---------- 2. EXPLORATION HUD ----------
	explore_hud = Control.new()
	explore_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	explore_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(explore_hud)

	# Top-Left Location, Leader Level & Quest Tracker (non-blocking so left-side touch joystick never gets swallowed)
	var tl_panel := _make_panel(Color(0.05, 0.08, 0.15, 0.88), Color(1.0, 0.80, 0.20, 0.88))
	tl_panel.position = Vector2(14, 14); tl_panel.custom_minimum_size = Vector2(360, 0)
	tl_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	explore_hud.add_child(tl_panel)
	var tl_vb := VBoxContainer.new(); tl_vb.add_theme_constant_override("separation", 3); tl_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE; tl_panel.add_child(tl_vb)

	var top_row := HBoxContainer.new(); top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE; tl_vb.add_child(top_row)
	world_lbl = Label.new(); world_lbl.text = "THE NEXUS"
	world_lbl.add_theme_font_size_override("font_size", 16); world_lbl.modulate = Color(1.0, 0.88, 0.28)
	world_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; world_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE; top_row.add_child(world_lbl)

	db_counter_lbl = Label.new(); db_counter_lbl.text = "🐉 0/7"
	db_counter_lbl.add_theme_font_size_override("font_size", 14); db_counter_lbl.modulate = Color(1.0, 0.62, 0.12)
	db_counter_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_child(db_counter_lbl)

	leader_hud_lbl = Label.new(); leader_hud_lbl.add_theme_font_size_override("font_size", 13)
	leader_hud_lbl.modulate = Color(0.45, 0.94, 1.0); leader_hud_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE; tl_vb.add_child(leader_hud_lbl)

	quest_tracker_lbl = Label.new(); quest_tracker_lbl.add_theme_font_size_override("font_size", 12)
	quest_tracker_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; quest_tracker_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE; tl_vb.add_child(quest_tracker_lbl)

	# Top-Center RPG Menu Bar: PARTY | QUESTS | WORLD MAP | DEX | OPTIONS
	var btn_bar := HBoxContainer.new()
	btn_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	btn_bar.offset_left = 385; btn_bar.offset_right = -175; btn_bar.offset_top = 14; btn_bar.offset_bottom = 58
	btn_bar.add_theme_constant_override("separation", 7); btn_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	explore_hud.add_child(btn_bar)
	btn_bar.add_child(_make_btn("PARTY", Color(0.14, 0.56, 0.88), _open_party_manager, 14))
	btn_bar.add_child(_make_btn("QUESTS", Color(0.86, 0.50, 0.10), _open_quest_log, 14))
	btn_bar.add_child(_make_btn("WORLD MAP", Color(0.14, 0.64, 0.42), _open_world_map, 14))
	btn_bar.add_child(_make_btn("NAKAMA-DEX", Color(0.56, 0.24, 0.86), _open_dex, 14))
	btn_bar.add_child(_make_btn("OPTIES", Color(0.28, 0.34, 0.44), _open_settings, 14))

	# Top-Right Minimap
	minimap = Control.new(); minimap.set_script(MINIMAP_SCRIPT)
	minimap.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	minimap.offset_left = -164; minimap.offset_right = -14; minimap.offset_top = 14; minimap.offset_bottom = 164
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE; explore_hud.add_child(minimap)

	# Bottom-Right Android Action Cluster: INTERACT, JUMP, SPRINT, SWITCH CHAR, CAM RESET
	action_btn = _make_btn("TALK", Color(0.95, 0.60, 0.10), _on_action_pressed, 18)
	action_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	action_btn.offset_left = -310; action_btn.offset_right = -18; action_btn.offset_top = -172; action_btn.offset_bottom = -114
	action_btn.visible = false; explore_hud.add_child(action_btn)

	var ctrl_row := HBoxContainer.new()
	ctrl_row.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ctrl_row.offset_left = -360; ctrl_row.offset_right = -18; ctrl_row.offset_top = -98; ctrl_row.offset_bottom = -24
	ctrl_row.add_theme_constant_override("separation", 8); ctrl_row.alignment = BoxContainer.ALIGNMENT_END
	ctrl_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	explore_hud.add_child(ctrl_row)

	ctrl_row.add_child(_make_btn("CAM", Color(0.28, 0.34, 0.44), func():
		if player_node != null: cam_yaw = player_node.rotation.y + PI; cam_pitch = 0.34
	, 13))
	ctrl_row.add_child(_make_btn("SWITCH", Color(0.52, 0.28, 0.84), _on_switch_leader, 13))
	sprint_btn = _make_btn("SPRINT", Color(0.18, 0.56, 0.86), func():
		is_sprinting = not is_sprinting
		sprint_btn.text = "SPRINT: ON" if is_sprinting else "SPRINT"
	, 13)
	ctrl_row.add_child(sprint_btn)
	ctrl_row.add_child(_make_btn("JUMP", Color(0.16, 0.70, 0.38), _do_jump, 15))

	var jhint := Label.new()
	jhint.text = "Left drag: Move | Right drag: Camera | Space: Jump | Shift: Sprint"
	jhint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	jhint.offset_left = 18; jhint.offset_top = -32; jhint.offset_right = 460; jhint.offset_bottom = -8
	jhint.add_theme_font_size_override("font_size", 12); jhint.modulate = Color(1, 1, 1, 0.72)
	jhint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	explore_hud.add_child(jhint)

	# ---------- 3. VISUAL NOVEL CUTSCENE & PORTRAIT DIALOGUE PANEL ----------
	cutscene_panel = Control.new(); cutscene_panel.set_anchors_preset(Control.PRESET_FULL_RECT); cutscene_panel.visible = false
	ui.add_child(cutscene_panel)
	cs_bg_rect = TextureRect.new(); cs_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	cs_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; cs_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	cutscene_panel.add_child(cs_bg_rect)
	var cs_dim := ColorRect.new(); cs_dim.set_anchors_preset(Control.PRESET_FULL_RECT); cs_dim.color = Color(0.02, 0.04, 0.10, 0.36)
	cutscene_panel.add_child(cs_dim)

	var cs_box := _make_panel(Color(0.04, 0.06, 0.14, 0.95), Color(1.0, 0.82, 0.22, 0.95))
	cs_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	cs_box.offset_left = 30; cs_box.offset_right = -30; cs_box.offset_top = -238; cs_box.offset_bottom = -18
	cutscene_panel.add_child(cs_box)
	var cs_row := HBoxContainer.new(); cs_row.add_theme_constant_override("separation", 14); cs_box.add_child(cs_row)
	var p_frame := _make_panel(Color(0.08, 0.10, 0.18, 0.96), Color(1.0, 0.84, 0.28, 0.95))
	p_frame.custom_minimum_size = Vector2(188, 188)
	cs_row.add_child(p_frame)
	cs_portrait_rect = TextureRect.new()
	cs_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cs_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cs_portrait_rect.custom_minimum_size = Vector2(174, 174)
	p_frame.add_child(cs_portrait_rect)

	var csvb := VBoxContainer.new(); csvb.add_theme_constant_override("separation", 8)
	csvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cs_row.add_child(csvb)
	var cshdr := HBoxContainer.new(); cshdr.add_theme_constant_override("separation", 10); csvb.add_child(cshdr)
	cs_speaker_lbl = Label.new(); cs_speaker_lbl.add_theme_font_size_override("font_size", 21)
	cs_speaker_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cshdr.add_child(cs_speaker_lbl)
	cs_mood_lbl = Label.new(); cs_mood_lbl.add_theme_font_size_override("font_size", 13)
	cs_mood_lbl.modulate = Color(0.74, 0.88, 1.0); cshdr.add_child(cs_mood_lbl)
	cshdr.add_child(_make_btn("SKIP ⏭", Color(0.32, 0.36, 0.46), _finish_cutscene, 14))
	cs_text_lbl = Label.new(); cs_text_lbl.add_theme_font_size_override("font_size", 17)
	cs_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; cs_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	csvb.add_child(cs_text_lbl)
	cs_choice_box = VBoxContainer.new(); cs_choice_box.add_theme_constant_override("separation", 6); cs_choice_box.visible = false
	csvb.add_child(cs_choice_box)
	var cs_foot := HBoxContainer.new(); cs_foot.alignment = BoxContainer.ALIGNMENT_END; csvb.add_child(cs_foot)
	cs_next_btn = _make_btn("NEXT ▶", Color(0.92, 0.48, 0.10), _advance_cutscene, 17)
	cs_next_btn.custom_minimum_size = Vector2(200, 42); cs_foot.add_child(cs_next_btn)

	# ---------- 4. COMBAT HUD WITH REAL HEALTHBARS & TRANSFORMATIONS ----------
	combat_hud = Control.new(); combat_hud.set_anchors_preset(Control.PRESET_FULL_RECT); combat_hud.visible = false
	ui.add_child(combat_hud)

	var cb_top := _make_panel(Color(0.05, 0.08, 0.16, 0.90), Color(1.0, 0.80, 0.20, 0.9))
	cb_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	cb_top.offset_left = 365; cb_top.offset_right = -365; cb_top.offset_top = 10; cb_top.offset_bottom = 52
	combat_hud.add_child(cb_top)
	combat_banner_lbl = Label.new(); combat_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combat_banner_lbl.add_theme_font_size_override("font_size", 15); combat_banner_lbl.modulate = Color(1.0, 0.92, 0.32)
	cb_top.add_child(combat_banner_lbl)

	var cp_panel := _make_panel(Color(0.05, 0.08, 0.16, 0.92), Color(0.24, 0.88, 0.56, 0.95))
	cp_panel.position = Vector2(14, 10); cp_panel.custom_minimum_size = Vector2(340, 0)
	combat_hud.add_child(cp_panel)
	combat_party_box = VBoxContainer.new(); combat_party_box.add_theme_constant_override("separation", 6)
	cp_panel.add_child(combat_party_box)

	var ce_panel := _make_panel(Color(0.14, 0.04, 0.08, 0.92), Color(0.98, 0.28, 0.30, 0.95))
	ce_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	ce_panel.offset_left = -352; ce_panel.offset_right = -14; ce_panel.offset_top = 10; ce_panel.offset_bottom = 210
	combat_hud.add_child(ce_panel)
	combat_enemy_box = VBoxContainer.new(); combat_enemy_box.add_theme_constant_override("separation", 8)
	ce_panel.add_child(combat_enemy_box)

	var cm_panel := _make_panel(Color(0.05, 0.08, 0.16, 0.95), Color(1.0, 0.82, 0.22, 0.95))
	cm_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	cm_panel.offset_left = 16; cm_panel.offset_right = -16; cm_panel.offset_top = -132; cm_panel.offset_bottom = -12
	combat_hud.add_child(cm_panel)
	var cm_vb := VBoxContainer.new(); cm_vb.add_theme_constant_override("separation", 7); cm_panel.add_child(cm_vb)
	combat_status_lbl = Label.new(); combat_status_lbl.add_theme_font_size_override("font_size", 15)
	combat_status_lbl.modulate = Color(1.0, 0.94, 0.42); cm_vb.add_child(combat_status_lbl)
	combat_moves_box = HBoxContainer.new(); combat_moves_box.add_theme_constant_override("separation", 8)
	combat_moves_box.size_flags_vertical = Control.SIZE_EXPAND_FILL; cm_vb.add_child(combat_moves_box)

	# ---------- 5. MODALS ----------
	party_panel = _make_modal(Color(0.28, 0.86, 1.0))
	quest_log_panel = _make_modal(Color(1.0, 0.82, 0.20))
	map_panel = _make_modal(Color(0.22, 0.92, 0.56))
	dex_panel = _make_modal(Color(0.76, 0.42, 1.0))

	settings_panel = _make_panel(Color(0.05, 0.08, 0.16, 0.96), Color(0.45, 0.78, 1.0))
	settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	settings_panel.offset_left = -265; settings_panel.offset_right = 265; settings_panel.offset_top = -220; settings_panel.offset_bottom = 220
	settings_panel.visible = false; ui.add_child(settings_panel)

	minigame_panel = _make_panel(Color(0.05, 0.08, 0.16, 0.96), Color(0.18, 0.92, 0.98))
	minigame_panel.set_anchors_preset(Control.PRESET_CENTER)
	minigame_panel.offset_left = -335; minigame_panel.offset_right = 335; minigame_panel.offset_top = -200; minigame_panel.offset_bottom = 200
	minigame_panel.visible = false; ui.add_child(minigame_panel)

	banner_panel = _make_panel(Color(0.06, 0.12, 0.22, 0.94), Color(1.0, 0.86, 0.24))
	banner_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	banner_panel.offset_left = 190; banner_panel.offset_right = -190; banner_panel.offset_top = 68; banner_panel.offset_bottom = 122
	banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_panel.visible = false; ui.add_child(banner_panel)
	banner_lbl = Label.new(); banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_lbl.add_theme_font_size_override("font_size", 16); banner_lbl.modulate = Color(1.0, 0.94, 0.34)
	banner_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_panel.add_child(banner_lbl)

func _make_modal(border: Color) -> PanelContainer:
	var p := _make_panel(Color(0.05, 0.07, 0.15, 0.97), border)
	p.set_anchors_preset(Control.PRESET_FULL_RECT)
	p.offset_left = 54; p.offset_right = -54; p.offset_top = 38; p.offset_bottom = -38
	p.visible = false; ui.add_child(p); return p

func _reset_input_state() -> void:
	joy_touch_id = -1
	cam_touch_id = -1
	joy_vec = Vector2.ZERO
	vel_xz = Vector2.ZERO
	joy_last_msec = 0

func _close_all_modals() -> void:
	if party_panel: party_panel.visible = false
	if quest_log_panel: quest_log_panel.visible = false
	if map_panel: map_panel.visible = false
	if dex_panel: dex_panel.visible = false
	if settings_panel: settings_panel.visible = false
	if minigame_panel: minigame_panel.visible = false
	_reset_input_state()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_reset_input_state()

func _set_mode(new_mode: String) -> void:
	mode = new_mode
	_reset_input_state()
	_interaction_busy = false
	title_panel.visible = (mode == "TITLE")
	explore_hud.visible = (mode == "EXPLORE")
	combat_hud.visible = (mode == "COMBAT")
	if action_combat != null and action_combat.hud_root != null:
		action_combat.hud_root.visible = (mode == "ACTION_COMBAT")
	cutscene_panel.visible = (mode == "CUTSCENE")
	world_root.visible = (mode != "COMBAT")
	combat_root.visible = (mode == "COMBAT")
	if sun != null:
		if mode == "COMBAT":
			sun.visible = true
			sun.light_energy = 1.18
			sun.light_color = Color(1.0, 0.97, 0.92)
			sun.rotation_degrees = Vector3(-42.0, 30.0, 0.0)
		else:
			var has_scene_sun: bool = (active_world_scene != null and is_instance_valid(active_world_scene) and active_world_scene.find_child("KeyLight", true, false) != null)
			sun.visible = not has_scene_sun
	if world_env != null and world_env.environment != null and mode in ["COMBAT", "ACTION_COMBAT"]:
		world_env.environment.tonemap_exposure = maxf(world_env.environment.tonemap_exposure, 0.95)
		world_env.environment.ambient_light_energy = maxf(world_env.environment.ambient_light_energy, 0.55)
	if mode == "EXPLORE":
		_snap_explore_camera()
		_update_explore_hud()

func _start_new_game() -> void:
	_close_all_modals()
	active_quest = null
	combat_busy = false
	_interaction_busy = false
	gs.reset_new_game()
	gs.save_game()
	_enter_explore("LOC_NEXUS", Vector3(0, 1.2, 10))
	_play_cutscene("res://art/cutscene_nexus.jpg", [
		{"speaker": "Monkey D. Luffy", "color": Color(0.95, 0.20, 0.22), "text": "WHOA!! Three giant dimensional gateways in one floating sky-citadel?!"},
		{"speaker": "Monkey D. Luffy", "color": Color(0.95, 0.20, 0.22), "text": "One Piece, Naruto, and Dragon Ball worlds are connected here! Let's explore, recruit up to 5 nakama, and master our transformations!"}
	], func():
		_set_mode("EXPLORE")
		_show_banner("Welcome to The Nexus! Try JUMP, SPRINT, or enter any Dimensional Gateway!", 4.8)
	)

func _enter_explore(loc_id: String, pos: Vector3) -> void:
	_close_all_modals()
	_load_location(loc_id, pos)
	_set_mode("EXPLORE")

func _update_explore_hud() -> void:
	db_counter_lbl.text = "🐉 %d/7" % gs.collected_dbs.size()
	var lid: String = gs.party[0]
	var ldef: Dictionary = gs.chars_by_id[lid]
	var lst := gs.get_char_stats(lid)
	leader_hud_lbl.text = "Leader: %s (Lv.%d | Party %d/5)" % [ldef["name"], lst["level"], gs.party.size()]

	var st_sum := gs.story.get_completion_summary() if gs.story != null else {}
	var st_active := gs.story.get_active_mission() if gs.story != null else {}
	var st_rec := gs.story.get_next_recommended_mission() if gs.story != null else {}
	var prog := "Story %d/%d | Quests %d/%d | ⏱ %s" % [
		int(st_sum.get("total_done", 0)), int(st_sum.get("total_missions", 0)),
		gs.completed_quests.size(), gs.quests_list.size(),
		gs.story.get_formatted_playtime() if gs.story != null else "00:00"
	]
	if not st_active.is_empty():
		var rem := gs.story.get_remaining_objectives(st_active["id"])
		var obj_txt := str(rem[0]["label"]) if not rem.is_empty() else "Mission completing..."
		var lname: String = gs.locations_by_id[st_active["location"]]["name"]
		quest_tracker_lbl.text = "STORY: %s (%s)\nObjective: %s\n%s" % [st_active["title"], lname, obj_txt, prog]
		minimap.active_mission_id = st_active["id"]
	elif not st_rec.is_empty():
		var lname: String = gs.locations_by_id[st_rec["location"]]["name"]
		quest_tracker_lbl.text = "NEXT STORY: %s\nTalk to %s (%s)\n%s" % [st_rec["title"], st_rec["giver"], lname, prog]
		minimap.active_mission_id = st_rec["id"]
	else:
		var nxt := gs.get_next_active_quest()
		if not nxt.is_empty():
			var lname: String = gs.locations_by_id[nxt["location"]]["name"]
			quest_tracker_lbl.text = "ACTIVE: %s\nTalk to %s (%s)\n%s" % [nxt["title"], nxt["giver"], lname, prog]
			minimap.active_mission_id = nxt["id"]
		else:
			quest_tracker_lbl.text = "ALL STORY ARCS COMPLETE!\nExplore freely, hunt Dragon Balls & level to 50!\n" + prog
			minimap.active_mission_id = ""

# ================= CUTSCENES & PORTRAIT DIALOGUE =================
func _play_cutscene(bg_path: String, lines: Array, on_done: Callable) -> void:
	cs_lines = lines; cs_idx = 0; cs_on_done = on_done
	if cs_choice_box != null:
		for ch in cs_choice_box.get_children(): ch.queue_free()
		cs_choice_box.visible = false
	if cs_next_btn != null: cs_next_btn.visible = true
	var tex = load(bg_path)
	if tex is Texture2D: cs_bg_rect.texture = tex
	_set_mode("CUTSCENE")
	_render_cutscene_line()

func _render_cutscene_line() -> void:
	if cs_idx >= cs_lines.size(): _finish_cutscene(); return
	var ln: Dictionary = cs_lines[cs_idx]
	var spk := str(ln.get("speaker", "Narrator"))
	var txt := str(ln.get("text", ""))
	var exp_p := str(ln.get("portrait", ""))
	var exp_e := str(ln.get("expr", ""))
	var resolved_expr := PortraitLibrary.infer_expression(txt, exp_e)
	cs_speaker_lbl.text = spk
	cs_speaker_lbl.modulate = ln.get("color", Color(1.0, 0.88, 0.28))
	if cs_mood_lbl != null:
		cs_mood_lbl.text = "[%s]" % resolved_expr.to_upper()
	if cs_portrait_rect != null:
		cs_portrait_rect.texture = PortraitLibrary.get_portrait_texture(spk, txt, exp_p, resolved_expr)
	cs_text_lbl.text = txt
	cs_next_btn.text = "START BATTLE ⚔" if (cs_idx == cs_lines.size() - 1 and active_quest != null) else "NEXT ▶"

func _play_dialogue_choice(bg_path: String, choice_cfg: Dictionary, on_done: Callable) -> void:
	var tex = load(bg_path)
	if tex is Texture2D: cs_bg_rect.texture = tex
	cs_on_done = on_done
	_set_mode("CUTSCENE")
	cs_speaker_lbl.text = "STORY CHOICE"
	cs_speaker_lbl.modulate = Color(1.0, 0.88, 0.28)
	if cs_mood_lbl != null: cs_mood_lbl.text = "[DECISION]"
	var lid: String = gs.party[0] if not gs.party.is_empty() else "CHAR_LUFFY"
	var lname := str(gs.chars_by_id.get(lid, {}).get("name", "Monkey D. Luffy"))
	if cs_portrait_rect != null:
		cs_portrait_rect.texture = PortraitLibrary.get_portrait_texture(lname, "", "", "determined")
	cs_text_lbl.text = str(choice_cfg.get("prompt", "Choose your response:"))
	if cs_next_btn != null: cs_next_btn.visible = false
	for ch in cs_choice_box.get_children(): ch.queue_free()
	cs_choice_box.visible = true
	for opt in choice_cfg.get("options", []):
		var opt_ref: Dictionary = opt
		var btn_cb := func():
			if gs.story != null:
				gs.story.set_flag(str(opt_ref.get("flag", "")), true)
				gs.save_game()
			cs_choice_box.visible = false
			if cs_next_btn != null: cs_next_btn.visible = true
			var rep = opt_ref.get("reply", null)
			if rep is Dictionary:
				_play_cutscene(bg_path, [rep], on_done)
			else:
				_finish_cutscene()
		cs_choice_box.add_child(_make_btn("▸ " + str(opt_ref.get("label", "Continue")), Color(0.18, 0.42, 0.78), btn_cb, 14))

func _advance_cutscene() -> void:
	cs_idx += 1
	if cs_idx >= cs_lines.size(): _finish_cutscene()
	else: _render_cutscene_line()

func _finish_cutscene() -> void:
	cutscene_panel.visible = false
	if cs_on_done.is_valid():
		var cb := cs_on_done; cs_on_done = Callable(); cb.call()
	# Safety guarantee: never remain stuck in CUTSCENE mode after cutscene finishes
	if mode == "CUTSCENE":
		_set_mode("EXPLORE")

# ================= WORLD MAP FAST TRAVEL (23 LOCATIONS) =================
func _open_world_map() -> void:
	for c in map_panel.get_children(): c.queue_free()
	var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 8); map_panel.add_child(vb)
	var hdr := HBoxContainer.new(); vb.add_child(hdr)
	var t := Label.new(); t.text = "🗺 WORLD MAP — Fast Travel (%d/23 Locations)" % gs.discovered_locations.size()
	t.add_theme_font_size_override("font_size", 19); t.modulate = Color(0.32, 0.96, 0.62); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(t)
	hdr.add_child(_make_btn("CLOSE", Color(0.76, 0.22, 0.22), func(): map_panel.visible = false, 14))

	var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; vb.add_child(sc)
	var lst := VBoxContainer.new(); lst.size_flags_horizontal = Control.SIZE_EXPAND_FILL; lst.add_theme_constant_override("separation", 6); sc.add_child(lst)

	for loc_id in gs.locations_by_id.keys():
		var loc: Dictionary = gs.locations_by_id[loc_id]
		var playable: bool = bool(loc.get("playable_3d", false))
		var here: bool = (loc_id == gs.current_location)
		var row := _make_panel(Color(0.09, 0.16, 0.14, 0.95) if playable else Color(0.07, 0.08, 0.12, 0.78), Color(0.28, 0.94, 0.56) if playable else Color(0.35, 0.38, 0.45, 0.5))
		lst.add_child(row)
		var hb := HBoxContainer.new(); row.add_child(hb)
		var l := Label.new()
		l.text = "[%s] %s %s\n%s" % [loc["franchise"], loc["name"], ("(CURRENT)" if here else ("(3D PLAYABLE)" if playable else "(PLANNED REGION)")), loc["desc"]]
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_theme_font_size_override("font_size", 13)
		l.modulate = Color.WHITE if playable else Color(0.62, 0.65, 0.72)
		hb.add_child(l)
		if playable and not here:
			var target_id: String = loc_id
			hb.add_child(_make_btn("FAST TRAVEL", Color(0.14, 0.58, 0.88), func():
				map_panel.visible = false
				audio.play_sfx("portal")
				_load_location(target_id, Vector3(0, 1.2, 10))
			, 13))
	map_panel.visible = true

# ================= NAKAMA-DEX (UNIFIED CENTRAL DATABASE) =================
func _open_dex() -> void:
	for c in dex_panel.get_children(): c.queue_free()
	var root_vb := VBoxContainer.new(); root_vb.add_theme_constant_override("separation", 10); dex_panel.add_child(root_vb)

	var total_h := gs.chars_by_id.size()
	var rec_h := gs.get_recruited_count()
	var hdr := HBoxContainer.new(); hdr.add_theme_constant_override("separation", 8); root_vb.add_child(hdr)
	var title := Label.new()
	title.text = "📖 NAKAMA-DEX — %d/%d Heroes Recruited | %d/%d Bosses Met" % [rec_h, total_h, gs.discovered_enemies.size(), gs.enemies_by_id.size()]
	title.add_theme_font_size_override("font_size", 18); title.modulate = Color(0.86, 0.62, 1.0); title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title)
	hdr.add_child(_make_btn("ALL", Color(0.46, 0.26, 0.78) if dex_filter == "ALL" else Color(0.20, 0.22, 0.30), func(): dex_filter = "ALL"; _open_dex(), 13))
	hdr.add_child(_make_btn("ONE PIECE", Color(0.86, 0.24, 0.22) if dex_filter == "One Piece" else Color(0.20, 0.22, 0.30), func(): dex_filter = "One Piece"; _open_dex(), 13))
	hdr.add_child(_make_btn("NARUTO", Color(0.92, 0.48, 0.10) if dex_filter == "Naruto" else Color(0.20, 0.22, 0.30), func(): dex_filter = "Naruto"; _open_dex(), 13))
	hdr.add_child(_make_btn("DBZ", Color(0.18, 0.46, 0.90) if dex_filter == "Dragon Ball Z" else Color(0.20, 0.22, 0.30), func(): dex_filter = "Dragon Ball Z"; _open_dex(), 13))
	hdr.add_child(_make_btn("CLOSE", Color(0.74, 0.20, 0.22), func(): dex_panel.visible = false, 13))

	var body_hb := HBoxContainer.new(); body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL; body_hb.add_theme_constant_override("separation", 12)
	root_vb.add_child(body_hb)

	var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(315, 0); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; body_hb.add_child(sc)
	var lst := VBoxContainer.new(); lst.size_flags_horizontal = Control.SIZE_EXPAND_FILL; lst.add_theme_constant_override("separation", 5); sc.add_child(lst)

	var entries: Array = []
	for cid in gs.chars_by_id.keys():
		var cd: Dictionary = gs.chars_by_id[cid]
		if dex_filter != "ALL" and cd["franchise"] != dex_filter: continue
		entries.append(cd)

	var sel_c = entries[0] if not entries.is_empty() else null
	for cd in entries:
		var cid: String = cd["id"]
		if cid == dex_selected_id: sel_c = cd
		var rec := gs.is_recruited(cid)
		var st := gs.get_char_stats(cid)
		var tag := ("★ Lv.%d " % st["level"]) if rec else "🔒 "
		var bcol: Color = cd["color"].darkened(0.35) if rec else Color(0.14, 0.16, 0.22)
		if cid == dex_selected_id: bcol = cd["color"] if rec else Color(0.28, 0.24, 0.36)
		lst.add_child(_make_btn("%s%s [%s]" % [tag, (cd["name"] if rec else cd["name"] + " (Locked)"), cd["franchise"]], bcol, func(): dex_selected_id = cid; _open_dex(), 13))

	var det := _make_panel(Color(0.08, 0.10, 0.18, 0.96), Color(0.95, 0.80, 0.25, 0.85))
	det.size_flags_horizontal = Control.SIZE_EXPAND_FILL; det.size_flags_vertical = Control.SIZE_EXPAND_FILL; body_hb.add_child(det)
	var dsc := ScrollContainer.new(); dsc.size_flags_vertical = Control.SIZE_EXPAND_FILL; det.add_child(dsc)
	var dvb := VBoxContainer.new(); dvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; dvb.add_theme_constant_override("separation", 7); dsc.add_child(dvb)

	if sel_c != null:
		var cid: String = sel_c["id"]
		var rec := gs.is_recruited(cid)
		var st := gs.get_char_stats(cid)
		var h_lbl := Label.new(); h_lbl.text = "%s — %s" % [sel_c["name"], sel_c["title"]]
		h_lbl.add_theme_font_size_override("font_size", 21); h_lbl.modulate = sel_c["color"].lightened(0.25)
		dvb.add_child(h_lbl)

		var asset_note := "Dedicated 3D Model (Unrigged v9.0)" if (bool(sel_c["has_custom_model"]) and not bool(sel_c.get("rigged", true))) else ("Dedicated 3D Model" if bool(sel_c["has_custom_model"]) else "Integration Placeholder Model")
		var meta := Label.new()
		meta.text = "%s | %s | Element: %s | Lv.%d (XP %d/%d) | %s | %s" % [sel_c["franchise"], sel_c["role"], sel_c["element"], st["level"], st["xp"], st["xp_next"], ("RECRUITED ✓" if rec else "LOCKED 🔒"), asset_note]
		meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; meta.add_theme_font_size_override("font_size", 13); meta.modulate = Color(0.78, 0.92, 1.0)
		dvb.add_child(meta)

		for srow_d in [
			["HP",  st["max_hp"], 1050.0, Color(0.20, 0.84, 0.42)],
			["ATK", st["atk"],    220.0,  Color(0.96, 0.36, 0.24)],
			["DEF", st["def"],    120.0,  Color(0.24, 0.64, 0.96)],
			["SPD", st["spd"],    170.0,  Color(0.98, 0.80, 0.20)]
		]:
			var sr := HBoxContainer.new(); sr.add_theme_constant_override("separation", 10); dvb.add_child(sr)
			var sl := Label.new(); sl.text = "%-4s %4d" % [srow_d[0], srow_d[1]]; sl.custom_minimum_size = Vector2(95, 0); sl.add_theme_font_size_override("font_size", 13)
			sr.add_child(sl); sr.add_child(_make_bar(float(srow_d[1]), float(srow_d[2]), srow_d[3], 13.0))

		var bio_l := Label.new(); bio_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; bio_l.add_theme_font_size_override("font_size", 13)
		bio_l.text = "\nBIO: " + sel_c["bio"] + "\nUNLOCK: " + sel_c["recruit_hint"]
		dvb.add_child(bio_l)

		var tfs: Array = sel_c.get("transforms", [])
		if not tfs.is_empty():
			var tf_names := tfs.map(func(x): return "%s (Lv.%d, +%d%% ATK)" % [x["name"], x["unlock_lv"], int((float(x["atk_mult"]) - 1.0) * 100.0)])
			var tfl := Label.new(); tfl.text = "TRANSFORMATIONS: " + ", ".join(tf_names)
			tfl.add_theme_font_size_override("font_size", 13); tfl.modulate = Color(1.0, 0.86, 0.28); tfl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			dvb.add_child(tfl)

		var mh := Label.new(); mh.text = "\nABILITIES (MAX 4 EQUIPPED):"; mh.add_theme_font_size_override("font_size", 14); mh.modulate = Color(0.42, 0.92, 1.0)
		dvb.add_child(mh)
		for aid in sel_c["attacks"]:
			var ad: Dictionary = gs.attacks_by_id[aid]
			var ml := Label.new()
			ml.text = "• %s [Lv.%d | %d SP | %.1fx | %s] — %s" % [ad["name"], ad["unlock_lv"], ad["sp"], ad["power"], ad["target"], ad["desc"]]
			ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; ml.add_theme_font_size_override("font_size", 12)
			dvb.add_child(ml)

	dex_panel.visible = true

# ================= 5-MEMBER PARTY MANAGER =================
func _open_party_manager() -> void:
	for c in party_panel.get_children(): c.queue_free()
	var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 8); party_panel.add_child(vb)

	var hdr := HBoxContainer.new(); vb.add_child(hdr)
	var syn := gs.get_party_synergy()
	var t := Label.new(); t.text = "PARTY (%d/5 Active | %d/21 Recruited | %s | Reserve XP 55%%)" % [gs.party.size(), gs.get_recruited_count(), str(syn["label"])]
	t.add_theme_font_size_override("font_size", 14); t.modulate = Color(0.32, 0.94, 1.0); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(t)
	hdr.add_child(_make_btn("CLOSE", Color(0.76, 0.22, 0.22), func():
		party_panel.visible = false
		_spawn_party_in_world(player_node.position if player_node else Vector3(0, 1.2, 10))
		_update_explore_hud()
	, 14))

	var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; vb.add_child(sc)
	var lst := VBoxContainer.new(); lst.size_flags_horizontal = Control.SIZE_EXPAND_FILL; lst.add_theme_constant_override("separation", 6); sc.add_child(lst)

	for cid in gs.chars_by_id.keys():
		var h: Dictionary = gs.chars_by_id[cid]
		var owned := gs.is_recruited(cid)
		var st := gs.get_char_stats(cid)
		var idx := gs.party.find(cid)
		var evo := EvolutionDB.get_evolution_for(cid)
		var evo_txt := ("★ EVOLVED: " + str(evo.get("evolved_form", ""))) if bool(st.get("evolved", false)) else ("Evolves Lv.%d -> %s" % [int(evo.get("req_lv", 15)), str(evo.get("evolved_form", ""))])
		var row := _make_panel(Color(0.10, 0.14, 0.22, 0.95) if owned else Color(0.07, 0.08, 0.12, 0.80), Color(1.0, 0.84, 0.24) if bool(st.get("evolved", false)) else (h["color"] if idx >= 0 else Color(0.35, 0.4, 0.5, 0.5)))
		lst.add_child(row)
		var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 8); row.add_child(hb)
		var role_txt := " [LEADER]" if idx == 0 else (" [SLOT %d]" % (idx + 1) if idx > 0 else (" [RESERVE]" if owned else " [LOCKED]"))
		var info := Label.new()
		info.text = "%s (%s) Lv.%d%s — %s\nHP %d | ATK %d | DEF %d | SPD %d — %s" % [h["name"], h["franchise"], st["level"], role_txt, evo_txt, st["max_hp"], st["atk"], st["def"], st["spd"], ("Ready" if owned else "Unlock: " + h["recruit_hint"])]
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL; info.add_theme_font_size_override("font_size", 12)
		info.modulate = Color.WHITE if owned else Color(0.62, 0.65, 0.72)
		hb.add_child(info)
		if owned:
			var c_ref: String = cid
			if idx != 0:
				hb.add_child(_make_btn("SET LEADER", Color(0.90, 0.58, 0.10), func():
					gs.set_leader(c_ref); gs.save_game(); _open_party_manager()
				, 12))
			if idx == -1 and gs.party.size() < GameState.MAX_PARTY:
				hb.add_child(_make_btn("+ ADD", Color(0.14, 0.66, 0.34), func():
					gs.add_to_party(c_ref); gs.save_game(); _open_party_manager()
				, 12))
			elif idx > 0:
				hb.add_child(_make_btn("REMOVE", Color(0.56, 0.24, 0.24), func():
					gs.remove_from_party(c_ref); gs.save_game(); _open_party_manager()
				, 12))
	party_panel.visible = true

func _open_quest_log() -> void:
	for c in quest_log_panel.get_children(): c.queue_free()
	var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 8); quest_log_panel.add_child(vb)
	var hdr := HBoxContainer.new(); vb.add_child(hdr)
	var st_sum := gs.story.get_completion_summary() if gs.story != null else {}
	var t := Label.new(); t.text = "STORY ARCS (%d/%d) & QUESTS (%d/%d) | ⏱ %s | 🐉 %d/7" % [
		int(st_sum.get("total_done", 0)), int(st_sum.get("total_missions", 0)),
		gs.completed_quests.size(), gs.quests_list.size(),
		gs.story.get_formatted_playtime() if gs.story != null else "00:00",
		gs.collected_dbs.size()
	]
	t.add_theme_font_size_override("font_size", 15); t.modulate = Color(1.0, 0.86, 0.24); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(t)
	hdr.add_child(_make_btn("CLOSE", Color(0.76, 0.22, 0.22), func(): quest_log_panel.visible = false, 14))

	var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; vb.add_child(sc)
	var lst := VBoxContainer.new(); lst.size_flags_horizontal = Control.SIZE_EXPAND_FILL; lst.add_theme_constant_override("separation", 6); sc.add_child(lst)

	if gs.story != null:
		var sh := Label.new()
		sh.text = "=== THE SHATTERED NEXUS SAGA (STORY EXPANSION — 24 MISSIONS) ==="
		sh.add_theme_font_size_override("font_size", 14); sh.modulate = Color(0.45, 0.92, 1.0)
		lst.add_child(sh)
		for m in gs.story.missions:
			var mid: String = m["id"]
			var s_done := gs.story.is_mission_completed(mid)
			var s_act := (gs.story.active_mission_id == mid)
			var s_avail := gs.story.is_mission_available(mid)
			var sloc_name: String = gs.locations_by_id[m["location"]]["name"]
			var srow := _make_panel(
				Color(0.08, 0.16, 0.12, 0.92) if s_done else (Color(0.14, 0.12, 0.24, 0.96) if s_act else Color(0.09, 0.11, 0.18, 0.92)),
				Color(0.24, 0.86, 0.42) if s_done else (Color(0.32, 0.92, 1.0) if s_act else (Color(1.0, 0.78, 0.20) if s_avail else Color(0.38, 0.38, 0.46)))
			)
			lst.add_child(srow)
			var shb := HBoxContainer.new(); srow.add_child(shb)
			var stag := "[DONE]" if s_done else ("[ACTIVE]" if s_act else ("[OPEN]" if s_avail else "[LOCKED]"))
			var stype := "SIDE/" + str(m["type"]) if bool(m.get("optional", false)) else str(m["type"])
			var slbl := Label.new()
			slbl.text = "%s [%s | ~%dm] %s\n%s — %s (+%d XP)" % [stag, stype, int(m.get("est_minutes", 5)), m["title"], m["desc"], sloc_name, int(m.get("xp", 200))]
			slbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; slbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; slbl.add_theme_font_size_override("font_size", 12)
			shb.add_child(slbl)
			var slid: String = m["location"]
			var go_cb := func():
				quest_log_panel.visible = false
				audio.play_sfx("portal")
				_load_location(slid, Vector3(0, 1.2, 10))
			shb.add_child(_make_btn("GO TO MAP", Color(0.18, 0.54, 0.88), go_cb, 12))

		var ch := Label.new()
		ch.text = "=== CLASSIC WORLD QUESTS (15 QUESTS) ==="
		ch.add_theme_font_size_override("font_size", 14); ch.modulate = Color(1.0, 0.86, 0.28)
		lst.add_child(ch)

	for q in gs.quests_list:
		var done := gs.completed_quests.has(q["id"])
		var avail := gs.is_quest_available(q)
		var loc_name: String = gs.locations_by_id[q["location"]]["name"]
		var rec_names: Array = []
		for rcid in q.get("recruits", []): rec_names.append(gs.chars_by_id[rcid]["name"])
		var rec_str := (" | Recruits: " + ", ".join(rec_names)) if not rec_names.is_empty() else ""
		var row := _make_panel(Color(0.08, 0.16, 0.12, 0.92) if done else Color(0.10, 0.12, 0.20, 0.92), Color(0.24, 0.86, 0.42) if done else (Color(1.0, 0.78, 0.20) if avail else Color(0.4, 0.4, 0.48)))
		lst.add_child(row)
		var hb := HBoxContainer.new(); row.add_child(hb)
		var status_tag := "[DONE]" if done else ("[OPEN]" if avail else "[LOCKED]")
		var lbl := Label.new()
		lbl.text = "%s [%s] %s\n%s — Talk to %s in %s (+%d XP%s)" % [status_tag, q["type"], q["title"], q["desc"], q["giver"], loc_name, q["xp"], rec_str]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; lbl.add_theme_font_size_override("font_size", 12)
		hb.add_child(lbl)
		var lid: String = q["location"]
		hb.add_child(_make_btn("GO TO MAP", Color(0.14, 0.52, 0.86), func():
			quest_log_panel.visible = false
			audio.play_sfx("portal")
			_load_location(lid, Vector3(0, 1.2, 10))
		, 12))
	quest_log_panel.visible = true

func _open_settings() -> void:
	for c in settings_panel.get_children(): c.queue_free()
	var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 10); settings_panel.add_child(vb)
	var t := Label.new(); t.text = "SETTINGS"; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 20); t.modulate = Color(0.45, 0.88, 1.0); vb.add_child(t)

	vb.add_child(_make_btn("Camera Sensitivity: %.1fx" % float(gs.settings["cam_sens"]), Color(0.16, 0.42, 0.72), func():
		var cur := float(gs.settings["cam_sens"])
		gs.settings["cam_sens"] = 1.5 if cur < 1.2 else (0.6 if cur > 1.2 else 1.0)
		gs.save_game(); _open_settings()
	, 15))
	vb.add_child(_make_btn("Anime Outlines: %s" % ("ON" if bool(gs.settings["outlines"]) else "OFF"), Color(0.16, 0.54, 0.46), func():
		gs.settings["outlines"] = not bool(gs.settings["outlines"]); gs.save_game(); _open_settings()
	, 15))
	vb.add_child(_make_btn("Audio SFX: %s" % ("ON" if bool(gs.settings.get("audio_on", true)) else "OFF"), Color(0.24, 0.48, 0.68), func():
		gs.settings["audio_on"] = not bool(gs.settings.get("audio_on", true))
		audio.enabled = bool(gs.settings["audio_on"])
		gs.save_game(); _open_settings()
	, 15))
	var cur_spd := gs.get_battle_speed()
	var spd_lbl := Label.new()
	spd_lbl.text = "Battle Speed: %s" % GameState.battle_speed_label(cur_spd)
	spd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	spd_lbl.add_theme_font_size_override("font_size", 14)
	spd_lbl.modulate = Color(0.95, 0.88, 0.42)
	vb.add_child(spd_lbl)
	var spd_row := HBoxContainer.new()
	spd_row.add_theme_constant_override("separation", 6)
	vb.add_child(spd_row)
	for opt in GameState.BATTLE_SPEED_OPTIONS:
		var spd_val: float = float(opt)
		var active_opt: bool = absf(cur_spd - spd_val) < 0.05
		var short_lbl: String = "%.2fx" % spd_val if absf(spd_val - 0.75) < 0.01 or absf(spd_val - 1.25) < 0.01 else "%.1fx" % spd_val
		var sub_name: String = "Slow" if absf(spd_val - 0.75) < 0.01 else ("Normal" if absf(spd_val - 1.0) < 0.01 else ("Fast" if absf(spd_val - 1.25) < 0.01 else "V.Fast"))
		var spd_cb := func():
			gs.set_battle_speed(spd_val)
			if combat_cam != null: combat_cam.set_speed_scale(gs.get_battle_speed())
			if fx_overlay != null and fx_overlay.has_method("set_speed_scale"): fx_overlay.set_speed_scale(gs.get_battle_speed())
			CombatVFX.set_speed_scale(gs.get_battle_speed())
			gs.save_game()
			_open_settings()
		var b := _make_btn("%s\n%s" % [short_lbl, sub_name], Color(0.84, 0.56, 0.14) if active_opt else Color(0.26, 0.24, 0.40), spd_cb, 12)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spd_row.add_child(b)
	# Combat Mode Switcher: Classic Turn-Based vs Real-Time Action Mode
	var cur_cm: String = str(gs.settings.get("combat_mode", "CLASSIC"))
	var cm_btn := _make_btn("⚔ COMBAT MODE: " + ("REAL-TIME ACTION ⚡" if cur_cm == "ACTION" else "CLASSIC TURN-BASED"),
		Color(0.84, 0.28, 0.22) if cur_cm == "ACTION" else Color(0.24, 0.48, 0.84), func():
			gs.settings["combat_mode"] = "CLASSIC" if str(gs.settings.get("combat_mode", "CLASSIC")) == "ACTION" else "ACTION"
			gs.save_game()
			_show_banner("Combat Mode: %s" % ("⚡ REAL-TIME ACTION" if gs.settings["combat_mode"] == "ACTION" else "CLASSIC TURN-BASED"), 3.0)
			_open_settings()
	, 14)
	vb.add_child(cm_btn)

	# PS5 DualSense / Gamepad Settings (Bluetooth & USB-C)
	var ctrl_on: bool = bool(gs.settings.get("ctrl_enabled", true))
	var ctrl_dz: float = float(gs.settings.get("ctrl_deadzone", 0.18))
	var ctrl_sens: float = float(gs.settings.get("ctrl_sens", 1.0))
	var ctrl_status := ("Connected (%s)" % gamepad.device_name) if (gamepad != null and gamepad.connected) else "Not Connected (Touch Active)"
	var ctrl_lbl := Label.new()
	ctrl_lbl.text = "🎮 PS5 DualSense / Gamepad: %s" % ctrl_status
	ctrl_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ctrl_lbl.add_theme_font_size_override("font_size", 13)
	ctrl_lbl.modulate = Color(0.54, 0.90, 1.0)
	vb.add_child(ctrl_lbl)
	var ctrl_row := HBoxContainer.new(); ctrl_row.add_theme_constant_override("separation", 6); vb.add_child(ctrl_row)
	var b_en := _make_btn("CTRL: " + ("ON" if ctrl_on else "OFF"), Color(0.18, 0.56, 0.42) if ctrl_on else Color(0.36, 0.28, 0.34), func():
		gs.settings["ctrl_enabled"] = not bool(gs.settings.get("ctrl_enabled", true))
		if gamepad != null: gamepad.configure(bool(gs.settings["ctrl_enabled"]), float(gs.settings.get("ctrl_deadzone", 0.18)), float(gs.settings.get("ctrl_sens", 1.0)))
		gs.save_game(); _open_settings()
	, 12)
	b_en.size_flags_horizontal = Control.SIZE_EXPAND_FILL; ctrl_row.add_child(b_en)
	var b_dz := _make_btn("Deadzone: %.2f" % ctrl_dz, Color(0.24, 0.34, 0.56), func():
		var nxt := 0.12 if ctrl_dz >= 0.27 else (0.18 if ctrl_dz < 0.15 else (0.24 if ctrl_dz < 0.21 else 0.30))
		gs.settings["ctrl_deadzone"] = nxt
		if gamepad != null: gamepad.configure(bool(gs.settings.get("ctrl_enabled", true)), nxt, float(gs.settings.get("ctrl_sens", 1.0)))
		gs.save_game(); _open_settings()
	, 12)
	b_dz.size_flags_horizontal = Control.SIZE_EXPAND_FILL; ctrl_row.add_child(b_dz)
	var b_sn := _make_btn("Stick Sens: %.1fx" % ctrl_sens, Color(0.24, 0.34, 0.56), func():
		var nxt := 0.7 if ctrl_sens >= 1.75 else (1.0 if ctrl_sens < 0.85 else (1.4 if ctrl_sens < 1.2 else 1.8))
		gs.settings["ctrl_sens"] = nxt
		if gamepad != null: gamepad.configure(bool(gs.settings.get("ctrl_enabled", true)), float(gs.settings.get("ctrl_deadzone", 0.18)), nxt)
		gs.save_game(); _open_settings()
	, 12)
	b_sn.size_flags_horizontal = Control.SIZE_EXPAND_FILL; ctrl_row.add_child(b_sn)

	if mode != "TITLE":
		vb.add_child(_make_btn("SAVE & RETURN TO TITLE", Color(0.74, 0.42, 0.12), func():
			if player_node != null: gs.player_pos = player_node.position
			gs.save_game(); settings_panel.visible = false; _set_mode("TITLE")
		, 15))
	vb.add_child(_make_btn("CLOSE", Color(0.32, 0.36, 0.44), func(): settings_panel.visible = false, 15))
	settings_panel.visible = true

# ================= PLAYABLE MINI-GAMES =================
func _start_minigame(mg_type: String) -> void:
	mg_active_type = mg_type; mg_score = 0; mg_timer = 10.0; mg_needle = 0.0; mg_dir = 1.0; mg_quiz_idx = 0
	_set_mode("MINIGAME")
	for c in minigame_panel.get_children(): c.queue_free()
	var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 12); vb.alignment = BoxContainer.ALIGNMENT_CENTER
	minigame_panel.add_child(vb)

	if mg_type == "MINIGAME_RAMEN":
		var tl := Label.new(); tl.text = "🍜 ICHIRAKU RAMEN CHALLENGE!"; tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.add_theme_font_size_override("font_size", 21); tl.modulate = Color(1.0, 0.84, 0.24); vb.add_child(tl)
		mg_info_lbl = Label.new(); mg_info_lbl.text = "Tap fast! Eat 16 bowls in 10s! Reward: +20 Team HP & Recruit Sanji!"
		mg_info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; mg_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vb.add_child(mg_info_lbl)
		mg_bar_ctrl = _make_bar(0, 16, Color(0.98, 0.56, 0.12), 24.0); vb.add_child(mg_bar_ctrl)
		mg_action_btn = _make_btn("🍜 EAT RAMEN! (0/16)", Color(0.92, 0.44, 0.10), func():
			mg_score += 1; mg_bar_ctrl.value = mg_score; mg_action_btn.text = "🍜 EAT RAMEN! (%d/16)" % mg_score
			if mg_score >= 16: _win_minigame("MINIGAME_RAMEN", 20, 0, "CHAR_SANJI", "RAMEN CHAMPION! +20 Team HP & Sanji recruited!")
		, 21)
		mg_action_btn.custom_minimum_size = Vector2(0, 64); vb.add_child(mg_action_btn)
	elif mg_type == "MINIGAME_KI":
		var tl := Label.new(); tl.text = "⚡ 100x GRAVITY KI-TRAINING!"; tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.add_theme_font_size_override("font_size", 21); tl.modulate = Color(0.28, 0.90, 1.0); vb.add_child(tl)
		mg_info_lbl = Label.new(); mg_info_lbl.text = "Hit KI-BURST between 38% and 66%! (4 hits -> +6 Team ATK & Recruit Gohan!)"
		mg_info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; mg_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vb.add_child(mg_info_lbl)
		mg_bar_ctrl = _make_bar(50, 100, Color(0.18, 0.88, 0.48), 26.0); vb.add_child(mg_bar_ctrl)
		mg_action_btn = _make_btn("⚡ KI-BURST! (0/4)", Color(0.16, 0.58, 0.94), func():
			if mg_needle >= 38.0 and mg_needle <= 66.0:
				mg_score += 1; mg_action_btn.text = "⚡ PERFECT! (%d/4)" % mg_score
				if mg_score >= 4: _win_minigame("MINIGAME_KI", 0, 6, "CHAR_GOHAN", "GRAVITY MASTERED! +6 Team ATK & Gohan recruited!")
			else:
				mg_info_lbl.text = "Missed zone (%.0f%%)! Aim between 38%% and 66%%!" % mg_needle
		, 21)
		mg_action_btn.custom_minimum_size = Vector2(0, 62); vb.add_child(mg_action_btn)
	else:
		_render_quiz_step(vb)

	vb.add_child(_make_btn("EXIT", Color(0.45, 0.24, 0.26), func(): minigame_panel.visible = false; mg_active_type = ""; _set_mode("EXPLORE"), 14))
	minigame_panel.visible = true

func _render_quiz_step(vb: VBoxContainer) -> void:
	var qs := [
		{"q": "Which Devil Fruit did Monkey D. Luffy eat?", "opts": ["Mera Mera no Mi", "Gomu Gomu no Mi", "Ope Ope no Mi"], "ans": 1},
		{"q": "Where did Team 7 fight Zabuza Momochi?", "opts": ["Land of Waves", "Sunagakure", "Valley of the End"], "ans": 0},
		{"q": "How many Dragon Balls summon Shenron?", "opts": ["5", "9", "7"], "ans": 2}
	]
	for c in vb.get_children(): c.queue_free()
	var tl := Label.new(); tl.text = "🧭 GRAND LINE ANIME QUIZ (%d/3)" % [mg_quiz_idx + 1]; tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 21); tl.modulate = Color(1.0, 0.84, 0.24); vb.add_child(tl)
	var cur_q: Dictionary = qs[mg_quiz_idx]
	var ql := Label.new(); ql.text = cur_q["q"]; ql.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; ql.add_theme_font_size_override("font_size", 17); vb.add_child(ql)
	for oi in range(cur_q["opts"].size()):
		var opt_idx := oi
		vb.add_child(_make_btn(cur_q["opts"][oi], Color(0.20, 0.44, 0.78), func():
			if opt_idx == int(cur_q["ans"]):
				mg_quiz_idx += 1
				if mg_quiz_idx >= qs.size(): _win_minigame("MINIGAME_QUIZ", 15, 4, "CHAR_LAW", "ANIME MASTER! +15 HP, +4 ATK & Trafalgar Law recruited!")
				else:
					_render_quiz_step(vb)
					vb.add_child(_make_btn("EXIT", Color(0.45, 0.24, 0.26), func(): minigame_panel.visible = false; mg_active_type = ""; _set_mode("EXPLORE"), 14))
			else:
				_show_banner("Wrong answer! Try again!", 2.0)
		, 15))

func _win_minigame(mg_id: String, add_hp: int, add_atk: int, rec_cid: String, msg: String) -> void:
	minigame_panel.visible = false; mg_active_type = ""
	audio.play_sfx("victory")
	if not gs.completed_minigames.has(mg_id):
		gs.completed_minigames.append(mg_id)
		gs.bonus_hp += add_hp; gs.bonus_atk += add_atk
		if rec_cid != "": gs.recruit_character(rec_cid)
		gs.save_game()
		_show_banner(msg, 5.2)
	else:
		_show_banner("Challenge cleared again!", 3.0)
	_set_mode("EXPLORE")

# ================= 3D MODEL LOADER & BRIGHT ANIME MATERIALS =================
func _resolve_model_path(model_key: String) -> String:
	if model_key.begins_with("res://"):
		return model_key
	return "res://models/%s.glb" % model_key

func _compute_local_min_y(node: Node, acc_xform: Transform3D) -> float:
	var best := 9999.0
	var cur_xf := acc_xform
	if node is Node3D:
		cur_xf = acc_xform * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			var aabb := mi.mesh.get_aabb()
			for ix in [0.0, 1.0]:
				for iy in [0.0, 1.0]:
					for iz in [0.0, 1.0]:
						var corner := aabb.position + Vector3(aabb.size.x * ix, aabb.size.y * iy, aabb.size.z * iz)
						best = minf(best, (cur_xf * corner).y)
	for ch in node.get_children():
		best = minf(best, _compute_local_min_y(ch, cur_xf))
	return best

func _load_glb(res_path: String, add_outline := true, tint := Color.WHITE) -> Node3D:
	var packed = load(res_path)
	if packed is PackedScene:
		var inst: Node3D = packed.instantiate()
		var use_out: bool = add_outline and bool(gs.settings["outlines"])
		for sk in ["hero_luffy", "hero_zoro", "hero_naruto", "hero_goku", "hero_kakashi", "map_"]:
			if res_path.find(sk) != -1:
				use_out = false; break
		_apply_anime_style(inst, use_out, tint)
		# Auto-ground character models so feet never sink partially underground
		if add_outline and res_path.find("map_") == -1:
			var min_y := _compute_local_min_y(inst, Transform3D.IDENTITY)
			if min_y < -0.05 and min_y > -2.5:
				var wrap := Node3D.new()
				wrap.name = inst.name + "_Grounded"
				inst.position.y += -min_y
				wrap.add_child(inst)
				return wrap
		return inst
	var fb := MeshInstance3D.new(); fb.mesh = CapsuleMesh.new(); return fb

func _apply_anime_style(node: Node, add_outline: bool, tint := Color.WHITE) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s in range(mi.mesh.get_surface_count()):
				var mat = mi.get_active_material(s)
				if mat is StandardMaterial3D:
					var dup := mat.duplicate() as StandardMaterial3D
					dup.metallic = 0.0; dup.metallic_texture = null; dup.roughness = 0.74
					dup.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
					dup.specular_mode = BaseMaterial3D.SPECULAR_TOON
					if tint != Color.WHITE: dup.albedo_color = dup.albedo_color.lerp(tint, 0.35)
					if add_outline and not mi.name.begins_with("HeadFace"):
						dup.next_pass = outline_mat
					mi.set_surface_override_material(s, dup)
	for ch in node.get_children():
		_apply_anime_style(ch, add_outline, tint)

func _add_trimesh(node: Node) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		(node as MeshInstance3D).create_trimesh_collision()
	for ch in node.get_children():
		_add_trimesh(ch)

# ================= STRICT COLLISION, STAIR TRAVERSAL, JUMP, GRAVITY & CAMERA AVOIDANCE =================
func _probe_ground(xz: Vector3, ref_y: float, move_dir := Vector3.ZERO) -> Dictionary:
	if absf(xz.x) > world_bound_x or absf(xz.z) > world_bound_z: return {"ok": false}
	var space := get_world_3d().direct_space_state
	if space == null: return {"ok": true, "y": ref_y, "normal": Vector3.UP}
	var top_y := ref_y + 1.25
	var bot_y := ref_y - 3.80
	var ghit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(xz.x, top_y, xz.z), Vector3(xz.x, bot_y, xz.z)))
	if ghit and ghit.has("position"):
		var ny: float = float(ghit["position"].y)
		var nrm: Vector3 = ghit["normal"]
		if nrm.y >= 0.36 and ny >= world_water_y:
			return {"ok": true, "y": ny, "normal": nrm}
	# Stair-riser lookahead: when hitting a vertical stair riser edge, sample slightly ahead to find the adjacent tread
	if move_dir.length_squared() > 0.0001:
		var fwd := Vector3(move_dir.x, 0.0, move_dir.z).normalized()
		for off_d: float in [0.24, 0.42]:
			var sx := xz.x + fwd.x * off_d
			var sz := xz.z + fwd.z * off_d
			if absf(sx) > world_bound_x or absf(sz) > world_bound_z: continue
			var ahit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(sx, top_y, sz), Vector3(sx, bot_y, sz)))
			if ahit and ahit.has("position"):
				var ay: float = float(ahit["position"].y)
				var anrm: Vector3 = ahit["normal"]
				if anrm.y >= 0.36 and ay >= world_water_y and ay - ref_y <= 0.98:
					return {"ok": true, "y": ay, "normal": anrm}
	return {"ok": false}

func _can_step_to(cur_pos: Vector3, next_xz: Vector3) -> Dictionary:
	for sz in world_solid_zones:
		var dx: float = next_xz.x - float(sz["x"])
		var dz: float = next_xz.z - float(sz["z"])
		if dx * dx + dz * dz < float(sz["r"]) * float(sz["r"]):
			return {"ok": false, "y": cur_pos.y}
	if absf(next_xz.x) > world_bound_x or absf(next_xz.z) > world_bound_z: return {"ok": false}
	var space := get_world_3d().direct_space_state
	if space == null: return {"ok": true, "y": cur_pos.y}
	var dir_xz := Vector3(next_xz.x - cur_pos.x, 0.0, next_xz.z - cur_pos.z)
	var pr := _probe_ground(next_xz, cur_pos.y, dir_xz)
	if not pr["ok"]: return {"ok": false}
	var next_y: float = float(pr["y"])
	if next_y - cur_pos.y > 1.15 and is_grounded: return {"ok": false}
	if dir_xz.length() > 0.001:
		var fwd_dir := dir_xz.normalized()
		var ray_y := maxf(cur_pos.y, next_y) + 0.62
		var w_from := Vector3(cur_pos.x, ray_y, cur_pos.z)
		var w_to := w_from + fwd_dir * (dir_xz.length() + 0.36)
		var whit := space.intersect_ray(PhysicsRayQueryParameters3D.create(w_from, w_to))
		if whit and whit.has("normal") and absf(float(whit["normal"].y)) < 0.36:
			# Distinguish a true wall from a traversable step/ramp lip just ahead of the ray
			var hpos: Vector3 = whit["position"]
			var top_probe := _probe_ground(Vector3(hpos.x + fwd_dir.x * 0.18, cur_pos.y, hpos.z + fwd_dir.z * 0.18), cur_pos.y, fwd_dir)
			var is_step_lip: bool = (top_probe["ok"] and float(top_probe["y"]) - cur_pos.y <= 1.15)
			if not is_step_lip:
				return {"ok": false, "wall_normal": whit["normal"]}
	return pr

func _do_jump() -> void:
	if mode != "EXPLORE" or not is_grounded: return
	vel_y = 9.2
	is_grounded = false
	audio.play_sfx("jump", -10.0)

func _on_switch_leader() -> void:
	if gs.party.size() <= 1:
		_show_banner("Recruit more heroes to switch characters!", 2.5); return
	var new_id := gs.cycle_leader()
	gs.save_game()
	var pos := player_node.position if player_node else current_spawn_pos
	_spawn_party_in_world(pos)
	_snap_explore_camera()
	_update_explore_hud()
	_show_banner("Switched Leader: %s!" % gs.chars_by_id[new_id]["name"], 2.2)

func _snap_to_ground(node: Node3D, weight: float, max_up := 1.6) -> void:
	if node == null or not is_instance_valid(node): return
	var space := get_world_3d().direct_space_state
	if space == null: return
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(node.position.x, node.position.y + max_up, node.position.z), Vector3(node.position.x, node.position.y - 6.0, node.position.z)))
	if hit and hit.has("position") and float(hit["position"].y) >= world_water_y - 0.15:
		node.position.y = lerpf(node.position.y, float(hit["position"].y), clampf(weight, 0.0, 1.0))

func _is_spawn_clear(space: PhysicsDirectSpaceState3D, pos: Vector3) -> bool:
	for sz in world_solid_zones:
		var dx: float = pos.x - float(sz["x"])
		var dz: float = pos.z - float(sz["z"])
		if dx * dx + dz * dz < (float(sz["r"]) + 0.45) * (float(sz["r"]) + 0.45):
			return false
	# Verify at least 2 cardinal directions have free 0.85m clearance at torso height
	var free_dirs := 0
	var waist := pos + Vector3(0.0, 0.72, 0.0)
	for d in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(waist, waist + d * 0.85))
		if h.is_empty() or absf(float(h["normal"].y)) >= 0.42:
			free_dirs += 1
	return free_dirs >= 2

func _resolve_safe_spawn(desired: Vector3) -> Vector3:
	var space := get_world_3d().direct_space_state
	if space == null:
		return desired
	var probe := _probe_ground(desired, desired.y)
	if probe["ok"]:
		var cand := Vector3(desired.x, float(probe["y"]) + 0.02, desired.z)
		if _is_spawn_clear(space, cand):
			return cand
	# Wide vertical ray from well above desired spawn to catch elevated decks/terraces
	var hi := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(desired.x, desired.y + 12.0, desired.z), Vector3(desired.x, desired.y - 12.0, desired.z)))
	if hi and hi.has("position") and float(hi["normal"].y) >= 0.42 and float(hi["position"].y) >= world_water_y:
		var cand_hi := Vector3(desired.x, float(hi["position"].y) + 0.02, desired.z)
		if _is_spawn_clear(space, cand_hi):
			return cand_hi
	# Radial search around desired spawn if obstructed, embedded, or over water
	for rad: float in [1.5, 3.0, 5.0, 8.0]:
		for ai in range(8):
			var a := float(ai) * PI * 0.25
			var cx := desired.x + cos(a) * rad
			var cz := desired.z + sin(a) * rad
			if absf(cx) > world_bound_x - 1.0 or absf(cz) > world_bound_z - 1.0:
				continue
			var rhit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(cx, desired.y + 10.0, cz), Vector3(cx, desired.y - 10.0, cz)))
			if rhit and rhit.has("position") and float(rhit["normal"].y) >= 0.42 and float(rhit["position"].y) >= world_water_y:
				var rcand := Vector3(cx, float(rhit["position"].y) + 0.02, cz)
				if _is_spawn_clear(space, rcand):
					return rcand
	return desired

func _finalize_spawn_after_physics(seq: int, desired: Vector3) -> void:
	if not is_inside_tree():
		return
	await get_tree().physics_frame
	if seq != _world_load_seq or not is_inside_tree():
		return
	var safe := _resolve_safe_spawn(desired)
	current_spawn_pos = safe
	if player_node != null and is_instance_valid(player_node):
		player_node.position = safe
		vel_y = 0.0
		vel_xz = Vector2.ZERO
		is_grounded = true
		gs.player_pos = safe
	for fn in follower_nodes:
		if is_instance_valid(fn):
			_snap_to_ground(fn, 1.0, 3.5)
	for n in world_npcs:
		if is_instance_valid(n["node"]):
			_snap_to_ground(n["node"], 1.0, 3.5)
	for sobj in world_story_objs:
		var sn = sobj.get("node")
		if is_instance_valid(sn):
			_snap_to_ground(sn, 1.0, 3.5)
	for p in world_portals:
		if is_instance_valid(p["node"]):
			_snap_to_ground(p["node"], 1.0, 3.5)
	for db in world_dbs:
		if is_instance_valid(db["node"]):
			_snap_to_ground(db["node"], 1.0, 3.5)
	for tr in world_treasures:
		if is_instance_valid(tr["node"]):
			_snap_to_ground(tr["node"], 1.0, 3.5)
	_snap_explore_camera()

func _snap_explore_camera() -> void:
	if cam == null or player_node == null or not is_instance_valid(player_node):
		return
	var focus := player_node.position + Vector3(0, 1.85, 0)
	var off := Vector3(sin(cam_yaw) * cos(cam_pitch), sin(cam_pitch), cos(cam_yaw) * cos(cam_pitch)) * cam_dist
	var desired_cam := focus + off
	var space := get_world_3d().direct_space_state
	if space != null:
		var chit := space.intersect_ray(PhysicsRayQueryParameters3D.create(focus, desired_cam))
		if chit and chit.has("position"):
			desired_cam = focus.lerp(chit["position"], 0.85)
	cam.position = desired_cam
	cam.look_at(player_node.position + Vector3(0, 1.45, 0), Vector3.UP)

func _animate_rig(rig: Node3D, t: float, moving: bool, force_anim := "") -> void:
	if rig == null or not is_instance_valid(rig): return
	var ap := CharAnimController.find_animation_player(rig)
	if ap != null:
		var want := force_anim.to_lower() if force_anim != "" else ("run" if moving else "idle")
		CharAnimController.play_clip(rig, want, 0.12)
		return
	var body := rig.find_child("BodyPivot", true, false) as Node3D
	var leg_l := rig.find_child("LegLPivot", true, false) as Node3D
	var leg_r := rig.find_child("LegRPivot", true, false) as Node3D
	var arm_l := rig.find_child("ArmLPivot", true, false) as Node3D
	var arm_r := rig.find_child("ArmRPivot", true, false) as Node3D
	if force_anim == "attack":
		if arm_r: arm_r.rotation.x = -1.35
		if arm_l: arm_l.rotation.x = 0.55
		if arm_r == null and body: body.rotation.x = 0.20
		return
	if moving:
		var sw := sin(t * 11.5) * 0.72
		if leg_l: leg_l.rotation.x = sw
		if leg_r: leg_r.rotation.x = -sw
		if arm_l: arm_l.rotation.x = -sw * 0.8
		if arm_r: arm_r.rotation.x = sw * 0.8
		if body:
			body.position.y = absf(cos(t * 11.5)) * 0.12
			body.rotation.x = lerpf(body.rotation.x, 0.08, 0.2)
	else:
		if leg_l: leg_l.rotation.x = lerpf(leg_l.rotation.x, 0.0, 0.2)
		if leg_r: leg_r.rotation.x = lerpf(leg_r.rotation.x, 0.0, 0.2)
		if arm_l: arm_l.rotation.x = lerpf(arm_l.rotation.x, sin(t * 2.2) * 0.06, 0.2)
		if arm_r: arm_r.rotation.x = lerpf(arm_r.rotation.x, -sin(t * 2.2) * 0.06, 0.2)
		if body:
			body.position.y = sin(t * 2.5) * 0.03
			body.rotation.x = lerpf(body.rotation.x, 0.0, 0.2)

# ================= LOAD 3D LOCATIONS + 5-MEMBER PARTY FOLLOWERS =================
func _load_location(loc_id: String, spawn_pos: Vector3) -> void:
	if not gs.locations_by_id.has(loc_id) or not bool(gs.locations_by_id[loc_id].get("playable_3d", false)):
		loc_id = "LOC_NEXUS"
	_reset_input_state()
	_interaction_busy = false
	gs.current_location = loc_id
	gs.discover_location(loc_id)
	var loc: Dictionary = gs.locations_by_id[loc_id]

	# Remove old world children immediately so stale colliders never block frame-0 spawn probing
	for c in world_root.get_children():
		world_root.remove_child(c)
		c.queue_free()
	player_node = null
	world_npcs.clear(); world_portals.clear(); world_dbs.clear(); world_treasures.clear(); world_landmarks.clear(); world_solid_zones.clear(); world_anim_items.clear()
	world_story_objs.clear(); world_stealth_patrols.clear(); world_escort_node = null; world_escort_cfg = {}; world_escort_wp_idx = 0
	follower_nodes.clear(); leader_trail.clear()
	nearby_npc = null; nearby_portal = null; nearby_story_obj = null

	world_lbl.text = loc["name"].to_upper()
	world_water_y = float(loc.get("water_y", -1.2))
	world_bound_x = float(loc.get("bx", 42.0))
	world_bound_z = float(loc.get("bz", 42.0))
	minimap.world_scale = 1.65 if loc_id in ["LOC_NAR_KONOHA", "LOC_OP_ENIES", "LOC_NAR_SUNA", "LOC_DB_CELL_ARENA", "LOC_OP_MARINEFORD", "LOC_NAR_VALLEY", "LOC_OP_WANO", "LOC_OP_SABAODY", "LOC_OP_DRESSROSA", "LOC_DB_PAOZU", "LOC_DB_KAME"] else 2.4

	var smat := world_env.environment.sky.sky_material as ProceduralSkyMaterial
	smat.sky_top_color = loc.get("sky_top", Color(0.18, 0.54, 0.96))
	smat.sky_horizon_color = loc.get("sky_hor", Color(0.88, 0.96, 1.0))

	active_world_scene = null
	active_nav_region = null
	var scene_path: String = str(loc.get("scene", ""))
	var map_path: String = str(loc.get("map", ""))
	if scene_path != "" and ResourceLoader.exists(scene_path):
		var packed_world := load(scene_path) as PackedScene
		if packed_world != null:
			var winst := packed_world.instantiate() as Node3D
			if winst != null:
				active_world_scene = winst
				var scene_env := winst.find_child("WorldEnvironment", true, false) as WorldEnvironment
				if scene_env != null and scene_env.environment != null:
					var dup_env := scene_env.environment.duplicate() as Environment
					dup_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
					dup_env.tonemap_exposure = minf(dup_env.tonemap_exposure, 0.85)
					dup_env.tonemap_white = maxf(dup_env.tonemap_white, 1.45)
					dup_env.glow_enabled = false
					if dup_env.ambient_light_source == Environment.AMBIENT_SOURCE_SKY:
						dup_env.ambient_light_energy = minf(dup_env.ambient_light_energy, 0.42)
					world_env.environment = dup_env
					scene_env.queue_free()
				var scene_sun := winst.find_child("KeyLight", true, false) as DirectionalLight3D
				if scene_sun != null:
					scene_sun.light_energy = minf(scene_sun.light_energy, 1.05)
					scene_sun.directional_shadow_max_distance = minf(scene_sun.directional_shadow_max_distance, 58.0)
				var fill_sun := winst.find_child("FillLight", true, false) as DirectionalLight3D
				if fill_sun != null:
					fill_sun.light_energy = minf(fill_sun.light_energy, 0.25)
				if sun != null:
					sun.visible = (scene_sun == null)
				active_nav_region = winst.find_child("NavigationRegion3D", true, false) as NavigationRegion3D
				var spawn_mk := winst.find_child("PlayerSpawn", true, false) as Marker3D
				if spawn_mk != null and (spawn_pos == Vector3(0, 1.2, 10) or spawn_pos == Vector3.ZERO):
					spawn_pos = spawn_mk.position
				# Self-healing Android export guard: if any exported .scn world is missing non-border
				# ground/mesh colliders (e.g. stripped sub-scene colliders), rebuild trimesh colliders at runtime.
				var mesh_cols := 0
				for cn in winst.find_children("*", "StaticBody3D", true, false):
					if not cn.name.begins_with("Border_") and (cn.get_parent() == null or cn.get_parent().name != "WorldBorders"):
						mesh_cols += 1
				if mesh_cols == 0:
					_add_trimesh(winst)
				world_root.add_child(winst)
	elif map_path != "":
		if sun != null: sun.visible = true
		var map_node := _load_glb(map_path, false)
		_add_trimesh(map_node)
		world_root.add_child(map_node)
		WorldBuilder.build_location_decor(world_root, loc_id, world_solid_zones)
		if loc_id == "LOC_OP_ARLONG" or loc_id == "LOC_NAR_KONOHA":
			WorldBuilder.add_box(world_root, Vector3(0, -4.8, 0), Vector3(360, 0.4, 360), Color(0.05, 0.52, 0.84))
	else:
		if sun != null: sun.visible = true
		WorldBuilder.build_location_decor(world_root, loc_id, world_solid_zones)
		_add_trimesh(world_root)
	audio.set_world_ambience(loc_id)

	for n in GameDB.get_npcs():
		if n["location"] != loc_id: continue
		var npc_node := _load_glb(_resolve_model_path(n["model"]), true)
		npc_node.position = n["pos"] + Vector3(0, 1.4, 0)
		world_root.add_child(npc_node)
		_snap_to_ground(npc_node, 1.0, 2.5)
		var is_mg: bool = (n["type"] != "QUEST")
		var done := gs.completed_minigames.has(n["type"]) if is_mg else gs.completed_quests.has(n.get("quest_id", ""))
		var mcol := Color(0.18, 0.92, 0.98) if is_mg else (Color(0.32, 0.94, 0.48) if done else Color(1.0, 0.86, 0.14))
		var marker := WorldBuilder.add_sphere(npc_node, Vector3(0, 2.55, 0), 0.24, mcol, true)
		WorldBuilder.add_label(npc_node, Vector3(0, 3.05, 0), n["name"] + (" [GAME]" if is_mg else (" [OK]" if done else " (!)")), mcol.lightened(0.25), 40)
		world_anim_items.append({"node": marker, "base_y": 2.55})
		world_npcs.append({"data": n, "node": npc_node})

	for db in GameDB.get_dragon_balls():
		if db["location"] != loc_id or gs.collected_dbs.has(db["id"]): continue
		var dbn := Node3D.new(); dbn.position = db["pos"]; world_root.add_child(dbn)
		_snap_to_ground(dbn, 1.0, 2.5)
		var orb := WorldBuilder.add_sphere(dbn, Vector3(0, 0.6, 0), 0.45, Color(1.0, 0.58, 0.04), true)
		WorldBuilder.add_cyl(dbn, Vector3(0, 2.2, 0), 0.16, 3.6, Color(1.0, 0.84, 0.18), true)
		WorldBuilder.add_label(dbn, Vector3(0, 1.6, 0), "🐉 %d-Star Dragon Ball" % db["stars"], Color(1.0, 0.88, 0.24), 38)
		world_anim_items.append({"node": orb, "base_y": 0.6})
		world_dbs.append({"data": db, "node": dbn})

	for tr in GameDB.get_treasures():
		if tr["location"] != loc_id or gs.collected_treasures.has(tr["id"]): continue
		var trn := Node3D.new(); trn.position = tr["pos"]; world_root.add_child(trn)
		_snap_to_ground(trn, 1.0, 2.5)
		var chest := WorldBuilder.add_box(trn, Vector3(0, 0.45, 0), Vector3(1.1, 0.8, 0.8), Color(0.86, 0.62, 0.14), true)
		WorldBuilder.add_label(trn, Vector3(0, 1.65, 0), "💎 " + tr["name"], Color(1.0, 0.92, 0.36), 36)
		world_anim_items.append({"node": chest, "base_y": 0.45})
		world_treasures.append({"data": tr, "node": trn})

	for lm in GameDB.get_landmarks():
		if lm["location"] != loc_id: continue
		world_landmarks.append({"data": lm, "pos": lm["pos"]})

	for p in GameDB.get_portals():
		if p["from"] != loc_id: continue
		var pnode := Node3D.new(); pnode.position = p["pos"]; world_root.add_child(pnode)
		_snap_to_ground(pnode, 1.0, 2.5)
		WorldBuilder.add_cyl(pnode, Vector3(0, 0.18, 0), 2.4, 0.36, Color(0.14, 0.18, 0.28))
		var beam := WorldBuilder.add_cyl(pnode, Vector3(0, 2.4, 0), 1.6, 4.4, p["color"], true)
		world_anim_items.append({"node": beam, "spin": 1.3})
		WorldBuilder.add_label(pnode, Vector3(0, 5.1, 0), "PORTAL: " + p["label"], Color.WHITE, 46)
		world_portals.append({"data": p, "node": pnode})

	_spawn_story_world_entities(loc_id)
	_world_load_seq += 1
	var load_seq := _world_load_seq
	var safe_spawn := _resolve_safe_spawn(spawn_pos)
	current_spawn_pos = safe_spawn
	_spawn_party_in_world(safe_spawn)
	_snap_explore_camera()
	gs.player_pos = safe_spawn
	gs.save_game()
	_update_explore_hud()
	call_deferred("_finalize_spawn_after_physics", load_seq, spawn_pos)

func _spawn_party_in_world(pos: Vector3) -> void:
	if player_node != null and is_instance_valid(player_node):
		if player_node.get_parent() != null: player_node.get_parent().remove_child(player_node)
		player_node.queue_free()
	for fn in follower_nodes:
		if is_instance_valid(fn):
			if fn.get_parent() != null: fn.get_parent().remove_child(fn)
			fn.queue_free()
	follower_nodes.clear(); leader_trail.clear()

	if gs.party.is_empty(): gs.party = ["CHAR_LUFFY"]
	var lid: String = gs.party[0]
	var ldef: Dictionary = gs.chars_by_id[lid]
	player_node = _load_glb(gs.get_character_model_path(lid), true, Color.WHITE if bool(ldef["has_custom_model"]) else ldef["color"])
	player_node.position = pos; world_root.add_child(player_node)
	_snap_to_ground(player_node, 1.0, 2.5)
	vel_y = 0.0; vel_xz = Vector2.ZERO; is_grounded = true

	var base_pos := player_node.position
	for i in range(100):
		leader_trail.append(base_pos + Vector3(0, 0, float(i) * 0.12))

	# Up to 4 followers in clean V-formation behind the leader!
	for idx in range(1, gs.party.size()):
		var fid: String = gs.party[idx]
		var fdef: Dictionary = gs.chars_by_id[fid]
		var fnode := _load_glb(gs.get_character_model_path(fid), true, Color.WHITE if bool(fdef["has_custom_model"]) else fdef["color"])
		var side := -1.0 if (idx % 2 == 1) else 1.0
		var row_d := ceilf(float(idx) * 0.5)
		fnode.position = base_pos + Vector3(side * 1.45 * row_d, 0, 2.0 * row_d)
		world_root.add_child(fnode)
		_snap_to_ground(fnode, 1.0, 2.5)
		follower_nodes.append(fnode)

# ================= GUARDED ITEM PICKUP & INTERACTION RECOVERY =================
func cancel_active_interaction() -> void:
	_interaction_busy = false
	_reset_input_state()
	if mode == "MINIGAME":
		minigame_panel.visible = false
		mg_active_type = ""
		_set_mode("EXPLORE")
	elif mode == "CUTSCENE":
		cs_on_done = Callable()
		cutscene_panel.visible = false
		_set_mode("EXPLORE")

func _collect_treasure(ti: int) -> bool:
	if _interaction_busy or ti < 0 or ti >= world_treasures.size(): return false
	_interaction_busy = true
	var tr_item: Dictionary = world_treasures[ti]
	var td: Dictionary = tr_item["data"]
	var node = tr_item.get("node")
	if not gs.collected_treasures.has(td["id"]):
		gs.collected_treasures.append(td["id"])
	gs.bonus_hp += int(td.get("bonus_hp", 10))
	gs.bonus_atk += int(td.get("bonus_atk", 2))
	for cid in gs.party:
		gs.grant_xp(cid, int(td.get("xp", 120)))
	if node != null and is_instance_valid(node):
		node.queue_free()
	world_treasures.remove_at(ti)
	audio.play_sfx("treasure", -4.0)
	if player_node != null and is_instance_valid(player_node):
		gs.player_pos = player_node.position
	gs.save_game()
	_update_explore_hud()
	_show_banner("💎 Found %s! (+%d XP, +%d HP, +%d ATK)" % [td["name"], int(td.get("xp", 120)), int(td.get("bonus_hp", 10)), int(td.get("bonus_atk", 2))], 4.5)
	_interaction_busy = false
	return true

func _discover_landmark(lm_item: Dictionary) -> bool:
	if _interaction_busy: return false
	var lmd: Dictionary = lm_item["data"]
	if gs.discovered_landmarks.has(lmd["id"]): return false
	_interaction_busy = true
	gs.discovered_landmarks.append(lmd["id"])
	for cid in gs.party:
		gs.grant_xp(cid, int(lmd.get("xp", 100)))
	audio.play_sfx("npc", -5.0)
	gs.save_game()
	_show_banner("🗺 Landmark Discovered: %s (+%d XP)" % [lmd["name"], int(lmd.get("xp", 100))], 4.0)
	_interaction_busy = false
	return true

func _collect_dragon_ball(idx: int) -> bool:
	if _interaction_busy or idx < 0 or idx >= world_dbs.size(): return false
	_interaction_busy = true
	var db_item: Dictionary = world_dbs[idx]
	var dbd: Dictionary = db_item["data"]
	var node = db_item.get("node")
	if not gs.collected_dbs.has(dbd["id"]):
		gs.collected_dbs.append(dbd["id"])
	if node != null and is_instance_valid(node):
		node.queue_free()
	world_dbs.remove_at(idx)
	audio.play_sfx("levelup")
	if player_node != null and is_instance_valid(player_node):
		gs.player_pos = player_node.position
	gs.save_game()
	_update_explore_hud()
	if gs.collected_dbs.size() >= 7 and not gs.shenron_wished:
		gs.shenron_wished = true; gs.bonus_hp += 40; gs.bonus_atk += 12
		gs.recruit_character("CHAR_WHITEBEARD"); gs.save_game()
		_interaction_busy = false
		_play_cutscene("res://art/cutscene_westcity.jpg", [
			{"speaker": "SHENRON", "color": Color(0.24, 0.96, 0.42), "text": "ALL 7 DRAGON BALLS GATHERED! YOUR WISH IS GRANTED: +40 TEAM HP, +12 TEAM ATK, AND WHITEBEARD JOINS YOUR ROSTER!"}
		], func(): _set_mode("EXPLORE"); _show_banner("🐉 SHENRON WISH GRANTED! Whitebeard recruited!", 5.5))
	else:
		_show_banner("🐉 %d-Star Dragon Ball found! (%d/7)" % [dbd["stars"], gs.collected_dbs.size()], 3.5)
		_interaction_busy = false
	return true

# ================= INPUT & MAIN LOOP =================
func _handle_gamepad_button(act: String) -> void:
	if act == "": return
	var modal_open := party_panel.visible or quest_log_panel.visible or dex_panel.visible or map_panel.visible or settings_panel.visible or minigame_panel.visible
	# Global Options / Pause toggle
	if act == "options":
		if settings_panel.visible:
			settings_panel.visible = false
		elif mode in ["EXPLORE", "COMBAT", "TITLE"]:
			_open_settings()
		return
	# Close any open overlay with Circle (B)
	if modal_open:
		if act == "circle":
			party_panel.visible = false; quest_log_panel.visible = false; dex_panel.visible = false
			map_panel.visible = false; settings_panel.visible = false
		return
	# Dialogue / Cutscene progression
	if mode == "CUTSCENE":
		if act in ["cross", "circle", "square"]:
			_advance_cutscene()
		return
	# Turn-based Combat DualSense controls
	if mode == "COMBAT":
		if combat_busy: return
		var cur := _current_actor()
		if cur.is_empty() or cur["side"] != "HERO": return
		if act == "l1" or act == "r1":
			var alive_idxs: Array[int] = []
			for i in range(enemies_combat.size()):
				if int(enemies_combat[i]["hp"]) > 0: alive_idxs.append(i)
			if alive_idxs.size() > 1:
				var pos_i := alive_idxs.find(selected_enemy_idx)
				var step := -1 if act == "l1" else 1
				selected_enemy_idx = alive_idxs[(pos_i + step + alive_idxs.size()) % alive_idxs.size()]
				_refresh_combat_ui()
		elif act == "dpad_left" or act == "dpad_right":
			var cnt := combat_moves_box.get_child_count()
			if cnt > 0:
				combat_move_idx = (combat_move_idx + (-1 if act == "dpad_left" else 1) + cnt) % cnt
		elif act == "cross":
			var rt: Dictionary = gs.char_runtime[cur["cid"]]
			var eq: Array = rt["equipped_attacks"]
			if not eq.is_empty():
				var chosen_idx := clampi(combat_move_idx, 0, eq.size() - 1)
				var mv: Dictionary = gs.attacks_by_id[eq[chosen_idx]]
				if int(cur["sp"]) < int(mv["sp"]):
					mv = gs.attacks_by_id[eq[0]]
				_execute_hero_move(cur, mv)
		elif act == "circle":
			_execute_guard(cur)
		elif act == "square":
			var tfs: Array = cur["data"].get("transforms", [])
			if cur["tf"] == null and not tfs.is_empty():
				var chosen_tf = null
				for tf in tfs:
					if int(tf["unlock_lv"]) <= int(cur["level"]): chosen_tf = tf
				if chosen_tf != null and int(cur["sp"]) >= int(chosen_tf["sp_cost"]):
					_trigger_transform(cur, chosen_tf)
					return
			var rt2: Dictionary = gs.char_runtime[cur["cid"]]
			var eq2: Array = rt2["equipped_attacks"]
			if eq2.size() > 1:
				var mv2: Dictionary = gs.attacks_by_id[eq2[1]]
				if int(cur["sp"]) >= int(mv2["sp"]):
					_execute_hero_move(cur, mv2)
		elif act == "triangle":
			var opts: Array = GameState.BATTLE_SPEED_OPTIONS
			var cur_s := gs.get_battle_speed()
			var next_s: float = float(opts[0])
			for oi in range(opts.size()):
				if absf(float(opts[oi]) - cur_s) < 0.05:
					next_s = float(opts[(oi + 1) % opts.size()])
					break
			gs.set_battle_speed(next_s)
			if combat_cam != null: combat_cam.set_speed_scale(next_s)
			CombatVFX.set_speed_scale(next_s)
			gs.save_game()
			_show_banner("⚡ Battle Speed: %s" % GameState.battle_speed_label(next_s), 2.0)
		return
	# Real-Time Action Mode DualSense controls
	if mode == "ACTION_COMBAT" and action_combat != null:
		match act:
			"square":   action_combat.trigger_basic_attack()
			"triangle": action_combat.trigger_special(1)
			"r1":       action_combat.trigger_special(2)
			"circle":   action_combat.trigger_dodge(gamepad.move_axis if gamepad != null else Vector2.ZERO)
			"l1":       action_combat.set_blocking(true)
			"cross":    action_combat.toggle_lock_on()
			"share", "dpad_up": action_combat.switch_active_hero()
		return
	# Exploration DualSense controls
	if mode == "EXPLORE":
		match act:
			"cross":    _do_jump()
			"square":   _on_action_pressed()
			"triangle": _open_party_manager()
			"l1", "r1": _on_switch_leader()
			"share":    _open_world_map()

func _input(event: InputEvent) -> void:
	# PS5 DualSense / Gamepad events (processed across all modes)
	if gamepad != null and gamepad.enabled:
		if event is InputEventJoypadMotion:
			gamepad.handle_motion_event(event as InputEventJoypadMotion)
			if mode == "ACTION_COMBAT" and action_combat != null and gamepad.r2_value > 0.55:
				action_combat.trigger_ultimate_or_transform()
			return
		elif event is InputEventJoypadButton:
			var jb := event as InputEventJoypadButton
			var act := gamepad.map_button_action(jb.button_index)
			if jb.pressed:
				gamepad.connected = true
				gamepad.active_device_id = jb.device
				gamepad.prompt_mode = "CONTROLLER"
				_handle_gamepad_button(act)
			elif mode == "ACTION_COMBAT" and action_combat != null and act == "l1":
				action_combat.set_blocking(false)
			return

	# Always process touch releases regardless of mode or open modals so joy_touch_id can never lock
	if event is InputEventScreenTouch and not event.pressed:
		if event.index == joy_touch_id:
			joy_touch_id = -1; joy_vec = Vector2.ZERO; joy_last_msec = 0
		elif event.index == cam_touch_id:
			cam_touch_id = -1
		return
	if event is InputEventScreenTouch and event.pressed and gamepad != null:
		gamepad.notify_touch_activity()

	if (mode != "EXPLORE" and mode != "ACTION_COMBAT") or party_panel.visible or quest_log_panel.visible or dex_panel.visible or map_panel.visible or settings_panel.visible or minigame_panel.visible:
		return
	var vw := get_viewport().get_visible_rect().size.x
	var now_ms := Time.get_ticks_msec()
	if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
		if mode == "EXPLORE": _do_jump()
		elif mode == "ACTION_COMBAT" and action_combat != null: action_combat.trigger_dodge(joy_vec)
	elif event is InputEventScreenTouch and event.pressed:
		if event.position.x < vw * 0.45:
			# Recover automatically if a previous touch index went stale (>450ms idle) or was lost by OS
			if joy_touch_id == -1 or joy_touch_id == event.index or (now_ms - joy_last_msec > 450 and joy_vec.length_squared() < 0.01):
				joy_touch_id = event.index; joy_origin = event.position; joy_vec = Vector2.ZERO; joy_last_msec = now_ms
		elif event.position.x >= vw * 0.45 and cam_touch_id == -1:
			cam_touch_id = event.index
	elif event is InputEventScreenDrag:
		if event.index == joy_touch_id:
			joy_vec = ((event.position - joy_origin) / 70.0).limit_length(1.0)
			joy_last_msec = now_ms
		elif event.index == cam_touch_id:
			var cs := float(gs.settings["cam_sens"])
			cam_yaw -= event.relative.x * 0.008 * cs
			cam_pitch = clampf(cam_pitch + event.relative.y * 0.005 * cs, 0.14, 0.85)
		elif joy_touch_id == -1 and event.position.x < vw * 0.45:
			# Seamless drag recovery if initial press landed on an edge/HUD transition
			joy_touch_id = event.index; joy_origin = event.position - event.relative; joy_vec = ((event.position - joy_origin) / 70.0).limit_length(1.0); joy_last_msec = now_ms

func _process(delta: float) -> void:
	clock += delta
	if gs != null and gs.story != null:
		gs.story.tick_active_playtime(delta, mode in ["EXPLORE", "CUTSCENE", "COMBAT", "ACTION_COMBAT"])
	if stealth_alert_cd > 0.0:
		stealth_alert_cd = maxf(0.0, stealth_alert_cd - delta)
	if banner_timer > 0.0:
		banner_timer -= delta
		if banner_timer <= 0.0: banner_panel.visible = false

	for ai in range(world_anim_items.size() - 1, -1, -1):
		var item: Dictionary = world_anim_items[ai]
		var raw_node = item.get("node")
		if not is_instance_valid(raw_node):
			world_anim_items.remove_at(ai)
			continue
		var n: Node3D = raw_node as Node3D
		if n == null:
			world_anim_items.remove_at(ai)
			continue
		if item.has("base_y"): n.position.y = float(item["base_y"]) + sin(clock * 3.4) * 0.16
		if item.has("spin"): n.rotate_y(float(item["spin"]) * delta)

	if mode == "ACTION_COMBAT" and action_combat != null:
		var a_inp := joy_vec
		var a_look := Vector2.ZERO
		if gamepad != null and gamepad.enabled and gamepad.connected:
			if gamepad.move_axis.length_squared() > 0.001: a_inp += gamepad.move_axis
			if gamepad.look_axis.length_squared() > 0.001: a_look = gamepad.look_axis
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): a_inp.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): a_inp.y += 1.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): a_inp.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): a_inp.x += 1.0
		action_combat.update_action_combat(delta, a_inp.limit_length(1.0), a_look)
		return

	if mode == "MINIGAME":
		if mg_active_type == "MINIGAME_RAMEN":
			mg_timer -= delta
			mg_info_lbl.text = "Time left: %.1fs | Target: 16 bowls!" % maxf(0.0, mg_timer)
			if mg_timer <= 0.0:
				minigame_panel.visible = false; mg_active_type = ""
				_show_banner("Time's up! Try again!", 2.8); _set_mode("EXPLORE")
		elif mg_active_type == "MINIGAME_KI":
			mg_needle += mg_dir * delta * 135.0
			if mg_needle >= 100.0: mg_needle = 100.0; mg_dir = -1.0
			elif mg_needle <= 0.0: mg_needle = 0.0; mg_dir = 1.0
			if mg_bar_ctrl != null: mg_bar_ctrl.value = mg_needle
		return

	if mode == "TITLE":
		var ang := clock * 0.18
		cam.position = Vector3(sin(ang) * 34.0, 16.0, cos(ang) * 34.0)
		cam.look_at(Vector3(0, 6.0, -4.0), Vector3.UP)
		return

	if mode == "EXPLORE" and player_node != null:
		var blocked_ui := party_panel.visible or quest_log_panel.visible or dex_panel.visible or map_panel.visible or settings_panel.visible or minigame_panel.visible
		var inp := joy_vec
		var pad_sprint := false
		if gamepad != null and gamepad.enabled and gamepad.connected and not blocked_ui:
			if gamepad.move_axis.length_squared() > 0.001:
				inp += gamepad.move_axis
			if gamepad.look_axis.length_squared() > 0.001:
				cam_yaw -= gamepad.look_axis.x * 2.2 * delta
				cam_pitch = clampf(cam_pitch + gamepad.look_axis.y * 1.4 * delta, 0.14, 0.85)
			pad_sprint = (gamepad.r2_value > 0.35 or gamepad.l2_value > 0.35)
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): inp.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): inp.y += 1.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): inp.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): inp.x += 1.0
		var sprinting := is_sprinting or pad_sprint or Input.is_key_pressed(KEY_SHIFT)
		var wants_move := inp.length() > 0.08 and not blocked_ui
		var target_speed := 15.8 if sprinting else 10.6

		if wants_move:
			inp = inp.limit_length(1.0)
			var fwd := Vector3(-sin(cam_yaw), 0, -cos(cam_yaw))
			var right := Vector3(cos(cam_yaw), 0, -sin(cam_yaw))
			var move_dir := (right * inp.x - fwd * inp.y).normalized()
			vel_xz = vel_xz.lerp(Vector2(move_dir.x, move_dir.z) * target_speed, clampf(delta * 11.0, 0.0, 1.0))
			player_node.rotation.y = lerp_angle(player_node.rotation.y, atan2(move_dir.x, move_dir.z), delta * 11.0)
		else:
			vel_xz = vel_xz.lerp(Vector2.ZERO, clampf(delta * 14.0, 0.0, 1.0))

		var moving := vel_xz.length() > 0.45
		if moving:
			var cur := player_node.position
			var sx := vel_xz.x * delta; var sz := vel_xz.y * delta
			var res := _can_step_to(cur, Vector3(cur.x + sx, cur.y, cur.z + sz))
			if res["ok"]:
				player_node.position.x += sx; player_node.position.z += sz
				if is_grounded: player_node.position.y = lerpf(cur.y, float(res["y"]), clampf(delta * 18.0, 0.0, 1.0))
			else:
				var slid := false
				if res.has("wall_normal"):
					var wn: Vector3 = res["wall_normal"]
					var wn2 := Vector3(wn.x, 0.0, wn.z)
					if wn2.length_squared() > 0.001:
						var slide_v := Vector3(sx, 0.0, sz).slide(wn2.normalized())
						var rs := _can_step_to(cur, Vector3(cur.x + slide_v.x, cur.y, cur.z + slide_v.z))
						if rs["ok"]:
							player_node.position.x += slide_v.x; player_node.position.z += slide_v.z
							if is_grounded: player_node.position.y = lerpf(cur.y, float(rs["y"]), clampf(delta * 18.0, 0.0, 1.0))
							slid = true
				if not slid:
					var rx := _can_step_to(cur, Vector3(cur.x + sx, cur.y, cur.z))
					if rx["ok"]:
						player_node.position.x += sx
						if is_grounded: player_node.position.y = lerpf(cur.y, float(rx["y"]), clampf(delta * 18.0, 0.0, 1.0))
					else:
						var rz := _can_step_to(cur, Vector3(cur.x, cur.y, cur.z + sz))
						if rz["ok"]:
							player_node.position.z += sz
							if is_grounded: player_node.position.y = lerpf(cur.y, float(rz["y"]), clampf(delta * 18.0, 0.0, 1.0))
			if leader_trail.is_empty() or leader_trail[0].distance_to(player_node.position) > 0.35:
				leader_trail.push_front(player_node.position)
				if leader_trail.size() > 110: leader_trail.pop_back()
			if is_grounded:
				step_timer -= delta
				if step_timer <= 0.0:
					step_timer = 0.26 if sprinting else 0.38
					audio.play_sfx("step", -18.0)

		# Gravity & Jumping
		if not is_grounded:
			vel_y -= 24.0 * delta
			player_node.position.y += vel_y * delta
			var gr := _probe_ground(player_node.position, player_node.position.y)
			if gr["ok"] and vel_y <= 0.0 and player_node.position.y <= float(gr["y"]) + 0.08:
				player_node.position.y = float(gr["y"]); vel_y = 0.0; is_grounded = true
			elif player_node.position.y < world_water_y:
				player_node.position = current_spawn_pos; vel_y = 0.0; vel_xz = Vector2.ZERO; is_grounded = true
		elif not moving:
			_snap_to_ground(player_node, delta * 12.0, 0.85)

		var p_anim := "jump" if not is_grounded else (("run" if sprinting else "walk") if moving else "idle")
		_animate_rig(player_node, clock * (1.35 if sprinting else 1.0), moving, p_anim)

		# Up to 4 Party Followers with anti-overlap & stuck recovery!
		var fpositions: Array = []
		for i in range(follower_nodes.size()):
			var fn: Node3D = follower_nodes[i]
			if not is_instance_valid(fn): continue
			var t_idx := mini((i + 1) * 7, leader_trail.size() - 1)
			var side := -1.0 if (i % 2 == 0) else 1.0
			var target: Vector3 = leader_trail[t_idx] + Vector3(side * 0.9, 0, 0)
			var dist := fn.position.distance_to(target)
			if dist > 18.0:
				fn.position = target
			var steer_target := target
			if active_nav_region != null and is_instance_valid(active_nav_region) and dist > 1.2:
				var nav_map := get_world_3d().navigation_map
				if nav_map.is_valid():
					var nav_path := NavigationServer3D.map_get_path(nav_map, fn.position, target, true)
					if nav_path.size() >= 2:
						steer_target = nav_path[1]
			var diff := Vector3(steer_target.x - fn.position.x, 0, steer_target.z - fn.position.z)
			var f_moving := diff.length() > 0.55
			if f_moving:
				fn.position += diff.normalized() * minf(diff.length(), (15.0 if sprinting else 10.6) * delta)
				fn.position.y = lerpf(fn.position.y, steer_target.y, delta * 12.0)
				fn.rotation.y = lerp_angle(fn.rotation.y, atan2(diff.x, diff.z), delta * 9.0)
			_animate_rig(fn, clock + float(i) * 0.7, f_moving, ("run" if sprinting else "walk") if f_moving else "idle")
			fpositions.append(fn.position)

		for n in world_npcs:
			_snap_to_ground(n["node"], 1.0, 1.6)
			_animate_rig(n["node"], clock + 1.1, false)

		WorldStreamer.update_chunk_visibility(world_root, player_node.position)

		# Treasure Chests
		for ti in range(world_treasures.size() - 1, -1, -1):
			var tr_item: Dictionary = world_treasures[ti]
			if is_instance_valid(tr_item["node"]) and player_node.position.distance_to(tr_item["node"].position) < 2.8:
				_collect_treasure(ti)

		# Landmark Discovery
		for lm_item in world_landmarks:
			var lmd: Dictionary = lm_item["data"]
			if not gs.discovered_landmarks.has(lmd["id"]) and player_node.position.distance_to(lm_item["pos"]) < 6.5:
				_discover_landmark(lm_item)

		# Dragon Ball Collectibles
		for i in range(world_dbs.size() - 1, -1, -1):
			var db_item: Dictionary = world_dbs[i]
			if is_instance_valid(db_item["node"]) and player_node.position.distance_to(db_item["node"].position) < 2.8:
				_collect_dragon_ball(i)

		# Story Expansion: Stealth Patrols, Escort Ally & Proximity Objectives
		_tick_story_world(delta)

		# Proximity Interactions (closest match with generous horizontal & vertical deck tolerance)
		nearby_story_obj = null; nearby_npc = null; nearby_portal = null
		var best_sobj_d := 4.8
		for sobj in world_story_objs:
			var snode = sobj.get("node")
			if is_instance_valid(snode):
				var diff_s: Vector3 = player_node.position - snode.position
				var dh_s := Vector2(diff_s.x, diff_s.z).length()
				if dh_s < best_sobj_d and absf(diff_s.y) < 3.2:
					best_sobj_d = dh_s
					nearby_story_obj = sobj
		if nearby_story_obj == null:
			var best_npc_d := 4.6
			for n in world_npcs:
				if is_instance_valid(n["node"]):
					var diff_n: Vector3 = player_node.position - n["node"].position
					var dh_n := Vector2(diff_n.x, diff_n.z).length()
					if dh_n < best_npc_d and absf(diff_n.y) < 3.2:
						best_npc_d = dh_n
						nearby_npc = n["data"]
		if nearby_story_obj == null and nearby_npc == null:
			var best_p_d := 4.6
			for p in world_portals:
				if is_instance_valid(p["node"]):
					var diff_p: Vector3 = player_node.position - p["node"].position
					var dh_p := Vector2(diff_p.x, diff_p.z).length()
					if dh_p < best_p_d and absf(diff_p.y) < 3.2:
						best_p_d = dh_p
						nearby_portal = p["data"]

		if nearby_story_obj != null:
			action_btn.text = str(nearby_story_obj.get("prompt", "INTERACT"))
			action_btn.visible = true
		elif nearby_npc != null:
			action_btn.text = ("PLAY: " if nearby_npc["type"] != "QUEST" else "TALK: ") + nearby_npc["name"]
			action_btn.visible = true
		elif nearby_portal != null:
			action_btn.text = "TRAVEL: " + nearby_portal["label"]
			action_btn.visible = true
		else:
			action_btn.visible = false

		minimap.player_pos = player_node.position; minimap.player_yaw = player_node.rotation.y
		minimap.npcs = world_npcs.map(func(x): return x["data"])
		minimap.portals = world_portals.map(func(x): return x["data"])
		minimap.treasures = world_treasures.map(func(x): return x["data"])
		minimap.landmarks = world_landmarks.map(func(x): return x["data"])
		minimap.dragon_balls = world_dbs.map(func(x): return x["data"])
		minimap.followers_pos = fpositions; minimap.completed_missions = gs.completed_quests
		minimap.queue_redraw()

		# Third-Person Camera with Collision Avoidance!
		var focus := player_node.position + Vector3(0, 1.85, 0)
		var off := Vector3(sin(cam_yaw) * cos(cam_pitch), sin(cam_pitch), cos(cam_yaw) * cos(cam_pitch)) * cam_dist
		var desired_cam := focus + off
		var space := get_world_3d().direct_space_state
		if space != null:
			var chit := space.intersect_ray(PhysicsRayQueryParameters3D.create(focus, desired_cam))
			if chit and chit.has("position"):
				desired_cam = focus.lerp(chit["position"], 0.85)
		cam.position = cam.position.lerp(desired_cam, delta * 10.0)
		cam.look_at(player_node.position + Vector3(0, 1.45, 0), Vector3.UP)

	elif mode == "COMBAT":
		if combat_cam != null and combat_cam.active:
			combat_cam.update_camera(delta)
		else:
			var shake_off := Vector3.ZERO
			if cam_shake > 0.0:
				cam_shake = maxf(0.0, cam_shake - delta * 2.8)
				shake_off = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * cam_shake * 0.65
			cam.position = cam.position.lerp(combat_cam_target_pos, delta * 6.5) + shake_off
			cam.look_at(combat_cam_target_look, Vector3.UP)
		if combat_busy:
			combat_busy_elapsed += delta
			var max_wait: float = clampf(7.5 / maxf(0.5, gs.get_battle_speed()), 3.0, 10.0)
			if combat_busy_elapsed > max_wait:
				combat_busy_elapsed = 0.0
				combat_busy = false
				for c in vfx_root.get_children():
					if is_instance_valid(c): c.queue_free()
				if combat_cam != null:
					combat_cam.frame_battlefield(party_combat, enemies_combat, _current_actor(), false)
					combat_cam.set_overview(5.5)
				turn_cursor += 1
				_next_turn()
		else:
			combat_busy_elapsed = 0.0
			for h in party_combat:
				if h["hp"] > 0 and is_instance_valid(h["node"]):
					var ov: String = combat_anim_override.get(h["node"].get_instance_id(), "guard" if bool(h.get("guarding", false)) else "")
					_animate_rig(h["node"], clock, ov == "run", ov)
			for e in enemies_combat:
				if e["hp"] > 0 and is_instance_valid(e["node"]):
					var ov: String = combat_anim_override.get(e["node"].get_instance_id(), "guard" if bool(e.get("guarding", false)) else "")
					_animate_rig(e["node"], clock + 0.9, ov == "run", ov)

func _on_action_pressed() -> void:
	if nearby_story_obj != null:
		_interact_story_obj(nearby_story_obj)
		return
	if nearby_npc != null:
		if nearby_npc["type"] != "QUEST":
			_start_minigame(nearby_npc["type"]); return
		var q := gs.get_quest_by_id(nearby_npc["quest_id"])
		if not q.is_empty():
			if not gs.is_quest_available(q):
				_show_banner("Complete prerequisite quest first!", 3.0); return
			active_quest = q
			_play_cutscene(q.get("bg", "res://art/cutscene_nexus.jpg"), q["intro_lines"], func():
				_start_combat(q)
			)
	elif nearby_portal != null:
		audio.play_sfx("portal")
		_load_location(nearby_portal["to"], Vector3(0, 1.2, 10))

# ================= TURN-BASED CINEMATIC COMBAT + TRANSFORMATIONS =================
func _start_combat(quest: Dictionary) -> void:
	if str(gs.settings.get("combat_mode", "CLASSIC")) == "ACTION" and action_combat != null:
		action_combat.start_action_combat(quest)
		return
	combat_session_id += 1
	combat_busy_elapsed = 0.0
	active_quest = quest; combat_busy = false; combat_anim_override.clear()
	for c in combat_root.get_children(): c.queue_free()
	for c in vfx_root.get_children(): c.queue_free()
	party_combat.clear(); enemies_combat.clear()

	# Dedicated bright mobile-safe battle fill light so Classic battles never go dark
	var b_fill := OmniLight3D.new()
	b_fill.name = "CombatFillLight"
	b_fill.position = Vector3(0.0, 11.0, 6.0)
	b_fill.light_color = Color(1.0, 0.96, 0.90)
	b_fill.light_energy = 1.65
	b_fill.omni_range = 42.0
	combat_root.add_child(b_fill)

	var spd := gs.get_battle_speed()
	CombatVFX.set_speed_scale(spd)
	if fx_overlay != null:
		fx_overlay.clear_all()
		fx_overlay.set_speed_scale(spd)
	combat_banner_lbl.text = WorldBuilder.build_battle_arena(combat_root, gs.current_location)
	combat_cam_target_pos = Vector3(0, 5.4, 14.4); combat_cam_target_look = Vector3(0, 1.5, 0)
	if combat_cam != null: combat_cam.enter_combat(Vector3.ZERO, spd)
	_set_mode("COMBAT")

	# Spawn up to 5 Party Heroes (with permanent evolved models + party synergy)!
	var syn_mult: float = float(gs.get_party_synergy().get("mult", 1.0))
	for i in range(gs.party.size()):
		var cid: String = gs.party[i]
		var h: Dictionary = gs.chars_by_id[cid]
		var st := gs.get_char_stats(cid)
		var hn := _load_glb(gs.get_character_model_path(cid), true, Color.WHITE if bool(h["has_custom_model"]) else h["color"])
		if cid == "CHAR_ZORO":
			CombatVFX.attach_santoryu_blades(hn, false)
		var z_off := (float(i) - float(gs.party.size() - 1) * 0.5) * 2.45
		hn.position = Vector3(-5.5, 0.0, z_off); hn.rotation.y = PI * 0.5
		combat_root.add_child(hn)
		var eff_hp := int(round(float(st["max_hp"]) * syn_mult))
		var eff_atk := int(round(float(st["atk"]) * syn_mult))
		party_combat.append({
			"side": "HERO", "cid": cid, "data": h, "node": hn, "level": st["level"],
			"hp": eff_hp, "max_hp": eff_hp, "atk": eff_atk, "def": st["def"], "spd": st["spd"],
			"sp": 50, "guarding": false, "home": hn.position, "home_pos": hn.position, "home_rot_y": PI * 0.5, "tf": null, "aura_node": null
		})

	var avg_lv := 1.0
	if not party_combat.is_empty():
		var sum_lv := 0.0
		for p_u in party_combat: sum_lv += float(p_u["level"])
		avg_lv = sum_lv / float(party_combat.size())

	for i in range(quest["enemies"].size()):
		var eid: String = quest["enemies"][i]
		if not gs.discovered_enemies.has(eid): gs.discovered_enemies.append(eid)
		var ed: Dictionary = gs.enemies_by_id[eid]
		var en := _load_glb(_resolve_model_path(ed["model"]), true)
		var z_off := (float(i) - float(quest["enemies"].size() - 1) * 0.5) * 3.4
		en.position = Vector3(5.5, 0.0, z_off); en.rotation.y = -PI * 0.5
		combat_root.add_child(en)
		var is_boss: bool = bool(ed.get("boss", false)) or ed.has("phase2")
		var hp_mult: float = (2.15 + avg_lv * 0.22) if is_boss else (1.55 + avg_lv * 0.16)
		var atk_mult: float = (1.22 + avg_lv * 0.05) if is_boss else (1.12 + avg_lv * 0.04)
		var sc_hp := int(round(float(ed["hp"]) * hp_mult))
		var sc_atk := int(round(float(ed["atk"]) * atk_mult))
		enemies_combat.append({
			"side": "ENEMY", "eid": eid, "data": ed, "node": en,
			"hp": sc_hp, "max_hp": sc_hp, "atk": sc_atk, "def": int(ed["def"]), "spd": int(ed["spd"]),
			"home": en.position, "home_pos": en.position, "home_rot_y": -PI * 0.5, "phase": 1, "archetype": ed.get("archetype", "MELEE"), "guarding": false
		})
	gs.save_game()

	selected_enemy_idx = 0
	if combat_cam != null:
		combat_cam.frame_battlefield(party_combat, enemies_combat, {}, true)
	_build_turn_order()
	_next_turn()

func _build_turn_order() -> void:
	turn_order.clear()
	for p in party_combat:
		if p["hp"] > 0: turn_order.append(p)
	for e in enemies_combat:
		if e["hp"] > 0: turn_order.append(e)
	turn_order.sort_custom(func(a, b): return int(a["spd"]) > int(b["spd"]))
	turn_cursor = 0

func _current_actor() -> Dictionary:
	if turn_cursor >= 0 and turn_cursor < turn_order.size():
		return turn_order[turn_cursor]
	return {}

func _next_turn() -> void:
	if mode != "COMBAT":
		combat_busy = false
		return
	# Prevent VFX node accumulation in long multi-phase boss battles
	if vfx_root != null and vfx_root.get_child_count() > 28:
		var kids := vfx_root.get_children()
		for ki in range(kids.size() - 14):
			if is_instance_valid(kids[ki]): kids[ki].queue_free()
	if enemies_combat.all(func(e): return int(e["hp"]) <= 0):
		_finish_combat(true)
		return
	if party_combat.all(func(p): return int(p["hp"]) <= 0):
		_finish_combat(false)
		return
	# Ensure selected_enemy_idx always points to a live enemy
	if selected_enemy_idx < 0 or selected_enemy_idx >= enemies_combat.size() or int(enemies_combat[selected_enemy_idx]["hp"]) <= 0:
		for i in range(enemies_combat.size()):
			if int(enemies_combat[i]["hp"]) > 0:
				selected_enemy_idx = i
				break
	while turn_cursor < turn_order.size() and int(turn_order[turn_cursor]["hp"]) <= 0:
		turn_cursor += 1
	if turn_cursor >= turn_order.size():
		_build_turn_order()
	var actor := _current_actor()
	if actor.is_empty():
		combat_busy = false
		return
	if combat_cam != null:
		combat_cam.frame_battlefield(party_combat, enemies_combat, actor, false)
	if actor["side"] == "HERO":
		combat_busy = false
		combat_busy_elapsed = 0.0
		combat_status_lbl.text = "Your turn — %s (Lv.%d)!" % [actor["data"]["name"], actor["level"]]
		_refresh_combat_ui()
	else:
		_execute_enemy_turn(actor)

func _refresh_combat_ui() -> void:
	var cur := _current_actor()
	for c in combat_party_box.get_children(): c.queue_free()
	for p in party_combat:
		var is_cur: bool = (not cur.is_empty() and cur["side"] == "HERO" and cur["cid"] == p["cid"])
		var card := VBoxContainer.new(); card.add_theme_constant_override("separation", 2); combat_party_box.add_child(card)
		var row := HBoxContainer.new(); card.add_child(row)
		var tf_tag := (" [" + str(p["tf"]["name"]) + "]") if p["tf"] != null else ""
		var nl := Label.new()
		nl.text = ("%s%s Lv.%d%s" % [("▶ " if is_cur else ""), p["data"]["name"], p["level"], tf_tag])
		nl.add_theme_font_size_override("font_size", 13)
		nl.modulate = Color(1.0, 0.94, 0.30) if is_cur else (Color.WHITE if p["hp"] > 0 else Color(0.5, 0.5, 0.5))
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(nl)
		var hpt := Label.new(); hpt.text = "HP %d/%d SP %d" % [max(0, p["hp"]), p["max_hp"], p["sp"]]
		hpt.add_theme_font_size_override("font_size", 11); hpt.modulate = Color(0.84, 0.96, 1.0); row.add_child(hpt)
		var ratio := float(max(0, p["hp"])) / float(p["max_hp"])
		var hp_col := Color(0.18, 0.86, 0.42) if ratio > 0.5 else (Color(0.96, 0.76, 0.14) if ratio > 0.25 else Color(0.96, 0.22, 0.22))
		card.add_child(_make_bar(float(max(0, p["hp"])), float(p["max_hp"]), hp_col, 11.0))
		card.add_child(_make_bar(float(p["sp"]), 100.0, Color(0.18, 0.78, 0.98), 6.0))

	for c in combat_enemy_box.get_children(): c.queue_free()
	for i in range(enemies_combat.size()):
		var e: Dictionary = enemies_combat[i]
		var evb := VBoxContainer.new(); evb.add_theme_constant_override("separation", 3); combat_enemy_box.add_child(evb)
		var idx := i
		var b := _make_btn("%s%s — %d/%d HP" % [("🎯 " if i == selected_enemy_idx else ""), e["data"]["name"], max(0, e["hp"]), e["max_hp"]],
			Color(0.78, 0.16, 0.22) if i == selected_enemy_idx else Color(0.30, 0.14, 0.18),
			func(): selected_enemy_idx = idx; _refresh_combat_ui(), 13)
		b.disabled = e["hp"] <= 0; evb.add_child(b)
		evb.add_child(_make_bar(float(max(0, e["hp"])), float(e["max_hp"]), Color(0.96, 0.22, 0.24), 14.0))

	for c in combat_moves_box.get_children(): c.queue_free()
	if combat_busy or cur.is_empty() or cur["side"] != "HERO": return

	var rt: Dictionary = gs.char_runtime[cur["cid"]]
	var eq_atks: Array = rt["equipped_attacks"].duplicate()
	if cur["tf"] != null and not eq_atks.has(cur["tf"]["bonus_atk"]):
		eq_atks.append(cur["tf"]["bonus_atk"])
	eq_atks = eq_atks.slice(0, GameState.MAX_EQUIPPED_ATTACKS)

	for aid in eq_atks:
		var mv: Dictionary = gs.attacks_by_id[aid]
		var m_copy := mv
		var btn := _make_btn("%s\n(%d SP)" % [mv["name"], mv["sp"]], cur["data"]["color"], func(): _execute_hero_move(cur, m_copy), 14)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL; btn.disabled = cur["sp"] < int(mv["sp"])
		combat_moves_box.add_child(btn)

	# Transformation Button (if hero has an unlocked transformation & not yet transformed)
	var tfs: Array = cur["data"].get("transforms", [])
	if cur["tf"] == null and not tfs.is_empty():
		var chosen_tf = null
		for tf in tfs:
			if int(tf["unlock_lv"]) <= int(cur["level"]): chosen_tf = tf
		if chosen_tf != null:
			var tf_ref: Dictionary = chosen_tf
			var tbtn := _make_btn("⚡ %s\n(%d SP)" % [tf_ref["name"], tf_ref["sp_cost"]], Color(0.94, 0.72, 0.08), func(): _trigger_transform(cur, tf_ref), 13)
			tbtn.disabled = cur["sp"] < int(tf_ref["sp_cost"])
			combat_moves_box.add_child(tbtn)

	combat_moves_box.add_child(_make_btn("GUARD\n(+35 SP)", Color(0.18, 0.54, 0.80), func(): _execute_guard(cur), 13))
	combat_moves_box.add_child(_make_btn("FLEE", Color(0.38, 0.40, 0.46), func(): _finish_combat(false), 13))

func _trigger_transform(cur: Dictionary, tf: Dictionary) -> void:
	if combat_busy: return
	combat_busy = true
	var spd := gs.get_battle_speed()
	cur["sp"] = max(0, cur["sp"] - int(tf["sp_cost"]))
	cur["tf"] = tf
	cur["atk"] = int(round(float(cur["atk"]) * float(tf["atk_mult"])))
	cur["spd"] = int(round(float(cur["spd"]) * float(tf["spd_mult"])))
	combat_status_lbl.text = "⚡ %s transforms into %s! ATK & SPD surged!" % [cur["data"]["name"], tf["name"]]
	_refresh_combat_ui()
	CombatSequencer.play_transformation_sequence(self, vfx_root, combat_cam, audio, cur, tf, func():
		combat_busy = false
		_refresh_combat_ui()
	, spd, fx_overlay)

func _execute_guard(cur: Dictionary) -> void:
	if combat_busy: return
	cur["guarding"] = true; cur["sp"] = min(100, cur["sp"] + 35)
	if is_instance_valid(cur.get("node")):
		CharAnimController.play_clip(cur["node"], "guard", 0.10)
	combat_status_lbl.text = "%s guards and charges +35 SP!" % cur["data"]["name"]
	turn_cursor += 1
	_next_turn()

# --- 8-STEP CINEMATIC ATTACK SEQUENCE ---
func _play_3d_spectacle(fx_type: String, sfx_name: String, attacker: Node3D, target_pos: Vector3, col: Color, spd: float, hero_name: String, move_name: String) -> void:
	var start_pos := attacker.position + Vector3(0.8, 1.3, 0.0)
	var hit_pos := target_pos + Vector3(0.0, 1.3, 0.0)
	var dist := maxf(1.0, (hit_pos - start_pos).length())
	audio.play_sfx(sfx_name)

	if fx_type == "beam":
		combat_cam_target_pos = attacker.position + Vector3(-2.6, 2.8, 6.2); combat_cam_target_look = hit_pos
		fx_overlay.trigger_fx("beam", col, move_name, 0.90 / spd, hero_name)
		var orb := WorldBuilder.add_sphere(vfx_root, start_pos, 0.25, col, true)
		var tw_c := create_tween(); tw_c.tween_property(orb, "scale", Vector3(4.2, 4.2, 4.2), 0.26 / spd); await tw_c.finished
		var beam_core := WorldBuilder.add_cyl(vfx_root, (start_pos + hit_pos) * 0.5, 0.42, dist, Color(1, 1, 1), true)
		var beam_outer := WorldBuilder.add_cyl(vfx_root, (start_pos + hit_pos) * 0.5, 0.95, dist, col, true)
		beam_core.look_at_from_position((start_pos + hit_pos) * 0.5, hit_pos, Vector3.UP); beam_core.rotate_object_local(Vector3.RIGHT, PI * 0.5)
		beam_outer.look_at_from_position((start_pos + hit_pos) * 0.5, hit_pos, Vector3.UP); beam_outer.rotate_object_local(Vector3.RIGHT, PI * 0.5)
		cam_shake = 1.4; fx_overlay.trigger_flash(col, 0.22)
		var boom := WorldBuilder.add_sphere(vfx_root, hit_pos, 0.8, col, true)
		var tw_b := create_tween(); tw_b.tween_property(boom, "scale", Vector3(4.5, 4.5, 4.5), 0.30 / spd); await tw_b.finished
		orb.queue_free(); beam_core.queue_free(); beam_outer.queue_free(); boom.queue_free()
	elif fx_type == "clones":
		combat_cam_target_pos = Vector3(1.5, 6.0, 11.0); combat_cam_target_look = hit_pos
		fx_overlay.trigger_fx("clones", col, move_name, 0.88 / spd, hero_name)
		var clones := []; var smokes := []
		for ci in range(6):
			var ang := (float(ci) / 6.0) * TAU
			var sp := target_pos + Vector3(cos(ang) * 3.8, 0.0, sin(ang) * 3.8)
			var cl := _load_glb("res://models/hero_naruto.glb", false)
			cl.position = sp; cl.look_at(target_pos, Vector3.UP); vfx_root.add_child(cl); clones.append(cl)
			smokes.append(WorldBuilder.add_sphere(vfx_root, sp + Vector3(0, 1.0, 0), 0.9, Color(0.95, 0.95, 1.0), true))
		await get_tree().create_timer(0.16 / spd).timeout
		for sm in smokes: sm.queue_free()
		var tw_r := create_tween().set_parallel(true)
		for cl in clones: tw_r.tween_property(cl, "position", target_pos + (cl.position - target_pos).normalized() * 0.9, 0.26 / spd)
		await tw_r.finished
		cam_shake = 1.2; fx_overlay.trigger_flash(Color(1.0, 0.72, 0.18), 0.20)
		await get_tree().create_timer(0.20 / spd).timeout
		for cl in clones: cl.queue_free()
	elif fx_type == "gatling":
		combat_cam_target_pos = Vector3(0.5, 3.8, 9.5); combat_cam_target_look = hit_pos
		fx_overlay.trigger_fx("gatling", col, move_name, 0.80 / spd, hero_name)
		var fists := []
		for gi in range(10):
			var fist := WorldBuilder.add_sphere(vfx_root, start_pos + Vector3(randf_range(-0.3, 0.5), randf_range(-0.4, 0.6), randf_range(-0.7, 0.7)), 0.36, col, true)
			fists.append(fist)
			var tw_f := create_tween()
			tw_f.tween_property(fist, "position", hit_pos + Vector3(randf_range(-0.5, 0.5), randf_range(-0.5, 0.6), randf_range(-0.6, 0.6)), 0.13 / spd)
			cam_shake = 0.75; await get_tree().create_timer(0.05 / spd).timeout
		fx_overlay.trigger_flash(col, 0.18)
		for f in fists: f.queue_free()
	elif fx_type == "slash":
		combat_cam_target_pos = Vector3(2.2, 4.2, 9.8); combat_cam_target_look = hit_pos
		fx_overlay.trigger_fx("slash", col, move_name, 0.76 / spd, hero_name)
		var slashes := []
		for si in range(3):
			var sl := WorldBuilder.add_box(vfx_root, hit_pos + Vector3(0, (si - 1) * 0.45, 0), Vector3(5.2, 0.16, 0.9), col, true)
			sl.rotation_degrees = Vector3(randf_range(-35, 35), randf_range(-35, 35), randf_range(-40, 40)); slashes.append(sl)
		cam_shake = 1.15; fx_overlay.trigger_flash(col, 0.18)
		await get_tree().create_timer(0.36 / spd).timeout
		for sl in slashes: sl.queue_free()
	elif fx_type == "lightning" or fx_type == "chidori":
		combat_cam_target_pos = Vector3(1.5, 4.6, 10.6); combat_cam_target_look = hit_pos
		fx_overlay.trigger_fx(fx_type, col, move_name, 0.80 / spd, hero_name)
		var bolts := []
		for bi in range(4):
			bolts.append(WorldBuilder.add_cyl(vfx_root, Vector3(hit_pos.x + randf_range(-1.4, 1.4), 6.0, hit_pos.z + randf_range(-1.4, 1.4)), 0.22, 12.0, Color(0.55, 0.94, 1.0), true))
		var esph := WorldBuilder.add_sphere(vfx_root, hit_pos, 1.8, Color(0.35, 0.82, 1.0), true)
		cam_shake = 1.25; fx_overlay.trigger_flash(Color(0.5, 0.9, 1.0), 0.22)
		await get_tree().create_timer(0.38 / spd).timeout
		for b in bolts: b.queue_free()
		esph.queue_free()
	else:
		combat_cam_target_pos = Vector3(1.2, 3.6, 9.6); combat_cam_target_look = hit_pos
		fx_overlay.trigger_fx("punch", col, move_name, 0.62 / spd, hero_name)
		var ring := WorldBuilder.add_sphere(vfx_root, hit_pos, 0.5, col, true)
		cam_shake = 0.95; fx_overlay.trigger_flash(Color.WHITE, 0.15)
		var tw_p := create_tween(); tw_p.tween_property(ring, "scale", Vector3(3.6, 3.6, 3.6), 0.26 / spd); await tw_p.finished
		ring.queue_free()

func _execute_hero_move(cur: Dictionary, mv: Dictionary) -> void:
	if combat_busy or mode != "COMBAT": return
	if selected_enemy_idx < 0 or selected_enemy_idx >= enemies_combat.size() or int(enemies_combat[selected_enemy_idx]["hp"]) <= 0:
		selected_enemy_idx = -1
		for i in range(enemies_combat.size()):
			if int(enemies_combat[i]["hp"]) > 0:
				selected_enemy_idx = i
				break
		if selected_enemy_idx == -1:
			_finish_combat(true)
			return
	combat_busy = true
	combat_busy_elapsed = 0.0
	var sess := combat_session_id
	cur["guarding"] = false
	cur["sp"] = max(0, cur["sp"] - int(mv["sp"]))
	if int(mv["sp"]) == 0: cur["sp"] = min(100, cur["sp"] + 22)
	_refresh_combat_ui()

	var spd: float = gs.get_battle_speed()
	var target_e: Dictionary = enemies_combat[selected_enemy_idx]
	var targets: Array = enemies_combat.filter(func(e): return int(e["hp"]) > 0) if mv.get("target", "SINGLE") == "AOE" else [target_e]
	if targets.is_empty():
		combat_busy = false
		_finish_combat(true)
		return
	combat_status_lbl.text = "%s unleashes %s!!" % [cur["data"]["name"], mv["name"]]

	var atk_payload: Dictionary = mv.duplicate()
	atk_payload["color"] = cur["data"]["color"]

	CombatSequencer.play_attack_sequence(
		self, vfx_root, Vector3.ZERO, combat_cam, audio, cur, targets, atk_payload,
		func():
			if mode != "COMBAT" or sess != combat_session_id: return
			for t_e in targets:
				if int(t_e["hp"]) <= 0: continue
				var res := GameState.calc_damage(float(cur["atk"]), float(mv["power"]), float(t_e["def"]), bool(t_e.get("guarding", false)), float(mv.get("crit", 0.14)))
				var dmg: int = int(res["dmg"])
				t_e["hp"] = max(0, int(t_e["hp"]) - dmg)
				fx_overlay.add_damage_text(("CRIT! -%d" % dmg) if bool(res["crit"]) else ("-%d" % dmg), Color(1.0, 0.94, 0.22) if bool(res["crit"]) else Color(1.0, 0.80, 0.28), Vector2(0.68 + randf_range(-0.04, 0.04), 0.42))
				# Check Multi-Phase Boss Transition at <= 50% HP!
				var p2 = t_e["data"].get("phase2", null)
				if p2 != null and int(t_e["phase"]) == 1 and int(t_e["hp"]) > 0 and float(t_e["hp"]) <= float(t_e["max_hp"]) * float(p2.get("hp_ratio", 0.5)):
					t_e["phase"] = 2
					t_e["atk"] = int(round(float(t_e["atk"]) * 1.25))
					audio.play_sfx("boss_roar", -3.0)
					if is_instance_valid(t_e["node"]):
						CombatVFX.attach_aura(t_e["node"], p2.get("aura", Color(1.0, 0.3, 0.2)), true)
						CombatVFX.spawn_telegraph_ring(self, vfx_root, t_e["node"].position, p2.get("aura", Color(1.0, 0.2, 0.2)))
					combat_status_lbl.text = "🔥 PHASE 2: %s — %s" % [p2["name"], p2["line"]]
					fx_overlay.trigger_fx("lightning", p2.get("aura", Color(1.0, 0.3, 0.2)), p2["name"], 1.05 / spd, t_e["data"]["name"], true)
			_refresh_combat_ui(),
		func():
			if mode != "COMBAT" or sess != combat_session_id: return
			if enemies_combat.all(func(e): return int(e["hp"]) <= 0):
				audio.play_sfx("victory")
				for h in party_combat:
					if int(h["hp"]) > 0 and is_instance_valid(h["node"]):
						CharAnimController.play_clip(h["node"], "victory", 0.10, true, spd)
				combat_status_lbl.text = "VICTORY! All enemies defeated!"
				var t_end := get_tree().create_timer(0.95 / spd)
				t_end.timeout.connect(func():
					if mode == "COMBAT" and sess == combat_session_id: _finish_combat(true)
				)
				return
			if int(enemies_combat[selected_enemy_idx]["hp"]) <= 0:
				for i in range(enemies_combat.size()):
					if int(enemies_combat[i]["hp"]) > 0:
						selected_enemy_idx = i
						break
			turn_cursor += 1
			_next_turn(),
		spd,
		fx_overlay
	)

func _execute_enemy_turn(e: Dictionary) -> void:
	if mode != "COMBAT": return
	combat_busy = true; combat_busy_elapsed = 0.0; _refresh_combat_ui()
	var sess := combat_session_id
	var spd: float = gs.get_battle_speed()
	e["guarding"] = false
	var arch: String = str(e.get("archetype", "MELEE"))

	# Archetype AI: SUPPORT heals injured ally if any ally < 65% HP
	if arch == "SUPPORT":
		for ally in enemies_combat:
			if int(ally["hp"]) > 0 and int(ally["hp"]) < int(float(ally["max_hp"]) * 0.65):
				var heal_amt := int(round(float(ally["max_hp"]) * 0.22))
				ally["hp"] = min(int(ally["max_hp"]), int(ally["hp"]) + heal_amt)
				combat_status_lbl.text = "✨ %s supports %s (+%d HP)!" % [e["data"]["name"], ally["data"]["name"], heal_amt]
				audio.play_sfx("npc", -5.0)
				_refresh_combat_ui()
				var th := get_tree().create_timer(0.75 / spd)
				th.timeout.connect(func():
					if mode == "COMBAT" and sess == combat_session_id:
						turn_cursor += 1; _next_turn()
				)
				return

	# Archetype AI: DEFENSIVE guards occasionally when below 45% HP
	if arch == "DEFENSIVE" and int(e["hp"]) < int(float(e["max_hp"]) * 0.45) and randf() < 0.45:
		e["guarding"] = true
		if is_instance_valid(e.get("node")):
			CharAnimController.play_clip(e["node"], "guard", 0.10, false, spd)
		combat_status_lbl.text = "🛡 %s fortifies its defense!" % e["data"]["name"]
		audio.play_sfx("click", -5.0)
		var tg := get_tree().create_timer(0.65 / spd)
		tg.timeout.connect(func():
			if mode == "COMBAT" and sess == combat_session_id:
				turn_cursor += 1; _next_turn()
		)
		return

	var alive_p: Array = party_combat.filter(func(p): return int(p["hp"]) > 0)
	if alive_p.is_empty():
		_finish_combat(false)
		return

	var tgt: Dictionary = alive_p[randi() % alive_p.size()]
	var is_p2: bool = (int(e.get("phase", 1)) >= 2 and e["data"].has("phase2"))
	var move_name: String = e["data"]["phase2"]["move"] if is_p2 else e["data"]["move"]
	var move_fx: String = e["data"]["phase2"]["fx"] if is_p2 else e["data"].get("fx", "punch")
	var move_pow: float = float(e["data"]["phase2"]["power"]) if is_p2 else 1.15
	var move_col: Color = e["data"]["phase2"].get("aura", Color(1.0, 0.25, 0.2)) if is_p2 else e["data"].get("color", Color(0.96, 0.24, 0.24))

	combat_status_lbl.text = ("%s unleashes PHASE 2: %s!!" if is_p2 else "%s uses %s!!") % [e["data"]["name"], move_name]
	if is_p2 and is_instance_valid(tgt["node"]):
		CombatVFX.spawn_telegraph_ring(self, vfx_root, tgt["node"].position, move_col)

	var enemy_atk := {"id": "ENEMY_MOVE", "name": move_name, "fx": move_fx, "power": move_pow, "target": "SINGLE", "color": move_col}
	CombatSequencer.play_attack_sequence(
		self, vfx_root, Vector3.ZERO, combat_cam, audio, e, [tgt], enemy_atk,
		func():
			if mode != "COMBAT" or sess != combat_session_id: return
			var res := GameState.calc_damage(float(e["atk"]), move_pow, float(tgt["def"]), bool(tgt["guarding"]), 0.12 if is_p2 else 0.08)
			tgt["hp"] = max(0, int(tgt["hp"]) - int(res["dmg"]))
			fx_overlay.add_damage_text("-%d" % int(res["dmg"]), Color(1.0, 0.34, 0.30), Vector2(0.32, 0.44))
			_refresh_combat_ui(),
		func():
			if mode != "COMBAT" or sess != combat_session_id: return
			if party_combat.all(func(p): return int(p["hp"]) <= 0):
				for h in party_combat:
					if is_instance_valid(h["node"]):
						CharAnimController.play_clip(h["node"], "defeat", 0.10, true, spd)
				combat_status_lbl.text = "DEFEATED! Your party recovers upon returning."
				var td := get_tree().create_timer(0.95 / spd)
				td.timeout.connect(func():
					if mode == "COMBAT" and sess == combat_session_id: _finish_combat(false)
				)
				return
			turn_cursor += 1
			_next_turn(),
		spd,
		fx_overlay
	)

func _finish_combat(won: bool) -> void:
	combat_session_id += 1
	combat_busy = false
	combat_busy_elapsed = 0.0
	if combat_cam != null: combat_cam.exit_combat()
	if fx_overlay != null: fx_overlay.clear_all()
	CombatVFX.set_speed_scale(1.0)
	for c in combat_root.get_children(): c.queue_free()
	for c in vfx_root.get_children(): c.queue_free()
	var msgs: Array = []
	var outro_lines: Array = []
	var outro_bg := "res://art/cutscene_nexus.jpg"

	if won and not active_story_combat_obj.is_empty():
		var sc_obj := active_story_combat_obj.duplicate(true)
		active_story_combat_obj.clear()
		active_quest = null
		var mid: String = str(sc_obj.get("mission_id", ""))
		var oid: String = str(sc_obj.get("obj_id", ""))
		if mid != "" and oid != "" and gs.story != null:
			var res := gs.story.complete_objective(mid, oid)
			gs.save_game()
			if bool(res.get("mission_ready_to_finish", false)):
				_complete_story_mission_flow()
				return
		_set_mode("EXPLORE")
		var ppos2 := player_node.position if player_node else Vector3(0, 1.2, 10)
		_load_location(gs.current_location, ppos2)
		_show_banner("Objective cleared! Continue your story mission!", 4.5)
		return
	active_story_combat_obj.clear()

	if won and active_quest != null:
		outro_lines = active_quest.get("outro_lines", [])
		outro_bg = active_quest.get("bg", "res://art/cutscene_nexus.jpg")
		var xp_reward := int(active_quest.get("xp", 150))
		for cid in gs.party:
			var lv_res := gs.grant_xp(cid, xp_reward)
			if bool(lv_res.get("leveled_up", false)):
				audio.play_sfx("levelup")
				msgs.append("%s Lv.%d!" % [gs.chars_by_id[cid]["name"], lv_res["new_lv"]])
		if not gs.completed_quests.has(active_quest["id"]):
			gs.completed_quests.append(active_quest["id"])
		for rcid in active_quest.get("recruits", []):
			if gs.recruit_character(rcid):
				msgs.append("RECRUITED: %s!" % gs.chars_by_id[rcid]["name"])
		gs.save_game()

	var summary := (" | ".join(msgs)) if not msgs.is_empty() else ("Quest Completed! (+XP)" if won else "")
	var resume_explore := func():
		_set_mode("EXPLORE")
		var ppos := player_node.position if player_node else Vector3(0, 1.2, 10)
		_load_location(gs.current_location, ppos)
		if summary != "": _show_banner(summary, 5.5)

	if won and not outro_lines.is_empty():
		active_quest = null
		_play_cutscene(outro_bg, outro_lines, resume_explore)
	else:
		active_quest = null
		resume_explore.call()

# ================= STORY EXPANSION 3D WORLD & MISSION ENGINE =================
func _spawn_story_world_entities(loc_id: String) -> void:
	if gs == null or gs.story == null:
		return
	var act := gs.story.get_active_mission()
	# 1. Spawn available Story Mission Givers in this location (when no mission is active, or for optional side missions)
	for m in gs.story.missions:
		if str(m["location"]) != loc_id:
			continue
		var mid: String = m["id"]
		if not gs.story.is_mission_available(mid):
			continue
		if not act.is_empty() and str(act["id"]) == mid:
			continue
		var gnode := _load_glb(_resolve_model_path(str(m.get("giver_model", "hero_kakashi"))), true)
		gnode.position = m["giver_pos"] + Vector3(0, 1.4, 0)
		world_root.add_child(gnode)
		_snap_to_ground(gnode, 1.2, 3.0)
		var col := Color(0.28, 0.92, 1.0) if not bool(m.get("optional", false)) else Color(1.0, 0.78, 0.22)
		var mk := WorldBuilder.add_sphere(gnode, Vector3(0, 2.75, 0), 0.28, col, true)
		WorldBuilder.add_label(gnode, Vector3(0, 3.35, 0), "[STORY] " + str(m["title"]), col.lightened(0.2), 42)
		world_anim_items.append({"node": mk, "base_y": 2.75})
		world_story_objs.append({"kind": "STORY_GIVER", "mission_id": mid, "node": gnode, "prompt": "STORY: " + str(m["title"])})

	# 2. If active mission belongs to this location, spawn its remaining 3D objectives, stealth patrols, escort & optional bonus
	if act.is_empty() or str(act["location"]) != loc_id:
		return
	var amid: String = act["id"]
	for obj in gs.story.get_remaining_objectives(amid):
		var okind: String = str(obj["kind"])
		var onode: Node3D
		if okind == "TALK":
			onode = _load_glb(_resolve_model_path(str(obj.get("model", "hero_naruto"))), true)
			onode.position = obj["pos"] + Vector3(0, 1.4, 0)
		else:
			onode = Node3D.new()
			onode.position = obj["pos"] + Vector3(0, 0.6, 0)
		world_root.add_child(onode)
		_snap_to_ground(onode, 1.2, 3.0)
		var ocol: Color = obj.get("color", Color(0.96, 0.34, 0.28) if okind in ["COMBAT", "BOSS"] else Color(0.32, 0.94, 1.0))
		var orb := WorldBuilder.add_sphere(onode, Vector3(0, 1.4 if okind != "TALK" else 2.6, 0), 0.36, ocol, true)
		WorldBuilder.add_cyl(onode, Vector3(0, 2.4, 0), 0.14, 4.2, ocol, true)
		WorldBuilder.add_label(onode, Vector3(0, 3.4, 0), "★ " + str(obj["label"]), ocol.lightened(0.25), 40)
		world_anim_items.append({"node": orb, "base_y": 1.4 if okind != "TALK" else 2.6})
		world_story_objs.append({"kind": "OBJECTIVE", "mission_id": amid, "obj": obj, "node": onode, "prompt": okind + ": " + str(obj["label"])})

	# Optional bonus objective in this mission
	if act.has("optional_obj"):
		var oo: Dictionary = act["optional_obj"]
		if not gs.story.optional_done.has(str(oo["id"])):
			var oon := Node3D.new(); oon.position = oo["pos"] + Vector3(0, 0.5, 0)
			world_root.add_child(oon); _snap_to_ground(oon, 1.2, 3.0)
			var box := WorldBuilder.add_box(oon, Vector3(0, 0.6, 0), Vector3(0.9, 0.9, 0.9), Color(1.0, 0.86, 0.22), true)
			WorldBuilder.add_label(oon, Vector3(0, 2.0, 0), "✦ " + str(oo["label"]), Color(1.0, 0.92, 0.42), 36)
			world_anim_items.append({"node": box, "base_y": 0.6})
			world_story_objs.append({"kind": "OPTIONAL", "mission_id": amid, "obj": oo, "node": oon, "prompt": "BONUS: " + str(oo["label"])})

	# Stealth patrolling guards with visible red vision cones
	for pat in act.get("stealth_patrols", []):
		var gnd := _load_glb(_resolve_model_path(str(pat.get("model", "hero_kakashi"))), true)
		gnd.position = pat["p1"] + Vector3(0, 1.2, 0)
		world_root.add_child(gnd); _snap_to_ground(gnd, 1.2, 3.0)
		WorldBuilder.add_cyl(gnd, Vector3(0, 0.12, 3.2), 2.4, 0.14, Color(0.96, 0.14, 0.18, 0.55), true)
		WorldBuilder.add_label(gnd, Vector3(0, 3.0, 0), "👁 PATROL GUARD", Color(1.0, 0.36, 0.36), 36)
		world_stealth_patrols.append({"cfg": pat, "node": gnd, "dir": 1.0, "t": 0.0})

	# Escort ally
	if act.has("escort"):
		world_escort_cfg = act["escort"]
		world_escort_wp_idx = 0
		world_escort_node = _load_glb(_resolve_model_path(str(world_escort_cfg.get("model", "hero_luffy"))), true)
		world_escort_node.position = world_escort_cfg["start"] + Vector3(0, 1.2, 0)
		world_root.add_child(world_escort_node); _snap_to_ground(world_escort_node, 1.2, 3.0)
		WorldBuilder.add_label(world_escort_node, Vector3(0, 3.1, 0), "🛡 ESCORT: " + str(world_escort_cfg["name"]), Color(0.32, 0.98, 0.68), 40)

func _tick_story_world(delta: float) -> void:
	if player_node == null or not is_instance_valid(player_node):
		return
	# Stealth patrols
	for p in world_stealth_patrols:
		var raw_gnd = p.get("node")
		if not is_instance_valid(raw_gnd) or not (raw_gnd is Node3D): continue
		var gnd: Node3D = raw_gnd
		var cfg: Dictionary = p["cfg"]
		var p1: Vector3 = cfg["p1"]; var p2: Vector3 = cfg["p2"]
		var seg_len := maxf(1.0, p1.distance_to(p2))
		p["t"] = clampf(float(p["t"]) + float(p["dir"]) * (float(cfg.get("speed", 3.2)) / seg_len) * delta, 0.0, 1.0)
		if float(p["t"]) >= 1.0: p["dir"] = -1.0
		elif float(p["t"]) <= 0.0: p["dir"] = 1.0
		var prev: Vector3 = gnd.position
		var nxt: Vector3 = p1.lerp(p2, float(p["t"]))
		gnd.position.x = nxt.x; gnd.position.z = nxt.z
		_snap_to_ground(gnd, 1.0, 2.4)
		var mv := Vector3(gnd.position.x - prev.x, 0, gnd.position.z - prev.z)
		if mv.length() > 0.005:
			gnd.rotation.y = atan2(mv.x, mv.z)
		_animate_rig(gnd, clock, true, "walk")
		# Vision cone check
		if stealth_alert_cd <= 0.0 and mode == "EXPLORE":
			var to_p: Vector3 = player_node.position - gnd.position
			to_p.y = 0.0
			var dist: float = to_p.length()
			if dist < float(cfg.get("vision", 8.0)):
				var fwd := Vector3(sin(gnd.rotation.y), 0, cos(gnd.rotation.y))
				if dist < 2.2 or fwd.dot(to_p.normalized()) > 0.55:
					stealth_alert_cd = 6.0
					_show_banner("SPOTTED BY PATROL GUARD! Defeat the ambush!", 3.2)
					_start_combat({"id": "STEALTH_AMBUSH", "title": "Stealth Ambush!", "enemies": cfg.get("enemies", ["EN_CP9_SENTRY"]), "xp": 120, "recruits": [], "bg": "res://art/cutscene_nexus.jpg"})
					return

	# Escort ally follows waypoints while player stays near (< 11.5m)
	if world_escort_node != null and is_instance_valid(world_escort_node) and not world_escort_cfg.is_empty():
		var wps: Array = world_escort_cfg.get("waypoints", [])
		if world_escort_wp_idx < wps.size():
			var wp: Vector3 = wps[world_escort_wp_idx]
			var pdist := player_node.position.distance_to(world_escort_node.position)
			var diff := Vector3(wp.x - world_escort_node.position.x, 0, wp.z - world_escort_node.position.z)
			if pdist < 11.5 and diff.length() > 1.2:
				var step := diff.normalized() * minf(diff.length(), 6.2 * delta)
				world_escort_node.position.x += step.x
				world_escort_node.position.z += step.z
				_snap_to_ground(world_escort_node, 1.0, 2.4)
				world_escort_node.rotation.y = lerp_angle(world_escort_node.rotation.y, atan2(diff.x, diff.z), delta * 8.0)
				_animate_rig(world_escort_node, clock, true, "walk")
			else:
				_animate_rig(world_escort_node, clock, false, "idle")
				if diff.length() <= 1.2:
					world_escort_wp_idx += 1

func _interact_story_obj(sobj: Dictionary) -> void:
	if gs == null or gs.story == null:
		return
	var kind: String = str(sobj.get("kind", ""))
	if kind == "STORY_GIVER":
		var mid: String = str(sobj["mission_id"])
		var m: Dictionary = gs.story.missions_by_id.get(mid, {})
		if m.is_empty(): return
		gs.story.start_mission(mid)
		gs.save_game()
		var bg: String = str(m.get("bg", "res://art/cutscene_nexus.jpg"))
		_play_cutscene(bg, m.get("intro_lines", []), func():
			_set_mode("EXPLORE")
			var ppos := player_node.position if player_node else Vector3(0, 1.2, 10)
			_load_location(gs.current_location, ppos)
			_show_banner("MISSION STARTED: " + str(m["title"]), 4.2)
		)
	elif kind == "OPTIONAL":
		var oo: Dictionary = sobj["obj"]
		if gs.story.complete_optional_objective(str(oo["id"])):
			var bx := int(oo.get("xp_bonus", 100))
			for cid in gs.party: gs.grant_xp(cid, bx)
			gs.save_game()
			audio.play_sfx("levelup")
			_show_banner("BONUS DISCOVERY: %s (+%d XP!)" % [str(oo["label"]), bx], 4.2)
			var ppos := player_node.position if player_node else Vector3(0, 1.2, 10)
			_load_location(gs.current_location, ppos)
	elif kind == "OBJECTIVE":
		var mid: String = str(sobj["mission_id"])
		var obj: Dictionary = sobj["obj"]
		var okind: String = str(obj["kind"])
		var oid: String = str(obj["id"])
		var m: Dictionary = gs.story.missions_by_id.get(mid, {})
		var bg: String = str(m.get("bg", "res://art/cutscene_nexus.jpg"))
		if okind in ["COMBAT", "BOSS"]:
			active_story_combat_obj = {"mission_id": mid, "obj_id": oid}
			_start_combat({"id": mid + "_" + oid, "title": str(obj["label"]), "enemies": obj.get("enemies", ["EN_RIFT_MERC"]), "xp": 140, "recruits": [], "bg": bg})
			return
		var res := gs.story.complete_objective(mid, oid)
		if not bool(res.get("ok", false)):
			_show_banner(str(res.get("reason", "Cannot complete objective yet!")), 3.4)
			return
		gs.save_game()
		audio.play_sfx("portal" if okind == "PUZZLE" else "levelup")
		var finish_step := func():
			if bool(res.get("mission_ready_to_finish", false)):
				_complete_story_mission_flow()
			else:
				_set_mode("EXPLORE")
				var ppos := player_node.position if player_node else Vector3(0, 1.2, 10)
				_load_location(gs.current_location, ppos)
				_show_banner("Objective complete! (%d remaining)" % int(res.get("remaining", 0)), 3.5)
		if okind == "TALK" and obj.has("dialogue"):
			_play_cutscene(bg, obj["dialogue"], finish_step)
		else:
			finish_step.call()

func _complete_story_mission_flow() -> void:
	var m := gs.story.finish_active_mission()
	if m.is_empty():
		return
	var msgs: Array = ["STORY COMPLETE: " + str(m["title"])]
	var xp_reward := int(m.get("xp", 250))
	var xp_res := gs.grant_party_xp(xp_reward, false)
	for lv_it in xp_res.get("leveled_active", []):
		audio.play_sfx("levelup")
		msgs.append("%s Lv.%d!" % [gs.chars_by_id[lv_it["cid"]]["name"], lv_it["new_lv"]])
	if not (xp_res.get("leveled_reserve", []) as Array).is_empty():
		msgs.append("Reserve +%d XP!" % int(xp_res.get("reserve_xp", 0)))
	for rcid in m.get("recruits", []):
		if gs.recruit_character(str(rcid)):
			msgs.append("EARNED RECRUIT: %s!" % gs.chars_by_id[rcid]["name"])
	gs.save_game()
	var summary := " | ".join(msgs)
	var bg: String = str(m.get("bg", "res://art/cutscene_nexus.jpg"))
	var resume := func():
		_set_mode("EXPLORE")
		var ppos := player_node.position if player_node else Vector3(0, 1.2, 10)
		_load_location(gs.current_location, ppos)
		if summary != "": _show_banner(summary, 5.5)
	var after_outro := func():
		_present_pending_evolutions(resume)
	var play_outro := func():
		var ol: Array = m.get("outro_lines", [])
		if not ol.is_empty():
			_play_cutscene(bg, ol, after_outro)
		else:
			after_outro.call()
	if m.has("choice"):
		_play_dialogue_choice(bg, m["choice"], play_outro)
	else:
		play_outro.call()

func _present_pending_evolutions(on_done: Callable) -> void:
	var evos := gs.pop_pending_evolutions()
	if evos.is_empty():
		if on_done.is_valid(): on_done.call()
		return
	var lines: Array = []
	for cid in evos:
		var h: Dictionary = gs.chars_by_id.get(cid, {})
		var evo := EvolutionDB.get_evolution_for(cid)
		if evo.is_empty(): continue
		lines.append({
			"speaker": "PERMANENT EVOLUTION — " + str(h.get("name", cid)),
			"expr": "determined",
			"portrait": str(h.get("name", cid)),
			"color": evo.get("accent", Color(1.0, 0.86, 0.24)),
			"text": "[%s] → [%s]!\n%s\nPermanent Boost: +%d HP | +%d ATK | +%d DEF | +%d SPD\nPassive: %s" % [
				str(evo["base_form"]), str(evo["evolved_form"]), str(evo["visual_desc"]),
				int(evo["bonus_hp"]), int(evo["bonus_atk"]), int(evo["bonus_def"]), int(evo["bonus_spd"]),
				str(evo["passive"])
			]
		})
	audio.play_sfx("transform", -2.0)
	_play_cutscene("res://assets/cg/cg_evolution_awakening.png", lines, on_done)

