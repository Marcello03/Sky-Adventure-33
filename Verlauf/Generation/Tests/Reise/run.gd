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
	assert(OS.get_user_data_dir().ends_with("Journey-rOGfgi"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://kit-") and restart==FileAccess.file_exists(menu._path(1)))
	root.add_child(menu)
	await process_frame
	if not restart:
		menu._select("kind",2)
		menu._select("eyes",3)
		menu.world_name.text="Lichtfels"
		await snap("Create")
	menu._open(1,not restart)
	await process_frame
	game=menu.get_child(-1)
	game.set_process_unhandled_input(false)
	await create_timer(1.2).timeout
	await create_timer(1.15).timeout
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if restart:
		print("restart ",game.grove_returns," ",game._count("grove_blade"))
		assert(game._count("grove_blade")==1 and game.venture_seed==0)
		quit()
		return
	if OS.get_cmdline_user_args().has("portal"):
		for item in {"stone_sword":1,"stone_pick":1,"fragment":3,"cooked":4}:
			game._gain(item,{"stone_sword":1,"stone_pick":1,"fragment":3,"cooked":4}[item])
		game.equipped[0]="stone_sword"
		game.equipped[1]="stone_pick"
		game._select_index(1)
		game._travel(Vector3(17,-6.65,-7.5))
		key(KEY_E)
		game._select_recipe("keystone","keystone_forge")
		game._craft_from_tray("keystone","keystone_forge")
		assert(game._count("keystone")==1 and game._count("fragment")==0)
		game._close_panel()
		await walk(19,-10.5)
		key(KEY_E)
		assert(is_instance_valid(game.panel))
		game._prepare_grove()
		await snap("Portal")
		game._enter(0)
		assert(game.woodland and game._count("keystone")==0)
		print("seed ",game.venture_seed)
		key(KEY_R)
		game._close_panel()
		assert(game.woodland)
	else:
		key(KEY_L)
	await create_timer(1).timeout
	await walk(132,12)
	await walk(240,12)
	await walk(240,10)
	await use(0)
	await fight(game.sun_court.wolves[0])
	await walk(244,14)
	await use(1)
	await fight(game.sun_court.wolves[-1])
	await walk(244,12)
	await use(2)
	assert(game._count("grove_bar")==2)
	await walk(188,12)
	await snap("Bridge")
	await walk(132,12)
	await walk(132,4,true)
	await walk(132,-11,true)
	print(game.venture_health,game.storage.venture)
	await walk(130,-7,true)
	aim(game.salvage_chest.global_position+Vector3.UP*.33)
	await snap("Loot")
	key(KEY_E)
	assert(is_instance_valid(game.panel))
	await snap("Chest")
	game._take_grove_cache()
	game._take_grove_cache()
	assert(game._remaining_stacks()==0 and game._count("grove_bar")==4 and game._count("fragment")==2)
	key(KEY_R)
	await snap("Review")
	game._confirm_home()
	await create_timer(.6).timeout
	print("Home victories=",game.grove_returns," bars=",game._count("grove_bar"))
	assert(game.grove_returns==1)
	await walk(17,-7.5)
	key(KEY_E)
	assert(game.active_station=="keystone_forge")
	game._select_recipe("grove_blade","keystone_forge")
	await snap("Forge")
	game._craft_from_tray("grove_blade","keystone_forge")
	assert(game._count("grove_blade")==1 and game._count("grove_bar")==2)
	game._close_panel()
	print("PASS")
	quit()
func key(k):
	var ev=InputEventKey.new()
	ev.keycode=k
	ev.pressed=true
	game._unhandled_input(ev)
func forward(on):
	var ev=InputEventKey.new()
	ev.physical_keycode=KEY_W
	ev.keycode=KEY_W
	ev.pressed=on
	Input.parse_input_event(ev)
func walk(x,z,battle=false):
	var moving=false
	var cooldown=0
	for frame in 2300:
		var p=game.player.position
		var v=Vector3(x,p.y,z)-p
		var enemy=null
		var dist=3.1
		if battle:
			for a in game.venture_actors.get_children():
				if a==game.salvage_chest or a.hp<=0:continue
				if a.position.distance_to(p)<dist:
					enemy=a
					dist=a.position.distance_to(p)
		if game.health<=6:key(KEY_H)
		if enemy==null and v.length()<.13:break
		if moving!=(enemy==null) or (moving and not Input.is_physical_key_pressed(KEY_W)):
			moving=enemy==null
			forward(moving)
		cooldown-=1
		if enemy:
			aim(enemy.position+Vector3.UP*.99)
			if cooldown<=0:
				game._press(0)
				cooldown=29
		else:
			game.player.rotation.y=atan2(-v.x,-v.z)
			game.camera.rotation.x=0
		if frame%480==0:print("at ",p," hp ",game.health," ",game.objective.text)
		await physics_frame
		if game.dead or frame==2299:
			push_error("Failed walk at "+str(p))
			quit(1)
			return
	forward(false)
	await create_timer(.18).timeout
	print("arrived ",game.player.position," hp ",game.health," food ",game._count("cooked"))
var restart=OS.get_cmdline_user_args().has("restart")

func travel(at):
	game._travel(at)
	await physics_frame
	await physics_frame
	for i in 1200:
		if game.live_window.idle():break
		await physics_frame
	assert(game.live_window.idle())
	print("travel ",game.player.position)

func aim(at):
	var v=at-game.camera.global_position
	game.player.rotation.y=atan2(-v.x,-v.z)
	game.camera.rotation.x=asin(v.normalized().y)

func use(i):
	var s=game.sun_court
	aim([s.FIRES[0]+Vector3.UP,s.FIRES[1]+Vector3.UP,s.ALTAR+Vector3.UP,s.HIDDEN][i])
	await create_timer(.18).timeout
	print("aim ",game.camera.global_position," facing ",-game.camera.global_basis.z)
	print("focus ",s.focus())
	assert(s.focus()==i)
	var ev=InputEventKey.new()
	ev.keycode=KEY_E
	ev.pressed=true
	game._unhandled_input(ev)
	await physics_frame

func fight(wolf):
	for frame in 330:
		if wolf.hp==0:break
		aim(wolf.position+Vector3.UP*.99)
		if frame%29==0 and wolf.position.distance_to(game.player.position)<3:
			game._press(0)
		if frame==36:await snap("Wolf")
		await physics_frame
	print("fight ",wolf.hp," hero ",game.health)
	assert(wolf.hp==0 and game.health>0)
