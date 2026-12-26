extends Control

var player_pos: Vector3 = Vector3.ZERO
var player_yaw: float = 0.0
var followers_pos: Array = []
var npcs: Array = []
var portals: Array = []
var dragon_balls: Array = []
var treasures: Array = []
var landmarks: Array = []
var active_mission_id: String = ""
var completed_missions: Array = []
var world_scale: float = 2.2

func _draw() -> void:
	var c := size * 0.5
	var rad := minf(size.x, size.y) * 0.46
	draw_circle(c, rad + 3.0, Color(0.95, 0.78, 0.22, 0.92))
	draw_circle(c, rad, Color(0.05, 0.09, 0.16, 0.90))
	draw_arc(c, rad * 0.5, 0, TAU, 28, Color(0.25, 0.65, 0.95, 0.25), 1.0)
	draw_line(c - Vector2(rad, 0), c + Vector2(rad, 0), Color(0.25, 0.65, 0.95, 0.18), 1.0)
	draw_line(c - Vector2(0, rad), c + Vector2(0, rad), Color(0.25, 0.65, 0.95, 0.18), 1.0)

	var pulse := 0.65 + 0.35 * sin(Time.get_ticks_msec() * 0.008)

	# Portals (magenta/cyan)
	for pt in portals:
		var rel := Vector2(pt["pos"].x - player_pos.x, pt["pos"].z - player_pos.z) * world_scale
		if rel.length() > rad - 6.0: rel = rel.normalized() * (rad - 6.0)
		draw_circle(c + rel, 5.0, pt["color"])

	# Landmarks (soft sky-blue diamonds)
	for lm in landmarks:
		var rel := Vector2(lm["pos"].x - player_pos.x, lm["pos"].z - player_pos.z) * world_scale
		if rel.length() > rad - 6.0: rel = rel.normalized() * (rad - 6.0)
		var p := c + rel
		draw_rect(Rect2(p - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), Color(0.45, 0.85, 1.0, 0.85))

	# Treasures (gold squares)
	for tr in treasures:
		var rel := Vector2(tr["pos"].x - player_pos.x, tr["pos"].z - player_pos.z) * world_scale
		if rel.length() > rad - 6.0: rel = rel.normalized() * (rad - 6.0)
		var p := c + rel
		draw_rect(Rect2(p - Vector2(3.5, 3.5), Vector2(7.0, 7.0)), Color(1.0, 0.86, 0.18, 0.95))

	# Dragon Balls (pulsing orange radar blips)
	for db in dragon_balls:
		var rel := Vector2(db["pos"].x - player_pos.x, db["pos"].z - player_pos.z) * world_scale
		if rel.length() > rad - 6.0: rel = rel.normalized() * (rad - 6.0)
		draw_circle(c + rel, 4.5 + 2.0 * pulse, Color(1.0, 0.56, 0.05, 0.95))
		draw_circle(c + rel, 2.2, Color(1.0, 0.95, 0.45))

	# NPCs (Quest = Gold pulsing, Mini-Game = Cyan, Done = Green)
	for n in npcs:
		var rel := Vector2(n["pos"].x - player_pos.x, n["pos"].z - player_pos.z) * world_scale
		if rel.length() > rad - 6.0: rel = rel.normalized() * (rad - 6.0)
		var ntype: String = n.get("type", "QUEST")
		if ntype != "QUEST":
			draw_circle(c + rel, 5.2, Color(0.18, 0.92, 0.98))
		else:
			var qid: String = n.get("quest_id", n.get("mission", ""))
			if qid == active_mission_id:
				draw_circle(c + rel, 6.2 + 2.0 * pulse, Color(1.0, 0.86, 0.14))
			elif completed_missions.has(qid):
				draw_circle(c + rel, 4.2, Color(0.25, 0.85, 0.42))
			else:
				draw_circle(c + rel, 5.0, Color(1.0, 0.62, 0.18))

	# Party Followers (bright green dots)
	for fp in followers_pos:
		var rel := Vector2(fp.x - player_pos.x, fp.z - player_pos.z) * world_scale
		if rel.length() <= rad - 5.0:
			draw_circle(c + rel, 3.6, Color(0.28, 0.98, 0.46))

	# Player Arrow at Center
	draw_circle(c, 5.0, Color(1.0, 1.0, 1.0))
	var fwd := Vector2(sin(player_yaw), cos(player_yaw)) * 10.0
	draw_line(c, c + fwd, Color(1.0, 0.28, 0.28), 2.5)
