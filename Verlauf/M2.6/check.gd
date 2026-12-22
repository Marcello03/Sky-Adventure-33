extends SceneTree

func _initialize():
	call_deferred("compare")

func compare():
	print(OS.get_user_data_dir())
	if not OS.get_user_data_dir().ends_with("Hud-ivI7") or not load("res://menu.gd").SAVE_PREFIX.begins_with("user://hud-"):
		quit(2)
		return
	var tag = OS.get_cmdline_user_args()[0]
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
	print("TEST ",tag," ",RenderingServer.get_current_rendering_method()," ",root.size," ",game.blocks.size())
	game.player.position=Vector3(0,1.35,10)
	game.camera.rotation.x=-.15
	for i in 24: await process_frame
	for n in [0,1,8]:
		game.hand_index=n
		game.health=8 if n==0 else 3
		game.energy=100 if n==0 else 37
		game._update_hud()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://"+tag+str(n)+".png")
		print(n,game.hotbar.get_global_rect(),game.slots[n].get_global_rect())
	quit()
