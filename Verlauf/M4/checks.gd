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
	assert(OS.get_user_data_dir().ends_with("Realms-1Cmlwd"))
	menu=load("res://menu.tscn").instantiate()
	assert(menu.SAVE_PREFIX.begins_with("user://kit-") and not FileAccess.file_exists(menu._path(1)))
	root.add_child(menu)
	await process_frame
	menu._select("kind",2)
	menu._select("eyes",3)
	menu.world_name.text="Lichtfels"
	await snap("Create")
	menu._open(1,true)
	await process_frame
	game=menu.get_child(-1)
	game.set_process_unhandled_input(false)
	await create_timer(1.1).timeout
	game.player.rotation.y=0
	game._travel(Vector3(-.2,1.35,15.5))
	game.camera.look_at(game.D.DOCK+Vector3.UP*1.7)
	await snap("Ship")
	game._travel(Vector3(18,-6.62,-8.5))
	game.camera.look_at(game.D.PORTAL+Vector3.UP*1.52)
	await snap("Cave")
	game._gain("fragment",1)
	game._gain("ore",1)
	game._inventory_panel()
	game._equip("fragment")
	game._change_hands(false)
	game._equip("ore")
	game._close_panel()
	game.notice_time=0
	await snap("Finds")
	game._gain("stone_pick",2)
	game._inventory_panel()
	game._equip("stone_pick")
	game._change_hands(false)
	game._equip("stone_pick")
	game._close_panel()
	for i in 2: assert(game._in_hand(i)=="stone_pick")
	await snap("Picks")
	for i in 2:
		game.hands[i].windup=.11+.02*i
	game._mine(.01,{},false)
	assert(game.hands[0].windup==game.hands[1].windup)
	var vein=Vector3i(14,-7,-8)
	var hit={"collider":game.blocks[vein],"position":Vector3(14,-7,-7.5),"normal":Vector3.BACK}
	for i in 2: game.hands[i].target=hit.collider
	game._mine(.15,hit,false)
	assert(game.block_hits[vein]==2)
	game._apply_impact(hit,"stone_pick")
	assert(not game.blocks.has(vein) and game.loot[-1].items.fragment==1)
	print("DOUBLE PICK HIT OK")
	game._gain("hammer",1)
	game._select_index(3)
	game._inventory_panel()
	game._equip("hammer")
	assert(game._paired() and game._in_hand(0)=="hammer" and game._in_hand(1)=="hammer")
	game._close_panel()
	for i in 5:
		game._select_index(2*i+1)
		assert(game.other_index==2*i)
	game._select_index(1)
	assert(game._in_hand(0)=="stone_pick")
	print("HANDS OK")
	for k in ["wood","feather","stick"]: game._gain(k,24)
	for id in 4:
		var base=game.REALMS.IDS[id]
		game._start_venture(78+id,id)
		for foe in game.venture_actors.get_children(): foe.set_physics_process(false)
		var boss=game.venture_actors.get_child(1)
		game._chest_panel("venture")
		assert(game.displayed_chest==null)
		game._close_panel()
		if id==0:
			var start=game.health
			boss.heavy_attack=true
			game._travel(Vector3(132,1.36,-7))
			game._add_block(Vector3i(132,1,-8),2)
			await physics_frame
			await physics_frame
			boss._contact()
			assert(game.health==start)
			game._travel(Vector3(134,1.36,-9))
			boss._contact()
			assert(game.health==start-3)
			game._travel(game.D.START)
			print("COVER OK")
		var ore=false
		for cell in game.blocks.keys():
			if cell.x>100 and game.blocks[cell].get_meta("kind")==3:
				game._break_block(cell,game.blocks[cell],3)
				assert(game.loot[-1].items.has(base+"_ore"))
				ore=true
				break
		assert(ore)
		game._gain(base+"_ore",10)
		for i in 5: await make(base+"_bar")
		await make(base+"_blade")
		await make(base+"_vest")
		game._equip(base+"_vest")
		if id==3: await snap("Armor")
		game._close_panel()
		assert(game.CRAFT.breastplate(game.worn)==base+"_vest")
		game.venture_actors.get_child(1).strike(40)
		assert(game.venture_health["0"]==0)
		game._chest_panel("venture")
		assert(game.displayed_chest==game.salvage_chest)
		game._close_panel()
		game._leave()
		await process_frame
		menu._open(1,false)
		await process_frame
		game=menu.get_child(-1)
		assert(game.region==id and game.venture_seed==78+id and game.venture_health["0"]==0)
		assert(game.CRAFT.breastplate(game.worn)==base+"_vest")
		game._recall()
		await process_frame
		print(base," ORE GEAR BOSS RELOAD OK")
	game._leave()
	await process_frame
	var cfg=ConfigFile.new()
	assert(cfg.load(menu._path(1))==OK)
	cfg.set_value("survival","equipped",["","","pebble","","","stone_pick","","",""])
	cfg.set_value("survival","hands",Vector3i(5,2,1))
	cfg.set_value("survival","bags",[{"position":Vector3.ZERO,"items":{"sharp":1,"pebble":2}}])
	cfg.erase_section_key("survival","profile")
	assert(cfg.save(menu._path(1))==OK)
	menu._open(1,false)
	await process_frame
	game=menu.get_child(-1)
	assert(game.equipped[0]=="sharp" and game.equipped[1]=="stone_pick" and game.bags[0].items.sharp==3)
	game._leave()
	await process_frame
	menu._confirm(1,"Lichtfels")
	menu._archive(1,menu.page.get_child(0).get_child(0))
	assert(not FileAccess.file_exists(menu._path(1)))
	print("MIGRATE ARCHIVE OK")
	quit()
func make(item):
	var station=game.CRAFT.RECIPES[item][0]
	var old=game._count(item)
	game.recipe_choice=item
	game._inventory_panel(station)
	game._craft_from_tray(item,station)
	assert(game._count(item)>old)
	await process_frame
