class_name WorldBuilderNaruto
extends RefCounted

# ==============================================================================
# NARUTO WORLD BUILDER — ALL 6 PLAYABLE 3D LOCATIONS (v12)
# Konoha (expanded), Land of Waves (expanded), Sunagakure, Valley of the End,
# Chunin Exams (Forest of Death + Arena), Five Kage Summit / Akatsuki Shrine.
# ==============================================================================

static func build(world_root: Node3D, loc_id: String, solid_zones: Array) -> bool:
	match loc_id:
		"LOC_NAR_KONOHA": _decorate_konoha(world_root, solid_zones); return true
		"LOC_NAR_WAVES":  _build_waves(world_root, solid_zones); return true
		"LOC_NAR_SUNA":   _build_suna(world_root, solid_zones); return true
		"LOC_NAR_VALLEY": _build_valley(world_root, solid_zones); return true
		"LOC_NAR_CHUNIN": _build_chunin(world_root, solid_zones); return true
		"LOC_NAR_KAGE":   _build_kage(world_root, solid_zones); return true
	return false

static func _decorate_konoha(root: Node3D, solid: Array) -> void:
	# Enriches the 289m Konoha GLB with Bell Test Grounds, Ichiraku Ramen, Academy Courtyard, Naka River bridge & Sakura grove
	var extra := WorldStreamer.make_chunk(root, "KonohaExpansion", Vector3.ZERO, 140.0)
	# Bell Test Training Ground (3 wooden posts)
	for x in [-16.0, -13.8, -11.6]:
		WorldStreamer.add_cyl(extra, Vector3(x, 1.35, 15.0), 0.22, 0.25, 2.7, Color(0.46, 0.28, 0.14))
	WorldStreamer.add_label(extra, Vector3(-13.8, 3.8, 15.0), "TRAINING GROUND 7", Color(0.55, 0.96, 0.55), 38)
	# Ichiraku Ramen Shop
	WorldStreamer.add_house(extra, Vector3(14.5, 0, -11.5), 6.2, 3.2, 4.4, Color(0.92, 0.86, 0.74), Color(0.84, 0.22, 0.16), "ICHIRAKU RAMEN")
	solid.append({"x": 14.5, "z": -11.5, "r": 3.8})
	# Ninja Academy Pavilion
	WorldStreamer.add_house(extra, Vector3(-28.0, 0, -18.0), 11.0, 5.2, 8.0, Color(0.90, 0.84, 0.72), Color(0.72, 0.24, 0.18), "NINJA ACADEMY")
	solid.append({"x": -28.0, "z": -18.0, "r": 6.5})
	# Sakura grove & Naka River footbridge
	for sp in [Vector3(-19, 0, -5), Vector3(21, 0, 7), Vector3(-24, 0, 22), Vector3(24, 0, -24)]:
		WorldStreamer.add_tree(extra, sp, Color(1.0, 0.66, 0.80), 4.6)

