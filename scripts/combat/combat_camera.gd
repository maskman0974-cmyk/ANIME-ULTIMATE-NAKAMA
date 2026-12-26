class_name CombatCamera
extends Node

# ==============================================================================
# ANU CINEMATIC ANIME COMBAT CAMERA CONTROLLER (v15)
# Supports: Face Close-Ups, Low-Angle Hero Shots, Over-The-Shoulder, Side-On
# Attack Framing, Wide AoE, Aerial, Beam Sweep, Impact Zoom, Enemy Reaction,
# K.O. Finishers, Terrain/Geometry Collision Avoidance, Tablet Aspect-Ratio
# Readability, Hitstop Freeze, Trauma Shake, and Battle Speed Synchronization.
# ==============================================================================
var cam: Camera3D = null
var active: bool = false
var speed_scale: float = 0.75
var current_shot: String = "overview"

# Default slightly-angled 3/4 anime battle framing (Dokkan Battle in 3D!)
var default_pos: Vector3 = Vector3(3.2, 4.35, 10.6)
var default_look: Vector3 = Vector3(-0.25, 1.35, -0.45)
var default_fov: float = 50.0
var default_roll: float = -3.0

var target_pos: Vector3 = Vector3(3.2, 4.35, 10.6)
var target_look: Vector3 = Vector3(-0.25, 1.35, -0.45)
var target_fov: float = 50.0
var target_roll: float = -3.0

var cur_look: Vector3 = Vector3(-0.25, 1.35, -0.45)
var cur_roll: float = -3.0
var lerp_speed: float = 5.5

var shake_trauma: float = 0.0
var shake_decay: float = 2.2
var shake_max_offset: float = 0.50

var hitstop_timer: float = 0.0

var orbit_active: bool = false
var orbit_center: Vector3 = Vector3.ZERO
var orbit_radius: float = 4.2
var orbit_height: float = 1.9
var orbit_angle: float = 0.0
var orbit_speed: float = 2.2

var _base_pos: Vector3 = Vector3(3.2, 4.35, 10.6)

func setup(camera: Camera3D) -> void:
	cam = camera

func set_speed_scale(spd: float) -> void:
	speed_scale = clampf(spd, 0.5, 4.0)

func enter_combat(arena_center: Vector3, spd := 0.75) -> void:
	active = true
	orbit_active = false
	hitstop_timer = 0.0
	speed_scale = clampf(spd, 0.5, 4.0)
	current_shot = "overview"
	default_pos = arena_center + Vector3(3.2, 4.35, 10.6)
	default_look = arena_center + Vector3(-0.25, 1.35, -0.45)
	default_fov = 50.0
	default_roll = -3.0
	target_pos = default_pos
	target_look = default_look
	cur_look = default_look
	target_fov = default_fov
	target_roll = default_roll
	cur_roll = default_roll
	_base_pos = default_pos
	shake_trauma = 0.0
	if cam:
		if cam.is_inside_tree():
			cam.global_position = default_pos
		else:
			cam.position = default_pos
		cam.fov = _aspect_adjusted_fov(default_fov)
		_apply_look_and_roll(default_pos, default_look, cur_roll)

func exit_combat() -> void:
	active = false
	orbit_active = false
	hitstop_timer = 0.0
	shake_trauma = 0.0
	cur_roll = 0.0
	current_shot = "idle"
	if cam:
		cam.fov = 60.0

func set_overview(speed := 4.8) -> void:
	orbit_active = false
	current_shot = "overview"
	target_pos = default_pos
	target_look = default_look
	target_fov = default_fov
	target_roll = default_roll
	lerp_speed = speed

# Tight dramatic character face close-up (anime pre-attack eye/expression beat)
func focus_face_closeup(actor_pos: Vector3, side: String) -> void:
	orbit_active = false
	current_shot = "face_closeup"
	var s: float = 1.0 if side == "HERO" else -1.0
	target_pos = actor_pos + Vector3(s * 1.65, 1.62, 1.45)
	target_look = actor_pos + Vector3(0.0, 1.56, 0.0)
	target_fov = 31.0
	target_roll = -5.5 if s > 0.0 else 5.5
	lerp_speed = 9.0

