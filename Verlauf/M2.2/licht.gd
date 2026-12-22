extends SceneTree

func _initialize():
	call_deferred("compare")

func compare():
	if not OS.get_user_data_dir().ends_with("M1-qB8KNe") or not load("res://menu.gd").SAVE_PREFIX.begins_with("user://licht-"):
		quit(2)
		return
	var tag = OS.get_cmdline_user_args()[0]
	seed(73)
	var menu = load("res://menu.tscn").instantiate()
	root.add_child(menu)
	await process_frame
	menu.find_children("*","Button",true,false)[0].pressed.emit()
	await process_frame
	var game = menu.get_child(-1)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	print("TEST ",tag," ",RenderingServer.get_current_rendering_method()," ",root.size," ",game.blocks.size())
	var views = [
		["Start",Vector3(0,1.35,10),0.,-.15],
		["Ufer",Vector3(-6,1.35,5),.59,-.38],
		["Wasser",Vector3(-6,-.65,1),.58,.12],
		["Halle",Vector3(19,-6.65,-6),0.,-.11]]
	for v in views:
		game.player.position=v[1]
		game.player.rotation.y=v[2]
		game.camera.rotation.x=v[3]
		for i in 50: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://"+tag+v[0]+".png")
	game._gain("keystone",1)
	print("READY ",game.reef.portals[0].visible)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://"+tag+"Tor.png")
	game._gain("keystone",-1)
	game.player.position=Vector3(-6,1.35,5)
	game.camera.rotation.x=-.27
	for i in 65: await process_frame
	for run in 3:
		var samples=[]
		var last=Time.get_ticks_usec()
		for frame in 120:
			game.player.rotation.y=.59+.68*sin(TAU*frame/120.0)
			await process_frame
			var now=Time.get_ticks_usec()
			samples.append((now-last)*.001)
			last=now
		samples.sort()
		print("RUN ",run+1," mean=%.2f p95=%.2f p99=%.2f" % [samples.reduce(func(a,b): return a+b)/120.,samples[113],samples[118]])
	if tag == "Spiel":
		game.player.position=Vector3(19,-6.65,-10.3)
		await physics_frame
		print("CLOSED ",not game.reef.portals[0].visible)
		game._gain("keystone",1)
		game._leave()
		await process_frame
		menu.find_children("*","Button",true,false)[0].pressed.emit()
		await process_frame
		game=menu.get_child(-1)
		print("RELOAD ",game.reef.portals[0].visible)
		game.player.position=Vector3(19,-6.65,-10.3)
		game._use_gate()
		print("TRAVEL ",game.venture_seed != 0, " stones ",game._count("keystone"))
		await process_frame
		game._recall()
		print("HOME ",game.venture_seed==0," closed ",not game.reef.portals[0].visible, " save ",not game.save_failed)
	quit()
