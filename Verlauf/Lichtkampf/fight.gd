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
	game._start_venture(77,0)
	game._gain("grove_blade",1)
	game._gain("grove_vest",1)
	game._gain("shield",1)
	game.worn.append("grove_vest")
	game.equipped[0]="shield"
	game.equipped[1]="grove_blade"
	game._select_index(1)
	game._update_hud()
	var actors=game.venture_actors.get_children().slice(1)
	var boss=actors[0]
	var tactics=0
	for point in [Vector3(129,1.36,2),Vector3(135,1.36,2),Vector3(132,1.36,-2),Vector3(132,1.36,-7),Vector3(132,1.36,-11)]:
		game._travel(point)
		for i in 360:
			await physics_frame
			assert(not game.dead)
			var nearest=null
			var best=10.0
			for enemy in actors:
				if enemy.hp<=0: continue
				var dist=game.player.position.distance_to(enemy.position)
				if dist<best and not enemy._blocked(enemy.position+Vector3.UP,game.camera.global_position):
					best=dist
					nearest=enemy
			if nearest==null: break
			game.player.rotation.y=atan2(game.player.position.x-nearest.position.x,game.player.position.z-nearest.position.z)
			game.camera.look_at(nearest.position+Vector3.UP*(1.29 if nearest.boss else .99))
			if nearest.tell>0 and nearest.tell<.09 and game.energy>=42 and game.guard_time<=0:
				game._press(0)
				tactics+=1
			if best<3.02 and game.hands[1].progress>=.93 and game.energy>=17:
				game._press(1)
			if best>4.5 and i>80: break
			if boss.hp==0: break
		print("COURT ",point," health ",game.health," enemy hp ",actors.map(func(a):return a.hp))
		if boss.hp==0: break
	assert(boss.hp==0)
	print("BOSS DOWN shields ",tactics)
	game._travel(game.D.CHEST+Vector3(0,.86,-1.7))
	game.camera.look_at(game.D.CHEST+Vector3.UP*.33)
	game._use_or_inventory()
	assert(game.displayed_chest==game.salvage_chest)
	game._transfer("venture","grove_bar",true)
	game._close_panel()
	game._recall()
	assert(game._count("grove_bar")>0)
	game._leave()
	await process_frame
	menu._open(1,false)
	await process_frame
	game=menu.get_child(-1)
	assert(game.region==-1 and game._count("grove_bar")>0)
	print("LIVE LOOT RETURN RELOAD OK")
	quit()
