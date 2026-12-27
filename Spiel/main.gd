extends Node3D

const TWIN=preload("res://twin_island.gd")
var twin_layout:=false
var live_window

const NAMES := ["Erde", "Gras", "Stein", "Eisenerz", "Holz", "Laub", "Mauerstein", "Bretter", "Schlüsselsteinfragment", "Goldader", "Türkisziegel", "Bernsteinziegel", "Korallenziegel"]
const COLORS := [Color("#986b50"), Color("#75ae57"), Color("#788398"), Color("#a36b63"), Color("#a4784e"), Color("#61944b"), Color("#9eaab6"), Color("#c99863"), Color("#8cefc7"), Color("#e9bc54"), Color("#55a7a6"), Color("#dea451"), Color("#ce7970")]
const SPAWN := Vector3(0.0, 2.0, 10.0)
const REACH := 5.5
const SIDES: Array[Vector3i] = [Vector3i.RIGHT, Vector3i.LEFT, Vector3i.UP, Vector3i.DOWN, Vector3i.BACK, Vector3i.FORWARD]
const VOXEL_MESH := preload("res://voxel_mesh.gd")
const DAYLIGHT_FILL := .53
const DAYLIGHT_FOG := .006
const BLOCK_SHADER := preload("res://blocks.gdshader")
const SAVE_PATH := "user://starter-island.cfg"
const STARTER := preload("res://starter_island.gd")
const WOOLLY := preload("res://art/soft/woolly.glb")
const PROPS := preload("res://island_props.gd")
const CHEST_POS := Vector3(-11, 0.5, -3)
const PEBBLES := [Vector3i(-2, 0, 3), Vector3i(-3, 0, 5), Vector3i(-8, 0, 6), Vector3i(1, 0, -4), Vector3i(5, 0, 4), Vector3i(-8, 0, -3)]

var blocks := {}
var material_cache: Array[ShaderMaterial] = []
var mesh_cache := {}
var building_home := true
var terrain_batches := preload("res://terrain_batches.gd").new()
var terrain_shadows := preload("res://terrain_shadows.gd").new()
var objective := Label.new()
var save_failed := false
var load_failed := false
var block_shape := BoxShape3D.new()
var inventory := [6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
var sticks := 0
var stones := 0
var has_axe := false
var chest_open := false
var picked := []
var pickups := {}
var chest: Node3D
var chickens: Array[Dictionary] = []
var mining_cell := Vector3i.ZERO
var mining_time := 0.0
var mine_bar := ProgressBar.new()
var items_label := Label.new()
var notice := Label.new()
var notice_time := 0.0
var selected := 0
var player := CharacterBody3D.new()
var camera := Camera3D.new()
var hotbar := HBoxContainer.new()
var slots: Array[Label] = []
var hint := Label.new()
var outline := MeshInstance3D.new()

func _ready() -> void:
	_build_sky()
	for kind in range(NAMES.size()):
		var material := ShaderMaterial.new()
		material.shader = BLOCK_SHADER
		if kind==2:
			material.set_shader_parameter("fels_color",preload("res://art/bruch_v8/Fels_Farbe.png"))
			material.set_shader_parameter("fels_normal",preload("res://art/bruch_v8/Fels_Normal.png"))
		if kind in [0, 1]:
			material.set_shader_parameter("clay", preload("res://art/atelier/erde.png"))
		if kind == 1:
			material.set_shader_parameter("meadow", preload("res://art/atelier/wiese.png"))
			material.set_shader_parameter("fringe", preload("res://art/atelier/kante.png"))
		material.set_shader_parameter("kind", kind)
		material.set_shader_parameter("pigment",preload("res://art/soft/pigment_atlas.png"))
		material.set_shader_parameter("engraving",preload("res://art/soft/curl_stamp.png"))
		material_cache.append(material)
	if FileAccess.file_exists(_path()):
		if not _load_island():
			load_failed = true
			process_mode = Node.PROCESS_MODE_DISABLED
			for unused in [objective, mine_bar, items_label, notice, player, camera, hotbar, hint, outline]:
				unused.free()
			return
	else:
		_build_island()
	if twin_layout:
		material_cache[10].set_shader_parameter("keep_stone",true)
	for cell: Vector3i in blocks:
		_refresh_block(cell)
	building_home = false
	terrain_batches.flush(self)
	_build_props()
	_build_player()
	player.position = _respawn_position()
	_build_hud()
	_update_beacon()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_update_hud()

func _build_sky() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	var sky := Sky.new()
	var atmosphere := ShaderMaterial.new()
	atmosphere.shader = preload("res://art/reef/sky.gdshader")
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.sky_material = atmosphere
	environment.sky = sky
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.fog_enabled = true
	environment.fog_light_color = Color("#90c9fa")
	environment.fog_density = DAYLIGHT_FOG
	environment.fog_sky_affect = 0.0
	environment.ambient_light_color = Color("#aac6fa")
	environment.ambient_light_energy = DAYLIGHT_FILL
	var forward := RenderingServer.get_current_rendering_method() == "forward_plus"
	atmosphere.set_shader_parameter("linear_sky", forward)
	# Close grips show a stippled contact pattern in Compatibility.
	# The models and ground shader already carry local contact shading.
	environment.ssao_enabled = forward
	environment.ssao_radius = 1.15
	environment.ssao_intensity = 2.1
	environment.ssao_power = 1.55
	environment.ssao_light_affect = .33
	environment.adjustment_enabled = true
	environment.adjustment_contrast = 1.19 if forward else 1.045
	environment.adjustment_saturation = 1.2 if forward else 1.055
	if forward:
		environment.volumetric_fog_enabled = true
		environment.volumetric_fog_density = .0012
		environment.volumetric_fog_length = 34.
		environment.volumetric_fog_sky_affect = 0.
		environment.volumetric_fog_albedo = Color("#b1d2ff")
		environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		environment.tonemap_exposure = .77
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-37, -46, 0)
	sun.light_color = Color("#fff0c4")
	sun.shadow_enabled = true
	# Leave a narrow guard band against self-shadowing at grazing angles.
	sun.shadow_blur = 1.10
	sun.shadow_normal_bias = 3.0
	sun.shadow_bias = .20
	atmosphere.set_shader_parameter("sun_direction", sun.basis.z)
	# Two cascades cover the playable shoreline without redrawing distant trees four times.
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1 = .31
	sun.directional_shadow_max_distance = 31.0
	sun.light_angular_distance = .48
	sun.light_energy = .93 if forward else .66
	add_child(sun)

