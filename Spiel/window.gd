extends RefCounted

const Delta=preload("res://delta.gd")
const OFFSET=Vector2i(124,-8)
const SIZE=16
var game
var index:={}
var active:={}
var center:=Vector2i.MAX
var desired:=[]
var job:={}
var loaded:=0
var freed:=0
var elapsed_us:=0

func key(p:Vector3i)->Vector2i:
	return Vector2i(floori(float(p.x-OFFSET.x)/SIZE),floori(float(p.z-OFFSET.y)/SIZE))

var horizon:={}
var plan
var edits:Dictionary
var peak_resident:=0
var peak_tick:=0
func _init(scene):
	game=scene
	plan=preload("res://grove_plan.gd").new(game.venture_seed)
	edits=game.grove_edits
	for i in game.loot_nodes.size():
		if game.loot[i].position.x>100 and game.loot_nodes[i]!=null:
			game.loot_nodes[i].free()
			game.loot_nodes[i]=null
	for p in game.station_nodes.keys():
		if p.x>100:
			game.station_nodes[p].free()
			game.station_nodes.erase(p)

# Only the landing chunk must be physically ready before releasing the player.
func prime(pos:Vector3):
	follow(pos)
	if not desired.has(center):return
	while not active.has(center):tick(20000)

func generate(k):
	var cells=plan.cells(k)
	for p in edits.get(k,{}):
		var row=edits[k][p]
		if row==null:cells.erase(p)
		else:cells[p]=row
	peak_resident=maxi(peak_resident,index.size()+1)
	return cells

func spec(p):
	var b=game.blocks[p]
	return [b.get_meta("kind"), game.tree_shapes.get(p), b.get_meta("placed",false), b.get_meta("finish","")]

func changed(p):
	var k=key(p)
	if not active.has(k):return
	if game.blocks.has(p):index[k][p]=spec(p)
	else:index[k].erase(p)
	if not edits.has(k):edits[k]={}
	edits[k][p]=index[k].get(p)
	var touched=[p]
	for f in game.SIDES:touched.append(p+f)
	sync(touched)

func ready_at(pos:Vector3)->bool:
	return pos.x<=100 or active.has(key(Vector3i(pos.round())))

func available(pos:Vector3)->bool:
	if not ready_at(pos):return false
	return pos.x<=100 or not index[key(Vector3i(pos.round()))].is_empty()

func resolve(hit:Dictionary)->Dictionary:
	if hit.is_empty():return hit
	if hit.collider.has_meta("delta_tile"):
		var p=Vector3i(Vector3(hit.position-hit.normal*.002).round())
		var k=key(p)
		if active.has(k):return active[k].delta.resolve(hit)
		return {}
	if hit.collider.has_meta("cell") and not available(hit.collider.position):return {}
	return hit

func hide_extras(k):
	for i in game.loot_nodes.size():
		if game.loot_nodes[i]!=null and key(Vector3i(game.loot[i].position.round()))==k:
			game.loot_nodes[i].free()
			game.loot_nodes[i]=null
	for p in game.station_nodes.keys():
		if key(p)==k:
			game.station_nodes[p].free()
			game.station_nodes.erase(p)

func restore_extras(k):
	for i in game.loot.size():
		if game.loot_nodes[i]==null and key(Vector3i(game.loot[i].position.round()))==k:
			game._make_loot(game.loot[i].position,game.loot[i].items)
			var restored=game.loot_nodes.pop_back()
			game.loot_nodes[i]=restored
	for p in game.stations:
		if key(p)==k and not game.station_nodes.has(p):game._add_station_visual(p,game.stations[p])
	var local={}
	for p in index[k]:
		if not index[k][p][2]:local[p]=game.blocks[p]
	game.WOODLAND.dress(local)
	game._dress_region(local)
	plan.dress(local)

func close():
	for node in horizon.values():node.free()
	horizon.clear()
	for entry in active.values():entry.delta.unload()
	if job.has("delta"):job.delta.unload()
	for p in game.stations.keys():
		if p.x>100 and not game.station_nodes.has(p):game.stations.erase(p)

func follow(pos:Vector3):
	var next=key(Vector3i(pos.round()))
	if next==center:return
	var heading:Vector2i=next-center if center!=Vector2i.MAX else Vector2i.ZERO
	center=next
	desired.clear()
	for x in range(center.x-1,center.x+2):
		for z in range(center.y-1,center.y+2):
			if x>=-2 and x<=9 and z>=-2 and z<=3:
				desired.append(Vector2i(x,z))
	desired.sort_custom(func(a,b):
		var da=a.distance_squared_to(center)
		var db=b.distance_squared_to(center)
		if da==db:return a.distance_squared_to(center+heading)<b.distance_squared_to(center+heading)
		return da<db)
	refresh_horizon()

