const VoxData = preload("./VoxFormat/VoxData.gd")
const VoxMaterial = preload("./VoxFormat/VoxMaterial.gd")

var vox: VoxData
var merge_diffuse: bool
var surfaces := {}
var transparent := {}
var diffuse := VoxMaterial.new()

func _init(data: VoxData, batch_diffuse: bool):
	vox = data
	merge_diffuse = batch_diffuse
	for index in vox.materials:
		if vox.materials[index].opacity < 1.0:
			transparent[index] = true

func face_is_visible(index: int, neighbor: int) -> bool:
	# Keep the opaque face behind glass, but omit internal faces of a glass volume.
	return neighbor == -1 or (transparent.has(neighbor) and not transparent.has(index))

func surface_for(index: int) -> SurfaceTool:
	var entry: VoxMaterial = vox.materials.get(index, diffuse)
	var color: Color = vox.colors[index]
	# Greedy meshes can share one diffuse draw call. Other materials need their
	# own surface even when two palette entries have identical RGB values.
	var key := -1 if merge_diffuse and entry.type == "_diffuse" else index
	if not surfaces.has(key):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(entry.get_material(color))
		surfaces[key] = surface
	var result: SurfaceTool = surfaces[key]
	result.set_color(color)
	return result

func commit() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for key in surfaces:
		var surface: SurfaceTool = surfaces[key]
		surface.index()
		surface.commit(mesh)
		mesh.surface_set_name(mesh.get_surface_count() - 1, "Diffuse" if key == -1 else str(key))
	return mesh