static func _build_waves(root: Node3D, solid: Array) -> void:
	# Great Naruto Bridge + Construction Crates + Coastal Village + Misty Pine Forest
	WorldStreamer.add_box(root, Vector3(0, -1.2, 0), Vector3(280, 0.4, 280), Color(0.08, 0.44, 0.68), false, 0.28)
	WorldStreamer.add_box(root, Vector3(0, 0.0, 0), Vector3(76, 0.5, 16), Color(0.74, 0.76, 0.80)) # Bridge deck
	WorldStreamer.add_box(root, Vector3(0, 0.9, -8.2), Vector3(76, 1.4, 0.6), Color(0.58, 0.60, 0.66))
	WorldStreamer.add_box(root, Vector3(0, 0.9, 8.2), Vector3(76, 1.4, 0.6), Color(0.58, 0.60, 0.66))
	# Coastal Village & Forest Bank at West end
	WorldStreamer.add_box(root, Vector3(-46, -0.1, 0), Vector3(26, 0.6, 36), Color(0.32, 0.56, 0.30))
	WorldStreamer.add_house(root, Vector3(-48, 0, -10), 7.5, 3.8, 6.0, Color(0.86, 0.82, 0.74), Color(0.34, 0.42, 0.50), "TAZUNA'S VILLAGE")
	solid.append({"x": -48.0, "z": -10.0, "r": 4.8})
	# Bridge Construction Scaffolding & Arch
	for px in [-24.0, 0.0, 24.0]:
		WorldStreamer.add_cyl(root, Vector3(px, 3.8, -8.2), 0.45, 0.55, 7.6, Color(0.52, 0.56, 0.64))
		WorldStreamer.add_cyl(root, Vector3(px, 3.8, 8.2), 0.45, 0.55, 7.6, Color(0.52, 0.56, 0.64))
		WorldStreamer.add_box(root, Vector3(px, 7.5, 0), Vector3(0.6, 0.6, 17.2), Color(0.52, 0.56, 0.64))
	WorldStreamer.add_label(root, Vector3(0, 9.6, 0), "GREAT NARUTO BRIDGE", Color(0.80, 0.94, 1.0), 54)
	for tp in [Vector3(-42, 0, 12), Vector3(-50, 0, 8)]:
		WorldStreamer.add_tree(root, tp, Color(0.18, 0.46, 0.24), 5.2)

static func _build_suna(root: Node3D, solid: Array) -> void:
	# Sunagakure — Desert Canyon Walls, Spherical Sand Buildings, Kazekage Tower
	WorldStreamer.add_box(root, Vector3(0, -0.2, 0), Vector3(260, 0.4, 260), Color(0.86, 0.72, 0.46))
	# Canyon defensive walls
	WorldStreamer.add_box(root, Vector3(-42, 8.0, 0), Vector3(8, 16.0, 90), Color(0.72, 0.54, 0.32))
	WorldStreamer.add_box(root, Vector3(42, 8.0, 0), Vector3(8, 16.0, 90), Color(0.72, 0.54, 0.32))
	WorldStreamer.add_box(root, Vector3(0, 8.0, -42), Vector3(90, 16.0, 8), Color(0.72, 0.54, 0.32))
	var kaze := WorldStreamer.make_chunk(root, "KazekageTower", Vector3(0, 0, -22))
	WorldStreamer.add_dome_building(kaze, Vector3(0, 0, 0), 8.2, Color(0.84, 0.70, 0.48), Color(0.22, 0.62, 0.48), "KAZEKAGE RESIDENCE")
	solid.append({"x": 0.0, "z": -22.0, "r": 9.0})
	for dp in [Vector3(-18, 0, -4), Vector3(18, 0, -4), Vector3(-18, 0, 14), Vector3(18, 0, 14)]:
		WorldStreamer.add_dome_building(root, dp, 4.4, Color(0.86, 0.74, 0.52), Color(0.68, 0.44, 0.24))
		solid.append({"x": dp.x, "z": dp.z, "r": 5.0})

static func _build_valley(root: Node3D, solid: Array) -> void:
	# Valley of the End — Towering Waterfall, Twin Statues (Hashirama & Madara), River Arena
	WorldStreamer.add_box(root, Vector3(0, -0.45, 0), Vector3(240, 0.4, 240), Color(0.10, 0.56, 0.84), false, 0.22)
	# Walkable river stone arena + rocky banks
	WorldStreamer.add_box(root, Vector3(0, -0.05, 6), Vector3(42, 0.3, 46), Color(0.56, 0.60, 0.64))
	# Giant Waterfall cliff behind statues
	WorldStreamer.add_box(root, Vector3(0, 12.0, -28), Vector3(64, 24.0, 10), Color(0.42, 0.38, 0.34))
	WorldStreamer.add_box(root, Vector3(0, 11.5, -22.8), Vector3(22, 23.0, 0.6), Color(0.72, 0.92, 1.0), true, 0.2, 0.88)
	# Twin Monumental Statues
	for sx in [-16.0, 16.0]:
		WorldStreamer.add_box(root, Vector3(sx, 8.0, -18), Vector3(7.5, 16.0, 6.5), Color(0.54, 0.52, 0.50))
		WorldStreamer.add_sphere(root, Vector3(sx, 17.5, -18), 2.8, Color(0.58, 0.56, 0.54))
		solid.append({"x": sx, "z": -18.0, "r": 5.0})
	WorldStreamer.add_label(root, Vector3(-16, 21.5, -18), "HASHIRAMA STATUE", Color(0.85, 0.95, 1.0), 42)
	WorldStreamer.add_label(root, Vector3(16, 21.5, -18), "MADARA STATUE", Color(1.0, 0.55, 0.50), 42)