func _build_island() -> void:
	var terrain := STARTER.generate()
	for cell: Vector3i in terrain:
		_add_block(cell, terrain[cell])

# Fully enclosed subsoil needs only its saved identity. All six neighbours
# are checked before gameplay and again on every neighbouring edit.
class BuriedCell extends RefCounted:
	func _init(kind: int):
		set_meta("kind",kind)

func _add_block(cell: Vector3i, kind: int) -> void:
	if building_home and cell.x <= 100 and cell.y < 0 and kind in [0,1,2,6,10]:
		blocks[cell] = BuriedCell.new(kind)
		return
	_create_body(cell,kind)

func _create_body(cell: Vector3i, kind: int) -> void:
	var body := StaticBody3D.new()
	body.position = Vector3(cell)
	body.set_meta("cell", cell)
	body.set_meta("kind", kind)
	var visual := MeshInstance3D.new()
	visual.name = "Visual"
	body.add_child(visual)
	var collider := CollisionShape3D.new()
	collider.name = "Bounds"
	collider.shape = block_shape
	body.add_child(collider)
	add_child(body)
	blocks[cell] = body

const GROUND_SIDES=[Vector3i.LEFT,Vector3i.RIGHT,Vector3i.FORWARD,Vector3i.BACK]

func _refresh_block(cell: Vector3i) -> void:
	_refresh_geometry(cell)
	if cell.x > 100: return
	var body := blocks.get(cell) as StaticBody3D
	if body and body.get_meta("kind") in [0,1,2,6,10,11] and not body.has_meta("finish"):
		var visual: MeshInstance3D = body.get_node("Visual")
		if visual.mesh:
			terrain_batches.track(cell,visual)
		else:
			terrain_batches.detach(cell)
	else:
		terrain_batches.detach(cell)
	if not building_home and not terrain_batches.dirty.is_empty() and not terrain_batches.pending:
		terrain_batches.pending = true
		_flush_terrain.call_deferred()

func _flush_terrain() -> void:
	terrain_batches.pending = false
	terrain_batches.flush(self)

