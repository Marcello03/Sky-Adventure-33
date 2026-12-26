extends RefCounted

# Local to the home island. Keep the actual block, its children, physics and
# save identity intact. Only the base mesh is drawn through the chunk.
var pending := false
var bins := {}
var membership := {}
var dirty := {}

func detach(cell: Vector3i) -> void:
	if not membership.has(cell): return
	var key: Array = membership[cell]
	var bin: Dictionary = bins[key]
	var visual = bin.cells[cell]
	if is_instance_valid(visual): visual.layers = 1
	bin.cells.erase(cell)
	membership.erase(cell)
	dirty[key] = true

func track(cell: Vector3i, visual: MeshInstance3D) -> void:
	if visual.has_node("Fracture"): return
	var key := [Vector3i(cell.x >> 4,cell.y >> 4,cell.z >> 4),visual.mesh,visual.material_override]
	if membership.get(cell) == key and bins[key].cells[cell] == visual: return
	detach(cell)
	if not bins.has(key): bins[key] = {"cells":{}, "node":null}
	bins[key].cells[cell] = visual
	membership[cell] = key
	dirty[key] = true

func flush(world: Node3D) -> void:
	for key in dirty:
		var bin: Dictionary = bins[key]
		var cells: Dictionary = bin.cells
		var node: MultiMeshInstance3D = bin.node
		if cells.size() < 3:
			if node:
				node.free()
				bin.node = null
				for v in cells.values(): v.layers = 1
			if cells.is_empty(): bins.erase(key)
			continue
		if not node:
			node = MultiMeshInstance3D.new()
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.material_override = key[2]
			node.multimesh = MultiMesh.new()
			node.multimesh.transform_format = MultiMesh.TRANSFORM_3D
			node.multimesh.mesh = key[1]
			world.add_child(node)
			bin.node = node
		var batch := node.multimesh
		batch.instance_count = cells.size()
		var index := 0
		for p: Vector3i in cells:
			batch.set_instance_transform(index,Transform3D(Basis.IDENTITY,Vector3(p)))
			cells[p].layers = 0
			index += 1
	dirty.clear()
