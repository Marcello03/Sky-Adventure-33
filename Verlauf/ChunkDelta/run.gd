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
	assert(OS.get_user_data_dir().ends_with("Patch-ovZfDy"))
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
	await create_timer(1.2).timeout
	game.notice.text=""
	game._start_venture(77,0)
	game._travel(Vector3(123,1.36,5))
	game.camera.look_at(Vector3(122,2,0))
	await snap("Base")
	var cells=[]
	for p in game.blocks:
		if area.has_point(Vector2i(p.x,p.z)):cells.append(p)
	for w in [4,8]:
		await trial(cells,w)
	await stress(cells)
	await play(cells)
	print("DONE")
	quit()

const area=Rect2i(105,-8,32,16)
const target=Vector3i(121,2,5)
func ray(expected):
	await physics_frame
	await physics_frame
	var q=PhysicsRayQueryParameters3D.create(Vector3(123,2,5),Vector3(118,2,5),1<<15)
	var hit=game.get_world_3d().direct_space_state.intersect_ray(q)
	assert(hit.has("position") and abs(hit.position.x-expected)<.001)

func check(delta,cells):
	var count=0
	for p in cells:
		if not game._occludes_face(p):continue
		var vis=game.blocks[p].get_node("Visual")
		if not vis.mesh:continue
		count+=1
		var ref=delta.slots[p]
		assert(ref[0][1]==vis.mesh and ref[0][2]==vis.material_override)
		var g=delta.groups[ref[0]]
		assert(g[1][ref[1]]==p and g[0].multimesh.visible_instance_count==g[1].size())
		assert(g[0].multimesh.get_instance_transform(ref[1]).origin.is_equal_approx(Vector3(p)))
	assert(count==delta.slots.size())

func trial(cells,w):
	var delta=preload("res://delta.gd").new(game,area,w)
	var start=Time.get_ticks_usec()
	delta.load_cells(cells)
	print("width ",w," init ms ",(Time.get_ticks_usec()-start)*.001," slots ",delta.slots.size()," groups ",delta.groups.size()," tiles ",delta.tiles.size())
	await ray(121.5)
	check(delta,cells)
	await snap("Grouped"+str(w))
	var kind=game.blocks[target].get_meta("kind")
	var samples=[]
	var rebuilt=0
	var written=0
	for i in 64:
		if i%2==0:
			var old=game.blocks[target]
			game.blocks.erase(target)
			old.free()
		else:game._add_block(target,kind)
		game._refresh_neighbors(target)
		start=Time.get_ticks_usec()
		rebuilt+=delta.edit([target])
		samples.append(Time.get_ticks_usec()-start)
		written+=delta.writes
		await ray(120.5 if i%2==0 else 121.5)
		if i in [0,1,62,63]:check(delta,cells)
		if i==0:await snap("Cut"+str(w))
	samples.sort()
	print("us median ",samples[32]," p95 ",samples[60]," max ",samples.back()," tiles/edit ",rebuilt/64.0," writes/edit ",written/64.0)
	assert(delta.edit([target,target])==0 and delta.writes==0)
	delta.unload()
	assert(game.blocks[target].collision_layer!=0)
	await physics_frame

func play(cells):
	var delta=preload("res://delta.gd").new(game,area,4)
	var start_y=game.player.position.y
	var costs=await delta.load_sliced(cells,1200)
	print("load steps ",costs.size()," peak us ",costs.max()," total us ",costs.reduce(func(a,b):return a+b))
	assert(abs(game.player.position.y-start_y)<.05)
	check(delta,cells)
	game.test_delta=delta
	game._gain("stone_pick",1)
	game.equipped[1]="stone_pick"
	game._select_index(1)
	game._update_hud()
	game.camera.look_at(Vector3(target))
	await create_timer(.6).timeout
	await ray(121.5)
	var body=game.blocks[target]
	var kind=body.get_meta("kind")
	var item=game._block_item(body,kind)
	var before=game._count(item)
	var strikes=game._hits_required(kind,"stone_pick")
	print("aim ",game._target().get("collider")," expected ",body," strikes ",strikes)
	for i in strikes:
		assert(game._target().collider==body)
		game._press(1)
		await create_timer(.7).timeout
		if i==0 and strikes>1:
			assert(body.get_node("Visual/Fracture").is_visible_in_tree())
			await snap("Impact")
	assert(not game.blocks.has(target) and game._count(item)==before+1)
	await ray(120.5)
	await snap("Mined")
	print("pickup ",item," OK")
	check(delta,cells)
	delta.unload()
	delta.load_cells(cells)
	await ray(120.5)
	check(delta,cells)
	game.camera.look_at(Vector3(123,2,0))
	var base=game.player.position
	for i in 18:
		await physics_frame
		game.player.velocity=Vector3(0,-1,-3)
		game.player.move_and_slide()
	print("walk ",base," -> ",game.player.position)
	assert(abs(game.player.position.y-base.y)<.05 and game.player.position.z<base.z-.3)
	game.test_delta=null
	delta.unload()
	print("PLAY OK")

func stress(cells):
	var delta=preload("res://delta.gd").new(game,area,4)
	delta.load_cells(cells)
	var chosen=[]
	for p in cells:
		if p.y<0 and game.blocks[p].get_meta("kind")==2 and (p.x==120 or p.x==121) and p.z<0:
			chosen.append(p)
	assert(chosen.size()>8)
	var slot_count=delta.slots.size()
	var tile_count=delta.tiles.size()
	for i in 4:
		for p in chosen:
			if i%2==0:
				game.blocks[p].free()
				game.blocks.erase(p)
			else:game._add_block(p,2)
		for p in chosen:game._refresh_neighbors(p)
		var start=Time.get_ticks_usec()
		var n=delta.edit(chosen+chosen)
		print("bulk ",chosen.size()," tiles ",n," us ",Time.get_ticks_usec()-start)
		check(delta,cells)
		assert(delta.edit(chosen)==0)
	assert(delta.slots.size()==slot_count and delta.tiles.size()==tile_count)
	delta.unload()
	print("STRESS OK")
