extends SubViewportContainer

const HEADS := [
	null, preload("res://art/motion/echse.glb"),
	preload("res://art/motion/loewe.glb"), preload("res://art/motion/affe.glb"),
	preload("res://art/motion/heldin.glb"), preload("res://art/motion/echsin.glb"),
	preload("res://art/motion/loewin.glb"), preload("res://art/motion/aeffin.glb")
]
const MARKS := preload("res://art/motion/zeichen.glb")
const HUMAN := preload("res://art/motion/human.glb")
var body: Node3D
var body_kind := -1
var walking := false
var greeting := 0.0
var rest := {}
var worn := []
const CRAFT := preload("res://crafting.gd")
const FIT := {
	"helm":[Vector3(0,1.58,.026)],
	"armor":[Vector3(0,.833,.044)],
	"guards":[Vector3(-.46,.68,.064),Vector3(.46,.68,.064)],
	"boots":[Vector3(-.22,.19,.052),Vector3(.22,.19,.052)]
}
const KINDS := ["Mensch","Echsenmensch","Löwenmensch","Affenmensch"]
const STYLES := [
	["Wind", "Zopf", "Kamm"], ["Fächer", "Welle", "Hörner"],
	["Sonne", "Zopf", "Sturm"], ["Wirbel", "Knoten", "Schweif"],
	["Fächer", "Zopf", "Dutt"], ["Fächer", "Welle", "Hörner"],
	["Kurz", "Zopf", "Sturm"], ["Brise", "Blüte", "Zöpfe"]
]
const TONES := [["f2b37c","b96945","753f32","4b2c35"],["6cc487","3cacab","aaa748","bf62c8"],["edac44","efcb93","ba6934","c55234"],["995433","633751","ca8958","4e3436"]]
const COLORS := {
	"eyes":["21b8ba","70aa32","df8920","6984f9","995de9"],
	"hair":["502439","ac4133","f3be54","313653","e7dbea"],
	"scarf":["d43239","ffc33c","39d8bf","413265","ffecbf"],
	"coat":["12a7a4","3968bd","a24589","cf4d3e","648d41"]
}
var profile := {}
var yaw := .16
var created := false

static func traveller(data:Dictionary) -> String:
	var given_name:=str(data.get("traveller","")).strip_edges()
	if not given_name.is_empty():return given_name
	return "Reisende" if data.get("form",0)==1 else "Reisender"

static func color_for(data:Dictionary, key:String) -> Color:
	var palette: Array = TONES[int(data.get("kind",0))%4] if key=="tone" else COLORS[key]
	return Color(palette[posmod(int(data.get(key,0)),palette.size())])

# The first four entries retain the original save indices.
static func model_index(data:Dictionary) -> int:
	return posmod(int(data.get("kind",0)),4) + 4*clampi(int(data.get("form",0)),0,1)

# Head pivots, grips, boots and outfit are shared across all views.
static func build_body(kind:int) -> Node3D:
	var model:Node3D = HUMAN.instantiate()
	var details:Node3D = MARKS.instantiate()
	for part in details.get_children():
		if part.name.ends_with(str(kind)):
			part.owner=null
			details.remove_child(part)
			model.add_child(part)
	details.free()
	if kind == 0:
		return model
	for part in model.get_children():
		if part.name in ["Eyes", "Face0"] or part.name.begins_with("Hair"):
			part.free()
	var head:Node3D = HEADS[kind].instantiate()
	for part in head.get_children():
		part.owner=null
		head.remove_child(part)
		model.add_child(part)
	head.free()
	return model

func refresh() -> void:
	var race := model_index(profile)
	if not body or body_kind != race:
		body_kind = race
		if body:
			body.free()
		body = build_body(race)
		get_child(0).add_child(body)
		rest.clear()
		for node in body.get_children():
			rest[node.name]=node.transform
		for key in worn:
			for anchor in FIT["armor" if key in CRAFT.CHEST else key]:
				var part:Node3D = CRAFT.MODELS[key].instantiate()
				body.add_child(part)
				part.position = anchor
	tint_body(body,profile,worn)
	pose_human(body,rest,clock,walking,yaw)

const CHANNELS := {
	"Skin":"tone", "Ear":"tone", "SkinShade":"tone", "SkinLight":"tone",
	"Locks":"hair", "Brow":"hair", "LocksShade":"hair", "LocksLight":"hair",
	"Uniform":"coat", "Scarf":"scarf",
	"Iris":"eyes", "IrisRim":"eyes", "IrisLight":"eyes",
}

