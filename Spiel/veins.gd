extends RefCounted

const VOX=preload("res://voxel_mesh.gd")
# Face centre, local size, relief, quarter turns, rune (0 = bare slate).
const VARIANTS=24
const VEINS=[
	[[-.376,.245,.232,.236,.061,1,0],[.233,.287,.226,.234,.065,0,0],
	[.07,.248,.236,.322,.102,1,1],[-.24,-.274,.267,.21,.071,2,0],[.31,-.31,.255,.304,.084,3,1]],
	[[-.286,.31,.346,.23,.087,0,3],[.365,-.023,.232,.235,.058,3,0],
	[.245,-.206,.37,.242,.11,0,2],[-.303,-.353,.229,.245,.079,1,0]],
	[[-.268,.243,.247,.227,.068,0,0],[.223,.338,.27,.256,.089,2,1],
	[-.037,-.187,.215,.242,.06,1,0],[-.222,-.091,.34,.223,.117,2,2],[.345,-.36,.23,.235,.081,3,0]],
	[[-.351,.321,.241,.316,.091,3,3],[.239,.193,.336,.245,.113,0,2],
	[.319,.028,.227,.228,.071,0,0],[-.155,-.32,.255,.274,.083,1,1]]
]
static var library:={}
static var unit:Array
static var material:ShaderMaterial

static func model(variant:int)->ArrayMesh:
	if library.has(variant):return library[variant]
	if unit.is_empty():
		unit=VOX.build(VOX.SIDES,null,Vector3.ONE,.1,3).surface_get_arrays(0)
		material=ShaderMaterial.new()
		material.shader=preload("res://veins.gdshader")
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(material)
	var rng:=RandomNumberGenerator.new()
	rng.seed=7237+variant
	var layout:Array=VEINS[variant%4]
	for index in layout.size():
		var r:Array=layout[index]
		var centre:=Vector3(r[0],r[1],.5+(r[4]-.083)*.5)
		var half_size:=Vector3(r[2],r[3],r[4]+.083)*.5
		var turn:int=(r[5]+2*((variant>>2)%2))%4
		var angle:=rng.randf_range(.043,.207)*(-1. if rng.randf()<.45 else 1.)
		var rot:=Basis(Vector3.BACK,turn*PI*.5+angle)
		half_size.x*=rng.randf_range(.91,1.11)
		half_size.y*=rng.randf_range(.93,1.09)
		# Keep each tilted plate inside its face. Neighbours at different
		# depths can grow together without sharing a visible plane.
		var extent:=rot.x.abs()*half_size.x+rot.y.abs()*half_size.y
		if variant&4:centre.x=-centre.x
		if variant&8:centre.y=-centre.y
		for axis in 2:
			var limit:=.498-extent[axis]
			centre[axis]=clampf(centre[axis]+rng.randf_range(-.059,.059),-limit,limit)
		var motif:int=r[6]
		if motif>0:motif=1+posmod(motif-1+(variant>>3)+index*variant,3)
		var shade:=Color(float(motif)/3.,rng.randf(),0.)
		var radius:=rng.randf_range(.01,.017)
		# One radius per corner shared by all adjacent triangles. Interpolate
		# along the straight runs and keep the large front planes flat.
		var corners:=PackedFloat32Array()
		for j in 4:
			corners.append(minf(radius*rng.randf_range(.74,1.32),half_size[half_size.min_axis_index()]*.80))
		for idx in unit[Mesh.ARRAY_INDEX]:
			var point:Vector3=unit[Mesh.ARRAY_VERTEX][idx]
			var n:Vector3=unit[Mesh.ARRAY_NORMAL][idx]
			radius=corners[int(point.x>0.)+2*int(point.y>0.)]
			var local:=point.sign()*(half_size-Vector3.ONE*radius)+n*radius
			st.set_normal(rot*n)
			shade.b=clampf((half_size.z-local.z)*4.,0.,1.)
			st.set_color(shade)
			st.set_uv(Vector2(local.x,local.y))
			st.set_uv2(Vector2(half_size.x,half_size.y))
			st.add_vertex(centre+rot*local)
	st.index()
	library[variant]=st.commit()
	return library[variant]

static func attach(parent:Node3D,faces:Array[Vector3i],cell:Vector3i):
	for f in faces:
		var node:=MeshInstance3D.new()
		node.mesh=model(posmod(hash(cell+f*313),VARIANTS))
		var z:=Vector3(f)
		var y:=Vector3.UP if f.y==0 else Vector3.FORWARD*float(f.y)
		node.basis=Basis(y.cross(z),y,z)
		parent.add_child(node)
