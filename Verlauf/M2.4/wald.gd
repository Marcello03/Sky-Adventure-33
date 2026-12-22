extends SceneTree

func _initialize():
	call_deferred("compare")

func compare():
	if not OS.get_user_data_dir().ends_with("Kronen-eiM8U0") or not load("res://menu.gd").SAVE_PREFIX.begins_with("user://wald-"):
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
	game.hand_index=1
	game._update_hud()
	print("TEST ",tag," ",RenderingServer.get_current_rendering_method()," ",root.size," ",game.blocks.size())
	var views = [
		["Start",Vector3(0,1.35,10),0.,-.15],
		["Hain",Vector3(0,1.35,10),1.19,.34],
		["Kamm",Vector3(0,1.35,10),-.83,.4],
		["Ufer",Vector3(-6,1.35,5),.59,.16],
		["Wald",Vector3(0,1.35,-1),.32,.26],
		["Stamm",Vector3(-3,1.35,10),.79,.27],
		["Farne",Vector3(-3,1.35,10),.79,-.37]]
	for v in views:
		game.player.position=v[1]
		game.player.rotation.y=v[2]
		game.camera.rotation.x=v[3]
		for i in 16: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://"+tag+v[0]+".png")
	game.player.position=Vector3(0,1.35,10)
	game.camera.rotation.x=.31
	for i in 65: await process_frame
	for run in 4:
		if run == 3:
			for light in game.find_children("*","DirectionalLight3D",true,false):
				print("Shadow test ",light.shadow_enabled)
				light.shadow_enabled=false
			for n in 30: await process_frame
		var draws=0
		var prim=0
		var samples=[]
		var last=Time.get_ticks_usec()
		for frame in 120:
			game.player.rotation.y=1.27*sin(TAU*frame/120.0)
			await process_frame
			var now=Time.get_ticks_usec()
			samples.append((now-last)*.001)
			last=now
			draws+=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			prim+=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
			if tag=="Test" and run==2 and frame in [12,43,72,104]:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://"+tag+str(frame)+".png")
				last=Time.get_ticks_usec()
		samples.sort()
		print("Draws ",draws/120," primitives ",prim/120)
		print("RUN ",run+1," mean=%.2f p95=%.2f p99=%.2f" % [samples.reduce(func(a,b): return a+b)/120.,samples[113],samples[118]])
	if tag == "Test":
		var trees = {}
		var fern_count = 0
		for cell in game.tree_shapes:
			var style=game.tree_shapes[cell]
			if style is String:
				trees[style]=trees.get(style,0)+1
		for plant in game.plants.values():
			if plant.mesh==game.FOREST.model("fern"): fern_count+=1
		print("CROWNS ",trees," FERNS ",fern_count)
		var leaf=Vector3i(-5,7,8)
		var trunk=Vector3i(-5,2,8)
		var stable=Vector3i(5,7,7)
		var previous=game.blocks[stable].get_node("Visual").transform
		for cell in [leaf,trunk]:
			var block=game.blocks[cell]
			print("MINE ",cell," ",block.get_meta("kind"))
			for hit in 4:
				if not game.blocks.has(cell): break
				game._apply_impact({"collider":block,"position":Vector3(cell)+Vector3.BACK*.5,"normal":Vector3.BACK},"stone_axe")
		print("REMOVED ",not game.blocks.has(trunk),not game.blocks.has(leaf)," drops ",game.loot.size())
		game._leave()
		await process_frame
		menu.find_children("*","Button",true,false)[0].pressed.emit()
		await process_frame
		game=menu.get_child(-1)
		print("RELOAD ",not game.blocks.has(trunk),not game.blocks.has(leaf)," same ",previous==game.blocks[stable].get_node("Visual").transform)
		game._gain("keystone",1)
		game.player.position=Vector3(19,-6.65,-10.3)
		game._use_gate()
		print("VENTURE ",game.venture_seed!=0)
		await process_frame
		game._recall()
		print("HOME ",game.venture_seed==0," saved ",not game.save_failed)
	quit()
