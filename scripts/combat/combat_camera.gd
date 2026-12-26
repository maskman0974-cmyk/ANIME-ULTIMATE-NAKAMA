class_name CombatCamera
extends Node

# ==============================================================================
# DOKKAN-STYLE SLIGHTLY ANGLED 3D CINEMATIC COMBAT CAMERA CONTROLLER (v14+)
# Dynamic 3/4 anime diagonal framing, Dutch-tilt roll, cut-in close-ups,
# dash/aerial/beam tracking, hitstop freeze, trauma shake, and K.O. camera-smash.
# ==============================================================================
var cam: Camera3D = null
var active: bool = false

# Default slightly-angled 3/4 anime battle framing (Dokkan Battle in 3D!)
var default_pos: Vector3 = Vector3(3.2, 4.35, 10.6)
var default_look: Vector3 = Vector3(-0.25, 1.35, -0.45)
var default_fov: float = 50.0
var default_roll: float = -3.2

var target_pos: Vector3 = Vector3(3.2, 4.35, 10.6)
var target_look: Vector3 = Vector3(-0.25, 1.35, -0.45)
var target_fov: float = 50.0
var target_roll: float = -3.2

var cur_look: Vector3 = Vector3(-0.25, 1.35, -0.45)
var cur_roll: float = -3.2
var lerp_speed: float = 6.0

var shake_trauma: float = 0.0
var shake_decay: float = 2.4
var shake_max_offset: float = 0.52

var hitstop_timer: float = 0.0

var orbit_active: bool = false
var orbit_center: Vector3 = Vector3.ZERO
var orbit_radius: float = 4.2
var orbit_height: float = 1.9
var orbit_angle: float = 0.0
var orbit_speed: float = 2.4

var _base_pos: Vector3 = Vector3(3.2, 4.35, 10.6)

func setup(camera: Camera3D) -> void:
	cam = camera

func enter_combat(arena_center: Vector3) -> void:
	active = true
	orbit_active = false
	hitstop_timer = 0.0
	default_pos = arena_center + Vector3(3.2, 4.35, 10.6)
	default_look = arena_center + Vector3(-0.25, 1.35, -0.45)
	default_fov = 50.0
	default_roll = -3.2
	target_pos = default_pos
	target_look = default_look
	cur_look = default_look
	target_fov = default_fov
	target_roll = default_roll
	cur_roll = default_roll
	_base_pos = default_pos
	shake_trauma = 0.0
	if cam:
		cam.global_position = default_pos
		cam.fov = default_fov
		_apply_look_and_roll(default_pos, default_look, cur_roll)

func exit_combat() -> void:
	active = false
	orbit_active = false
	hitstop_timer = 0.0
	shake_trauma = 0.0
	cur_roll = 0.0
	if cam:
		cam.fov = 60.0

func set_overview(speed := 4.8) -> void:
	orbit_active = false
	target_pos = default_pos
	target_look = default_look
	target_fov = default_fov
	target_roll = default_roll
	lerp_speed = speed

# Low-angle heroic Dokkan Battle Super Attack cut-in close-up
func focus_cutin(attacker_pos: Vector3, side: String, ultimate := false) -> void:
	orbit_active = false
	var s: float = 1.0 if side == "HERO" else -1.0
	var dist: float = 2.85 if ultimate else 3.45
	target_pos = attacker_pos + Vector3(s * dist * 0.82, 1.48 if ultimate else 1.75, dist * 0.85)
	target_look = attacker_pos + Vector3(0.0, 1.42, 0.0)
	target_fov = 35.0 if ultimate else 40.0
	target_roll = (-8.5 if s > 0.0 else 8.5) if ultimate else (-5.5 if s > 0.0 else 5.5)
	lerp_speed = 9.5

# Backwards-compatible attacker focus (now angled 3/4 with subtle Dutch tilt)
func focus_attacker(attacker_pos: Vector3, side: String, closeup := false) -> void:
	focus_cutin(attacker_pos, side, closeup)

# Dynamic slightly-angled side-tracking shot for dashes, Z-vanishes & flurries
func focus_dash_track(from_pos: Vector3, to_pos: Vector3, side: String) -> void:
	orbit_active = false
	var s: float = 1.0 if side == "HERO" else -1.0
	var mid: Vector3 = from_pos.lerp(to_pos, 0.62)
	target_pos = mid + Vector3(s * 3.8, 2.25, 5.8)
	target_look = mid + Vector3(0.0, 1.35, 0.0)
	target_fov = 44.0
	target_roll = -6.5 if s > 0.0 else 6.5
	lerp_speed = 9.0

# Tilted upward aerial angle for jumping slams, Spirit Bomb, Bajrang Gun & Tengai Shinsei
func focus_aerial(mid_pos: Vector3, height := 4.8) -> void:
	orbit_active = false
	target_pos = mid_pos + Vector3(4.2, 1.85, 8.2)
	target_look = mid_pos + Vector3(0.0, maxf(2.2, height * 0.72), 0.0)
	target_fov = 52.0
	target_roll = -7.0
	lerp_speed = 7.2

