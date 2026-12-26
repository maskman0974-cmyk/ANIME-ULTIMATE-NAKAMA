extends Control

var fx_type := ""
var fx_color := Color.CYAN
var fx_timer := 0.0
var fx_duration := 0.75
var fx_label := ""
var fx_speaker := ""
var flash_timer := 0.0
var flash_color := Color.WHITE
var float_texts := []

func trigger_fx(ftype: String, col: Color, lbl: String, duration := 0.75, speaker := "") -> void:
	fx_type = ftype
	fx_color = col
	fx_label = lbl
	fx_speaker = speaker
	fx_duration = duration
	fx_timer = duration
	flash_timer = 0.18
	flash_color = col.lightened(0.55)
	queue_redraw()

func trigger_flash(col := Color.WHITE, dur := 0.16) -> void:
	flash_color = col
	flash_timer = dur
	queue_redraw()

func add_damage_text(txt: String, col: Color, pos_norm: Vector2) -> void:
	float_texts.append({"txt": txt, "col": col, "pos": pos_norm, "t": 1.25})

func _process(delta: float) -> void:
	var dirty := false
	if fx_timer > 0.0:
		fx_timer = maxf(0.0, fx_timer - delta)
		dirty = true
	if flash_timer > 0.0:
		flash_timer = maxf(0.0, flash_timer - delta)
		dirty = true
	for i in range(float_texts.size() - 1, -1, -1):
		float_texts[i]["t"] -= delta * 1.05
		float_texts[i]["pos"].y -= delta * 0.075
		if float_texts[i]["t"] <= 0.0:
			float_texts.remove_at(i)
		dirty = true
	if dirty:
		queue_redraw()

