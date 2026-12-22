extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	assert(OS.get_user_data_dir().ends_with("Realms-1Cmlwd"))
	var menu=load("res://menu.tscn").instantiate()
	root.add_child(menu)
	for i in 4:
		menu._select("kind",i)
		menu._select("style",i%3)
		menu._select("eyes",i)
		for j in 6: await process_frame
		await RenderingServer.frame_post_draw
		print(root.get_texture().get_image().save_png("res://hero%d.png"%i))
	menu.hero.yaw=PI
	for j in 4: await process_frame
	await RenderingServer.frame_post_draw
	print(root.get_texture().get_image().save_png("res://back.png"))
	quit()
