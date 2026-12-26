class_name WorldBuilderDBZ
extends RefCounted

# ==============================================================================
# DRAGON BALL Z WORLD BUILDER — ALL 6 PLAYABLE 3D LOCATIONS (v12)
# Mount Paozu, Kame House, West City (expanded), World Martial Arts Tournament,
# Planet Namek, Cell Games Arena.
# ==============================================================================

static func build(world_root: Node3D, loc_id: String, solid_zones: Array) -> bool:
	match loc_id:
		"LOC_DB_PAOZU":      _build_paozu(world_root, solid_zones); return true
		"LOC_DB_KAME":       _build_kame(world_root, solid_zones); return true
		"LOC_DB_WESTCITY":   _decorate_westcity(world_root, solid_zones); return true
		"LOC_DB_TOURNAMENT": _build_tournament(world_root, solid_zones); return true
		"LOC_DB_NAMEK":      _build_namek(world_root, solid_zones); return true
		"LOC_DB_CELL_ARENA": _build_cell_arena(world_root, solid_zones); return true
	return false

static func _build_paozu(root: Node3D, solid: Array) -> void:
	# Mount Paozu — Jagged green peaks, Goku's domed house, mountain river & training clearing
	WorldStreamer.add_box(root, Vector3(0, -0.2, 0), Vector3(260, 0.4, 260), Color(0.32, 0.68, 0.28))
	WorldStreamer.add_box(root, Vector3(16, -0.05, 0), Vector3(10, 0.15, 90), Color(0.14, 0.62, 0.88)) # Mountain river
	WorldStreamer.add_box(root, Vector3(16, 0.15, 4), Vector3(11.5, 0.25, 5.0), Color(0.56, 0.36, 0.20)) # Wooden bridge
	# Goku's Iconic Domed House
	WorldStreamer.add_dome_building(root, Vector3(-12, 0, -12), 5.2, Color(0.94, 0.92, 0.86), Color(0.94, 0.44, 0.14), "GOKU'S HOUSE (MT. PAOZU)")
	solid.append({"x": -12.0, "z": -12.0, "r": 5.8})
	# Iconic Dragon Ball cylindrical jagged peaks in background
	for mp in [Vector3(-28, 12, -32), Vector3(0, 16, -38), Vector3(28, 13, -30)]:
		WorldStreamer.add_cyl(root, mp, 4.5, 8.5, mp.y * 2.0, Color(0.30, 0.56, 0.30))
	for tp in [Vector3(-22, 0, 8), Vector3(-6, 0, 14), Vector3(28, 0, -8), Vector3(28, 0, 14)]:
		WorldStreamer.add_tree(root, tp, Color(0.20, 0.60, 0.24), 5.0)

static func _build_kame(root: Node3D, solid: Array) -> void:
	# Kame House — Tropical ocean, sandy island, iconic pink house with red roof & palm trees
	WorldStreamer.add_box(root, Vector3(0, -1.0, 0), Vector3(280, 0.5, 280), Color(0.06, 0.64, 0.92), false, 0.22)
	WorldStreamer.add_cyl(root, Vector3(0, -0.15, 0), 26.0, 29.0, 0.6, Color(0.96, 0.88, 0.64)) # Sandy island
	WorldStreamer.add_house(root, Vector3(0, 0, -6), 9.5, 5.2, 7.5, Color(0.96, 0.62, 0.72), Color(0.84, 0.18, 0.20), "KAME HOUSE")
	solid.append({"x": 0.0, "z": -6.0, "r": 5.8})
	for pp in [Vector3(-12, 0, -8), Vector3(12, 0, -8), Vector3(-14, 0, 8), Vector3(14, 0, 8)]:
		WorldStreamer.add_palm(root, pp, 5.6)

static func _decorate_westcity(root: Node3D, solid: Array) -> void:
	# Expands map_west_city.glb with Capsule Corp HQ dome, futuristic avenues & 100x Gravity Chamber
	var corp := WorldStreamer.make_chunk(root, "CapsuleCorpCampus", Vector3.ZERO, 120.0)
	WorldStreamer.add_dome_building(corp, Vector3(-22, 0, -18), 7.5, Color(0.92, 0.96, 1.0), Color(0.18, 0.52, 0.94), "CAPSULE CORP HQ")
	solid.append({"x": -22.0, "z": -18.0, "r": 8.5})
	WorldStreamer.add_dome_building(corp, Vector3(22, 0, -16), 5.2, Color(0.84, 0.88, 0.94), Color(0.96, 0.52, 0.12), "100x GRAVITY CHAMBER")
	solid.append({"x": 22.0, "z": -16.0, "r": 6.0})

