extends RefCounted

# V5 top polygons sampled at frames 30, 50, 70. Rebuild only the struck
# planar cap; the rounded perimeter and the other exposed faces stay intact.
const CUTS = preload("res://art/atelier/stone_cuts.json")
const VOX = preload("res://voxel_mesh.gd")

static func _tri(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,n:Vector3):
	VOX._triangle(st,a,b,c,n,n,n,Vector3.ONE)

static func _skirt(st:SurfaceTool,a:Vector3,b:Vector3,n:Vector3,inward:bool):
	var dir:=(b-a).cross(n).normalized()
	if inward: dir=-dir
	var c:=a-n*a.dot(n)
	var d:=b-n*b.dot(n)
	_tri(st,a,b,c,dir)
	_tri(st,c,b,d,dir)

static func build(source:Mesh, stage:int, axis:Vector3) -> Mesh:
	var n:=Vector3.ZERO
	var dominant:=axis.abs().max_axis_index()
	n[dominant]=signf(axis[dominant])
	var x:=Vector3.RIGHT if n.x==0 else Vector3.UP
	var y:=n.cross(x)
	var arr:=source.surface_get_arrays(0)
	var points:PackedVector3Array=arr[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=arr[Mesh.ARRAY_NORMAL]
	var indices:PackedInt32Array=arr[Mesh.ARRAY_INDEX]
	var contact:=Vector2.ZERO
	if arr[Mesh.ARRAY_TEX_UV]!=null: contact=arr[Mesh.ARRAY_TEX_UV][0]
	var lo:=Vector2.ONE
	var hi:=-Vector2.ONE
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(source.surface_get_material(0))
	st.set_uv(contact)
	for i in range(0,indices.size(),3):
		var cap:=true
		for k in 3:
			if points[indices[i+k]].dot(n)<.49999:cap=false
		for k in 3:
			var idx:=indices[i+k]
			var p:=points[idx]
			if cap:
				var v:=Vector2(p.dot(x),p.dot(y))
				lo=lo.min(v)
				hi=hi.max(v)
			else:
				st.set_normal(normals[idx])
				st.add_vertex(p)
	if hi.x<=lo.x or hi.y<=lo.y:return source
	var corners:Array[Vector3]=[]
	for v in [lo,Vector2(hi.x,lo.y),hi,Vector2(lo.x,hi.y)]:
		corners.append(x*v.x+y*v.y)
	st.set_uv(Vector2(0,-2))
	_tri(st,corners[0],corners[1],corners[2],n)
	_tri(st,corners[0],corners[2],corners[3],n)
	for i in 4:
		_skirt(st,corners[i]+n*.5,corners[(i+1)%4]+n*.5,n,true)
	for poly in CUTS.data[stage-1]:
		var rim:Array[Vector3]=[]
		for v in poly:
			var u:=lerpf(lo.x,hi.x,clampf(v[0]+.5,.003,.997))
			var t:=lerpf(lo.y,hi.y,clampf(v[1]+.5,.003,.997))
			rim.append(x*u+y*t+n*clampf(.5+v[2],.045,.499))
		st.set_uv(contact)
		var normal:=(rim[1]-rim[0]).cross(rim[2]-rim[0]).normalized()
		for i in range(1,rim.size()-1):
			_tri(st,rim[0],rim[i],rim[i+1],normal)
		st.set_uv(Vector2(0,-1))
		for i in rim.size():
			_skirt(st,rim[i],rim[(i+1)%rim.size()],n,false)
	st.index()
	return st.commit()
