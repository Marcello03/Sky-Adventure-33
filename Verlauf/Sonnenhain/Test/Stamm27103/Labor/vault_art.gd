extends Node3D

const SOFT := preload("res://voxel_mesh.gd")
const D := preload("res://districts.gd")
const GUILD_AGENT := preload("res://art/expedition/pathfinder.glb")
const SWATCHES := [Color("#42bcb2"),Color("#e6b552"),Color("#e38872")]
const NAMES := ["Abenteuergilde","Baugilde","Kämpfergilde"]
var core: Node3D
var forge_light: OmniLight3D
var sail: Node3D
var hull: MeshInstance3D
var machining := 0.0
var plume:=Node3D.new()
var clock := 0.0

var forge_at:=D.FORGE
func build(twin:=false) -> void:
	if twin:
		forge_at=preload("res://twin_island.gd").FORGE
		_twin_hall()
	else:_grotto()
	_airship(D.DOCK,false)
	_airship(D.CITY_DOCK,true)
	_city()

func _grotto() -> void:
	for x in [14.1,22.50]:
		for z in [-5.25,-8.65,-11.5]:
			_column(Vector3(x,-7.5,z),6.3, Color("#77858a"))
	for z in [-6.0,-9.0,-11.7]:
		for x in [15.5,21.0]:
			_lamp(Vector3(x,-5.1,z),Color("#b994ff") if x<16.0 else Color("#83f1b6"),4.8,1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 812
	for cluster in range(10):
		var base := Vector3(13.6 + float(cluster%5)*1.95,-2.0,-5.4-float(cluster/5)*4.9)
		var span := rng.randf_range(1.9,4.9)
		# Preserve the sightline to the gate inscription.
		if absf(base.x-D.PORTAL.x)<1.0:
			span = minf(span,1.5)
		for segment in range(5):
			var first := base+Vector3(sin(segment*.67+cluster)*.34,-span*segment/5.0,cos(segment*.78)*.28)
			var next := base+Vector3(sin((segment+1)*.67+cluster)*.34,-span*(segment+1)/5.0,cos((segment+1)*.78)*.28)
			_rod(self,first,next,.105-float(segment)*.013,Color("#715144"))
			var leaf := _crystal(first+Vector3(.13,-.24,.13), Color("#5a925c"),Vector3(.17,.29,.11),false)
			leaf.rotation.z = sin(segment*1.5+cluster)*.83
	for pos in [Vector3(15.4,-7.4,-9.3),Vector3(14.5,-7.4,-11.5),Vector3(21.8,-7.45,-8.6),Vector3(17.4,-7.43,-11.5)]:
		for index in range(4):
			var crystal := _crystal(pos+Vector3(sin(index*2.4)*.23,.2,cos(index*2.4)*.22),Color("#70daa9"),Vector3(.14,.30+float(index)*.10,.15),true)
			crystal.rotation.z = -.45 + float(index)*.31
	_lamp(Vector3(16.2,-7.6,-14.3),Color("#9eb5ff"),4.1,0.87)
	_lamp(Vector3(17.3,-8.6,-17.2),Color("#e6b3ec"),4.4,1.1)
	_forge()

func _forge() -> void:
	var at := forge_at
	_box(self,at+Vector3.UP*.14,Vector3(1.64,.28,1.41),Color("#4e636d"))
	_box(self,at+Vector3.UP*.38,Vector3(1.37,.24,1.17),Color("#b88f69"))
	_box(self,at+Vector3.UP*.64,Vector3(1.15,.30,1.04),Color("#627780"))
	for side in [-1.0,1.0]:
		_box(self,at+Vector3(side*.67,.82,0),Vector3(.20,.81,.85),Color("#4d6170"))
		_rod(self,at+Vector3(side*.64,1.21,0),at+Vector3(side*.38,1.59,0),.11,Color("#c69770"))
	core = Node3D.new()
	core.position = at+Vector3.UP*1.39
	add_child(core)
	var gem := _crystal(core.position,Color("#a7fad9"),Vector3(.28,.41,.28),true)
	gem.reparent(core,true)
	for index in range(10):
		var t := TAU*index/10.0
		var piece := _box(core,Vector3(cos(t)*.47,0,sin(t)*.47),Vector3(.20,.075,.16),Color("#d2b787"))
		piece.rotation.y=-t
	forge_light = _lamp(at+Vector3.UP*1.64,Color("#81f9cb"),4.6,1.1)
	_sign(self,"SCHLÜSSELSTEINSCHMIEDE",at+Vector3(0,2.12,.18),Color("#b8e8c8"),.0039)

func pulse() -> void:
	machining = 2.15

func _airship(at: Vector3, city: bool) -> void:
	var ship := preload("res://art/heroes/cutter.glb").instantiate()
	ship.position=at
	add_child(ship)
	var balloon: Node3D = ship.get_node("Balloon")
	balloon.position.y=4.11
	if not city:
		hull=ship.get_node("Gondola")
		sail=balloon
		ship.add_child(plume)
		plume.position=Vector3(1.3,1.1,.45)
		var smoke=SphereMesh.new()
		smoke.height=1.
		smoke.radial_segments=7
		smoke.rings=4
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color("#baa993")
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		smoke.material=mat
		for i in 15:
			var puff=MeshInstance3D.new()
			puff.mesh=smoke
			puff.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			plume.add_child(puff)
	_sign(ship,"LUFTSCHIFF  [E]" if not city else "NACH SONNENRIFF  [E]",Vector3(0,1.02,-2.41),Color("#ffde93"),.0057)

func repair_visual(repaired: bool) -> void:
	if not is_instance_valid(sail): return
	plume.visible=not repaired
	sail.scale.y = 1.0 if repaired else .42
	sail.position = Vector3(0,4.11,0) if repaired else Vector3(-.61,2.64,.27)
	sail.rotation.z = 0.0 if repaired else -.34
	hull.rotation.z = 0.0 if repaired else .14

func _city() -> void:
	for index in range(D.GUILD_POINTS.size()):
		var center: Vector3 = D.GUILD_POINTS[index]
		var color: Color = SWATCHES[index]
		var width := 4.8 if index==1 else 3.85
		var roof_y := 6.15 if index==1 else 4.10
		_gable(center+Vector3(0,roof_y,-2.45), width,3.30,2.35 if index==1 else 1.62,color.darkened(.23))
		_box(self,center+Vector3(0,roof_y-0.05,.64),Vector3(width*2.0,.195,.28),Color("#b5a58a"))
		_box(self,center+Vector3(0,roof_y+.55,.59),Vector3(.81,.91,.25),Color("#213c4d"))
		_crystal(center+Vector3(0,roof_y+.68,.77),color.lightened(.22),Vector3(.22,.29,.12),true)
		for side in [-1.0,1.0]:
			_column(center+Vector3(side*2.24,0,.40),3.55,Color("#acac98"))
			var ribbon := _box(self,center+Vector3(side*1.71,2.62,.64),Vector3(.64,1.37,.12),color)
			ribbon.rotation.z=side*.11
		_box(self,center+Vector3(0,3.58,.52),Vector3(3.46,.66,.42),Color("#304853"))
		_sign(self,NAMES[index],center+Vector3(0,3.61,.77),color,.0060)
		var agent := GUILD_AGENT.instantiate() as Node3D
		agent.position=center+Vector3(0,0,.82)
		agent.scale=Vector3.ONE*1.09
		add_child(agent)
		_sign(self,"Aufträge & Handel  [E]",center+Vector3(0,1.77,1.34),Color("#e9dcc5"),.0038)
	for corner in [Vector3(54,4.02,2),Vector3(55,4.02,9),Vector3(81,4.02,2),Vector3(82,4.02,9),Vector3(63,4.02,-9),Vector3(73,4.02,-9)]:
		_gable(corner,2.72,2.72,1.35,Color("#366a78"))
		_box(self,corner+Vector3(.94,.47,-.54),Vector3(.36,1.22,.38),Color("#a88a70"))
		_box(self,corner+Vector3(.94,1.12,-.54),Vector3(.44,.17,.47),Color("#5b6770"))
	for at in [Vector3(65,.5,4),Vector3(71,.5,4),Vector3(65,.5,11),Vector3(71,.5,11)]:
		_column(at,2.0,Color("#998b75"))
		_crystal(at+Vector3.UP*2.27,Color("#ffd095"),Vector3(.22,.36,.22),true)
	_column(Vector3(68,.5,3),6.5,Color("#8dabb0"))
	_crystal(Vector3(68,7.42,3),Color("#8aead7"),Vector3(.78,1.07,.78),true)

func _gable(at: Vector3, width: float, depth: float, height: float, tint: Color) -> void:
	var roof := SurfaceTool.new()
	roof.begin(Mesh.PRIMITIVE_TRIANGLES)
	roof.set_material(_mat(tint))
	var corners := [
		Vector3(-width,0,-depth),Vector3(0,height,-depth),Vector3(width,0,-depth),
		Vector3(-width,0,depth),Vector3(0,height,depth),Vector3(width,0,depth)]
	var faces := [[0,1,2],[3,5,4],[0,3,4],[0,4,1],[1,4,5],[1,5,2],[0,2,5],[0,5,3]]
	for triangle in faces:
		for index in [triangle[0],triangle[2],triangle[1]]:
			roof.add_vertex(corners[index])
	roof.generate_normals()
	var shell := MeshInstance3D.new()
	shell.mesh=roof.commit()
	shell.position=at
	add_child(shell)
	_rod(self,at+Vector3(0,height,-depth-.05),at+Vector3(0,height,depth+.05),.096,tint.lightened(.27))
	for side in [-1.0,1.0]:
		_rod(self,at+Vector3(0,height,side*depth),at+Vector3(-width,0,side*depth),.072,tint.lightened(.29))
		_rod(self,at+Vector3(0,height,side*depth),at+Vector3(width,0,side*depth),.072,tint.lightened(.29))

func station(parent: Node3D, item: String) -> void:
	match item:
		"furnace":
			_box(parent,Vector3(0,.44,0),Vector3(.85,.90,.85),Color("#74828c"))
			_box(parent,Vector3(0,.95,0),Vector3(.61,.21,.61),Color("#a7a18d"))
			_box(parent,Vector3(0,.42,.445),Vector3(.49,.46,.087),Color("#392f35"))
			for y in [0.35,0.43,0.51]:
				var grate := _box(parent,Vector3(0,y,.50),Vector3(.38,.029,.035),Color("#d87b50"))
				grate.material_override = _mat(Color("#f98b53"),true)
		"anvil":
			_box(parent,Vector3(0,.17,0),Vector3(.65,.34,.53),Color("#745a4d"))
			_box(parent,Vector3(0,.42,0),Vector3(.32,.23,.29),Color("#465c67"))
			_box(parent,Vector3(-.10,.61,0),Vector3(.86,.18,.39),Color("#899fa7"))
			var horn := _box(parent,Vector3(.41,.61,0),Vector3(.37,.148,.26),Color("#aab9b4"))
			horn.rotation.y=.40

func _column(at: Vector3,height: float,tint: Color) -> void:
	_box(self,at+Vector3.UP*.165,Vector3(.89,.33,.87),tint.darkened(.19))
	_box(self,at+Vector3.UP*.42,Vector3(.68,.18,.66),tint.lightened(.13))
	_rod(self,at+Vector3.UP*.50,at+Vector3.UP*(height-.44),.27,tint)
	_box(self,at+Vector3.UP*(height-.42),Vector3(.65,.19,.66),tint.lightened(.17))
	_box(self,at+Vector3.UP*(height-.24),Vector3(.87,.20,.85),tint.darkened(.09))

func _box(parent: Node3D, at: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
	var object := MeshInstance3D.new()
	object.mesh = SOFT.prop(size)
	object.material_override = _mat(tint)
	object.position = at
	parent.add_child(object)
	return object

func _rod(parent: Node3D, a: Vector3,b: Vector3,radius: float,tint: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.radial_segments=16
	mesh.rings=1
	mesh.height=a.distance_to(b)
	mesh.top_radius=radius*.81
	mesh.bottom_radius=radius
	var shape := MeshInstance3D.new()
	shape.mesh=mesh
	shape.material_override=_mat(tint)
	shape.position=(a+b)*.5
	shape.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	parent.add_child(shape)

func _crystal(at: Vector3,tint: Color,size: Vector3,glow: bool) -> MeshInstance3D:
	var gem := SphereMesh.new()
	gem.radial_segments=16
	gem.rings=8
	var instance := MeshInstance3D.new()
	instance.mesh=gem
	instance.scale=size*2.0
	instance.position=at
	instance.material_override=_mat(tint,glow)
	add_child(instance)
	return instance

func _lamp(at: Vector3,tint: Color,radius: float,energy: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position=at
	light.light_color=tint
	light.omni_range=radius
	light.light_energy=energy
	add_child(light)
	return light

func _sign(parent: Node3D,caption:String,at: Vector3,tint: Color,pixels:float) -> void:
	var point := Label3D.new()
	point.position=at
	point.text=caption
	point.font_size=38
	point.pixel_size=pixels
	point.modulate=tint
	point.outline_size=8
	point.outline_modulate=Color("#253a43")
	parent.add_child(point)

func _mat(tint: Color,glow:=false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color=tint
	mat.albedo_texture=preload("res://art/soft/patina.png")
	mat.uv1_triplanar=true
	mat.uv1_scale=Vector3.ONE*1.9
	mat.roughness=.8
	mat.emission_enabled=glow
	if glow:
		mat.emission=tint
		mat.emission_energy_multiplier=.65
	return mat

func _process(delta: float) -> void:
	clock+=delta
	if plume.visible:
		for i in plume.get_child_count():
			var puff=plume.get_child(i)
			var t=fposmod(clock*.21+i/15.,1.)
			puff.position=Vector3(t*t*1.7+sin(i*5.+t*6.)*.36,t*5.8,cos(i*3.+t*4.)*.26)
			puff.scale=Vector3.ONE*(.24+t*1.65)
			puff.transparency=.42+.58*t*t
	machining=maxf(0.0,machining-delta)
	if is_instance_valid(core):
		core.rotate_y(delta*(4.5 if machining>0.0 else .53))
		core.position.y=forge_at.y+1.39+sin(clock*(6.0 if machining>0.0 else 1.7))*.12
		forge_light.light_energy=1.1 + machining*1.9

func timber_bundle(host:Node3D, left:bool) -> void:
	var props=preload("res://island_props.gd")
	var pile=Node3D.new()
	host.add_child(pile)
	pile.rotation.y=.13 if left else -.18
	for row in 3:
		for side in [-1,1]:
			var tint:Color=[Color("#884324"),Color("#b96633"),Color("#d48241")][row]
			var log_piece=props.box(pile,Vector3(.88+.04*side,.185,.295),Vector3(side*.03,-.405+.19*row,side*.153),tint)
			log_piece.rotation.z=.022*side
	for x in [-.26,.26]:
		props.box(pile,Vector3(.082,.604,.65),Vector3(x,-.19,0),Color("#ebbd71"))
		props.box(pile,Vector3(.13,.145,.054),Vector3(x,-.16,.336),Color("#31536a"))
		props.box(pile,Vector3(.056,.056,.025),Vector3(x,-.16,.368),Color("#ffc45c"))

func gallery(blocks:Dictionary) -> void:
	# Decorations sit on their supporting block and disappear with it.
	for z in [-5,-1]:
		var base:=Vector3i(6,0,z)
		if not blocks.has(base) or blocks[base].get_meta("placed",false):continue
		var post:Node3D=blocks[base]
		_box(post,Vector3.UP*2.,Vector3(.69,3.,.69),Color("#435671"))
		for y in [.68,3.34]:
			_box(post,Vector3.UP*y,Vector3(.93,.35,.93),Color("#98b1b9"))
		_box(post,Vector3.UP*3.02,Vector3(.78,.13,.78),Color("#e39a4f"))
		var beam:=_box(post,Vector3(0,3.83,(-3-z)*.5),Vector3(.82,.56,2.05),Color("#62798e"))
		beam.rotation.x=.035
		if z==-5:
			var seal:=_box(post,Vector3(-.45,3.79,2),Vector3(.25,.86,.86),Color("#ffc568"))
			seal.rotation.x=PI/4
			_box(seal,Vector3(-.15,0,0),Vector3(.12,.52,.52),Color("#204e65"))
			_box(seal,Vector3(-.23,0,0),Vector3(.1,.29,.29),Color("#74ffff")).material_override=_mat(Color("#74ffff"),true)
	for c in [Vector3i(2,0,-2),Vector3i(5,0,-4),Vector3i(7,0,-2),Vector3i(10,-3,-4),Vector3i(12,-5,-2),Vector3i(14,-7,-2),Vector3i(16,-8,-3),Vector3i(18,-8,-3)]:
		_caps(blocks,c,c.x in [7,10,14,18])

func _caps(blocks:Dictionary,c:Vector3i,lit:bool):
	if not blocks.has(c) or blocks[c].get_meta("placed",false) or blocks.has(c+Vector3i.UP):return
	var base:Node3D=blocks[c]
	var origin:=Vector3(0,.5,-.36 if c.z==-3 else 0.)
	for i in 3:
		var at:=origin+Vector3((i-1)*.235,0,.12 if i==0 else -.09)
		var h:float=[.29,.51,.2][i]
		_rod(base,at,at+Vector3.UP*h,.055,Color("#b4dadd"))
		var cap:=_box(base,at+Vector3.UP*h,Vector3(.35,.15,.32)*(.65+h),Color("#48daef"))
		cap.material_override=_mat(Color("#38dbff"),true)
		cap.rotation=Vector3(.1,i*.65,(i-1)*.21)
		_box(cap,Vector3.UP*.084,Vector3(.19,.064,.18),Color("#98f8ff"))
	if lit:
		var light:=_lamp(Vector3(c)+origin+Vector3(-.29,.87,0),Color("#93d9ff"),3.7,.72)
		light.reparent(base,true)

func _twin_hall():
	_forge()
	for side in [-1,1]:
		for x in [1.26,4.74]:
			_column(Vector3(x*side,-7.5,-25.95),5.95,Color("#456383"))
		for z in [-23,-25]:
			_lamp(Vector3(6.6*side,-5.55,z),Color("#83e7c3") if z==-25 else Color("#75caff"),4.75,.93)
		for i in 5:
			var start:=Vector3(side*(6.3+i*.33),-1.52,-24.6+i*.61)
			for j in range(2+i%4):
				var end:=start+Vector3(.12*sin(j+i),-.43,.13*cos(j))
				_rod(self,start,end,.064,Color("#614138"))
				_box(self,end,Vector3(.23,.32,.12),Color("#4c9868")).rotation.z=.75 if j%2 else -.75
				start=end

func court(blocks:Dictionary):
	for side in [-1,1]:
		for i in [1,4,6,8]:
			_caps(blocks,Vector3i(4*side,-i,-12-i),i in [4,8])
		for x in [1,5]:
			for y in range(1,5):
				var c:=Vector3i(x*side,y,-12)
				if not blocks.has(c) or blocks[c].get_meta("placed",false):continue
				_box(blocks[c],Vector3(0,0,.52),Vector3(1,.98,.19),Color("#e4cb96"))
				if y==1 or y==4:_box(blocks[c],Vector3(0,.3,.61),Vector3(1.1,.14,.22),Color("#a78255"))
		for x in [2,3,4]:
			var c:=Vector3i(x*side,4,-12)
			if not blocks.has(c) or blocks[c].get_meta("placed",false):continue
			_box(blocks[c],Vector3(0,0,.55),Vector3(.99,1,.21),Color("#ffe4ab"))
			if x==3:
				_box(blocks[c],Vector3(0,0,.73),Vector3(.57,.57,.16),Color("#365167")).rotation.z=PI/4
				_box(blocks[c],Vector3(0,0,.84),Vector3(.31,.31,.12),Color("#6ee3dc")).rotation.z=PI/4
		for p in [Vector3i(5,0,-9),Vector3i(4,0,-7),Vector3i(6,0,-12),Vector3i(8,5,-6),Vector3i(5,5,-12),Vector3i(5,0,-4)]:
			p.x*=side
			if not blocks.has(p) or blocks.has(p+Vector3i.UP) or blocks[p].get_meta("placed",false):continue
			for j in 7:
				var a:=j*2.4
				var leaf:=_box(blocks[p],Vector3(.26*cos(a),.66,.26*sin(a)),Vector3(.17,.54,.14),Color("#77ba3d") if j%2 else Color("#406f38"))
				leaf.rotation=Vector3(.9,a,0)
			for j in 3:
				_box(blocks[p],Vector3(.15*cos(j*2.),.84+.12*j,.15*sin(j*2.)),Vector3(.19,.25,.2),Color("#bf467a"))
		_caps(blocks,Vector3i(2*side,-8,-23),false)
		_caps(blocks,Vector3i(7*side,-8,-25),false)