# Heroic low-angle upward shot (classic anime power-up / ultimate intro)
func focus_low_hero(actor_pos: Vector3, side: String, ultimate := false) -> void:
	orbit_active = false
	current_shot = "low_hero"
	var s: float = 1.0 if side == "HERO" else -1.0
	var dist: float = 2.75 if ultimate else 3.35
	target_pos = actor_pos + Vector3(s * dist * 0.78, 0.92, dist * 0.84)
	target_look = actor_pos + Vector3(0.0, 1.55, 0.0)
	target_fov = 36.0 if ultimate else 41.0
	target_roll = (-8.0 if s > 0.0 else 8.0) if ultimate else (-4.8 if s > 0.0 else 4.8)
	lerp_speed = 8.5

# Over-the-shoulder shot framing attacker in foreground and target downrange
func focus_over_shoulder(attacker_pos: Vector3, target_pos_world: Vector3, side: String) -> void:
	orbit_active = false
	current_shot = "over_shoulder"
	var dir := target_pos_world - attacker_pos
	dir.y = 0.0
	if dir.length() < 0.05: dir = Vector3(1.0 if side == "HERO" else -1.0, 0.0, 0.0)
	dir = dir.normalized()
	var right := Vector3(-dir.z, 0.0, dir.x)
	target_pos = attacker_pos - dir * 2.75 + right * 1.15 + Vector3(0.0, 1.95, 0.0)
	target_look = target_pos_world + Vector3(0.0, 1.35, 0.0)
	target_fov = 44.0
	target_roll = -3.2 if side == "HERO" else 3.2
	lerp_speed = 7.8

# Crisp side-on fighting-game framing (ideal for basic physical attacks & clean sword arcs)
func focus_side_on(attacker_pos: Vector3, target_pos_world: Vector3) -> void:
	orbit_active = false
	current_shot = "side_on"
	var mid := attacker_pos.lerp(target_pos_world, 0.50)
	target_pos = mid + Vector3(0.6, 2.75, 8.6)
	target_look = mid + Vector3(0.0, 1.30, 0.0)
	target_fov = 46.0
	target_roll = -1.5
	lerp_speed = 6.5

# Dramatic enemy hit/stagger reaction close-up
func focus_enemy_reaction(target_pos_world: Vector3, attacker_pos: Vector3) -> void:
	orbit_active = false
	current_shot = "enemy_reaction"
	var from_atk := target_pos_world - attacker_pos
	from_atk.y = 0.0
	if from_atk.length() < 0.05: from_atk = Vector3(1, 0, 0)
	var d := from_atk.normalized()
	target_pos = target_pos_world - d * 2.4 + Vector3(0.0, 1.65, 3.25)
	target_look = target_pos_world + Vector3(0.0, 1.35, 0.0)
	target_fov = 36.0
	target_roll = 6.8
	lerp_speed = 10.5

# Low-angle heroic Dokkan Battle Super Attack cut-in close-up
func focus_cutin(attacker_pos: Vector3, side: String, ultimate := false) -> void:
	focus_low_hero(attacker_pos, side, ultimate)

# Backwards-compatible attacker focus
func focus_attacker(attacker_pos: Vector3, side: String, closeup := false) -> void:
	if closeup:
		focus_face_closeup(attacker_pos, side)
	else:
		focus_low_hero(attacker_pos, side, false)

