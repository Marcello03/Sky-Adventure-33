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
	for seed_value in [77,18,942]:
		var t=game.WOODLAND.generate(seed_value,{})
		for z in range(-13,16):
			clear_path(t,132,z)
			if z in range(-10,8): clear_path(t,123,z)
		for x in range(123,133):
			clear_path(t,x,8)
			clear_path(t,x,-10)
		game._start_venture(seed_value,0)
		await physics_frame
		await physics_frame
		for route in [[Vector2(132,14),Vector2(132,8),Vector2(123,8),Vector2(123,-10),Vector2(132,-10)],[Vector2(132,14),Vector2(132,-10)]]:
			for j in range(1,route.size()):
				var a=route[j-1]
				var b=route[j]
				var from=Transform3D(Basis.IDENTITY,Vector3(a.x,1.37,a.y))
				assert(not game.player.test_move(from,Vector3(b.x-a.x,0,b.y-a.y)),str([seed_value,a,b]))
		game._recall()
		await process_frame
		print("PATHS COLLISION OK ",seed_value)
	game._travel(Vector3(0,1.36,10))
	for i in [0,1]:
		var pos=game.sharp_nodes[i].position
		game._travel(pos+Vector3(0,.86,1.6))
		game.camera.look_at(pos+Vector3.UP*.3)
		game._use_or_inventory()
	assert(game._count("sharp")==2)
	await gather(Vector3i(5,1,7),"wood")
	game._craft("stone_pick","hand")
	game._close_panel()
	assert(game._count("stone_pick")==1)
	for x in [14,15,16]:
		await gather(Vector3i(x,-7,-8),"fragment")
	game._travel(game.D.FORGE+Vector3(0,.86,1))
	game._use_or_inventory()
	assert(game.active_station=="keystone_forge")
	game._craft("keystone",game.active_station)
	game._close_panel()
	game._travel(game.D.PORTAL+Vector3(0,.86,1.9))
	game._use_or_inventory()
	game._enter(0)
	assert(game.woodland and game._count("keystone")==0)
	print("GATHER CRAFT PORTAL OK ",game.venture_seed)
	game.camera.rotation=Vector3.ZERO
	for foe in game.venture_actors.get_children(): foe.set_physics_process(false)
	game.camera.rotation.x=-.08
	await snap("Landing")
	for p in [[123,11,"Entry"],[123,5,"Mine"],[123,1,"Geode"],[123,-7,"Turn"],[132,-1,"Gatehouse"],[132,-7,"Court"]]:
		game._travel(Vector3(p[0],1.36,p[1]))
		await snap(p[2])
	var boss=game.venture_actors.get_child(1)
	var hp=game.health
	assert(boss._root_attack(1.01,4))
	await snap("Warning")
	game._travel(Vector3(134,1.36,-7))
	boss._root_attack(.6,4)
	assert(game.health==hp)
	boss.wait=0
	assert(boss._root_attack(6,4))
	assert(game.health==hp-3)
	print("ROOT DODGE HIT OK")
	boss.strike(15)
	game._leave()
	await process_frame
	menu._open(1,false)
	await process_frame
	game=menu.get_child(-1)
	assert(game.woodland and game.venture_health["0"]==0)
	game._travel(game.D.CHEST+Vector3(0,.86,-1.7))
	game.camera.look_at(game.D.CHEST+Vector3.UP*.33)
	game._use_or_inventory()
	assert(game.displayed_chest==game.salvage_chest)
	game._transfer("venture","grove_bar",true)
	game._close_panel()
	game._recall()
	assert(game.region==-1 and game._count("grove_bar")>=1)
	print("SAVE CHEST HAINSTAHL RETURN OK")
	quit()
func clear_path(t,x,z):
	assert(t.has(Vector3i(x,0,z)) and not t.has(Vector3i(x,1,z)) and not t.has(Vector3i(x,2,z)),str(Vector2i(x,z)))

func gather(cell,item):
	var before=game._count(item)
	game._travel(Vector3(cell)+Vector3(0,.36,-1.72))
	game.camera.look_at(Vector3(cell))
	await physics_frame
	var hit={"collider":game.blocks[cell],"position":Vector3(cell)+Vector3.BACK*.5,"normal":Vector3.BACK}
	var tool="" if item=="wood" else "stone_pick"
	for i in game._hits_required(game.blocks[cell].get_meta("kind"),tool):
		game._apply_impact(hit,tool)
	await physics_frame
	await physics_frame
	game.camera.look_at(game.loot_nodes[-1].position+Vector3.UP*.32)
	game._use_or_inventory()
	print(game.loot,game.player.position,game.active_station,game._count(item))
	assert(game._count(item)==before+1,item)
	print("Collected ",item)
