extends SceneTree
var menu
var game
func _initialize():
	call_deferred("run")
func snap(tag):
	for i in 7: await process_frame
	await RenderingServer.frame_post_draw
	print(tag," ",root.get_texture().get_image().save_png("res://../Test/"+label+tag+".png"))
func run():
	print(OS.get_user_data_dir())
	assert(OS.get_user_data_dir().ends_with("Sonnenhain-Studio-19"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://hain-studio-") and restart==FileAccess.file_exists(menu._path(1)))
	root.add_child(menu)
	await process_frame
	if not restart:
		menu._select("kind",2)
		menu._select("eyes",3)
		menu.world_name.text="Lichtfels"
	menu._open(1,not restart)
	await process_frame
	game=menu.get_child(-1)
	game.set_process_unhandled_input(false)
	await create_timer(1.2).timeout
	await create_timer(1.15).timeout
	print("spawn ",game.player.position," renderer ",RenderingServer.get_current_rendering_method())
	await snap("Start")
	var cut=Vector3i(-5,2,8)
	if restart:
		assert(not game.blocks.has(cut))
		print("reload OK")
		quit()
		return
	for pair in [[Vector3(-1,1.36,14),Vector3(7,5,7)], [Vector3(-2,1.36,12),Vector3(5,4,7)], [Vector3(1,1.36,-2), Vector3(-5,5,8)], [Vector3(-3,1.36,5),Vector3(-5,2,8)], [Vector3(1,1.36,8),Vector3(-10,5,11)]]:
		game._travel(pair[0])
		await create_timer(.3).timeout
		var v=(pair[1]-game.camera.global_position).normalized()
		game.player.rotation.y=atan2(-v.x,-v.z)
		game.camera.rotation.x=asin(v.y)
		print("camera ",game.camera.global_position)
		await snap(str(pair[0].z))
	var ev=InputEventKey.new()
	ev.physical_keycode=KEY_W
	ev.pressed=true
	Input.parse_input_event(ev)
	for i in 32:await physics_frame
	await snap("Walk")
	ev.pressed=false
	Input.parse_input_event(ev)
	print("walk ",game.player.position)
	if label=="Final":
		var before=game._count("wood")
		game._break_block(cut,game.blocks[cut],4)
		await process_frame
		assert(game._count("wood")==before+1)
		assert(not game.blocks.has(cut))
		game._save_island()
	print("PASS")
	quit()
var label=OS.get_cmdline_user_args()[0]
var restart=label=="Reload"
