extends SceneTree
var size:=16
var active:={}
var edits:={}
var times:=[]
var physics:=[]
var mesh_times:=[]
var noise:=FastNoiseLite.new()
var faces:=0
var raw:=0
var mat:=StandardMaterial3D.new()

func height(x:int,z:int)->int:
	if x<0 or z<0 or x>=1000 or z>=1000:return -30
	if edits.has(Vector2i(x,z)):return edits[Vector2i(x,z)]
	return floori(noise.get_noise_2d(x,z)*12)

func quad(st:SurfaceTool,p:Vector3,a:Vector3,b:Vector3):
	faces+=1
	st.set_normal(b.cross(a).normalized())
	for v in [p,p+a,p+b,p+b,p+a,p+a+b]:st.add_vertex(v)

func build(key:Vector2i):
	var start:=Time.get_ticks_usec()
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var end:=mini(1000,key.x+size)
	for z in range(key.y,mini(1000,key.y+size)):
		var x:=key.x
		while x<end:
			var h:=height(x,z)
			var first:=x
			while x<end and height(x,z)==h:
				raw+=1
				for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
					var dh:=h-height(x+dir.x,z+dir.y)
					if dh<=0:continue
					raw+=dh
					var normal:=Vector3(dir.x,0,dir.y)
					var edge:=normal.cross(Vector3.UP)
					quad(st,Vector3(x+.5,h-dh,z+.5)+(normal-edge)*.5,edge,Vector3.UP*dh)
				x+=1
			quad(st,Vector3(first,h,z),Vector3.RIGHT*(x-first),Vector3.BACK)
	var mesh:=st.commit()
	var body:=StaticBody3D.new()
	var vis:=MeshInstance3D.new()
	vis.mesh=mesh
	vis.material_override=mat
	body.add_child(vis)
	var t:=Time.get_ticks_usec()
	mesh_times.append((t-start)*.001)
	var shape:=CollisionShape3D.new()
	shape.shape=mesh.create_trimesh_shape()
	body.add_child(shape)
	root.add_child(body)
	physics.append((Time.get_ticks_usec()-t)*.001)
	active[key]=body

func stream(c:Vector2i):
	var wanted:={}
	for x in range(maxi(0,c.x-64),mini(1000,c.x+64),size):
		for z in range(maxi(0,c.y-64),mini(1000,c.y+64),size):
			wanted[Vector2i(x,z)]=true
	for k in active.keys():
		if not wanted.has(k):
			active[k].free()
			active.erase(k)
	return wanted.keys().filter(func(k):return not active.has(k))

func _initialize():call_deferred("run")

func run():
	assert(OS.get_user_data_dir().ends_with("InselLabor-dwFUAG"))
	noise.seed=178
	noise.frequency=.025
	mat.albedo_color=Color("8abd64")
	var sun:=DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees=Vector3(-55,-30,0)
	var cam:=Camera3D.new()
	root.add_child(cam)
	cam.rotation.x=-.44
	for width in [16,32,32,16]:
		size=width
		var cell:=Vector2i(511,512)
		var old:=height(cell.x,cell.y)
		edits[cell]=old-1
		var file:=FileAccess.open("user://labor.bin",FileAccess.WRITE)
		file.store_var(edits)
		file.close()
		edits.clear()
		for key in stream(Vector2i(512,512)):build(key)
		cam.position=Vector3(512,16,544)
		for i in 50:await process_frame
		var start:=Time.get_ticks_usec()
		var last:=start
		for step in range(0,320,2):
			cam.position=Vector3(512+step,16,544)
			var queue:Array=stream(Vector2i(512+floori(float(step)/size)*size,512))
			if queue.size()>0:build(queue.front())
			await process_frame
			var now:=Time.get_ticks_usec()
			times.append((now-last)*.001)
			last=now
		times.sort()
		print("width ",size," active ",active.size()," fps ",160000000.0/(last-start)," p95 ms ",times[151]," max ",times.back()," static MB ",OS.get_static_memory_usage()/1e6," mesh avg ms ",mesh_times.reduce(func(a,b):return a+b)/mesh_times.size()," collider avg ms ",physics.reduce(func(a,b):return a+b)/physics.size()," quads ",faces," unmerged ",raw)
		assert(not active.has(Vector2i(512-size,512)))
		file=FileAccess.open("user://labor.bin",FileAccess.READ)
		edits=file.get_var()
		file.close()
		for key in stream(Vector2i(512,512)):build(key)
		await physics_frame
		await physics_frame
		var ray:=PhysicsRayQueryParameters3D.create(Vector3(511.5,20,512.5),Vector3(511.5,-25,512.5))
		var hit:=cam.get_world_3d().direct_space_state.intersect_ray(ray)
		assert(not hit.is_empty() and abs(hit.position.y-old+1)<.001)
		print("reload OK ",hit.position)
		for body in active.values():body.free()
		active.clear()
		edits.clear()
		times.clear()
		mesh_times.clear()
		physics.clear()
		raw=0
		faces=0
	quit()
