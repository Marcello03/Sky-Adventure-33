extends RefCounted

const RADIUS := 0.112
const STEPS := 4
static var props := {}
const SIDES: Array[Vector3i] = [Vector3i.UP, Vector3i.DOWN, Vector3i.LEFT, Vector3i.RIGHT, Vector3i.FORWARD, Vector3i.BACK]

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

	if ground>=64:
		for face in exposed:
			if face.y==0:_sod(surface,face,(ground>>6)-1)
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

# Each lip is part of the existing surface. No extra scene nodes or collisions.
static func _sod(s:SurfaceTool, face:Vector3i, variant:int) -> void:
	var n:=Vector3(face)
	var t:=n.cross(Vector3.UP)
	var widths=[-.492,-.345,-.215,.015,.145,.323,.492]
	var lengths=[.165,.055,.215,.115,-.018,.16,.085,.20,.014,.142,.076]
	for i in 6:
		var k=(i+variant*3+SIDES.find(face)*2)%lengths.size()
		var left:float=widths[i]
		var right:float=widths[i+1]
		var low:float=lengths[k]
		var depth:float=.545
		var top:=.43
		var inset:=.014 if i in [0,5] else 0.
		depth-=inset
		var profile=[Vector2(.464,.464),Vector2(depth-.016,top),Vector2(depth,top-.04),Vector2(depth,low+.035),Vector2(depth-.027,low),Vector2(.421,low+.018)]
		# Negative V distinguishes the new blades from the rounded underlying soil.
		s.set_uv(Vector2(0,-(.91+.045*(k%4))))
		for j in range(profile.size()-1):
			var p:Vector2=profile[j]
			var q:Vector2=profile[j+1]
			var a:=n*p.x+Vector3.UP*p.y
			var b:=n*q.x+Vector3.UP*q.y
			var norm:Vector3=(n*(p.y-q.y)+Vector3.UP*(q.x-p.x)).normalized()
			_quad(s,a+t*left,a+t*right,b+t*right,b+t*left,norm)
			for x in [left,right]:
				var side:=t if x==right else -t
				_triangle(s,n*.435+Vector3.UP*.315+t*x-side*.012,a+t*x,b+t*x,side,side,side,Vector3.ONE)

static func _quad(s:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,n:Vector3)->void:
	_triangle(s,a,b,c,n,n,n,Vector3.ONE)
	_triangle(s,a,c,d,n,n,n,Vector3.ONE)
