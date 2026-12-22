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
	assert(OS.get_user_data_dir().ends_with("Sonnenhain-Fall-18022"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://fall-18022-") and restart==FileAccess.file_exists(menu._path(1)))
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
	var planted=stem+Vector3i.UP*2
	var other=Vector3i(-5,1,8)
	var crown=[]
	var wood=0
	for p in game.tree_supports:
		var parent=p
		while game.tree_supports.has(parent):
			if parent==stem:
				crown.append(p)
				if game.tree_shapes[p] is int and p!=planted: wood+=1
				break
			parent=game.tree_supports[parent]
	print("crown ",crown.size()," wood ",wood)
	assert(wood>6)
	if not restart:
		game._travel(Vector3(foot)+Vector3(-1.8,.36,1.7))
		game.equipped[0]=""
		game._select_index(0)
		await create_timer(.5).timeout
		assert(game._count("wood")==0)
		game.blocks[planted].set_meta("placed",true)
		game._refresh_block(planted)
		aim(stem)
		await snap("Whole")
		await strike(stem,"Cut")
		await strike(stem,"Notch")
		aim(stem)
		await create_timer(.15).timeout
		game._press(0)
		await create_timer(.28).timeout
		aim(stem+Vector3i.UP*3)
		await snap("Break")
		await create_timer(.38).timeout
		await snap("Fall")
		await create_timer(.9).timeout
		await snap("After")
	print("wood credited ",game._count("wood"))
	assert(game._count("wood")==wood)
	for p in crown:assert(game.blocks.has(p)==(p==planted))
	assert(game.blocks[planted].get_meta("placed"))
	assert(game.blocks.has(foot) and game.blocks.has(foot+Vector3i.BACK))
	assert(game.blocks.has(other+Vector3i.UP*5))
	if restart:
		var branch
		for p in game.tree_supports:
			if game.blocks.has(p) and game.blocks[p].get_meta("timber","")=="Bough" and game.tree_supports.values().has(p):
				branch=p
				break
		var parent=game.tree_supports[branch]
		game._chop_tree(game.blocks[branch],branch,"",{"position":Vector3(branch),"normal":Vector3.RIGHT})
		assert(game.blocks.has(parent) and not game.blocks.has(branch))
		for p in game.tree_supports:
			if game.tree_supports[p]==branch:assert(not game.blocks.has(p))
		assert(game._count("wood")==wood+1)
		print("BRANCH PASS")
		var roots=0
		for p in game.tree_supports:
			if game.tree_supports[p]==foot and game.blocks.has(p):roots+=1
		assert(roots>0)
		for i in 4:
			game._chop_tree(game.blocks[foot],foot,"",{"position":Vector3(foot),"normal":Vector3.RIGHT})
		assert(not game.blocks.has(foot))
		for p in game.tree_supports:
			if game.tree_supports[p]==foot:assert(not game.blocks.has(p))
		assert(game.blocks.has(planted) and game._count("wood")==wood+2+roots)
		print("ROOT PASS ",roots)
		await create_timer(1.4).timeout
	print("FELL PASS")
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
