extends "res://main.gd"

signal menu_requested
const UI := preload("res://interface.gd")
const CRAFT := preload("res://crafting.gd")
const FIELD := preload("res://field_skin.gd")
const PACK_SLOT := preload("res://pack_slot.gd")
const FOREST := preload("res://forest.gd")
const FRACTURE := preload("res://art/fracture.gdshader")
const DROP := preload("res://salvage_drop.gd")
const PREVIEW := preload("res://adventurer_preview.gd")
const TOOLS := CRAFT.MODELS
const SHARP_STONES := [
	Vector3i(0, 0, 8), Vector3i(2, 0, 7), Vector3i(-2, 0, 8), Vector3i(1, 0, 5),
	Vector3i(4, 0, 5), Vector3i(-6, 0, 7), Vector3i(-9, 0, 9), Vector3i(-2, 0, -3),
	Vector3i(0, 0, -6), Vector3i(9, 0, 8), Vector3i(12, 0, 10), Vector3i(45, -1, -7), STARTER.SHORE_STONE
]
const STAMINA_MAX := 100.0
const SWORD_COST := 17.0
const TERRACES := preload("res://terraces.gd")
const REEF := preload("res://reef_art.gd")
const WORKBENCH := preload("res://art/soft/Windwerft_03.glb")
const MAX_HEALTH := 8
const HOTBAR_SIZE := 10

var reef: Node3D
class Hand:
	var model := Node3D.new()
	# Preview hands live at camera scale. Only the world-sized hands in
	# chase view should cast shadows. Preserve exceptions such as the trail.
	var shadow_modes := {}

	var shown := "?"
	var progress := 1.0
	var windup := -1.0
	var target: Object
	var repeating := false
	var use_time := 0.0
	var eating := false
	var cut:=0
	var chain:=0.0
	var duration:=.38

	func collect_shadows() -> void:
		shadow_modes.clear()
		for part: GeometryInstance3D in model.find_children("*", "GeometryInstance3D", true, false):
			if part.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				shadow_modes[part] = part.cast_shadow

	func set_world_shadows(in_world: bool) -> void:
		for part: GeometryInstance3D in shadow_modes:
			part.cast_shadow = shadow_modes[part] if in_world else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	func cancel() -> void:
		progress = 1.0
		chain=0
		windup = -1.0
		target = null
		use_time = 0.0
		repeating = false

const LEFT := 0
const RIGHT := 1
var hands: Array[Hand] = [Hand.new(), Hand.new()]
var focus_hand := RIGHT
var other_index := 0
var tree_shapes := {}
var tree_supports := {}
var shore_start:=false
var beach_layout:=false
var sharp_picked := []
var sharp_nodes := {}
var staged := {}
var block_hits := {}
const HAIN=preload("res://hain.gd")
var cut_wood:Dictionary={}
var energy := STAMINA_MAX
var energy_lock := 0.0
var sprinting := false
var goal_card: PanelContainer
var belt := preload("res://voyage_belt.gd").new()
var impact_sound := AudioStreamPlayer3D.new()
var recipe_choice := ""

var expanded_home := true
var profile := {}
var island_name := "Insel"
var save_path := "user://voyage-slot-1.cfg"
var supplies := {}
var worn := []
var archery := preload("res://archery.gd").new()
var sight := preload("res://sight.gd").new()
var guard_time := 0.0
var guard_side := -1
var equipped := ["","dirt","","","","","","","",""]
var hand_index := 1
var health := MAX_HEALTH
var dead := false
var fall_start := 2.0
var panel: CenterContainer
var active_station := "hand"
var stations := {}
var station_nodes := {}
var bags := []
var bag_nodes: Array[Node3D] = []
var defeated := []
var loot := []
var loot_nodes: Array[Node3D] = []
var blades := {}
var plants := {}
var cleared_plants := []

var ember_mesh: MultiMesh
var flame_glow: QuadMesh
var fire_lights: Array[OmniLight3D] = []
var time := 0.0

func _ready() -> void:
	super._ready()
	if load_failed:
		for unused in [sight, belt, impact_sound, hands[LEFT].model, hands[RIGHT].model, active_name]:
			unused.free()
		return
	archery.audio(self)
	camera.fov = 73
	chase=preload("res://chase_view.gd").new()
	player.add_child(chase)
	for side in [LEFT, RIGHT]:
		camera.add_child(hands[side].model)
		_pose(side, 0.0)
	impact_sound.stream = preload("res://art/chop.wav")
	impact_sound.unit_size = 2.0
	impact_sound.max_distance = 10.0
	add_child(impact_sound)
	_build_decor()
	_build_shards()
	_restore_entities()
	reef = REEF.new()
	add_child(reef)
	reef.build(twin_layout)
	reef.update_shore(blocks)
	_update_beacon()
	_update_hud()
	fall_start = player.position.y
	if dead:
		_death_panel()

func _build_island() -> void:
	var terrain := TWIN.generate(tree_shapes,tree_supports) if twin_layout else STARTER.generate(tree_shapes,expanded_home,tree_supports,beach_layout)
	for cell: Vector3i in terrain:
		_add_block(cell, terrain[cell])

func _refresh_block(cell: Vector3i) -> void:
	super._refresh_block(cell)
	if not blocks.get(cell) is StaticBody3D:
		return
	var body: StaticBody3D = blocks[cell]
	var visual: MeshInstance3D = body.get_node("Visual")
	if cell.x >= -15 and cell.x <= -2 and cell.z >= -8 and cell.z <= 6:
		TERRACES.dress(body, cell, blocks)
	if visual.mesh == null:
		return
	var kind: int = body.get_meta("kind")
	if visual.has_meta("intact"):
		visual.set_meta("intact",visual.mesh)
		visual.mesh=_broken_mesh(2 if kind==8 or _is_iron(body) else kind,visual.mesh,visual.get_meta("stage"),visual.get_meta("impact"))
	if expanded_home and abs(cell.x)<32 and kind in [4,5] and tree_shapes.has(cell) and not body.get_meta("placed",false):
		HAIN.dress(visual,cell,tree_shapes)
		if kind==4 and cut_wood.has(cell):
			HAIN.cut(body,cut_wood[cell])
		return
	if kind == 5:
		var style: Variant = tree_shapes.get(cell)
		if style is String and not body.get_meta("placed",false):
			FOREST.crown(visual,cell,style,tree_shapes)
		else:
			visual.mesh = FOREST.model("foliage")
			visual.rotation.y = float(posmod(cell.x * 13 + cell.z * 11 + cell.y * 3, 20)) * 0.314
	elif kind == 4 and tree_shapes.get(cell) is int and not body.get_meta("placed", false):
		var shape: int = tree_shapes[cell]
		visual.mesh = ATELIER.trunk() if shape==0 else FOREST.model("root" if shape>=5 else "branch")
		visual.rotation.y = 0.0 if shape == 0 else -float(posmod(shape - 1, 4)) * PI * 0.5

func _update_beacon() -> void:
	pass

func _path() -> String:
	return save_path

func _store_extra(data: ConfigFile) -> void:
	data.set_value("survival","twin_layout",twin_layout)
	data.set_value("survival","beach_layout",beach_layout)
	data.set_value("survival","expanded_home",expanded_home)
	data.set_value("survival","cut_wood",cut_wood)
	data.set_value("survival","profile",profile)
	data.set_value("survival", "supplies", supplies)
	data.set_value("survival", "worn", worn)
	data.set_value("survival","ammo",archery.ammo)
	data.set_value("survival", "sharp_picked", sharp_picked)
	data.set_value("survival", "energy", energy)
	data.set_value("survival", "equipped", equipped)
	data.set_value("survival", "hands", Vector3i(hand_index, other_index, focus_hand))
	data.set_value("survival", "health", health)
	data.set_value("survival", "stations", stations)
	data.set_value("survival", "bags", bags)
	data.set_value("survival", "defeated", defeated)
	data.set_value("survival", "loot", loot)
	data.set_value("survival", "animal_health", blades)
	data.set_value("survival", "cleared_plants", cleared_plants)
	data.set_value("survival", "position", player.position)

var loaded_position: Variant

func _clear_old_roots(layout:Dictionary) -> void:
	# Legacy saves stored one additional wood cell per root. Only remove
	# unplaced timber next to natural feet, before rebuilding terrain faces.
	for foot:Vector3i in tree_supports:
		if not is_same(tree_shapes.get(foot),0) or is_same(tree_shapes.get(foot-Vector3i.UP),0):continue
		for direction:Vector3i in HAIN.DIR:
			var cell:=foot+direction
			if layout.has(cell) or layout.get(cell-Vector3i.UP)!=1:continue
			var old:=blocks.get(cell) as StaticBody3D
			if old and not tree_shapes.has(cell) and old.get_meta("kind")==4 and not old.get_meta("placed",false):
				blocks.erase(cell)
				old.free()

func _read_extra(data: ConfigFile) -> void:
	twin_layout=data.get_value("survival","twin_layout",false)
	beach_layout=data.get_value("survival","beach_layout",false)
	expanded_home=data.get_value("survival","expanded_home",false)
	profile = data.get_value("survival","profile",{})
	supplies = data.get_value("survival", "supplies", {})
	# Only legacy saves granted armour protection automatically.
	var saved_ammo: Variant = data.get_value("survival","ammo","arrow")
	archery.ammo = saved_ammo if saved_ammo in CRAFT.AMMO else "arrow"
	worn.clear()
	var saved: Variant = data.get_value("survival", "worn", ["armor"])
	if saved is Array:
		for key in CRAFT.WEAR+CRAFT.CHEST.slice(1):
			if key in saved and _count(key)>0:
				worn.append(key)
	sharp_picked = data.get_value("survival", "sharp_picked", [])
	energy = clampf(data.get_value("survival", "energy", STAMINA_MAX), 0.0, STAMINA_MAX)
	if tree_shapes.is_empty():
		var layout := TWIN.generate(tree_shapes,tree_supports) if twin_layout else STARTER.generate(tree_shapes,expanded_home,tree_supports,beach_layout)
		if expanded_home:_clear_old_roots(layout)
	var cuts:Variant=data.get_value("survival","cut_wood",{})
	if cuts is Dictionary:
		for c in cuts:
			if blocks.has(c) and tree_shapes.get(c) is int and blocks[c].get_meta("kind")==4 and not blocks[c].get_meta("placed",false) and cuts[c] is int and cuts[c] in range(1,12):
				cut_wood[c]=cuts[c]
	var stored: Array = data.get_value("survival","equipped",equipped)
	var pair: Variant = data.get_value("survival","hands",Vector3i(0,5,RIGHT))
	if stored.size()==9:
		# Preserve both active hands and every other legacy binding.
		var primary := 0
		var spare := 5
		if pair is Vector3i and pair.x in range(9) and pair.y in range(9) and pair.x!=pair.y:
			primary=pair.x
			spare=pair.y
			focus_hand=clampi(pair.z,LEFT,RIGHT)
		equipped[focus_hand]=stored[primary]
		equipped[1-focus_hand]=stored[spare]
		var next := 2
		for idx in 9:
			if idx not in [primary,spare]:
				equipped[next]=stored[idx]
				next+=1
		_select_index(focus_hand)
	elif stored.size()==HOTBAR_SIZE:
		equipped=stored
		_select_index(pair.x if pair is Vector3i and pair.x in range(HOTBAR_SIZE) else 1)
	for i in equipped.size():
		if equipped[i] in ["wood","stick"]:
			equipped[i]="plank"
		if equipped[i]=="pebble":
			equipped[i]="sharp"
	# Old saves contained four planks per wood and four sticks per plank.
	inventory[7]+=_legacy_planks(inventory[4],sticks)
	inventory[4]=0
	sticks=0
	if stones>0:
		supplies.sharp=_count("sharp")+stones
		stones=0
	health = clampi(data.get_value("survival", "health", MAX_HEALTH), 0, MAX_HEALTH)
	stations = data.get_value("survival", "stations", {})
	bags = data.get_value("survival", "bags", [])
	defeated = data.get_value("survival", "defeated", [])
	loot = data.get_value("survival", "loot", [])
	for drop in loot+bags:
		_migrate_materials(drop.items)
	blades = data.get_value("survival", "animal_health", {})
	cleared_plants = data.get_value("survival", "cleared_plants", [])
	loaded_position = data.get_value("survival", "position", null)
	dead = health == 0

func _restore_entities() -> void:
	if loaded_position is Vector3 and loaded_position.y > -20:
		player.position = loaded_position
	for cell: Vector3i in stations:
		_add_station_visual(cell, stations[cell])
	for bag in bags:
		_make_bag(bag.position)
	for drop in loot:
		_make_loot(drop.position, drop.items)
	for bird in chickens:
		if chickens.find(bird) in defeated:
			bird.bird.hide()

func _slot(side: int) -> int:
	return hand_index if side == focus_hand else other_index

func _legacy_planks(wood:int,old_sticks:int) -> int:
	return wood*4+ceili(old_sticks/4.0)

