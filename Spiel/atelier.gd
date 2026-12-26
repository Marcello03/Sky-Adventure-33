extends MultiMeshInstance3D

const TORCH = preload("res://art/atelier/fackel.glb")
const LOG_MODEL = preload("res://art/atelier/stamm.glb")
const COLORS = ["ffd34c","ff9a20","ff3008","f51008","bc0c08"]
static var poses: Array[MultiMesh] = []
static var timber: Mesh
var elapsed := 0.0

static func trunk() -> Mesh:
	if not timber:
		var scene := LOG_MODEL.instantiate()
		timber = scene.mesh if scene is MeshInstance3D else scene.find_child("Stammblock_V17",true,false).mesh
		# V17 stores the bark and end grain as linear vertex colours.
		# The GLB imports with a plain white material in Compatibility.
		var bark := StandardMaterial3D.new()
		bark.vertex_color_use_as_albedo = true
		bark.vertex_color_is_srgb = false
		bark.roughness = .85
		timber.surface_set_material(0,bark)
		scene.free()
	return timber

static func prepare_fire():
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var cube := BoxMesh.new()
	cube.material = mat
	var frames = JSON.parse_string(FileAccess.get_file_as_string("res://art/atelier/feuer.json"))
	for frame in frames:
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_colors = true
		batch.mesh = cube
		batch.instance_count = frame.size()
		for i in frame.size():
			var p = frame[i]
			batch.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*p[3]),Vector3(p[0],p[1],p[2])))
			# The opaque mantle hides the inner yellow voxels. Carry their
			# glow onto the lower exterior without changing the silhouette.
			var heat := 1.0-smoothstep(1.06,1.58,float(p[1]))
			var tint := Color(COLORS[int(p[4])]).lerp(Color("ffdf48"),heat*.85)
			if p[3]<.04: tint=Color("ffbb38")
			batch.set_instance_color(i,tint)
		poses.append(batch)

func _ready():
	if poses.is_empty(): prepare_fire()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	multimesh = poses[0]

func _process(delta):
	elapsed = fmod(elapsed+delta,3.0)
	var frame := int(elapsed*8.) % poses.size()
	if multimesh != poses[frame]: multimesh = poses[frame]