# Dynamic slightly-angled side-tracking shot for dashes, Z-vanishes & flurries
func focus_dash_track(from_pos: Vector3, to_pos: Vector3, side: String) -> void:
	orbit_active = false
	current_shot = "dash_track"
	var s: float = 1.0 if side == "HERO" else -1.0
	var mid: Vector3 = from_pos.lerp(to_pos, 0.62)
	target_pos = mid + Vector3(s * 3.8, 2.25, 5.8)
	target_look = mid + Vector3(0.0, 1.35, 0.0)
	target_fov = 44.0
	target_roll = -6.0 if s > 0.0 else 6.0
	lerp_speed = 8.5

# Tilted upward aerial angle for jumping slams, Spirit Bomb, Bajrang Gun & Tengai Shinsei
func focus_aerial(mid_pos: Vector3, height := 4.8) -> void:
	orbit_active = false
	current_shot = "aerial"
	target_pos = mid_pos + Vector3(4.2, 1.85, 8.2)
	target_look = mid_pos + Vector3(0.0, maxf(2.2, height * 0.72), 0.0)
	target_fov = 52.0
	target_roll = -6.5
	lerp_speed = 7.0

# Classic Dokkan 3/4 diagonal beam sweep angle
func focus_beam(attacker_pos: Vector3, hit_pos: Vector3, side := "HERO") -> void:
	orbit_active = false
	current_shot = "beam_sweep"
	var s: float = 1.0 if side == "HERO" else -1.0
	var mid: Vector3 = attacker_pos.lerp(hit_pos, 0.55)
	target_pos = mid + Vector3(s * 3.8, 2.65, 8.4)
	target_look = hit_pos + Vector3(0.0, 1.30, 0.0)
	target_fov = 46.0
	target_roll = -5.5 if s > 0.0 else 5.5
	lerp_speed = 7.2

# Snappy Dutch-tilt impact zoom
func focus_impact(hit_pos: Vector3, heavy := false) -> void:
	orbit_active = false
	current_shot = "impact"
	target_pos = hit_pos + Vector3(2.8, 2.05 if heavy else 2.35, 4.6 if heavy else 5.8)
	target_look = hit_pos + Vector3(0.0, 1.25, 0.0)
	target_fov = 36.0 if heavy else 44.0
	target_roll = 8.0 if heavy else 4.5
	lerp_speed = 10.5

# Wide angled AoE framing
func focus_wide_aoe(arena_center: Vector3) -> void:
	orbit_active = false
	current_shot = "wide_aoe"
	target_pos = arena_center + Vector3(4.6, 6.8, 13.8)
	target_look = arena_center + Vector3(-0.3, 1.2, -0.6)
	target_fov = 56.0
	target_roll = -4.0
	lerp_speed = 5.6

# K.O. FINISHER 1: Camera drops low ahead of defeated target so they get blasted INTO the lens!
func focus_ko_camera_smash(target_pos_world: Vector3) -> Vector3:
	orbit_active = false
	current_shot = "ko_camera_smash"
	target_pos = target_pos_world + Vector3(1.5, 1.38, 5.2)
	target_look = target_pos_world + Vector3(0.0, 1.22, 0.0)
	target_fov = 40.0
	target_roll = -10.0
	lerp_speed = 11.5
	return target_pos

# K.O. FINISHER 2: Camera looks diagonally up as defeated enemy is blasted into the sky!
func focus_ko_sky_launch(target_pos_world: Vector3) -> void:
	orbit_active = false
	current_shot = "ko_sky_launch"
	target_pos = target_pos_world + Vector3(3.4, 1.55, 6.8)
	target_look = target_pos_world + Vector3(-2.5, 5.8, -4.5)
	target_fov = 52.0
	target_roll = 7.5
	lerp_speed = 8.0

func start_transform_orbit(center: Vector3, radius := 3.8, height := 1.75) -> void:
	orbit_active = true
	current_shot = "transform_orbit"
	orbit_center = center
	orbit_radius = radius
	orbit_height = height
	orbit_angle = 0.45
	target_fov = 40.0
	target_roll = -5.5
	lerp_speed = 7.2

func trigger_hitstop(duration := 0.12) -> void:
	hitstop_timer = maxf(hitstop_timer, duration / maxf(0.5, speed_scale))