func _refresh_geometry(cell: Vector3i) -> void:
	if not blocks.has(cell):
		terrain_shadows.update(self, cell, 0, [])
		return
	var exposed: Array[Vector3i] = []
	var mask := 0
	for index in range(SIDES.size()):
		if not _occludes_face(cell + SIDES[index]):
			exposed.append(SIDES[index])
			mask |= 1 << index
	var saved: Object = blocks[cell]
	if saved is BuriedCell:
		if mask == 0 and not saved.has_meta("placed"): return
		# Promote only once, before the subclasses add props and materials.
		_create_body(cell,saved.get_meta("kind"))
		if saved.has_meta("placed"):
			blocks[cell].set_meta("placed",true)
			if saved.has_meta("finish"):
				blocks[cell].set_meta("finish",saved.get_meta("finish"))
	var body: StaticBody3D = blocks[cell]
	var visual: MeshInstance3D = body.get_node("Visual")
	# Temporary expedition blocks are removed in bulk. Keep their native shadows.
	var use_batch: bool = cell.x <= 100 and body.get_meta("kind") not in [4, 5] and not visual.has_meta("intact")
	terrain_shadows.update(self, cell, mask if use_batch else 0, exposed)
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if use_batch else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if exposed.is_empty():
		visual.mesh = null
		if body.get_meta("kind") in [3,8,9]:_clear_ore(body)
		return
	var kind: int = body.get_meta("kind")
	var ground:=-1
	if kind in [0,1] and absi(cell.x)<35 and absi(cell.z)<30 and Vector3i.UP in exposed:
		ground=0
		var above:=cell+Vector3i.UP
		for index in 4:
			var neighbour:Vector3i=above+GROUND_SIDES[index]
			if blocks.has(neighbour) and blocks[neighbour].get_meta("kind")!=5:
				ground|=1<<index
		if blocks.has(above) and blocks[above].get_meta("kind")==4:
			ground|=16
	var rock_kind:=2 if kind==8 or (kind==3 and _is_iron(body)) else kind
	var key := rock_kind * 64 + mask + (ground+1)*2048
	if not mesh_cache.has(key):
		mesh_cache[key] = VOXEL_MESH.terrain(mask, exposed, material_cache[rock_kind], ground)
	visual.mesh = mesh_cache[key]
	if kind in [3, 8, 9]:
		_refresh_ore(body, exposed, kind)

func _occludes_face(cell: Vector3i) -> bool:
	return blocks.has(cell)

func _ore_tint(kind:int,_body:Node3D) -> Color:
	return Color("#bdcfda") if kind==3 else (Color("#98ff40") if kind==8 else Color("#ffc755"))

func _gem_mesh() -> ArrayMesh:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(5):
		var a:=Vector3(cos(i*TAU/5),0,sin(i*TAU/5))*.5
		var b:=Vector3(cos((i+1)*TAU/5),0,sin((i+1)*TAU/5))*.5
		var left:=a+Vector3.UP*.23
		var right:=b+Vector3.UP*.23
		var bottom:=a*.75-Vector3.UP*.5
		var bottom2:=b*.75-Vector3.UP*.5
		for v in [left,right,Vector3(.04,.58,0),bottom,bottom2,left,left,bottom2,right]:
			surface.add_vertex(v)
	surface.generate_normals()
	return surface.commit()

func _is_iron(body:Node3D) -> bool:
	# Regional metals share the item slot but have their own mineral models.
	return body.get_meta("kind")==3 and _ore_tint(3,body)==Color("#bdcfda")

func _clear_ore(body:Node3D) -> void:
	for path in ["Ore","Visual/Ore"]:
		var old:=body.get_node_or_null(path)
		if old:
			old.get_parent().remove_child(old)
			old.queue_free()

