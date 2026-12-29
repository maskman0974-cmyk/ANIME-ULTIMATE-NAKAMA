extends Control

# ==============================================================================
# ANU ANIME CINEMATIC 2D OVERLAY (v15 — DOKKAN INSPIRED)
# Manga-inspired diagonal split panels, stylized character portrait cut-ins,
# radial speedline backgrounds, Sakuga impact frames, multi-hit combo counter,
# oversized pop-in damage numbers, K.O. FINISH screens, and Battle Speed sync.
# ==============================================================================
var speed_scale := 0.75

var fx_type := ""
var fx_color := Color.CYAN
var fx_timer := 0.0
var fx_duration := 0.85
var fx_label := ""
var fx_speaker := ""
var fx_tag := ""
var fx_emblem := ""
var fx_tier_label := ""
var fx_ultimate := false
var fx_manga_panel := false
var fx_speedlines := 28

var flash_timer := 0.0
var flash_duration := 0.16
var flash_color := Color.WHITE

var ko_timer := 0.0
var ko_duration := 1.55
var ko_style := ""
var ko_color := Color(1.0, 0.85, 0.18)
var ko_title := "K.O. FINISH!!"
var ko_sub := ""

var combo_count := 0
var combo_timer := 0.0

var float_texts := []

func set_speed_scale(spd: float) -> void:
	speed_scale = clampf(spd, 0.5, 4.0)

func trigger_fx(ftype: String, col: Color, lbl: String, duration := 0.80, speaker := "", is_ultimate := false) -> void:
	fx_type = ftype
	fx_color = col
	fx_label = lbl
	fx_speaker = speaker
	fx_tag = ""
	fx_emblem = "✦"
	fx_tier_label = "ULTIMATE SUPER ATTACK" if is_ultimate else "SUPER ATTACK"
	fx_ultimate = is_ultimate
	fx_manga_panel = is_ultimate
	fx_speedlines = 40 if is_ultimate else 28
	fx_duration = maxf(0.18, duration)
	fx_timer = fx_duration
	flash_duration = 0.16 / maxf(0.5, speed_scale)
	flash_timer = flash_duration
	flash_color = col.lightened(0.55)
	queue_redraw()

func trigger_dokkan_cutin(speaker: String, move_name: String, col: Color, is_ultimate := false, duration := 1.0) -> void:
	trigger_fx("dokkan_cutin", col, move_name, duration, speaker, is_ultimate)

func trigger_manga_cutin(profile: Dictionary, duration := 1.05) -> void:
	fx_type = "manga_cutin"
	fx_color = profile.get("accent", Color(1.0, 0.78, 0.18))
	fx_label = str(profile.get("move_name", "Special"))
	fx_speaker = str(profile.get("speaker", "Hero"))
	fx_tag = str(profile.get("tag", ""))
	fx_emblem = str(profile.get("emblem", "✦"))
	fx_tier_label = str(profile.get("panel_label", "SUPER ATTACK"))
	fx_ultimate = (str(profile.get("tier", "")) == CombatCinematic.TIER_ULTIMATE)
	fx_manga_panel = bool(profile.get("use_manga_panel", false))
	fx_speedlines = int(profile.get("speedline_density", 28))
	fx_duration = maxf(0.22, duration)
	fx_timer = fx_duration
	if fx_manga_panel or fx_ultimate:
		trigger_flash(fx_color.lightened(0.55), 0.14 / maxf(0.5, speed_scale))
	queue_redraw()

func trigger_flash(col := Color.WHITE, dur := 0.16) -> void:
	flash_color = col
	flash_duration = maxf(0.04, dur)
	flash_timer = flash_duration
	queue_redraw()

func trigger_ko_finish(style: String, killer_name: String, victim_name: String, col: Color, dur := 1.55) -> void:
	ko_style = style
	ko_color = col
	ko_duration = maxf(0.65, dur)
	ko_timer = ko_duration
	ko_title = "K.O. FINISH!!"
	if style == "camera_smash":
		ko_sub = "%s BLASTS %s INTO THE CAMERA!" % [killer_name.to_upper(), victim_name.to_upper()]
	elif style == "sky_launch":
		ko_sub = "%s SENDS %s FLYING INTO THE SKY!" % [killer_name.to_upper(), victim_name.to_upper()]
	else:
		ko_sub = "%s OBLITERATES %s!" % [killer_name.to_upper(), victim_name.to_upper()]
	trigger_flash(Color.WHITE, 0.24 / maxf(0.5, speed_scale))
	queue_redraw()

func trigger_combo_hit(hits: int) -> void:
	combo_count = hits
	combo_timer = 1.20 / maxf(0.5, speed_scale)
	queue_redraw()

