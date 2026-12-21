# Run from the project root with godot --headless --script res://addons/MagicaVoxel_Importer_with_Extensions/tests/materials.gd
extends SceneTree

const Greedy = preload("../GreedyMeshGenerator.gd")
const Culled = preload("../CulledMeshGenerator.gd")
const VoxData = preload("../VoxFormat/VoxData.gd")
const VoxMaterial = preload("../VoxFormat/VoxMaterial.gd")

func _init():
	# A failed assertion stops this function before the success exit code is set.
	quit(1)
	var vox := VoxData.new()
	var color := Color8(255, 75, 20)
	# Slot 0 has no MATL chunk. Slot 1 uses the same RGB but must glow independently.
	vox.colors = [color, color, Color.BLUE, Color.GRAY, Color.GREEN, Color.WHITE]
	vox.materials = {
		1: VoxMaterial.new({"_type": "_emit", "_emit": "1", "_flux": "4", "_ldr": "0"}),
		2: VoxMaterial.new({"_type": "_glass", "_trans": "0.75", "_ri": "1.5"}),
		3: VoxMaterial.new({"_type": "_metal", "_metal": "0.8", "_rough": "0.2", "_sp": "1.6"}),
		4: VoxMaterial.new({"_type": "_blend", "_metal": "0.3", "_trans": "0.4"}),
		5: VoxMaterial.new({"_type": "_media", "_d": "0.05"}),
	}
	var row := [0, 1, 2, 2, 3, 4, 5]
	var voxels := {}
	for i in row.size():
		voxels[Vector3(i, 0, 0)] = row[i]

	for generator in [Greedy.new(), Culled.new()]:
		var mesh: ArrayMesh = generator.generate(vox, voxels, 1.0, false)
		assert(mesh.get_surface_count() == 6)
		var diffuse := mesh.surface_find_by_name("Diffuse" if generator is Greedy else "0")
		assert(not mesh.surface_get_material(diffuse).emission_enabled)
		var light := mesh.surface_find_by_name("1")
		var emit := mesh.surface_get_material(light) as StandardMaterial3D
		assert(emit.emission_enabled and emit.emission.is_equal_approx(color))
		assert(emit.emission_energy_multiplier > 1.0)
		assert(emit.albedo_color.is_equal_approx(color) and not emit.vertex_color_use_as_albedo)
		# Only the face against the opaque voxel is hidden. Keep the one behind glass.
		assert(mesh.surface_get_array_index_len(light) == 30)
		var glass := mesh.surface_find_by_name("2")
		assert(mesh.surface_get_array_index_len(glass) == (24 if generator is Greedy else 48))
		var pane := mesh.surface_get_material(glass) as StandardMaterial3D
		assert(pane.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and pane.refraction_enabled)
		assert(is_equal_approx(pane.albedo_color.a, 0.25))
		var metal := mesh.surface_get_material(mesh.surface_find_by_name("3")) as StandardMaterial3D
		assert(is_equal_approx(metal.metallic, 0.8) and is_equal_approx(metal.roughness, 0.2))
		assert(is_equal_approx(metal.metallic_specular, 0.6))
		var blend := mesh.surface_get_material(mesh.surface_find_by_name("4")) as StandardMaterial3D
		assert(is_equal_approx(blend.metallic, 0.3) and is_equal_approx(blend.albedo_color.a, 0.6))
		var cloud := mesh.surface_get_material(mesh.surface_find_by_name("5")) as StandardMaterial3D
		assert(is_equal_approx(cloud.albedo_color.a, 0.5))

	var legacy := VoxMaterial.new({"_type": "_emit", "_weight": "0.5", "_flux": "0"})
	assert(is_equal_approx(legacy.get_material(color).emission_energy_multiplier, 0.5))
	var ldr := VoxMaterial.new({"_type": "_emit", "_emit": "1", "_flux": "4", "_ldr": "1"})
	assert(is_equal_approx(ldr.get_material(color).emission_energy_multiplier, 1.0))
	var scaled := VoxMaterial.new({"_type": "_emit", "_emit": "0.5", "_flux": "2"}, 4.0)
	var unscaled := VoxMaterial.new(scaled.properties).get_material(color)
	assert(is_equal_approx(scaled.get_material(color).emission_energy_multiplier, 4.0 * unscaled.emission_energy_multiplier))
	assert(not VoxMaterial.new({"_type": "_emit", "_emit": "1"}, 0.0).get_material(color).emission_enabled)
	assert(not VoxMaterial.new({"_type": "_emit", "_flux": "2"}).get_material(color).emission_enabled)
	assert(is_zero_approx(VoxMaterial.new({"_type": "_metal"}).get_material(color).metallic))

	# Mid-power orange lamp with a high LDR share and grey metal trim.
	var bulb := VoxMaterial.new({"_type": "_emit", "_emit": "0.365114", "_flux": "2", "_ldr": "0.599221"})
	var orange := bulb.get_material(Color8(204, 102, 51))
	assert(orange.emission.srgb_to_linear().r * orange.emission_energy_multiplier > 1.0)
	var trim := VoxMaterial.new({"_type": "_metal", "_metal": "1", "_rough": "0.629755", "_sp": "2"})
	var grey := trim.get_material(Color8(119, 119, 119))
	assert(grey.resource_name == "Metal #777777" and not grey.vertex_color_use_as_albedo)
	assert(is_equal_approx(grey.metallic, 1.0) and is_equal_approx(grey.roughness, 0.629755))
	assert(is_equal_approx(grey.albedo_color.srgb_to_linear().r, 119.0 / 255.0))
	print("Material tests passed")
	quit(0)