# Classic Dokkan 3/4 diagonal beam sweep angle
func focus_beam(attacker_pos: Vector3, hit_pos: Vector3, side := "HERO") -> void:
	orbit_active = false
	var s: float = 1.0 if side == "HERO" else -1.0
	var mid: Vector3 = attacker_pos.lerp(hit_pos, 0.55)
	target_pos = mid + Vector3(s * 3.8, 2.65, 8.4)
	target_look = hit_pos + Vector3(0.0, 1.30, 0.0)
	target_fov = 46.0
	target_roll = -5.8 if s > 0.0 else 5.8
	lerp_speed = 7.5

# Snappy Dutch-tilt impact zoom
func focus_impact(hit_pos: Vector3, heavy := false) -> void:
	orbit_active = false
	target_pos = hit_pos + Vector3(2.8, 2.05 if heavy else 2.35, 4.6 if heavy else 5.8)
	target_look = hit_pos + Vector3(0.0, 1.25, 0.0)
	target_fov = 36.0 if heavy else 44.0
	target_roll = 8.5 if heavy else 5.0
	lerp_speed = 11.0

# Wide angled AoE framing
func focus_wide_aoe(arena_center: Vector3) -> void:
	orbit_active = false
	target_pos = arena_center + Vector3(4.6, 6.8, 13.8)
	target_look = arena_center + Vector3(-0.3, 1.2, -0.6)
	target_fov = 58.0
	target_roll = -4.2
	lerp_speed = 5.8

# K.O. FINISHER 1: Camera drops low ahead of defeated target so they get blasted INTO the lens!
func focus_ko_camera_smash(target_pos_world: Vector3) -> Vector3:
	orbit_active = false
	target_pos = target_pos_world + Vector3(1.5, 1.38, 5.2)
	target_look = target_pos_world + Vector3(0.0, 1.22, 0.0)
	target_fov = 40.0
	target_roll = -10.5
	lerp_speed = 12.5
	return target_pos

# K.O. FINISHER 2: Camera looks diagonally up as defeated enemy is blasted into the sky!
func focus_ko_sky_launch(target_pos_world: Vector3) -> void:
	orbit_active = false
	target_pos = target_pos_world + Vector3(3.4, 1.55, 6.8)
	target_look = target_pos_world + Vector3(-2.5, 5.8, -4.5)
	target_fov = 52.0
	target_roll = 8.0
	lerp_speed = 8.5

func start_transform_orbit(center: Vector3, radius := 3.8, height := 1.75) -> void:
	orbit_active = true
	orbit_center = center
	orbit_radius = radius
	orbit_height = height
	orbit_angle = 0.45
	target_fov = 40.0
	target_roll = -6.0
	lerp_speed = 7.5

func trigger_hitstop(duration := 0.12) -> void:
	hitstop_timer = maxf(hitstop_timer, duration)

func add_shake(amount: float) -> void:
	shake_trauma = clampf(shake_trauma + amount, 0.0, 1.0)

func _apply_look_and_roll(pos: Vector3, look: Vector3, roll_deg: float) -> void:
	if cam == null: return
	if pos.distance_to(look) > 0.05:
		cam.look_at_from_position(pos, look, Vector3.UP)
	else:
		cam.position = pos
		if absf(roll_deg) > 0.01:
			cam.rotate_object_local(Vector3.FORWARD, deg_to_rad(roll_deg))

func update_camera(delta: float) -> void:
	if not active or cam == null:
		return

	# Crisp Sakuga hitstop freeze (camera holds frame with micro-vibration)
	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - delta)
		var jitter := Vector3(randf_range(-0.08, 0.08), randf_range(-0.08, 0.08), 0.0)
		_apply_look_and_roll(_base_pos + jitter, cur_look, cur_roll)
		return

	if orbit_active:
		orbit_angle += orbit_speed * delta
		target_pos = orbit_center + Vector3(sin(orbit_angle) * orbit_radius, orbit_height, cos(orbit_angle) * orbit_radius)
		target_look = orbit_center + Vector3(0.0, 1.38, 0.0)

	var alpha: float = clampf(lerp_speed * delta, 0.0, 1.0)
	_base_pos = _base_pos.lerp(target_pos, alpha)
	cur_look = cur_look.lerp(target_look, alpha)
	cam.fov = lerpf(cam.fov, target_fov, alpha)
	cur_roll = lerpf(cur_roll, target_roll, alpha)

	var final_pos: Vector3 = _base_pos
	var shake_roll: float = 0.0
	if shake_trauma > 0.001:
		var s: float = shake_trauma * shake_trauma * shake_max_offset
		final_pos += Vector3(randf_range(-s, s), randf_range(-s, s), randf_range(-s * 0.45, s * 0.45))
		shake_roll = randf_range(-s * 14.0, s * 14.0)
		shake_trauma = maxf(0.0, shake_trauma - shake_decay * delta)

	_apply_look_and_roll(final_pos, cur_look, cur_roll + shake_roll)
