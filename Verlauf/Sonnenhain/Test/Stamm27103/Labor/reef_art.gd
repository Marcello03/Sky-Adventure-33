extends Node3D

const PAINTER := preload("res://voxel_mesh.gd")
const WALL_FACES: Array[Vector3i] = [Vector3i.UP,Vector3i.DOWN,Vector3i.LEFT,Vector3i.RIGHT,Vector3i.FORWARD,Vector3i.BACK]
const SAIL := preload("res://art/reef/sail.gdshader")
const PORTAL_SURFACE := preload("res://art/reef/gate.gdshader")
const POOL_WATER := preload("res://art/reef/water.gdshader")
const STARTER := preload("res://starter_island.gd")
var portals: Array[Node3D] = []
var motes: Array[MeshInstance3D] = []
var clock := 0.0
var carved := {}

func build(twin:=false) -> void:
	_create_water()
	_camp()
	_art_rocks()
	if not twin:_windsail(Vector3(3.2,0.5,-6.6),Color("#cc7345"),1.0)
	if not twin:_windsail(Vector3(-12.0,1.5,-7.0),Color("#db9a58"),1.13)
	_windsail(Vector3(70.6,0.5,9.0),Color("#5dafa1"),0.96)
	for layout in [[Vector3(4,12,-45),Vector3(10,10,8)],[Vector3(24,8,-62),Vector3(11.5,4.2,6.4)],
			[Vector3(-61,13,-24),Vector3(10.5,8.7,7.5)],[Vector3(59,-5,21),Vector3(8.7,6.0,6.4)]]:
		_distant_islet(layout[0],layout[1])

var pool_material: ShaderMaterial

# Occupancy at the waterline, including one cell of padding.
func update_shore(blocks: Dictionary) -> void:
	var mask := Image.create(11,11,false,Image.FORMAT_R8)
	for x in range(11):
		for z in range(11):
			var cell := Vector3i(int(STARTER.POOL.x)+x-5,-1,int(STARTER.POOL.y)+z-5)
			if blocks.has(cell):
				mask.set_pixel(x,z,Color.WHITE)
	pool_material.set_shader_parameter("shore",ImageTexture.create_from_image(mask))
	pool_material.set_shader_parameter("center",STARTER.POOL)

func _create_water() -> void:
	var base := PlaneMesh.new()
	base.size = Vector2(8.6,8.6)
	base.subdivide_width = 28
	base.subdivide_depth = 28
	var mat := ShaderMaterial.new()
	mat.shader = POOL_WATER
	pool_material = mat
	_add_mesh(base, mat, Vector3(STARTER.POOL.x,-0.85,STARTER.POOL.y),Vector3.ONE)
	var drop := QuadMesh.new()
	drop.size = Vector2(2.45,13.0)
	var flow := ShaderMaterial.new()
	flow.shader = POOL_WATER
	flow.set_shader_parameter("falling",true)
	var sheet := _add_mesh(drop,flow,Vector3(-17,-6.2,13.5),Vector3.ONE)
	sheet.rotation.y = 0.16

