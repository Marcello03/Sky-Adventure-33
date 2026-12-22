extends SceneTree

func _initialize():
	call_deferred("compare")

func compare():
	print(OS.get_user_data_dir())
	if not OS.get_user_data_dir().ends_with("Bench-BSSLJH") or not load("res://menu.gd").SAVE_PREFIX.begins_with("user://bench-"):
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
	var cell=Vector3i(0,1,6)
	game._add_station_visual(cell,"bench")
	var bench=game.station_nodes[cell]
	var cam=Camera3D.new()
	game.add_child(cam)
	cam.make_current()
	for key in ["Alt","Kupferhain","Windwerft"]:
		if key!="Alt":
			bench.get_child(0).free()
			var model=load("res://"+key+".glb").instantiate()
			bench.add_child(model)
			bench.move_child(model,0)
		for j in 2:
			cam.global_position=bench.global_position+Vector3(.77,1.26,1.54)*(1 if j==0 else 2)
			cam.look_at(bench.global_position+Vector3.UP*.45)
			for f in 6: await process_frame
			await RenderingServer.frame_post_draw
			print(key,j,root.get_texture().get_image().save_png("res://"+key+str(j)+".png"))
	quit()
