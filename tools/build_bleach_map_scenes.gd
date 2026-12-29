extends SceneTree
# ==============================================================================
# ANU — BLEACH 4-WORLD SCENE ASSEMBLER (EXPORT-SAFE TOP-LEVEL WorldColliders)
# Builds production Godot 4.3 .tscn scenes for:
#   - Karakura_Town.tscn
#   - Seireitei.tscn
#   - Hueco_Mundo.tscn
#   - Ichigo_Inner_World.tscn
# Uses top-level WorldColliders (never nested inside instanced .glb sub-scene),
# mobile-safe GLES3 Filmic lighting (shadow <= 65m), 4 WorldBorders,
# PlayerSpawn, PortalMarkers, and baked NavigationRegion3D.
# ==============================================================================

const BLEACH_MAPS := [
	{
		"name": "Karakura_Town",
		"glb": "res://assets/worlds/anu_story_maps/Karakura_Town.glb",
		"out": "res://assets/worlds/anu_story_maps/scenes/Karakura_Town.tscn",
		"spawn": Vector3(0.0, 0.2, 54.0),
		"sky_top": Color(0.16, 0.36, 0.72),
		"sky_hor": Color(0.92, 0.68, 0.46),
		"sun_col": Color(1.0, 0.90, 0.76),
		"sun_energy": 0.96,
		"ambient": 0.46,
		"fog_col": Color(0.84, 0.72, 0.60),
		"portals": [Vector3(24.0, 0.4, 18.0), Vector3(-24.0, 0.4, 18.0)],
	},
	{
		"name": "Seireitei",
		"glb": "res://assets/worlds/anu_story_maps/Seireitei.glb",
		"out": "res://assets/worlds/anu_story_maps/scenes/Seireitei.tscn",
		"spawn": Vector3(0.0, 0.2, 58.0),
		"sky_top": Color(0.18, 0.48, 0.88),
		"sky_hor": Color(0.88, 0.93, 0.98),
		"sun_col": Color(1.0, 0.96, 0.90),
		"sun_energy": 0.94,
		"ambient": 0.48,
		"fog_col": Color(0.82, 0.88, 0.94),
		"portals": [Vector3(24.0, 0.4, 18.0), Vector3(-24.0, 0.4, 18.0)],
	},
	{
		"name": "Hueco_Mundo",
		"glb": "res://assets/worlds/anu_story_maps/Hueco_Mundo.glb",
		"out": "res://assets/worlds/anu_story_maps/scenes/Hueco_Mundo.tscn",
		"spawn": Vector3(0.0, 0.2, 54.0),
		"sky_top": Color(0.05, 0.07, 0.14),
		"sky_hor": Color(0.24, 0.30, 0.42),
		"sun_col": Color(0.82, 0.88, 1.0),
		"sun_energy": 0.88,
		"ambient": 0.42,
		"fog_col": Color(0.18, 0.22, 0.32),
		"portals": [Vector3(24.0, 0.4, 18.0), Vector3(-24.0, 0.4, 18.0)],
	},
	{
		"name": "Ichigo_Inner_World",
		"glb": "res://assets/worlds/anu_story_maps/Ichigo_Inner_World.glb",
		"out": "res://assets/worlds/anu_story_maps/scenes/Ichigo_Inner_World.tscn",
		"spawn": Vector3(0.0, 0.2, 54.0),
		"sky_top": Color(0.14, 0.38, 0.74),
		"sky_hor": Color(0.70, 0.84, 0.96),
		"sun_col": Color(0.88, 0.94, 1.0),
		"sun_energy": 0.92,
		"ambient": 0.50,
		"fog_col": Color(0.62, 0.76, 0.90),
		"portals": [Vector3(-22.0, 0.4, 20.0), Vector3(22.0, 0.4, 20.0)],
	},
]

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/worlds/anu_story_maps/scenes"))
	for cfg in BLEACH_MAPS:
		var scene := Node3D.new()
		scene.name = cfg["name"]
		root.add_child(scene)

		# 1. Environment & GLES3 Mobile-Safe Lighting
		var we := WorldEnvironment.new()
		we.name = "WorldEnvironment"
		var env := Environment.new()
		var sky := Sky.new()
		var smat := ProceduralSkyMaterial.new()
		smat.sky_top_color = cfg["sky_top"]
		smat.sky_horizon_color = cfg["sky_hor"]
		smat.ground_horizon_color = cfg["sky_hor"]
		smat.ground_bottom_color = cfg["sky_top"].darkened(0.45)
		sky.sky_material = smat
		env.background_mode = Environment.BG_SKY
		env.sky = sky
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.ambient_light_energy = float(cfg["ambient"])
		env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		env.tonemap_exposure = 0.86
		env.tonemap_white = 2.6
		env.fog_enabled = true
		env.fog_light_color = cfg["fog_col"]
		env.fog_density = 0.0028
		we.environment = env
		scene.add_child(we)
		we.owner = scene

		var sun := DirectionalLight3D.new()
		sun.name = "KeyLight"
		sun.rotation_degrees = Vector3(-42.0, 32.0, 0.0)
		sun.light_color = cfg["sun_col"]
		sun.light_energy = float(cfg["sun_energy"])
		sun.shadow_enabled = true
		sun.directional_shadow_max_distance = 58.0
		scene.add_child(sun)
		sun.owner = scene

		# 2. Instanced WorldBase GLB
		var glb_ps := load(cfg["glb"]) as PackedScene
		var wb := glb_ps.instantiate() as Node3D
		wb.name = "WorldBase"
		scene.add_child(wb)
		wb.owner = scene

		# 3. Top-Level Export-Safe WorldColliders (owned directly by root scene!)
		var wc := Node3D.new()
		wc.name = "WorldColliders"
		scene.add_child(wc)
		wc.owner = scene

		var col_count := 0
		var tris := 0
		var stack: Array = [wb]
		while not stack.is_empty():
			var cur = stack.pop_back()
			if cur is MeshInstance3D and (cur as MeshInstance3D).mesh != null:
				var mi := cur as MeshInstance3D
				var sh := mi.mesh.create_trimesh_shape()
				if sh != null and sh.get_faces().size() >= 3:
					var sb := StaticBody3D.new()
					sb.name = "Col_%02d" % col_count
					sb.collision_layer = 1
					sb.collision_mask = 1
					wc.add_child(sb)
					sb.owner = scene
					sb.global_transform = mi.global_transform
					var cs := CollisionShape3D.new()
					cs.name = "Shape"
					cs.shape = sh
					sb.add_child(cs)
					cs.owner = scene
					col_count += 1
					tris += sh.get_faces().size() / 3
			for ch in cur.get_children():
				stack.append(ch)

		# 4. Four WorldBorders
		var borders := Node3D.new()
		borders.name = "WorldBorders"
		scene.add_child(borders)
		borders.owner = scene
		var bdefs := [
			["NorthBorder", Vector3(0, 8, -82), Vector3(170, 20, 4)],
			["SouthBorder", Vector3(0, 8,  82), Vector3(170, 20, 4)],
			["WestBorder",  Vector3(-82, 8, 0), Vector3(4, 20, 170)],
			["EastBorder",  Vector3( 82, 8, 0), Vector3(4, 20, 170)],
		]
		for bd in bdefs:
			var bsb := StaticBody3D.new()
			bsb.name = bd[0]
			bsb.position = bd[1]
			borders.add_child(bsb)
			bsb.owner = scene
			var bcs := CollisionShape3D.new()
			bcs.name = "Shape"
			var box := BoxShape3D.new()
			box.size = bd[2]
			bcs.shape = box
			bsb.add_child(bcs)
			bcs.owner = scene

		# 5. PlayerSpawn & PortalMarkers
		var sp := Marker3D.new()
		sp.name = "PlayerSpawn"
		sp.position = cfg["spawn"]
		scene.add_child(sp)
		sp.owner = scene

		var pm := Node3D.new()
		pm.name = "PortalMarkers"
		scene.add_child(pm)
		pm.owner = scene
		for pi in range(cfg["portals"].size()):
			var m := Marker3D.new()
			m.name = "Portal_%d" % (pi + 1)
			m.position = cfg["portals"][pi]
			pm.add_child(m)
			m.owner = scene

		# 6. Baked NavigationRegion3D from WorldColliders
		var nav := NavigationRegion3D.new()
		nav.name = "NavigationRegion3D"
		var nm := NavigationMesh.new()
		nm.agent_radius = 0.55
		nm.agent_height = 1.85
		nm.agent_max_climb = 0.65
		nm.agent_max_slope = 48.0
		nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
		var src := NavigationMeshSourceGeometryData3D.new()
		NavigationServer3D.parse_source_geometry_data(nm, src, wc)
		NavigationServer3D.bake_from_source_geometry_data(nm, src)
		nav.navigation_mesh = nm
		scene.add_child(nav)
		nav.owner = scene

		var ps := PackedScene.new()
		ps.pack(scene)
		var err := ResourceSaver.save(ps, cfg["out"])
		print("[BLEACH SCENE OK] %-20s | cols=%d tris=%d nav_polys=%d err=%d" % [
			cfg["name"], col_count, tris, nm.get_polygon_count(), err])
		scene.queue_free()
		await process_frame
	quit(0)
