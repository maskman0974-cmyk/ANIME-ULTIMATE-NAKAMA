class_name WorldBuilderOP
extends RefCounted

# ==============================================================================
# ONE PIECE WORLD BUILDER — ALL 10 PLAYABLE 3D LOCATIONS (v12)
# Foosha Village, Shells Town, Baratie, Arlong Park (enhanced), Alabasta,
# Enies Lobby, Sabaody Archipelago, Marineford, Dressrosa, Wano Country.
# ==============================================================================

static func build(world_root: Node3D, loc_id: String, solid_zones: Array) -> bool:
	match loc_id:
		"LOC_OP_FOOSHA":     _build_foosha(world_root, solid_zones); return true
		"LOC_OP_SHELLS":     _build_shells(world_root, solid_zones); return true
		"LOC_OP_BARATIE":    _build_baratie(world_root, solid_zones); return true
		"LOC_OP_ARLONG":     _decorate_arlong(world_root, solid_zones); return true
		"LOC_OP_ALABASTA":   _build_alabasta(world_root, solid_zones); return true
		"LOC_OP_ENIES":      _build_enies(world_root, solid_zones); return true
		"LOC_OP_SABAODY":    _build_sabaody(world_root, solid_zones); return true
		"LOC_OP_MARINEFORD": _build_marineford(world_root, solid_zones); return true
		"LOC_OP_DRESSROSA":  _build_dressrosa(world_root, solid_zones); return true
		"LOC_OP_WANO":       _build_wano(world_root, solid_zones); return true
	return false

static func _build_foosha(root: Node3D, solid: Array) -> void:
	# Ocean + grassy coastal village + sandy shore + wooden dock + Makino's Party's Bar + Windmill
	WorldStreamer.add_box(root, Vector3(0, -1.0, 0), Vector3(260, 0.5, 260), Color(0.06, 0.56, 0.88), false, 0.25)
	WorldStreamer.add_box(root, Vector3(0, -0.15, -6), Vector3(72, 0.4, 54), Color(0.32, 0.72, 0.30))
	WorldStreamer.add_box(root, Vector3(0, -0.12, 22), Vector3(72, 0.35, 10), Color(0.92, 0.84, 0.60)) # Beach
	WorldStreamer.add_box(root, Vector3(0, 0.02, 31), Vector3(8.5, 0.35, 18), Color(0.55, 0.38, 0.22)) # Wooden pier
	WorldStreamer.add_box(root, Vector3(6.5, 0.25, 34), Vector3(3.2, 1.1, 7.5), Color(0.62, 0.42, 0.24)) # Moored boat
	WorldStreamer.add_cyl(root, Vector3(6.5, 2.8, 34), 0.1, 0.12, 4.5, Color(0.45, 0.30, 0.16))

	var village := WorldStreamer.make_chunk(root, "FooshaVillage", Vector3(0, 0, -6))
	WorldStreamer.add_house(village, Vector3(-12, 0, -6), 9.5, 4.5, 7.0, Color(0.94, 0.88, 0.76), Color(0.76, 0.26, 0.20), "MAKINO'S PARTY'S BAR")
	solid.append({"x": -12.0, "z": -6.0, "r": 5.5})
	WorldStreamer.add_house(village, Vector3(13, 0, -4), 7.5, 4.0, 6.5, Color(0.92, 0.90, 0.82), Color(0.24, 0.52, 0.76), "FOOSHA COTTAGE")
	solid.append({"x": 13.0, "z": -4.0, "r": 4.6})
	WorldStreamer.add_house(village, Vector3(-16, 0, 8), 6.5, 3.6, 5.5, Color(0.90, 0.85, 0.72), Color(0.66, 0.36, 0.22))
	solid.append({"x": -16.0, "z": 8.0, "r": 4.0})
	# Iconic Foosha Windmill on the hill
	WorldStreamer.add_cyl(village, Vector3(2, 5.0, -24), 2.1, 3.0, 10.0, Color(0.92, 0.88, 0.80))
	WorldStreamer.add_sphere(village, Vector3(2, 10.2, -24), 2.2, Color(0.78, 0.24, 0.18))
	WorldStreamer.add_box(village, Vector3(2, 8.2, -21.5), Vector3(8.5, 0.55, 0.2), Color(0.96, 0.92, 0.82))
	WorldStreamer.add_box(village, Vector3(2, 8.2, -21.5), Vector3(0.55, 8.5, 0.2), Color(0.96, 0.92, 0.82))
	WorldStreamer.add_label(village, Vector3(2, 13.5, -24), "FOOSHA WINDMILL", Color(1.0, 0.94, 0.65), 48)
	for tp in [Vector3(-24, 0, -14), Vector3(24, 0, -14), Vector3(-22, 0, 14), Vector3(22, 0, 14)]:
		WorldStreamer.add_tree(village, tp, Color(0.22, 0.66, 0.26), 4.6)