func _refresh_ore(body: Node3D, exposed: Array[Vector3i], kind: int) -> void:
	_clear_ore(body)
	var deposits := Node3D.new()
	deposits.name = "Ore"
	if _is_iron(body):
		body.get_node("Visual").add_child(deposits)
		preload("res://iron.gd").attach(deposits,exposed,Vector3i(body.position))
		return
	if kind==8:
		body.get_node("Visual").add_child(deposits)
		preload("res://veins.gd").attach(deposits,exposed,Vector3i(body.position))
		return
	body.add_child(deposits)
	exposed.shuffle()
	for face in exposed:
		var normal := Vector3(face)
		var along := Vector3.UP if face.y == 0 else Vector3.RIGHT
		var side := normal.cross(along)
		for index in range(4 if kind != 9 else 3):
			var tint:=_ore_tint(kind,body)
			var key := 2048 + tint.to_rgba32()*2 + index%2
			if not mesh_cache.has(key):
				var primitive := _gem_mesh()
				var material := StandardMaterial3D.new()
				material.albedo_color = tint
				material.albedo_color = material.albedo_color.darkened(.16) if index%2 else material.albedo_color
				material.roughness = .35
				material.metallic=.24
				material.emission_enabled = kind==8
				if kind==8:
					material.emission = Color("#57e4a6")
					material.emission_energy_multiplier = .39
				primitive.surface_set_material(0,material)
				mesh_cache[key] = primitive
			var facet := MeshInstance3D.new()
			facet.mesh=mesh_cache[key]
			facet.scale=Vector3(.257,.57 if kind==8 else .385,.232)*(.76 + (index%3)*.16)
			facet.position=normal*(.493 + .019*(index%2)) + along*sin(index*2.4 + 1.4)*.25 + side*cos(index*2.4 + 1.4)*.27
			facet.quaternion=Quaternion(Vector3.UP,normal)*Quaternion(Vector3.FORWARD,(index-1.5)*.32)
			deposits.add_child(facet)

func _build_props() -> void:
	chest = PROPS.chest()
	chest.position = CHEST_POS
	add_child(chest)
	_update_chest()
	if not twin_layout:_add_sign(Vector3(7.2, 0.5, -1.3), "Kalkgrotten")
	for cell in [Vector3i(-6, 0, 6), Vector3i(-3, 0, 7), Vector3i(6, 0, 6)]:
		var bird := PROPS.chicken()
		bird.position = Vector3(cell) + Vector3.UP * 0.5
		add_child(bird)
		chickens.append({"bird": bird, "cell": cell, "destination": cell, "time": 0.0, "turn": chickens.size()})
	for cell in [Vector3i(-12, 0, 5), Vector3i(15, 0, 7), Vector3i(9, 0, 13)]:
		var animal := PROPS.hare()
		animal.position = Vector3(cell) + Vector3.UP * 0.5
		add_child(animal)
		chickens.append({"bird": animal, "cell": cell, "destination": cell, "time": 0.0, "turn": chickens.size(), "hare": true})
	for cell in [Vector3i(3,0,8),Vector3i(-6,0,9),Vector3i(7,0,10)]:
		var animal := WOOLLY.instantiate() as Node3D
		animal.position=Vector3(cell)+Vector3.UP*.5
		add_child(animal)
		chickens.append({"bird":animal,"cell":cell,"destination":cell,"time":0.0,"turn":chickens.size(),"sheep":true})
	if twin_layout:return
	for position in [Vector3(11, -0.1, -3.9), Vector3(15, -2.9, -3.9), Vector3(18, -3.2, -3), Vector3(19, -3.2, -4)]:
		var glow := OmniLight3D.new()
		glow.position = position
		glow.light_color = Color("#ffc982")
		glow.light_energy = 1.3
		glow.omni_range = 5.0
		add_child(glow)
		PROPS.box(self, Vector3.ONE * 0.18, position, Color("#efab54"))

func _add_sign(at: Vector3, caption: String) -> void:
	PROPS.box(self, Vector3(0.13, 0.94, 0.13), at + Vector3.UP * 0.42, Color("#754b32"))
	PROPS.box(self, Vector3(1.28, 0.30, 0.10), at + Vector3.UP * 0.91, Color("#76503a"))
	var label := Label3D.new()
	label.text = caption
	label.font_size = 32
	label.pixel_size = 0.006
	label.outline_size = 4
	label.position = at + Vector3(0, 0.91, 0.056)
	add_child(label)

func _update_chest() -> void:
	var lid: MeshInstance3D = chest.get_node("Lid")
	lid.rotation.x = -0.82 if chest_open else 0.0
	lid.position.z = -0.17 if chest_open else 0.0
	lid.position.y = 0.57 if chest_open else 0.48

