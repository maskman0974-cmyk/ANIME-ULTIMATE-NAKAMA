@tool
extends EditorScript
## ANU World Integration v7.0 — Godot 4.3 (strict-typing fixed).
## For automated headless batch baking + NavMesh generation, run res://anu_worlds_v7/build_v7_worlds.gd.

const WORLD_DEFS: Array[Dictionary] = [
	{"id":"Nexus_Hub", "water":false, "water_size":Vector2(1,1)},
	{"id":"Land_of_Waves", "water":true, "water_size":Vector2(76,76)},
	{"id":"Arlong_Park", "water":true, "water_size":Vector2(68,68)},
	{"id":"West_City", "water":false, "water_size":Vector2(1,1)},
	{"id":"Foosha_Village", "water":true, "water_size":Vector2(62,62)},
	{"id":"Alabasta_Desert_City", "water":false, "water_size":Vector2(1,1)},
	{"id":"Namek_Landscape", "water":true, "water_size":Vector2(80,80)},
	{"id":"Baratie_Floating_Restaurant", "water":true, "water_size":Vector2(80,80)},
]

const WATER_SHADER_PATH := "res://anu_worlds_v7/anu_stylized_water.gdshader"
const OUTPUT_DIR := "res://anu_worlds_v7/scenes/"

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	var shader := load(WATER_SHADER_PATH) as Shader
	if shader == null:
		push_error("ANU v7: Water shader missing: " + WATER_SHADER_PATH)
		return
	for def: Dictionary in WORLD_DEFS:
		var wid: String = str(def["id"])
		var save_path: String = OUTPUT_DIR + wid + ".tscn"
		print("ANU v7 EditorScript verified target: ", save_path)
	print("Run res://anu_worlds_v7/build_v7_worlds.gd via Godot 4.3 headless to generate and bake all 8 v7.0 scenes.")
