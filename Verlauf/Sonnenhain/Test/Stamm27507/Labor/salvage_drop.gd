extends Node3D

const CRAFT := preload("res://crafting.gd")

var items := {}
var floaters := Node3D.new()
var clock := 0.0
var loose_shard := false

func _ready() -> void:
	loose_shard = items.size()==1 and items.has("sharp")
	add_child(floaters)
	var index := 0
	for item in items:
		var piece := _model(item)
		if piece != null:
			floaters.add_child(piece)
			piece.position.x = float(index) * 0.38 - float(items.size() - 1) * 0.19
			index += 1
			continue
		var sprite := Sprite3D.new()
		sprite.texture = CRAFT.icon(item)
		sprite.pixel_size = 0.0056 if sprite.texture.get_width() < 110 else 0.00225
		sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sprite.shaded = false
		sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sprite.position.x = float(index) * 0.38 - float(items.size() - 1) * 0.19
		floaters.add_child(sprite)
		index += 1
	floaters.position.y = .51 if loose_shard else .33

func _process(delta: float) -> void:
	clock += delta
	var pop := sin(clampf(clock / 0.42, 0.0, 1.0) * PI) * 0.24
	floaters.rotation.z = sin(clock * 2.35) * 0.07
	if items.size()==1 and items.has("plank"):
		floaters.position.y=.31+sin(clock*2.4)*.032+pop
		floaters.rotation.y=clock*.57+position.x*2.1+position.z
	elif loose_shard:
		floaters.position.y = .51 + sin(clock*2.65)*.055 + pop
		# Show the full face on approach, briefly turning edge-on.
		var spin:=clock*1.35
		floaters.rotation.y=spin-.44*sin(2.0*spin)
	else:
		floaters.position.y = 0.34 + sin(clock * 3.4) * 0.075 + pop
		floaters.rotation.y=clock*.88

func _model(item: String) -> Node3D:
	var art := Node3D.new()
	if CRAFT.MODELS.has(item):
		var model: Node3D = CRAFT.MODELS[item].instantiate()
		art.add_child(model)
		if item=="stone_axe" and items.size()==1:
			model.rotation.z=-.59
			model.scale=Vector3.ONE*1.18
			model.position=Vector3(-.075,-.08,0)
			return art
		model.rotation.z=2.49 if item=="sharp" else -.56
		if item=="sharp":model.rotate_object_local(Vector3.UP,PI)
		model.scale=Vector3.ONE*(1.68 if loose_shard else .62)
		model.position.y=0 if item in ["storm_ingot","sharp"] else -.09
		return art
	if item=="plank" and items.size()>1:
		var bundle:Node3D=preload("res://art/finds/plank.glb").instantiate()
		art.add_child(bundle)
		bundle.rotation.x=.24
		bundle.scale=Vector3.ONE*.42
		return art
	if item in ["wood","plank"]:
		var split:=preload("res://art/finds/split_wood.glb").instantiate() as Node3D
		art.add_child(split)
		split.rotation=Vector3(.32,0,-.12)
		split.scale=Vector3.ONE*(1.08 if items.size()==1 else .42)
		return art
	if item == "sharp" or item == "stone" or item == "ore":
		var rock := SphereMesh.new()
		rock.radial_segments = 16
		rock.rings = 8
		var tint := Color("#6f9aaf") if item == "sharp" else Color("#7b949e")
		_add_mesh(art, rock, tint, Vector3.ZERO, Vector3(0.35, 0.125, 0.25) if item == "sharp" else Vector3(0.30, 0.21, 0.25), Vector3(-0.16, 0.26, 0.32))
		if item == "sharp":
			_add_mesh(art, rock, Color("#aeccd3"), Vector3(0.055, 0.048, 0.005), Vector3(0.22, 0.045, 0.135), Vector3(-0.16, 0.26, 0.32))
		elif item == "ore":
			for index in range(3):
				_add_mesh(art, rock, Color("#da9359"), Vector3(-0.083 + 0.08 * index, 0.064 + 0.014 * sin(index), 0.051), Vector3(0.062, 0.041, 0.059), Vector3(index * 0.32, 0.27, 0.0))
		return art
	art.free()
	return null

func _add_mesh(parent: Node3D, mesh: Mesh, tint: Color, at: Vector3, dimensions: Vector3, angles: Vector3) -> void:
	var instance := MeshInstance3D.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.albedo_texture=preload("res://art/soft/patina.png")
	material.uv1_triplanar=true
	material.uv1_scale=Vector3.ONE*1.9
	material.roughness = 0.84
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.scale = dimensions
	instance.rotation = angles
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
