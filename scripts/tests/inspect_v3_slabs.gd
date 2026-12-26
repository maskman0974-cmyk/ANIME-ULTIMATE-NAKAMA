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
	var rot_xf := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-90.0)), Vector3.ZERO)
	for wid in WORLDS:
		var ps := load(ROOT + wid + ".glb") as PackedScene
		var inst := ps.instantiate()
		var meshes: Array = []
		_collect_meshes(inst, rot_xf, meshes)
		print("=== %s (rotated -90 X -> Y-up) ===" % wid)
		var slabs: Array = []
		var center_obstacles: Array = []
		for item in meshes:
			var mi: MeshInstance3D = item["mi"]
			var xf: Transform3D = item["xf"]
			var aabb: AABB = xf * mi.mesh.get_aabb()
			if aabb.size.x > 16.0 and aabb.size.z > 16.0 and aabb.size.y < 3.0:
				var col_str := ""
				var mat := mi.get_active_material(0)
				if mat is BaseMaterial3D:
					col_str = " col=%s" % str((mat as BaseMaterial3D).albedo_color)
				slabs.append("%s y=[%.2f..%.2f] sz=(%.1f,%.2f,%.1f)%s" % [mi.name, aabb.position.y, aabb.end.y, aabb.size.x, aabb.size.y, aabb.size.z, col_str])
			# Check if anything tall blocks (0, 0) spawn
			if aabb.position.x < 1.5 and aabb.end.x > -1.5 and aabb.position.z < 1.5 and aabb.end.z > -1.5 and aabb.end.y > 0.35:
				center_obstacles.append("%s y=[%.2f..%.2f]" % [mi.name, aabb.position.y, aabb.end.y])
		print("  Horizontal slabs (%d):" % slabs.size())
		for s in slabs:
			print("    - ", s)
		print("  Near (0,0) above y=0.35: ", ", ".join(center_obstacles))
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
