extends RefCounted

const Delta=preload("res://delta.gd")
const OFFSET=Vector2i(124,-8)
const SIZE=16
var game
var folder:String
var index:Dictionary
var active:={}
var center:=Vector2i.MAX
var desired:=[]
var job:={}
var times:=[]
var loaded:=0
var freed:=0
var peak_cells:=0
var baseline:int
var long_route:=false

func key(p:Vector3i)->Vector2i:
	return Vector2i(floori(float(p.x-OFFSET.x)/SIZE),floori(float(p.z-OFFSET.y)/SIZE))

func path(k:Vector2i)->String:
	return folder+"/%d_%d.bin"%[k.x,k.y]

func store(file:String,data:Dictionary):
	var f=FileAccess.open(file+".part",FileAccess.WRITE)
	assert(f!=null)
	f.store_var(data)
	f.flush()
	assert(f.get_error()==OK)
	f.close()
	var err=DirAccess.rename_absolute(ProjectSettings.globalize_path(file+".part"),ProjectSettings.globalize_path(file))
	assert(err==OK)

func read(file:String)->Dictionary:
	var f=FileAccess.open(file,FileAccess.READ)
	assert(f!=null)
	var data=f.get_var(false)
	assert(data is Dictionary and data.version==1 and data.seed==77)
	return data

func _init(scene,root:String,fresh:bool,scale_test:=false):
	game=scene
	baseline=game.blocks.size()
	folder=root
	long_route=scale_test
	if long_route:
		index={}
		for x in 63:
			for z in 63:index[Vector2i(x,z)]=true
		return
	if fresh:bake()
	index=read(folder+"/map.bin").index

# The legacy generator needs a whole island once. Retain only chunk counts.
func bake():
	var err=DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	assert(err==OK)
	var shapes={}
	var terrain=preload("res://lightwood.gd").generate(77,shapes)
	var bins={}
	var counts={}
	for p in terrain:
		var k=key(p)
		if not bins.has(k):bins[k]={}
		bins[k][p]=[terrain[p],shapes.get(p)]
	for k in bins:
		store(path(k),{"version":1,"seed":77,"cells":bins[k]})
		counts[k]=bins[k].size()
	store(folder+"/map.bin",{"version":1,"seed":77,"index":counts})
	print("baked ",terrain.size()," cells ",counts.size()," chunks")

func follow(pos:Vector3):
	var next=key(Vector3i(pos.round()))
	if next==center:return
	center=next
	desired.clear()
	for k in index:
		var d=(k-center).abs()
		if maxi(d.x,d.y)<=1:desired.append(k)
	desired.sort_custom(func(a,b):return a.distance_squared_to(center)<b.distance_squared_to(center))

func schedule():
	if not job.is_empty():return
	for k in active:
		if k not in desired:
			var entry=active[k]
			entry.delta.unload()
			job={"key":k,"phase":"remove","list":entry.cells.keys(),"i":0}
			active.erase(k)
			return
	for k in desired:
		if not active.has(k):
			var data=generate(k) if long_route else read(path(k))
			var delta=Delta.new(game,Rect2i(OFFSET+k*SIZE,Vector2i(SIZE,SIZE)),4)
			job={"key":k,"phase":"add","list":data.cells.keys(),"data":data,"delta":delta,"i":0}
			return

func idle():
	if not job.is_empty() or active.size()!=desired.size():return false
	for k in desired:
		if not active.has(k):return false
	return true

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
				if spec.size()>2: game.blocks[p].set_meta("placed",true)
			"draw":
				game._refresh_block(p)
				batch.append(p)
			"remove":
				var id=game.blocks[p].get_instance_id()
				game.blocks[p].free()
				game.blocks.erase(p)
				game.tree_shapes.erase(p)
				game.block_hits.erase(p)
				assert(not is_instance_id_valid(id))
				freed+=1
			"border":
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
				if job.phase=="draw":
					active[k]={"cells":job.data.cells,"delta":job.delta}
					loaded+=1
				var border:={}
				for cell in job.list:
					if posmod(cell.x-OFFSET.x,16) not in [0,15] and posmod(cell.z-OFFSET.y,16) not in [0,15]:continue
					for side in [Vector3i.LEFT,Vector3i.RIGHT,Vector3i.FORWARD,Vector3i.BACK]:
						var q=cell+side
						if key(q)!=k and active.has(key(q)) and game.blocks.has(q):border[q]=true
				job={"key":k,"phase":"border","list":border.keys(),"i":0}
			"border":job={}
	peak_cells=maxi(peak_cells,game.blocks.size()-baseline)
	times.append(Time.get_ticks_usec()-start)

func sync(cells:Array):
	var grouped:={}
	for p in cells:
		var k=key(p)
		if not active.has(k):continue
		if not grouped.has(k):grouped[k]=[]
		grouped[k].append(p)
	for k in grouped:active[k].delta.load_cells(grouped[k])

func change(p:Vector3i,kind:int):
	var k=key(p)
	assert(idle() and active.has(k))
	var cells=active[k].cells
	if kind<0:
		cells.erase(p)
		game.blocks[p].free()
		game.blocks.erase(p)
		game.tree_shapes.erase(p)
		game.block_hits.erase(p)
	else:
		assert(not game.blocks.has(p))
		cells[p]=[kind,null,true]
		game._add_block(p,kind)
		game.blocks[p].set_meta("placed",true)
	store(path(k),{"version":1,"seed":77,"cells":cells})
	game._refresh_neighbors(p)
	var touched=[p]
	for side in game.SIDES:touched.append(p+side)
	sync(touched)

func audit():
	assert(idle() and active.size()<=9)
	var total=0
	for k in active:
		for p in active[k].cells:
			assert(game.blocks.has(p) and game.blocks[p].get_meta("kind")==active[k].cells[p][0])
			total+=1
	assert(game.blocks.size()==baseline+total)
	print("center ",center," active ",active.size()," cells ",total," freed ",freed)

# Synthetic scale fixture only. A clear central path through tiered hills.
func generate(k:Vector2i)->Dictionary:
	var cells={}
	for x in range(k.x*16,mini(1000,k.x*16+16)):
		for z in range(k.y*16,mini(1000,k.y*16+16)):
			var road=absi(x-504)<2
			var h=0 if road else floori((1+sin(x*.28)*cos(z*.22))*1.6)
			for y in range(-1,h+1):
				cells[Vector3i(x+OFFSET.x,y,z+OFFSET.y)]=[(6 if road else 1) if y==h else 2,null]
	return {"cells":cells}
