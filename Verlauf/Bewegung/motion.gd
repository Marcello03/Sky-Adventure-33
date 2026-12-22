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
	game._gain("stone_sword",1)
	game._gain("stone_pick",1)
	game.equipped[1]="stone_sword"
	game._select_index(1)
	game._update_hud()
	game.set_physics_process(false)
	for i in 3:
		game._strike(game.hands[1],{})
		assert(game.hands[1].cut==i)
		game._pose(1,.126)
		await snap("Back"+str(i))
		game._pose(1,.093)
		await snap("Cut"+str(i))
		game._pose(1,.24)
	game.equipped[1]="stone_pick"
	game._update_hud()
	game._strike(game.hands[1],{})
	game._pose(1,.115)
	await snap("Lift")
	game._pose(1,.08)
	await snap("Chop")
	for id in [1,2]:
		game._start_venture(42,id)
		for enemy in game.venture_actors.get_children(): enemy.set_physics_process(false)
		for k in [0,2]:
			var cell=Vector3i(135,-1 if k==2 else 0,7)
			var item=game._block_item(game.blocks[cell],k)
			var old=game._count(item)
			game._break_block(cell,game.blocks[cell],k)
			assert(game._count(item)==old+1 and item in game.CRAFT.REGIONAL)
			print("MINED ",item)
			await snap(item)
		game._recall()
		await process_frame
	game._start_venture(77,0)
	game.notice.text=""
	game.hands[1].progress=1
	game._pose(1,0)
	game._travel(Vector3(129,1.36,3.3))
	game.camera.rotation.x=-.2
	await snap("Howl")
	game._recall()
	game._leave()
	await process_frame
	menu._open(1,false)
	await process_frame
	game=menu.get_child(-1)
	for item in game.CRAFT.REGIONAL: assert(game._count(item)==1)
	print("RELOAD OK")
	game.set_process_unhandled_input(false)
	game.set_physics_process(false)
	game._travel(Vector3(0,1.36,8))
	var index=0
	var cells=[]
	for item in game.CRAFT.REGIONAL:
		var c=Vector3i(index-1,1,5)
		cells.append(c)
		game.camera.look_at(Vector3(c)-Vector3.UP*.5)
		await physics_frame
		game._use_selected(item)
		print("Placed ",item," ",c," ",game._count(item))
		assert(game._count(item)==0 and game.blocks[c].get_meta("finish")==item)
		index+=1
	game.camera.look_at(Vector3(.5,1,5))
	await snap("Placed")
	game._leave()
	await process_frame
	menu._open(1,false)
	await process_frame
	game=menu.get_child(-1)
	game.set_process_unhandled_input(false)
	game._travel(Vector3(0,1.36,8))
	game.equipped[1]="stone_pick"
	game._select_index(1)
	game._update_hud()
	game.notice.text=""
	await physics_frame
	for c in cells:
		var item=game.blocks[c].get_meta("finish")
		game.camera.look_at(Vector3(c))
		await physics_frame
		var hits=game._hits_required(game.blocks[c].get_meta("kind"),"stone_pick")
		for i in hits:
			game._press(1)
			for frame in 14: await physics_frame
			if i==0 and c.x==0: await snap("Crack")
			if i==hits-1 and c.x==-1: await snap("Pickup")
			for frame in 13: await physics_frame
		assert(game._count(item)==1 and not game.blocks.has(c))
		print("RECOVERED ",item)
	assert(game.loot.is_empty())
	print("COLLECT OK")
	quit()
