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
	assert(OS.get_user_data_dir().ends_with("Sonnenhain-Ernte-171051"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://ernte-171051-") and restart==FileAccess.file_exists(menu._path(1)))
	root.add_child(menu)
	await process_frame
	if not restart:
		menu._select("kind",2)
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
	game._travel(Vector3(foot)+Vector3(-1.8,.36,1.7))
	game.equipped[0]=""
	game._select_index(0)
	await create_timer(.5).timeout
	print("hand ",game._in_hand(0)," player ",game.player.position)
	aim(stem)
	await snap("Whole")
	var count=game._count("wood")
	if not restart:
		assert(game.blocks[foot+Vector3i.BACK].get_meta("timber")=="Root")
		game._travel(Vector3(3.45,1.36,8.))
		game.player.rotation.y=-PI*.5
		await create_timer(.2).timeout
		var key=InputEventKey.new()
		key.physical_keycode=KEY_W
		key.pressed=true
		Input.parse_input_event(key)
		var peak=0.
		for i in 45:
			await physics_frame
			peak=maxf(peak,game.player.position.y)
		key.pressed=false
		Input.parse_input_event(key)
		print("root crossing ",game.player.position," peak ",peak)
		assert(game.player.position.x>6. and peak>1.45)
		game._travel(Vector3(foot)+Vector3(-1.8,.36,1.7))
		await create_timer(.4).timeout
		await strike(stem,"Chips")
		assert(game.cut_wood.get(stem)==3)
		game._refresh_block(stem)
		await snap("First")
		await strike(stem,"More")
		assert(game.cut_wood[stem]==6)
		await snap("Second")
		game._save_island()
		print("CUT PASS")
	else:
		assert(game.cut_wood[stem]==6)
		await strike(stem,"Break")
		assert(not game.blocks.has(stem) and game._count("wood")==count+1)
		aim(foot)
		for i in 4:
			await strike(foot,"Base"+str(i))
			await snap("Rest"+str(i))
		assert(not game.blocks.has(foot) and game._count("wood")==count+2)
		var next=stem+Vector3i.UP
		await strike(next,"Fist")
		assert(game.cut_wood[next]==3)
		game._gain("iron_axe",1)
		game.equipped[0]="iron_axe"
		game._refresh_held()
		await strike(next,"Axe")
		assert(not game.blocks.has(next) and game._count("wood")==count+3)
		for name in ["Bough","Tip","Root","Spire","Foot"]:
			var candidate=null
			for body in game.blocks.values():
				if body.get_meta("timber","")==name:
					candidate=body
					break
			assert(candidate!=null)
			var pos=candidate.get_meta("cell")
			var tool="stone_axe" if name=="Foot" else ""
			var expected={"Bough":1,"Tip":2,"Root":2,"Spire":2,"Foot":3}[name]
			var before=game._count("wood")
			for n in expected:
				assert(game.blocks.has(pos))
				game._chop_tree(candidate,pos,tool,{"position":Vector3(pos)+Vector3.RIGHT*.4,"normal":Vector3.RIGHT})
			assert(not game.blocks.has(pos) and game._count("wood")==before+1)
			print(name," ",tool," ",expected," OK")
		await create_timer(.6).timeout
		print("RELOAD PASS")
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