func _move_chickens(delta: float) -> void:
	for index in range(chickens.size()):
		if _bird_defeated(index):
			continue
		var state := chickens[index]
		var bird: Node3D = state.bird
		var cell: Vector3i = state.cell
		var destination: Vector3i = state.destination
		state.time += delta
		if state.time >= 1.6:
			state.time = 0.0
			if _bird_can_walk(destination):
				cell = destination
			state.cell = cell
			state.turn += 1
			var side: Vector3i = [Vector3i.RIGHT, Vector3i.FORWARD, Vector3i.LEFT, Vector3i.BACK, Vector3i(1, 0, 1), Vector3i(-1, 0, -1), Vector3i(-1, 0, 1), Vector3i(1, 0, -1)][posmod(state.turn * 3 + cell.x * 3 + cell.z, 8)]
			var next := cell + side
			var corner_open := side.x == 0 or side.z == 0 or (_bird_can_walk(cell + Vector3i(side.x, 0, 0)) and _bird_can_walk(cell + Vector3i(0, 0, side.z)))
			destination = next if corner_open and _bird_can_walk(next) else cell
			state.destination = destination
			if destination != cell:
				bird.rotation.y = atan2(-side.x, -side.z)
		var blend := clampf((state.time - 0.5) / 0.9, 0.0, 1.0)
		if not blocks.has(cell):
			bird.hide()
			continue
		bird.show()
		if not _bird_can_walk(destination):
			destination = cell
		var sheep: bool = state.get("sheep",false)
		var bounce := .073 if sheep else (.29 if state.get("hare",false) else .10)
		var hop := absf(sin(blend * TAU * 2.0)) * bounce if destination != cell else 0.0
		bird.position = Vector3(cell).lerp(Vector3(destination), blend) + Vector3.UP * (0.5 + hop)
		for index_leg in range(4 if sheep else 2):
			var limb := bird.get_node_or_null("Leg%d" % index_leg) as Node3D
			if limb == null:
				continue
			var step := sin(blend*TAU*2.0+float(index_leg%2)*PI+float(index_leg/2)*PI)
			limb.rotation.x=step*(.37 if sheep else .55) if destination!=cell else 0.0
		if sheep:
			bird.rotation.z=sin(blend*TAU*2.0)*.041 if destination!=cell else 0.0

func _bird_can_walk(cell: Vector3i) -> bool:
	return blocks.has(cell) and not blocks.has(cell + Vector3i.UP) and not blocks.has(cell + Vector3i.UP * 2) and Vector3(cell).distance_to(CHEST_POS) > 0.95

func _bird_defeated(_index: int) -> bool:
	return false

func _interact() -> void:
	var target := chest.global_position + Vector3.UP * 0.35
	if _can_reach_prop(target):
		if chest_open:
			_announce("Die Truhe ist leer.")
			return
		chest_open = true
		inventory[7] += 1
		stones += 2
		inventory[6] += 4
		_update_chest()
		_announce("Truhe: 1 Brett, 2 Kiesel, 4 Mauersteine")
		_commit_inventory()
		return
	for index in pickups:
		var pebble: Node3D = pickups[index]
		if _can_reach_prop(pebble.global_position):
			picked.append(index)
			pickups.erase(index)
			pebble.queue_free()
			stones += 1
			_announce("+1 Kiesel")
			_commit_inventory()
			return
	_announce("Schau auf einen Kiesel oder auf die Truhe.")

