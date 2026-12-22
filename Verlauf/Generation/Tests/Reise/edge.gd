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
	key(KEY_L)
	await create_timer(.6).timeout
	assert(game._craftable_at("grove_blade","anvil"))
	assert(not game._craftable_at("grove_blade","hand"))
	assert(not game._craftable_at("grove_vest","keystone_forge"))
	game._chest_panel("venture")
	game._take_grove_cache()
	assert(game._remaining_stacks()==5 and game._count("grove_bar")==0)
	game._close_panel()
	game.venture_health["0"]=0
	game._chest_panel("venture")
	for i in 2:game._transfer("venture","grove_bar",true)
	game._close_panel()
	assert(game._remaining_stacks()==4 and game._stage()=="loot")
	key(KEY_R)
	await snap("Partial")
	game._close_panel()
	assert(game.woodland)
	game._chest_panel("venture")
	game._take_grove_cache()
	assert(game._count("grove_bar")==2 and game._remaining_stacks()==0 and game._stage()=="home")
	key(KEY_R)
	game._confirm_home()
	await create_timer(.5).timeout
	assert(game._count("stick")==0 and game.objective.text.contains("Brett"))
	print("EDGE PASS")
	quit()
func key(k):
	var ev=InputEventKey.new()
	ev.keycode=k
	ev.pressed=true
	game._unhandled_input(ev)
var restart=false
