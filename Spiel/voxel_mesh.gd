extends RefCounted

const RADIUS := 0.112
const STEPS := 4
static var props := {}
const SIDES: Array[Vector3i] = [Vector3i.UP, Vector3i.DOWN, Vector3i.LEFT, Vector3i.RIGHT, Vector3i.FORWARD, Vector3i.BACK]

# Geometry only depends on exposed faces and whether the inside wedges
# are closed. Cache immutable arrays across materials, contacts and worlds.
static var templates := {}
static func terrain(mask: int, exposed: Array[Vector3i], material: Material, ground: int) -> ArrayMesh:
	var key := mask | (64 if ground >= 0 else 0)
	if not templates.has(key):
		var source := build(exposed,material,Vector3.ONE,RADIUS,STEPS,ground)
		templates[key] = source.surface_get_arrays(0)
		return source
	var arrays: Array = templates[key].duplicate()
	if ground >= 0:
		var uv := PackedVector2Array()
		uv.resize(arrays[Mesh.ARRAY_VERTEX].size())
		uv.fill(Vector2(ground & 63,1.0 if ground>=64 else 0.0))
		arrays[Mesh.ARRAY_TEX_UV] = uv
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	mesh.surface_set_material(0,material)
	return mesh

static func prop(size: Vector3) -> ArrayMesh:
	if not props.has(size):
		props[size] = build(SIDES, null, size, 0.18)
	return props[size]

static func build(exposed: Array[Vector3i], material: Material, dimensions := Vector3.ONE, radius := RADIUS, steps := STEPS, ground := -1) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	if material != null:
		surface.set_material(material)

	if ground>=0:
		surface.set_uv(Vector2(ground & 63,1. if ground>=64 else 0.))
	for face in exposed:
		var normal := Vector3(face)
		var tangent := Vector3.UP if face.y == 0 else Vector3.RIGHT
		var side := normal.cross(tangent)
		var corners: Array[Vector3] = []
		for sign in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
			var a: Vector3 = tangent * sign.x
			var b: Vector3 = side * sign.y
			corners.append(normal*.5 + a*_extent(a,exposed,radius) + b*_extent(b,exposed,radius))
		_triangle(surface,corners[0],corners[1],corners[2],normal,normal,normal,dimensions)
		_triangle(surface,corners[0],corners[2],corners[3],normal,normal,normal,dimensions)

	for first in range(exposed.size()):
		var a := Vector3(exposed[first])
		for second in range(first + 1, exposed.size()):
			var b := Vector3(exposed[second])
			if a.dot(b) == 0:
				_bevel(surface,a,b,exposed,radius,dimensions,steps,ground>=0)
			for third in range(second + 1, exposed.size()):
				var c := Vector3(exposed[third])
				if a.dot(b) == 0 and a.dot(c) == 0 and b.dot(c) == 0:
					_round_corner(surface,a,b,c,radius,dimensions,steps)

	surface.index()
	return surface.commit()

static func _extent(axis: Vector3, exposed: Array[Vector3i], radius: float) -> float:
	return .5 - radius if exposed.has(Vector3i(axis)) else .5

static func _bevel(surface: SurfaceTool, a: Vector3, b: Vector3, exposed: Array[Vector3i], radius: float, dimensions: Vector3, steps: int, close_inside:bool) -> void:
	var axis := a.cross(b)
	var center := (a + b) * (.5 - radius)
	var lo := center - axis*_extent(-axis,exposed,radius)
	var hi := center + axis*_extent(axis,exposed,radius)
	var previous := a
	for index in range(1, steps + 1):
		var normal := a.lerp(b,float(index)/steps).normalized()
		var r0 := previous*radius
		var r1 := normal*radius
		_triangle(surface,lo+r0,hi+r0,hi+r1,previous,previous,normal,dimensions)
		_triangle(surface,lo+r0,hi+r1,lo+r1,previous,normal,normal,dimensions)
		# Close the tiny wedge where an exposed edge meets a joined voxel.
		if not exposed.has(Vector3i(axis)):
			_triangle(surface,hi+r0,hi+r1,hi+(a+b)*radius,axis,axis,axis,dimensions)
			# Viewed from inside a dug-out corner the closing face is back-facing.
			if close_inside:
				_triangle(surface,hi+r0,hi+r1,hi+(a+b)*radius,-axis,-axis,-axis,dimensions)
		if not exposed.has(Vector3i(-axis)):
			_triangle(surface,lo+r0,lo+r1,lo+(a+b)*radius,-axis,-axis,-axis,dimensions)
			if close_inside:
				_triangle(surface,lo+r0,lo+r1,lo+(a+b)*radius,axis,axis,axis,dimensions)
		previous=normal

static func _round_corner(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, radius: float, dimensions: Vector3, steps: int) -> void:
	var inner := (a+b+c)*(.5-radius)
	for i in range(steps):
		for j in range(steps-i):
			var n0 := _corner_normal(a,b,c,i,j,steps)
			var n1 := _corner_normal(a,b,c,i+1,j,steps)
			var n2 := _corner_normal(a,b,c,i,j+1,steps)
			_triangle(surface,inner+n0*radius,inner+n1*radius,inner+n2*radius,n0,n1,n2,dimensions)
			if i+j+1 < steps:
				var n3 := _corner_normal(a,b,c,i+1,j+1,steps)
				_triangle(surface,inner+n1*radius,inner+n3*radius,inner+n2*radius,n1,n3,n2,dimensions)

static func _corner_normal(a: Vector3, b: Vector3, c: Vector3, i: int, j: int, steps: int) -> Vector3:
	return (a*float(steps-i-j) + b*float(i) + c*float(j)).normalized()

static func _triangle(surface: SurfaceTool, a: Vector3,b: Vector3,c: Vector3,na: Vector3,nb: Vector3,nc: Vector3,size: Vector3) -> void:
	_vertex(surface,a,na,size)
	if (b-a).cross(c-a).dot(na+nb+nc) < 0.0:
		_vertex(surface,b,nb,size)
		_vertex(surface,c,nc,size)
	else:
		_vertex(surface,c,nc,size)
		_vertex(surface,b,nb,size)

static func _vertex(surface: SurfaceTool, position: Vector3, normal: Vector3, size: Vector3) -> void:
	surface.set_normal((normal/size).normalized())
	surface.add_vertex(position*size)