static func _build_shells(root: Node3D, solid: Array) -> void:
	# Shells Town streets + 153rd Marine Base + Execution Courtyard (Zoro story spot)
	WorldStreamer.add_box(root, Vector3(0, -1.0, 0), Vector3(260, 0.5, 260), Color(0.08, 0.50, 0.82))
	WorldStreamer.add_box(root, Vector3(0, -0.15, 0), Vector3(80, 0.4, 80), Color(0.76, 0.74, 0.68))
	WorldStreamer.add_box(root, Vector3(0, 0.02, 4), Vector3(12, 0.06, 68), Color(0.62, 0.60, 0.56)) # Main street
	var base := WorldStreamer.make_chunk(root, "MarineBase", Vector3(0, 0, -18))
	WorldStreamer.add_box(base, Vector3(0, 6.0, -10), Vector3(28, 12.0, 14), Color(0.92, 0.94, 0.96))
	WorldStreamer.add_box(base, Vector3(0, 12.5, -10), Vector3(30, 1.2, 16), Color(0.14, 0.34, 0.72))
	WorldStreamer.add_box(base, Vector3(0, 15.5, -10), Vector3(10, 5.0, 8), Color(0.94, 0.96, 0.98))
	WorldStreamer.add_label(base, Vector3(0, 19.5, -10), "MARINE 153RD BRANCH", Color(0.32, 0.76, 1.0), 54)
	solid.append({"x": 0.0, "z": -28.0, "r": 12.0})
	# Zoro Execution Courtyard
	WorldStreamer.add_box(root, Vector3(0, 0.1, -6), Vector3(14, 0.2, 10), Color(0.84, 0.78, 0.66))
	WorldStreamer.add_box(root, Vector3(0, 2.2, -7), Vector3(0.45, 4.4, 0.45), Color(0.48, 0.30, 0.16))
	WorldStreamer.add_box(root, Vector3(0, 3.2, -7), Vector3(2.8, 0.42, 0.42), Color(0.48, 0.30, 0.16))
	WorldStreamer.add_label(root, Vector3(0, 5.2, -7), "ZORO'S EXECUTION POST", Color(0.45, 1.0, 0.55), 38)
	# Town houses
	for hx in [-20.0, 20.0]:
		WorldStreamer.add_house(root, Vector3(hx, 0, 10), 8.0, 4.2, 7.0, Color(0.92, 0.88, 0.80), Color(0.22, 0.42, 0.70))
		WorldStreamer.add_house(root, Vector3(hx, 0, -4), 8.0, 4.2, 7.0, Color(0.90, 0.86, 0.78), Color(0.72, 0.28, 0.24))
		solid.append({"x": hx, "z": 10.0, "r": 4.8})
		solid.append({"x": hx, "z": -4.0, "r": 4.8})

static func _build_baratie(root: Node3D, solid: Array) -> void:
	# Floating Fish-Head Sea Restaurant on East Blue ocean
	WorldStreamer.add_box(root, Vector3(0, -1.0, 0), Vector3(280, 0.5, 280), Color(0.05, 0.54, 0.88), false, 0.22)
	# Outer combat fin decks
	WorldStreamer.add_box(root, Vector3(0, -0.1, 0), Vector3(54, 0.45, 44), Color(0.64, 0.46, 0.28))
	# Central Grand Floating Restaurant hull & dining pavilion
	var ship := WorldStreamer.make_chunk(root, "BaratieHull", Vector3(0, 0, -6))
	WorldStreamer.add_box(ship, Vector3(0, 3.5, -10), Vector3(24, 7.0, 14), Color(0.94, 0.92, 0.86))
	WorldStreamer.add_sphere(ship, Vector3(0, 8.8, -10), 7.5, Color(0.22, 0.56, 0.84))
	# Iconic Fish-Head prow at the front deck
	WorldStreamer.add_sphere(ship, Vector3(0, 2.2, 18), 4.2, Color(0.86, 0.88, 0.90))
	WorldStreamer.add_box(ship, Vector3(0, 2.2, 21.5), Vector3(3.4, 2.0, 1.4), Color(0.88, 0.22, 0.24))
	WorldStreamer.add_label(ship, Vector3(0, 14.5, -10), "BARATIE FLOATING RESTAURANT", Color(1.0, 0.90, 0.45), 54)
	solid.append({"x": 0.0, "z": -16.0, "r": 10.5})
	# Open-air dining tables on deck
	for tx in [-14.0, -7.0, 7.0, 14.0]:
		WorldStreamer.add_cyl(root, Vector3(tx, 0.55, 6), 1.1, 0.25, 1.1, Color(0.95, 0.94, 0.90))

