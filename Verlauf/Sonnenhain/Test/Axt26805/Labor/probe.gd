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
	assert(OS.get_user_data_dir().ends_with("Sonnenhain-Burg-26805"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://burg-26805-") and restart==FileAccess.file_exists(menu._path(1)))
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
	assert(game.twin_layout)
	for body in game.blocks.values():assert(body.get_meta("kind")!=9)
	if restart:
		assert(game.first_iron and game._count("ore")==1)
		await walk(0,-23)
		assert(game._use_gate())
		game._close_panel()
		await walk(-4,-23)
		game._use_or_inventory()
		assert(is_instance_valid(game.panel))
		game._close_panel()
		await walk(3,-23)
		await walk(3,-18)
		key(KEY_SPACE,true)
		await walk(3,-16)
		key(KEY_SPACE,false)
		await create_timer(.9).timeout
		print("return ",game.player.position)
		for y in [-1,0]:
			if game.blocks.has(Vector3i(3,y,-14)):await mine(Vector3i(3,y,-14))
		key(KEY_SPACE,true)
		await walk(3,-9)
		key(KEY_SPACE,false)
		assert(game.player.position.z> -11)
		await snap("Return")
		print("RELOAD PASS")
		quit()
		return
	game._gain("stone_axe",1)
	game.equipped[0]="stone_axe"
	game._update_hud()
	print("tool ",game.equipped)
	assert(game._in_hand(0)=="stone_axe" or game._in_hand(1)=="stone_axe")
	await create_timer(.45).timeout
	game.player.rotation.y=0
	game.camera.rotation.x=.11
	await snap("Idle")
	var drop=game.DROP.new()
	drop.items={"stone_axe":1}
	game.add_child(drop)
	drop.global_position=game.camera.global_position-game.camera.global_basis.z*1.65-Vector3.UP*.34
	await create_timer(.56).timeout
	await snap("Drop")
	drop.queue_free()
	game.process_mode=Node.PROCESS_MODE_DISABLED
	for side in [0,1]:
		if side==1:
			game.equipped[0]="dirt"
			game.equipped[1]="stone_axe"
			game._update_hud()
		for part in [1.,.29,.49,.65]:
			game.hands[side].progress=part
			game._pose(side,0)
			await snap(str(side)+"_"+str(part))
	game.equipped[0]="stone_axe"
	game.equipped[1]="dirt"
	game._update_hud()
	game.hands[0].progress=1
	game.process_mode=Node.PROCESS_MODE_INHERIT
	await create_timer(.25).timeout
	quit()
	return
	game.camera.rotation.x=.17
	await snap("Vista")
	await walk(0,7)
	game.camera.rotation.x=.11
	await snap("Meadow")
	await walk(0,-4)
	game.camera.rotation.x=.10
	await snap("Gate")
	await walk(0,-9)
	await walk(-3,-9)
	game.player.rotation.y=0
	await snap("Door")
	await walk(-3,-12)
	for y in [0,-1]:await mine(Vector3i(-3,y,-14))
	await walk(-3,-17)
	game.camera.rotation.x=-.45
	await snap("Steps")
	await walk(-3,-21)
	game.player.rotation.y=-.55
	game.camera.rotation.x=0
	await snap("Hall")
	await mine(Vector3i(-5,-6,-21))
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
		game._press(game.equipped.find("stone_axe")%2)
		await create_timer(.49).timeout
	assert(not game.blocks.has(c))
func key(code,down):
	var event=InputEventKey.new()
	event.physical_keycode=code
	event.pressed=down
	Input.parse_input_event(event)
var label=OS.get_cmdline_user_args()[0]
var restart=label.ends_with("Reload")
