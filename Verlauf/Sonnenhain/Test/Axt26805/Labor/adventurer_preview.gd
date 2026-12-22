extends SubViewportContainer

const MODEL := preload("res://art/motion/rangers.glb")
var body: Node3D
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
	for part in body.get_children():
		if not part is MeshInstance3D:
			continue
		if part.name.begins_with("Face"):
			part.visible = part.name=="Face"+str(race)
		if part.name.begins_with("Hair"):
			part.visible = part.name=="Hair"+str(profile.get("style",0)) and "helm" not in worn
		for i in part.mesh.get_surface_count():
			var mat = part.mesh.surface_get_material(i)
			var key: String = {"Skin":"tone","Locks":"hair","Uniform":"coat","Iris":"eyes"}.get(mat.resource_name,"")
			if key!="":
				var tint = mat.duplicate()
				tint.albedo_color=color_for(profile,key)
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
