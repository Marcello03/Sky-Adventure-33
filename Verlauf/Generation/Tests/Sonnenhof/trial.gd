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
	assert(OS.get_user_data_dir().ends_with("Sun-Z85pkY"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://kit-") and restart==FileAccess.file_exists(menu._path(1)))
	root.add_child(menu)
	await process_frame
	if not restart:
		menu._select("kind",2)
		menu._select("eyes",3)
		menu.world_name.text="Lichtfels"
		await snap("Create")
	menu._open(1,not restart)
	await process_frame
	game=menu.get_child(-1)
	game.set_process_unhandled_input(false)
	await create_timer(1.2).timeout
	await create_timer(1.15).timeout
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if not restart:
		game._start_venture(77,0)
		game._gain("stone_sword",1)
		game.equipped[0]="stone_sword"
		game._select_index(0)
		game._update_hud()
	await travel(Vector3(237.6,1.36,12))
	var sun=game.sun_court
	assert(sun!=null)
	if not restart:
		aim(Vector3(246,2.4,12))
		await snap("Entry")
		await travel(Vector3(244,1.36,12))
		await use(2)
		assert(not game.venture_health.has("sun_loot"))
		await travel(Vector3(240,1.36,10))
		await use(0)
		assert(sun.wolves.size()==1)
		await snap("Flame")
		await fight(sun.wolves[0])
		assert(game.venture_health["6"]==0)
		await travel(Vector3(196,1.36,12))
		assert(game.sun_court==null)
		await travel(Vector3(242,1.36,12))
		assert(game.sun_court.wolves.is_empty())
		game._save_island()
		print("FIRST OK")
	else:
		assert(game.venture_health["6"]==0)
		if game.venture_health.has("sun_loot"):
			await travel(Vector3(244,1.36,12))
			await use(2)
			assert(game._count("grove_bar")==2 and game.venture_health.has("sun_secret"))
			game._return_review()
			game._confirm_home()
			assert(game.sun_court==null and game._count("grove_bar")==2)
			print("HOME OK")
		else:
			await travel(Vector3(244,1.36,14))
			await use(1)
			await fight(sun.wolves[0])
			assert(sun.unlocked())
			await travel(Vector3(244,1.36,12))
			await use(2)
			await create_timer(.5).timeout
			await snap("Treasure")
			await use(2)
			assert(game._count("grove_bar")==2)
			await travel(Vector3(248.5,1.36,12))
			var before=game._count("fragment")
			await use(3)
			assert(game._count("fragment")==before+2)
			print("REWARD OK")
	quit()
var restart=OS.get_cmdline_user_args().has("restart")

func travel(at):
	game._travel(at)
	await physics_frame
	await physics_frame
	for i in 1200:
		if game.live_window.idle():break
		await physics_frame
	assert(game.live_window.idle())
	print("travel ",game.player.position)

func aim(at):
	var v=at-game.camera.global_position
	game.player.rotation.y=atan2(-v.x,-v.z)
	game.camera.rotation.x=asin(v.normalized().y)

func use(i):
	var s=game.sun_court
	aim([s.FIRES[0]+Vector3.UP,s.FIRES[1]+Vector3.UP,s.ALTAR+Vector3.UP,s.HIDDEN][i])
	await create_timer(.18).timeout
	print("aim ",game.camera.global_position," facing ",-game.camera.global_basis.z)
	print("focus ",s.focus())
	assert(s.focus()==i)
	var ev=InputEventKey.new()
	ev.keycode=KEY_E
	ev.pressed=true
	game._unhandled_input(ev)
	await physics_frame

func fight(wolf):
	for frame in 330:
		if wolf.hp==0:break
		aim(wolf.position+Vector3.UP*.99)
		if frame%29==0 and wolf.position.distance_to(game.player.position)<3:
			game._press(0)
		if frame==36:await snap("Wolf")
		await physics_frame
	print("fight ",wolf.hp," hero ",game.health)
	assert(wolf.hp==0 and game.health>0)