func make_gate(at: Vector3) -> void:
	var arch := Node3D.new()
	add_child(arch)
	arch.position = at
	var bronze := _material("#ad7948",0.66)
	var dark := _material("#556f77")
	var pale := _material("#abae90")
	var dark_glass := _material("#4f9a93")
	var amber := _material("#ffb339",.38,true)
	var glass_on := _material("#9be9ce",0.32,true)
	for direction in [-1.0, 1.0]:
		_box(arch,Vector3(1.18,0.24,1.16),Vector3(direction*1.49,0.15,0.06),dark)
		for section in range(3):
			var pier := _box(arch,Vector3(0.79-0.06*section,0.50,0.83),Vector3(direction*(1.49-.03*section),0.52+.49*section,0),pale)
			pier.rotation.y=direction*(0.035+section*.025)
		_box(arch,Vector3(0.72,.095,.86),Vector3(direction*1.41,1.52,0),bronze)
		# Two amber sconces frame the idle gate. The open gate lights the floor.
		var mount := Vector3(direction*1.44,1.16,.58)
		_box(arch,Vector3(.28,.28,.31),mount-Vector3(0,0,.1),dark).rotation.z=PI/4
		_box(arch,Vector3(.22,.39,.22),mount+Vector3(0,0,.16),amber).rotation.y=PI/4
		for end in [-1,1]:
			_box(arch,Vector3(.32,.075,.32),mount+Vector3(0,end*.21,.16),bronze).rotation.y=PI/4
		var lamp := OmniLight3D.new()
		lamp.position = mount + Vector3(0,0,.39)
		lamp.light_color = Color("#ff993e")
		lamp.light_energy = 1.95
		lamp.omni_range = 3.35
		arch.add_child(lamp)
	for index in range(9):
		var angle := PI*index/8.0
		var edge := _box(arch,Vector3(0.76,0.54,0.72),Vector3(cos(angle)*1.41,1.60+sin(angle)*1.40,0.0),pale if index%3 else bronze)
		edge.rotation.z=angle-PI/2.0
	var beam := Node3D.new()
	arch.add_child(beam)
	var circle := MeshInstance3D.new()
	var pane := QuadMesh.new()
	pane.size = Vector2(2.41, 2.89)
	circle.mesh = pane
	circle.position = Vector3(0, 1.43, 0.02)
	var sheen := ShaderMaterial.new()
	sheen.shader = PORTAL_SURFACE
	circle.material_override = sheen
	circle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.add_child(circle)
	var spill := OmniLight3D.new()
	spill.position = Vector3(0,1.1,.86)
	spill.light_color = Color("#59ffe6")
	spill.omni_range = 3.8
	spill.light_energy = 1.65
	beam.add_child(spill)
	for i in range(4):
		var glyph := _box(arch,Vector3(.225,.225,.08),Vector3((i-1.5)*.35,2.59+.13*(1 if i in [1,2] else 0),.51),_material(["#a0f76a","#ff9855","#65caff","#38ffe0"][i],.3,true))
		glyph.rotation.z=PI*.25
	for index in range(25):
		var piece := _box(beam,Vector3(.045,.09,.045),Vector3(sin(index*2.73)*1.04,.48+float(index%8)*.26,cos(index*2.25)*.24),glass_on)
		piece.rotation_degrees=Vector3(20,46,23)
		motes.append(piece)
	beam.visible = false
	portals.append(beam)
	var crest := SphereMesh.new()
	crest.radial_segments = 15
	crest.rings=8
	var signet := _add_mesh(crest,dark_glass,at+Vector3(0,3.23,0),Vector3(.42,.51,.36))
	signet.rotation.y = 0.4
	_label(arch,"TIEFENTOR",Vector3(0,2.91,0.52),Color("#f7e3ad"))

func _camp() -> void:
	var copper := _material("#b96843")
	var wood := _material("#785044")
	var linen := _material("#edc482")
	var fabric := _material("#267b83")
	var base := Vector3(-3.3,.52,5.6)
	for index in range(2):
		var x := -0.26 if index==0 else 0.54
		_box(self,Vector3(.12,1.50,.12),base+Vector3(x,.69,0.05),wood)
	_box(self,Vector3(.99,.105,.20),base+Vector3(.13,1.40,.05),copper)
	var pennant := _box(self,Vector3(.75,.50,.045),base+Vector3(.13,1.08,.15),fabric)
	pennant.rotation.z=0.024
	_label(self,"SONNENRIFF",base+Vector3(.13,1.13,.19),Color("#fff3c8"),.00345)
	for position in [Vector3(2.5,.51,-8.5),Vector3(-1.8,.51,-8.6),Vector3(-4.0,.5,4.5),Vector3(66,.51,9.0)]:
		_box(self,Vector3(.13,.96,.13),position+Vector3.UP*.45,wood)
		_box(self,Vector3(.24,.11,.24),position+Vector3.UP*.84,copper)
		var flame := _material("#ffc983",0.46,true)
		_box(self,Vector3(.13,.22,.13),position+Vector3.UP*1.02,flame)
		_box(self,Vector3(.27,.065,.27),position+Vector3.UP*1.17,linen)

func _windsail(position: Vector3, tint: Color, size: float) -> void:
	var mast := Node3D.new()
	mast.position = position
	mast.scale = Vector3.ONE * size
	add_child(mast)
	var wood := _material("#745749")
	_box(mast, Vector3(.15, 3.83, .16), Vector3.UP * 1.84, wood)
	_box(mast, Vector3(1.28, .11, .11), Vector3(.44,3.37,.025),wood)
	_box(mast, Vector3(.43, .22, .48), Vector3.UP * 0.12, _material("#8b8f80"))
	var beam := SurfaceTool.new()
	beam.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cloth := ShaderMaterial.new()
	cloth.shader = SAIL
	cloth.set_shader_parameter("cloth",tint)
	beam.set_material(cloth)
	for tile_y in range(8):
		for tile_x in range(8):
			for corner in [Vector2i(0,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,0),Vector2i(1,1),Vector2i(0,1)]:
				var uv := Vector2(Vector2i(tile_x,tile_y)+corner)/8.0
				var width := .96 * (1.0 - uv.y*.33)
				beam.set_uv(uv)
				beam.set_normal(Vector3.BACK)
				beam.add_vertex(Vector3(.06+width*uv.x,3.31-1.84*uv.y+uv.x*uv.y*.71,.17*sin(uv.x*PI)))
	var banner := MeshInstance3D.new()
	banner.mesh = beam.commit()
	mast.add_child(banner)
	mast.rotation.y = -.16

