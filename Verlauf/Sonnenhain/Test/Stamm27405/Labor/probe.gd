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
	assert(OS.get_user_data_dir().ends_with("Sonnenhain-Ernte-27405"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://ernte-27405-") and restart==FileAccess.file_exists(menu._path(1)))
	root.add_child(menu)
	await process_frame
	if not restart:
		menu._select("kind",0)
		await create_timer(.4).timeout
		menu._select("scarf",1)
		menu._select("hair",2)
		menu._select("coat",1)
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
	assert(game.profile.scarf==1 and game.profile.kind==0 and game.profile.eyes==3 and game.profile.coat==1)
	if restart:
		assert(game._count("sharp")==2)
		print("RELOAD PASS")
		quit()
		return
	aim(stem)
	for item in ["","stone_axe","iron_pick","stone_sword"]:
		if item!="":game._gain(item,2)
		if item=="bow":game._gain("arrow",4)
		game.equipped[0]=item
		if item=="stone_axe":game._gain("torch",2)
		game.equipped[1]="torch" if item=="stone_axe" else item
		game._select_index(0)
		game._update_hud()
		await create_timer(.16).timeout
		await snap("Look"+item)
		if item in ["","stone_axe"]:
			var key=InputEventKey.new()
			key.keycode=KEY_B
			key.pressed=true
			game._unhandled_input(key)
			await create_timer(.38).timeout
			print("CHASE ",game.chase.current)
			await snap("Back"+item)
			game._unhandled_input(key)
			await create_timer(.1).timeout
	game._gain("sharp",2)
	game.equipped[0]="sharp"
	game.equipped[1]="sharp"
	game._select_index(0)
	game._update_hud()
	aim(stem)
	await create_timer(.45).timeout
	await snap("Grip")
	game.chase.requested=true
	for hand in [0,1]:
		game._press(hand)
		for i in 6:
			await create_timer(.045).timeout
			await snap("Swing"+str(hand)+str(i))
		await create_timer(.55).timeout
	assert(game.cut_wood.has(stem))
	game.chase.requested=false
	await create_timer(.1).timeout
	for phase in [.27,.49,.65]:
		game.hands[1].progress=phase
		game._pose(1,0.)
		game.set_physics_process(false)
		await snap("Phase"+str(roundi(phase*100)))
		game.set_physics_process(true)
	game.hands[1].progress=1.
	game._gain("stone_axe",1)
	game.equipped[1]="stone_axe"
	game._update_hud()
	await create_timer(.5).timeout
	await snap("Tools")
	game.chase.requested=true
	var barrier=StaticBody3D.new()
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=Vector3(4,4,.25)
	barrier.add_child(col)
	game.add_child(barrier)
	barrier.global_transform=game.camera.global_transform.translated_local(Vector3(0,0,1.2))
	await create_timer(.25).timeout
	await snap("Wall")
	assert(game.camera.current)
	barrier.queue_free()
	game.camera.rotation.x=-.23
	await create_timer(.6).timeout
	assert(game.chase.current)
	print("WALL OK")
	var k=InputEventKey.new()
	k.physical_keycode=KEY_W
	k.pressed=true
	Input.parse_input_event(k)
	for i in 4:
		await create_timer(.09).timeout
		await snap("Run"+str(i))
	k.pressed=false
	Input.parse_input_event(k)
	await snap("Close")
	game._inventory_panel("hand")
	await create_timer(.35).timeout
	await snap("Pack")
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
