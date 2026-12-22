extends RefCounted

const SOFT := preload("res://voxel_mesh.gd")

static func box(parent: Node3D, size: Vector3, position: Vector3, tint: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = SOFT.prop(size)
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.albedo_texture=preload("res://art/soft/patina.png")
	material.uv1_triplanar=true
	material.uv1_scale=Vector3.ONE*1.9
	material.roughness = .83
	part.material_override = material
	part.position = position
	parent.add_child(part)
	return part

static func chicken() -> Node3D:
	var bird := Node3D.new()
	box(bird, Vector3(0.44, 0.39, 0.60), Vector3(0, 0.36, 0), Color("#fff5dc"))
	box(bird, Vector3(0.29, 0.32, 0.29), Vector3(0, 0.60, -0.25), Color("#fffaee"))
	box(bird, Vector3(0.15, 0.11, 0.15), Vector3(0, 0.56, -0.44), Color("#eea63d"))
	box(bird, Vector3(0.11, 0.13, 0.19), Vector3(0, 0.79, -0.24), Color("#d95244"))
	for side in [-1.0, 1.0]:
		box(bird, Vector3(0.06, 0.06, 0.06), Vector3(side * 0.14, 0.65, -0.33), Color("#2d2531"))
		box(bird, Vector3(0.06, 0.19, 0.09), Vector3(side * 0.13, 0.12, 0), Color("#d78e41")).name = "Leg0" if side < 0 else "Leg1"
	return bird

static func chest() -> Node3D:
	var crate := Node3D.new()
	box(crate, Vector3(0.77, 0.44, 0.54), Vector3(0, 0.22, 0), Color("#8e4d2a"))
	var lid := box(crate, Vector3(0.81, 0.15, 0.58), Vector3(0, 0.48, 0), Color("#b8753e"))
	lid.name = "Lid"
	for side in [-1.0, 1.0]:
		box(crate, Vector3(0.07, 0.45, 0.56), Vector3(side * 0.27, 0.23, 0), Color("#424e60"))
		box(lid, Vector3(.08,.17,.60), Vector3(side*.27,0,0), Color("#197579"))
		box(lid, Vector3(.09,.048,.62), Vector3(side*.27,.065,0), Color("#e9b452"))
		for y in [.095,.35]:
			box(crate,Vector3(.037,.037,.025),Vector3(side*.27,y,.29),Color("#e9b452"))
	box(crate, Vector3(.78,.058,.56),Vector3(0,.055,0),Color("#176461"))
	box(crate, Vector3(.16,.16,.039),Vector3(0,.32,.296),Color("#edb846")).rotation.z = PI/4
	box(crate, Vector3(.093,.093,.044),Vector3(0,.32,.316),Color("#119290")).rotation.z = PI/4
	return crate

static func hare() -> Node3D:
	var animal := Node3D.new()
	var fur := Color("#a9856f")
	box(animal, Vector3(0.38, 0.37, 0.56), Vector3(0, 0.27, 0.02), fur)
	box(animal, Vector3(0.25, 0.27, 0.30), Vector3(0, 0.39, -0.25), fur.lightened(0.12))
	box(animal, Vector3(0.14, 0.14, 0.12), Vector3(0, 0.31, 0.33), Color("#f5dec3"))
	for side in [-1.0, 1.0]:
		var ear := box(animal, Vector3(0.075, 0.27, 0.09), Vector3(side * 0.072, 0.62, -0.22), fur.lightened(0.19))
		ear.rotation.x = -0.18
		ear.rotation.z = -side * 0.13
		box(animal, Vector3(0.039, 0.045, 0.04), Vector3(side * 0.125, 0.43, -0.35), Color("#322c2c"))
		box(animal, Vector3(0.14, 0.12, 0.26), Vector3(side * 0.17, 0.075, 0.02), fur.darkened(0.18)).name = "Leg0" if side < 0 else "Leg1"
	return animal
