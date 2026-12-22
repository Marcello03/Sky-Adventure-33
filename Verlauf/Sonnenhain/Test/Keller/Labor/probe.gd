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
	assert(OS.get_user_data_dir().ends_with("Sonnenhain-Keller-18105"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://keller-18105-") and restart==FileAccess.file_exists(menu._path(1)))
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
	if restart:
		print("saved ",game.first_iron," ",game._count("ore")," ",game.objective.text)
		assert(game.first_iron and game._count("ore")==1 and not game.blocks.has(Vector3i(9,0,-3)))
		key(KEY_SPACE,true)
		await walk(6,-3)
		key(KEY_SPACE,false)
		await snap("Return")
		assert(game.player.position.x<7 and game.player.position.y>1)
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
	game._close_panel()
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
	game._close_panel()
	game._select_index(game.equipped.find("stone_pick"))
	game._update_hud()
	print("tool ",game.equipped)
	assert(game._in_hand(0)=="stone_pick" or game._in_hand(1)=="stone_pick")
	await create_timer(.45).timeout
	await walk(0,12)
	await walk(0,-3)
	await walk(3,-3)
	game.player.rotation.y=-PI/2
	game.camera.rotation.x=0
	await snap("Gate")
	await walk(7,-3)
	for y in [0,-1]:
		await mine(Vector3i(9,y,-3))
	await snap("Steps")
	await walk(12,-3)
	game.camera.rotation.x=-.57
	await snap("Cave")
	await walk(16,-3)
	game.camera.rotation.x=0
	await snap("Vein")
	await mine(Vector3i(19,-6,-3))
	await snap("Ore")
	assert(game.first_iron and game._count("ore")==1)
	print("MINE PASS")
	quit()
func walk(x,z):
	var dest=Vector3(x,0,z)
	var v=dest-game.player.position
	game.player.rotation.y=atan2(-v.x,-v.z)
	game.camera.rotation.x=-.2
	key(KEY_W,true)
	for i in 280:
		await physics_frame
		var gap=dest-game.player.position
		if Vector2(gap.x,gap.z).dot(Vector2(v.x,v.z).normalized())<.09:break
	key(KEY_W,false)
	await create_timer(.35).timeout
	print("walk ",dest," ",game.player.position," ",game.objective.text)
func mine(c):
	var v=Vector3(c)-game.camera.global_position
	game.player.rotation.y=atan2(-v.x,-v.z)
	game.camera.rotation.x=asin(v.normalized().y)
	await create_timer(.17).timeout
	print("aim ",c," ",game._target())
	for i in 3:
		if not game.blocks.has(c):break
		game._press(game.equipped.find("stone_pick")%2)
		await create_timer(.49).timeout
	assert(not game.blocks.has(c))
func key(code,down):
	var event=InputEventKey.new()
	event.physical_keycode=code
	event.pressed=down
	Input.parse_input_event(event)
var label=OS.get_cmdline_user_args()[0]
var restart=label.ends_with("Reload")
