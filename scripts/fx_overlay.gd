extends Control

# ==============================================================================
# DOKKAN BATTLE 2D ANIME FIGHT OVERLAY (v14+)
# Angled diagonal Super Attack cut-in banners, Sakuga impact frames,
# manga speedlines, combo counter, pop-in damage numbers, and K.O. FINISH screens
# (including lens-crack spiderweb when an enemy is blasted into the camera!).
# ==============================================================================
var fx_type := ""
var fx_color := Color.CYAN
var fx_timer := 0.0
var fx_duration := 0.75
var fx_label := ""
var fx_speaker := ""
var fx_ultimate := false

var flash_timer := 0.0
var flash_duration := 0.16
var flash_color := Color.WHITE

var ko_timer := 0.0
var ko_duration := 1.45
var ko_style := ""
var ko_color := Color(1.0, 0.85, 0.18)
var ko_title := "K.O. FINISH!!"
var ko_sub := ""

var combo_count := 0
var combo_timer := 0.0

var float_texts := []

func trigger_fx(ftype: String, col: Color, lbl: String, duration := 0.75, speaker := "", is_ultimate := false) -> void:
	fx_type = ftype
	fx_color = col
	fx_label = lbl
	fx_speaker = speaker
	fx_ultimate = is_ultimate
	fx_duration = maxf(0.15, duration)
	fx_timer = fx_duration
	flash_duration = 0.16
	flash_timer = 0.16
	flash_color = col.lightened(0.55)
	queue_redraw()

func trigger_dokkan_cutin(speaker: String, move_name: String, col: Color, is_ultimate := false, duration := 0.95) -> void:
	trigger_fx("dokkan_cutin", col, move_name, duration, speaker, is_ultimate)

func trigger_flash(col := Color.WHITE, dur := 0.16) -> void:
	flash_color = col
	flash_duration = maxf(0.04, dur)
	flash_timer = flash_duration
	queue_redraw()

func trigger_ko_finish(style: String, killer_name: String, victim_name: String, col: Color, dur := 1.45) -> void:
	ko_style = style
	ko_color = col
	ko_duration = maxf(0.6, dur)
	ko_timer = ko_duration
	ko_title = "K.O. FINISH!!"
	if style == "camera_smash":
		ko_sub = "%s BLASTS %s INTO THE CAMERA!" % [killer_name.to_upper(), victim_name.to_upper()]
	elif style == "sky_launch":
		ko_sub = "%s SENDS %s FLYING INTO THE SKY!" % [killer_name.to_upper(), victim_name.to_upper()]
	else:
		ko_sub = "%s OBLITERATES %s!" % [killer_name.to_upper(), victim_name.to_upper()]
	trigger_flash(Color.WHITE, 0.24)
	queue_redraw()

func trigger_combo_hit(hits: int) -> void:
	combo_count = hits
	combo_timer = 1.15
	queue_redraw()

func add_damage_text(txt: String, col: Color, pos_norm: Vector2) -> void:
	var is_big := txt.contains("CRIT") or txt.contains("K.O")
	float_texts.append({"txt": txt, "col": col, "pos": pos_norm, "t": 1.35, "max_t": 1.35, "big": is_big})

func _process(delta: float) -> void:
	var dirty := false
	if fx_timer > 0.0:
		fx_timer = maxf(0.0, fx_timer - delta)
		dirty = true
	if flash_timer > 0.0:
		flash_timer = maxf(0.0, flash_timer - delta)
		dirty = true
	if ko_timer > 0.0:
		ko_timer = maxf(0.0, ko_timer - delta)
		dirty = true
	if combo_timer > 0.0:
		combo_timer = maxf(0.0, combo_timer - delta)
		dirty = true
	for i in range(float_texts.size() - 1, -1, -1):
		float_texts[i]["t"] -= delta * 1.05
		float_texts[i]["pos"].y -= delta * 0.072
		if float_texts[i]["t"] <= 0.0:
			float_texts.remove_at(i)
		dirty = true
	if dirty:
		queue_redraw()

