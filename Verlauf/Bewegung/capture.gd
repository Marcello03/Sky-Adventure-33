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
	assert(OS.get_user_data_dir().ends_with("Realms-1Cmlwd"))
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
	game._gain("iron_sword",1)
	game._gain("stone_pick",1)
	game.equipped[1]="iron_sword"
	game._select_index(1)
	game._update_hud()
	await frames(12)
	for i in 3:
		game._press(1)
		await frames(15)
		print("Sword ",game.hands[1].cut)
	await frames(10)
	game.equipped[1]="stone_pick"
	game._travel(Vector3(0,1.36,8))
	game.camera.look_at(Vector3(0,1,5))
	game._add_block(Vector3i(0,1,5),3)
	game._refresh_neighbors(Vector3i(0,1,5))
	game._update_hud()
	await frames(12)
	for i in 3:
		game._press(1)
		await frames(15)
	await frames(18)
	assert(game._count("ore")==1)
	game._start_venture(77,0)
	game._travel(Vector3(129,1.36,4.2))
	game.camera.rotation.x=-.18
	game.notice.text=""
	await frames(68)
	print("Captured ",number)
	quit()
var number=0
func frames(n):
	for i in n:
		await process_frame
		await RenderingServer.frame_post_draw
		number+=1
		root.get_texture().get_image().save_jpg("res://footage/%04d.jpg"%number,.95)
