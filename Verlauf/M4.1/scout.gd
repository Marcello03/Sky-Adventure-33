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
	var a=game.venture_actors.get_child(-1)
	for foe in game.venture_actors.get_children(): foe.set_physics_process(false)
	assert(a.shooter)
	var hp=game.health
	a.damage_cooldown=0
	a._ranged(.3,12)
	assert(a.draw>0)
	await snap("Scout")
	a._ranged(1,12)
	a._ranged(1.3,12)
	assert(game.health==hp-2)
	print("HIT")
	for i in 3:
		game._travel(game.D.START)
		await physics_frame
		await physics_frame
		a.damage_cooldown=0
		a._ranged(.3,12)
		assert(a.draw>0)
		if i==0: game._travel(game.D.START+Vector3.RIGHT*2)
		await physics_frame
		await physics_frame
		if i==1:
			game._gain("shield",1)
			game.equipped[1]="shield"
			game._select_index(1)
			game.guard_side=1
			game.guard_time=.7
		if i==2:
			game.guard_time=0
			game._add_block(Vector3i(132,1,1),6)
			await physics_frame
			await physics_frame
		a._ranged(1,12)
		a._ranged(1.6,12)
		assert(game.health==hp-2)
		game.player.position.x=132
		print("DEFENCE ",i)
		if i==1: assert(game.guard_time==0)
	game._travel(Vector3(132,1.36,-.7))
	game.camera.rotation.x=-.17
	await snap("Watch")
	a.strike(30)
	assert(game.loot[-1].items.arrow==6)
	game._recall()
	assert(game.region==-1)
	print("REWARD RETURN OK")
	quit()
