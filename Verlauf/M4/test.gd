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
	await create_timer(1.1).timeout
	game.player.rotation.y=0
	game.notice_time=0
	game.camera.rotation.x=-.12
	await snap("Home")
	game._inventory_panel()
	await snap("Pack")
	game._close_panel()
	game._travel(game.D.PORTAL+Vector3(0,.9,1.8))
	game._use_or_inventory()
	game._enter(0)
	assert(game.region==-1 and game.panel!=null)
	game._close_panel()
	game._travel(game.D.DOCK+Vector3(0,.9,-2))
	game._use_or_inventory()
	game._repair()
	assert(not game.ship_repaired)
	for k in game.REPAIR: game._gain(k,game.REPAIR[k])
	game._repair()
	assert(game.ship_repaired)
	game._travel(Vector3(-.2,1.35,15.5))
	game.camera.look_at(game.D.DOCK+Vector3.UP*2.4)
	await snap("Repaired")
	game.camera.rotation=Vector3.ZERO
	print("GATE DENIED AND REPAIR OK")
	for k in ["fragment","wood","ingot","feather","stick","grove_bar","dune_bar","ice_bar"]:
		game._gain(k,12)
	for key in game.REALMS.KEYS:
		await make(key)
	await snap("Forge")
	game._close_panel()
	game._travel(game.D.PORTAL+Vector3(0,.9,1.95))
	await snap("Portal")
	for id in 4:
		game._travel(game.D.PORTAL+Vector3(0,.9,1.8))
		game._use_or_inventory()
		if id==0: await snap("Gate")
		assert(game.panel!=null)
		var key=game.REALMS.KEYS[id]
		var before=game._count(key)
		game._enter(id)
		assert(game.region==id and game._count(key)==before-1)
		game.camera.rotation.x=-.04
		await snap("Realm"+str(id))
		game.player.position=Vector3(132,1.4,-3.9)
		game.camera.rotation.x=-.15
		await snap("Boss"+str(id))
		print("region ",id," boss ",game.venture_actors.get_child(1).hp)
		game._recall()
		await process_frame
		assert(game.region==-1)
	game._leave()
	await process_frame
	await snap("Worlds")
	menu._open(1,false)
	await process_frame
	game=menu.get_child(-1)
	assert(game.ship_repaired)
	assert(game.profile.world=="Lichtfels" and game.profile.eyes==3)
	print("RELOAD OK")
	quit()
func make(item):
	var station=game.CRAFT.RECIPES[item][0]
	var old=game._count(item)
	game.recipe_choice=item
	game._inventory_panel(station)
	game._craft_from_tray(item,station)
	assert(game._count(item)>old)
	await process_frame
