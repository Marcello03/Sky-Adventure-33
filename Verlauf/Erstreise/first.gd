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
	await gather(Vector3i(5,2,7),"wood")
	await gather(Vector3i(3,1,2),"stone")
	await gather(Vector3i(4,1,2),"stone")
	game._craft("plank","hand")
	game._close_panel()
	game._travel(Vector3(-2,1.36,8.8))
	game.camera.look_at(Vector3(-2,1.1,7))
	game._use_or_inventory()
	assert(game.active_station=="bench")
	game._craft("stone_sword","bench")
	game._close_panel()
	assert(game._count("stone_sword")==1)
	for x in [14,15,16]:
		await gather(Vector3i(x,-7,-8),"fragment")
	game._travel(game.D.FORGE+Vector3(0,.86,1))
	game._use_or_inventory()
	assert(game.active_station=="keystone_forge")
	game._craft("keystone",game.active_station)
	game._close_panel()
	game._select_index(game.equipped.find("stone_sword"))
	game._update_hud()
	for route in ["Stollen"]:
		game._travel(game.D.PORTAL+Vector3(0,.86,1.9))
		game._use_or_inventory()
		game._prepare_grove()
		await snap("Ready")
		game._enter(0)
		print("Seed ",game.venture_seed)
		game.camera.rotation=Vector3.ZERO
		var actors=game.venture_actors.get_children().slice(1)
		var boss=actors[0]
		var points=[Vector2(132,8),Vector2(129,6),Vector2(129,1),Vector2(132,1),Vector2(132,-7),Vector2(132,-10),Vector2(127,-13),Vector2(137,-13)]
		if route=="Stollen": points=[Vector2(132,8),Vector2(123,8),Vector2(123,-10),Vector2(132,-10),Vector2(127,-13),Vector2(137,-13)]
		var ticks=0
		for pt in points:
			var goal=Vector3(pt.x,1.35,pt.y)
			for frame in 650:
				await physics_frame
				ticks+=1
				if game.dead: break
				var nearest=null
				var best=4.5
				for enemy in actors:
					if enemy.hp<=0: continue
					var dist=game.player.position.distance_to(enemy.position)
					if dist<best and not enemy._blocked(enemy.position+Vector3.UP,game.camera.global_position):
						best=dist
						nearest=enemy
				if nearest!=null:
					game.player.rotation.y=atan2(game.player.position.x-nearest.position.x,game.player.position.z-nearest.position.z)
					game.camera.look_at(nearest.position+Vector3.UP*(1.29 if nearest.boss else .99))
					if best<2.94 and game.hands[game.focus_hand].progress>=.93 and game.energy>=17:
						game._press(game.focus_hand)
				if best>2.88 or nearest==null:
					var step=(goal-game.player.position).slide(Vector3.UP)
					if step.length()<.10: break
					game.player.move_and_collide(step.limit_length(.068))
				if boss.hp==0 and actors[3].hp==0 and actors[4].hp==0: break
			print(route," ",pt," ",game.player.position," HP ",game.health," enemies ",actors.map(func(a):return a.hp))
			if game.dead: break
		print("RESULT ",route," ",ticks," ",game.health)
		var food=game._count("mushroom")
		game._gain("mushroom",2)
		var hp=game.health
		game._provision()
		game._provision()
		assert(game.health==hp+1 and game._count("mushroom")==food+1)
		print("PROVISION OK")
		if game.dead:
			game._revive()
			game._recall()
			continue
		assert(boss.hp==0 and actors[3].hp==0 and actors[4].hp==0)
		game._return_review()
		await snap("Warning")
		game._close_panel()
		for goal in [Vector3(132,1.35,-10),Vector3(128,1.35,-10),Vector3(128,1.35,-8.65)]:
			for n in 160:
				await physics_frame
				var step=(goal-game.player.position).slide(Vector3.UP)
				if step.length()<.1: break
				game.player.move_and_collide(step.limit_length(.068))
			assert(game.player.position.distance_to(goal)<.2)

		game.camera.look_at(game.D.CHEST+Vector3.UP*.33)
		game._use_or_inventory()
		assert(game.displayed_chest==game.salvage_chest)
		for i in 2: game._transfer("venture","grove_bar",true)
		game._close_panel()
		game._return_review()
		await snap("Return")
		game._confirm_home()
		print("HOME ",game.grove_returns," ",game._count("grove_bar"))
		await process_frame
	game._leave()
	await process_frame
	menu._open(1,false)
	await process_frame
	game=menu.get_child(-1)
	assert(game.grove_returns==1 and game._count("grove_bar")==2 and game.region==-1)
	print("RELOAD OK")
	quit()
func gather(cell,item):
	var before=game._count(item)
	game._travel(Vector3(2.3,1.36,2) if cell.x==4 else Vector3(cell)+Vector3(0,.36,-1.72))
	game.camera.look_at(Vector3(cell))
	await physics_frame
	var hit={"collider":game.blocks[cell],"position":Vector3(cell)+Vector3.BACK*.5,"normal":Vector3.BACK}
	var tool="" if item=="wood" else "stone_pick"
	for i in game._hits_required(game.blocks[cell].get_meta("kind"),tool):
		game._apply_impact(hit,tool)
	await physics_frame
	await physics_frame
	if cell.y==2: game._travel(Vector3(5,1.36,5.28))
	game.camera.look_at(game.loot_nodes[-1].position+Vector3.UP*.32)
	game._use_or_inventory()
	print(game.loot,game.player.position,game.active_station,game._count(item))
	assert(game._count(item)==before+1,item)
	print("Collected ",item)
