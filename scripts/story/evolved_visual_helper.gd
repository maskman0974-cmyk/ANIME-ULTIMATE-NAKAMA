extends Node3D

# ==============================================================================
# Runtime helper attached to evolved character .tscn variants.
# Preserves 100% of base Skeleton3D / animations while applying evolved material
# overrides (e.g., Golden Frieza metallic gold bio-armor) and subtle halo spin.
# ==============================================================================

@export var apply_golden_frieza := false

func _ready() -> void:
	if apply_golden_frieza:
		var gold := StandardMaterial3D.new()
		gold.albedo_color = Color(1.0, 0.82, 0.18)
		gold.metallic = 0.86
		gold.roughness = 0.22
		gold.emission_enabled = true
		gold.emission = Color(1.0, 0.78, 0.12)
		gold.emission_energy_multiplier = 0.28
		_override_pale_surfaces(self, gold)

func _override_pale_surfaces(node: Node, gold_mat: Material) -> void:
	if node is MeshInstance3D and node.mesh != null and not node.name.begins_with("Evo"):
		var sc: int = node.mesh.get_surface_count()
		for i in range(sc):
			var sm = node.mesh.surface_get_material(i)
			if sm is StandardMaterial3D:
				var c: Color = sm.albedo_color
				if c.r > 0.75 and c.g > 0.75 and c.b > 0.75:
					node.set_surface_override_material(i, gold_mat)
	for ch in node.get_children():
		_override_pale_surfaces(ch, gold_mat)
