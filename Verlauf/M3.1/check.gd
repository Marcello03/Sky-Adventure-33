extends SceneTree

func _initialize():
	call_deferred("compare")

func compare():
	print(OS.get_user_data_dir())
	if not OS.get_user_data_dir().ends_with("Pack-AccPkn") or not load("res://menu.gd").SAVE_PREFIX.begins_with("user://pack-"):
		quit(2)
		return
	var tag = "Werkbank"
	seed(73)
	root.always_on_top=true
	var menu = load("res://menu.tscn").instantiate()
	root.add_child(menu)
	await process_frame
	menu.find_children("*","Button",true,false)[0].pressed.emit()
	await process_frame
	var game = menu.get_child(-1)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	game.hand_index=1
	game._update_hud()
	for i in 12: await process_frame
	for item in ["wood","stone","bench","leaves","plank","feather","pebble","torch","stone_axe","iron_sword","sharp","mushroom","gold","brick","ingot","ore","fragment","cooked"]:
		game._gain(item,5-game._count(item))
	game.recipe_choice="bench"
	game._inventory_panel("hand")
	for f in 22: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://"+OS.get_cmdline_user_args()[0]+".png")
	for i in range(1,4):
		game._filter_pack(i)
		await process_frame
		for tile in game.panel.find_children("*","Button",true,false):
			if tile.get("item") and tile.index<0: assert(game._group(tile.item)==i)
	print("Filters OK")
	game._filter_pack(0)
	for n in 5: await process_frame
	var before=game._count("bench")
	var planks=game._count("plank")
	for b in game.panel.find_children("*","Button",true,false):
		if b.text=="Herstellen":
			var pt=b.get_global_rect().get_center()
			for pressed in [true,false]:
				var event=InputEventMouseButton.new()
				event.position=pt
				event.button_index=MOUSE_BUTTON_LEFT
				event.pressed=pressed
				root.push_input(event,true)
				await process_frame
			break
	assert(game._count("bench")==before+1 and game._count("plank")==planks-4)
	print("Craft OK")
	game._close_panel()
	game._gain("plank",-game._count("plank"))
	game._inventory_panel("hand")
	game._craft_from_tray("bench","hand")
	assert(game._count("bench")==before+1)
	print("Missing OK")
	for key in game.CRAFT.RECIPES:
		var station=game.CRAFT.RECIPES[key][0]
		game.recipe_choice=key
		game._inventory_panel(station)
		for n in 12: await process_frame
		var rect=game.panel.get_child(0).get_global_rect()
		print(key," ",rect)
		assert(root.get_visible_rect().encloses(rect))
		if key in ["keystone","stone_axe","stone_sword","iron_pick"]:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://"+key+".png")
	game._select_recipe("stone_axe","hand")
	game._stage_ingredient("wood","hand")
	assert(game.staged.get("wood")==1)
	for tile in game.panel.find_children("*","Button",true,false):
		if tile.get("index")==8:
			var drag={"rucksack_item":"bench"}
			assert(tile._can_drop_data(Vector2.ZERO,drag))
			tile._drop_data(Vector2.ZERO,drag)
			break
	assert(game.equipped[8]=="bench")
	game._close_panel()
	game._leave()
	await process_frame
	menu.find_children("*","Button",true,false)[0].pressed.emit()
	await process_frame
	game=menu.get_child(-1)
	assert(game.equipped[8]=="bench" and game._count("bench")==before+1)
	print("Tray, equip and reload OK")
	for k in game.CRAFT.LABELS:
		game._gain(k,100)
	game._inventory_panel("hand")
	for n in 18: await process_frame
	var grid=game.panel.find_children("*","GridContainer",true,false)[0]
	print("Full ",grid.get_child_count()," ",grid.size," area ",grid.get_parent().size)
	assert(grid.get_child_count()==game.CRAFT.LABELS.size())
	assert(grid.size.x<=grid.get_parent().size.x)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://Full.png")
	quit()
