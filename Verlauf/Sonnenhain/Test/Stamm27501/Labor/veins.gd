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
		# Dark sockets, broad uneven ingots and a thin highlight on selected ridges.
		var rows:Array=[
			[[-.18,.26,.48,.24],[.24,.18,.23,.42],[-.31,-.12,.21,.36],[.075,-.22,.47,.23],[.36,-.36,.11,.10]],
			[[-.29,.19,.22,.43],[.13,.31,.46,.16],[.03,.04,.34,.24],[.35,-.12,.15,.34],[-.11,-.3,.53,.21]],
			[[-.24,.27,.33,.23],[.19,.21,.33,.34],[-.15,-.08,.52,.22],[.29,-.22,.21,.31],[-.22,-.36,.25,.12]],
			[[-.22,.29,.38,.15],[.2,.17,.25,.45],[-.3,-.12,.18,.44],[-.01,-.035,.21,.25],[.13,-.3,.48,.18]]
		][variant]
		for i in rows.size():
			var r:Array=rows[i]
			var z:=.052+.026*((i+variant)%4)
			piece(st,r[0],r[1],.009,r[2]+.048,r[3]+.048,.045,Color("#27394b"))
			piece(st,r[0],r[1],z*.5,r[2],r[3],z+.04,Color("#cddce8") if i%3 else Color("#839cb1"))
			if i%2==0:
				piece(st,r[0]-r[2]*.13,r[1]+r[3]*.31,z+.021,r[2]*.48,.016,.005,Color("#e4f5fc"))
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
