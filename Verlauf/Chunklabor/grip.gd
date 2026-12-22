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
	assert(OS.get_user_data_dir().ends_with("Grip-dwFUAG"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://kit-") and not FileAccess.file_exists(menu._path(1)))
	root.add_child(menu)
	await process_frame
	menu._select("kind",2)
	menu._select("eyes",3)
	menu.world_name.text="Lichtfels"
	await snap("Create")
	menu._open(1,true)
	await process_frame
	game=menu.get_child(-1)
	game.set_process_unhandled_input(false)
	await create_timer(1.2).timeout
	game.notice.text=""
	game.hint.text="Maus L / R  Benutzen  ·  Q  Hand  ·  1–5 / Rad  Platz  ·  E  Interagieren"
	game.player.rotation.y=0
	game.camera.rotation.x=-.11
	for item in ["stone_pick","iron_axe","hammer"]:
		game._gain(item,1)
		game.equipped[1]=item
		game._select_index(1)
		game._update_hud()
		await snap(item)
		game._press(1)
		await snap(item+"Swing")
		await create_timer(1).timeout
	quit()
