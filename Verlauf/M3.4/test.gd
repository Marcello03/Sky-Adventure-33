extends SceneTree

func _initialize():
	call_deferred("compare")

func compare():
	print(OS.get_user_data_dir())
	if not OS.get_user_data_dir().ends_with("Ward-oaa2oh") or not load("res://menu.gd").SAVE_PREFIX.begins_with("user://kit-"):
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
	assert(game.worn.is_empty())
	game._campaign_damage(3)
	assert(game.health==5)
	game.health=8
	for item in ["ingot","feather","plank","stick","storm_ingot"]:
		game._gain(item,10)
	for item in ["shield","boots","helm","guards","hammer"]:
		await make(game,item)
	for key in game.CRAFT.WEAR:
		game._equip(key)
	assert(game.worn.size()==4 and game._fall_damage(5)==0)
	game._equip("boots")
	assert(game._fall_damage(5)>0)
	game._equip("boots")
	game._campaign_damage(3)
	assert(game.health==7)
	game._equip("hammer")
	await snap("Gear")
	game._close_panel()
	assert(game._in_hand(0)=="hammer" and game._in_hand(1)=="hammer")
	assert(game._hits_required(2,"hammer")==1)
	await snap("Heavy")
	game.energy=100
	game._press(0)
	game._press(1)
	assert(game.energy==73)
	for i in 8: await physics_frame
	await snap("Windup",0)
	for i in 9: await physics_frame
	await snap("Swing",0)
	game._leave()
	await process_frame
	menu.find_children("*","Button",true,false)[0].pressed.emit()
	await process_frame
	game=menu.get_child(-1)
	game.set_process_unhandled_input(false)
	assert(game._paired() and game.worn.size()==4)
	print("save OK")
	game._select_index(3)
	game._update_hud()
	assert(not game._paired() and game._in_hand(0)=="stone_axe")
	game._inventory_panel()
	game._equip("storm_sword")
	game._change_hands(false)
	game._equip("shield")
	game._close_panel()
	await snap("Shield")
	game.energy=10
	game._press(0)
	assert(game.guard_time==0)
	game.energy=100
	game._press(0)
	for i in 58: await physics_frame
	assert(game.guard_time==0)
	game.energy=100
	game._press(0)
	await snap("Guard",3)
	var source=Node3D.new()
	game.add_child(source)
	source.global_position=game.player.global_position-game.player.global_basis.z
	var hp=game.health
	game._campaign_damage(3,source)
	assert(game.health==hp and game.energy==76)
	game._press(0)
	source.global_position=game.player.global_position+game.player.global_basis.z
	game._campaign_damage(3,source)
	assert(game.health==hp-1)
	await snap("Block",3)
	print("shield OK")
	game._inventory_panel()
	game._equip("hammer")
	game._close_panel()
	game.energy=100
	game._start_venture(73)
	var foe=game.venture_actors.get_child(1)
	foe.set_physics_process(false)
	foe.set_process(false)
	foe.global_position=game.player.global_position+Vector3(0,-.85,-1.8)
	game.camera.look_at(foe.global_position+Vector3.UP*1.29)
	for i in 3: await physics_frame
	var old=foe.hp
	game._press(0)
	for i in 25: await physics_frame
	assert(foe.hp==old-7)
	print("Boss ",old," -> ",foe.hp)
	game._recall()
	assert(game.venture_seed==0)
	game._inventory_panel()
	game._equip("armor")
	game._leave()
	await process_frame
	menu.find_children("*","Button",true,false)[0].pressed.emit()
	await process_frame
	game=menu.get_child(-1)
	assert("armor" not in game.worn)
	var legacy=ConfigFile.new()
	game._store_extra(legacy)
	legacy.erase_section_key("survival","worn")
	game._read_extra(legacy)
	assert(game.worn==["armor"])
	game._gain("armor",-1)
	assert(game.worn.is_empty())
	print("LEGACY OK")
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

func snap(tag,frames=12):
	for i in frames: await process_frame
	await RenderingServer.frame_post_draw
	print(tag,root.get_texture().get_image().save_png("res://"+tag+".png"))
