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
	assert(OS.get_user_data_dir().ends_with("Live-tDYRL5"))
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
	await create_timer(1.2).timeout
	assert(not game.load_failed)
	if quick:
		press(KEY_L,true)
		await physics_frame
		press(KEY_L,false)
		await create_timer(.4).timeout
		w=game.live_window
		await settle()
		assert(game.woodland and game._count("plank")>=12)
		print("quick active ",game.venture_actors.get_child_count()," pick ",game._in_hand(1))
		await snap("Quick")
		await walk(7.25)
		var seam=Vector3i(133,0,8)
		var count=game._count("brick")
		aim(Vector3(seam)+Vector3.UP*.5)
		print("boundary ",game._target().collider.position," phase ",w.job.get("phase"))
		assert(game._target().collider==game.blocks[seam] and not w.idle())
		for i in 3:
			click()
			if i==0:
				game._save_island()
				var data=ConfigFile.new()
				assert(data.load(game._path())==OK)
				var seen=game.validated_blocks(data)
				var total=0
				for cells in w.index.values():
					for p in cells:
						assert(seen.has(p) and seen[p]==cells[p][0])
						total+=1
				print("mid-load snapshot ",total)
			await create_timer(.64).timeout
		assert(not game.blocks.has(seam) and game._count("brick")==count+1)
		assert(not w.index[w.key(seam)].has(seam))
		print("boundary pickup OK active actors ",game.venture_actors.get_child_count())
		await snap("Seam")
		game._return_review()
		game._confirm_home()
		await physics_frame
		assert(game.live_window==null and game.venture_seed==0)
		print("QUICK OK")
		quit()
		return
	if not restart:
		game._start_venture(77,0)
	w=game.live_window
	assert(w!=null)
	for actor in game.venture_actors.get_children():actor.set_physics_process(false)
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	await settle()
	print("start ",game.player.position," keys ",w.active.size())
	if not restart:
		game._gain("stone_pick",1)
		game._gain("plank",3)
		game.stations[station]="bench"
		game._add_station_visual(station,"bench")
		game._spawn_loot(Vector3(132,.51,12.6),{"gold":7})
		await equip("stone_pick")
		aim(Vector3(cut)+Vector3.UP*.5)
		print("target ",game._target().collider.position," kind ",game.blocks[cut].get_meta("kind"))
		for i in 3:
			click()
			await create_timer(.7).timeout
		print("cut ",game.blocks.has(cut)," brick ",game._count("brick"))
		assert(not game.blocks.has(cut))
		await equip("plank")
		aim(Vector3(build)+Vector3(0,-.51,0))
		print("placing ",game._target().collider.position)
		click()
		await create_timer(.5).timeout
		print("plank ",game._count("plank"))
	if restart:
		assert(not game.blocks.has(build))
		await walk(14)
		await settle()
		verify()
		await snap("Returned")
		pickup()
		var gold=game._count("gold")
		game._save_island()
		var saved=ConfigFile.new()
		assert(saved.load(game._path())==OK and saved.get_value("survival","loot").is_empty())
		assert(game._count("gold")==gold)
		print("SECOND OK")
		quit()
		return
	verify()
	await snap("Built")
	var id=game.blocks[build].get_instance_id()
	var drop=game.loot_nodes.back().get_instance_id()
	var bench=game.station_nodes[station].get_instance_id()
	var plant=find_growth()
	var plant_id=game.blocks[plant].get_node("WildGrowth").get_instance_id()
	print("plant ",plant)
	await walk(-10)
	await settle()
	print("away ",w.freed," valid ",is_instance_id_valid(id)," loot ",game.loot_nodes.back())
	assert(not is_instance_id_valid(bench) and not is_instance_id_valid(plant_id))
	assert(not is_instance_id_valid(id) and not is_instance_id_valid(drop))
	game._save_island()
	assert(not game.save_failed)
	print("FIRST OK")
	quit()

func find_growth():
	for p in game.blocks:
		if p.x>100 and p.z>=8 and game.blocks[p].has_node("WildGrowth"):return p
	return null

var quick=OS.get_cmdline_user_args().has("quick")
var restart=OS.get_cmdline_user_args().has("restart")
var w
const station=Vector3i(130,1,12)
const cut=Vector3i(131,0,11)
const build=Vector3i(133,1,11)
func settle():
	for i in 600:
		await physics_frame
		if w.idle():break
	assert(w.idle())
	for i in 5:await physics_frame
func verify():
	assert(not game.blocks.has(cut) and game.blocks[build].get_meta("placed"))
	assert(game._count("plank")==2 and game._count("brick")==1)
	assert(is_instance_valid(game.loot_nodes.back()))
	assert(game.station_nodes.has(station))
	assert(find_growth()!=null)
	print("verified terrain and inventory")
func equip(item):
	game.equipped[1]=item
	game._select_index(1)
	game._update_hud()
	await create_timer(.5).timeout
func aim(at):
	var v=at-game.camera.global_position
	game.player.rotation.y=atan2(-v.x,-v.z)
	game.camera.rotation.x=asin(v.normalized().y)
func click():
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_RIGHT
	event.pressed=true
	game._unhandled_input(event)
	event.pressed=false
	game._unhandled_input(event)
func press(code,down):
	var ev=InputEventKey.new()
	ev.keycode=code
	ev.physical_keycode=code
	ev.pressed=down
	Input.parse_input_event(ev)
func walk(goal):
	var dir=signf(goal-game.player.position.z)
	game.player.rotation.y=PI if dir>0 else 0
	game.camera.rotation.x=-.13
	press(KEY_W,true)
	for i in 520:
		await physics_frame
		if i==20:print("W ",Input.is_physical_key_pressed(KEY_W)," moving ",game.player.position)
		if (goal-game.player.position.z)*dir<=.06:break
	press(KEY_W,false)
	await physics_frame
	print("walk ",game.player.position)
	assert(abs(game.player.position.z-goal)<.3)
func pickup():
	aim(game.loot.back().position+Vector3.UP*.32)
	var n=game._count("gold")
	game._use_or_inventory()
	assert(game._count("gold")==n+7)
	print("pickup OK")
