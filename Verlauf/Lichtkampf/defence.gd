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
	var enemies=game.venture_actors.get_children()
	var wolf=enemies[2]
	var boss=enemies[1]
	var scout=enemies[-1]
	game._travel(Vector3(129,1.36,2))
	for i in 130:
		await physics_frame
		if wolf.tell>0:
			await snap("Wolf")
			break
	print("wolf ",wolf.position," ",wolf.tell)
	assert(wolf.tell>0)
	game._travel(Vector3(127,1.36,3))
	await create_timer(1.2).timeout
	print("DODGE ",game.health)
	game._travel(Vector3(132,1.36,-7))
	await create_timer(.35).timeout
	await snap("Pack")
	await create_timer(2.5).timeout
	print("ACTIVE ",game.health," ",boss.position," ",boss.attack_cycle)
	assert(not game.dead)
	for enemy in enemies: enemy.set_physics_process(false)
	game._travel(Vector3(132,1.36,6))
	game._gain("shield",1)
	game._gain("stone_sword",1)
	game.equipped[0]="shield"
	game.equipped[1]="stone_sword"
	game._select_index(1)
	game._update_hud()
	game.energy=100
	game.hurt_delay=0
	wolf.position=Vector3(132,.5,4.5)
	game.camera.look_at(wolf.position+Vector3.UP*.99)
	game._press(0)
	var before=game.health
	wolf._contact()
	assert(wolf.stunned>0 and game.health==before)
	await snap("Parry")
	assert(game._attack_animal("stone_sword") and wolf.hp==0)
	print("PARRY COUNTER OK")
	var flank=enemies[3]
	flank.position=Vector3(135,.5,5)
	flank.waypoint=flank.position
	game._travel(Vector3(135,1.36,0))
	game._add_block(Vector3i(135,1,3),6)
	game._scan_ground()
	flank.tracking=2
	for i in 230:
		flank._walk(game.player.position,.016)
		assert(flank._free(flank.position))
	print("PATH ",flank.position)
	assert(flank.position.z<1.6)
	game._recall()
	print("RETURN OK")
	quit()