func _migrate_materials(stack:Dictionary) -> void:
	if stack.has("stick") or stack.has("wood"):
		stack.plank=int(stack.get("plank",0))+_legacy_planks(stack.get("wood",0),stack.get("stick",0))
		stack.erase("stick")
		stack.erase("wood")
	if stack.has("pebble"):
		stack.sharp=int(stack.get("sharp",0))+int(stack.pebble)
		stack.erase("pebble")

func _paired() -> bool:
	return equipped[hand_index] in CRAFT.TWO_HANDED and _count(equipped[hand_index]) > 0

func _display_item(index: int) -> String:
	for i in [index,index^1]:
		if equipped[i] in CRAFT.TWO_HANDED and _count(equipped[i])>0:
			return equipped[i]
	return equipped[index]

func _in_hand(side: int) -> String:
	if _paired():
		return equipped[hand_index]
	var item: String = equipped[_slot(side)]
	var amount := _count(item)
	if amount <= 0:
		return ""
	# A single item cannot be wielded twice, even with duplicate legacy shortcuts.
	if side == LEFT and amount == 1 and item == equipped[_slot(RIGHT)]:
		return ""
	return item

func _select_index(index: int) -> void:
	hand_index=index
	other_index=index^1
	if equipped[other_index] in CRAFT.TWO_HANDED and _count(equipped[other_index])>0:
		hand_index=other_index
		other_index=index
	focus_hand=hand_index%2

func _focus(side: int) -> void:
	if focus_hand != side:
		focus_hand = side
		var old := hand_index
		hand_index = other_index
		other_index = old

func _change_hands(swap: bool) -> void:
	if _paired():
		_announce("Beide Hände belegt · anderen Platz wählen oder mit 0 lösen")
		return
	if swap:
		var previous = equipped[other_index]
		equipped[other_index]=equipped[hand_index]
		equipped[hand_index]=previous
	else:
		_focus(1 - focus_hand)
	_update_hud()
	if is_instance_valid(panel):
		_inventory_panel(active_station)

func _count(item: String) -> int:
	var kind := CRAFT.BLOCKS.find(item)
	if kind >= 0:
		return inventory[kind]
	if item == "pebble":
		return 0
	return supplies.get(item, 0)

func _gain(item: String, amount: int) -> void:
	var kind := CRAFT.BLOCKS.find(item)
	if kind >= 0:
		inventory[kind] += amount
	elif item == "pebble":
		_gain("sharp",amount)
	else:
		supplies[item] = _count(item) + amount
	if item in CRAFT.AMMO:
		if amount>0 and _count(archery.ammo)==0:
			archery.ammo=item
		return
	if item in CRAFT.WEAR or item in CRAFT.CHEST:
		if _count(item) <= 0:
			worn.erase(item)
		return
	if item.ends_with("_bar") or item.ends_with("_ore") or item.ends_with("_key") or item=="keystone":
		return
	if item in CRAFT.TWO_HANDED and _count(item)<=0:
		for i in equipped.size():
			if equipped[i]==item:
				equipped[i]=""
	if item in CRAFT.TWO_HANDED:
		return
	if amount > 0 and item not in equipped:
		# A pickup must not silently change either hand during an action.
		for slot in HOTBAR_SIZE:
			if equipped[slot] == "" and slot != hand_index and slot != other_index:
				equipped[slot] = item
				break

func _craftable_at(item:String, station:String) -> bool:
	return CRAFT.RECIPES[item][0]==station or (item=="grove_blade" and station=="keystone_forge")

func _craft(item: String, station: String) -> void:
	var recipe: Array = CRAFT.RECIPES[item]
	if not _craftable_at(item,station):
		return
	for ingredient in recipe[2]:
		if _count(ingredient) < recipe[2][ingredient]:
			return
	for ingredient in recipe[2]:
		_gain(ingredient, -recipe[2][ingredient])
	# Keep the consumed tool's shortcut when its last copy is upgraded.
	var previous: String = "sharp" if item=="stone_axe" else CRAFT.UPGRADES.get(item,"")
	if previous!="" and _count(previous)==0:
		for slot in equipped.size():
			if equipped[slot]==previous:
				equipped[slot]=item
	_gain(item, recipe[1])
	_play_confirmation()
	_update_beacon()
	_commit_inventory()
	_inventory_panel(station)

func _close_panel(keep_tray := false) -> void:
	if is_instance_valid(panel):
		var layer := panel.get_parent().get_parent() as CanvasLayer
		layer.hide()
		layer.queue_free()
	panel = null
	if not keep_tray:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	active_station = "hand"
	if not keep_tray:
		staged.clear()
	if hotbar.is_inside_tree():
		hotbar.get_parent().show()
		_update_hud()

const KIT := preload("res://expedition_skin.gd")
var browse_station := ""
var pack_filter := 0
var craft_note := ""

func _group(item: String) -> int:
	if item in CRAFT.STATIONS or item in ["dirt","grass","leaves","brick","turquoise","amber","coral"]:
		return 2
	if item.ends_with("_axe") or item.ends_with("_pick") or item.ends_with("_sword") or item in CRAFT.WEAR or item in CRAFT.CHEST or item in CRAFT.AMMO or item.ends_with("_blade") or item in ["bow","hammer","shield"]:
		return 3
	return 1

func _filter_pack(group: int) -> void:
	pack_filter=group
	_inventory_panel(active_station)

func _inventory_panel(station := "hand") -> void:
	archery.cancel()
	if not CRAFT.RECIPES.values().any(func(r): return r[0]==station):
		station="hand"
	var continue_tray := is_instance_valid(panel) and station == active_station
	if is_instance_valid(panel):
		var layer := panel.get_parent().get_parent()
		(layer as CanvasLayer).hide()
		layer.queue_free()
		panel = null
	if not continue_tray:
		staged.clear()
	active_station = station
	hotbar.get_parent().hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not continue_tray:
		browse_station=""
		pack_filter=0
	panel = UI.overlay(self, Color("#08172491"))
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if not continue_tray:
		panel.modulate.a=0
		panel.create_tween().tween_property(panel,"modulate:a",1.0,.14)
	var frame := VBoxContainer.new()
	panel.add_child(frame)
	frame.add_theme_constant_override("separation",14)
	var heading := HBoxContainer.new()
	frame.add_child(heading)
	var title := UI.title(heading, "Expeditionsausrüstung", 30)
	title.add_theme_constant_override("outline_size",6)
	title.add_theme_color_override("font_outline_color",KIT.INK)
	FIELD.display(title)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Die Vorschau ändert nie die Station, an der wir tatsächlich stehen.
	var picker := OptionButton.new()
	var choices: Array[String] = [station]
	for recipe in CRAFT.RECIPES.values():
		if recipe[0] not in choices:
			choices.append(recipe[0])
	for key in choices:
		picker.add_item(("Aktiv · " if key == station else "Rezepte · ") + CRAFT.STATIONS.get(key,"Handwerk"))
		if key == browse_station:
			picker.select(picker.item_count-1)
	KIT.button(picker)
	picker.tooltip_text = "Alle Rezepte nach Station ansehen"
	picker.item_selected.connect(func(index:int):
		browse_station = choices[index]
		staged.clear()
		_inventory_panel(active_station))
	heading.add_child(picker)
	var close := UI.button(heading, "  Zurück   [E]  ", _close_panel)
	KIT.button(close)
	var columns := HBoxContainer.new()
	columns.custom_minimum_size.y=466
	columns.add_theme_constant_override("separation", 16)
	frame.add_child(columns)
	var traveller := PREVIEW.traveller(profile)
	var person := KIT.card(columns,traveller,154)
	var heading_name:Label = person.get_child(0)
	heading_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	heading_name.tooltip_text = traveller
	var avatar := PREVIEW.new()
	avatar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	avatar.profile = profile
	avatar.worn = worn.duplicate()
	person.add_child(avatar)
	var island := UI.title(person, "Abenteuer" if player.position.x>100 else ("Himmelswerft" if player.position.x > 41.0 else str(profile.get("world","Sonnenriff")).left(13)), 15)
	FIELD.display(island)
	person.add_child(HSeparator.new())
	UI.title(person, "Leben  %d/%d" % [health, MAX_HEALTH], 14)
	UI.title(person, "Energie  %d%%" % roundi(energy), 14)
	var sockets := GridContainer.new()
	sockets.columns = 2
	sockets.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	person.add_child(sockets)
	for part in CRAFT.WEAR:
		var key:String = CRAFT.breastplate(worn) if part=="armor" else part
		var socket := UI.button(sockets,"",_equip.bind(key),CRAFT.icon(key))
		socket.custom_minimum_size = Vector2(54,39)
		socket.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		socket.add_theme_constant_override("icon_max_width",34)
		socket.tooltip_text = CRAFT.description(key)
		socket.disabled = _count(key)==0
		KIT.button(socket,key in worn)
		if key in worn:
			socket.tooltip_text += "\nKlick zum Ablegen"
		else:
			socket.self_modulate = Color(.6,.68,.76)
			socket.tooltip_text += "\nAnlegen" if not socket.disabled else "\nNicht im Rucksack"
	_add_pack_column(columns)
	_add_crafting_column(columns, station)
	_add_equipment_strip(frame, station)

func _add_pack_column(columns: HBoxContainer) -> void:
	var pack := KIT.card(columns,"Rucksack",338,true)
	var tabs := HBoxContainer.new()
	pack.add_child(tabs)
	var names := ["Alle","Material","Bauen","Ausrüstung"]
	for i in names.size():
		var tab := UI.button(tabs,names[i],_filter_pack.bind(i))
		tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		KIT.button(tab,i==pack_filter,true)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 300
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pack.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 5)
	scroll.add_child(grid)
	var stacks: Array[String] = []
	for item: String in CRAFT.LABELS:
		if _count(item) > 0 and (pack_filter==0 or _group(item)==pack_filter):
			stacks.append(item)
	for index in range(maxi(30, stacks.size())):
		var tile := PACK_SLOT.new()
		grid.add_child(tile)
		tile.custom_minimum_size = Vector2(50, 54)
		KIT.button(tile,index < stacks.size() and (stacks[index] in worn or stacks[index]==archery.ammo),true)
		if index >= stacks.size():
			tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tile.focus_mode = Control.FOCUS_NONE
			continue
		var item := stacks[index]
		tile.item = item
		tile.item_texture = CRAFT.icon(item)
		tile.tooltip_text = CRAFT.description(item)
		tile.pressed.connect(_equip.bind(item))
		var image := FIELD.picture(tile, tile.item_texture, Vector2(39, 39))
		image.position = Vector2(5, 4)
		image.size = image.custom_minimum_size
		var count := FIELD.slot_text(tile, str(_count(item)), Vector2(1, 32), 13)
		count.size.x=43
		count.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	var tip := UI.title(pack,"Klick zum Ausrüsten · Ziehen auf Gurt oder Zutat" if stacks.size() else "Keine Gegenstände in dieser Ansicht",13)
	tip.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	FIELD.display(tip)

