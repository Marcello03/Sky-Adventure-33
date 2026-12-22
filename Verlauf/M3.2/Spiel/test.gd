extends SceneTree

func _initialize():
	call_deferred("compare")

func compare():
	print(OS.get_user_data_dir())
	if not OS.get_user_data_dir().ends_with("Hands-gfqGKQ") or not load("res://menu.gd").SAVE_PREFIX.begins_with("user://dual-"):
		quit(2)
		return
	assert(not FileAccess.file_exists(load("res://menu.gd").SAVE_PREFIX+"1.cfg"))
	seed(73)
	root.always_on_top=true
	var menu = load("res://menu.tscn").instantiate()
	root.add_child(menu)
	await process_frame
	menu.find_children("*","Button",true,false)[0].pressed.emit()
	await process_frame
	var game = menu.get_child(-1)
	game.player.position=Vector3(0,1.35,10)
	game.camera.rotation.x=-.15
	for i in 15: await process_frame
	await snap("Start")
	for id in ["iron_sword","iron_pick","torch","mushroom","stone_axe","dirt"]:
		game._gain(id,1-game._count(id))
	game.equipped=["iron_sword","iron_pick","torch","mushroom","stone_axe","dirt","","",""]
	game.focus_hand=1
	game.hand_index=1
	game.other_index=0
	game._update_hud()
	await snap("Paar")
	key(game,KEY_Q)
	key(game,KEY_3)
	assert(game._in_hand(0)=="torch" and game._in_hand(1)=="iron_pick")
	await snap("Licht")
	key(game,KEY_X)
	assert(game._in_hand(1)=="torch")
	key(game,KEY_X)
	game._inventory_panel("hand")
	for i in 18: await process_frame
	await snap("Gurt")
	game._close_panel()
	key(game,KEY_4)
	game.health=5
	click(game,1)
	assert(game.health==6 and game._count("mushroom")==0)
	assert(game.hands[0].use_time>0)
	print("food OK")
	key(game,KEY_2)
	assert(game._slot(0)==1 and game._slot(1)==3)
	game._drag_equip(7,"iron_pick","hand")
	assert(game._in_hand(0)=="iron_pick")
	game._close_panel()
	key(game,KEY_Q)
	key(game,KEY_2)
	assert(game._in_hand(0)=="" and game._in_hand(1)=="iron_pick")
	print("single OK")
	key(game,KEY_Q)
	key(game,KEY_1)
	click(game,1)
	click(game,2)
	assert(game.hands[0].windup>0 and game.hands[1].windup>0)
	key(game,KEY_3)
	assert(game.hands[0].windup<0 and game.hands[1].windup>0)
	print("independent OK")
	for i in 30: await physics_frame
	game.player.position=Vector3(0,1.35,10)
	game.camera.rotation.x=-.64
	for i in 5: await physics_frame
	var hit=game._target()
	print("target ",hit.get("position"))
	assert(not hit.is_empty())
	var dest=hit.collider.get_meta("cell")+Vector3i(hit.normal.round())
	key(game,KEY_6)
	click(game,1)
	print("place ",dest," ",game.blocks.has(dest)," ",game._count("dirt"))
	assert(game.blocks.has(dest) and game._count("dirt")==0 and game.hands[0].use_time>0)
	game.camera.look_at(Vector3(dest))
	for i in 4: await physics_frame
	for n in 2:
		click(game,2)
		for i in 28: await physics_frame
	print("mined ",not game.blocks.has(dest))
	assert(not game.blocks.has(dest))
	key(game,KEY_3)
	var path=game.save_path
	game._leave()
	await process_frame
	menu.find_children("*","Button",true,false)[0].pressed.emit()
	await process_frame
	game=menu.get_child(-1)
	print("Reload ",game._in_hand(0)," ",game._in_hand(1))
	assert(game._in_hand(0)=="torch" and game._in_hand(1)=="iron_pick")
	game._leave()
	await process_frame
	var cfg=ConfigFile.new()
	assert(path.begins_with("user://dual-"))
	assert(cfg.load(path)==OK)
	cfg.erase_section_key("survival","hands")
	assert(cfg.save(path)==OK)
	menu.find_children("*","Button",true,false)[0].pressed.emit()
	await process_frame
	game=menu.get_child(-1)
	assert(game._slot(0)==5 and game._slot(1)==0 and game.equipped[2]=="torch")
	print("Legacy OK")
	game._start_venture(73)
	game.energy=100
	var foe=game.venture_actors.get_child(1)
	foe.set_physics_process(false)
	foe.set_process(false)
	foe.global_position=game.player.global_position+Vector3(0,-.85,-1.8)
	game.camera.look_at(foe.global_position+Vector3.UP*1.29)
	for i in 3: await physics_frame
	for side in [1,0]:
		var old=foe.hp
		assert(game._in_hand(side)=="iron_sword")
		click(game,side+1)
		for i in 12: await physics_frame
		print("Sword ",side," ",old," -> ",foe.hp)
		assert(foe.hp==old-4)
		await snap("Hit"+str(side))
		for i in 18: await physics_frame
		key(game,KEY_X)
	game._recall()
	key(game,KEY_0)
	assert(game._count("iron_sword")==1 and game._in_hand(game.focus_hand)=="")
	print("Return and clear OK")
	var slot=game.hand_index
	game._gain("feather",1)
	assert(game.equipped[slot]=="")
	click(game,MOUSE_BUTTON_WHEEL_DOWN)
	assert(game.hand_index==(slot+1)%9)
	print("Wheel and pickup OK")
	quit()

func key(game,k):
	var ev=InputEventKey.new()
	ev.pressed=true
	ev.keycode=k
	game._unhandled_input(ev)

func click(game,k):
	var ev=InputEventMouseButton.new()
	ev.button_index=k
	ev.pressed=true
	game._unhandled_input(ev)

func snap(tag):
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	print(tag,root.get_texture().get_image().save_png("res://"+tag+".png"))
