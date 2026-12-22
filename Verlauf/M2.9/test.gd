extends SceneTree

func _initialize():
	call_deferred("compare")

func compare():
	print(OS.get_user_data_dir())
	if not OS.get_user_data_dir().ends_with("Holz-JhiQBU") or not load("res://menu.gd").SAVE_PREFIX.begins_with("user://holz-"):
		quit(2)
		return
	var tag = "Werkbank"
	seed(73)
	root.always_on_top=true
	var menu = load("res://menu.tscn").instantiate()
	root.add_child(menu)
	await process_frame
	menu.find_children("*","Button",true,false)[0].pressed.emit()
	await process_frame
	var game = menu.get_child(-1)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	game.hand_index=1
	game._update_hud()
	for i in 12: await process_frame
	var cell=Vector3i(-2,1,7)
	var bench=game.station_nodes[cell]
	var cam=Camera3D.new()
	game.add_child(cam)
	cam.make_current()
	for j in 2:
		cam.global_position=bench.global_position+Vector3(.77,1.26,1.54)*(1 if j==0 else 2)
		cam.look_at(bench.global_position+Vector3.UP*.45)
		for f in 6: await process_frame
		await RenderingServer.frame_post_draw
		print("Image ",j," ",root.get_texture().get_image().save_png("res://Werft"+str(j)+".png"))
	for step in 60:
		cam.global_position=bench.global_position+Vector3(1.65-step*.05,1.36,1.55)
		cam.look_at(bench.global_position+Vector3.UP*.45)
		await RenderingServer.frame_post_draw
		if step in [20,40,59]: root.get_texture().get_image().save_png("res://Pan"+str(step)+".png")
	game.camera.make_current()
	game.player.position=Vector3(-2,1.35,8.55)
	game.camera.look_at(bench.global_position+Vector3.UP*.45)
	await physics_frame
	print("Reach ",game._can_reach_station(cell,Vector3(cell)+Vector3.UP*.08))
	for y in [.4,.86]:
		var origin=bench.global_position+Vector3(0,y,1)
		var hit=game.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(origin,origin-Vector3.BACK*2,2))
		print("Collision ",y," ",not hit.is_empty() and hit.collider.get_parent()==bench)
	game._gain("plank",1)
	game._gain("stone",2)
	var old=game._count("stone_sword")
	game._craft("stone_sword","bench")
	print("Sword ",game._count("stone_sword")==old+1)
	game._close_panel()
	game._leave()
	await process_frame
	menu.find_children("*","Button",true,false)[0].pressed.emit()
	await process_frame
	game=menu.get_child(-1)
	print("Reload ",game.stations.get(cell)=="bench", " ",game._count("stone_sword")==old+1)
	quit()
