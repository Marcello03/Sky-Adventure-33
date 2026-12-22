extends SubViewportContainer

const MODEL := preload("res://art/motion/rangers.glb")
const HUMAN := preload("res://art/motion/human.glb")
var body: Node3D
var human := false
var walking := false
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
const TONES := [["f2b37c","b96945","753f32"],["6cc487","3cacab","aaa748"],["edac44","efcb93","ba6934"],["995433","633751","ca8958"]]
const COLORS := {
	"eyes":["21b8ba","70aa32","df8920","6984f9","995de9"],
	"hair":["502439","ac4133","f3be54","313653","e7dbea"],
	"scarf":["d43239","ffc33c","39d8bf","413265","ffecbf"],
	"coat":["12a7a4","3968bd","a24589","cf4d3e","648d41"]
}
var profile := {}
var yaw := .16
var created := false

static func color_for(data:Dictionary, key:String) -> Color:
	var palette: Array = TONES[int(data.get("kind",0))%4] if key=="tone" else COLORS[key]
	return Color(palette[posmod(int(data.get(key,0)),palette.size())])

func refresh() -> void:
	var race := int(profile.get("kind",0))%4
	if human != (race==0):
		human = race==0
		body.free()
		body = HUMAN.instantiate() if human else MODEL.instantiate()
		get_child(0).add_child(body)
		rest.clear()
		for node in body.get_children():
			rest[node.name]=node.transform
	tint_body(body,profile,worn)

static func tint_body(model:Node3D,data:Dictionary,gear:Array) -> void:
	var race:=int(data.get("kind",0))%4
	for part in model.get_children():
		if not part is MeshInstance3D:
			continue
		if part.name.begins_with("Face"):
			part.visible = part.name=="Face"+str(race)
		if part.name.begins_with("Hair"):
			part.visible = part.name=="Hair"+str(data.get("style",0)) and "helm" not in gear
		for i in part.mesh.get_surface_count():
			var mat = part.mesh.surface_get_material(i)
			var key: String = {"Skin":"tone","Locks":"hair","Uniform":"coat","Iris":"eyes","LocksShade":"hair","Scarf":"scarf"}.get(mat.resource_name,"")
			if key!="":
				var tint = mat.duplicate()
				tint.albedo_color=color_for(data,key)
				if mat.resource_name=="LocksShade":
					tint.albedo_color=tint.albedo_color.darkened(.2)
				part.set_surface_override_material(i,tint)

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
	viewport.msaa_3d = Viewport.MSAA_2X
	add_child(viewport)
	viewport.gui_disable_input = true
	body = MODEL.instantiate()
	viewport.add_child(body)
	refresh()
	for key in worn:
		for anchor in FIT["armor" if key in CRAFT.CHEST else key]:
			var part: Node3D = CRAFT.MODELS[key].instantiate()
			body.add_child(part)
			part.position = anchor
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.19
	camera.position = Vector3(0.0, 0.95, 3.0)
	viewport.add_child(camera)
	camera.look_at(Vector3(0.0, 0.90, 0.0))
	camera.make_current()
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-29, 25, 0)
	sun.light_color = Color("#fff0cf")
	sun.light_energy = 1.25
	viewport.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-14, -48, 0)
	fill.light_color = Color("#97e4ee")
	fill.light_energy = 0.58
	viewport.add_child(fill)

func _process(delta: float) -> void:
	clock += delta
	if human:
		pose_human(body,rest,clock,walking,yaw)
		return
	body.rotation.y = yaw + sin(clock*.9)*.095
	var breath:=sin(clock*2.7)
	body.position.y=breath*.009
	for child in body.get_children():
		if child.name.begins_with("Face") or child.name.begins_with("Hair"):
			child.rotation.y=.14*sin(clock*1.28)
			child.position.y=breath*.012
		elif child.name in ["HandL","HandR"]:
			var side:=1 if child.name=="HandR" else -1
			child.position.y=.02*breath+.017*side*sin(clock*3.1)
			child.position.z=side*.038*sin(clock*2.1)

static func pose_human(model:Node3D,base:Dictionary,phase:float,moving:bool,heading:float) -> void:
	var stride:=sin(phase*7.2) if moving else 0.0
	# The wrist turns just before the foot reaches the end of its stride.
	var swing:=sin(phase*7.2+.18) if moving else 0.0
	var breath:=sin(phase*2.7)
	var bob:=absf(stride)*.044+breath*.012
	var look:=.17*sin(phase*1.52)+.06*stride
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
			part.position+=Vector3(side*.018*breath,bob+.024*side*sin(phase*3.1)+absf(swing)*.083,-side*swing*.26)
			if not moving:
				part.position+=Vector3(0,.028*side,.044*side)
			part.rotation=Vector3(-.23-side*swing*.55,side*(.39+.12*breath),side*(.31+.08*breath)+.09)
		elif part.name in ["Coat","Pack"]:
			part.position.y+=bob
			part.rotation.y=-.11*stride
			if part.name=="Pack":part.position.x+=.03*stride
		else:
			part.position.y+=bob+.009*breath
			part.rotation.y=look
			if part.name=="Eyes":
				part.position+=Vector3(.30*sin(look),0,.30*(cos(look)-1.))
				part.scale.y=lerpf(.065,1.,smoothstep(.015,.096,absf(fmod(phase,3.67)-2.8)))