static func tint_body(model:Node3D,data:Dictionary,gear:Array) -> void:
	for part in model.get_children():
		if not part is MeshInstance3D:
			continue
		if part.name.begins_with("Stars"):
			part.visible = data.get("marks",0)==1
		elif part.name.begins_with("Stripes"):
			part.visible = data.get("marks",0)==2
		elif part.name.begins_with("Hair"):
			part.visible = part.name=="Hair"+str(data.get("style",0)) and "helm" not in gear
		for i in part.mesh.get_surface_count():
			var mat = part.mesh.surface_get_material(i)
			if not mat or not CHANNELS.has(mat.resource_name):continue
			var tint = part.get_surface_override_material(i)
			if not tint:
				tint = mat.duplicate()
				part.set_surface_override_material(i,tint)
			var c := color_for(data, CHANNELS[mat.resource_name])
			match mat.resource_name:
				"IrisRim": c=c.darkened(.62)
				"IrisLight": c=c.lightened(.43)
				"Ear": c=c.lerp(Color("#b04342"),.42)
				"Brow": c=c.lerp(Color("#311527"),.65)
				"LocksShade": c=c.darkened(.20)
				"LocksLight": c=c.lerp(Color("#fff0b1"),.32)
				"SkinShade": c=c.darkened(.24)
				"SkinLight": c=c.lerp(Color("#fff1b3"),.44)
			tint.albedo_color=c

var clock := 0.0

func _ready() -> void:
	custom_minimum_size = Vector2(386,407) if created else Vector2(122,222)
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var viewport := SubViewport.new()
	viewport.size = Vector2i(122, 222)
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.msaa_3d = Viewport.MSAA_4X
	add_child(viewport)
	viewport.gui_disable_input = true
	refresh()
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.26 if created else 2.19
	camera.position = Vector3(0.0, 0.95, 3.0)
	viewport.add_child(camera)
	camera.look_at(Vector3(0.0, 0.97, 0.0))
	camera.make_current()
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-29, 25, 0)
	sun.light_color = Color("#fff0cf")
	sun.light_energy = 1.17
	viewport.add_child(sun)
	var fill := DirectionalLight3D.new()
	# Cool bounce from below keeps the chin and the lining readable.
	fill.rotation_degrees = Vector3(16, -48, 0)
	fill.light_color = Color("#97e4ee")
	fill.light_energy = 0.48
	viewport.add_child(fill)

	# A narrow warm edge separates the hair and pack from the sky.
	if created:
		var rim := DirectionalLight3D.new()
		rim.rotation_degrees = Vector3(-28, -148, 0)
		rim.light_color = Color("#ffcb86")
		rim.light_energy = 1.34
		viewport.add_child(rim)

func _process(delta: float) -> void:
	clock += delta
	pose_human(body,rest,clock,walking,yaw)
	if greeting>0.:
		greeting=maxf(greeting-delta,0.)
		if not walking:greet(1.-greeting)

# The hands meet just in front of the scarf and settle back at the belt.
func greet(t:float) -> void:
	var lift:=smoothstep(.04,.32,t)*(1.-smoothstep(.52,.97,t))
	var touch:=smoothstep(.20,.34,t)*(1.-smoothstep(.39,.52,t))
	for side in [-1.,1.]:
		var glove:=body.get_node("HandR" if side>0. else "HandL") as Node3D
		var raised:=Basis(Vector3.BACK,-side*1.72)*Basis(Vector3.RIGHT,-.45)*Basis(Vector3.UP,side*1.26)
		var point:=Vector3(side*(.32-.059*touch),.866+.025*touch,.41)
		glove.position=glove.position.lerp(point,lift)
		glove.basis=glove.basis.slerp(raised,lift)

static func pose_human(model:Node3D,base:Dictionary,phase:float,moving:bool,heading:float) -> void:
	var stride:=sin(phase*7.2) if moving else 0.0
	# The wrist turns just before the foot reaches the end of its stride.
	var swing:=sin(phase*7.2+.18) if moving else 0.0
	var breath:=sin(phase*2.7)
	var bob:=absf(stride)*.044+breath*.012
	var look:=.17*sin(phase*1.52)+.06*stride
	var openness:=smoothstep(.024,.109,absf(fmod(phase,3.67)-2.8))
	model.rotation.y=heading
	for part in model.get_children():
		if not base.has(part.name):continue
		part.transform=base[part.name]
		var side:=1.0 if part.name.ends_with("R") else -1.0
		if part.name.begins_with("Foot"):
			part.position.z+=side*(stride*.214+.029)
			part.position.y+=maxf(0.,side*cos(phase*7.2))*.108 if moving else 0.
			part.rotation=Vector3(-side*stride*.26,side*.26,0)
		elif part.name.begins_with("Hand"):
			# Let the knuckles face the viewer and the thumb rest inwards.
			# Roll the wrist about the local grip before swinging the cuff.
			var arc:=side*swing
			part.position+=Vector3(side*(.018+.009*breath),bob-.007+.014*side*sin(phase*3.1)+absf(arc)*.062,.047-.25*arc)
			part.basis=Basis(Vector3.BACK,side*(.29+.035*breath))
			part.basis*=Basis(Vector3.RIGHT,-.16-arc*.49)
			part.basis*=Basis(Vector3.UP,side*(1.03+.07*breath))
		elif part.name in ["Coat","Pack"]:
			part.position.y+=bob
			part.rotation.y=-.11*stride
			if part.name=="Pack":part.position.x+=.03*stride
		else:
			part.position.y+=bob+.009*breath
			part.rotation.y=look
			if part.name=="Eyes":
				var depth:float=base[part.name].origin.z
				part.position+=Vector3(depth*sin(look),0,depth*(cos(look)-1.))
				part.visible=openness>.18
				part.scale.y=maxf(.18,openness)
			elif part.name.begins_with("Lids"):
				part.visible=openness<=.18