func _add_crafting_column(columns: HBoxContainer, station: String) -> void:
	var viewed := station if browse_station.is_empty() else browse_station
	var preview := viewed != station
	var recipes := KIT.card(columns,CRAFT.STATIONS.get(viewed,"Handwerk"),403)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = 94 if viewed in ["hand","anvil"] else 46
	recipes.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 5)
	grid.add_theme_constant_override("v_separation", 5)
	scroll.add_child(grid)
	var available: Array[String] = []
	for candidate: String in CRAFT.RECIPES:
		if _craftable_at(candidate,viewed):
			available.append(candidate)
	if recipe_choice not in available:
		recipe_choice = available[0]
		staged.clear()
	for candidate in available:
		var button := UI.button(grid, "", _select_recipe.bind(candidate, station), CRAFT.icon(candidate))
		button.tooltip_text = CRAFT.description(candidate)
		button.custom_minimum_size = Vector2(61, 44)
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_constant_override("icon_max_width", 34)
		KIT.button(button,candidate == recipe_choice)
		var ready := true
		for key in CRAFT.RECIPES[candidate][2]:
			ready = ready and _count(key) >= CRAFT.RECIPES[candidate][2][key]
		if ready:
			var dot := ColorRect.new()
			dot.color=Color("#60efd2")
			dot.mouse_filter=Control.MOUSE_FILTER_IGNORE
			dot.position=Vector2(49,6)
			dot.size=Vector2(6,6)
			button.add_child(dot)
			button.tooltip_text+=" · Zutaten vorhanden"
		else:
			button.self_modulate=Color(.77,.79,.85)
	var legend := UI.title(recipes,"Türkise Markierung  ·  Zutaten vorhanden",14)
	FIELD.display(legend,Color("#88edda"))

	var detail := UI.card(recipes)
	var parchment:=KIT.style("#f5dfb3","#ba803e",10)
	parchment.set_content_margin_all(12)
	detail.get_parent().add_theme_stylebox_override("panel",parchment)
	detail.get_parent().size_flags_vertical = Control.SIZE_EXPAND_FILL
	var summary := HBoxContainer.new()
	summary.add_theme_constant_override("separation", 12)
	detail.add_child(summary)
	var mount := PanelContainer.new()
	mount.add_theme_stylebox_override("panel",KIT.style("#364b57","#c28841",12))
	mount.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	summary.add_child(mount)
	var illustration := FIELD.picture(mount, CRAFT.icon(recipe_choice), Vector2(84, 86))
	illustration.name = "RecipeIllustration"
	var materials := VBoxContainer.new()
	materials.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary.add_child(materials)
	var recipe: Array = CRAFT.RECIPES[recipe_choice]
	var recipe_title := UI.title(materials, CRAFT.LABELS[recipe_choice] + ("  ×%d" % recipe[1] if recipe[1] > 1 else ""), 20)
	FIELD.display(recipe_title,Color("#573021"))
	FIELD.display(UI.title(materials,"Im Rucksack   /   Benötigt",14),Color("#724124"))
	var possible := true
	for key in recipe[2]:
		var ingredient: String = key
		var amount: int = recipe[2][ingredient]
		var owned := _count(ingredient)
		var inserted := mini(owned, int(staged.get(ingredient, 0)))
		var tile := PACK_SLOT.new()
		tile.focus_mode = Control.FOCUS_NONE if preview else Control.FOCUS_ALL
		tile.accepted_item = "" if preview else ingredient
		if not preview:
			tile.ingredient_received.connect(_stage_ingredient.bind(station))
			tile.pressed.connect(_stage_ingredient.bind(ingredient, station))
		tile.icon = CRAFT.icon(ingredient)
		tile.add_theme_constant_override("icon_max_width", 23)
		tile.add_theme_font_size_override("font_size", 13)
		tile.text = "%s    %d / %d" % [CRAFT.LABELS[ingredient], owned, amount]
		tile.tooltip_text = CRAFT.description(ingredient)
		if inserted>=amount:
			tile.tooltip_text+="\nEingelegt"
		elif owned<amount:
			tile.tooltip_text+="\nEs fehlen %d" % (amount-owned)
		elif not preview:
			tile.tooltip_text+="\nKlicken oder aus dem Rucksack ziehen"
		KIT.button(tile,inserted>=amount)
		if preview:
			tile.mouse_default_cursor_shape = Control.CURSOR_ARROW
		tile.add_theme_font_size_override("font_size",14)
		if owned<amount:
			tile.add_theme_stylebox_override("normal",KIT.style("#823f30","#a65632"))
		materials.add_child(tile)
		possible = possible and owned >= amount
	var purpose := UI.title(detail,CRAFT.purpose(recipe_choice),14)
	purpose.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	purpose.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	FIELD.display(purpose,Color("#704328"))
	var spacer := Control.new()
	spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL
	detail.add_child(spacer)
	var missing := PackedStringArray()
	for key in recipe[2]:
		var deficit: int = recipe[2][key] - _count(key)
		if deficit>0:
			missing.append("%d × %s" % [deficit,CRAFT.LABELS[key]])
	var message := "Bereit zur Herstellung" if possible else "Fehlt · " + ", ".join(missing)
	if preview and possible:
		message = "Alle Zutaten vorhanden"
	var status := UI.title(detail,craft_note if craft_note!="" else message,15)
	status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	FIELD.display(status,Color("#145949" if possible or craft_note!="" else "#862f22"))
	status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	craft_note=""
	var verb := "Aufwerten" if recipe_choice in CRAFT.UPGRADES else "Herstellen"
	var create := UI.button(detail, verb if possible else "Zutaten fehlen", _craft_from_tray.bind(recipe_choice, station))
	create.disabled = preview or not possible
	if preview:
		create.text = "Vorschau · Station aufsuchen"
	KIT.button(create)
	create.custom_minimum_size.y=40
	create.add_theme_font_size_override("font_size",19)
	create.add_theme_stylebox_override("normal",KIT.style("#147267","#084843"))
	create.add_theme_color_override("font_disabled_color",Color("#efdecb"))

func _add_equipment_strip(frame: VBoxContainer, station: String) -> void:
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 7)
	var belt_frame := PanelContainer.new()
	belt_frame.add_theme_stylebox_override("panel",KIT.style("#162e40","#c28c4c",10))
	frame.add_child(belt_frame)
	belt_frame.add_child(bottom)
	var toggle := UI.button(bottom, " L  [Q] " if focus_hand == LEFT else " R  [Q] ", _change_hands.bind(false))
	toggle.tooltip_text = "Hand für neue Ausrüstung wechseln"
	KIT.button(toggle,true)
	var swap := UI.button(bottom, " Tausch [X] ", _change_hands.bind(true))
	var clear := UI.button(bottom," Frei [0] ",_equip.bind(""))
	clear.tooltip_text = "Aktive Hand leeren, Gegenstand im Rucksack behalten"
	KIT.button(clear)
	KIT.button(swap)
	toggle.disabled = _paired()
	swap.disabled = _paired()
	if _paired():
		toggle.text = " L + R "
		toggle.tooltip_text = "Beide Hände belegt"
	for index in range(HOTBAR_SIZE):
		var slot := PACK_SLOT.new()
		slot.index = index
		slot.received.connect(_drag_equip.bind(station))
		slot.pressed.connect(_choose_slot.bind(index, station))
		slot.custom_minimum_size = Vector2(44, 45)
		KIT.button(slot,index==hand_index,(index>>1)%2==1)
		bottom.add_child(slot)
		var item := _display_item(index)
		if _count(item) > 0:
			slot.item = item
			slot.item_texture = CRAFT.icon(item)
			slot.tooltip_text = CRAFT.description(item)
			var image := FIELD.picture(slot, slot.item_texture, Vector2(33, 33))
			image.position = Vector2(7, 3)
			image.size = image.custom_minimum_size
		FIELD.slot_text(slot, str(1+(index>>1))+("L" if index%2==0 else "R"), Vector2(7, 23), 12)
		if index in [hand_index, other_index]:
			FIELD.slot_text(slot,"L" if index == _slot(LEFT) else "R",Vector2(5,0),14)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(gap)
	var leave := UI.button(bottom, "Speichern & Hauptmenü", _leave)
	KIT.button(leave)

func _drag_equip(index: int, item: String, station: String) -> void:
	if _count(item) < 1 or item in CRAFT.WEAR or item in CRAFT.CHEST or item in CRAFT.AMMO:
		return
	_select_index(index)
	active_station = station
	_equip(item)

func _stage_ingredient(item: String, station: String) -> void:
	if not CRAFT.RECIPES.has(recipe_choice):
		return
	var recipe: Array = CRAFT.RECIPES[recipe_choice]
	if not _craftable_at(recipe_choice,station) or not recipe[2].has(item):
		return
	staged[item] = mini(_count(item), int(recipe[2][item]))
	_inventory_panel(station)

func _craft_from_tray(item: String, station: String) -> void:
	if station!=active_station or item!=recipe_choice or not is_instance_valid(panel):
		return
	var recipe: Array = CRAFT.RECIPES[item]
	if not _craftable_at(item,station):
		return
	for ingredient in recipe[2]:
		if _count(ingredient)<recipe[2][ingredient]:
			return
	staged.clear()
	pack_filter=0
	craft_note="Hergestellt  ·  %d × %s" % [recipe[1],CRAFT.LABELS[item]]
	_craft(item, station)
	var icon := panel.find_child("RecipeIllustration",true,false) as TextureRect
	if icon and station!="keystone_forge":
		icon.modulate=Color(1.6,1.4,1.1)
		icon.create_tween().tween_property(icon,"modulate",Color.WHITE,.45)

func _select_recipe(item: String, station: String) -> void:
	if recipe_choice != item:
		staged.clear()
	recipe_choice = item
	_inventory_panel(station)

func _choose_slot(index: int, station: String) -> void:
	_select_index(index)
	_update_hud()
	_inventory_panel(station)

func _equip(item: String) -> void:
	if item in CRAFT.AMMO:
		archery.cancel()
		archery.ammo=item
		_commit_inventory()
		_inventory_panel(active_station)
		return
	if item in CRAFT.WEAR or item in CRAFT.CHEST:
		if _count(item)<1:
			return
		if item in worn:
			worn.erase(item)
		else:
			if item in CRAFT.CHEST:
				worn.erase(CRAFT.breastplate(worn))
			worn.append(item)
		_commit_inventory()
		_inventory_panel(active_station)
		return
	if item in CRAFT.TWO_HANDED:
		for i in equipped.size():
			if equipped[i]==item:
				equipped[i]=""
	if item != "" and equipped[other_index] == item and _count(item) == 1:
		equipped[other_index] = equipped[hand_index] if equipped[hand_index] != item and not _paired() else ""
	equipped[hand_index] = item
	_commit_inventory()
	_refresh_held()
	_inventory_panel(active_station)

func _leave() -> void:
	_save_island()
	if save_failed:
		_announce("Speichern fehlgeschlagen.")
		_close_panel()
		return
	menu_requested.emit()

func _build_decor() -> void:
	# A broken ring around natural trunks keeps the approach to the path open.
	var fern_beds := {}
	for base: Vector3i in tree_shapes:
		if not is_same(tree_shapes[base],0) or is_same(tree_shapes.get(base-Vector3i.UP),0):
			continue
		if not blocks.has(base) or blocks[base].get_meta("kind") != 4 or blocks[base].get_meta("placed",false):
			continue
		for offset in [Vector3i(1,-1,1),Vector3i(-1,-1,-1),Vector3i(-1,-1,1),Vector3i(1,-1,-1)]:
			fern_beds[base+offset] = true
	for cell: Vector3i in blocks:
		if cell.x>100: continue
		if cell in cleared_plants or blocks[cell].get_meta("kind") != 1 or blocks.has(cell + Vector3i.UP):
			continue
		var seed_value := posmod(cell.x * 97 + cell.z * 63 + int(sin(cell.x * 19.1 + cell.z * 29.3) * 83.0), 17)
		var flowers := seed_value != 0 and cell.y == 0 and (
			Vector2(cell.x+3,cell.z-5).length() <= 1.5 or
			Vector2(cell.x-3,cell.z-7).length() <= 1.45 or
			Vector2(cell.x+10,cell.z-2).length() <= 1.5)
		flowers = flowers and cell not in SHARP_STONES and cell not in PEBBLES
		var fern := fern_beds.has(cell) and not stations.has(cell + Vector3i.UP) and seed_value % 3 != 0 and cell not in SHARP_STONES and cell not in PEBBLES
		if beach_layout and cell.y==-2 and cell.z>=19 and cell.z<=21 and absi(cell.x+5)<=2:
			if cell.x==-5:continue
			fern=cell.z==19 or absi(cell.x+5)==2
			flowers=cell.z==20 and cell.x==-4
			seed_value=2 if flowers or fern else 7
		if seed_value > 3 and not flowers and not fern:
			continue
		var plant := MeshInstance3D.new()
		var variety := "grass"
		if seed_value == 0:
			variety = "mushroom"
		elif fern:
			variety = "fern"
		elif flowers and seed_value % 3 != 1:
			variety = "bloom"
		elif seed_value == 1 and posmod(cell.x+cell.z,3)==0:
			variety = "bush"
		plant.mesh = FOREST.model(variety)
		plant.set_meta("mushroom", seed_value == 0)
		add_child(plant)
		plant.position = Vector3(cell) + Vector3(posmod(cell.x, 5) * 0.061 - 0.12, 0.50, posmod(cell.z, 5) * 0.061 - 0.12)
		plant.rotation.y = float(posmod(cell.x + cell.z, 21)) * 0.299
		plant.scale = Vector3.ONE * (0.82 + float(posmod(cell.x * 7 + cell.z, 5)) * 0.095)
		plant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		plants[cell] = plant

func _build_shards() -> void:
	for index in range(SHARP_STONES.size()):
		if index in sharp_picked:
			continue
		var cell: Vector3i = SHARP_STONES[index]
		if cell==STARTER.SHORE_STONE and not shore_start:continue
		if not blocks.has(cell):
			continue
		var shard := DROP.new()
		shard.items = {"sharp": 1}
		shard.position = Vector3(cell) + Vector3.UP * 0.5
		add_child(shard)
		sharp_nodes[index] = shard

