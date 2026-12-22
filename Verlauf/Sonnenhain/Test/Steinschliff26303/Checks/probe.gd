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
	assert(OS.get_user_data_dir().ends_with("Sonnenhain-Burg-26304"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://burg-26304-") and restart==FileAccess.file_exists(menu._path(1)))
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
	assert(game.twin_layout)
	for body in game.blocks.values():assert(body.get_meta("kind")!=9)
	var mob=game.chickens[0]
	mob.bird.visible=true
	mob.bird.position=game.camera.global_position-game.camera.global_basis.z*.74-Vector3.UP*(.53 if mob.get("sheep",false) else .42)
	game.blades[0]=7
	game._apply_impact({},"sharp")
	assert(game.blades[0]==6)
	game._apply_impact({},"stone_axe")
	assert(game.blades[0]==4)
	mob.bird.hide()
	for kind in [2,3]:
		var cell=Vector3i(-5,-6,-21) if kind==3 else game.STARTER.LEDGE
		var body=game.blocks[cell]
		body.set_meta("kind",kind)
		var hit={"collider":body,"position":Vector3(cell)+Vector3.UP*.5,"normal":Vector3.UP}
		for n in 5:game._apply_impact(hit,"sharp")
		assert(game.blocks.has(cell))
		game._apply_impact(hit,"sharp")
		assert(not game.blocks.has(cell))
	print("COMBAT AND MINING PASS")
	quit()

var label="checks"
var restart=false
