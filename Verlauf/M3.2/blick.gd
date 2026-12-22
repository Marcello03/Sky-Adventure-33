extends SceneTree

func _initialize():
	call_deferred("compare")

func compare():
	print(OS.get_user_data_dir())
	if not OS.get_user_data_dir().ends_with("Blick-zezrU3") or not load("res://menu.gd").SAVE_PREFIX.begins_with("user://blick-"):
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
	game._gain("iron_pick",1)
	game._gain("iron_sword",1)
	game.equipped[1]="iron_pick"
	game._update_hud()
	game._refresh_held()
	game.player.position=Vector3(0,1.35,10)
	game.camera.rotation.x=-.15
	for i in 18: await process_frame
	var left=Node3D.new()
	game.camera.add_child(left)
	left.add_child(game.GRIP.instantiate())
	var sword=game.TOOLS["iron_sword"].instantiate()
	left.add_child(sword)
	sword.rotation.y=1.93
	sword.position=Vector3(-.018,.014,-.086)
	game.set_physics_process(false)
	game.set_process(false)
	for key in ["Basis","Zoom","Paar","Eng","Mitte"]:
		game.camera.fov=68 if key in ["Zoom","Eng"] else 78
		left.visible=key in ["Paar","Eng","Mitte"]
		if key=="Mitte":
			game.camera.fov=73
			game.held.position=Vector3(.46,-.285,-.69)
		game.held.scale=Vector3.ONE*(1.38 if left.visible else 1.)
		left.transform=Transform3D(Basis.FLIP_X,Vector3.ZERO)*game.held.transform
		for i in 8: await process_frame
		await RenderingServer.frame_post_draw
		print(key,root.get_texture().get_image().save_png("res://"+key+".png"))
	quit()
