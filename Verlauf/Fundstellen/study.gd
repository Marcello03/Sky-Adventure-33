extends SceneTree
var menu
var game
func _initialize():
	call_deferred("run")
func snap(tag):
	for i in 7: await process_frame
	await RenderingServer.frame_post_draw
	print(tag," ",root.get_texture().get_image().save_png("res://"+tag+".png"))
func run():
	print(OS.get_user_data_dir())
	assert(OS.get_user_data_dir().ends_with("Reef-XTOfRb"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://kit-") and not FileAccess.file_exists(menu._path(1)))
	root.add_child(menu)
	await process_frame
	menu._select("kind",2)
	menu._select("eyes",3)
	menu.world_name.text="Lichtfels"
	await snap("Create")
	menu._open(1,true)
	await process_frame
	game=menu.get_child(-1)
	game.set_process_unhandled_input(false)
	await create_timer(1.2).timeout
	game.notice.text=""
	game.hint.text="Maus L / R  Benutzen  ·  Q  Hand  ·  1–5 / Rad  Platz  ·  E  Interagieren"
	game.player.rotation.y=0
	game.camera.rotation.x=-.11
	game._travel(Vector3(0,1.36,8))
	game.camera.look_at(Vector3(0,1.6,5))
	for x in range(-2,3):
		for y in [1,2]:
			var p=Vector3i(x,y,5)
			assert(not game.blocks.has(p))
			game._add_block(p,3 if x<0 else (2 if x==0 else 8))
	for x in range(-2,3):
		for y in [1,2]:game._refresh_neighbors(Vector3i(x,y,5))
	await snap("Wall")
	game._travel(Vector3(1,1.36,7))
	game.camera.look_at(Vector3(-1,1.6,5))
	await snap("Angle")
	game._start_venture(77,0)
	game._travel(Vector3(123,1.36,5))
	game.camera.look_at(Vector3(122,2,0))
	await snap("Cave")
	for pair in [[3,"ore"],[8,"fragment"]]:
		var p=Vector3i(-1 if pair[0]==3 else 1,2,5)
		var count=game._count(pair[1])
		game._break_block(p,game.blocks[p],pair[0])
		assert(game._count(pair[1])==count+1)
		print("drop OK ",pair[1])
	await snap("Standard")
	await benchmark()
	print("DONE")
	quit()

var batches={}
func rebuild(origin:Vector2i):
	var start=Time.get_ticks_usec()
	if batches.has(origin):batches[origin].free()
	var chunk=StaticBody3D.new()
	chunk.collision_layer=1 | (1<<15)
	var groups={}
	var verts=PackedVector3Array()
	var total=0
	for p in game.blocks:
		if not Rect2i(origin,Vector2i(16,16)).has_point(Vector2i(p.x,p.z)):continue
		var body=game.blocks[p]
		var vis=body.get_node("Visual")
		body.collision_layer=0
		vis.visible=false
		if not vis.mesh:continue
		total+=1
		var key=[vis.mesh,vis.material_override]
		if not groups.has(key):groups[key]=[]
		groups[key].append(body.transform)
		for f in game.SIDES:
			if game._occludes_face(p+f):continue
			var n=Vector3(f)
			var a=(Vector3.RIGHT if f.y else Vector3.UP)*.5
			var b=a.cross(n)
			var c=Vector3(p)+n*.5
			for v in [c-a-b,c+a-b,c+a+b,c-a-b,c+a+b,c-a+b]:verts.append(v)
	for key in groups:
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=key[0]
		mm.instance_count=groups[key].size()
		for i in mm.instance_count:mm.set_instance_transform(i,groups[key][i])
		var node=MultiMeshInstance3D.new()
		node.multimesh=mm
		node.material_override=key[1]
		chunk.add_child(node)
	var shape=ConcavePolygonShape3D.new()
	shape.set_faces(verts)
	var col=CollisionShape3D.new()
	col.shape=shape
	chunk.add_child(col)
	game.add_child(chunk)
	batches[origin]=chunk
	print(origin," visible ",total," groups ",groups.size()," triangles ",verts.size()/3," ms ",(Time.get_ticks_usec()-start)*.001)

func benchmark():
	var a=Vector2i(105,-8)
	var b=Vector2i(121,-8)
	var p=Vector3i(121,2,5)
	assert(game.blocks.has(p) and game.blocks.has(p+Vector3i.LEFT))
	var query=PhysicsRayQueryParameters3D.create(Vector3(123,2,5),Vector3(118,2,5),1<<15)
	for i in 3:
		rebuild(a)
		rebuild(b)
		await physics_frame
		await physics_frame
		var hit=game.get_world_3d().direct_space_state.intersect_ray(query)
		print("hit ",hit.get("position"))
		assert(abs(hit.position.x-(121.5 if i==0 else 120.5))<.001)
		if i==0:
			await snap("Batch")
			var base=game.player.global_position
			for frame in 18:
				await physics_frame
				game.player.velocity=Vector3(0,-1,-3)
				game.player.move_and_slide()
			print("walk ",base," -> ",game.player.global_position)
			assert(abs(game.player.global_position.y-base.y)<.05 and game.player.global_position.z<base.z-.3)
			var block=game.blocks[p]
			game._break_block(p,block,block.get_meta("kind"))
		elif i==1:
			for chunk in batches.values():chunk.free()
			batches.clear()
			await physics_frame
