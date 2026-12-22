extends SceneTree
var menu
var game
func _initialize():
	call_deferred("run")
func snap(tag):
	for i in 1: await process_frame
	await RenderingServer.frame_post_draw
	print(tag," ",root.get_texture().get_image().save_png("res://../"+label+tag+".png"))
func run():
	print(OS.get_user_data_dir())
	assert(OS.get_user_data_dir().ends_with("Sonnenhain-Strand-18036"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://strand-18036-") and restart==FileAccess.file_exists(menu._path(1)))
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
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	print("spawn ",game.player.position," ",game.objective.text)
	await snap("Start")
	if restart:
		assert(not game.shore_start and game._count("sharp")==1)
		assert(not game.blocks.has(game.STARTER.LEDGE))
		game.player.rotation.y=atan2(1.,game.player.position.z-16.)
		game.camera.rotation.x=atan2(.82-game.camera.global_position.y,Vector2(1.,game.player.position.z-16.).length())
		await create_timer(.35).timeout
		await snap("Wood")
		print(game._target())
		for i in 4:
			game._press(0)
			await create_timer(.48).timeout
		print("wood ",game._count("wood"))
		assert(game._count("wood")==1)
		game._inventory_panel()
		game._craft("stone_pick","hand")
		assert(game._count("stone_pick")==1 and game._count("sharp")==0 and game._count("wood")==0)
		await snap("Pick")
		print("RELOAD PASS")
		quit()
		return
	assert(game._shore_step()==0)
	game._use_or_inventory()
	await create_timer(.45).timeout
	print("left ",game._in_hand(0)," ",game.objective.text)
	assert(game._in_hand(0)=="sharp")
	game.camera.rotation.x=0
	await create_timer(.3).timeout
	await snap("Bank")
	print(game._target())
	game._press(0)
	await create_timer(.53).timeout
	assert(not game.blocks.has(game.STARTER.LEDGE))
	await snap("Open")
	key(KEY_W,true)
	for i in 45:
		await physics_frame
		if game.player.position.z<19.35:break
	print("going up")
	for i in 145:
		if i%10==0:print(i," ",game.player.position," ",game.player.velocity," wall ",game.player.is_on_wall())
		await physics_frame
		if game.player.position.z<14.9:break
	key(KEY_SPACE,false)
	key(KEY_W,false)
	await create_timer(.3).timeout
	print("dock ",game.player.position," ",game.objective.text)
	await snap("Ship")
	assert(game._shore_step()==4)
	game._use_or_inventory()
	await snap("Repair")
	assert(not game.shore_start and is_instance_valid(game.panel))
	print("WALK PASS")
	quit()
func key(code,down):
	var event=InputEventKey.new()
	event.physical_keycode=code
	event.pressed=down
	Input.parse_input_event(event)
var label=OS.get_cmdline_user_args()[0]
var restart=label.ends_with("Reload")
