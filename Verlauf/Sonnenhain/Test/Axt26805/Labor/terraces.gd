extends RefCounted

# Render small details as one mesh per supporting voxel. A neighbor edit
# rebuilds that mesh, and mining the support removes it with the body.
const VOXEL := preload("res://voxel_mesh.gd")
const BRASS := Color("#dd9944")
const GLAZE := Color("#168282")
const SHADE := Color("#314454")
const ROCKS := [Color("#789098"), Color("#a7b7ac"), Color("#c8bd92")]
static var form: Array
static var finish: StandardMaterial3D
var surface := SurfaceTool.new()
var pieces := 0

static func dress(body: StaticBody3D, cell: Vector3i, blocks: Dictionary) -> void:
	var kind: int = body.get_meta("kind")
	if body.get_meta("placed",false) or kind not in [1,2,6]:
		return
	var old := body.get_node_or_null("Relief")
	if old:
		old.free()
	var wall := kind == 6 and cell.y > 0 and cell.x <= -9 and cell.z <= -2
	var rim := cell.y == -1 and kind in [2,6] and Vector2(cell.x+6,cell.z-1).length() < 4.3
	if not wall and not rim:
		return
	var open := not blocks.has(cell+Vector3i.UP)
	if not open and not wall:
		return
	if form.is_empty():
		form = VOXEL.build(VOXEL.SIDES,null,Vector3.ONE,.105,1).surface_get_arrays(0)
		finish = StandardMaterial3D.new()
		finish.vertex_color_use_as_albedo = true
		finish.roughness = .77
	var kit := new()
	kit.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7001 + cell.x*317 + cell.z*71 + cell.y*19
	if wall:
		kit._wall(cell,blocks,open,rng)
	elif cell.z < 4 and cell.x != -3 and (cell.z >= 0 or cell.x <= -8):
		kit._bank(rng)
	if kit.pieces:
		var relief := MeshInstance3D.new()
		relief.name = "Relief"
		relief.mesh = kit.surface.commit()
		relief.material_override = finish
		body.add_child(relief)
		if cell.x == -9 and cell.y == 2 and cell.z in [-3,-2] and not blocks.has(cell+Vector3i.BACK) and not blocks.has(cell+Vector3i.RIGHT):
			var glow := OmniLight3D.new()
			glow.position = Vector3(.96,.05,.38)
			glow.light_color = Color("#53ffd9")
			glow.light_energy = 1.65
			glow.omni_range = 2.65
			relief.add_child(glow)

func _stone(at: Vector3, size: Vector3, color: Color, rotation := Basis.IDENTITY) -> void:
	pieces += 1
	var verts: PackedVector3Array = form[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = form[Mesh.ARRAY_NORMAL]
	for i in form[Mesh.ARRAY_INDEX]:
		surface.set_normal(rotation * (normals[i]/size).normalized())
		surface.set_color(color.lightened(.13 * (verts[i].y+.5)))
		surface.add_vertex(at + rotation * (verts[i]*size))

func _bank(rng: RandomNumberGenerator) -> void:
	var high := rng.randf()>.36
	for i in 3:
		var h := rng.randf_range(.12,.27) + (.38 if high and i==0 else 0.0)
		var offset := Vector3(.19*i-.18,.47+h*.36,rng.randf_range(-.23,.23))
		var rot := Basis(Vector3.UP,rng.randf_range(-.6,.6)).rotated(Vector3.FORWARD,rng.randf_range(-.24,.24))
		_stone(offset,Vector3(.66-i*.1,h,.51),ROCKS[i],rot)
	if high:
		_rosette(Vector3(.22,.49,.16),rng)
		_flower(Vector3(.2,.5,.13),rng.randf_range(.35,.68))

func _flower(at: Vector3, height: float) -> void:
	_stone(at+Vector3.UP*height*.5,Vector3(.038,height,.038),Color("#507734"))
	var bud := at+Vector3.UP*height
	for i in 5:
		var axis := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/5.)
		var basis := Basis(Quaternion(Vector3.UP,(axis+Vector3.UP*.75).normalized()))
		_stone(bud+axis*.10,Vector3(.12,.23,.11),Color("#ff6342") if height>.47 else Color("#ffd449"),basis)
	_stone(bud+Vector3.UP*.06,Vector3(.13,.17,.13),Color("#ffc233"))

func _rosette(base: Vector3,rng: RandomNumberGenerator) -> void:
	for i in 8:
		var axis := Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
		var direction := (axis*.7+Vector3.UP*rng.randf_range(.45,1.6)).normalized()
		var length := rng.randf_range(.34,.64)
		_stone(base+direction*length*.44,Vector3(.105,length,.073),
			Color("#277553").lerp(Color("#b7d741"),i/9.0),Basis(Quaternion(Vector3.UP,direction)))

func _wall(cell: Vector3i, blocks: Dictionary, open: bool, rng: RandomNumberGenerator) -> void:
	# The first version of the ruins had an extra tall seaward column.
	var beacon := cell.x == -9 and (cell.z == -3 or (cell.z == -2 and cell.y >= 2))
	if open:
		_stone(Vector3(0,.49,0),Vector3(1.12,.17,1.12),SHADE)
		_stone(Vector3(0,.61,0),Vector3(1.19,.15,1.19),Color("#e2c995"))
		if beacon:
			_stone(Vector3(0,.75,0),Vector3(.86,.18,.86),GLAZE)
			_stone(Vector3(0,.86,0),Vector3(.69,.08,.69),BRASS)
		else:
			_stone(Vector3(0,.7,0),Vector3(.98,.12,.98),Color("#68933b"))
			_rosette(Vector3(0,.74,0),rng)
	for side in [Vector3i.RIGHT,Vector3i.BACK,Vector3i.LEFT,Vector3i.FORWARD]:
		if blocks.has(cell+side):
			continue
		var rot := Basis(Vector3.UP,atan2(side.x,side.z))
		if beacon:
			_stone(rot*Vector3(0,0,.50),Vector3(.61,1,.064),GLAZE,rot)
			for sign in [-1,1]:
				_stone(rot*Vector3(.31*sign,0,.54),Vector3(.048,1,.064),BRASS,rot)
			if cell.y == 2 and (cell.z == -2 or not blocks.has(cell+Vector3i.BACK)):
				_stone(rot*Vector3(0,0,.56),Vector3(.69,.69,.10),BRASS,rot*Basis(Vector3.BACK,PI/4))
				_stone(rot*Vector3(0,0,.63),Vector3(.51,.51,.08),SHADE,rot*Basis(Vector3.BACK,PI/4))
				_stone(rot*Vector3(0,0,.68),Vector3(.32,.32,.07),Color("#73fff4"),rot*Basis(Vector3.BACK,PI/4))
		elif open:
			for j in 3:
				var x := -.34+.32*j
				for k in rng.randi_range(2,6):
					var pos := Vector3(x+.04*sin(k*2.0),.55-.137*k,.57)
					var tint := Color("#36744c").lerp(Color("#9fcc40"),rng.randf())
					_stone(rot*pos,Vector3(.18,.21,.085),tint,rot*Basis(Vector3.BACK,.55 if k%2 else -.55))