func _art_rocks() -> void:
	var greens := [_material("#578957"),_material("#8aa685"),_material("#e7ae69")]
	var rng := RandomNumberGenerator.new()
	rng.seed=71
	for base in [Vector3(8.4,.52,5.0),Vector3(70.7,.52,10.2)]:
		for n in range(6):
			var rock := SphereMesh.new()
			rock.radial_segments=14
			rock.rings=7
			var stone := _add_mesh(rock,greens[n%3],base+Vector3(rng.randf_range(-.45,.45),.04,rng.randf_range(-.29,.29)),
				Vector3(rng.randf_range(.2,.61),rng.randf_range(.13,.37),rng.randf_range(.25,.58)))
			stone.rotation.y=rng.randf()*TAU

func _distant_islet(at: Vector3, dimensions: Vector3) -> void:
	# One batched mesh per silhouette, with no physics or gameplay objects.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cube := BoxMesh.new().surface_get_arrays(0)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(absf(at.x)*379)
	for x in range(-3,4):
		for z in range(-2,3):
			var r := Vector2(x/3.5,z/2.6).length()
			if r > 1.0:
				continue
			var h := .18 + pow(1.0-r,1.6)*.83 + rng.randf_range(.0,.19)
			var top := .25 + .07 * roundf((1.0-r)*3.0)
			var base := Vector3(x*.14,top,z*.2)
			_piece(surface,cube,base-Vector3.UP*h*.5,Vector3(.141,h,.201),Color("#516680").lerp(Color("#97adc4"),rng.randf()))
			_piece(surface,cube,base,Vector3(.144,.085,.202),Color("#91be56"))
			if z == 0 and x in [-2,0,1]:
				var height := rng.randf_range(.24,.44)
				_piece(surface,cube,base+Vector3.UP*height*.5,Vector3(.047,height,.05),Color("#654d52"))
				for i in 3:
					_piece(surface,cube,base+Vector3.UP*(height+.09*i),Vector3(.24-.06*i,.105,.25-.05*i),Color("#297e70"))
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_mesh(surface.commit(),mat,at,dimensions).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _piece(surface: SurfaceTool, cube: Array, at: Vector3, size: Vector3, tint: Color) -> void:
	var data := cube
	var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	for i in data[Mesh.ARRAY_INDEX]:
		surface.set_color(tint)
		surface.set_normal(normals[i])
		surface.add_vertex(at+vertices[i]*size)

func _add_mesh(mesh: Mesh, mat: Material, at: Vector3, size: Vector3) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh=mesh
	instance.material_override=mat
	instance.position=at
	instance.scale=size
	add_child(instance)
	return instance

func _box(parent: Node3D, size: Vector3, at: Vector3, mat: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	if not carved.has(mat):
		carved[mat] = PAINTER.build(WALL_FACES, mat)
	instance.mesh=carved[mat]
	instance.scale=size
	instance.position=at
	parent.add_child(instance)
	return instance

func _label(parent: Node3D, wording: String, at: Vector3, tint: Color, pixels := .0045) -> void:
	var sign := Label3D.new()
	sign.text=wording
	sign.pixel_size=pixels
	sign.font_size=42
	sign.modulate=tint
	sign.outline_size=8
	sign.outline_modulate=Color("#34434a")
	sign.position=at
	parent.add_child(sign)

func _material(tint: String, rough := 0.88, emissive := false) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color=Color(tint)
	result.albedo_texture=preload("res://art/soft/patina.png")
	result.uv1_triplanar=true
	result.uv1_scale=Vector3.ONE*1.9
	result.roughness=rough
	if emissive:
		result.emission_enabled=true
		result.emission=Color(tint)
		result.emission_energy_multiplier=.52
	return result

func set_gate(active: bool) -> void:
	for portal in portals:
		portal.visible=active

func _process(delta: float) -> void:
	clock+=delta
	for index in range(motes.size()):
		var mote := motes[index]
		mote.position.y += cos(clock*2.0+float(index)*1.27)*delta*.095
		mote.rotate_y(delta*.85)