static func _decorate_arlong(root: Node3D, solid: Array) -> void:
	# Enhances the loaded map_arlong_park.glb with surrounding ocean, entrance arch, palm grove & dock
	WorldStreamer.add_box(root, Vector3(0, -1.2, 0), Vector3(300, 0.4, 300), Color(0.06, 0.56, 0.88), false, 0.24)
	WorldStreamer.add_torii(root, Vector3(0, 0, 15.5), 1.35, Color(0.82, 0.20, 0.16))
	WorldStreamer.add_label(root, Vector3(0, 7.5, 15.5), "ARLONG PARK GATE", Color(0.32, 0.88, 1.0), 46)
	for pp in [Vector3(-18, 0, 10), Vector3(18, 0, 10), Vector3(-22, 0, -6), Vector3(22, 0, -6)]:
		WorldStreamer.add_palm(root, pp, 5.8)
	solid.append({"x": 0.0, "z": -16.0, "r": 6.0})

static func _build_alabasta(root: Node3D, solid: Array) -> void:
	# Golden desert dunes, Nanohana domed town, Alubarna Palace & lush palm oasis
	WorldStreamer.add_box(root, Vector3(0, -0.2, 0), Vector3(260, 0.4, 260), Color(0.90, 0.76, 0.48))
	WorldStreamer.add_box(root, Vector3(0, 0.01, 4), Vector3(12, 0.05, 66), Color(0.80, 0.66, 0.42))
	var palace := WorldStreamer.make_chunk(root, "AlubarnaPalace", Vector3(0, 0, -24))
	WorldStreamer.add_dome_building(palace, Vector3(0, 0, 0), 8.5, Color(0.94, 0.88, 0.72), Color(0.24, 0.58, 0.86), "ALUBARNA ROYAL PALACE")
	WorldStreamer.add_cyl(palace, Vector3(-12, 7.0, 2), 1.6, 2.0, 14.0, Color(0.92, 0.84, 0.66))
	WorldStreamer.add_cyl(palace, Vector3(12, 7.0, 2), 1.6, 2.0, 14.0, Color(0.92, 0.84, 0.66))
	solid.append({"x": 0.0, "z": -24.0, "r": 9.5})
	# Nanohana domed market buildings
	for dp in [Vector3(-20, 0, 4), Vector3(-20, 0, -8), Vector3(20, 0, -6)]:
		WorldStreamer.add_dome_building(root, dp, 4.2, Color(0.92, 0.82, 0.62), Color(0.76, 0.42, 0.22))
		solid.append({"x": dp.x, "z": dp.z, "r": 4.8})
	# Desert Oasis Pool
	WorldStreamer.add_cyl(root, Vector3(18, -0.05, 14), 7.5, 7.5, 0.25, Color(0.10, 0.72, 0.86), false, 0.92)
	WorldStreamer.add_palm(root, Vector3(25, 0, 12), 5.6)
	WorldStreamer.add_palm(root, Vector3(13, 0, 20), 5.2)