static func _build_chunin(root: Node3D, solid: Array) -> void:
	# Chunin Exams Stadium Arena + Forest of Death perimeter with Tower of Heaven
	WorldStreamer.add_box(root, Vector3(0, -0.2, 0), Vector3(260, 0.4, 260), Color(0.24, 0.44, 0.22))
	# Main Finals Arena floor + curved-style tiered stands
	WorldStreamer.add_box(root, Vector3(0, 0.0, 0), Vector3(52, 0.35, 52), Color(0.82, 0.74, 0.58))
	WorldStreamer.add_box(root, Vector3(0, 4.0, -28), Vector3(56, 8.0, 6), Color(0.74, 0.68, 0.60))
	WorldStreamer.add_box(root, Vector3(-28, 4.0, 0), Vector3(6, 8.0, 56), Color(0.74, 0.68, 0.60))
	WorldStreamer.add_box(root, Vector3(28, 4.0, 0), Vector3(6, 8.0, 56), Color(0.74, 0.68, 0.60))
	# Iconic Giant Hand-Seal Statue at north wall
	WorldStreamer.add_cyl(root, Vector3(0, 7.5, -23), 2.0, 2.8, 12.0, Color(0.56, 0.54, 0.52))
	WorldStreamer.add_label(root, Vector3(0, 15.0, -23), "CHUNIN EXAMS STADIUM", Color(1.0, 0.88, 0.36), 54)
	# Forest of Death giant gnarled trees outside south entrance
	for fp in [Vector3(-18, 0, 30), Vector3(18, 0, 30), Vector3(-26, 0, 22), Vector3(26, 0, 22)]:
		WorldStreamer.add_tree(root, fp, Color(0.14, 0.34, 0.16), 7.8)

static func _build_kage(root: Node3D, solid: Array) -> void:
	# Snow-covered Five Kage Summit Fortress + Crimson-Cloud Akatsuki Cliffside Shrine
	WorldStreamer.add_box(root, Vector3(0, -0.2, 0), Vector3(260, 0.4, 260), Color(0.88, 0.92, 0.96))
	var hall := WorldStreamer.make_chunk(root, "KageSummit", Vector3(0, 0, -22))
	WorldStreamer.add_pagoda(hall, Vector3(0, 0, 0), 3, 18.0, Color(0.84, 0.86, 0.90), Color(0.24, 0.30, 0.42), "FIVE KAGE SUMMIT HALL")
	solid.append({"x": 0.0, "z": -22.0, "r": 10.0})
	# Five Kage colored banner pillars
	var b_cols: Array = [Color(0.88, 0.22, 0.18), Color(0.22, 0.68, 0.32), Color(0.92, 0.78, 0.20), Color(0.24, 0.54, 0.92), Color(0.72, 0.38, 0.22)]
	for i in range(5):
		var bx: float = -12.0 + float(i) * 6.0
		WorldStreamer.add_box(root, Vector3(bx, 3.2, -6), Vector3(1.1, 6.4, 0.3), b_cols[i], true)
	# Akatsuki Cliffside Boulder Shrine on East side
	WorldStreamer.add_sphere(root, Vector3(22, 4.5, 10), 6.2, Color(0.32, 0.30, 0.34))
	WorldStreamer.add_label(root, Vector3(22, 11.8, 10), "AKATSUKI SHRINE", Color(0.98, 0.20, 0.24), 44)
	solid.append({"x": 22.0, "z": 10.0, "r": 6.5})