static func _build_tournament(root: Node3D, solid: Array) -> void:
	# Tenkaichi Budokai — Iconic white-tiled square ring, dragon gatehouse, spectator grandstands
	WorldStreamer.add_box(root, Vector3(0, -0.2, 0), Vector3(240, 0.4, 240), Color(0.46, 0.72, 0.36))
	WorldStreamer.add_box(root, Vector3(0, 0.3, 0), Vector3(26, 0.6, 26), Color(0.94, 0.92, 0.86)) # Raised tournament ring
	WorldStreamer.add_box(root, Vector3(0, 0.62, 0), Vector3(24.5, 0.04, 24.5), Color(0.86, 0.84, 0.78))
	# Ornate Tenkaichi Gatehouse
	WorldStreamer.add_pagoda(root, Vector3(0, 0, -24), 2, 16.0, Color(0.94, 0.88, 0.74), Color(0.86, 0.22, 0.16), "WORLD MARTIAL ARTS TOURNAMENT")
	solid.append({"x": 0.0, "z": -24.0, "r": 9.0})
	# Tiered Spectator Stands
	for sx in [-24.0, 24.0]:
		WorldStreamer.add_box(root, Vector3(sx, 3.5, 0), Vector3(8, 7.0, 36), Color(0.82, 0.78, 0.72))
		solid.append({"x": sx, "z": 0.0, "r": 6.0})

static func _build_namek(root: Node3D, solid: Array) -> void:
	# Planet Namek — Turquoise sea, green land islands, rock mesas, blue Ajisa trees, Namekian domed huts
	WorldStreamer.add_box(root, Vector3(0, -1.0, 0), Vector3(300, 0.5, 300), Color(0.10, 0.72, 0.64), false, 0.25)
	WorldStreamer.add_box(root, Vector3(0, -0.15, 0), Vector3(84, 0.4, 84), Color(0.24, 0.76, 0.50))
	# Namekian rock pillars & mesas
	for mp in [Vector3(-28, 7.5, -24), Vector3(28, 8.5, -20), Vector3(-26, 6.0, 22)]:
		WorldStreamer.add_cyl(root, mp, 3.8, 5.5, mp.y * 2.0, Color(0.42, 0.56, 0.44))
		solid.append({"x": mp.x, "z": mp.z, "r": 5.5})
	# Blue-foliage Ajisa Trees
	for tp in [Vector3(-14, 0, -12), Vector3(14, 0, -12), Vector3(-16, 0, 12), Vector3(16, 0, 12)]:
		WorldStreamer.add_cyl(root, tp + Vector3(0, 3.0, 0), 0.25, 0.35, 6.0, Color(0.68, 0.72, 0.58))
		WorldStreamer.add_sphere(root, tp + Vector3(0, 6.4, 0), 2.2, Color(0.16, 0.46, 0.88))
	# Namekian Elder Domed Village
	WorldStreamer.add_dome_building(root, Vector3(0, 0, -22), 6.2, Color(0.86, 0.90, 0.82), Color(0.22, 0.74, 0.58), "GURU'S NAMEKIAN VILLAGE")
	solid.append({"x": 0.0, "z": -22.0, "r": 6.8})

static func _build_cell_arena(root: Node3D, solid: Array) -> void:
	# Cell Games Arena — Wasteland rocky canyon + iconic crisp white-tiled Cell Games Ring
	WorldStreamer.add_box(root, Vector3(0, -0.2, 0), Vector3(280, 0.4, 280), Color(0.66, 0.56, 0.42))
	# Iconic white-tiled Cell Games Ring
	WorldStreamer.add_box(root, Vector3(0, 0.35, 0), Vector3(28, 0.7, 28), Color(0.96, 0.96, 0.94))
	# 4 corner spires
	for cx in [-13.6, 13.6]:
		for cz in [-13.6, 13.6]:
			WorldStreamer.add_box(root, Vector3(cx, 2.2, cz), Vector3(1.2, 4.4, 1.2), Color(0.82, 0.84, 0.88))
	WorldStreamer.add_label(root, Vector3(0, 7.5, -14), "CELL GAMES ARENA", Color(0.55, 1.0, 0.45), 56)
	# Surrounding wasteland rock plateaus
	for rp in [Vector3(-34, 8.0, -22), Vector3(34, 9.0, -24), Vector3(-36, 7.0, 20), Vector3(36, 8.0, 18)]:
		WorldStreamer.add_cyl(root, rp, 5.0, 8.5, rp.y * 2.0, Color(0.56, 0.44, 0.32))
		solid.append({"x": rp.x, "z": rp.z, "r": 8.0})