static func _build_enies(root: Node3D, solid: Array) -> void:
	# Judicial Island over the Abyss waterfall + Courthouse + Tower of Law + Bridge of Hesitation
	WorldStreamer.add_box(root, Vector3(0, -6.0, 0), Vector3(300, 0.5, 300), Color(0.05, 0.34, 0.66))
	WorldStreamer.add_box(root, Vector3(0, -0.15, 0), Vector3(76, 0.5, 76), Color(0.84, 0.82, 0.78))
	WorldStreamer.add_box(root, Vector3(0, 0.05, 42), Vector3(10, 0.4, 24), Color(0.76, 0.74, 0.70)) # Bridge of Hesitation
	var tower := WorldStreamer.make_chunk(root, "TowerOfLaw", Vector3(0, 0, -24))
	WorldStreamer.add_box(tower, Vector3(0, 8.5, 0), Vector3(20, 17.0, 14), Color(0.94, 0.94, 0.96))
	WorldStreamer.add_box(tower, Vector3(0, 18.0, 0), Vector3(24, 1.4, 16), Color(0.20, 0.42, 0.78))
	WorldStreamer.add_label(tower, Vector3(0, 21.0, 0), "ENIES LOBBY — TOWER OF LAW", Color(0.75, 0.92, 1.0), 54)
	solid.append({"x": 0.0, "z": -24.0, "r": 11.0})
	# Balanced-scales pillars flanking courtyard
	for px in [-14.0, 14.0]:
		WorldStreamer.add_cyl(root, Vector3(px, 5.0, -4), 1.2, 1.5, 10.0, Color(0.90, 0.90, 0.92))
		WorldStreamer.add_cyl(root, Vector3(px, 5.0, 12), 1.2, 1.5, 10.0, Color(0.90, 0.90, 0.92))

static func _build_sabaody(root: Node3D, solid: Array) -> void:
	# Yarukiman Mangrove Groves + floating resin bubbles + coastal market
	WorldStreamer.add_box(root, Vector3(0, -1.0, 0), Vector3(280, 0.5, 280), Color(0.08, 0.58, 0.84))
	WorldStreamer.add_box(root, Vector3(0, -0.15, 0), Vector3(78, 0.4, 78), Color(0.46, 0.68, 0.36))
	var groves := WorldStreamer.make_chunk(root, "YarukimanGroves", Vector3.ZERO)
	var m_pos: Array = [Vector3(-22, 0, -18), Vector3(22, 0, -18), Vector3(-24, 0, 14), Vector3(24, 0, 14)]
	var m_lbl: Array = ["GROVE 1", "GROVE 13", "GROVE 24", "GROVE 42"]
	for i in range(m_pos.size()):
		var p: Vector3 = m_pos[i]
		WorldStreamer.add_cyl(groves, p + Vector3(0, 9.0, 0), 2.8, 4.2, 18.0, Color(0.44, 0.30, 0.18))
		WorldStreamer.add_sphere(groves, p + Vector3(0, 19.0, 0), 7.5, Color(0.24, 0.66, 0.30))
		WorldStreamer.add_label(groves, p + Vector3(0, 5.5, 4.4), m_lbl[i], Color(1.0, 0.96, 0.72), 46)
		solid.append({"x": p.x, "z": p.z, "r": 4.5})
	# Floating iridescent Yarukiman Bubbles
	for bp in [Vector3(-8, 4.5, -10), Vector3(10, 6.2, -6), Vector3(-12, 5.0, 8), Vector3(14, 7.0, 10), Vector3(0, 8.5, -14)]:
		WorldStreamer.add_sphere(groves, bp, 1.55, Color(0.72, 0.92, 1.0), true, 0.42)
	WorldStreamer.add_house(root, Vector3(0, 0, -20), 9.0, 4.2, 7.0, Color(0.92, 0.82, 0.74), Color(0.78, 0.30, 0.48), "SHAKKY'S RIP-OFF BAR")
	solid.append({"x": 0.0, "z": -20.0, "r": 5.5})

static func _build_marineford(root: Node3D, solid: Array) -> void:
	# Crescent Bay Harbor + Oris Plaza Battlefield + Marine HQ Pagoda Fortress + Scaffold
	WorldStreamer.add_box(root, Vector3(0, -1.0, 0), Vector3(300, 0.5, 300), Color(0.08, 0.38, 0.68))
	WorldStreamer.add_box(root, Vector3(0, -0.15, -4), Vector3(92, 0.45, 72), Color(0.74, 0.74, 0.76))
	# Frozen ice / magma battlefield patches
	WorldStreamer.add_box(root, Vector3(-18, 0.05, 16), Vector3(20, 0.15, 14), Color(0.70, 0.92, 1.0), false, 0.25)
	WorldStreamer.add_box(root, Vector3(18, 0.05, 12), Vector3(16, 0.15, 12), Color(0.96, 0.30, 0.08), true, 0.5)
	var hq := WorldStreamer.make_chunk(root, "MarineHQ", Vector3(0, 0, -28))
	WorldStreamer.add_pagoda(hq, Vector3(0, 0, 0), 4, 22.0, Color(0.94, 0.95, 0.98), Color(0.16, 0.36, 0.72), "MARINEFORD HQ")
	solid.append({"x": 0.0, "z": -28.0, "r": 12.5})
	# Execution Scaffold
	WorldStreamer.add_box(root, Vector3(0, 3.0, -10), Vector3(7.0, 6.0, 6.0), Color(0.48, 0.34, 0.22))
	WorldStreamer.add_label(root, Vector3(0, 7.2, -10), "ORIS PLAZA SCAFFOLD", Color(1.0, 0.42, 0.28), 42)
	solid.append({"x": 0.0, "z": -10.0, "r": 4.2})