func _can_reach_prop(target: Vector3) -> bool:
	var offset := target - camera.global_position
	if offset.length() > 3.0 or offset.normalized().dot(-camera.global_basis.z) < 0.89:
		return false
	var query := PhysicsRayQueryParameters3D.create(camera.global_position, target)
	query.exclude = [player.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()

func _craft_axe() -> void:
	if has_axe:
		_announce("Deine Steinaxt ist bereits ausgerüstet.")
	elif inventory[7] < 1 or stones < 1:
		_announce("Für die Steinaxt brauchst du 1 Brett und 1 Stein.")
	else:
		inventory[7] -= 1
		stones -= 1
		has_axe = true
		_announce("Steinaxt ausgerüstet. Holz lässt sich schneller abbauen.")
		_commit_inventory()

func _announce(message: String) -> void:
	notice.text = message
	notice_time = 4.0

func _commit_inventory() -> void:
	_save_island()
	_update_hud()

func _mine(delta: float, hit: Dictionary, held: bool) -> void:
	if not held or hit.is_empty():
		mining_time = 0.0
		mine_bar.hide()
		return
	var body: StaticBody3D = hit.collider
	var cell: Vector3i = body.get_meta("cell")
	if cell != mining_cell:
		mining_time = 0.0
		mining_cell = cell
	var kind: int = body.get_meta("kind")
	var duration: float = [0.48, 0.48, 1.05, 1.35, 0.43 if has_axe else 1.65, 0.38, 1.1][kind]
	mining_time += delta
	mine_bar.value = minf(1.0, mining_time / duration)
	mine_bar.show()
	if mining_time >= duration:
		mining_time = 0.0
		_edit_block(MOUSE_BUTTON_LEFT)

func _update_beacon() -> void:
	pass

func _save_island() -> void:
	if load_failed:
		save_failed = true
		return
	var data := ConfigFile.new()
	var records: Array[Vector4i] = []
	var finishes:Dictionary={}
	var placed: Array[Vector3i] = []
	for cell: Vector3i in blocks:
		if live_window!=null and cell.x>100:continue
		records.append(Vector4i(cell.x, cell.y, cell.z, blocks[cell].get_meta("kind")))
		if blocks[cell].get_meta("placed", false):
			placed.append(cell)
			if blocks[cell].has_meta("finish"): finishes[cell]=blocks[cell].get_meta("finish")
	data.set_value("island","finishes",finishes)
	data.set_value("island", "placed", placed)
	data.set_value("island", "blocks", records)
	data.set_value("island", "inventory", inventory)
	data.set_value("items", "sticks", sticks)
	data.set_value("items", "stones", stones)
	data.set_value("items", "axe", has_axe)
	data.set_value("items", "chest_open", chest_open)
	data.set_value("items", "picked", picked)
	data.set_value("island", "updated", Time.get_date_string_from_system())
	_store_extra(data)
	var temporary := _path() + ".tmp"
	var error := data.save(temporary)
	if error == OK:
		error = DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(_path()))
	save_failed = error != OK

static func validated_blocks(data: ConfigFile) -> Dictionary:
	var records: Variant = data.get_value("island", "blocks", null)
	var counts: Variant = data.get_value("island", "inventory", null)
	if not records is Array or records.is_empty() or not counts is Array or counts.size() != NAMES.size():
		return {}
	for count in counts:
		if not count is int or count < 0:
			return {}
	var loaded := {}
	for record in records:
		if not record is Vector4i or record.w < 0 or record.w >= NAMES.size():
			return {}
		var cell := Vector3i(record.x, record.y, record.z)
		if loaded.has(cell):
			return {}
		loaded[cell] = record.w
	return loaded

func _load_island() -> bool:
	var data := ConfigFile.new()
	if data.load(_path()) != OK:
		return false
	var loaded := validated_blocks(data)
	if loaded.is_empty():
		return false
	var counts: Array = data.get_value("island", "inventory")
	for cell: Vector3i in loaded:
		_add_block(cell, 2 if loaded[cell]==9 else loaded[cell])
	var finishes:Dictionary=data.get_value("island","finishes",{})
	var placed: Variant = data.get_value("island", "placed", [])
	if placed is Array:
		for cell in placed:
			if blocks.has(cell):
				blocks[cell].set_meta("placed", true)
				if finishes.has(cell): blocks[cell].set_meta("finish",finishes[cell])
	inventory = counts
	sticks = maxi(0, int(data.get_value("items", "sticks", 0)))
	stones = maxi(0, int(data.get_value("items", "stones", 0)))
	has_axe = data.get_value("items", "axe", false) == true
	chest_open = data.get_value("items", "chest_open", false) == true
	var saved_pickups: Variant = data.get_value("items", "picked", [])
	if saved_pickups is Array:
		picked = saved_pickups
	_read_extra(data)
	return true

func _path() -> String:
	return SAVE_PATH

func _store_extra(_data: ConfigFile) -> void:
	pass

func _read_extra(_data: ConfigFile) -> void:
	pass

