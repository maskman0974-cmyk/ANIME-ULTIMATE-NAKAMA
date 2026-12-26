class_name CombatCamera
extends Node

# ==============================================================================
# REUSABLE CINEMATIC COMBAT CAMERA CONTROLLER (v12)
# Supports dynamic zoom, smooth attacker/target tracking, wide AoE framing,
# finisher close-ups, transformation orbit, trauma-based shake, and smooth return.
# ==============================================================================
var cam: Camera3D = null
var active: bool = false

var default_pos: Vector3 = Vector3(0.0, 5.2, 11.8)
var default_look: Vector3 = Vector3(0.0, 1.35, -0.5)
var default_fov: float = 54.0

var target_pos: Vector3 = Vector3(0.0, 5.2, 11.8)
var target_look: Vector3 = Vector3(0.0, 1.35, -0.5)
var target_fov: float = 54.0
var cur_look: Vector3 = Vector3(0.0, 1.35, -0.5)
var lerp_speed: float = 5.5

var shake_trauma: float = 0.0
var shake_decay: float = 2.6
var shake_max_offset: float = 0.45

var orbit_active: bool = false
var orbit_center: Vector3 = Vector3.ZERO
var orbit_radius: float = 4.2
var orbit_height: float = 1.9
var orbit_angle: float = 0.0
var orbit_speed: float = 2.2

func setup(camera: Camera3D) -> void:
	cam = camera

func enter_combat(arena_center: Vector3) -> void:
	active = true
	orbit_active = false
	default_pos = arena_center + Vector3(0.0, 5.2, 11.8)
	default_look = arena_center + Vector3(0.0, 1.35, -0.5)
	default_fov = 54.0
	target_pos = default_pos
	target_look = default_look
	cur_look = default_look
	target_fov = default_fov
	shake_trauma = 0.0
	if cam:
		cam.global_position = default_pos
		cam.fov = default_fov
		cam.look_at(default_look, Vector3.UP)

func exit_combat() -> void:
	active = false
	orbit_active = false
	shake_trauma = 0.0
	if cam:
		cam.fov = 60.0

func set_overview(speed := 4.8) -> void:
	orbit_active = false
	target_pos = default_pos
	target_look = default_look
	target_fov = default_fov
	lerp_speed = speed

func focus_attacker(attacker_pos: Vector3, side: String, closeup := false) -> void:
	orbit_active = false
	var side_dir: float = 1.0 if side == "HERO" else -1.0
	var dist: float = 3.6 if closeup else 5.2
	target_pos = attacker_pos + Vector3(side_dir * dist * 0.72, 2.05 if closeup else 2.65, dist)
	target_look = attacker_pos + Vector3(0.0, 1.45, 0.0)
	target_fov = 40.0 if closeup else 47.0
	lerp_speed = 7.5

func focus_impact(hit_pos: Vector3, heavy := false) -> void:
	orbit_active = false
	target_pos = hit_pos + Vector3(2.4, 2.35, 5.4 if heavy else 6.6)
	target_look = hit_pos + Vector3(0.0, 1.25, 0.0)
	target_fov = 41.0 if heavy else 48.0
	lerp_speed = 9.5

func focus_wide_aoe(arena_center: Vector3) -> void:
	orbit_active = false
	target_pos = arena_center + Vector3(0.0, 7.6, 15.2)
	target_look = arena_center + Vector3(0.0, 1.1, -0.6)
	target_fov = 62.0
	lerp_speed = 5.2

func focus_beam(attacker_pos: Vector3, hit_pos: Vector3) -> void:
	orbit_active = false
	var mid: Vector3 = attacker_pos.lerp(hit_pos, 0.5)
	target_pos = mid + Vector3(0.0, 3.6, 9.6)
	target_look = mid + Vector3(0.0, 1.35, 0.0)
	target_fov = 52.0
	lerp_speed = 6.5

func start_transform_orbit(center: Vector3, radius := 4.0, height := 1.95) -> void:
	orbit_active = true
	orbit_center = center
	orbit_radius = radius
	orbit_height = height
	orbit_angle = 0.35
	target_fov = 42.0
	lerp_speed = 7.0

func add_shake(amount: float) -> void:
	shake_trauma = clampf(shake_trauma + amount, 0.0, 1.0)

func update_camera(delta: float) -> void:
	if not active or cam == null:
		return
	if orbit_active:
		orbit_angle += orbit_speed * delta
		target_pos = orbit_center + Vector3(sin(orbit_angle) * orbit_radius, orbit_height, cos(orbit_angle) * orbit_radius)
		target_look = orbit_center + Vector3(0.0, 1.35, 0.0)

	var alpha: float = clampf(lerp_speed * delta, 0.0, 1.0)
	cam.global_position = cam.global_position.lerp(target_pos, alpha)
	cur_look = cur_look.lerp(target_look, alpha)
	cam.fov = lerpf(cam.fov, target_fov, alpha)

	var final_pos: Vector3 = cam.global_position
	if shake_trauma > 0.001:
		var s: float = shake_trauma * shake_trauma * shake_max_offset
		final_pos += Vector3(randf_range(-s, s), randf_range(-s, s), randf_range(-s * 0.4, s * 0.4))
		shake_trauma = maxf(0.0, shake_trauma - shake_decay * delta)

	cam.global_position = final_pos
	if final_pos.distance_to(cur_look) > 0.05:
		cam.look_at(cur_look, Vector3.UP)
