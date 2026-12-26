extends SceneTree

const ROOT := "res://assets/worlds/"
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
		_inspect(wid, ROOT + wid + ".glb")
		_inspect(wid + "_Detail", ROOT + wid + "_Detail.glb")
	quit(0)

func _inspect(label: String, path: String) -> void:
	var ps := load(path) as PackedScene
	if ps == null:
		print("FAIL: ", path)
		return
	var inst := ps.instantiate()
	var meshes: Array = []
	_collect(inst, Transform3D.IDENTITY, meshes)
	var has_aabb := false
	var total := AABB()
	var uv_count := 0
	var mats := 0
	for item in meshes:
		var mi: MeshInstance3D = item["mi"]
		var xf: Transform3D = item["xf"]
		var aabb: AABB = xf * mi.mesh.get_aabb()
		if not has_aabb:
			total = aabb; has_aabb = true
		else:
			total = total.merge(aabb)
		for s in range(mi.mesh.get_surface_count()):
			if mi.get_active_material(s) != null:
				mats += 1
			var arrs := mi.mesh.surface_get_arrays(s)
			if arrs.size() > Mesh.ARRAY_TEX_UV and arrs[Mesh.ARRAY_TEX_UV] != null and (arrs[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size() > 0:
				uv_count += 1
	print("%-34s | meshes=%3d | mats=%3d | UVs=%3d | size=(%.1f, %.1f, %.1f) | min=(%.1f,%.1f,%.1f)" % [
		label, meshes.size(), mats, uv_count,
		total.size.x, total.size.y, total.size.z,
		total.position.x, total.position.y, total.position.z
	])
	inst.free()

func _collect(n: Node, parent_xf: Transform3D, out: Array) -> void:
	var xf := parent_xf
	if n is Node3D:
		xf = parent_xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		out.append({"mi": n, "xf": xf})
	for c in n.get_children():
		_collect(c, xf, out)
