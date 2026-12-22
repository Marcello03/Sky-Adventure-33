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
	assert(OS.get_user_data_dir().ends_with("Sonnenhain-Ernte-27101"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://ernte-27101-") and restart==FileAccess.file_exists(menu._path(1)))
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
	var foot=Vector3i(5,1,7)
	for c in game.blocks:
		if c.x==5 and c.z==7 and game.blocks[c].get_meta("timber","")=="Foot":foot=c
	print("foot ",foot," cuts ",game.cut_wood)
	var stem=foot+Vector3i.UP
	game._travel(Vector3(foot)+Vector3(-2.4,.36,2.25))
	await create_timer(.6).timeout
	if restart:
		assert(game._count("plank")==3)
		assert(game._count("stick")==4)
		game._gain("wood",1)
		var torches=game._count("torch")
		game._craft("torch","hand")
		assert(game._count("stick")==3 and game._count("torch")==torches+2)
		print("RELOAD TORCH PASS")
		quit()
		return
	game._gain("wood",1)
	game._craft("plank","hand")
	assert(game._count("plank")==4)
	game._close_panel()
	game._craft("stick","hand")
	assert(game._count("stick")==4 and game._count("plank")==3)
	await snap("Pack")
	game._close_panel()
	game.equipped[0]="stick"
	game.equipped[1]="stick"
	game._select_index(0)
	game._update_hud()
	game._spawn_loot(Vector3(foot)+Vector3(-1,-.45,1),{"stick":1})
	aim(stem)
	await create_timer(.6).timeout
	await snap("Holding")
	for i in 12:
		aim(Vector3(stem).lerp(Vector3(foot)+Vector3(-1,-.1,1),float(i)/11))
		await process_frame
	await snap("Find")
	await create_timer(.9).timeout
	await snap("Spin")
	print("PASS")
	quit()
func aim(c):
	var v=(Vector3(c)-game.camera.global_position).normalized()
	game.player.rotation.y=atan2(-v.x,-v.z)
	game.camera.rotation.x=asin(v.y)
func strike(c,tag):
	aim(c)
	await create_timer(.15).timeout
	var hit=game._target()
	print("target ",hit.collider.get_meta("cell")," expected ",c)
	assert(hit.collider==game.blocks[c])
	game._press(0)
	await create_timer(.26).timeout
	await snap(tag)
	await create_timer(.4).timeout
	print("damage ",game.cut_wood)
var label=OS.get_cmdline_user_args()[0]
var restart=label.ends_with("Reload")