func _add_station_visual(cell: Vector3i, item: String) -> void:
	var node := Node3D.new()
	add_child(node)
	node.position = Vector3(cell) - Vector3.UP * 0.48
	station_nodes[cell] = node
	match item:
		"bench":
			node.add_child(WORKBENCH.instantiate())
		"furnace":
			PROPS.box(node, Vector3(0.86, 0.90, 0.88), Vector3.UP * 0.45, Color("#798a99"))
			PROPS.box(node, Vector3(0.48, 0.36, 0.04), Vector3(0, 0.33, 0.445), Color("#412c2a"))
			PROPS.box(node, Vector3(0.38, 0.07, 0.045), Vector3(0, 0.18, 0.45), Color("#eb7846"))
		"anvil":
			PROPS.box(node, Vector3(0.63, 0.18, 0.54), Vector3.UP * 0.09, Color("#62788a"))
			PROPS.box(node, Vector3(0.29, 0.39, 0.38), Vector3.UP * 0.37, Color("#4f6478"))
			PROPS.box(node, Vector3(0.86, 0.20, 0.39), Vector3.UP * 0.61, Color("#8faab7"))
		"fire":
			for index in range(6):
				var angle := TAU * index / 6.0
				PROPS.box(node, Vector3(0.22, 0.16, 0.22), Vector3(cos(angle) * 0.31, 0.08, sin(angle) * 0.31), Color("#8c929c"))
			PROPS.box(node, Vector3(0.45, 0.11, 0.36), Vector3.UP * 0.1, Color("#794b31"))
			_make_flame(node, Vector3.UP * 0.28, true)
		"torch":
			_torch(node,0.0,.665)
	if item not in ["fire", "torch"]:
		var body := StaticBody3D.new()
		body.collision_layer = 2
		body.collision_mask = 0
		node.add_child(body)
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.94, 0.69, 0.78) if item == "bench" else Vector3(0.86, 0.78, 0.85)
		shape.shape = box
		shape.position.y = box.size.y * 0.5
		body.add_child(shape)
		if item == "bench":
			var rack := CollisionShape3D.new()
			var back := BoxShape3D.new()
			back.size = Vector3(.90,.33,.16)
			rack.shape = back
			rack.position = Vector3(0,.85,-.28)
			body.add_child(rack)

const ATELIER=preload("res://atelier.gd")
func _torch(parent:Node3D, bottom:float, height:float):
	var model=ATELIER.TORCH.instantiate()
	model.scale=Vector3.ONE*height
	model.position.y=bottom
	parent.add_child(model)
	model.add_child(ATELIER.new())
	_firelight(parent,Vector3.UP*(bottom+height*1.18))

func _firelight(parent:Node3D, at:Vector3):
	var light := OmniLight3D.new()
	light.position=at
	light.light_color=Color("#ffb266")
	light.omni_range=5.5
	light.light_energy=1.1
	parent.add_child(light)
	fire_lights.append(light)

func _soft_glow() -> QuadMesh:
	var glow := GradientTexture2D.new()
	glow.width = 96
	glow.height = 96
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(.5, .5)
	glow.fill_to = Vector2(1., .5)
	glow.gradient = Gradient.new()
	glow.gradient.offsets = PackedFloat32Array([0., .33, .65, 1.])
	glow.gradient.colors = PackedColorArray([Color("#ffca4369"), Color("#ff9a324f"), Color("#ff631a16"), Color("#ff581000")])
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture = glow
	var sheet := QuadMesh.new()
	sheet.size = Vector2(.39, .39)
	sheet.material = mat
	return sheet

func _make_flame(parent: Node3D, at: Vector3, light_source: bool) -> void:
	if ember_mesh == null:
		# Cube positions and lifetimes are derived from the instance index.
		# The bounds include drifting sparks well above the wick.
		flame_glow = _soft_glow()
		var cube := BoxMesh.new()
		var fire := ShaderMaterial.new()
		fire.shader = preload("res://art/embers.gdshader")
		cube.material = fire
		ember_mesh = MultiMesh.new()
		ember_mesh.transform_format = MultiMesh.TRANSFORM_3D
		ember_mesh.mesh = cube
		ember_mesh.instance_count = 54
		ember_mesh.custom_aabb = AABB(Vector3(-.18, -.05, -.18), Vector3(.36, .46, .36))
		for i in ember_mesh.instance_count:
			ember_mesh.set_instance_transform(i, Transform3D.IDENTITY)
	var flame := MultiMeshInstance3D.new()
	flame.multimesh = ember_mesh
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flame.position = at
	flame.rotation.y = fire_lights.size() * 2.4
	parent.add_child(flame)
	if light_source:
		_firelight(flame,Vector3.ZERO)
	var halo := MeshInstance3D.new()
	halo.mesh = flame_glow
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo.position.y = .078
	flame.add_child(halo)

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		archery.cancel()

func _has_bow() -> bool:
	return _paired() and equipped[hand_index]=="bow"

func _refresh_held() -> void:
	if not _has_bow():
		archery.cancel()
	for side in [LEFT, RIGHT]:
		var hand := hands[side]
		var item := _in_hand(side)
		if side == LEFT and _paired():
			item = "support"
		if not hand.model.is_inside_tree() or hand.shown == item:
			continue
		hand.cancel()
		if guard_side == side:
			guard_time = 0
		hand.shown = item
		_build_hand(hand.model, item)
		hand.collect_shadows()
		hand.set_world_shadows(chase.current)
		_pose(side, 0.0)

const OPEN_GLOVE = preload("res://art/motion/empty_glove.glb")
const AxeSwing = preload("res://axe_swing.gd")
const STONE_GLOVE = preload("res://art/motion/splitter_grip.glb")
const TOOL_GLOVE = preload("res://art/motion/gripping_glove.glb")
const RELAXED_GLOVE = preload("res://art/motion/relaxed_glove.glb")

func _personal_grip(model: PackedScene=RELAXED_GLOVE) -> Node3D:
	var root:Node3D=model.instantiate()
	for mesh:MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
		for i in mesh.mesh.get_surface_count():
			var source:Material=mesh.mesh.surface_get_material(i)
			if source.resource_name in ["Palm","Fingers","Lagoon blue sleeve","Uniform","Skin"]:
				var mat:StandardMaterial3D=source.duplicate()
				mat.albedo_color=PREVIEW.color_for(profile,"coat" if source.resource_name in ["Lagoon blue sleeve","Uniform"] else "tone")
				if source.resource_name=="Fingers": mat.albedo_color=mat.albedo_color.darkened(.08)
				mesh.set_surface_override_material(i,mat)
	return root

func _build_hand(held: Node3D, item: String) -> void:
	for node in held.get_children():
		held.remove_child(node)
		node.queue_free()
	if item=="bow":
		archery.build(held,_personal_grip(TOOL_GLOVE),_personal_grip())
		return
	if item=="support":
		return
	var model:=RELAXED_GLOVE
	if item in ["sharp","stone_axe"]:
		model=STONE_GLOVE
	elif item.is_empty() or item in CRAFT.BLOCKS:
		model=OPEN_GLOVE
	elif item in CRAFT.MINING or item in CRAFT.CHOPPING or item in CRAFT.DAMAGE or item=="torch":
		model=TOOL_GLOVE
	var fist:=_personal_grip(model)
	if model==OPEN_GLOVE:
		fist.rotation=Vector3(.08,-1.41,-.37)
	elif model==STONE_GLOVE:
		# Turn around the handle, keeping the palm and the cutting edge locked together.
		fist.rotation.y=-1.64
	else:
		fist.rotation.y=-.93
	held.add_child(fist)
	if TOOLS.has(item):
		var tool: Node3D = TOOLS[item].instantiate()
		held.add_child(tool)
		# The axe edge lies along local -X. Aim it down the forward (-Z) axis.
		tool.rotation.y = -1.57 if item.ends_with("_pick") or item.ends_with("_axe") else .34
		if item=="stone_axe":
			tool.rotation.y=AxeSwing.BLADE_YAW
			held.add_child(AxeSwing.new())
			return
		if item=="hammer":
			tool.rotation.y = -1.47
			var grip: Node3D = _personal_grip(TOOL_GLOVE)
			held.add_child(grip)
			grip.position.y = .167
			grip.scale.x = -1
			return
		if item=="shield":
			tool.rotation.y = -.22
			tool.position = Vector3(-.035,.087,-.05)
			tool.scale = Vector3.ONE*.78
			return
		if item=="sharp":
			# Place the narrow handle inside the fist, shoulder below the little finger.
			tool.scale=Vector3.ONE*.72
			tool.rotation=Vector3(0,PI-.15,PI)
			tool.position=Vector3(0,-.116,0)
			return
		if item=="ore":
			tool.position=Vector3(0,.153,0)
			tool.basis=Basis(Vector3.RIGHT,.59)*Basis(Vector3.UP,-.24)*.36
			return
		if item in ["storm_ingot","ingot","fragment"] or item.ends_with("_ore") or item.ends_with("_bar") or item.ends_with("_key") or item=="keystone":
			tool.scale = Vector3.ONE*.56
			tool.position.y=.11
			return
		tool.position = Vector3(0,.009,0)
		tool.scale = Vector3(.74,.89,.74) if item.ends_with("_pick") else Vector3.ONE*.87
		return
	if item == "":
		return
	if item=="plank":
		var bundle:Node3D=preload("res://art/finds/plank.glb").instantiate()
		held.add_child(bundle)
		bundle.scale=Vector3.ONE*.42
		bundle.rotation=Vector3(.55,.38,.24)
		bundle.position=Vector3(-.045,.048,0)
		return
	if item == "torch":
		_torch(held,-.181,.461)
	else:
		var kind := CRAFT.BLOCKS.find(item)
		var tint: Color = COLORS[kind] if kind >= 0 else Color("#bb9162")
		if item in CRAFT.REGIONAL: tint=CRAFT.REGIONAL[item][2]
		var center:=Vector3(.022,.080,-.076) if model==OPEN_GLOVE else Vector3(.03,.03,0)
		PROPS.box(held, Vector3.ONE * 0.19, center, tint)

var stone_pace:=0.0
var chase: Camera3D
var active_name := Label.new()

func _hotbar_count() -> int:
	return HOTBAR_SIZE

func _build_hud() -> void:
	super._build_hud()
	var hud := hotbar.get_parent()
	hud.get_node("WorldTitle").hide()
	goal_card = PanelContainer.new()
	goal_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	goal_card.position = Vector2(22, 21)
	goal_card.custom_minimum_size.x = 370
	FIELD.set_frame(goal_card, "well")
	hud.add_child(goal_card)
	objective.reparent(goal_card, false)
	objective.custom_minimum_size.x = 344
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FIELD.display(objective)
	_center_hud(sight,hud,-25,50,50)
	sight.set_anchors_and_offsets_preset(Control.PRESET_CENTER,Control.PRESET_MODE_KEEP_SIZE)
	sight.hide()
	_center_hud(belt, hud, -138, 688, 104)
	hud.move_child(belt, hotbar.get_index())
	hotbar.add_theme_constant_override("separation", 6)
	hotbar.offset_left = -309
	hotbar.offset_right = 309
	hotbar.offset_top = -101
	hotbar.offset_bottom = -48
	for index in range(HOTBAR_SIZE - slots.size()):
		var slot := Label.new()
		hotbar.add_child(slot)
		slots.append(slot)
	for index in range(slots.size()):
		var slot := slots[index]
		slot.custom_minimum_size = Vector2(56, 48)
		var icon := FIELD.picture(slot, null, Vector2(43, 43))
		icon.name = "ItemIcon"
		icon.position = Vector2(7, 3)
		icon.size = icon.custom_minimum_size
		FIELD.slot_text(slot, str(1+(index>>1))+("L" if index%2==0 else "R"), Vector2(7, 29), 12)
		FIELD.slot_text(slot, "", Vector2(5, 0), 15).name = "Side"
		var count := FIELD.slot_text(slot, "", Vector2(39, 29), 12)
		count.name = "StackCount"
		slot.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	notice.offset_top = -199
	notice.offset_bottom = -174
	_center_hud(active_name, hud, -166, 544, 24)
	active_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FIELD.display(active_name)
	active_name.add_theme_color_override("font_outline_color", Color("#211613"))
	active_name.add_theme_constant_override("outline_size", 6)
	items_label.hide()

func _update_meters() -> void:
	belt.sync(hand_index, other_index, health, roundi(100 * energy / STAMINA_MAX))

func _move_speed(delta: float, moving: bool) -> float:
	energy_lock = maxf(0.0, energy_lock - delta)
	sprinting = moving and Input.is_physical_key_pressed(KEY_SHIFT) and energy > 0.0
	if sprinting:
		energy = maxf(0.0, energy - 27.0 * delta)
		energy_lock = 0.40
		return 7.4
	if energy_lock <= 0.0 and (not moving or not Input.is_physical_key_pressed(KEY_SHIFT)):
		energy = minf(STAMINA_MAX, energy + 38.0 * delta)
	return 4.8

