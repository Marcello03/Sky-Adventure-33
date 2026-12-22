extends RefCounted

# This adapter observes refreshed game cells. Trees keep their custom visuals.
var game
var bounds:Rect2i
var groups:={}
var slots:={}
var tiles:={}
var faces:={}
var originals:={}
var width:int
var writes:=0

func _init(scene, area:Rect2i, tile_size:int):
	game=scene
	bounds=area
	width=tile_size

func load_cells(cells:Array):
	var dirty:={}
	for p in cells: sync_cell(p,dirty)
	for tile in dirty: flush(tile)

func edit(changes:Array):
	var cells:={}
	for p in changes:
		cells[p]=true
		for side in game.SIDES:cells[p+side]=true
	var dirty:={}
	writes=0
	for p in cells:sync_cell(p,dirty)
	for tile in dirty:flush(tile)
	return dirty.size()

func chunk(p:Vector3i)->Vector2i:
	return Vector2i(floori((p.x-bounds.position.x)/16.0),floori((p.z-bounds.position.y)/16.0))

func sync_cell(p:Vector3i,dirty:Dictionary):
	if not bounds.has_point(Vector2i(p.x,p.z)):return
	var tile:=Vector3i(floori(float(p.x-bounds.position.x)/width),floori(float(p.y)/width),floori(float(p.z-bounds.position.y)/width))
	var body=game.blocks.get(p)
	var key=null
	var mask:=0
	if body!=null and game._occludes_face(p):
		var vis=body.get_node("Visual")
		if not originals.has(p) or originals[p][0]!=body.get_instance_id():
			originals[p]=[body.get_instance_id(),body.collision_layer,vis.layers]
		body.collision_layer=0
		vis.layers=0
		if vis.mesh:
			key=[chunk(p),vis.mesh,vis.material_override]
			for i in game.SIDES.size():
				if not game._occludes_face(p+game.SIDES[i]):mask|=1<<i
	else:
		originals.erase(p)
	if slots.has(p) and slots[p][0]!=key:remove_slot(p)
	if key!=null and not slots.has(p):insert_slot(p,key)
	if not faces.has(tile):faces[tile]={}
	var bucket:Dictionary=faces[tile]
	if bucket.has(p) and bucket[p][0]==mask:return
	if mask==0:
		if not bucket.erase(p):
			if bucket.is_empty():faces.erase(tile)
			return
	else:
		var verts:=PackedVector3Array()
		for i in game.SIDES.size():
			if not (mask & (1<<i)):continue
			var n:=Vector3(game.SIDES[i])
			var a:Vector3=(Vector3.RIGHT if n.y else Vector3.UP)*.5
			var b:=a.cross(n)
			var c:=Vector3(p)+n*.5
			for v in [c-a-b,c+a-b,c+a+b,c-a-b,c+a+b,c-a+b]:verts.append(v)
		bucket[p]=[mask,verts]
	dirty[tile]=true

func flush(tile:Vector3i):
	var bucket:Dictionary=faces[tile]
	if bucket.is_empty():
		faces.erase(tile)
		if tiles.has(tile):
			tiles[tile].free()
			tiles.erase(tile)
		return
	var verts:=PackedVector3Array()
	for item in bucket.values():verts.append_array(item[1])
	if not tiles.has(tile):
		var body:=StaticBody3D.new()
		body.collision_layer=1|(1<<15)
		body.set_meta("delta_tile",true)
		var col:=CollisionShape3D.new()
		col.shape=ConcavePolygonShape3D.new()
		body.add_child(col)
		game.add_child(body)
		tiles[tile]=body
	tiles[tile].get_child(0).shape.set_faces(verts)

func write(mm:MultiMesh,index:int,p:Vector3i):
	mm.set_instance_transform(index,slots[p][2])
	writes+=1

func insert_slot(p:Vector3i,key:Array):
	if not groups.has(key):
		var node:=MultiMeshInstance3D.new()
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=key[1]
		node.material_override=key[2]
		node.multimesh=mm
		game.add_child(node)
		groups[key]=[node,[]]
	var group:Array=groups[key]
	var list:Array=group[1]
	var mesh:MultiMesh=group[0].multimesh
	if list.size()==mesh.instance_count:
		mesh.instance_count=maxi(4,list.size()*2)
		for i in list.size():write(mesh,i,list[i])
	slots[p]=[key,list.size(),game.blocks[p].transform*game.blocks[p].get_node("Visual").transform]
	write(mesh,list.size(),p)
	list.append(p)
	mesh.visible_instance_count=list.size()

func remove_slot(p:Vector3i):
	var entry:Array=slots[p]
	var group:Array=groups[entry[0]]
	var list:Array=group[1]
	var last:Vector3i=list.pop_back()
	slots.erase(p)
	if list.is_empty():
		group[0].free()
		groups.erase(entry[0])
		return
	var mesh:MultiMesh=group[0].multimesh
	if last!=p:
		list[entry[1]]=last
		slots[last][1]=entry[1]
		write(mesh,entry[1],last)
	mesh.visible_instance_count=list.size()

func unload():
	for group in groups.values():group[0].free()
	for body in tiles.values():body.free()
	for p in originals:
		var body=game.blocks.get(p)
		if body!=null and body.get_instance_id()==originals[p][0]:
			body.collision_layer=originals[p][1]
			body.get_node("Visual").layers=originals[p][2]
	for index in [groups,slots,tiles,faces,originals]:index.clear()

func resolve(hit:Dictionary)->Dictionary:
	if hit.is_empty() or not hit.collider.has_meta("delta_tile"):return hit
	# Block centres use integral coordinates. Bias towards the struck solid.
	var p:=Vector3i(Vector3(hit.position-hit.normal*.002).round())
	if not game.blocks.has(p):return {}
	var body=game.blocks[p]
	hit.collider=body
	hit.collider_id=body.get_instance_id()
	hit.rid=body.get_rid()
	hit.shape=0
	return hit

# Yield only after a complete visual + collision handoff. Unloaded cells
# retain their original bodies until their batch takes over.
func load_sliced(cells:Array,budget_us:int)->Array:
	var costs:=[]
	var start:=Time.get_ticks_usec()
	var dirty:={}
	for p in cells:
		sync_cell(p,dirty)
		if Time.get_ticks_usec()-start>=budget_us:
			for tile in dirty:flush(tile)
			dirty.clear()
			costs.append(Time.get_ticks_usec()-start)
			await game.get_tree().process_frame
			start=Time.get_ticks_usec()
	for tile in dirty:flush(tile)
	costs.append(Time.get_ticks_usec()-start)
	return costs
