extends RefCounted
const V=preload("res://voxel_mesh.gd")
static var library:={}
static var unit:Array
static var material:ShaderMaterial

# A single draw surface per visible face. Alpha encodes the luminous inlay.
static func piece(st:SurfaceTool,x:float,y:float,z:float,w:float,h:float,d:float,c:Color):
	var size:=Vector3(w,h,d)
	for i in unit[Mesh.ARRAY_INDEX]:
		st.set_color(c)
		st.set_normal((unit[1][i]/size).normalized())
		st.add_vertex(Vector3(x,y,z)+unit[0][i]*size)

static func model(key:bool,variant:int)->ArrayMesh:
	var id:=variant+(4 if key else 0)
	if library.has(id):return library[id]
	if unit.is_empty():
		unit=V.build(V.SIDES,null,Vector3.ONE,.105,1).surface_get_arrays(0)
		material=ShaderMaterial.new()
		material.shader=preload("res://veins.gdshader")
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(material)
	if key:
		for s in [-1,1]:
			var x:float=.26*s
			var y:float=.25*s
			piece(st,x,y,.026,.31,.32,.17,Color("#603d29"))
			piece(st,x,y,.106,.262,.265,.035,Color("#925c34"))
			var lime:=Color("#69ff38",0)
			piece(st,x-.115*s,y,.127,.20,.045,.022,lime)
			piece(st,x-.024*s,y+.051*s,.127,.044,.14,.022,lime)
			piece(st,x+.043*s,y+.100*s,.127,.156,.043,.022,lime)
			piece(st,x+.104*s,y+.034*s,.127,.039,.15,.022,lime)
			piece(st,-x,y,.035,.245,.21,.166,Color("#544032"))
			piece(st,-x,y,.11,.249,.056,.039,lime)
		piece(st,0,0,.03,.115,.115,.075,Color("#baff63",0))
	else:
		var rows:=[[.0,.32,.23,.135],[-.32,.18,.135,.31],[-.157,.088,.19,.126],[.235,.11,.31,.163],[.32,-.045,.14,.16],[-.267,-.28,.28,.138],[.045,-.244,.134,.262],[.285,-.32,.135,.136]]
		for i in rows.size():
			var r:Array=rows[i]
			var z:=.052+.016*((i+variant)%3)
			piece(st,r[0],r[1],.002,r[2]+.035,r[3]+.035,.04,Color("#304659"))
			piece(st,r[0],r[1],z*.5,r[2],r[3],z+.045,Color("#d7e4eb") if i%3 else Color("#a3b9c8"))
			if i%2==0:
				piece(st,r[0]-.023,r[1]+.02,z+.023,.04,.04,.006,Color("#f7f9ff"))
	st.index()
	library[id]=st.commit()
	return library[id]

static func attach(parent:Node3D,faces:Array[Vector3i],cell:Vector3i,key:bool):
	for f in faces:
		var node:=MeshInstance3D.new()
		var turn:=posmod(hash(cell+f*313)+cell.x+cell.z+2*cell.y,4)
		node.mesh=model(key,0 if key else turn)
		node.position=Vector3(f)*.5
		node.quaternion=Quaternion(Vector3.BACK,Vector3(f))*Quaternion(Vector3.BACK,turn*PI*.5)
		parent.add_child(node)
