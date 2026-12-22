extends RefCounted

# Crown pieces use one opaque surface per voxel. UV holds colour and wind weights.
const SHADER := preload("res://art/canopy.gdshader")
const CEDAR := "cedar"
const LEADER := "leader"
const AMBER := "amber"
const LIME := "lime"

static func species(at: Vector2i) -> String:
	if at == Vector2i(-5,8) or at == Vector2i(-6,-12):
		return AMBER
	if at == Vector2i(5,7) or at == Vector2i(-3,-13):
		return CEDAR
	var choice := posmod(at.x*7 + at.y*3, 11)
	return AMBER if choice == 1 else (CEDAR if choice < 5 else LIME)

static func build(style: String) -> ArrayMesh:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	var palette := ["#418634","#d3f35a"]
	if style == AMBER:
		palette = ["#b63136","#ffd047"]
	elif style in [CEDAR, LEADER]:
		palette = ["#104558","#48bb81"]
		mat.set_shader_parameter("sway",.038)
	mat.set_shader_parameter("shade",Color(palette[0]))
	mat.set_shader_parameter("sunlit",Color(palette[1]))
	mesh.set_material(mat)
	if style in [CEDAR, LEADER]:
		_cedar(mesh,style == LEADER)
	else:
		_fan(mesh)
	mesh.index()
	return mesh.commit()

static func _fan(mesh: SurfaceTool) -> void:
	# Broad offset shelves with a few small leaves breaking the outline.
	_pad(mesh,Vector3(0,-.14,0),Vector3(1.16,.72,1.01),.15,.21,.1)
	_pad(mesh,Vector3(.13,.18,-.05),Vector3(.91,.58,.84),-.32,.55,.18)
	for i in 4:
		var angle := i*TAU/4.
		var axis := Vector3(cos(angle),0,sin(angle))
		var level := float(i%3)
		_pad(mesh,axis*(.49-.04*level)+Vector3.UP*(.23*level-.36),
			Vector3(.57,.32,.43),angle,.50+.15*level,.66)
		if i%2==0:
			_pad(mesh,axis*.54+Vector3.UP*(.33 if i==2 else -.36),Vector3(.37,.17,.24),angle,.91,1.)

static func _cedar(mesh: SurfaceTool, leader: bool) -> void:
	var span := .64 if leader else .95
	for i in 3:
		var width := span*(1.-.19*i)
		_pad(mesh,Vector3(.065*i,-.18+i*.31,0),Vector3(width,.62,width),i*.68,.15+i*.28,.18+i*.25)
	for i in 4:
		var angle := TAU*i/4.
		var axis := Vector3(cos(angle),0,sin(angle))
		_pad(mesh,axis*span*.45-Vector3.UP*(.21+.10*(i%3)),Vector3(span*.68,.28,span*.34),angle,.48+.11*(i%3),.84)
	if leader:
		_pad(mesh,Vector3.UP*.73,Vector3(.24,.74,.25),.35,.88,.95)

# Clipped corners and a tapered top keep the shape legible at distance.
static func _pad(mesh: SurfaceTool, at: Vector3, size: Vector3, angle: float, tone: float, flex: float) -> void:
	var count := 6 if flex < .65 else 4
	var bottom: Array[Vector3] = []
	var top: Array[Vector3] = []
	var bend := sin(angle*3.7+at.y*11.)*.29
	var basis := Basis(Vector3.UP,-angle) * Basis(Vector3.BACK,bend)
	for i in count:
		var a := TAU*(i+.5)/count
		var offset := Vector3(cos(a)*size.x,0,sin(a)*size.z)*.58
		bottom.append(at+basis*(offset-Vector3.UP*size.y*.32))
		top.append(at+basis*(offset*.73+Vector3.UP*size.y*.36))
	for i in count:
		var j := (i+1)%count
		_face(mesh,bottom[i],bottom[j],top[j],tone,flex)
		_face(mesh,bottom[i],top[j],top[i],tone,flex)
		if i>0 and j>0:
			_face(mesh,top[0],top[i],top[j],tone+.16,flex)
			_face(mesh,bottom[0],bottom[j],bottom[i],tone-.05,flex)

static func _face(mesh: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, tone: float, flex: float) -> void:
	var normal := (c-a).cross(b-a).normalized()
	for v in [a,b,c]:
		mesh.set_uv(Vector2(tone,flex))
		mesh.set_normal(normal)
		mesh.add_vertex(v)
