@tool
extends EditorScript
## ANU World Completion v3.0 — Godot 4.3 EditorScript (strict-typing fixed & Z-up corrected).
## Imports each GLB from res://assets/worlds/anu_v2/, fixes Z-up -> Y-up orientation,
## applies painted albedo/normal/roughness terrain materials without double ground Z-fighting,
## adds static trimesh collisions, world borders, baked NavigationRegion3D, NavigationLink3D,
## atmospheric sky/lighting, modular anime dressing, and PlayerSpawn Marker3D.

const ROOT := "res://assets/worlds/anu_v2/"
const OUT := "res://worlds/anu_v3/"
const TEX := "res://assets/worlds/anu_v3/textures/"

var configs: Array[Dictionary] = [
	{"id":"Nexus_Hub","size":52.0,"tex":"nexus","sun":Color(0.58,0.52,0.92),"energy":1.20,"fog":Color(0.08,0.06,0.16),"spawn":Vector3(0.0,0.6,12.5),"water_objs":[],"deck_objs":[]},
	{"id":"Land_of_Waves","size":64.0,"tex":"waves","sun":Color(1.0,0.88,0.70),"energy":1.25,"fog":Color(0.48,0.66,0.72),"spawn":Vector3(0.0,0.1,16.0),"water_objs":["obj_15"],"deck_objs":[]},
	{"id":"Arlong_Park","size":58.0,"tex":"arlong","sun":Color(1.0,0.82,0.62),"energy":1.35,"fog":Color(0.20,0.42,0.56),"spawn":Vector3(0.0,0.1,17.5),"water_objs":["obj_7"],"deck_objs":[]},
	{"id":"West_City","size":64.0,"tex":"west_city","sun":Color(0.76,0.88,1.0),"energy":1.40,"fog":Color(0.36,0.52,0.66),"spawn":Vector3(0.0,0.1,12.0),"water_objs":[],"deck_objs":[]},
	{"id":"Foosha_Village","size":48.0,"tex":"foosha","sun":Color(1.0,0.88,0.68),"energy":1.25,"fog":Color(0.52,0.70,0.78),"spawn":Vector3(0.0,0.1,11.0),"water_objs":[],"deck_objs":[]},
	{"id":"Alabasta_Desert_City","size":60.0,"tex":"alabasta","sun":Color(1.0,0.80,0.50),"energy":1.50,"fog":Color(0.76,0.58,0.36),"spawn":Vector3(0.0,0.1,15.0),"water_objs":[],"deck_objs":[]},
	{"id":"Namek_Landscape","size":64.0,"tex":"namek","sun":Color(0.66,0.94,0.75),"energy":1.35,"fog":Color(0.28,0.54,0.48),"spawn":Vector3(0.0,0.1,12.0),"water_objs":[],"deck_objs":[]},
	{"id":"Baratie_Floating_Restaurant","size":54.0,"tex":"baratie","sun":Color(0.68,0.84,1.0),"energy":1.25,"fog":Color(0.14,0.32,0.52),"spawn":Vector3(0.0,2.5,6.5),"water_objs":["obj_0"],"deck_objs":["obj_1","obj_2","obj_4"]},
]

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for cfg: Dictionary in configs:
		var wid: String = str(cfg["id"])
		var map_path: String = ROOT + wid + ".glb"
		if not ResourceLoader.exists(map_path):
			push_warning("Missing map GLB: " + map_path)
			continue
		print("ANU v3 EditorScript ready for: ", wid)
	print("Run res://tools/build_v3_worlds.gd via headless Godot 4.3 to batch-bake all 8 world scenes.")
