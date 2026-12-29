class_name GamepadController
extends Node

# ==============================================================================
# ANIME ULTIMATE NAKAMA — PS5 DUALSENSE & ANDROID GAMEPAD CONTROLLER MANAGER
# Supports Bluetooth & USB-C DualSense / standard Android controllers via
# Godot 4.3's native Input joypad API while keeping touchscreen 100% functional.
# Auto-detects connect/disconnect, applies radial stick deadzone & sensitivity,
# and switches UI prompts cleanly between Controller (DualSense) and Touch.
# ==============================================================================

signal connection_changed(connected: bool, device_name: String)

var enabled: bool = true
var connected: bool = false
var active_device_id: int = -1
var device_name: String = ""
var prompt_mode: String = "TOUCH"  # "TOUCH" or "CONTROLLER"

var deadzone: float = 0.18
var camera_sensitivity: float = 1.0

var move_axis: Vector2 = Vector2.ZERO
var look_axis: Vector2 = Vector2.ZERO
var l2_value: float = 0.0
var r2_value: float = 0.0

func _ready() -> void:
	if not Input.joy_connection_changed.is_connected(_on_joy_connection_changed):
		Input.joy_connection_changed.connect(_on_joy_connection_changed)
	refresh_devices()

func configure(is_enabled: bool, dz: float, cam_sens: float) -> void:
	enabled = is_enabled
	deadzone = clampf(dz, 0.05, 0.45)
	camera_sensitivity = clampf(cam_sens, 0.4, 2.5)
	if not enabled:
		move_axis = Vector2.ZERO
		look_axis = Vector2.ZERO
		prompt_mode = "TOUCH"

func refresh_devices() -> void:
	var pads: Array = Input.get_connected_joypads()
	if not pads.is_empty():
		active_device_id = int(pads[0])
		device_name = Input.get_joy_name(active_device_id)
		connected = true
		prompt_mode = "CONTROLLER" if enabled else "TOUCH"
	else:
		active_device_id = -1
		device_name = ""
		connected = false
		prompt_mode = "TOUCH"
		move_axis = Vector2.ZERO
		look_axis = Vector2.ZERO

func _on_joy_connection_changed(device: int, is_connected: bool) -> void:
	if is_connected:
		active_device_id = device
		device_name = Input.get_joy_name(device)
		connected = true
		if enabled:
			prompt_mode = "CONTROLLER"
	else:
		refresh_devices()
	connection_changed.emit(connected, device_name)

static func apply_radial_deadzone(raw: Vector2, dz: float) -> Vector2:
	var mag: float = raw.length()
	if mag <= dz:
		return Vector2.ZERO
	var scaled: float = clampf((mag - dz) / maxf(0.001, 1.0 - dz), 0.0, 1.0)
	return (raw / mag) * scaled

func poll_axes() -> void:
	if not enabled or not connected or active_device_id < 0:
		move_axis = Vector2.ZERO
		look_axis = Vector2.ZERO
		l2_value = 0.0
		r2_value = 0.0
		return
	var raw_move := Vector2(
		Input.get_joy_axis(active_device_id, JOY_AXIS_LEFT_X),
		Input.get_joy_axis(active_device_id, JOY_AXIS_LEFT_Y)
	)
	var raw_look := Vector2(
		Input.get_joy_axis(active_device_id, JOY_AXIS_RIGHT_X),
		Input.get_joy_axis(active_device_id, JOY_AXIS_RIGHT_Y)
	)
	move_axis = apply_radial_deadzone(raw_move, deadzone)
	look_axis = apply_radial_deadzone(raw_look, deadzone) * camera_sensitivity
	l2_value = clampf(Input.get_joy_axis(active_device_id, JOY_AXIS_TRIGGER_LEFT), 0.0, 1.0)
	r2_value = clampf(Input.get_joy_axis(active_device_id, JOY_AXIS_TRIGGER_RIGHT), 0.0, 1.0)

func handle_motion_event(ev: InputEventJoypadMotion) -> void:
	if not enabled: return
	if not connected:
		active_device_id = ev.device
		device_name = Input.get_joy_name(ev.device)
		if device_name == "":
			device_name = "DualSense Wireless Controller"
		connected = true
	if absf(ev.axis_value) > deadzone:
		prompt_mode = "CONTROLLER"
	match ev.axis:
		JOY_AXIS_LEFT_X:
			var r := Vector2(ev.axis_value, Input.get_joy_axis(ev.device, JOY_AXIS_LEFT_Y))
			move_axis = apply_radial_deadzone(r, deadzone)
		JOY_AXIS_LEFT_Y:
			var r := Vector2(Input.get_joy_axis(ev.device, JOY_AXIS_LEFT_X), ev.axis_value)
			move_axis = apply_radial_deadzone(r, deadzone)
		JOY_AXIS_RIGHT_X:
			var r := Vector2(ev.axis_value, Input.get_joy_axis(ev.device, JOY_AXIS_RIGHT_Y))
			look_axis = apply_radial_deadzone(r, deadzone) * camera_sensitivity
		JOY_AXIS_RIGHT_Y:
			var r := Vector2(Input.get_joy_axis(ev.device, JOY_AXIS_RIGHT_X), ev.axis_value)
			look_axis = apply_radial_deadzone(r, deadzone) * camera_sensitivity
		JOY_AXIS_TRIGGER_LEFT:
			l2_value = clampf(ev.axis_value, 0.0, 1.0)
		JOY_AXIS_TRIGGER_RIGHT:
			r2_value = clampf(ev.axis_value, 0.0, 1.0)

func notify_touch_activity() -> void:
	if prompt_mode != "TOUCH":
		prompt_mode = "TOUCH"

func map_button_action(btn_index: int) -> String:
	# Standard DualSense / Godot SDL mapping on Android (Bluetooth & USB-C)
	match btn_index:
		JOY_BUTTON_A:              return "cross"     # Jump / Confirm
		JOY_BUTTON_B:              return "circle"    # Back / Cancel / Guard
		JOY_BUTTON_X:              return "square"    # Interact / Transform
		JOY_BUTTON_Y:              return "triangle"  # Context Action / Speed
		JOY_BUTTON_LEFT_SHOULDER:  return "l1"        # Prev Party / Prev Target
		JOY_BUTTON_RIGHT_SHOULDER: return "r1"        # Next Party / Next Target
		JOY_BUTTON_START:          return "options"   # Pause / Settings
		JOY_BUTTON_BACK:           return "share"     # World Map / Journal
		JOY_BUTTON_DPAD_LEFT:      return "dpad_left"
		JOY_BUTTON_DPAD_RIGHT:     return "dpad_right"
		JOY_BUTTON_DPAD_UP:        return "dpad_up"
		JOY_BUTTON_DPAD_DOWN:      return "dpad_down"
		_:                         return ""

func get_prompt(action: String, touch_fallback: String) -> String:
	if prompt_mode != "CONTROLLER":
		return touch_fallback
	match action:
		"jump":     return "[✕] JUMP"
		"interact": return "[□] " + touch_fallback
		"switch":   return "[L1/R1] SWITCH"
		"sprint":   return "[R2] SPRINT"
		"back":     return "[○] BACK"
		"confirm":  return "[✕] CONFIRM"
		"context":  return "[△] MENU"
		"pause":    return "[OPTIONS] MENU"
		_:          return touch_fallback