func _draw() -> void:
	# 1. Impact flash frame
	if flash_timer > 0.0:
		var fa := clampf(flash_timer / 0.18, 0.0, 1.0) * 0.36
		draw_rect(Rect2(Vector2.ZERO, size), Color(flash_color.r, flash_color.g, flash_color.b, fa))

	# 2. Spectacular Anime Speedlines + Attack FX + Cut-in Banner!
	if fx_timer > 0.0:
		var a := clampf(fx_timer / maxf(0.01, fx_duration), 0.0, 1.0)
		var c := size * 0.5

		# Manga Speedlines around screen border!
		for s in range(28):
			var ang := (float(s) / 28.0) * TAU + (1.0 - a) * 0.35
			var r_in := minf(size.x, size.y) * (0.34 + 0.08 * sin(s * 3.1))
			var r_out := maxf(size.x, size.y) * 0.75
			draw_line(c + Vector2(cos(ang), sin(ang)) * r_in, c + Vector2(cos(ang), sin(ang)) * r_out, Color(1, 1, 1, 0.30 * a), 2.5)

		if fx_type == "beam":
			draw_rect(Rect2(size.x * 0.10, size.y * 0.36, size.x * 0.80, size.y * (0.20 * a + 0.05)), Color(fx_color.r, fx_color.g, fx_color.b, 0.72 * a))
			draw_rect(Rect2(size.x * 0.10, size.y * 0.42, size.x * 0.80, size.y * (0.09 * a + 0.02)), Color(1, 1, 1, 0.92 * a))
			draw_circle(Vector2(size.x * 0.76, size.y * 0.46), 95.0 * (1.3 - a), Color(fx_color.r, fx_color.g, fx_color.b, 0.55 * a))
			draw_arc(Vector2(size.x * 0.76, size.y * 0.46), 130.0 * (1.2 - a), 0, TAU, 32, Color(1, 1, 1, a), 5.0)
		elif fx_type == "slash":
			for i in range(4):
				var y0 := size.y * (0.22 + i * 0.13)
				var off := (1.0 - a) * 140.0
				draw_line(Vector2(size.x * 0.18 + off, y0), Vector2(size.x * 0.84, y0 + 130.0), Color(fx_color.r, fx_color.g, fx_color.b, a), 14.0)
				draw_line(Vector2(size.x * 0.18 + off, y0), Vector2(size.x * 0.84, y0 + 130.0), Color(1, 1, 1, a), 5.0)
		elif fx_type == "lightning" or fx_type == "chidori":
			for k in range(7):
				var sx := size.x * (0.26 + k * 0.09)
				var pts := PackedVector2Array([
					Vector2(sx, 0),
					Vector2(sx - 34, size.y * 0.24),
					Vector2(sx + 38, size.y * 0.46),
					Vector2(sx - 26, size.y * 0.68),
					Vector2(sx + 18, size.y * 0.86)
				])
				draw_polyline(pts, Color(0.38, 0.86, 1.0, a), 8.0)
				draw_polyline(pts, Color(1, 1, 1, a), 3.0)
		elif fx_type == "clones":
			for k in range(6):
				var ang := (float(k) / 6.0) * TAU + (1.0 - a) * 1.4
				var p := Vector2(size.x * 0.66, size.y * 0.48) + Vector2(cos(ang), sin(ang)) * (140.0 * a + 20.0)
				draw_circle(p, 48.0 * a + 12.0, Color(1.0, 0.68, 0.14, 0.60 * a))
				draw_arc(p, 66.0 * (1.25 - a), 0, TAU, 24, Color(1, 1, 1, a), 4.0)
		elif fx_type == "gatling":
			for k in range(10):
				var p := Vector2(size.x * (0.48 + 0.28 * sin(k * 2.3 + a * 9.0)), size.y * (0.30 + 0.34 * cos(k * 1.7 + a * 7.0)))
				draw_arc(p, 38.0 * (1.2 - a) + 12.0, 0, TAU, 20, Color(fx_color.r, fx_color.g, fx_color.b, a), 6.0)
				draw_circle(p, 16.0 * a, Color(1, 0.92, 0.45, 0.85 * a))
		else:
			for k in range(18):
				var ang := (float(k) / 18.0) * TAU
				draw_line(c + Vector2(cos(ang), sin(ang)) * 55.0, c + Vector2(cos(ang), sin(ang)) * 310.0, Color(fx_color.r, fx_color.g, fx_color.b, 0.80 * a), 6.0)
			draw_arc(Vector2(size.x * 0.68, size.y * 0.48), 115.0 * (1.2 - a), 0, TAU, 28, Color(1, 0.95, 0.5, a), 6.0)

		# Dramatic Anime Cut-In Callout Banner!
		if fx_label != "":
			var slide := clampf((1.0 - a) * 4.5, 0.0, 1.0)
			var bx := lerpf(-size.x * 0.45, size.x * 0.08, slide)
			var by := size.y * 0.18
			var bw := size.x * 0.56
			var bh := 64.0
			draw_rect(Rect2(bx, by, bw, bh), Color(0.05, 0.07, 0.14, 0.88 * a))
			draw_rect(Rect2(bx, by, bw, 5.0), Color(fx_color.r, fx_color.g, fx_color.b, a))
			draw_rect(Rect2(bx, by + bh - 5.0, bw, 5.0), Color(1.0, 0.86, 0.20, a))
			var title := ("%s: %s!!" % [fx_speaker.to_upper(), fx_label.to_upper()]) if fx_speaker != "" else (fx_label.to_upper() + "!!")
			draw_string(ThemeDB.fallback_font, Vector2(bx + 18, by + 42), title, HORIZONTAL_ALIGNMENT_LEFT, bw - 24, 24, Color(1, 0.96, 0.35, a))

	# 3. Crisp outlined floating damage numbers
	for ft in float_texts:
		var col: Color = ft["col"]
		var alpha := clampf(ft["t"], 0.0, 1.0)
		var pos := Vector2(ft["pos"].x * size.x, ft["pos"].y * size.y)
		draw_string(ThemeDB.fallback_font, pos + Vector2(3, 3), ft["txt"], HORIZONTAL_ALIGNMENT_CENTER, -1, 40, Color(0, 0, 0, alpha * 0.85))
		draw_string(ThemeDB.fallback_font, pos, ft["txt"], HORIZONTAL_ALIGNMENT_CENTER, -1, 40, Color(col.r, col.g, col.b, alpha))