func add_shake(amount: float) -> void:
	shake_trauma = clampf(shake_trauma + amount, 0.0, 1.0)

func _aspect_adjusted_fov(base_fov: float) -> float:
	if cam == null: return base_fov
	var vp := cam.get_viewport()
	if vp == null: return base_fov
	var sz := vp.get_visible_rect().size
	if sz.y <= 1.0: return base_fov
	var aspect := sz.x / sz.y
	# Slightly widen vertical FOV on narrower 4:3 / 3:2 tablets so both hero and enemy stay framed cleanly
	if aspect < 1.55:
		return clampf(base_fov + (1.60 - aspect) * 18.0, 30.0, 68.0)
	return clampf(base_fov, 28.0, 64.0)

func _avoid_geometry_clip(look_pt: Vector3, desired_pos: Vector3) -> Vector3:
	var safe := desired_pos
	safe.y = maxf(safe.y, 0.72)  # Never sink into arena floor
	if cam == null or not cam.is_inside_tree():
		return safe
	var w3d := cam.get_world_3d()
	if w3d == null or w3d.direct_space_state == null:
		return safe
	var hit := w3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(look_pt, safe))
	if hit and hit.has("position"):
		var hpos: Vector3 = hit["position"]
		# Pull camera slightly forward of obstructing wall/pillar while maintaining minimum distance
		var pulled := look_pt.lerp(hpos, 0.86)
		if look_pt.distance_to(pulled) >= 1.25:
			safe = pulled
			safe.y = maxf(safe.y, 0.72)
	return safe

func _apply_look_and_roll(pos: Vector3, look: Vector3, roll_deg: float) -> void:
	if cam == null: return
	if not cam.is_inside_tree():
		cam.position = pos
		return
	if pos.distance_to(look) > 0.05:
		cam.look_at_from_position(pos, look, Vector3.UP)
		if absf(roll_deg) > 0.01:
			cam.rotate_object_local(Vector3.FORWARD, deg_to_rad(roll_deg))
	else:
		cam.position = pos

func update_camera(delta: float) -> void:
	if not active or cam == null:
		return

	var scaled_dt: float = delta * speed_scale

	# Crisp Sakuga hitstop freeze (camera holds frame with micro-vibration)
	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - delta)
		var jitter := Vector3(randf_range(-0.07, 0.07), randf_range(-0.07, 0.07), 0.0)
		_apply_look_and_roll(_avoid_geometry_clip(cur_look, _base_pos + jitter), cur_look, cur_roll)
		return

	if orbit_active:
		orbit_angle += orbit_speed * scaled_dt
		target_pos = orbit_center + Vector3(sin(orbit_angle) * orbit_radius, orbit_height, cos(orbit_angle) * orbit_radius)
		target_look = orbit_center + Vector3(0.0, 1.38, 0.0)

	var alpha: float = clampf(lerp_speed * scaled_dt, 0.0, 1.0)
	_base_pos = _base_pos.lerp(target_pos, alpha)
	cur_look = cur_look.lerp(target_look, alpha)
	cam.fov = lerpf(cam.fov, _aspect_adjusted_fov(target_fov), alpha)
	cur_roll = lerpf(cur_roll, target_roll, alpha)

	var final_pos: Vector3 = _base_pos
	var shake_roll: float = 0.0
	if shake_trauma > 0.001:
		var s: float = shake_trauma * shake_trauma * shake_max_offset
		final_pos += Vector3(randf_range(-s, s), randf_range(-s, s), randf_range(-s * 0.45, s * 0.45))
		shake_roll = randf_range(-s * 12.0, s * 12.0)
		shake_trauma = maxf(0.0, shake_trauma - shake_decay * scaled_dt)

	final_pos = _avoid_geometry_clip(cur_look, final_pos)
	_apply_look_and_roll(final_pos, cur_look, cur_roll + shake_roll)
