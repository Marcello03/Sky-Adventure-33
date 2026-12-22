extends RefCounted

const CANOPY := preload("res://canopy.gd")
const SURFACE := preload("res://art/cedar_surface.gdshader")
const TURNS := [Vector3i.RIGHT, Vector3i.BACK, Vector3i.LEFT, Vector3i.FORWARD]

static var cached := {}

# Wooden cells keep their original integer directions. Leaf cells have a style
# name instead. Both are regenerated from the tree location when a save loads.
static func crown(visual: MeshInstance3D, cell: Vector3i, style: String, shapes: Dictionary) -> void:
	visual.mesh = model(style)
	# Anchor exposed tufts to their original neighbours even after mining.
	var inward := Vector3i.ZERO
	for step: Vector3i in TURNS:
		if shapes.has(cell + step):
			inward += step
	visual.position = Vector3(inward) * .135
	var seed_value := posmod(cell.x*13+cell.z*11+cell.y*3,20)
	visual.rotation = Vector3(.037*(seed_value%7-3),seed_value*.314,.047*(seed_value%5-2))
	var spread := .83 + .065*(seed_value%4)
	if style in [CANOPY.CEDAR,CANOPY.LEADER]:
		visual.scale = Vector3(.88*spread+.075,1.14,.88*spread+.075)
	elif style == CANOPY.AMBER:
		visual.scale = Vector3(1.09*spread,.9,spread)
	else:
		visual.scale = Vector3(spread,1.,spread)


static func tree(terrain: Dictionary, shapes: Dictionary, at: Vector2i, tall:=false, supports:Dictionary={}) -> void:
	var ground := 6
	while ground >= -3 and terrain.get(Vector3i(at.x, ground, at.y)) != 1:
		ground -= 1
	if ground < -3:
		return
	var base := Vector3i(at.x, ground, at.y)
	var style := CANOPY.species(at)
	if tall: style=CANOPY.LIME
	var height := (9 if tall else 6) + posmod(at.x + at.y, 3)
	for y in range(1, height + 1):
		var cell := base + Vector3i.UP * y
		terrain[cell] = 4
		shapes[cell] = 0
	if tall and abs(at.x)<32:
		preload("res://hain.gd").grow(terrain,shapes,base,height,supports)
		return
	for level in range(3 if tall else 4):
		var height_at := height - (3 if tall else 4) + level
		var center := base + Vector3i.UP * height_at
		var heading := posmod(at.x * 3 + at.y + level, 4)
		for count in range(2 if tall else (3 if level < 2 else 2)):
			var side_index := posmod(heading + count, 4)
			var out: Vector3i = TURNS[side_index]
			var branch := center + out
			terrain[branch] = 4
			shapes[branch] = side_index + 1
			var tip := center + out * (2 if level < 2 else 1) + Vector3i.UP
			for leaf in [branch + Vector3i.UP, tip, tip + Vector3i.UP, tip + TURNS[posmod(side_index + 1, 4)],
					tip + out if level == 0 else tip - Vector3i.UP]:
				if not terrain.has(leaf):
					terrain[leaf] = 5
					shapes[leaf] = style
	var crown := base + Vector3i.UP * (height + 1)
	terrain[crown] = 5
	shapes[crown] = CANOPY.LEADER if style == CANOPY.CEDAR else style
	for index in range(4):
		var root: Vector3i = base + Vector3i.UP + TURNS[index]
		if posmod(at.x * 17 + at.y * 7 + index * 5, 8) < 5 and not terrain.has(root) and terrain.get(root - Vector3i.UP) == 1:
			terrain[root] = 4
			shapes[root] = index + 5

static func material(tint: Color, foliage: bool) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = SURFACE
	result.set_shader_parameter("tint", tint)
	result.set_shader_parameter("varnish",preload("res://art/soft/pigment_atlas.png"))
	result.set_shader_parameter("foliage", foliage)
	return result

static func model(kind: String) -> ArrayMesh:
	if cached.has(kind):
		return cached[kind]
	if kind in [CANOPY.CEDAR,CANOPY.LEADER,CANOPY.LIME,CANOPY.AMBER]:
		cached[kind] = CANOPY.build(kind)
		return cached[kind]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	if kind in ["foliage","bush"]:
		_foliage(surface, kind=="bush")
	elif kind == "mushroom":
		_mushroom(surface)
		return cached[kind]
	elif kind == "fern":
		_fern(surface)
	elif kind in ["grass","bloom"]:
		_grass(surface, kind == "bloom")
	else:
		_limb(surface, kind)
	var mesh := surface.commit()
	cached[kind] = mesh
	return mesh

static func _foliage(surface: SurfaceTool, shrub: bool) -> void:
	const VOXEL := preload("res://voxel_mesh.gd")
	var leaf := VOXEL.build(VOXEL.SIDES,null,Vector3.ONE,.14,1)
	surface.set_material(material(Color("#579c52"), true))
	for i in range(5):
		var angle := float(i)*2.4
		var axis := Vector3(cos(angle),0,sin(angle))
		var at := axis*.27 + Vector3.UP*(.15*i-.3)
		var size := Vector3(.74,.49,.71) * (1.0 - .05*i)
		if shrub:
			at = axis*.19 + Vector3.UP*(.07*i+.09)
			size = Vector3(.34,.15,.31)
		var basis := Basis(Vector3.UP,angle).rotated(axis,.16).scaled_local(size)
		surface.append_from(leaf,0,Transform3D(basis,at))

