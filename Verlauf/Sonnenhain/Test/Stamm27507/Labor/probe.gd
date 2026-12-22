extends SceneTree
var menu
var game
func _initialize():
	call_deferred("run")
func snap(tag):
	for i in 1: await process_frame
	RenderingServer.force_draw(false)
	print(tag," ",root.get_texture().get_image().save_png("res://../"+label+tag+".png"))
func run():
	print(OS.get_user_data_dir())
	assert(OS.get_user_data_dir().ends_with("Sonnenhain-Ernte-27507"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://ernte-27507-") and restart==FileAccess.file_exists(menu._path(1)))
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
	print("before drop")
	root.size=Vector2i(1280,720)
	await create_timer(.15).timeout
	var drop=game.DROP.new()
	drop.items = {"sharp": 1}
	game.add_child(drop)
	drop.position=game.camera.global_position-game.camera.global_basis.z*2.15-Vector3.UP*.54
	drop.set_process(false)
	drop.floaters.global_rotation.y=game.player.rotation.y
	print("drop ready")
	await snap("Drop")
	drop.floaters.rotation.y+=1.1
	await snap("Edge")
	drop.free()
	game._gain("sharp",2)
	game.equipped[0]="sharp"
	game.equipped[1]="sharp"
	game._select_index(0)
	game._update_hud()
	aim(stem)
	await create_timer(.45).timeout
	await snap("Grip")
	for hand in [0,1]:
		game._press(hand)
		for i in 3:
			await create_timer(.045).timeout
			await snap("Swing"+str(hand)+str(i))
		await create_timer(.55).timeout
	assert(game.cut_wood.has(stem))
	for phase in [.12,.27,.38,.45,.49,.56,.65,.78,.92]:
		game.hands[1].progress=phase
		game._pose(1,0.)
		game.set_physics_process(false)
		await snap("Phase"+str(roundi(phase*100)))
		game.set_physics_process(true)
	game.hands[1].progress=1.
	game._press(0)
	game._press(1)
	await create_timer(.28).timeout
	await snap("Double")
	await create_timer(.5).timeout
	assert(not game.blocks.has(stem))
	print("DOUBLE OK")
	game.set_physics_process(false)
	for i in 2:
		game.hands[i].progress=.49
	for i in 2:game._pose(i,0.)
	await snap("Contact")
	game.hands[0].progress=1.
	game._pose(0,0.)
	for j in 29:
		game.hands[1].progress=float(j)/28.
		game._pose(1,0.)
		await snap("Frame%02d"%j)
	game.set_physics_process(true)
	game.chase.requested=true
	await create_timer(.25).timeout
	await snap("Back")
	game.chase.requested=false
	var key=InputEventKey.new()
	key.physical_keycode=KEY_W
	key.pressed=true
	Input.parse_input_event(key)
	await create_timer(.29).timeout
	print("PACE ",game.stone_pace)
	await snap("Walk")
	key.pressed=false
	Input.parse_input_event(key)
	await create_timer(.42).timeout
	game._gain("stone_axe",1)
	game.equipped[1]="stone_axe"
	game._update_hud()
	await create_timer(.5).timeout
	await snap("Tools")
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
