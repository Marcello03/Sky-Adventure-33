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
	assert(OS.get_user_data_dir().ends_with("Boden-Wiese-1916"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://wiese-") and restart==FileAccess.file_exists(menu._path(1)))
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
	await create_timer(2).timeout
	await view(Vector3(3.15,1.36,8.78),Vector3(5,.77,7),"Root")
	await view(Vector3(5.8,1.36,3.8),Vector3(7.5,.82,1.2),"Edge")
	await view(Vector3(8,1.36,6),Vector3(12,1.5,2),"Path")
	await view(Vector3(4,1.36,1),Vector3(6,.9,-2),"Bank")
	await view(Vector3(4,1.36,5),Vector3(5,1,1),"Hill")
	await view(Vector3(3,1.36,10),Vector3(-2,1,7),"Bench")
	print("cache ",game.mesh_cache.size())
	await view(Vector3(3,1.36,11),Vector3(5,0,11),"Flat")
	print("target ",game._target().collider.get_meta("cell"))
	if label=="vorher":
		print("BASELINE PASS")
		quit()
		return
	var cut=Vector3i(4,0,11)
	var side=cut+Vector3i.RIGHT
	var before=game.blocks[side].get_node("Visual").mesh
	var amount=game._count("grass")
	assert(game.blocks[cut].get_meta("kind")==1)
	if restart:
		assert(game.blocks[cut].get_meta("placed",false))
		assert(not game.blocks.has(Vector3i(5,1,8)))
		print("RELOAD PASS")
		quit()
		return
	game._travel(Vector3(3.1,1.36,11))
	await create_timer(.3).timeout
	aim(Vector3(4,.5,11))
	await create_timer(.15).timeout
	for i in 2:
		var hit=game._target()
		assert(hit.collider==game.blocks[cut])
		game._apply_impact(hit,"")
		await create_timer(.4).timeout
	assert(not game.blocks.has(cut) and game._count("grass")==amount+1)
	assert(game.blocks[side].get_node("Visual").mesh!=before)
	await snap("Dig")
	aim(Vector3(4.2,-.5,11))
	await create_timer(.2).timeout
	print("place ",game._target())
	game._use_selected("grass")
	await create_timer(.35).timeout
	assert(game.blocks.has(cut) and game._count("grass")==amount)
	assert(game.blocks[side].get_node("Visual").mesh==before)
	await snap("Filled")
	var ev=InputEventKey.new()
	ev.physical_keycode=KEY_W
	ev.pressed=true
	game.player.rotation.y=-PI*.5
	game.camera.rotation.x=-.27
	Input.parse_input_event(ev)
	for i in 38:await physics_frame
	await snap("Walk")
	ev.pressed=false
	Input.parse_input_event(ev)
	print("walk ",game.player.position)
	assert(game.player.position.x>5.1)
	var root_cell=Vector3i(5,1,8)
	var contact=Vector3i(4,0,8)
	var neighbor=game.blocks[contact].get_node("Visual")
	var original=neighbor.mesh
	var base=game.blocks[root_cell+Vector3i.DOWN].get_node("Visual")
	var old_base=base.mesh
	var wood=game.blocks[root_cell]
	assert(wood.get_meta("timber")=="Root")
	await view(Vector3(6.55,1.36,9.15),Vector3(5,.62,8),"Contact")
	game._break_block(root_cell,wood,4)
	await create_timer(.65).timeout
	assert(neighbor.mesh!=original and base.mesh!=old_base)
	await snap("Cleared")
	print("contact updated")
	game._save_island()
	print("PASS")
	quit()
func aim(at):
	var v=(at-game.camera.global_position).normalized()
	game.player.rotation.y=atan2(-v.x,-v.z)
	game.camera.rotation.x=asin(v.y)
func view(p,at,tag):
	game._travel(p)
	await create_timer(.32).timeout
	aim(at)
	print(tag," ",game.player.position)
	await snap(tag)
var label=OS.get_cmdline_user_args()[0]
var restart=label.ends_with("Reload")
