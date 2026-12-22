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
	assert(OS.get_user_data_dir().ends_with("OldGrove-RTPh1y"))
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
	await create_timer(1.2).timeout
	assert(not game.load_failed)
	var baseline=OS.get_static_memory_usage()
	var before=game.blocks.size()
	var start=Time.get_ticks_usec()
	game._start_venture(77,0)
	print("entry us ",Time.get_ticks_usec()-start," added ",game.blocks.size()-before," Godot bytes ",OS.get_static_memory_usage()-baseline)
	quit()

var restart=false