func _update_hud() -> void:
	belt.set_armor(worn)
	for index in range(slots.size()):
		var item := _display_item(index)
		var icon: TextureRect = slots[index].get_node("ItemIcon")
		var count := _count(item)
		icon.texture = CRAFT.icon(item) if count > 0 and not item.is_empty() else null
		var count_label: Label = slots[index].get_node("StackCount")
		count_label.text = str(count) if count > 1 else ""
		slots[index].tooltip_text = CRAFT.LABELS.get(item, "")
		var badge: Label = slots[index].get_node("Side")
		badge.text = "L" if index == _slot(LEFT) else ("R" if index == _slot(RIGHT) else "")
		badge.add_theme_color_override("font_color",Color("#ffdf87" if index==hand_index else "#74fff1"))
	_update_meters()
	active_name.text = "L  %s     ·     R  %s" % [CRAFT.LABELS.get(_in_hand(LEFT),"Frei"), CRAFT.LABELS.get(_in_hand(RIGHT),"Frei")]
	if _paired():
		active_name.text = CRAFT.LABELS[equipped[hand_index]] + "   ·   Beide Hände"
	hint.text = "Maus L/R  Nutzen · Q  Hand · 1–5/Rad  Platz · 0  Frei · X  Tausch · E  Aktion · B  Kamera"
	if _paired():
		hint.text = "Maus L / R  Hammerschlag  ·  1–5 / Rad  Waffe wechseln  ·  0  Lösen  ·  E  Interagieren"
	if _has_bow():
		active_name.text = "Windbogen   ·   %s × %d" % [CRAFT.LABELS[archery.ammo], _count(archery.ammo)]
		hint.text = "LMT halten / lösen  Schuss   ·   RMT  Abbrechen   ·   V  Pfeile wechseln   ·   0  Lösen   ·   E  Interagieren"
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		hint.text = "Klicke ins Spiel, um weiterzuspielen."
	if save_failed:
		hint.text = "Spielstand konnte nicht gespeichert werden."
	_refresh_held()

func _physics_process(delta: float) -> void:
	if dead or is_instance_valid(panel) or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		archery.cancel()
	camera.fov = move_toward(camera.fov,73.0-7.0*archery.power,delta*44.0)
	sight.hit = archery.flash>0
	sight.visible = sight.hit or archery.drawing
	if sight.visible:
		sight.power = archery.power
		sight.queue_redraw()
	guard_time = maxf(0,guard_time-delta)
	if is_instance_valid(panel) or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		guard_time = 0
	if dead or is_instance_valid(panel):
		for hand in hands:
			if hand.model.visible:
				hand.cancel()
				hand.model.hide()
		return
	for hand in hands:
		if not hand.model.visible:
			hand.model.show()
	var flying_off := player.position.y < -19.0
	var before_y := player.position.y
	var before_grounded := player.is_on_floor()
	super._physics_process(delta)
	if not dead:_gather_planks(delta)
	if flying_off:
		_die(true)
		return
	if before_grounded:
		fall_start = before_y
	else:
		fall_start = maxf(fall_start, before_y)
	if not before_grounded and player.is_on_floor():
		var drop := fall_start - player.position.y
		var damage := _fall_damage(drop)
		if damage > 0:
			health = maxi(0, health - damage)
			if health == 0:
				_die(false)
				return
			_announce("Sturz: −%d Herzen" % damage)
			_commit_inventory()
	archery.tick(self,delta)
	if _has_bow():
		outline.hide()
	time += delta
	var speed:=Vector2(player.velocity.x,player.velocity.z).length()
	stone_pace=move_toward(stone_pace,clampf(speed/4.,0.,1.),delta*5.)
	_update_meters()
	for side in [LEFT, RIGHT]:
		_pose(side, delta)
	var was_behind := chase.current
	chase.update_view(self,delta)
	if was_behind != chase.current:
		for hand in hands:
			hand.set_world_shadows(chase.current)
		# Keep the shoulders and the pack clear of both captions.
		for caption in [notice,active_name]:
			var anchor:=0.0 if chase.current else 1.0
			caption.anchor_top=anchor
			caption.anchor_bottom=anchor
		notice.offset_top=132 if chase.current else -199
		notice.offset_bottom=notice.offset_top+25
		active_name.offset_top=104 if chase.current else -166
		active_name.offset_bottom=active_name.offset_top+24
	for index in range(fire_lights.size() - 1, -1, -1):
		var light: OmniLight3D = fire_lights[index]
		if not is_instance_valid(light):
			fire_lights.remove_at(index)
			continue
		light.light_energy = 1.1 + .036 * sin(time * 6.7 + index) + .014 * sin(time * 11.3)

func _pose_stone_axe(side:int, t:float, bob:float) -> void:
	var other:=hands[side^1]
	var gap:=0.
	if other.shown=="stone_axe":
		gap=.056*smoothstep(.34,.48,other.progress)*(1.-smoothstep(.7,.87,other.progress))
	var swing:=hands[side].model.get_node("AxeSwing") as AxeSwing
	swing.pose(t,stone_pace,bob,gap,side==LEFT,not chase.current)

func _pose(side: int, delta: float) -> void:
	var hand := hands[side]
	var held := hand.model
	held.transform = Transform3D.IDENTITY
	if hand.shown=="bow":
		archery.pose(_count(archery.ammo)>0)
		return
	hand.chain=maxf(0,hand.chain-delta)
	hand.progress=minf(1,hand.progress+delta/hand.duration)
	var t:=hand.progress
	var bob:=sin(time*(14.0 if sprinting else 10.0))*.014 if player.velocity.length()>.5 else 0.0
	if hand.shown=="stone_axe":
		_pose_stone_axe(side,t,bob)
		return
	var sword:=hand.shown in CRAFT.DAMAGE and hand.shown!="hammer"
	var lift:=smoothstep(0,.29,t)*(1-smoothstep(.29,.49,t))
	var hit:=smoothstep(.29,.49,t)*(1-smoothstep(.53,1,t))
	var follow:=smoothstep(.49,.63,t)*(1-smoothstep(.63,1,t))
	var pose:=Vector3(.49,.18,-.21)*lift+Vector3(-.96,-.14,.32)*hit
	var offset:=Vector3(-.036,.08,.016)*lift+Vector3(-.235,.038,-.19)*hit+Vector3(-.032,-.051,0)*follow
	if hand.shown=="sharp":
		# Keep the point over the reticle at the same instant that _mine resolves the hit.
		# The wrist and flake move as one. Retreat upward before dropping back to idle.
		var wind:=smoothstep(.02,.28,t)
		var drive:=smoothstep(.32,.49,t)
		var recoil:=smoothstep(.49,.60,t)
		var release:=smoothstep(.64,.815,t)
		var settle:=smoothstep(.765,.93,t)
		var other:=hands[side^1]
		var gap:=0.
		if other.shown=="sharp":
			gap=.055*smoothstep(.33,.48,other.progress)*(1.-smoothstep(.64,.79,other.progress))
		var reach_x:=clampf(.435*get_viewport().get_visible_rect().size.aspect(),.5,1.18)
		var rest:=Vector3(reach_x,-.24+bob-.22*stone_pace,-.78)
		var angle:=Vector3(.19,-.13,-.325)
		var raised:=rest.lerp(Vector3(reach_x*1.13,.99,-.64),wind)
		var cocked:=angle.lerp(Vector3(-.28,-.15,-.04),wind)
		var contact:=Vector3(.166+gap,.260,-.98)+Vector3(.014,.011,.018)*recoil
		var leaving:=Vector3(reach_x*.5,.310,-.84)
		held.position=raised.lerp(contact,drive).lerp(leaving,release).lerp(rest,settle)
		held.rotation=cocked.lerp(Vector3(.91,.17,-.26),drive).lerp(Vector3(.60,.05,-.42),release).lerp(angle,settle)
		held.scale=Vector3.ONE*1.32
		if side==LEFT:
			held.transform=Transform3D(Basis.FLIP_X,Vector3.ZERO)*held.transform
		return
	if sword:
		# Overhead, backhand and diagonal return. Positive X draws the edge towards the player.
		var backs:=[Vector3(.57,.1,-.33),Vector3(.05,.23,1.23),Vector3(.34,-.1,-.91)]
		var cuts:=[Vector3(-.78,.22,.38),Vector3(-.83,-.39,-.73),Vector3(-.92,.31,.89)]
		var start:=[Vector3(.02,.15,.03),Vector3(-.61,.09,-.14),Vector3(.1,.11,0)]
		var finish:=[Vector3(-.26,.048,-.23),Vector3(-.13,.126,-.16),Vector3(-.52,.02,-.21)]
		pose=backs[hand.cut]*lift+cuts[hand.cut]*hit
		offset=start[hand.cut]*lift+finish[hand.cut]*hit+Vector3(.10 if hand.cut==1 else -.06,-.05,0)*follow
	held.position=Vector3(.46,-.285+bob,-.69)+offset
	held.rotation=Vector3(-.18,-.21,-.18)+pose
	# Blend back to the authored impact pose. Keep world FOV and reach fixed.
	var idle:=1.-maxf(lift,hit)
	if hand.shown=="torch":
		held.position+=Vector3(.102,-.145,0)*idle
		held.rotation+=Vector3(.08,.13,.64)*idle
	elif hand.shown.ends_with("_pick") or hand.shown.ends_with("_axe") or sword:
		held.position+=Vector3(.072,-.112,-.032)*idle
		held.rotation+=Vector3(.08,.11,.37)*idle
	elif hand.shown in ["fragment","keystone","ore"]:
		held.position=held.position.lerp(Vector3(minf(.48,.29*get_viewport().get_visible_rect().size.aspect()),-.38+bob,-.82),idle)
	elif hand.shown=="" or hand.shown in CRAFT.BLOCKS:
		var rim:=clampf(.385*get_viewport().get_visible_rect().size.aspect(),.46,1.08)
		var height:=-.309 if hand.shown=="" else -.375
		held.position=held.position.lerp(Vector3(rim,height+bob,-.72),idle)
	elif hand.shown!="hammer":
		held.position+=Vector3(.086,-.066,-.014)*idle
	if hand.shown=="hammer": pose=Vector3(-.93,.23,-.34)*lift+Vector3(1.18,-.31,-.47)*hit
	if hand.use_time > 0.0:
		hand.use_time = maxf(0.0, hand.use_time - delta)
		var reach := sin(PI * hand.use_time / .28)
		held.position += (Vector3(-.21,.16,.06) if hand.eating else Vector3(-.12,.05,-.19)) * reach
		held.rotation.x += (.4 if hand.eating else -.38) * reach
	held.scale = Vector3.ONE * (1.38 if TOOLS.has(hand.shown) else 1.08)
	if hand.shown=="torch":
		held.scale=Vector3.ONE*1.64
	elif sword or hand.shown.ends_with("_pick"):
		held.scale=Vector3.ONE*1.51
	if hand.shown=="hammer":
		held.position = Vector3(.215,-.288,-.885) + Vector3(-.15,.036,-.13)*pose.x
		held.rotation = Vector3(-.22 - .75*pose.x, -.1, -.54 + pose.z)
		held.scale = Vector3.ONE*1.12
	elif side == guard_side and guard_time>0:
		held.position += Vector3(-.21,.14,-.09)
	if side == LEFT:
		held.transform = Transform3D(Basis.FLIP_X,Vector3.ZERO) * held.transform

func _fall_damage(drop: float) -> int:
	if "boots" in worn:
		drop -= 2.0
	return 0 if drop < 3.85 else 1 + floori((drop - 3.85) * 0.5)

func _unhandled_input(event: InputEvent) -> void:
	if dead:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_B and not is_instance_valid(panel):
			chase.requested = not chase.requested
			_announce("Rückenansicht" if chase.requested else "Ego-Ansicht")
			return
		if event.keycode == KEY_E or event.keycode == KEY_ESCAPE:
			if is_instance_valid(panel):
				_close_panel()
				_update_hud()
			elif event.keycode == KEY_E:
				_use_or_inventory()
			else:
				_inventory_panel()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_0:
			if not is_instance_valid(panel) or panel.find_child("RecipeIllustration",true,false):
				equipped[hand_index] = ""
				_commit_inventory()
				if is_instance_valid(panel):
					_inventory_panel(active_station)
			return
		if event.keycode in [KEY_Q, KEY_X]:
			if not is_instance_valid(panel) or panel.find_child("RecipeIllustration",true,false):
				_change_hands(event.keycode == KEY_X)
			return
		if event.keycode >= KEY_1 and event.keycode <= KEY_5:
			if is_instance_valid(panel) and not panel.find_child("RecipeIllustration",true,false):
				return
			_select_index(2*(event.keycode-KEY_1)+focus_hand)
			_update_hud()
			if is_instance_valid(panel):
				_inventory_panel(active_station)
			return
	if is_instance_valid(panel):
		return
	if _has_bow() and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_V:
			archery.cancel()
			archery.ammo = "tempest" if archery.ammo=="arrow" else "arrow"
			_commit_inventory()
			return
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
			archery.release(self)
			return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		player.rotate_y(-event.relative.x * 0.0025)
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * 0.0025, -1.5, 1.5)
	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			_update_hud()
			return
		match event.button_index:
			MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT:
				_press(LEFT if event.button_index == MOUSE_BUTTON_LEFT else RIGHT)
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				var stride := -1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1
				_select_index(posmod(hand_index+stride*2,HOTBAR_SIZE))
				_update_hud()

