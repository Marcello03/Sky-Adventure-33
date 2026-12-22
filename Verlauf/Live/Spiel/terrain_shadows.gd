extends RefCounted

# Only static terrain casts through these local batches. Blocks retain their
# individual visuals and physics. Rebuild once after a burst of neighbour edits.
const VOXEL := preload("res://voxel_mesh.gd")
var sections := {}
var dirty := {}
var casters := {}
var forms := {}

func update(world: Node3D, cell: Vector3i, mask: int, faces: Array[Vector3i]) -> void:
	var key := Vector3i(cell.x >> 3, cell.y >> 3, cell.z >> 3)
	if mask == 0:
		if not sections.has(key) or not sections[key].erase(cell):
			return
	else:
		if not sections.has(key):
			sections[key] = {}
		if sections[key].get(cell) == mask:
			return
		if not forms.has(mask):
			forms[mask] = VOXEL.build(faces, null, Vector3.ONE, VOXEL.RADIUS, 2).surface_get_arrays(0)
		sections[key][cell] = mask
	if dirty.is_empty():
		_flush.call_deferred(world)
	dirty[key] = true

func _flush(world: Node3D) -> void:
	if not is_instance_valid(world) or world.is_queued_for_deletion():
		return
	for key: Vector3i in dirty:
		var cells: Dictionary = sections[key]
		if cells.is_empty():
			if casters.has(key):
				casters[key].queue_free()
				casters.erase(key)
			sections.erase(key)
			continue
		var points := PackedVector3Array()
		var indices := PackedInt32Array()
		for cell: Vector3i in cells:
			var form: Array = forms[cells[cell]]
			var base := points.size()
			var offset := Vector3(cell)
			for point: Vector3 in form[Mesh.ARRAY_VERTEX]:
				points.append(point + offset)
			for index: int in form[Mesh.ARRAY_INDEX]:
				indices.append(base + index)
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_INDEX] = indices
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if not casters.has(key):
			var caster := MeshInstance3D.new()
			caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			world.add_child(caster)
			casters[key] = caster
		casters[key].mesh = mesh
	dirty.clear()