func _draw() -> void:
	var c := size * 0.5

	# 1. Sakuga Impact Flash Frame
	if flash_timer > 0.0:
		var fa := clampf(flash_timer / maxf(0.04, flash_duration), 0.0, 1.0) * 0.52
		draw_rect(Rect2(Vector2.ZERO, size), Color(flash_color.r, flash_color.g, flash_color.b, fa))

	# 2. Dokkan-style Manga Speedlines + Attack Cut-In Banner
	if fx_timer > 0.0:
		var a := clampf(fx_timer / maxf(0.01, fx_duration), 0.0, 1.0)
		var prog := 1.0 - a

		# Dynamic angled manga speedlines
		var line_cnt := 40 if fx_ultimate else 28
		for s in range(line_cnt):
			var ang := (float(s) / float(line_cnt)) * TAU + prog * 0.55
			var r_in := minf(size.x, size.y) * (0.28 + 0.10 * sin(s * 2.7))
			var r_out := maxf(size.x, size.y) * 0.80
			var lcol := Color(fx_color.r, fx_color.g, fx_color.b, 0.34 * a) if (s % 3 == 0) else Color(1, 1, 1, 0.28 * a)
			draw_line(c + Vector2(cos(ang), sin(ang)) * r_in, c + Vector2(cos(ang), sin(ang)) * r_out, lcol, 3.2 if fx_ultimate else 2.2)

		# Subtle anime slash accents (keeps 3D choreography clearly visible!)
		if fx_type == "slash":
			for i in range(3):
				var y0 := size.y * (0.20 + i * 0.16)
				var off := prog * 180.0
				draw_line(Vector2(size.x * 0.12 + off, y0), Vector2(size.x * 0.88, y0 + 110.0), Color(fx_color.r, fx_color.g, fx_color.b, 0.72 * a), 10.0)
				draw_line(Vector2(size.x * 0.12 + off, y0), Vector2(size.x * 0.88, y0 + 110.0), Color(1, 1, 1, 0.85 * a), 3.5)
		elif fx_type == "lightning" or fx_type == "chidori":
			for k in range(5):
				var sx := size.x * (0.20 + k * 0.14)
				var pts := PackedVector2Array([
					Vector2(sx, 0),
					Vector2(sx - 28, size.y * 0.25),
					Vector2(sx + 34, size.y * 0.48),
					Vector2(sx - 22, size.y * 0.72),
					Vector2(sx + 16, size.y * 0.90)
				])
				draw_polyline(pts, Color(fx_color.r, fx_color.g, fx_color.b, 0.65 * a), 6.0)
				draw_polyline(pts, Color(1, 1, 1, 0.80 * a), 2.5)

		# Dokkan Battle Angled Parallelogram Cut-In Banner!
		if fx_label != "":
			var slide := clampf(prog * 5.2, 0.0, 1.0)
			var ease_s := 1.0 - pow(1.0 - slide, 3.0)
			var bx := lerpf(-size.x * 0.65, size.x * 0.04, ease_s)
			var by := size.y * 0.13
			var bw := size.x * 0.64
			var bh := 76.0 if fx_ultimate else 64.0
			var skew := 28.0
			var poly := PackedVector2Array([
				Vector2(bx + skew, by),
				Vector2(bx + bw + skew, by),
				Vector2(bx + bw, by + bh),
				Vector2(bx, by + bh)
			])
			draw_colored_polygon(poly, Color(0.04, 0.06, 0.13, 0.90 * a))
			# Top & bottom glowing Dokkan energy bars
			draw_line(Vector2(bx + skew, by), Vector2(bx + bw + skew, by), Color(fx_color.r, fx_color.g, fx_color.b, a), 5.0)
			draw_line(Vector2(bx, by + bh), Vector2(bx + bw, by + bh), Color(1.0, 0.88, 0.22, a), 5.0)
			# Left accent stripe
			var accent := PackedVector2Array([
				Vector2(bx + skew, by),
				Vector2(bx + skew + 14.0, by),
				Vector2(bx + 14.0, by + bh),
				Vector2(bx, by + bh)
			])
			draw_colored_polygon(accent, Color(fx_color.r, fx_color.g, fx_color.b, a))

			var badge := "ULTIMATE SUPER ATTACK" if fx_ultimate else "SUPER ATTACK"
			draw_string(ThemeDB.fallback_font, Vector2(bx + skew + 22, by + 22), badge, HORIZONTAL_ALIGNMENT_LEFT, bw - 32, 13, Color(1.0, 0.86, 0.26, a))
			var title := ("%s — %s!!" % [fx_speaker.to_upper(), fx_label.to_upper()]) if fx_speaker != "" else (fx_label.to_upper() + "!!")
			draw_string(ThemeDB.fallback_font, Vector2(bx + skew + 24, by + (56 if fx_ultimate else 48)), title, HORIZONTAL_ALIGNMENT_LEFT, bw - 34, 24 if fx_ultimate else 21, Color(1, 1, 1, a))

	# 3. Dokkan K.O. FINISHING BLOW SCREEN!
	if ko_timer > 0.0:
		var ka := clampf(ko_timer / maxf(0.01, ko_duration), 0.0, 1.0)
		var kp := 1.0 - ka

		# Dramatic cinematic letterbox bars
		var bar_h := size.y * 0.09 * clampf(kp * 6.0, 0.0, 1.0)
		draw_rect(Rect2(0, 0, size.x, bar_h), Color(0, 0, 0, 0.88 * ka))
		draw_rect(Rect2(0, size.y - bar_h, size.x, bar_h), Color(0, 0, 0, 0.88 * ka))

		if ko_style == "camera_smash":
			# Shattered camera lens spiderweb crack from impact center!
			var hit_c := Vector2(size.x * 0.52, size.y * 0.46)
			for i in range(14):
				var ang := float(i) * (TAU / 14.0) + 0.18 * sin(i * 4.3)
				var r1 := 34.0 + float(i % 3) * 18.0
				var r2 := minf(size.x, size.y) * (0.34 + 0.14 * cos(i * 2.1))
				var p1 := hit_c + Vector2(cos(ang), sin(ang)) * r1
				var p2 := hit_c + Vector2(cos(ang + 0.06), sin(ang + 0.06)) * (r2 * 0.55)
				var p3 := hit_c + Vector2(cos(ang - 0.05), sin(ang - 0.05)) * r2
				draw_polyline(PackedVector2Array([hit_c, p1, p2, p3]), Color(1, 1, 1, 0.82 * ka), 2.8)
				draw_polyline(PackedVector2Array([hit_c, p1, p2, p3]), Color(ko_color.r, ko_color.g, ko_color.b, 0.45 * ka), 5.5)
			for ring_r in [55.0, 115.0, 190.0]:
				draw_arc(hit_c, ring_r * clampf(kp * 4.5, 0.25, 1.15), 0.0, TAU, 24, Color(1, 1, 1, 0.65 * ka), 2.5)
		elif ko_style == "sky_launch":
			# Blinding anime star-glint in upper sky!
			var star_c := Vector2(size.x * 0.78, size.y * 0.22)
			var star_s := 95.0 * sin(clampf(kp * 3.2, 0.0, 1.0) * PI) + 28.0
			for i in range(8):
				var ang := float(i) * (TAU / 8.0)
				var rad := star_s if (i % 2 == 0) else (star_s * 0.45)
				draw_line(star_c - Vector2(cos(ang), sin(ang)) * rad, star_c + Vector2(cos(ang), sin(ang)) * rad, Color(1, 0.98, 0.75, 0.95 * ka), 5.0 if i % 2 == 0 else 2.5)
			draw_circle(star_c, 22.0 * ka, Color(1, 1, 1, 0.95 * ka))
		else:
			# Crater blast radial burst
			draw_arc(c, 160.0 * (0.4 + kp * 1.4), 0.0, TAU, 36, Color(ko_color.r, ko_color.g, ko_color.b, 0.85 * ka), 8.0)
			draw_arc(c, 240.0 * (0.2 + kp * 1.5), 0.0, TAU, 36, Color(1, 1, 1, 0.70 * ka), 4.0)

		# Bold Dokkan K.O. FINISH! diagonal splash banner
		var pop := clampf(kp * 7.0, 0.0, 1.0)
		var ky := size.y * 0.72
		var kh := 84.0
		var kpoly := PackedVector2Array([
			Vector2(0, ky + 16.0),
			Vector2(size.x, ky - 16.0),
			Vector2(size.x, ky + kh - 16.0),
			Vector2(0, ky + kh + 16.0)
		])
		draw_colored_polygon(kpoly, Color(0.05, 0.03, 0.08, 0.88 * ka * pop))
		draw_line(Vector2(0, ky + 16.0), Vector2(size.x, ky - 16.0), Color(1.0, 0.86, 0.16, ka), 5.0)
		draw_line(Vector2(0, ky + kh + 16.0), Vector2(size.x, ky + kh - 16.0), Color(ko_color.r, ko_color.g, ko_color.b, ka), 5.0)
		draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.5 - 150.0, ky + 42.0), ko_title, HORIZONTAL_ALIGNMENT_CENTER, 300.0, 38, Color(1.0, 0.92, 0.22, ka))
		if ko_sub != "":
			draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.5 - 260.0, ky + 68.0), ko_sub, HORIZONTAL_ALIGNMENT_CENTER, 520.0, 15, Color(1, 1, 1, 0.92 * ka))

	# 4. Multi-Hit Combo Counter (Dokkan / Fighting-game style)
	if combo_timer > 0.0 and combo_count >= 2:
		var ca := clampf(combo_timer / 0.4, 0.0, 1.0)
		var cpos := Vector2(size.x * 0.76, size.y * 0.28)
		draw_string(ThemeDB.fallback_font, cpos + Vector2(3, 3), "%d HITS!" % combo_count, HORIZONTAL_ALIGNMENT_LEFT, 220, 34, Color(0, 0, 0, 0.85 * ca))
		draw_string(ThemeDB.fallback_font, cpos, "%d HITS!" % combo_count, HORIZONTAL_ALIGNMENT_LEFT, 220, 34, Color(1.0, 0.88, 0.20, ca))

	# 5. Pop-in Outlined Floating Damage Numbers
	for ft in float_texts:
		var col: Color = ft["col"]
		var alpha := clampf(ft["t"], 0.0, 1.0)
		var pos := Vector2(ft["pos"].x * size.x, ft["pos"].y * size.y)
		var fsize := 46 if bool(ft.get("big", false)) else 38
		draw_string(ThemeDB.fallback_font, pos + Vector2(3, 3), ft["txt"], HORIZONTAL_ALIGNMENT_CENTER, -1, fsize, Color(0, 0, 0, alpha * 0.88))
		draw_string(ThemeDB.fallback_font, pos, ft["txt"], HORIZONTAL_ALIGNMENT_CENTER, -1, fsize, Color(col.r, col.g, col.b, alpha))