func _use_or_inventory() -> void:
	if _use_gate():
		return
	for index in range(bag_nodes.size()):
		if _can_reach_prop(bag_nodes[index].position + Vector3.UP * 0.18):
			_restore_bag(index)
			return
	for index in range(loot_nodes.size()):
		if loot_nodes[index]!=null and _can_reach_prop(loot_nodes[index].position + Vector3.UP * 0.32):
			var contents: Dictionary = loot[index].items
			var collected := PackedStringArray()
			for item in contents:
				_gain(item, contents[item])
				collected.append("%d %s" % [contents[item], CRAFT.LABELS[item]])
			loot.remove_at(index)
			loot_nodes[index].queue_free()
			loot_nodes.remove_at(index)
			_announce("Aufgehoben: " + ", ".join(collected))
			_update_beacon()
			_commit_inventory()
			return
	for index in sharp_nodes:
		var shard: Node3D = sharp_nodes[index]
		if _can_reach_prop(shard.position + Vector3.UP * 0.30):
			sharp_picked.append(index)
			sharp_nodes.erase(index)
			shard.queue_free()
			if shore_start and index==SHARP_STONES.size()-1 and equipped[0]=="" and not _paired():
				equipped[0]="sharp"
				_select_index(0)
			_gain("sharp", 1)
			_update_beacon()
			_announce("Aufgehoben: Scharfkantiger Stein")
			_commit_inventory()
			return
	for cell in station_nodes:
		var station: String = stations[cell]
		if station != "torch" and _can_reach_station(cell, Vector3(cell) + Vector3.UP * 0.08):
			_inventory_panel(station)
			return
	if _can_reach_prop(chest.global_position + Vector3.UP * 0.35):
		_interact()
		return
	for pebble in pickups.values():
		if _can_reach_prop(pebble.global_position):
			_interact()
			return
	_inventory_panel()

func _play_confirmation() -> void:
	var chime := AudioStreamPlayer.new()
	chime.stream = preload("res://art/craft.wav")
	chime.volume_db = -12.0
	add_child(chime)
	chime.finished.connect(chime.queue_free)
	chime.play()

func _use_gate() -> bool:
	return false

func _use_selected(item: String) -> void:
	if _count(item) <= 0:
		return
	if item == "cooked" or item == "mushroom":
		if health < MAX_HEALTH:
			var restored := mini(MAX_HEALTH - health, 3 if item == "cooked" else 1)
			health += restored
			_gain(item, -1)
			_announce("+%d Leben" % restored)
			_commit_inventory()
		return
	var kind := CRAFT.BLOCKS.find(item)
	if item in CRAFT.REGIONAL: kind=CRAFT.REGIONAL[item][0]
	if kind < 0 and not CRAFT.STATIONS.has(item) and item != "plank":
		return
	var hit := _target()
	if hit.is_empty():
		return
	var block: StaticBody3D = hit.collider
	if block == null or not block.has_meta("cell"):
		return
	var cell: Vector3i = block.get_meta("cell") + Vector3i(hit.normal.round())
	if _cell_occupied(cell):
		return
	if CRAFT.STATIONS.has(item):
		if hit.normal.y < 0.5:
			_announce("Platziere das auf einer Oberseite.")
			return
		stations[cell] = item
		_add_station_visual(cell, item)
	else:
		_add_block(cell, kind)
		blocks[cell].set_meta("placed", true)
		if item in CRAFT.REGIONAL: blocks[cell].set_meta("finish",item)
		_refresh_neighbors(cell)
	_remove_plant(cell - Vector3i.UP)
	_gain(item, -1)
	_update_beacon()
	_commit_inventory()

func _gate_clearance(cell: Vector3i) -> bool:
	return false

func _cell_occupied(cell: Vector3i) -> bool:
	if live_window!=null and not live_window.available(Vector3(cell)):return true
	if blocks.has(cell) or stations.has(cell) or _gate_clearance(cell):
		return true
	var voxel := AABB(Vector3(cell) - Vector3.ONE * 0.5, Vector3.ONE)
	var character := AABB(player.position - Vector3(0.30, 0.85, 0.30), Vector3(0.60, 1.70, 0.60))
	if voxel.intersects(character) or voxel.intersects(AABB(CHEST_POS - Vector3(0.42, 0.0, 0.32), Vector3(0.84, 0.65, 0.64))):
		return true
	for index in range(chickens.size()):
		if index in defeated:
			continue
		var bird: Node3D = chickens[index].bird
		if bird.visible and voxel.intersects(AABB(bird.position - Vector3(0.32, 0.0, 0.32), Vector3(0.64, 0.85, 0.64))):
			return true
	for bag in bag_nodes:
		if voxel.has_point(bag.position):
			return true
	return false

func _target() -> Dictionary:
	var origin := camera.global_position
	var query := PhysicsRayQueryParameters3D.create(origin, origin - camera.global_basis.z * REACH, 1)
	query.exclude = [player.get_rid()]
	var hit:=get_world_3d().direct_space_state.intersect_ray(query)
	return live_window.resolve(hit) if live_window!=null else hit

func _hits_required(kind: int, tool: String) -> int:
	if kind in [0,1,4,7] and tool in ["sharp","stone_axe"]:
		return CRAFT.CHOPPING[tool]
	if tool=="hammer" and kind in [2,6]:
		return 1
	if kind == 4:
		return CRAFT.CHOPPING.get(tool,4)
	if kind in [2, 3, 6, 8, 9, 10, 11, 12]:
		return CRAFT.MINING.get(tool,0)
	return 1 if kind == 5 else 2

func _press(side: int) -> void:
	if _has_bow():
		if side==LEFT:
			archery.begin(self)
		else:
			archery.cancel()
		return
	if _paired():
		side = RIGHT
	var hand := hands[side]
	var item := _in_hand(side)
	if item=="shield":
		if guard_time>0:
			return
		if energy<24:
			_announce("Blocken braucht 24 Energie.")
			return
		guard_time=.85
		_announce("Schild erhoben")
		notice_time=.85
		guard_side=side
		energy-=24
		energy_lock=.95
		return
	if item in CRAFT.STATIONS or item in CRAFT.BLOCKS or item in CRAFT.REGIONAL or item in ["cooked","mushroom"]:
		var before := _count(item)
		_use_selected(item)
		if _count(item) < before:
			hand.use_time = .28
			hand.eating = item in ["cooked","mushroom"]
	else:
		hand.repeating = true
		_strike(hand, _target())

func _strike(hand: Hand, hit: Dictionary) -> void:
	if hand.shown.is_empty():
		hand.repeating=false
		_announce("Nimm einen scharfkantigen Stein in die Hand.")
		return
	if hand.progress < .93:
		return
	if hand.shown in CRAFT.DAMAGE:
		var cost := 32.0 if hand.shown=="hammer" else SWORD_COST
		if "guards" in worn:
			cost -= 5
		if energy < cost:
			_announce("Zu wenig Energie für diesen Schlag.")
			hand.repeating = false
			return
		energy -= cost
		energy_lock = .46
	hand.progress = 0.0
	var sword:=hand.shown in CRAFT.DAMAGE and hand.shown!="hammer"
	hand.duration=.74 if hand.shown=="hammer" else (.44 if sword else (.56 if hand.shown=="sharp" else .40))
	if sword:
		hand.cut=(hand.cut+1)%3 if hand.chain>0 else 0
		hand.chain=.94
	hand.windup=hand.duration*.49
	hand.target = hit.get("collider")

func _mine(delta: float, hit: Dictionary, pressed: bool) -> void:
	var buttons := [pressed, Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)]
	if _paired():
		buttons[RIGHT] = buttons[LEFT] or buttons[RIGHT]
	# Near-simultaneous pick strikes share contact time. Alternating clicks remain independent.
	if hands[LEFT].shown in CRAFT.MINING and hands[RIGHT].shown in CRAFT.MINING:
		if hands[LEFT].windup>0 and hands[RIGHT].windup>0:
			var sync := minf(hands[LEFT].windup,hands[RIGHT].windup)
			hands[LEFT].windup=sync
			hands[RIGHT].windup=sync
			hands[RIGHT].progress=maxf(hands[RIGHT].progress,hands[LEFT].progress)
			hands[LEFT].progress=hands[RIGHT].progress
	var busy := false
	for side in [LEFT, RIGHT]:
		var hand := hands[side]
		hand.repeating = hand.repeating and buttons[side] and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		if hand.windup >= 0.0:
			hand.windup -= delta
			if hand.windup < 0.0 and hand.shown == _in_hand(side):
				var same: bool = is_instance_valid(hand.target) and hand.target == hit.get("collider")
				if same and hand.target is Node:
					same = hand.target.is_inside_tree() and not hand.target.is_queued_for_deletion()
				if same or hand.target == null:
					_apply_impact(hit if same else {}, hand.shown)
		elif hand.repeating:
			_strike(hand, hit)
		busy = busy or hand.repeating or hand.windup >= 0.0
	if not busy:
		mine_bar.hide()

func _apply_impact(hit: Dictionary, tool: String) -> void:
	if tool.is_empty():return
	if (tool in CRAFT.DAMAGE or tool in CRAFT.TOOL_DAMAGE) and _attack_animal(tool):
		mine_bar.hide()
		return
	for cell in station_nodes:
		var station: Node3D = station_nodes[cell]
		if _can_reach_station(cell, station.position + Vector3.UP * 0.45):
			var item: String = stations[cell]
			stations.erase(cell)
			station_nodes.erase(cell)
			station.queue_free()
			_spawn_loot(Vector3(cell) - Vector3.UP * 0.49, {item: 1})
			_commit_inventory()
			return
	for cell in plants:
		var plant: Node3D = plants[cell]
		var aim := plant.position + Vector3.UP * 0.16
		if _can_reach_prop(aim) and (aim - camera.global_position).normalized().dot(-camera.global_basis.z) > 0.965:
			if plant.get_meta("mushroom", false):
				_spawn_loot(plant.position, {"mushroom": 1})
			_remove_plant(cell)
			_commit_inventory()
			return
	if hit.is_empty():
		mine_bar.hide()
		return
	var block: StaticBody3D = hit.collider
	var cell: Vector3i = block.get_meta("cell")
	if _gate_clearance(cell):
		_announce("Das Fundament des Windtors bleibt frei.")
		return
	var kind: int = block.get_meta("kind")
	var required := _hits_required(kind, tool)
	if required==0:
		mine_bar.hide()
		_announce("Für Stein und Erz brauchst du eine Steinaxt oder ein besseres Abbauwerkzeug.")
		return
	if kind==4 and block.has_meta("timber"):
		_chop_tree(block,cell,tool,hit)
		return
	# Twelve units preserve partial damage when switching hands or tools.
	var strikes := int(block_hits.get(cell, 0)) + int(12.0/required)
	block_hits[cell] = strikes
	var ratio := minf(float(strikes) / 12.0, 1.0)
	mine_bar.value = ratio
	mine_bar.visible = ratio < 1.0
	_impact_effect(hit.position, hit.normal, 2 if _is_iron(block) else kind,"",strikes>=12)
	if strikes >= 12:
		_break_block(cell, block, kind)
	else:
		_show_damage(block, clampi(ceili(ratio * 3.0), 1, 3), hit.normal)

