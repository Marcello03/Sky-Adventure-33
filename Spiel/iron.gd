extends RefCounted

const VOX=preload("res://voxel_mesh.gd")
# Face coordinates, width, height and projection above the cut stone.
# Pieces within each cluster overlap at different depths. The outer rim
# stays inside the cell so adjacent deposits cannot share a front plane.
const VEINS=[
	[[-.185,.405,.43,.185,.097],[.305,.28,.384,.205,.124],
	[-.28,.015,.435,.19,.085],[-.405,.096,.184,.203,.135],
	[.228,-.045,.46,.237,.132],[-.175,-.338,.325,.193,.095],[.405,-.27,.175,.355,.078]],
	[[-.39,.235,.215,.456,.133],[-.114,.346,.402,.18,.081],[.354,.39,.209,.213,.106],
	[.394,-.153,.2,.407,.093],[.096,-.35,.47,.21,.136],
	[-.21,-.26,.18,.35,.077],[-.386,-.20,.154,.149,.123]],
	[[-.27,.30,.452,.207,.102],[.243,.383,.31,.227,.082],[.377,.171,.191,.37,.134],
	[-.392,-.176,.21,.419,.084],[-.153,-.308,.403,.197,.126],
	[.336,-.353,.297,.24,.097]],
	[[-.368,.393,.237,.206,.086],[-.052,.282,.477,.222,.13],[.375,.232,.221,.46,.11],
	[.385,-.243,.199,.388,.087],[-.284,-.137,.419,.183,.098],
	[-.367,-.317,.206,.287,.138],[-.01,-.39,.33,.205,.078]]
]
static var library:={}
static var unit:Array
static var material:ShaderMaterial

static func model(variant:int)->ArrayMesh:
	if library.has(variant):return library[variant]
	if unit.is_empty():
		unit=VOX.build(VOX.SIDES,null,Vector3.ONE,.1,3).surface_get_arrays(0)
		material=ShaderMaterial.new()
		material.shader=preload("res://iron.gdshader")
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
		if variant>=4:
			centre.x=-centre.x
			centre.y=clampf(centre.y+rng.randf_range(-.014,.014),half_size.y-.498,.498-half_size.y)
		var split:=index==(variant+2)%layout.size() or (index==1 and variant%2==1)
		var shade:=Color(rng.randf(),rng.randf_range(.15,.86),1. if split else 0.)
		var radius:=rng.randf_range(.029,.041)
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
			st.set_normal(n)
			st.set_color(shade)
			st.set_uv(Vector2(local.x,local.y))
			st.set_uv2(Vector2(half_size.x,half_size.y))
			st.add_vertex(centre+local)
	st.index()
	library[variant]=st.commit()
	return library[variant]

static func attach(parent:Node3D,faces:Array[Vector3i],cell:Vector3i):
	for f in faces:
		var node:=MeshInstance3D.new()
		node.mesh=model(posmod(hash(cell+f*313),8))
		var z:=Vector3(f)
		var y:=Vector3.UP if f.y==0 else Vector3.FORWARD*float(f.y)
		node.basis=Basis(y.cross(z),y,z)
		parent.add_child(node)
