extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	print(OS.get_user_data_dir())
	if not OS.get_user_data_dir().ends_with("M1-qB8KNe"):
		quit(2)
		return
	var menu=load("res://menu.tscn").instantiate()
	root.add_child(menu)
	await process_frame
	menu.find_children("*","Button",true,false)[1].pressed.emit()
	await process_frame
	var game=menu.get_child(-1)
	for i in 15: await process_frame
	var key=InputEventKey.new()
	key.physical_keycode=KEY_W
	for i in 300:
		var t=float(i)
		game.player.rotation.y=-.86 + 2.01*smoothstep(12.,91.,t) - 1.15*smoothstep(103.,150.,t) + .41*smoothstep(230.,288.,t)
		game.camera.rotation.x=.38-.47*smoothstep(105.,147.,t)+.38*smoothstep(178.,245.,t)
		if i==150 or i==219:
			key.pressed=i==150
			Input.parse_input_event(key)
		if i%60==0: print(i,game.player.position)
		await process_frame
	quit()