func _chop_tree(block:StaticBody3D, cell:Vector3i, tool:String, hit:Dictionary):
	var strength:int=HAIN.RESISTANCE[block.get_meta("timber")]
	var damage:int=cut_wood.get(cell,0)+int(12.0/_hits_required(4,tool))
	mine_bar.value=minf(1.,float(damage)/strength)
	mine_bar.visible=damage<strength
	var contact:Vector3=hit.position
	var part:String=block.get_meta("timber")
	if part!="Bough" and absf(hit.normal.y)<.5:
		var radial:=Vector3(contact.x-cell.x,0,contact.z-cell.z).normalized()
		var inset:=float(cut_wood.get(cell,0))/strength
		contact=Vector3(cell)+radial*float(block.get_node("Visual").mesh.get_aabb().size.x)*.5*(1.-inset)
		contact.y+=clampf(hit.position.y-cell.y,-.12,.12)
	_impact_effect(contact,hit.normal,4,tool,damage>=strength)
	if damage>=strength:
		block.set_meta("harvest",1+_fell_supported(cell,hit.normal))
		_break_block(cell,block,4)
		return
	cut_wood[cell]=damage
	HAIN.cut(block,damage)
	var mesh:MeshInstance3D=block.get_node("Visual")
	if mesh.has_meta("kick"):mesh.get_meta("kick").kill()
	var kick=mesh.create_tween()
	mesh.set_meta("kick",kick)
	var rest=Vector3(0,mesh.position.y,0)
	kick.tween_property(mesh,"position",rest-Vector3(hit.normal.x,0,hit.normal.z)*.045,.04)
	kick.tween_property(mesh,"position",rest,.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

const STONE_BREAK=preload("res://stone_break.gd")
# Only load a damaged model once, when first struck.
const BREAK_TYPES={0:"Erde",1:"Grasblock",2:"Naturstein",6:"Steinbrick",10:"Steinbrick"}
var broken_meshes: Dictionary = {}
func _broken_mesh(kind:int, original:Mesh, stage:int, normal:Vector3) -> Mesh:
	var key:=kind*4+stage
	if broken_meshes.has(key): return broken_meshes[key]
	var path:="res://art/bruch_v8/%s_%d.glb" % [BREAK_TYPES[kind],stage]
	var packed:=load(path) as PackedScene
	if packed:
		var scene:=packed.instantiate()
		var nodes:=scene.find_children("*","MeshInstance3D",true,false)
		if scene is MeshInstance3D: nodes.push_front(scene)
		if not nodes.is_empty():
			var mesh:Mesh=nodes[0].mesh
			# Keep world-space pigment continuous across a hit. Only the core is new.
			mesh=mesh.duplicate()
			var skin:=material_cache[kind].duplicate() as ShaderMaterial
			skin.set_shader_parameter("fractured",true)
			mesh.surface_set_material(0,skin)
			if kind==6:
				var core:=StandardMaterial3D.new()
				core.albedo_color=COLORS[6].darkened(.45)
				mesh.surface_set_material(1,core)
			broken_meshes[key]=mesh
		scene.free()
	if broken_meshes.has(key): return broken_meshes[key]
	return STONE_BREAK.build(original,stage,normal)

func _show_damage(block: StaticBody3D, stage: int, normal: Vector3) -> void:
	# The struck mesh moves independently until the block breaks.
	var cell: Vector3i = block.get_meta("cell")
	if terrain_batches.membership.has(cell):
		terrain_batches.detach(cell)
		terrain_batches.flush(self)
	var visual: MeshInstance3D = block.get_node("Visual")
	var model := visual as Node3D
	var rock_kind:int=2 if block.get_meta("kind")==8 or _is_iron(block) else block.get_meta("kind")
	if rock_kind in BREAK_TYPES and visual.mesh!=null:
		var marker:=visual.get_node_or_null("Fracture")
		if marker==null:
			marker=Node.new()
			marker.name="Fracture"
			visual.add_child(marker)
			visual.set_meta("intact",visual.mesh)
			# The former flat shadow cap would black out the recessed pieces.
			terrain_shadows.update(self,cell,0,[])
			visual.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		visual.set_meta("impact",normal)
		visual.set_meta("stage",stage)
		visual.mesh=_broken_mesh(rock_kind,visual.get_meta("intact"),stage,normal)
	elif visual.mesh != null:
		var fracture := visual.get_node_or_null("Fracture") as MeshInstance3D
		if fracture == null:
			fracture = MeshInstance3D.new()
			fracture.name = "Fracture"
			fracture.mesh = visual.mesh
			fracture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			fracture.scale = Vector3.ONE * 1.008
			var shader := ShaderMaterial.new()
			shader.shader = FRACTURE
			fracture.material_override = shader
			visual.add_child(fracture)
		var shader := fracture.material_override as ShaderMaterial
		var shown := maxi(stage, int(fracture.get_meta("stage", 0)))
		fracture.set_meta("stage", shown)
		shader.set_shader_parameter("stage", float(shown))
		if fracture.has_meta("pulse"): fracture.get_meta("pulse").kill()
		shader.set_shader_parameter("pulse",1.0)
		var pulse:=fracture.create_tween()
		fracture.set_meta("pulse",pulse)
		pulse.tween_property(shader,"shader_parameter/pulse",0.0,.21)
	if model.has_meta("wobble"):
		var previous: Tween = model.get_meta("wobble")
		previous.kill()
		model.position = model.get_meta("rest_position")
	var origin := model.position
	model.set_meta("rest_position", origin)
	var wobble := model.create_tween()
	model.set_meta("wobble", wobble)
	wobble.tween_property(model, "position", origin - normal * 0.055, 0.055)
	wobble.tween_property(model, "position", origin, 0.17).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func _impact_effect(at: Vector3, normal: Vector3, kind: int, timber_tool:="", broken:=false) -> void:
	impact_sound.global_position = at
	impact_sound.pitch_scale = randf_range(1.2, 1.43) if kind in [2, 3, 6, 8] else randf_range(0.79, 0.98)
	impact_sound.play()
	var fragment_root := Node3D.new()
	add_child(fragment_root)
	fragment_root.global_position = at + normal * 0.06
	var gleam := kind in [3,8,9]
	if timber_tool!="":
		var axe_cut:=timber_tool=="stone_axe"
		_wood_burst(fragment_root,broken,axe_cut)
		for i in (23 if broken else 12):
			var wood:Color=[Color("#ffc873"),Color("#b4622b"),Color("#ffe1a1"),Color("#8d4327")][i%4]
			var flake=PROPS.box(fragment_root,Vector3(randf_range(.065,.175),.061 if i%3 else .027,.078),Vector3.ZERO,wood)
			flake.rotation=Vector3(randf(),randf(),randf())*TAU
			var travel=normal*randf_range(.13,.48)+Vector3(randf_range(-.48,.48),0,randf_range(-.48,.48))
			if axe_cut:
				travel*=1.57
				flake.scale*=1.22
			var arc=fragment_root.create_tween().set_parallel()
			var scatter:=Tween.TRANS_QUAD if axe_cut else Tween.TRANS_LINEAR
			arc.tween_property(flake,"position:x",travel.x,.43).set_trans(scatter).set_ease(Tween.EASE_OUT)
			arc.tween_property(flake,"position:z",travel.z,.43).set_trans(scatter).set_ease(Tween.EASE_OUT)
			arc.tween_property(flake,"rotation",flake.rotation+Vector3(3,5,1)*randf_range(.5,1.5),.43)
			arc.tween_property(flake,"position:y",randf_range(.08,.56 if axe_cut else .36),.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			arc.tween_property(flake,"position:y",-.5,.28).set_delay(.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			arc.tween_property(flake,"scale",Vector3.ZERO,.19).set_delay(.24)
		get_tree().create_timer(.46).timeout.connect(fragment_root.queue_free)
		return
	var tint:Color=Color("#5386bc") if kind==2 else COLORS[kind]
	var burst:=broken and kind in BREAK_TYPES
	for index in range(16 if burst else (12 if gleam or kind==2 else 5)):
		var chip := PROPS.box(fragment_root, Vector3(0.061, 0.043, 0.052), Vector3.ZERO, tint.lightened(randf_range(.04,.23)))
		if burst: chip.scale*=randf_range(.85,1.85)
		if gleam:
			var mat:=StandardMaterial3D.new()
			mat.emission_enabled=true
			mat.emission=_ore_tint(kind,fragment_root)
			mat.albedo_color=mat.emission
			mat.emission_energy_multiplier=1.35
			chip.material_override=mat
		chip.rotation = Vector3(randf(), randf(), randf()) * TAU
		var end := normal * randf_range(0.18, 0.42) + Vector3(randf_range(-0.32, 0.32), randf_range(0.12, 0.37), randf_range(-0.25, 0.25))
		var anim := create_tween()
		anim.tween_property(chip, "position", end, 0.13)
		anim.tween_property(chip, "position:y", end.y - 0.34, 0.19)
		anim.parallel().tween_property(chip, "scale", Vector3.ZERO, 0.19)
	get_tree().create_timer(0.35).timeout.connect(fragment_root.queue_free)

func _block_item(_block:StaticBody3D,kind:int) -> String:
	return "plank" if kind==4 else CRAFT.BLOCKS[kind]

func _break_block(cell: Vector3i, block: StaticBody3D, kind: int) -> void:
	var item:=_block_item(block,kind)
	var harvest:int=block.get_meta("harvest",0)
	_remove_plant(cell)
	block_hits.erase(cell)
	cut_wood.erase(cell)
	blocks.erase(cell)
	remove_child(block)
	block.queue_free()
	if harvest>0:
		_scatter_planks(cell,harvest)
	elif kind != 5:
		_drop_block(cell,item)
	_refresh_neighbors(cell)
	_update_beacon()
	_commit_inventory()

func _drop_block(cell: Vector3i, item: String) -> void:
	# Credit the item in the same save as the removed cell. The flight is purely visual.
	_gain(item,1)
	if item in ["stone","fragment","ore"]:
		_fly_pickup(Vector3(cell),item)
	else:
		_fly_item(Vector3(cell),item)

var stone_pickup_mesh:ArrayMesh
func _fly_pickup(origin:Vector3,item:String) -> void:
	if item=="stone" and stone_pickup_mesh==null:
		var mat:=material_cache[2].duplicate() as ShaderMaterial
		mat.set_shader_parameter("stone_pickup",true)
		stone_pickup_mesh=VOXEL_MESH.build(SIDES,mat,Vector3.ONE,.051,6)
	var drop:Node3D
	if item in ["fragment","ore"]:
		drop=TOOLS[item].instantiate()
	else:
		var cube:=MeshInstance3D.new()
		cube.mesh=stone_pickup_mesh
		cube.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		drop=cube
	add_child(drop)
	drop.position=origin
	drop.scale=Vector3.ONE*.32
	var landing:=get_viewport().get_visible_rect().size
	var slot:=equipped.find(item)
	landing.x=landing.x*.5-283+slot*62 if slot>=0 else landing.x*.5-344
	landing.y-=81
	var peak:=origin+origin.direction_to(camera.global_position)*.72+Vector3.UP*.29
	var arc:=drop.create_tween()
	arc.tween_method(func(t:float):
		var to_pack:=smoothstep(.29,1.,t)
		var size:=lerpf(.32,.68,smoothstep(0.,.25,t))
		drop.scale=Vector3.ONE*lerpf(size,.008,to_pack)
		if item in ["fragment","ore"]:
			drop.global_basis=camera.global_basis*Basis.from_euler(Vector3(.28,.65*t-.4,-.12))*drop.scale.x
		else:
			drop.rotation=Vector3(.42*t,1.54*t,-.31*t)
		var rise:=origin.lerp(peak,smoothstep(0.,.35,t))
		drop.position=rise.lerp(camera.project_position(landing,.45),to_pack)
	,.0,1.,.57)
	arc.tween_callback(drop.queue_free)

func _fly_item(origin:Vector3,item:String) -> void:
	var icon:=TextureRect.new()
	icon.texture=CRAFT.icon(item)
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.size=Vector2.ONE*58
	icon.pivot_offset=icon.size*.5
	icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hotbar.get_parent().add_child(icon)
	var screen:=get_viewport().get_visible_rect().size
	var start:=screen*.5 if camera.is_position_behind(origin) else camera.unproject_position(origin)
	var slot:=equipped.find(item)
	var end:=Vector2(screen.x*.5-283+slot*62 if slot>=0 else screen.x*.5-344,screen.y-81)
	var arc:=icon.create_tween()
	arc.tween_method(func(t:float):
		icon.position=start.lerp(end,t*t)+Vector2(65,-112)*sin(PI*t)-icon.pivot_offset
		icon.rotation=-.37*sin(t*PI)
		icon.scale=Vector2.ONE*(.6+.6*sin(PI*t)-.31*t)
	,0.0,1.0,.52)
	arc.tween_callback(icon.queue_free)

func _refresh_neighbors(cell: Vector3i) -> void:
	if cell.y == -1 and Vector2(cell.x,cell.z).distance_to(STARTER.POOL) < 7.0:
		reef.update_shore(blocks)
	_refresh_block(cell)
	for side in SIDES:
		_refresh_block(cell + side)

	# The contact shading of the four lower neighbours depends on this cell.
	if absi(cell.x)<36 and absi(cell.z)<31:
		for direction in GROUND_SIDES:
			var lower:Vector3i=cell+direction+Vector3i.DOWN
			if blocks.has(lower) and blocks[lower].get_meta("kind") in [0,1]:
				_refresh_block(lower)
	if live_window!=null and cell.x>100:live_window.changed(cell)

func _remove_plant(cell: Vector3i) -> void:
	if plants.has(cell):
		plants[cell].queue_free()
		plants.erase(cell)
		cleared_plants.append(cell)

func _can_reach_station(cell: Vector3i, target: Vector3) -> bool:
	if _can_reach_prop(target):
		return true
	var hit := get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_basis.z * 3.0, 3))
	return not hit.is_empty() and hit.collider.get_parent() == station_nodes[cell]

func _attack_animal(tool: String) -> bool:
	var origin := camera.global_position
	var forward := -camera.global_basis.z
	var hit := _target()
	var reach := minf(2.75, origin.distance_to(hit.position)) if not hit.is_empty() else 2.75
	var victim := -1
	for index in range(chickens.size()):
		if index in defeated:
			continue
		var bird: Node3D = chickens[index].bird
		if not bird.visible:
			continue
		var offset := bird.position + Vector3.UP * (.53 if chickens[index].get("sheep",false) else .42) - origin
		var depth := offset.dot(forward)
		if depth > 0.15 and depth < reach and (offset - forward * depth).length() < 0.43:
			victim = index
			reach = depth
	if victim < 0:
		return false
	return _harm_animal(victim,CRAFT.DAMAGE.get(tool,CRAFT.TOOL_DAMAGE.get(tool,2)))

func _arrow_hit(start: Vector3, stop: Vector3, damage: int) -> bool:
	var best := INF
	var victim := -1
	for i in chickens.size():
		var bird: Node3D = chickens[i].bird
		if i in defeated or not bird.visible:
			continue
		var center := bird.global_position + Vector3.UP*(.53 if chickens[i].get("sheep",false) else .42)
		var distance := archery.contact(start,stop,center,.42)
		if distance<best:
			best=distance
			victim=i
	return victim>=0 and _harm_animal(victim,damage)

func _harm_animal(victim: int, damage: int) -> bool:
	var hare: bool = chickens[victim].get("hare", false)
	var sheep: bool = chickens[victim].get("sheep",false)
	var maximum := 7 if sheep else (4 if hare else 5)
	var remaining: int = blades.get(victim, maximum) - damage
	blades[victim] = remaining
	var bird: Node3D = chickens[victim].bird
	var tween := create_tween()
	if remaining <= 0:
		defeated.append(victim)
		var drop: Vector3 = bird.position
		var items := {"raw": 2} if sheep else ({"raw": 1} if hare else {"raw": 1, "feather": 2})
		tween.tween_property(bird, "rotation:z", 1.45, 0.22)
		tween.tween_property(bird, "scale", Vector3.ZERO, 0.18)
		tween.tween_callback(bird.hide)
		_spawn_loot(drop, items)
		_commit_inventory()
	else:
		tween.tween_property(bird, "rotation:z", -0.24, 0.08)
		tween.tween_property(bird, "rotation:z", 0.0, 0.18)
		_announce("%s  %d/%d" % ["Schaf" if sheep else ("Hase" if hare else "Huhn"), remaining, maximum])
	return true

func _spawn_loot(at: Vector3, items: Dictionary) -> void:
	loot.append({"position": at, "items": items})
	_make_loot(at, items)

func _make_loot(at: Vector3, items: Dictionary) -> void:
	var node := DROP.new()
	node.items = items
	node.position = at
	add_child(node)
	loot_nodes.append(node)

func _make_bag(at: Vector3) -> void:
	var bag := Node3D.new()
	add_child(bag)
	bag.position = at
	PROPS.box(bag, Vector3(0.34, 0.39, 0.25), Vector3.UP * 0.20, Color("#aa6944"))
	PROPS.box(bag, Vector3(0.37, 0.13, 0.29), Vector3.UP * 0.39, Color("#d18e5e"))
	PROPS.box(bag, Vector3(0.10, 0.13, 0.04), Vector3(0, 0.28, 0.14), Color("#e9c17b"))
	bag_nodes.append(bag)

func _die(void_fall: bool) -> void:
	archery.clear()
	var at := _respawn_position() - Vector3.UP * 1.5 if void_fall else player.position - Vector3.UP * 0.83
	var items := {}
	for item in CRAFT.LABELS:
		var count := _count(item)
		if count > 0:
			items[item] = count
			_gain(item, -count)
	if not items.is_empty():
		bags.append({"position": at, "items": items})
		_make_bag(at)
	health = 0
	dead = true
	_commit_inventory()
	_death_panel()

func _death_panel() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	panel = UI.overlay(self, Color("#291923dd"))
	var card := UI.card(panel)
	FIELD.set_frame(card.get_parent(), "folio")
	card.custom_minimum_size.x = 510
	FIELD.display(UI.title(card, "Du bist gestorben", 36))
	UI.title(card, "Mit E kannst du deine Sachen am Rucksack zurückholen.", 16)
	FIELD.apply_button(UI.button(card, "Auf der Insel respawnen", _revive), "action")
	FIELD.apply_button(UI.button(card, "Zum Hauptmenü", _leave))

func _revive() -> void:
	health = MAX_HEALTH
	energy = STAMINA_MAX
	dead = false
	player.position = _respawn_position()
	player.velocity = Vector3.ZERO
	fall_start = player.position.y
	_close_panel()
	_commit_inventory()

func _restore_bag(index: int) -> void:
	for item in bags[index].items:
		_gain(item, bags[index].items[item])
	bags.remove_at(index)
	bag_nodes[index].queue_free()
	bag_nodes.remove_at(index)
	_announce("Rucksack zurückgeholt.")
	_commit_inventory()

func _bird_can_walk(cell: Vector3i) -> bool:
	return not stations.has(cell + Vector3i.UP) and super._bird_can_walk(cell)

func _bird_defeated(index: int) -> bool:
	return index in defeated

# Shared soft-edged motes behind the hard chips. The burst owns no inventory state.
var sawdust: SphereMesh
func _wood_burst(host:Node3D, broken:bool, axe_cut:bool):
	if sawdust == null:
		sawdust=SphereMesh.new()
		sawdust.radial_segments=8
		sawdust.rings=4
		var mat=StandardMaterial3D.new()
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color=Color(.72,.41,.22,.34)
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.distance_fade_mode=BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
		mat.distance_fade_min_distance=.28
		mat.distance_fade_max_distance=.8
		sawdust.material=mat
	var diameter:=.82 if broken else .42
	if axe_cut:diameter*=1.7
	for i in (7 if broken else 3):
		var mote=MeshInstance3D.new()
		mote.mesh=sawdust
		mote.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		host.add_child(mote)
		mote.scale=Vector3.ONE*.08
		var drift=Vector3(randf_range(-.3,.3),randf_range(.05,.34),randf_range(-.23,.23))
		var puff=host.create_tween().set_parallel()
		puff.tween_property(mote,"position",drift,.41).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		puff.tween_property(mote,"scale",Vector3.ONE*diameter,.32).set_trans(Tween.TRANS_QUAD if axe_cut else Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
		puff.tween_property(mote,"transparency",1.,.29).set_delay(.09)
	if not broken:return
	var snap=AudioStreamPlayer3D.new()
	host.add_child(snap)
	snap.stream=preload("res://art/timber_snap.wav")
	snap.unit_size=2.5
	snap.pitch_scale=randf_range(.94,1.08)
	snap.play()
	for i in 3:
		var shard=PROPS.box(host,Vector3(.21+.047*i,.068,.095),Vector3.ZERO,Color("#e9a653"))
		shard.rotation=Vector3(.3,i*2.,.35)
		var pop=host.create_tween().set_parallel()
		pop.tween_property(shard,"position:x",(i-1)*.47,.41)
		pop.tween_property(shard,"position:z",randf_range(-.24,.24),.41)
		pop.tween_property(shard,"rotation:z",2.6+i,.41)
		pop.tween_property(shard,"scale",Vector3.ZERO,.15).set_delay(.26)
		pop.tween_method(func(t:float):shard.position.y=2.*t*(1.-t),0.,1.,.41)

# Only home-grown timber calls this. Rebuild the original links on load so a
# partial cut from an older save can still clear the crown above a missing log.
func _fell_supported(cut:Vector3i, normal:Vector3) -> int:
	if not tree_supports.has(cut): return 0
	# Leave reachable trunk sections overhead. Release the crown before it
	# exceeds the player's reach, even if the player started at the foot.
	var trunk=is_same(tree_shapes.get(cut),0)
	var height:=1
	while is_same(tree_shapes.get(cut-Vector3i.UP*height),0):height+=1
	var keep_upper:bool=trunk and height<4 and blocks.has(cut+Vector3i.UP)
	var children := {}
	for p:Vector3i in tree_supports:
		var parent_cell:Vector3i=tree_supports[p]
		if not children.has(parent_cell): children[parent_cell]=[]
		children[parent_cell].append(p)
	var pending:Array=[cut]
	var seen:Dictionary={cut:true}
	var removed:Array[Vector3i]=[]
	var extra:=0
	var pivot:=Node3D.new()
	pivot.position=Vector3(cut)
	add_child(pivot)
	var tilt:=Vector3.UP.cross(-normal)
	if tilt.length_squared()<.01:
		tilt=Vector3.UP.cross(Vector3(cut)-player.position)
	if tilt.length_squared()<.01: tilt=Vector3.RIGHT
	tilt=tilt.normalized()
	var fall:=pivot.create_tween().set_parallel()
	while not pending.is_empty():
		var parent:Vector3i=pending.pop_back()
		for p:Vector3i in children.get(parent,[]):
			if keep_upper and parent==cut and p==cut+Vector3i.UP:continue
			if seen.has(p):continue
			seen[p]=true
			pending.append(p)
			if not blocks.get(p) is StaticBody3D:continue
			var body:StaticBody3D=blocks[p]
			var leaf:bool=tree_shapes.get(p) is String or tree_shapes.get(p) is Transform3D
			if body.get_meta("placed",false) or body.get_meta("kind")!=(5 if leaf else 4):continue
			var part:MeshInstance3D=body.get_node("Visual")
			if part.mesh!=null:
				if part.has_meta("kick"):part.get_meta("kick").kill()
				part.reparent(pivot,true)
				var delay:=.12+.04*maxi(0,p.y-cut.y)
				var drift:=Vector3.DOWN*(1.15 if leaf else .55)
				if leaf:
					drift+=Vector3(randf_range(-.6,.6),0,randf_range(-.6,.6))
					fall.tween_property(part,"rotation:z",part.rotation.z+randf_range(-1.,1.),.49).set_delay(delay)
				fall.tween_property(part,"position",part.position+drift,.5).set_delay(delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				fall.tween_property(part,"scale",Vector3.ZERO,.32).set_delay(delay+.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			if not leaf:extra+=1
			_remove_plant(p)
			block_hits.erase(p)
			cut_wood.erase(p)
			blocks.erase(p)
			remove_child(body)
			body.queue_free()
			removed.append(p)
	# No physics or loot in the transient meshes. The caller saves the cut once.
	fall.tween_method(func(angle:float):pivot.basis=Basis(tilt,angle),0.,.48,.98).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.chain().tween_callback(pivot.queue_free)
	for p in removed:_refresh_neighbors(p)
	return extra

func _scatter_planks(cell:Vector3i,amount:int) -> void:
	# Choose exposed landings, using the same saved loot entries as other finds.
	var spots:Array[Vector3]=[]
	var away:=Vector3(cell)-player.position
	var front:=Vector3i(signi(roundi(-away.x)),0,0) if absf(away.x)>absf(away.z) else Vector3i(0,0,signi(roundi(-away.z)))
	if front==Vector3i.ZERO:front=Vector3i.BACK
	var side:=Vector3i(front.z,0,-front.x)
	for offset in [front+side,front-side,-front+side,-front-side,front,side,-side,-front,Vector3i.ZERO]:
		var p:Vector3i=cell+offset
		if blocks.has(p) or stations.has(p):continue
		while p.y>=-12 and not blocks.has(p):p+=Vector3i.DOWN
		if p.y< -12 or stations.has(p+Vector3i.UP):continue
		var support:Object=blocks[p]
		if support.get_meta("kind")==5:continue
		var at:=Vector3(p)+Vector3.UP*.5
		spots.append(at)
		if spots.size()>=mini(amount,4):break
	if spots.is_empty():
		_gain("plank",amount)
		_fly_item(Vector3(cell),"plank")
		return
	var left:=amount
	for i in spots.size():
		var quantity:=ceili(float(left)/(spots.size()-i))
		left-=quantity
		var at:=spots[i]
		var existing:=loot.find_custom(func(d):return d.position==at and d.items.size()==1 and d.items.has("plank"))
		if existing>=0:
			loot[existing].items.plank+=quantity
			continue
		_spawn_loot(at,{"plank":quantity})
		var node:Node3D=loot_nodes.back()
		var origin:=Vector3(cell)+Vector3.UP*.18
		var arc:=node.create_tween()
		arc.tween_method(func(t:float):node.position=origin.lerp(at,t*t)+Vector3.UP*sin(t*PI)*.44,0.,1.,.46+.045*i)
	_announce("Bretter · Zum Einsammeln darüberlaufen")

var pickup_delay:=0.0
func _gather_planks(delta:float) -> void:
	if loot.is_empty():return
	pickup_delay-=delta
	if pickup_delay>0:return
	pickup_delay=.12
	var total:=0
	var source:=Vector3.ZERO
	for i in range(loot.size()-1,-1,-1):
		var entry:Dictionary=loot[i]
		var node:=loot_nodes[i]
		if not is_instance_valid(node) or entry.items.size()!=1 or not entry.items.has("plank"):continue
		if node.get("clock")<.75:continue
		var at:Vector3=entry.position+Vector3.UP*.32
		if player.position.distance_squared_to(at)>2.56:continue
		var ray:=PhysicsRayQueryParameters3D.create(player.position,at,1,[player.get_rid()])
		if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():continue
		total+=int(entry.items.plank)
		source=at
		loot.remove_at(i)
		loot_nodes.remove_at(i)
		node.queue_free()
	if total>0:
		_gain("plank",total)
		_fly_item(source,"plank")
		_announce("Bretter  +%d"%total)
		_update_beacon()
		_commit_inventory()
