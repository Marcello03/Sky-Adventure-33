extends SceneTree

func _initialize():
	call_deferred("compare")

func compare():
	print(OS.get_user_data_dir())
	if not OS.get_user_data_dir().ends_with("Bow-qi9v6o") or not load("res://menu.gd").SAVE_PREFIX.begins_with("user://kit-"):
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
	game.set_process_unhandled_input(false)
	game.player.position=Vector3(0,1.35,10)
	game.camera.rotation.x=-.15
	for i in 15: await process_frame
	await snap("Start")
	for key in ["plank","stick","ingot","pebble","feather","storm_ingot"]:
		game._gain(key,12)
	game._gain("gold",4)
	game._buy(0,"feather")
	assert(game._count("gold")==0 and game._count("feather")==16)
	await snap("Gilde")
	game._close_panel()
	await make(game,"bow")
	await snap("Werkbank")
	game._equip("bow")
	game._close_panel()
	assert(game._has_bow())
	mouse(game,true)
	assert(not game.archery.drawing)
	await make(game,"arrow")
	await make(game,"tempest")
	assert(game._count("arrow")==8 and game._count("tempest")==6)
	await snap("Amboss")
	game._close_panel()
	game.notice_time=0
	game.energy=0
	mouse(game,true)
	assert(not game.archery.drawing)
	game.energy=100
	mouse(game,true)
	mouse(game,true,MOUSE_BUTTON_WHEEL_DOWN)
	assert(not game.archery.drawing and not game._has_bow())
	keypress(game,KEY_1)
	assert(game._has_bow())
	game.notice_time=0
	await snap("Bow")
	mouse(game,true)
	for i in 58: await physics_frame
	assert(game.archery.power==1)
	await snap("Draw")
	mouse(game,true,MOUSE_BUTTON_RIGHT)
	mouse(game,false)
	assert(game._count("arrow")==8 and not game.archery.drawing)
	mouse(game,true)
	game._inventory_panel()
	assert(not game.archery.drawing)
	game._close_panel()
	keypress(game,KEY_V)
	assert(game.archery.ammo=="tempest")
	mouse(game,true)
	for i in 56: await physics_frame
	await snap("Storm")
	game.camera.rotation.x=.37
	mouse(game,false)
	assert(game._count("tempest")==5 and game.archery.shots.size()==1)
	mouse(game,true)
	assert(not game.archery.drawing)
	for i in 135: await physics_frame
	assert(game.archery.shots.is_empty())
	game.camera.rotation.x=-.15
	print("input, expiry OK")
	game.set_physics_process(false)
	game.camera.rotation.x=0
	var bird=game.chickens[0].bird
	bird.show()
	bird.global_position=game.camera.global_position-game.camera.global_basis.z*3-Vector3.UP*.42
	mouse(game,true)
	mouse(game,false)
	for i in 18:
		await physics_frame
		game.archery.tick(game,1.0/60.0)
	assert(game.blades.has(0) and game.archery.shots.is_empty())
	game.set_physics_process(true)
	print("bird OK")
	game._leave()
	await process_frame
	menu.find_children("*","Button",true,false)[0].pressed.emit()
	await process_frame
	game=menu.get_child(-1)
	game.set_process_unhandled_input(false)
	assert(game._has_bow() and game.archery.ammo=="tempest" and game._count("tempest")==4)
	game._start_venture(73)
	for i in 10: await physics_frame
	var foe=game.venture_actors.get_child(1)
	foe.set_physics_process(false)
	var origin=game.camera.global_position
	var look=-game.camera.global_basis.z
	foe.global_position=origin+look*7-Vector3.UP*1.29
	var cell=Vector3i((origin+look*3).round())
	print("Wall ",cell," ",origin)
	assert(not game.blocks.has(cell))
	game._add_block(cell,2)
	game._refresh_neighbors(cell)
	await shoot(game)
	for i in 18: await physics_frame
	print("wall ",foe.hp)
	assert(foe.hp==15 and game.archery.shots.is_empty())
	game.blocks[cell].queue_free()
	game.blocks.erase(cell)
	await physics_frame
	await shoot(game)
	for i in 18: await physics_frame
	print("boss ",foe.hp)
	assert(foe.hp==9)
	await snap("Treffer",1)
	keypress(game,KEY_V)
	foe.global_position=origin+look*6-Vector3.UP*1.29
	foe.home=foe.global_position
	foe.set_physics_process(true)
	await shoot(game)
	var previous=foe.global_position
	for i in 18: await physics_frame
	print("moving ",foe.hp," distance ",foe.global_position.distance_to(previous))
	assert(foe.hp==5 and foe.global_position.distance_to(previous)>.01)
	foe.set_physics_process(false)
	await shoot(game)
	for i in 23: await physics_frame
	assert(foe.hp==1)
	await shoot(game)
	for i in 23: await physics_frame
	assert(foe.hp==0 and game.stats[0]==1 and game.loot[-1].items.gold==24)
	print("boss loot OK")
	await shoot(game)
	game._recall()
	assert(game.archery.shots.is_empty())
	print("RECALL OK")
	game._gain("arrow",1-game._count("arrow"))
	game.energy=100
	for i in 25: await physics_frame
	mouse(game,true)
	mouse(game,false)
	assert(game._count("arrow")==0 and game.archery.shots[0].damage==2)
	for i in 24: await physics_frame
	mouse(game,true)
	assert(not game.archery.drawing)
	print("LAST ARROW OK")
	quit()

func shoot(game):
	for i in 26: await physics_frame
	mouse(game,true)
	for i in 57: await physics_frame
	assert(game.archery.power==1)
	mouse(game,false)

func mouse(game,pressed,button=MOUSE_BUTTON_LEFT):
	var event=InputEventMouseButton.new()
	event.button_index=button
	event.pressed=pressed
	game._unhandled_input(event)

func keypress(game,key):
	var event=InputEventKey.new()
	event.keycode=key
	event.pressed=true
	game._unhandled_input(event)
func make(game,item):
	var station=game.CRAFT.RECIPES[item][0]
	var old=game._count(item)
	game.recipe_choice=item
	game._inventory_panel(station)
	game._craft_from_tray(item,station)
	assert(game._count(item)>old)
	for i in 3: await process_frame
	print(item,game.panel.get_child(0).get_global_rect())
	assert(root.get_visible_rect().encloses(game.panel.get_child(0).get_global_rect()))

func snap(tag,frames=12):
	for i in frames: await process_frame
	await RenderingServer.frame_post_draw
	print(tag,root.get_texture().get_image().save_png("res://"+tag+".png"))
