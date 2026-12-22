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
	assert(OS.get_user_data_dir().ends_with("Sonnenhain-Ernte-26901"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://ernte-26901-") and restart==FileAccess.file_exists(menu._path(1)))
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
	if restart:
		assert(not game.blocks.has(stem))
		assert(game._count("wood")==int(FileAccess.get_file_as_string("res://../count.txt")))
		print("RELOAD PASS")
		quit()
		return
	game._travel(Vector3(foot)+Vector3(-1.8,.36,1.7))
	game._gain("stone_axe",1)
	game.equipped[0]="stone_axe"
	game._select_index(0)
	game._update_hud()
	await create_timer(.6).timeout
	aim(stem)
	await snap("Whole")
	var count=game._count("wood")
	await strike(stem,"Chips")
	await snap("First")
	await strike(stem,"Second")
	await snap("Thin")
	assert(game.cut_wood[stem]==8)
	aim(stem)
	await create_timer(.15).timeout
	game._press(0)
	await create_timer(.24).timeout
	for k in 10:
		await snap("Fall"+str(k))
		await create_timer(.065).timeout
	await create_timer(.7).timeout
	assert(not game.blocks.has(stem))
	assert(game._count("wood")>count)
	print("PASS ",game._count("wood"))
	FileAccess.open("res://../count.txt",FileAccess.WRITE).store_string(str(game._count("wood")))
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
