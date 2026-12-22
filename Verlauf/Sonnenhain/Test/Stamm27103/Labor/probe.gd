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
	assert(OS.get_user_data_dir().ends_with("Sonnenhain-Ernte-27103"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://ernte-27103-") and restart==FileAccess.file_exists(menu._path(1)))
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
	assert(not game.CRAFT.RECIPES.has("stick"))
	for r in game.CRAFT.RECIPES.values():assert(not r[2].has("stick") and not r[2].has("wood"))
	if restart:
		print("reload ",game._count("plank")," ",game._count("torch")," ",game.sticks)
		assert(game._count("torch")==12 and game._count("stone_axe")==1)
		assert(game._count("plank")==6 and game.sticks==0 and game._count("wood")==0)
		assert(game.storage.home.plank==7)
		assert(game.equipped[4]=="plank")
		game._commit_inventory()
		print("RELOAD PASS")
		quit()
		return
	game._gain("sharp",1)
	game.equipped[0]="sharp"
	game._select_index(0)
	game._update_hud()
	for n in 4:
		if not game.blocks.has(stem):break
		await strike(stem,"Hit"+str(n))
	await create_timer(.7).timeout
	assert(not game.blocks.has(stem))
	assert(game.loot[0].items.plank==1)
	aim(Vector3(game.loot[0].position)+Vector3.UP*.32)
	await snap("Find")
	game._travel(Vector3(game.loot[0].position)+Vector3.UP*.95)
	await create_timer(.65).timeout
	assert(game._count("plank")==1)
	game._craft("stone_axe","hand")
	assert(game._count("plank")==0 and game._count("stone_axe")==1)
	game._close_panel()
	game._gain("plank",2)
	game._craft("torch","hand")
	assert(game._count("plank")==2 and game._count("torch")==0)
	game._gain("plank",1)
	game.recipe_choice="torch"
	game._inventory_panel("hand")
	await snap("Pack")
	game._craft_from_tray("torch","hand")
	assert(game._count("torch")==12 and game._count("plank")==0)
	game._close_panel()
	game.sticks=5
	game.inventory[4]=1
	game.equipped[4]="stick"
	game.storage.home={"stick":4,"wood":1,"plank":2}
	game._commit_inventory()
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
