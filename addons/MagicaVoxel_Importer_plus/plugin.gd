@tool
extends EditorPlugin

var pluginToMesh
var pluginToMeshLibrary

func _enter_tree():
	pluginToMesh = preload('vox-importer-mesh.gd').new()
	pluginToMeshLibrary = preload('vox-importer-meshLibrary.gd').new()
	add_import_plugin(pluginToMesh)
	add_import_plugin(pluginToMeshLibrary)
	# On first project scan, the editor loads plugins before importing PNGs.
	var icon_path: String = get_script().resource_path.get_base_dir().path_join("framed_mesh_instance.png")
	var icon_image := Image.new()
	icon_image.load_png_from_buffer(FileAccess.get_file_as_bytes(icon_path))
	var icon := ImageTexture.create_from_image(icon_image)
	add_custom_type("FramedMeshInstance", "MeshInstance3D",
			preload("framed_mesh_instance.gd"), icon)

func _exit_tree():
	remove_import_plugin(pluginToMesh)
	remove_import_plugin(pluginToMeshLibrary)
	pluginToMesh = null
	pluginToMeshLibrary = null
	remove_custom_type("FramedMeshInstance")

func _get_priority() -> float:
	return 1.0
