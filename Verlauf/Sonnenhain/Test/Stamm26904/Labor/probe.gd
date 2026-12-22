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
	assert(OS.get_user_data_dir().ends_with("Sonnenhain-Ernte-26904"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://ernte-26904-") and restart==FileAccess.file_exists(menu._path(1)))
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
		assert(game.loot.size()>0)
		for n in 10:
			if game.loot.is_empty():break
			game._travel(Vector3(game.loot[0].position)+Vector3.UP*.95)
			await create_timer(.55).timeout
		assert(game.loot.is_empty())
		assert(game._count("wood")==int(FileAccess.get_file_as_string("res://../count.txt")))
		print("RELOAD PASS")
		quit()
		return
	game._travel(Vector3(foot)+Vector3(-2.4,.36,2.25))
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
	assert(game.blocks.has(stem+Vector3i.UP))
	assert(game.loot.size()>0)
	aim(Vector3(game.loot[0].position)+Vector3.UP*.32)
	await snap("Find")
	for c in [stem+Vector3i.UP,stem+Vector3i.UP*2]:
		for n in 3:
			if not game.blocks.has(c):break
			await strike(c,"High"+str(c.y)+str(n))
		assert(not game.blocks.has(c))
	await create_timer(1.1).timeout
	assert(not game.blocks.has(stem+Vector3i.UP*3))
	assert(game.loot.size()>0)
	aim(Vector3(foot))
	await snap("Pile")
	var expected=game._count("wood")
	for drop in game.loot:expected+=drop.items.wood
	print("TOTAL ",expected)
	assert(expected==15)
	print("PASS ",game._count("wood"))
	FileAccess.open("res://../count.txt",FileAccess.WRITE).store_string(str(expected))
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