# Lightweight non-colliding silhouettes extend only two chunks beyond the active window.
func refresh_horizon():
	for k in horizon.keys():
		if active.has(k) or (k-center).length_squared()>13:
			horizon[k].free()
			horizon.erase(k)
	for x in range(maxi(1,center.x-3),mini(10,center.x+4)):
		for z in range(maxi(-1,center.y-2),mini(4,center.y+3)):
			var k:=Vector2i(x,z)
			if active.has(k) or horizon.has(k):continue
			var node=plan.proxy(k)
			if node!=null:
				horizon[k]=node
				game.add_child(node)

func schedule():
	if not job.is_empty():return
	for k in active:
		if k not in desired:
			hide_extras(k)
			var entry=active[k]
			entry.delta.unload()
			job={"key":k,"phase":"remove","border":{},"list":entry.cells.keys(),"i":0}
			active.erase(k)
			return
	for k in desired:
		if not active.has(k):
			index[k]=generate(k)
			var data={"cells":index[k]}
			var delta=Delta.new(game,Rect2i(OFFSET+k*SIZE,Vector2i(SIZE,SIZE)),4)
			job={"key":k,"phase":"add","border":{},"list":data.cells.keys(),"data":data,"delta":delta,"i":0}
			return

func idle():
	if not job.is_empty() or active.size()!=desired.size():return false
	for k in desired:
		if not active.has(k):return false
	return true

# Collect seam neighbours within the slice, avoiding a second full scan
# when the chunk is handed off. Recheck edits when the border is consumed.
func collect_seam(p:Vector3i):
	var x:=posmod(p.x-OFFSET.x,SIZE)
	var z:=posmod(p.z-OFFSET.y,SIZE)
	if x==0:job.border[p+Vector3i.LEFT]=true
	elif x==SIZE-1:job.border[p+Vector3i.RIGHT]=true
	if z==0:job.border[p+Vector3i.FORWARD]=true
	elif z==SIZE-1:job.border[p+Vector3i.BACK]=true

func tick(budget:=1800):
	if idle():return
	var start=Time.get_ticks_usec()
	schedule()
	if job.is_empty():return
	var k=job.key
	var batch=[]
	while job.i<job.list.size():
		var p=job.list[job.i]
		job.i+=1
		match job.phase:
			"add":
				var spec=job.data.cells[p]
				assert(not game.blocks.has(p))
				game._add_block(p,spec[0])
				if spec[1]!=null:game.tree_shapes[p]=spec[1]
				if spec[3]!="":game.blocks[p].set_meta("finish",spec[3])
				if spec[2]: game.blocks[p].set_meta("placed",true)
			"draw":
				collect_seam(p)
				game._refresh_block(p)
				batch.append(p)
			"remove":
				collect_seam(p)
				var id=game.blocks[p].get_instance_id()
				game.blocks[p].free()
				game.blocks.erase(p)
				game.tree_shapes.erase(p)
				game.block_hits.erase(p)
				assert(not is_instance_id_valid(id))
				freed+=1
			"border":
				if active.has(key(p)) and game.blocks.has(p):
					game._refresh_block(p)
					batch.append(p)
		if batch.size()>=40 or Time.get_ticks_usec()-start>=budget:break
	if job.phase=="draw":job.delta.load_cells(batch)
	if job.phase=="border":sync(batch)
	if job.i==job.list.size():
		match job.phase:
			"add":
				job.phase="draw"
				job.i=0
			"remove","draw":
				if job.phase=="remove":
					index.erase(k)
					refresh_horizon()
				if job.phase=="draw":
					active[k]={"cells":job.data.cells,"delta":job.delta}
					if horizon.has(k):
						horizon[k].free()
						horizon.erase(k)
					restore_extras(k)
					loaded+=1
				job={"key":k,"phase":"border","list":job.border.keys(),"i":0}
			"border":job={}
	elapsed_us=Time.get_ticks_usec()-start
	peak_tick=maxi(peak_tick,elapsed_us)

func sync(cells:Array):
	var grouped:={}
	for p in cells:
		var k=key(p)
		if not active.has(k):continue
		if not grouped.has(k):grouped[k]=[]
		grouped[k].append(p)
	for k in grouped:active[k].delta.load_cells(grouped[k])