func _build_player() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.7
	collider.shape = capsule
	player.add_child(collider)
	camera.position.y = 0.62
	camera.rotation.x = -0.15
	camera.fov = 78
	camera.current = true
	player.add_child(camera)
	player.position = SPAWN
	add_child(player)

	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("#fff0bb")
	var lines := ImmediateMesh.new()
	lines.surface_begin(Mesh.PRIMITIVE_LINES, material)
	for side in VOXEL_MESH.SIDES:
		var normal := Vector3(side)
		var tangent := Vector3.UP if side.y == 0 else Vector3.RIGHT
		var bitangent := normal.cross(tangent)
		var loop: Array[Vector3] = []
		for corner in range(4):
			var angle := corner * PI / 2.0
			var center := Vector2(cos(angle + PI / 4.0), sin(angle + PI / 4.0)) * .52
			for segment in range(5):
				var sample := angle + segment * PI / 8.0
				var point := center + Vector2(cos(sample), sin(sample)) * .067
				loop.append(normal * .504 + tangent * point.x + bitangent * point.y)
		for index in range(loop.size()):
			lines.surface_add_vertex(loop[index])
			lines.surface_add_vertex(loop[(index + 1) % loop.size()])
	lines.surface_end()
	outline.mesh = lines
	outline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	outline.hide()
	add_child(outline)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var hud := Control.new()
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var title := Label.new()
	title.name = "WorldTitle"
	title.text = "SKY ADVENTURE"
	title.position = Vector2(28, 20)
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_shadow_color", Color("#35445d"))
	title.add_theme_constant_override("shadow_offset_y", 2)
	hud.add_child(title)
	objective.position = Vector2(28, 61)
	objective.add_theme_font_size_override("font_size", 17)
	objective.add_theme_color_override("font_outline_color", Color("#26384d"))
	objective.add_theme_constant_override("outline_size", 6)
	hud.add_child(objective)

	var crosshair := Label.new()
	crosshair.text = "+"
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	crosshair.add_theme_font_size_override("font_size", 24)
	hud.add_child(crosshair)
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	crosshair.add_theme_color_override("font_outline_color", Color("#27384c"))
	crosshair.add_theme_constant_override("outline_size", 4)

	hud.add_child(hotbar)
	hotbar.alignment = BoxContainer.ALIGNMENT_CENTER
	hotbar.add_theme_constant_override("separation", 8)
	hotbar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	hotbar.offset_left = -410
	hotbar.offset_right = 410
	hotbar.offset_top = -104
	hotbar.offset_bottom = -48
	for kind in range(_hotbar_count()):
		var slot := Label.new()
		slot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		slot.custom_minimum_size = Vector2(102, 54)
		hotbar.add_child(slot)
		slots.append(slot)

	hud.add_child(hint)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_outline_color", Color("#27384c"))
	hint.add_theme_constant_override("outline_size", 5)
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -37
	hint.offset_bottom = -10
	for label in [items_label, notice]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_outline_color", Color("#26384d"))
		label.add_theme_constant_override("outline_size", 5)
	_center_hud(items_label, hud, -145, 680, 25)
	_center_hud(notice, hud, -174, 680, 25)
	hud.add_child(mine_bar)
	mine_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mine_bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	mine_bar.offset_left = -53
	mine_bar.offset_right = 53
	mine_bar.offset_top = 24
	mine_bar.offset_bottom = 33
	mine_bar.show_percentage = false
	mine_bar.max_value = 1.0
	mine_bar.hide()

func _hotbar_count() -> int:
	return NAMES.size()

func _center_hud(control: Control, host: Control, y: int, width: int, height: int) -> void:
	host.add_child(control)
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	control.offset_left = -width * 0.5
	control.offset_right = width * 0.5
	control.offset_top = y
	control.offset_bottom = y + height

func _update_hud() -> void:
	for kind in range(slots.size()):
		var slot := slots[kind]
		slot.text = "%d  %s\n%d" % [kind + 1, NAMES[kind], inventory[kind]]
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#26364c")
		style.border_color = COLORS[kind].lightened(0.4) if kind == selected else Color("#50627b")
		style.set_border_width_all(3 if kind == selected else 1)
		style.set_corner_radius_all(8)
		slot.add_theme_stylebox_override("normal", style)
	items_label.text = "Bretter %d   ·   Kiesel %d   ·   %s" % [inventory[7], stones, "Steinaxt ausgerüstet" if has_axe else "C  Steinaxt herstellen"]
	hint.text = "WASD  Laufen  ·  Leertaste  Springen  ·  Links halten  Abbauen  ·  E / Rechts  Bauen  ·  F  Aufheben / Öffnen  ·  Esc"
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		hint.text = "Ins Spiel klicken, um weiterzuspielen"
	if save_failed:
		hint.text = "Der Spielstand konnte nicht gespeichert werden."

