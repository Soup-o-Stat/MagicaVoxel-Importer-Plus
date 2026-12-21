const Faces = preload("./Faces.gd")
const VoxelSurfaces = preload("./VoxelSurfaces.gd")
const vox_to_godot = Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP)
const face_meshes = {
	Vector3.UP: Faces.Top,
	Vector3.DOWN: Faces.Bottom,
	Vector3.LEFT: Faces.Left,
	Vector3.RIGHT: Faces.Right,
	Vector3.BACK: Faces.Front,
	Vector3.FORWARD: Faces.Back,
}

func generate(vox, voxel_data: Dictionary, scale: float, snaptoground: bool) -> ArrayMesh:
	var surfaces := VoxelSurfaces.new(vox, false)
	var yoffset := Vector3.ZERO
	if snaptoground and not voxel_data.is_empty():
		var min_z := INF
		for v in voxel_data:
			min_z = minf(min_z, v.z)
		yoffset.y = -min_z * scale

	for voxel in voxel_data:
		var index: int = voxel_data[voxel]
		var surface: SurfaceTool
		for direction in face_meshes:
			if not surfaces.face_is_visible(index, voxel_data.get(voxel + direction, -1)):
				continue
			if surface == null:
				surface = surfaces.surface_for(index)
			surface.set_normal(vox_to_godot * direction)
			for corner in face_meshes[direction]:
				surface.add_vertex(yoffset + vox_to_godot * (corner + voxel) * scale)

	return surfaces.commit()