static func _build_dressrosa(root: Node3D, solid: Array) -> void:
	# Mediterranean white-and-terracotta city + Corrida Colosseum + Royal Palace spire
	WorldStreamer.add_box(root, Vector3(0, -1.0, 0), Vector3(280, 0.5, 280), Color(0.08, 0.54, 0.88))
	WorldStreamer.add_box(root, Vector3(0, -0.15, 0), Vector3(84, 0.4, 84), Color(0.90, 0.84, 0.74))
	# Corrida Colosseum circular arena landmark
	var col := WorldStreamer.make_chunk(root, "CorridaColosseum", Vector3(0, 0, -20))
	WorldStreamer.add_cyl(col, Vector3(0, 5.5, 0), 15.0, 16.0, 11.0, Color(0.92, 0.84, 0.70))
	WorldStreamer.add_cyl(col, Vector3(0, 11.2, 0), 15.6, 15.6, 0.9, Color(0.80, 0.30, 0.20))
	WorldStreamer.add_label(col, Vector3(0, 14.5, 0), "CORRIDA COLOSSEUM", Color(1.0, 0.86, 0.32), 54)
	solid.append({"x": 0.0, "z": -20.0, "r": 15.0})
	# Sunflower terraces & Mediterranean houses
	WorldStreamer.add_box(root, Vector3(-22, 0.04, 14), Vector3(14, 0.12, 12), Color(0.96, 0.84, 0.14))
	for hp in [Vector3(22, 0, 10), Vector3(22, 0, -6), Vector3(-22, 0, -4)]:
		WorldStreamer.add_house(root, hp, 8.0, 4.5, 6.5, Color(0.96, 0.94, 0.90), Color(0.84, 0.34, 0.22))
		solid.append({"x": hp.x, "z": hp.z, "r": 4.8})

static func _build_wano(root: Node3D, solid: Array) -> void:
	# Flower Capital Japanese streets, red torii gates, cherry blossoms, pagoda castle
	WorldStreamer.add_box(root, Vector3(0, -0.2, 0), Vector3(260, 0.4, 260), Color(0.32, 0.56, 0.28))
	WorldStreamer.add_box(root, Vector3(0, 0.01, 4), Vector3(11, 0.05, 68), Color(0.72, 0.68, 0.62))
	var cap := WorldStreamer.make_chunk(root, "FlowerCapital", Vector3(0, 0, -24))
	WorldStreamer.add_pagoda(cap, Vector3(0, 0, 0), 5, 16.0, Color(0.94, 0.92, 0.86), Color(0.18, 0.26, 0.44), "FLOWER CAPITAL CASTLE")
	solid.append({"x": 0.0, "z": -24.0, "r": 9.5})
	WorldStreamer.add_torii(root, Vector3(0, 0, 16), 1.4, Color(0.86, 0.16, 0.14))
	WorldStreamer.add_torii(root, Vector3(0, 0, 2), 1.2, Color(0.86, 0.16, 0.14))
	for sp in [Vector3(-15, 0, 10), Vector3(15, 0, 10), Vector3(-16, 0, -6), Vector3(16, 0, -6)]:
		WorldStreamer.add_tree(root, sp, Color(1.0, 0.64, 0.78), 5.0)
	for hp in [Vector3(-22, 0, 2), Vector3(22, 0, 2)]:
		WorldStreamer.add_house(root, hp, 8.5, 4.2, 7.0, Color(0.92, 0.88, 0.80), Color(0.24, 0.28, 0.36))
		solid.append({"x": hp.x, "z": hp.z, "r": 5.0})