static func _limb(surface: SurfaceTool, kind: String) -> void:
	surface.set_material(material(Color("#966a47") if kind != "root" else Color("#77694d"), false))
	if kind == "trunk":
		_segment(surface,Vector3.DOWN*.51,Vector3.UP*.51,.355,.355)
		return
	if kind == "root":
		_segment(surface,Vector3(-.82,.27,0),Vector3(-.31,-.19,.05),.3,.19)
		_segment(surface,Vector3(-.31,-.19,.05),Vector3(.38,-.49,.14),.195,.055)
		return
	var elbow := Vector3(-.08,-.05,.08)
	_segment(surface,Vector3(-.83,-.23,0),elbow,.23,.168)
	_segment(surface,elbow-Vector3.RIGHT*.07,Vector3(.51,.46,0),.18,.097)
	_segment(surface,elbow,Vector3(.11,.48,.27),.115,.055)

static func _segment(surface: SurfaceTool, start: Vector3, end: Vector3, wide: float, narrow: float) -> void:
	var part := CylinderMesh.new()
	part.radial_segments = 8
	part.rings = 0
	part.height = start.distance_to(end)
	part.bottom_radius = wide
	part.top_radius = narrow
	var basis := Basis(Quaternion(Vector3.UP,start.direction_to(end)))
	surface.append_from(part,0,Transform3D(basis,(start+end)*.5))

static func _mushroom(surface: SurfaceTool) -> void:
	var stem := CylinderMesh.new()
	stem.height = 0.27
	stem.top_radius = 0.08
	stem.bottom_radius = 0.068
	stem.radial_segments = 16
	stem.rings = 1
	surface.set_material(material(Color("#d9ba91"), false))
	surface.append_from(stem, 0, Transform3D(Basis.IDENTITY, Vector3(0, 0.135, 0)))
	var cap := SphereMesh.new()
	cap.radial_segments = 18
	cap.rings = 9
	cap.radius = 0.5
	cap.height = 1.0
	var top := SurfaceTool.new()
	top.begin(Mesh.PRIMITIVE_TRIANGLES)
	top.set_material(material(Color("#d16643"), true))
	top.append_from(cap, 0, Transform3D(Basis.from_scale(Vector3(0.49, 0.24, 0.44)), Vector3(0.015, 0.29, 0)))
	# Keep both surfaces in one mesh by merging each material group in model().
	var stem_mesh := surface.commit()
	top.commit(stem_mesh)
	cached["mushroom"] = stem_mesh

# Folded leaves share a single surface. The base stays anchored during wind.
static func _petal(surface: SurfaceTool, base: Vector3, tip: Vector3, width: Vector3, tint: Color) -> void:
	var center := base.lerp(tip,.56)
	var ridge := center + Vector3.UP * width.length()*.4
	for side in [-1,1]:
		var corner: Vector3 = center + width*side
		for point in [base,corner,ridge,ridge,corner,tip]:
			surface.set_color(tint.lightened(.12 if point == ridge else 0.0))
			surface.set_normal(Vector3.UP)
			surface.add_vertex(point)

static func _grass(surface: SurfaceTool, bloom: bool) -> void:
	var shader := ShaderMaterial.new()
	shader.shader = preload("res://art/grass_blades.gdshader")
	surface.set_material(shader)
	for i in range(9):
		var axis := Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
		var tip := axis*(.16+.05*(i%4)) + Vector3.UP*(.16+.075*(i%3))
		_petal(surface,axis*.035,tip,axis.cross(Vector3.UP)*.075,Color("#86c539") if i%2 else Color("#4c993c"))
	if bloom:
		for i in range(3):
			var base := Vector3.RIGHT.rotated(Vector3.UP,i*2.1)*.14
			var top := base + Vector3.UP*(.31+.081*i)
			_petal(surface,base,top,Vector3(.024,0,.022),Color("#408a42"))
			for j in range(5):
				var axis := Vector3.RIGHT.rotated(Vector3.UP,TAU*j/5.0)
				_petal(surface,top,top+axis*.136+Vector3.UP*.062,axis.cross(Vector3.UP)*.063,Color("#ff694b") if i!=1 else Color("#fff4be"))
			_petal(surface,top,top+Vector3.UP*.09,Vector3(.055,0,.02),Color("#ffd242"))
	surface.index()

static func _fern(surface: SurfaceTool) -> void:
	var shader := ShaderMaterial.new()
	shader.shader = preload("res://art/grass_blades.gdshader")
	surface.set_material(shader)
	for i in 5:
		var axis := Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
		var across := axis.cross(Vector3.UP)
		var length := .41+.075*(i%3)
		var tip := axis*length+Vector3.UP*(.29+.06*(i%2))
		_petal(surface,Vector3.ZERO,tip,across*.025,Color("#43833c"))
		for j in 4:
			var stem := tip*(.17+.19*j)
			for side in [-1,1]:
				var end: Vector3 = stem + axis*.12 + across*side*(.155-.024*j) + Vector3.UP*.085
				var width := (end-stem).cross(Vector3.UP).normalized()*.053
				_petal(surface,stem,end,width,Color("#218763").lerp(Color("#bada46"),j*.29))
	surface.index()
