extends SceneTree

func _initialize():
	call_deferred("compare")

func compare():
	print(OS.get_user_data_dir())
	if not OS.get_user_data_dir().ends_with("Arsenal-AwqV3t") or not load("res://menu.gd").SAVE_PREFIX.begins_with("user://kit-"):
		quit(2)
		return
	assert(not FileAccess.file_exists(load("res://menu.gd").SAVE_PREFIX+"1.cfg"))
	seed(73)
	root.always_on_top=true
	var menu = load("res://menu.tscn").instantiate()
	root.add_child(menu)
	await process_frame
	menu.find_children("*","Button",true,false)[0].pressed.emit()
	await process_frame
	var game = menu.get_child(-1)
	game.set_process_unhandled_input(false)
	game.player.position=Vector3(0,1.35,10)
	game.camera.rotation.x=-.15
	for i in 15: await process_frame
	await snap("Start")
	for item in ["wood","stone","sharp","plank","stick","ingot","feather"]:
		game._gain(item,18)
	game.equipped=["stone_sword","stone_pick","stone_axe","iron_sword","iron_pick","iron_axe","","",""]
	game.hand_index=1
	game.focus_hand=1
	game.other_index=0
	for item in ["stone_sword","stone_pick","stone_axe","iron_sword","iron_pick","iron_axe","armor"]:
		await make(game,item)
	game._close_panel()
	await snap("Stein")
	game.hand_index=4
	game.other_index=3
	game._update_hud()
	await snap("Eisen")
	game.recipe_choice="storm_ingot"
	game._inventory_panel("furnace")
	game._craft_from_tray("storm_ingot","furnace")
	assert(game._count("storm_ingot")==0)
	assert(game._count("ingot")==6)
	game._gain("fragment",6)
	game._inventory_panel("furnace")
	await snap("Legierung")
	for i in 3: await make(game,"storm_ingot")
	await snap("Ofen")
	game.recipe_choice="storm_sword"
	game._inventory_panel("anvil")
	await snap("Aufwerten")
	game._close_panel()
	game._inventory_panel("hand")
	var picker=game.panel.find_children("*","OptionButton",true,false)[0]
	for i in picker.item_count:
		if "Amboss" in picker.get_item_text(i):
			picker.item_selected.emit(i)
	assert(game.browse_station=="anvil")
	game._select_recipe("storm_sword","hand")
	game._craft_from_tray("storm_sword","hand")
	assert(game._count("storm_sword")==0 and game._count("storm_ingot")==3)
	await snap("Vorschau")
	game._close_panel()
	for item in ["storm_sword","storm_pick","storm_axe"]:
		await make(game,item)
	assert(game._in_hand(0)=="storm_sword" and game._in_hand(1)=="storm_pick")
	assert(game._count("storm_ingot")==0 and game._count("fragment")==3)
	await snap("Amboss")
	game._close_panel()
	await snap("Sturm")
	game.other_index=2
	game.hand_index=5
	game._update_hud()
	await snap("Axt")
	game._campaign_damage(3)
	assert(game.health==6)
	print("armor OK")
	game._leave()
	await process_frame
	menu.find_children("*","Button",true,false)[0].pressed.emit()
	await process_frame
	game=menu.get_child(-1)
	assert(game._in_hand(1)=="storm_axe" and game._count("armor")==1)
	game.set_process_unhandled_input(false)
	print("reload OK")
	game._spawn_loot(game.player.position,{"storm_sword":1,"storm_ingot":1})
	for piece in game.loot_nodes[-1].floaters.get_children():
		assert(piece.get_child_count()>0 and not piece is Sprite3D)
	print("Loot OK")
	for kind in [3,4,8]:
		var cell=Vector3i(1,4,8)
		assert(not game.blocks.has(cell))
		game._add_block(cell,kind)
		game._refresh_neighbors(cell)
		var tool="storm_axe" if kind==4 else "storm_pick"
		var hit={"collider":game.blocks[cell],"position":Vector3(cell)+Vector3.BACK*.5,"normal":Vector3.BACK}
		game._apply_impact(hit,tool)
		print(kind," mined ", not game.blocks.has(cell))
		assert(not game.blocks.has(cell))
		await physics_frame
	game.other_index=3
	game.hand_index=4
	game._update_hud()
	game.player.position=Vector3(19,-6.65,-10.3)
	game.camera.rotation.x=0
	for i in 55: await physics_frame
	game.camera.rotation.x=-.08
	await snap("Hoehle")
	game._start_venture(73)
	var foe=game.venture_actors.get_child(1)
	foe.set_physics_process(false)
	foe.set_process(false)
	foe.global_position=game.player.global_position+Vector3(0,-.85,-1.8)
	game.camera.look_at(foe.global_position+Vector3.UP*1.29)
	for i in 3: await physics_frame
	var old=foe.hp
	game._press(0)
	for i in 14: await physics_frame
	assert(foe.hp==old-5)
	print("Boss ",old," -> ",foe.hp)
	game._recall()
	print("HOME ",game.venture_seed==0)
	quit()

func make(game,item):
	var station=game.CRAFT.RECIPES[item][0]
	var old=game._count(item)
	game.recipe_choice=item
	game._inventory_panel(station)
	game._craft_from_tray(item,station)
	assert(game._count(item)>old)
	for i in 3: await process_frame
	print(item,game.panel.get_child(0).get_global_rect())
	assert(root.get_visible_rect().encloses(game.panel.get_child(0).get_global_rect()))

func snap(tag):
	for i in 28: await process_frame
	await RenderingServer.frame_post_draw
	print(tag,root.get_texture().get_image().save_png("res://"+tag+".png"))
