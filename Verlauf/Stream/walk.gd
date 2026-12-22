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
	assert(OS.get_user_data_dir().ends_with("Walk-DCnLsW"))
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
	game.notice.text=""
	game.set_physics_process(false)
	game.region=0
	stream=preload("res://window.gd").new(game,"user://stream-"+menu.SAVE_PREFIX.get_file(),not restart)
	stream.follow(Vector3(132,1,14))
	await drain()
	game._travel(Vector3(132,1.36,14))
	game.camera.rotation.x=-.14
	await physics_frame
	await physics_frame
	if not restart:
		assert(game.blocks.has(cut) and not game.blocks.has(build))
		stream.change(cut,-1)
		stream.change(build,7)
		await physics_frame
		await physics_frame
	check_edits()
	await snap("Restart" if restart else "Landing")
	var old=game.blocks[build].get_instance_id()
	await walk(-11)
	await drain()
	assert(not is_instance_id_valid(old) and not game.blocks.has(build))
	print("old block released ",old)
	await snap("Court")
	await walk(14)
	await drain()
	check_edits()
	assert(game.blocks[build].get_instance_id()!=old)
	await snap("Return")
	stream.times.sort()
	print("jobs ",stream.loaded," peak cells ",stream.peak_cells," slices ",stream.times.size()," us p95 ",stream.times[floori(stream.times.size()*.95)]," max ",stream.times.back()," stalls ",stalls)
	if restart:await scale_trial()
	print("RESTART OK" if restart else "FIRST OK")
	quit()

var restart=OS.get_cmdline_user_args().has("restart")
var stream
var stalls=0
const cut=Vector3i(131,0,11)
const build=Vector3i(133,1,11)

func check_edits():
	assert(not game.blocks.has(cut) and game.blocks[build].get_meta("kind")==7 and game.blocks[build].get_meta("placed"))
	var space=game.get_world_3d().direct_space_state
	for p in [cut,build]:
		var ray=PhysicsRayQueryParameters3D.create(Vector3(p)+Vector3.UP*3,Vector3(p)-Vector3.UP*3,1<<15)
		var hit=space.intersect_ray(ray)
		print("surface ",p," -> ",hit.get("position"))
		assert(hit.has("position") and abs(hit.position.y-(-.5 if p==cut else 1.5))<.01)

func drain():
	for i in 1200:
		if stream.idle():break
		stream.tick()
		await process_frame
	await physics_frame
	await physics_frame
	stream.audit()

func walk(goal):
	var player=game.player
	var dir=signf(goal-player.position.z)
	player.rotation.y=PI if dir>0 else 0
	for i in 1500:
		await physics_frame
		stream.follow(player.position)
		stream.tick()
		if abs(player.position.z-goal)<.07:return
		var next=player.position+Vector3(0,0,dir*1.0)
		var ready=stream.active.has(stream.key(Vector3i(next.round())))
		if not ready:stalls+=1
		player.velocity=Vector3(0,-1,dir*6 if ready else 0)
		player.move_and_slide()
		assert(abs(player.position.y-1.35)<.06)
	print("stuck ",player.position)
	assert(false)

func scale_trial():
	game._travel(Vector3(0,1.36,8))
	stream.desired.clear()
	await drain()
	assert(game.blocks.size()==stream.baseline)
	stream=preload("res://window.gd").new(game,"",false,true)
	var landing=Vector3(628,1.36,496)
	stream.follow(landing)
	await drain()
	game._travel(landing)
	game.camera.rotation.x=-.13
	await walk(400)
	await drain()
	await snap("Distance")
	await walk(496)
	await drain()
	assert(stream.peak_cells<=9*16*16*5)
	assert(stream.freed>0)
	print("scale peak ",stream.peak_cells," loads ",stream.loaded," stalls ",stalls," max us ",stream.times.max())
	print("SCALE OK")