func _physics_process(delta: float) -> void:
	var direction := Vector2.ZERO
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		direction = Vector2(
			float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
			float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
		).normalized()
		if player.is_on_floor() and Input.is_physical_key_pressed(KEY_SPACE):
			player.velocity.y = 6.5
	player.velocity.y -= 16.0 * delta
	var movement := player.basis * Vector3(direction.x, 0, direction.y)
	var speed := _move_speed(delta, not direction.is_zero_approx())
	player.velocity.x = movement.x * speed
	player.velocity.z = movement.z * speed
	if live_window!=null:
		var next=player.position+movement.normalized()*.8
		if not live_window.available(next):
			player.velocity.x=0
			player.velocity.z=0
	player.move_and_slide()
	if player.position.y < -20:
		player.position = _respawn_position()
		player.velocity = Vector3.ZERO
	var hit := _target() if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else {}
	outline.visible = not hit.is_empty()
	if outline.visible:
		outline.position = hit.collider.position
		outline.scale = Vector3.ONE
		if hit.collider.has_meta("salvage"):
			outline.position.y-=.18
			outline.scale=Vector3(.96,.64,.76)
		if hit.collider.has_meta("leaf_cluster"):
			var leaf_bounds:CollisionShape3D=hit.collider.get_node("Bounds")
			outline.position+=leaf_bounds.position
			outline.scale=leaf_bounds.scale
		if hit.collider.has_meta("timber"):
			var bounds:CollisionShape3D=hit.collider.get_node("Bounds")
			outline.position+=bounds.position
			if hit.collider.get_meta("timber")=="Root":
				outline.position+=bounds.basis*Vector3(-.1275,0,0)
			outline.scale=(bounds.basis*Vector3(hit.collider.get_meta("tree_bounds"))).abs()
	_mine(delta, hit, Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
	_move_chickens(delta)
	notice_time = maxf(0.0, notice_time - delta)
	notice.visible = notice_time > 0.0

func _move_speed(_delta: float, _moving: bool) -> float:
	return 4.8

func _respawn_position() -> Vector3:
	var best_cell := Vector3i.ZERO
	var best_distance := INF
	for cell: Vector3i in blocks:
		if blocks.has(cell + Vector3i.UP) or blocks.has(cell + Vector3i.UP * 2):
			continue
		var distance := Vector3(cell).distance_squared_to(SPAWN)
		if distance < best_distance:
			best_distance = distance
			best_cell = cell
	if best_distance == INF:
		if blocks.has(Vector3i.ZERO):
			return SPAWN
		_add_block(Vector3i.ZERO, 1)
		_refresh_block(Vector3i.ZERO)
	return Vector3(best_cell) + Vector3.UP * 2.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			_edit_block(MOUSE_BUTTON_RIGHT)
		elif event.keycode == KEY_F and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			_interact()
		elif event.keycode == KEY_C and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			_craft_axe()
		elif event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			_update_hud()
		elif event.keycode >= KEY_1 and event.keycode <= KEY_7:
			selected = event.keycode - KEY_1
			_update_hud()
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		player.rotate_y(-event.relative.x * 0.0025)
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * 0.0025, -1.5, 1.5)
	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			_update_hud()
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			var step := -1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1
			selected = posmod(selected + step, inventory.size())
			_update_hud()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_edit_block(event.button_index)

func _target() -> Dictionary:
	var origin := camera.global_position
	var query := PhysicsRayQueryParameters3D.create(origin, origin - camera.global_basis.z * REACH)
	query.exclude = [player.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)

func _edit_block(button: int) -> void:
	var hit := _target()
	if hit.is_empty():
		return
	var body: StaticBody3D = hit.collider
	var cell: Vector3i = body.get_meta("cell")
	if button == MOUSE_BUTTON_LEFT:
		var kind: int = body.get_meta("kind")
		inventory[7 if kind==4 else kind] += 1
		if kind==4:
			_announce("+1 Brett")
		elif kind == 2 and not body.get_meta("placed", false):
			stones += 1
			_announce("+1 Kiesel")
		blocks.erase(cell)
		remove_child(body)
		body.queue_free()
	else:
		var destination := cell + Vector3i(hit.normal.round())
		var voxel := AABB(Vector3(destination) - Vector3.ONE * 0.5, Vector3.ONE)
		var character := AABB(player.position - Vector3(0.3, 0.85, 0.3), Vector3(0.6, 1.7, 0.6))
		if inventory[selected] == 0 or blocks.has(destination) or voxel.intersects(character):
			return
		_add_block(destination, selected)
		blocks[destination].set_meta("placed", true)
		inventory[selected] -= 1
		cell = destination
	_refresh_block(cell)
	for side in SIDES:
		_refresh_block(cell + side)
	_update_beacon()
	_save_island()
	_update_hud()
