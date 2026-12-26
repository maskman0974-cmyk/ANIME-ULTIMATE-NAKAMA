extends SceneTree

const ROOT := "res://assets/worlds/anu_v2/"
const WORLDS := [
	"Nexus_Hub",
	"Land_of_Waves",
	"Arlong_Park",
	"West_City",
	"Foosha_Village",
	"Alabasta_Desert_City",
	"Namek_Landscape",
	"Baratie_Floating_Restaurant",
]

func _initialize() -> void:
	for wid in WORLDS:
		var path: String = ROOT + wid + ".glb"
		if not ResourceLoader.exists(path):
			print("MISSING: ", path)
			continue
		var ps := load(path) as PackedScene
		if ps == null:
			print("LOAD FAIL: ", path)
			continue
		var inst := ps.instantiate()
		var meshes: Array = []
		_collect_meshes(inst, Transform3D.IDENTITY, meshes)
		var has_aabb := false
		var total_aabb := AABB()
		var ground_candidates: Array = []
		var mat_count := 0
		var missing_mat := 0
		for item in meshes:
			var mi: MeshInstance3D = item["mi"]
			var xf: Transform3D = item["xf"]
			var aabb: AABB = xf * mi.mesh.get_aabb()
			if not has_aabb:
				total_aabb = aabb
				has_aabb = true
			else:
				total_aabb = total_aabb.merge(aabb)
			var sc: int = mi.mesh.get_surface_count()
			for s in range(sc):
				var mat: Material = mi.get_active_material(s)
				if mat != null:
					mat_count += 1
				else:
					missing_mat += 1
			if aabb.size.x > 18.0 and aabb.size.z > 18.0 and aabb.size.y < 3.0:
				ground_candidates.append("%s (y=%.3f..%.3f, size=%.1fx%.2fx%.1f)" % [mi.name, aabb.position.y, aabb.end.y, aabb.size.x, aabb.size.y, aabb.size.z])
		print("=== %s ===" % wid)
		print("  Meshes: %d | Materials: %d (missing: %d)" % [meshes.size(), mat_count, missing_mat])
		print("  AABB min=%s max=%s size=%s" % [total_aabb.position, total_aabb.end, total_aabb.size])
		print("  Ground/Flat slabs (%d): %s" % [ground_candidates.size(), ", ".join(ground_candidates)])
		var sample_names: Array = []
		for i in range(mini(12, meshes.size())):
			sample_names.append(meshes[i]["mi"].name)
		print("  Sample objects: %s" % ", ".join(sample_names))
		inst.free()
	quit(0)

func _collect_meshes(n: Node, parent_xf: Transform3D, out: Array) -> void:
	var xf := parent_xf
	if n is Node3D:
		xf = parent_xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		out.append({"mi": n, "xf": xf})
	for c in n.get_children():
		_collect_meshes(c, xf, out)