func add_damage_text(txt: String, col: Color, pos_norm: Vector2) -> void:
	var is_big := txt.contains("CRIT") or txt.contains("K.O") or txt.contains("SUPER")
	var dur := 1.45 / maxf(0.6, speed_scale)
	float_texts.append({"txt": txt, "col": col, "pos": pos_norm, "t": dur, "max_t": dur, "big": is_big})
	queue_redraw()

func clear_all() -> void:
	fx_timer = 0.0
	flash_timer = 0.0
	ko_timer = 0.0
	combo_timer = 0.0
	float_texts.clear()
	queue_redraw()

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
		float_texts[i]["t"] -= delta
		float_texts[i]["pos"].y -= delta * 0.062 * speed_scale
		if float_texts[i]["t"] <= 0.0:
			float_texts.remove_at(i)
		dirty = true
	if dirty:
		queue_redraw()

func _draw() -> void:
	var c := size * 0.5

	# 1. Sakuga Impact Flash Frame
	if flash_timer > 0.0:
		var fa := clampf(flash_timer / maxf(0.04, flash_duration), 0.0, 1.0) * 0.56
		draw_rect(Rect2(Vector2.ZERO, size), Color(flash_color.r, flash_color.g, flash_color.b, fa))

	# 2. Manga Panels + Speedline Background + Portrait Cut-In Banner
	if fx_timer > 0.0:
		var a := clampf(fx_timer / maxf(0.01, fx_duration), 0.0, 1.0)
		var prog := 1.0 - a
		var slide := clampf(prog * 5.6, 0.0, 1.0)
		var ease_s := 1.0 - pow(1.0 - slide, 3.0)

		# Dynamic angled manga speedlines (skipped when density == 0, e.g. crisp basic strikes)
		if fx_speedlines > 0:
			for s in range(fx_speedlines):
				var ang := (float(s) / float(fx_speedlines)) * TAU + prog * 0.55
				var r_in := minf(size.x, size.y) * (0.28 + 0.10 * sin(s * 2.7))
				var r_out := maxf(size.x, size.y) * 0.82
				var lcol := Color(fx_color.r, fx_color.g, fx_color.b, 0.36 * a) if (s % 3 == 0) else Color(1, 1, 1, 0.28 * a)
				draw_line(c + Vector2(cos(ang), sin(ang)) * r_in, c + Vector2(cos(ang), sin(ang)) * r_out, lcol, 3.4 if fx_ultimate else 2.2)

		# Manga-Inspired Split Panel Frame + Character Portrait Cut-In Strip (for Ultimate / Signature / Sword / Energy / AoE)
		if fx_manga_panel:
			# Top & bottom crisp manga cinema letterbox edges
			var lh := size.y * 0.055 * ease_s
			draw_rect(Rect2(0, 0, size.x, lh), Color(0.02, 0.02, 0.05, 0.90 * a))
			draw_rect(Rect2(0, size.y - lh, size.x, lh), Color(0.02, 0.02, 0.05, 0.90 * a))
			draw_line(Vector2(0, lh), Vector2(size.x, lh), Color(fx_color.r, fx_color.g, fx_color.b, 0.92 * a), 3.0)
			draw_line(Vector2(0, size.y - lh), Vector2(size.x, size.y - lh), Color(1.0, 0.88, 0.22, 0.92 * a), 3.0)

			# Angled Character Portrait Cut-In Card (slides cleanly across upper-left without blocking center 3D action!)
			var px := lerpf(-size.x * 0.48, size.x * 0.03, ease_s)
			var py := size.y * 0.11
			var pw := size.x * 0.44
			var ph := 92.0 if fx_ultimate else 78.0
			var skew := 32.0
			var card := PackedVector2Array([
				Vector2(px + skew, py),
				Vector2(px + pw + skew, py),
				Vector2(px + pw, py + ph),
				Vector2(px, py + ph)
			])
			# Outer manga ink border
			var border := PackedVector2Array([
				Vector2(px + skew - 5, py - 4),
				Vector2(px + pw + skew + 6, py - 4),
				Vector2(px + pw + 5, py + ph + 4),
				Vector2(px - 6, py + ph + 4)
			])
			draw_colored_polygon(border, Color(0.02, 0.02, 0.04, 0.96 * a))
			draw_colored_polygon(card, Color(0.06, 0.09, 0.18, 0.94 * a))

			# Stylized portrait medallion / emblem panel on left slice
			var med := PackedVector2Array([
				Vector2(px + skew, py),
				Vector2(px + skew + 78.0, py),
				Vector2(px + 78.0, py + ph),
				Vector2(px, py + ph)
			])
			draw_colored_polygon(med, Color(fx_color.r, fx_color.g, fx_color.b, 0.92 * a))
			draw_line(Vector2(px + skew + 78.0, py), Vector2(px + 78.0, py + ph), Color(1, 1, 1, 0.95 * a), 4.0)
			draw_string(ThemeDB.fallback_font, Vector2(px + 28.0, py + ph * 0.64), fx_emblem, HORIZONTAL_ALIGNMENT_CENTER, 56, 36, Color(1, 1, 1, a))

			# Top energy bar + bottom gold bar
			draw_line(Vector2(px + skew, py), Vector2(px + pw + skew, py), Color(fx_color.r, fx_color.g, fx_color.b, a), 4.5)
			draw_line(Vector2(px, py + ph), Vector2(px + pw, py + ph), Color(1.0, 0.88, 0.22, a), 4.5)

			var sub_hdr := ("%s • %s" % [fx_tier_label, fx_tag]) if fx_tag != "" else fx_tier_label
			draw_string(ThemeDB.fallback_font, Vector2(px + skew + 88.0, py + 24.0), sub_hdr, HORIZONTAL_ALIGNMENT_LEFT, pw - 96.0, 12, Color(1.0, 0.88, 0.26, a))
			draw_string(ThemeDB.fallback_font, Vector2(px + skew + 88.0, py + 50.0), fx_speaker.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, pw - 96.0, 18, Color(0.86, 0.95, 1.0, a))
			draw_string(ThemeDB.fallback_font, Vector2(px + skew + 88.0, py + (78.0 if fx_ultimate else 70.0)), fx_label.to_upper() + "!!", HORIZONTAL_ALIGNMENT_LEFT, pw - 96.0, 22 if fx_ultimate else 19, Color(1, 1, 1, a))

		elif fx_label != "":
			# Sleek compact Dokkan Battle Cut-In Banner (for non-manga-panel special moves)
			var bx := lerpf(-size.x * 0.65, size.x * 0.04, ease_s)
			var by := size.y * 0.13
			var bw := size.x * 0.56
			var bh := 64.0
			var skew := 26.0
			var poly := PackedVector2Array([
				Vector2(bx + skew, by),
				Vector2(bx + bw + skew, by),
				Vector2(bx + bw, by + bh),
				Vector2(bx, by + bh)
			])
			draw_colored_polygon(poly, Color(0.04, 0.06, 0.13, 0.90 * a))
			draw_line(Vector2(bx + skew, by), Vector2(bx + bw + skew, by), Color(fx_color.r, fx_color.g, fx_color.b, a), 4.5)
			draw_line(Vector2(bx, by + bh), Vector2(bx + bw, by + bh), Color(1.0, 0.88, 0.22, a), 4.5)
			var accent := PackedVector2Array([
				Vector2(bx + skew, by),
				Vector2(bx + skew + 14.0, by),
				Vector2(bx + 14.0, by + bh),
				Vector2(bx, by + bh)
			])
			draw_colored_polygon(accent, Color(fx_color.r, fx_color.g, fx_color.b, a))
			var badge := fx_tier_label if fx_tier_label != "" else "SUPER ATTACK"
			draw_string(ThemeDB.fallback_font, Vector2(bx + skew + 22, by + 22), badge, HORIZONTAL_ALIGNMENT_LEFT, bw - 32, 13, Color(1.0, 0.86, 0.26, a))
			var title := ("%s — %s!!" % [fx_speaker.to_upper(), fx_label.to_upper()]) if fx_speaker != "" else (fx_label.to_upper() + "!!")
			draw_string(ThemeDB.fallback_font, Vector2(bx + skew + 24, by + 48), title, HORIZONTAL_ALIGNMENT_LEFT, bw - 34, 21, Color(1, 1, 1, a))

		# Slash / lightning accents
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

	# 3. Dokkan K.O. FINISHING BLOW SCREEN!
	if ko_timer > 0.0:
		var ka := clampf(ko_timer / maxf(0.01, ko_duration), 0.0, 1.0)
		var kp := 1.0 - ka
		var bar_h := size.y * 0.095 * clampf(kp * 6.0, 0.0, 1.0)
		draw_rect(Rect2(0, 0, size.x, bar_h), Color(0, 0, 0, 0.90 * ka))
		draw_rect(Rect2(0, size.y - bar_h, size.x, bar_h), Color(0, 0, 0, 0.90 * ka))

		if ko_style == "camera_smash":
			var hit_c := Vector2(size.x * 0.52, size.y * 0.46)
			for i in range(14):
				var ang := float(i) * (TAU / 14.0) + 0.18 * sin(i * 4.3)
				var r1 := 34.0 + float(i % 3) * 18.0
				var r2 := minf(size.x, size.y) * (0.34 + 0.14 * cos(i * 2.1))
				var p1 := hit_c + Vector2(cos(ang), sin(ang)) * r1
				var p2 := hit_c + Vector2(cos(ang + 0.06), sin(ang + 0.06)) * (r2 * 0.55)
				var p3 := hit_c + Vector2(cos(ang - 0.05), sin(ang - 0.05)) * r2
				draw_polyline(PackedVector2Array([hit_c, p1, p2, p3]), Color(1, 1, 1, 0.84 * ka), 2.8)
				draw_polyline(PackedVector2Array([hit_c, p1, p2, p3]), Color(ko_color.r, ko_color.g, ko_color.b, 0.48 * ka), 5.5)
			for ring_r in [55.0, 115.0, 190.0]:
				draw_arc(hit_c, ring_r * clampf(kp * 4.5, 0.25, 1.15), 0.0, TAU, 24, Color(1, 1, 1, 0.65 * ka), 2.5)
		elif ko_style == "sky_launch":
			var star_c := Vector2(size.x * 0.78, size.y * 0.22)
			var star_s := 98.0 * sin(clampf(kp * 3.2, 0.0, 1.0) * PI) + 28.0
			for i in range(8):
				var ang := float(i) * (TAU / 8.0)
				var rad := star_s if (i % 2 == 0) else (star_s * 0.45)
				draw_line(star_c - Vector2(cos(ang), sin(ang)) * rad, star_c + Vector2(cos(ang), sin(ang)) * rad, Color(1, 0.98, 0.75, 0.95 * ka), 5.0 if i % 2 == 0 else 2.5)
			draw_circle(star_c, 22.0 * ka, Color(1, 1, 1, 0.95 * ka))
		else:
			draw_arc(c, 160.0 * (0.4 + kp * 1.4), 0.0, TAU, 36, Color(ko_color.r, ko_color.g, ko_color.b, 0.85 * ka), 8.0)
			draw_arc(c, 240.0 * (0.2 + kp * 1.5), 0.0, TAU, 36, Color(1, 1, 1, 0.70 * ka), 4.0)

		var pop := clampf(kp * 7.0, 0.0, 1.0)
		var ky := size.y * 0.72
		var kh := 86.0
		var kpoly := PackedVector2Array([
			Vector2(0, ky + 16.0),
			Vector2(size.x, ky - 16.0),
			Vector2(size.x, ky + kh - 16.0),
			Vector2(0, ky + kh + 16.0)
		])
		draw_colored_polygon(kpoly, Color(0.05, 0.03, 0.08, 0.90 * ka * pop))
		draw_line(Vector2(0, ky + 16.0), Vector2(size.x, ky - 16.0), Color(1.0, 0.86, 0.16, ka), 5.0)
		draw_line(Vector2(0, ky + kh + 16.0), Vector2(size.x, ky + kh - 16.0), Color(ko_color.r, ko_color.g, ko_color.b, ka), 5.0)
		draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.5 - 160.0, ky + 44.0), ko_title, HORIZONTAL_ALIGNMENT_CENTER, 320.0, 40, Color(1.0, 0.92, 0.22, ka))
		if ko_sub != "":
			draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.5 - 260.0, ky + 70.0), ko_sub, HORIZONTAL_ALIGNMENT_CENTER, 520.0, 15, Color(1, 1, 1, 0.94 * ka))

	# 4. Multi-Hit Combo Counter
	if combo_timer > 0.0 and combo_count >= 2:
		var ca := clampf(combo_timer / 0.4, 0.0, 1.0)
		var cpos := Vector2(size.x * 0.76, size.y * 0.28)
		draw_string(ThemeDB.fallback_font, cpos + Vector2(3, 3), "%d HITS!" % combo_count, HORIZONTAL_ALIGNMENT_LEFT, 220, 36, Color(0, 0, 0, 0.88 * ca))
		draw_string(ThemeDB.fallback_font, cpos, "%d HITS!" % combo_count, HORIZONTAL_ALIGNMENT_LEFT, 220, 36, Color(1.0, 0.88, 0.20, ca))

	# 5. Oversized Pop-In Outlined Floating Damage Numbers (Dokkan style!)
	for ft in float_texts:
		var col: Color = ft["col"]
		var life := clampf(float(ft["t"]) / maxf(0.01, float(ft["max_t"])), 0.0, 1.0)
		var alpha := clampf(life * 1.4, 0.0, 1.0)
		var pop_scale := 1.0 + 0.25 * maxf(0.0, life - 0.75) * 4.0
		var pos := Vector2(ft["pos"].x * size.x, ft["pos"].y * size.y)
		var base_sz := 54 if bool(ft.get("big", false)) else 44
		var fsize := int(round(float(base_sz) * pop_scale))
		# Bold comic outline shadow
		for off in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3), Vector2(4, 4)]:
			draw_string(ThemeDB.fallback_font, pos + off, ft["txt"], HORIZONTAL_ALIGNMENT_CENTER, -1, fsize, Color(0, 0, 0, alpha * 0.90))
		draw_string(ThemeDB.fallback_font, pos, ft["txt"], HORIZONTAL_ALIGNMENT_CENTER, -1, fsize, Color(col.r, col.g, col.b, alpha))
