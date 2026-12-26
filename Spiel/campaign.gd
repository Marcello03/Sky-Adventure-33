extends "res://survival.gd"

const REALMS := preload("res://realms.gd")
const WOODLAND=preload("res://lightwood.gd")
var woodland:=false
var trail_stage:=""
var heading:=-1
var grove_returns:=0
var provision_delay:=0.0
var region := -1
var regional_materials := {}
const D := preload("res://districts.gd")
const VAULT := preload("res://vault_art.gd")
const HUNTER=preload("res://grove_hunter.gd")
var hunt_grid:=AStarGrid2D.new()
var pack_delay:=0.0
var hurt_delay:=0.0
var scan_delay:=0.0

func _scan_ground() -> void:
	for x in range(117,148):
		for z in range(-16,18):
			var p:=Vector3i(x,0,z)
			var solid:=not blocks.has(p) or blocks.has(p+Vector3i.UP) or blocks.has(p+Vector3i.UP*2) or stations.has(p+Vector3i.UP)
			hunt_grid.set_point_solid(Vector2i(x,z),solid)
	scan_delay=.4

const FOE := preload("res://encounter.gd")
const REPAIR := {"plank":8, "stone":4, "ingot":2}
const GUILDS := [
	{"title":"Abenteuergilde","quest":"Besiege einen Wächter auf einer Abenteuerinsel.","goal":1,"reward":38,"shop":{"keystone":[1,16],"torch":[5,5],"cooked":[2,6],"feather":[4,4]}},
	{"title":"Baugilde","quest":"Platziere acht Baublöcke auf deiner Insel.","goal":8,"reward":24,"shop":{"brick":[12,6],"turquoise":[10,8],"amber":[10,8],"coral":[10,8]}},
	{"title":"Kämpfergilde","quest":"Besiege vier Gegner auf Abenteuerinseln.","goal":4,"reward":30,"shop":{"stone_sword":[1,10],"iron_sword":[1,24],"armor":[1,28]}}
]
var vault: Node3D
var ship_repaired := false
var stats := [0,0,0]
var accepted := [false,false,false]
var claimed := [false,false,false]
const SUN=preload("res://sun_court.gd")
var sun_court
var grove_edits:Dictionary={}
var venture_seed := 0
var venture_health := {}
var venture_actors: Node3D
var salvage_chest: Node3D
var storage := {
	"home":{"plank":12,"sharp":3,"gold":4},
	"venture":{}
}
var gold_caption := Label.new()
var atmosphere: Environment
var displayed_chest: Node3D
var bench_seeded := false

func _portal_at()->Vector3:
	return TWIN.GATE if twin_layout else D.PORTAL

func _forge_at()->Vector3:
	return TWIN.FORGE if twin_layout else D.FORGE

func _ready() -> void:
	save_path = save_path.replace("voyage-slot-", "chronicle-slot-")
	var first_view:=not FileAccess.file_exists(save_path)
	shore_start=first_view
	beach_layout=first_view
	gallery=first_view
	twin_layout=first_view
	vault=VAULT.new()
	add_child(vault)
	super._ready()
	if load_failed:
		for unused in [gold_caption]:
			unused.free()
		return
	for child in get_children():
		if child is WorldEnvironment:
			atmosphere=child.environment
	vault.build(twin_layout)
	if twin_layout:vault.court(blocks)
	elif gallery:vault.gallery(blocks)
	vault.repair_visual(ship_repaired)
	reef.make_gate(_portal_at())
	_sync_gate()
	if first_view:
		_travel(STARTER.BEACH)
		player.rotation.y=0.
		camera.rotation.x=-.32
	elif shore_start and player.position.z>18.5:
		player.rotation.y=0.
		camera.rotation.x=-.32 if _count("sharp")==0 else 0.
	if not bench_seeded:
		bench_seeded=true
		var cell := Vector3i(-2,1,7)
		if blocks.has(cell-Vector3i.UP) and not _cell_occupied(cell):
			stations[cell]="bench"
			_add_station_visual(cell,"bench")
	# Persist once after seeding the bench, before materializing an expedition.
	_save_island()
	if venture_seed != 0:
		_materialize_encounters()
		if woodland:live_window.prime(player.position)
	_update_beacon()

func _physics_process(delta: float) -> void:
	if live_window!=null:
		live_window.follow(player.position)
		live_window.tick()
		var in_sun=player.position.x>=228 and absf(player.position.z-12)<15 and live_window.available(Vector3(242,0,12))
		if in_sun and sun_court==null:
			sun_court=SUN.new()
			sun_court.game=self
			add_child(sun_court)
			player.collision_mask|=16
		elif not in_sun and sun_court!=null:
			_leave_sun()
		for actor in venture_actors.get_children():
			var awake=live_window.available(actor.position)
			actor.visible=awake and (actor==salvage_chest or actor.hp>0 or actor.rig.scale.x>.01)
			actor.process_mode=Node.PROCESS_MODE_INHERIT if awake else Node.PROCESS_MODE_DISABLED
		if not live_window.ready_at(player.position):return
	# Only help on the two exposed steps of the introductory bank. Normal
	# capsule motion handles headroom, horizontal collision and landing.
	if shore_start and not dead and not is_instance_valid(panel) and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		var at:=player.position
		if player.is_on_floor() and player.is_on_wall() and absf(at.x+5.)<.23 and at.z>17.6 and at.z<19. and at.y<.6 and not blocks.has(STARTER.LEDGE) and Input.is_physical_key_pressed(KEY_W) and -player.basis.z.z<-.75:
			player.velocity.y=6.5
	super._physics_process(delta)
	if shore_start and venture_seed==0 and not dead:
		var step:=_shore_step()
		if step!=last_shore_step:
			last_shore_step=step
			_update_beacon()
	if gallery and not first_iron and not shore_start and not dead:
		var next_hint:=_gallery_goal()
		if next_hint!=gallery_hint:
			gallery_hint=next_hint
			_update_beacon()
	if woodland and not dead and not is_instance_valid(panel):
		provision_delay=maxf(0,provision_delay-delta)
		pack_delay=maxf(0,pack_delay-delta)
		hurt_delay=maxf(0,hurt_delay-delta)
		scan_delay-=delta
		if scan_delay<=0: _scan_ground()
	if is_instance_valid(atmosphere):
		if woodland and _stage()!=trail_stage:
			_update_hud()
		elif woodland and heading!=_heading():
			_update_beacon()
		var below := player.position.y < -2.3 and player.position.x < 37.0
		var speed := minf(1.0,delta*3.8)
		atmosphere.ambient_light_energy=lerpf(atmosphere.ambient_light_energy,.19 if below else DAYLIGHT_FILL,speed)
		atmosphere.fog_density=lerpf(atmosphere.fog_density,.0038 if below else DAYLIGHT_FOG,speed)

func _cell_occupied(cell: Vector3i) -> bool:
	if woodland and SUN.reserved(cell):return true
	if super._cell_occupied(cell):
		return true
	if not is_instance_valid(venture_actors):
		return false
	for actor in venture_actors.get_children():
		if actor==salvage_chest or actor.hp>0:
			var offset: Vector3 = Vector3(cell) - actor.position
			if absf(offset.x)<.94 and absf(offset.z)<.94 and offset.y>-.45 and offset.y<2.55:
				return true
	return false

func _add_station_visual(cell: Vector3i, item: String) -> void:
	super._add_station_visual(cell,item)
	if item not in ["furnace","anvil"]:
		return
	var node: Node3D = station_nodes[cell]
	for child in node.get_children():
		if child is MeshInstance3D:
			node.remove_child(child)
			child.queue_free()
	vault.station(node,item)

func _occludes_face(cell: Vector3i) -> bool:
	if not blocks.has(cell):
		return false
	var block: Object = blocks[cell]
	var kind: int = block.get_meta("kind")
	# A salvage pile is smaller than its cell. Keep all adjacent faces,
	# including the walkable ground under both bundles.
	if kind == 4 and beach_layout and cell in STARTER.TIMBERS and not block.get_meta("placed",false):
		return false
	return kind != 5 and (kind != 4 or block.get_meta("placed",false) or not tree_shapes.has(cell))

func _store_extra(data: ConfigFile) -> void:
	super._store_extra(data)
	if woodland:
		data.set_value("grove","revision",1)
		data.set_value("grove","edits",grove_edits)
	for key in ["gallery","first_iron","shore_start","ship_repaired","stats","accepted","claimed","venture_seed","region","venture_health","storage","bench_seeded","woodland","grove_returns"]:
		data.set_value("campaign",key,get(key))

func _read_extra(data: ConfigFile) -> void:
	super._read_extra(data)
	for key in ["gallery","first_iron","shore_start","ship_repaired","stats","accepted","claimed","venture_seed","region","venture_health","storage","bench_seeded","woodland","grove_returns"]:
		set(key,data.get_value("campaign",key,get(key)))
	for stack in storage.values():
		_migrate_materials(stack)
	if woodland:
		grove_edits=data.get_value("grove","edits",{})
	elif venture_seed!=0:
		_terrain()

func _sync_gate() -> void:
	# Show readiness while the player can still see the arch before travelling.
	if is_instance_valid(reef):
		reef.set_gate(venture_seed != 0 or REALMS.KEYS.any(func(k): return _count(k)>0))

func _gain(item: String, amount: int) -> void:
	super._gain(item,amount)
	if item in REALMS.KEYS:
		_sync_gate()
	if item in ["gold","armor"]:
		for index in range(equipped.size()):
			if equipped[index]==item:
				equipped[index]=""

func _remaining_stacks() -> int:
	var total:=0
	for amount in storage.venture.values():
		if amount>0:total+=1
	return total

func _stage() -> String:
	if player.position.x>=235:return "sun"
	if player.position.x>=150:return "east"
	if player.position.x>=139 and player.position.z>7:return "bridge"
	if venture_health.get("0",15)==0:
		return "loot" if _remaining_stacks()>0 else "home"
	if player.position.z>7: return "fork"
	if player.position.x<126: return "mine"
	if player.position.z> -5: return "gate"
	return "court"

func _blade_ready() -> bool:
	return CRAFT.DAMAGE.keys().any(func(item): return _count(item)>0)

var last_shore_step:=-1
var gallery:=false
var first_iron:=false
var gallery_hint:=""

func _has_mining_upgrade() -> bool:
	return CRAFT.MINING.keys().any(func(k): return k!="sharp" and _count(k)>0)

func _gallery_goal() -> String:
	if not gallery or first_iron or shore_start or venture_seed!=0 or player.position.x>=35 or ship_repaired:return ""
	if not _has_mining_upgrade() and not (player.position.y<0 and _count("sharp")>0):return ""
	var at:=player.position
	if twin_layout:
		if at.y< -5:return "Eisen liegt neben beiden Treppen. Die grünen Adern hinter dem Portal enthalten Fragmente."
		if at.z> -5:return "Geh über die Wiese zur Ruine mit den zwei Türmen."
		if at.z> -11:return "Betritt den Hof. Beide Torbögen führen in denselben Keller."
		if at.z> -14.5:return "Grabe die Erde in der Mitte des Durchgangs weg."
		return "Folge den Lichtpilzen hinab zur Portalhalle."
	if at.z>0 or at.x< -2:return "Folge dem Steinweg zur Burg. Vor dem Tor rechts zu den blauen Pilzen."
	if at.x<5 or absf(at.z+3)>3 and at.y>0:return "Suche den Torbogen mit der goldenen Raute rechts vor der Burg."
	if at.x<10 and at.y> -2:
		for y in [0,-1]:
			if blocks.has(Vector3i(9,y,-3)):
				return "Linksklick halten  ·  Räume die Erde in der Mitte des Bogens weg."
	if at.x<14 and at.y> -6:return "Folge den leuchtenden Pilzen die Treppe hinab."
	if _in_hand(LEFT) not in CRAFT.MINING and _in_hand(RIGHT) not in CRAFT.MINING:
		return "Wähle dein Abbauwerkzeug in der Leiste. Eisen schimmert silbern."
	return "Baue eine silberne Eisenader am Fuss der Treppe ab."

func _break_block(cell:Vector3i, block:StaticBody3D, kind:int) -> void:
	var found:bool=gallery and not first_iron and kind==3 and cell.y<0 and ((twin_layout and absi(cell.x)<=9 and cell.z in range(-27,-19)) or (not twin_layout and cell.x in range(12,24) and cell.z in range(-13,0))) and not block.get_meta("placed",false)
	if found:first_iron=true
	super._break_block(cell,block,kind)
	if found:
		_play_confirmation()
		_announce("Erstes Eisen aus dem Burgkeller  ·  Erz im Rucksack")


func _shore_step() -> int:
	if _near(D.DOCK,3.25):return 4
	if player.position.y>.95 and player.position.z<18.:return 3
	if not blocks.has(STARTER.LEDGE):return 2
	if sharp_nodes.has(SHARP_STONES.size()-1) and _count("sharp")==0:return 0
	return 1

func _first_steps() -> String:
	if not _has_mining_upgrade() and not first_iron:
		if _count("sharp")==0:return "E  ·  Sammle einen scharfkantigen Stein am Boden."
		if _count("plank")>0:return "Esc  ·  Steinaxt aus 1 Brett und 1 scharfkantigen Stein."
		return "Gewinne mit dem scharfkantigen Stein ein Brett am Baum oder Wrack."
	if not _blade_ready():
		if _count("plank")==0: return "Schlage mit der Steinaxt ein Brett aus einem Baum."
		return "Steinschwert an der Werkbank  ·  1 Brett und %d/2 Stein."%mini(2,_count("stone"))
	if _count("keystone")>0: return "Waldschlüssel bereit. Am Tiefentor E drücken."
	if twin_layout and _count("fragment")<3:return "Burgkeller · Grüne Adern hinter dem Portal. Fragmente %d/3."%_count("fragment")
	if _count("fragment")<3: return "Rechts vor der Burg hinabsteigen. Türkise Fragmente %d/3."%_count("fragment")
	if twin_layout:return "Am Ofen links vom Portal 3 Fragmente zum Waldschlüssel formen."
	return "In der Grotte an der Schmiede 3 Fragmente zum Waldschlüssel formen."

func _heading() -> int:
	return posmod(roundi(-player.rotation.y*4.0/PI),8)

func _update_beacon() -> void:
	if woodland and player.position.x>100:
		trail_stage=_stage()
		var goal:String={
			"bridge":"Folge den Laternen über den Steg zum Sonnenhof.",
			"east":"Hinter dem zweiten Steg wartet der Sonnenhof.",
			"sun":"Sonnenhof erreicht. Zur Burg geht es über beide Stege zurück.",
			"fork":"Burg im Norden · Mine im Westen · Sonnenhof im Osten.",
			"mine":"Grünes Hainstahlerz abbauen. Am Ende rechts zum Hof.",
			"gate":"Hinter den Mauern vor Pfeilen schützen. Beim Sprung ausweichen.",
			"court":"Dornfang besiegen. Bei Wurzeln zwei Blöcke zur Seite gehen.",
			"loot":"Westlich vom Tor die Burgtruhe mit E plündern.",
			"home":"Mit R heimkehren. Lose Beute vorher mit E sammeln."
		}[trail_stage]
		if trail_stage=="sun" and sun_court!=null:goal=sun_court.goal()
		if venture_health.has("sun_loot"):
			if trail_stage in ["east","bridge"]:
				goal="Zurück nach Westen über die Stege zur Wachtburg."
			elif trail_stage=="fork":
				goal="Sonnenhof geschafft. Durch das Nordtor zu Dornfang."
		var site:="Oststeg" if trail_stage in ["bridge","east"] else ("Sonnenhof" if trail_stage=="sun" else "Wachtburg")
		heading=_heading()
		var compass=["N","NO","O","SO","S","SW","W","NW"]
		objective.text="Lichtwald  ·  "+site+"  ·  Blick "+compass[heading]+"\n"+goal
		return
	if shore_start and venture_seed==0 and player.position.x<40:
		objective.text="Die Bruchlandung\n"+[
			"E  ·  Hebe den scharfkantigen Stein vor dir auf.",
			"Blick hoch zum Grasrand  ·  Erde mit Linksklick lösen.",
			"W  ·  Lauf durch die Öffnung zum Wrack.",
			"Folge der Rauchfahne zum Luftschiff.",
			"E  ·  Untersuche das beschädigte Luftschiff."
		][_shore_step()]
		return
	var goal_text:=_gallery_goal()
	if not goal_text.is_empty():
		objective.text="Im Burgkeller  ·  Eisenerz 0/1\n"+goal_text
		return
	if venture_seed==0 and player.position.x<40 and _count("grove_bar")>=2 and _count("grove_blade")==0:
		objective.text="Hainstahlklinge  ·  2 Hainstahl und 1 Brett\n"+("An der Schlüsselsteinschmiede oder am Amboss mit E schmieden." if _count("plank") else "Gewinne ein Brett aus einem Baum.")
		return
	if grove_returns==0 and player.position.x<40 and stats[0]==0 and not ship_repaired:
		objective.text="Erster Waldschlüssel\n"+_first_steps()
		return
	if player.position.x>100.0 and region>=0:
		var goal:String = "Öffne die Truhe" if int(venture_health.get("0",1))<=0 else "Besiege "+REALMS.BOSSES[region]
		objective.text=REALMS.TITLES[region]+"   ·   "+REALMS.SITES[region]+"\n"+goal+". Heimkehr mit R."
	elif player.position.x>100.0:
		objective.text="Portalexpedition\nFinde die Ruine und besiege den Kupferwächter. Heimkehr mit R."
	elif player.position.x>41.0:
		objective.text="Himmelswerft\nAufträge und Handel bei den drei Gilden. Am Flugdeck geht es zurück."
	elif not ship_repaired:
		objective.text="Erste Reise\nRepariere das Luftschiff mit 8 Brettern, 4 Stein und 2 Eisenbarren."
		if not _has_mining_upgrade():
			objective.text="Erste Reise\nE zum Sammeln. Steinaxt aus 1 Brett und 1 scharfkantigen Stein."
	else:
		objective.text="Tiefentor\nBeide Tore im Burghof führen hinab. 3 Fragmente für den Wald." if twin_layout else "Tiefentor\nRechts vor der Burg führt die Treppe zur Schmiede. 3 Fragmente für den Wald."

func _unhandled_input(event: InputEvent) -> void:
	# Optional shortcut for the isolated playtest; normal portal remains available.
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_L and venture_seed==0 and not dead and not is_instance_valid(panel):
		for item in ["stone_axe","stone_sword","plank","cooked"]:
			var amount=12 if item=="plank" else (4 if item=="cooked" else 1)
			_gain(item,maxi(0,amount-_count(item)))
		equipped[0]="stone_sword"
		equipped[1]="stone_axe"
		equipped[2]="plank"
		_select_index(1)
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		_start_venture(77,0)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_R and venture_seed!=0 and not dead and not is_instance_valid(panel):
		if woodland:
			_return_review()
		else:
			_recall()
		get_viewport().set_input_as_handled()
		return
	if woodland and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_H and not dead and not is_instance_valid(panel):
		_provision()
		return
	super._unhandled_input(event)

func _provision() -> void:
	if provision_delay>0: return
	if health>=MAX_HEALTH:
		_announce("Du hast schon volles Leben.")
		return
	var food:="mushroom" if _count("mushroom")>0 and (health==MAX_HEALTH-1 or _count("cooked")==0) else "cooked"
	if _count(food)==0:
		_announce("Kein Proviant. Rotkappen oder gegrilltes Fleisch mitnehmen.")
		return
	provision_delay=1.2
	_use_selected(food)

func _return_review() -> void:
	var window:=_campaign_panel("Heimkehr aus dem Lichtwald")
	var won:bool=venture_health.get("0",15)==0
	UI.title(window,"Dornfang besiegt" if won else "Dornfang bewacht noch die Truhe.",20)
	UI.title(window,"Im Rucksack    %d Hainstahl   ·   %d Erz   ·   %d Fragmente"%[_count("grove_bar"),_count("grove_ore"),_count("fragment")],17)
	UI.title(window,"Sonnenhof  ·  "+("Schatz geborgen" if venture_health.has("sun_loot") else "Schatz noch offen"),17)
	if won and _remaining_stacks()>0:
		var warning:="Burgtruhe  ·  %d Stapel bleiben zurück"%_remaining_stacks()
		if storage.venture.get("grove_bar",0)>0:
			warning+="  ·  Hainstahl ×%d"%storage.venture.grove_bar
		FIELD.display(UI.title(window,warning,18),Color("#ffc96d"))
	elif won:
		UI.title(window,"Burgtruhe vollständig geleert",17)
	UI.title(window,"Die Insel schliesst sich. Lose Beute und Truheninhalt verfallen.",16)
	_wide_button(window,"Weiter erkunden",_close_panel,"action")
	_wide_button(window,"Zurück nach Sonnenriff",_confirm_home,"well")

func _confirm_home() -> void:
	if not woodland: return
	_close_panel()
	_recall()

func _near(at: Vector3, radius := 2.45) -> bool:
	return player.position.distance_to(at+Vector3.UP*.75)<radius

func _use_or_inventory() -> void:
	if sun_court!=null and sun_court.interact():return
	if _near(D.DOCK,3.25):
		if shore_start:
			shore_start=false
			_update_hud()
			_save_island()
		_use_airship(false)
		return
	if ship_repaired and _near(D.CITY_DOCK,3.25):
		_use_airship(true)
		return
	if _near(_forge_at(),2.04):
		_inventory_panel("keystone_forge")
		return
	if _can_reach_prop(chest.global_position+Vector3.UP*.33):
		_chest_panel("home")
		return
	if is_instance_valid(salvage_chest) and _can_reach_prop(salvage_chest.global_position+Vector3.UP*.33):
		_chest_panel("venture")
		return
	for index in range(D.GUILD_POINTS.size()):
		if _near(D.GUILD_POINTS[index]+Vector3(0,0,1),2.65):
			_guild_panel(index)
			return
	super._use_or_inventory()

func _use_airship(from_city: bool) -> void:
	if ship_repaired:
		_travel(Vector3(68,1.37,9.0) if not from_city else Vector3(-5,1.37,9.0))
		_announce("Himmelswerft" if not from_city else "Sonnenriff")
		_save_island()
		return
	var window := _campaign_panel("Luftschiff reparieren")
	for item in REPAIR:
		var owned := _count(item)
		UI.title(window,"%s  %d/%d" % [CRAFT.LABELS[item],owned,REPAIR[item]],18)
	var button := _wide_button(window,"Reparieren",_repair)
	button.disabled = not _can_pay(REPAIR)
	_wide_button(window,"Schließen  [E]",_close_panel,"well")

func _can_pay(cost: Dictionary) -> bool:
	for item in cost:
		if _count(item)<cost[item]:
			return false
	return true

func _repair() -> void:
	if ship_repaired or not _can_pay(REPAIR):
		return
	for item in REPAIR:
		_gain(item,-REPAIR[item])
	ship_repaired=true
	_gain("gold",12)
	vault.repair_visual(true)
	_close_panel()
	_announce("Luftschiff repariert. Mit E zur Himmelswerft.")
	_update_beacon()
	_play_confirmation()
	_commit_inventory()

func _travel(at: Vector3) -> void:
	archery.clear()
	player.position=at
	player.velocity=Vector3.ZERO
	fall_start=at.y
	camera.rotation.x=0.0
	_update_beacon()
	_play_confirmation()

func _gate_clearance(cell: Vector3i) -> bool:
	if woodland and SUN.reserved(cell):return true
	for at in [_forge_at(),_portal_at(),D.DOCK,D.CITY_DOCK]:
		var floor_y := floori(at.y)
		if absi(cell.x - roundi(at.x)) <= 1 and absi(cell.z - roundi(at.z)) <= 1 and cell.y >= floor_y and cell.y <= floor_y + 3:
			return true
	return false

func _use_gate() -> bool:
	if not _near(_portal_at(),2.16):
		return false
	if venture_seed!=0:
		return true
	var window:=_campaign_panel("Das Tiefentor")
	UI.title(window,"Wähle ein Ziel. Die Reise verbraucht den passenden Schlüssel.",17)
	for i in 4:
		var key:String=REALMS.KEYS[i]
		var row:=HBoxContainer.new()
		row.add_theme_constant_override("separation",16)
		window.add_child(row)
		FIELD.picture(row,CRAFT.icon(key),Vector2(64,64))
		var info:=VBoxContainer.new()
		info.custom_minimum_size.x=396
		row.add_child(info)
		FIELD.display(UI.title(info,REALMS.TITLES[i]+"   ·   "+REALMS.SITES[i],21),Color(REALMS.TINT[i]))
		UI.title(info,"%s    ·    %s    ·    %s" % [REALMS.FOES[i],REALMS.BOSSES[i],REALMS.METALS[i]],15)
		UI.title(info,"Schmiede   "+REALMS.ACCESS[i],14)
		var go:=UI.button(row,("Vorbereiten" if i==0 else "Reisen   ×%d"%_count(key)) if _count(key)>0 else "Gesperrt",_prepare_grove if i==0 else _enter.bind(i))
		FIELD.apply_button(go,"action")
		go.custom_minimum_size.x=136
		go.disabled=_count(key)<1
	_wide_button(window,"Zurück  [E]",_close_panel,"well")
	return true

func _prepare_grove() -> void:
	var window:=_campaign_panel("Aufbruch in den Lichtwald")
	for entry in [["stone_sword","Waffe","Steinschwert an der Werkbank · 1 Brett und 2 Stein",_blade_ready()],["stone_axe","Erzabbau","Steinaxt · 1 Brett und 1 scharfkantiger Stein",_has_mining_upgrade()],["mushroom","Proviant  [H]","Rotkappen oder gegrilltes Fleisch heilen unterwegs",_count("cooked")+_count("mushroom")>0]]:
		var row:=HBoxContainer.new()
		window.add_child(row)
		FIELD.picture(row,CRAFT.icon(entry[0]),Vector2(54,54))
		var details:=VBoxContainer.new()
		row.add_child(details)
		FIELD.display(UI.title(details,entry[1]+("   ·   Im Rucksack" if entry[3] else "   ·   Empfohlen"),18),Color("#8fefbb" if entry[3] else "#ffc96d"))
		UI.title(details,entry[2],16)
	UI.title(window,"Nordtor oder Mine zur Burg · Im Osten wartet ein zweiter Schatz.",16)
	UI.title(window,"Tipp für beide Ziele · 4 Portionen Grillfleisch mitnehmen. Heimkehr mit R.",16)
	_wide_button(window,"Reisen   ·   1 Waldschlüssel einsetzen",_enter.bind(0))
	_wide_button(window,"Zurück zur Auswahl",_use_gate,"well")

func _enter(id:int) -> void:
	if venture_seed!=0 or id not in range(4) or not _near(_portal_at(),2.16) or not is_instance_valid(panel):
		return
	var key:String=REALMS.KEYS[id]
	if _count(key)<1:
		return
	_close_panel()
	_gain(key,-1)
	_start_venture(randi_range(1,2147483000),id)

func _terrain() -> Dictionary:
	if region<0:
		return D.venture(venture_seed,tree_shapes)
	assert(not woodland)
	return REALMS.generate(venture_seed,region,tree_shapes)

func _start_venture(seed_value:int,id:=0) -> void:
	provision_delay=0
	woodland=id==0
	region=id
	player.rotation.y=0
	venture_seed=seed_value
	venture_health.clear()
	storage["venture"]={"gold":12,"fragment":2,"cooked":2,"ingot":1}
	if region>=0:
		storage.venture[REALMS.IDS[region]+"_bar"]=2
	grove_edits={}
	if not woodland:
		var terrain := _terrain()
		for cell: Vector3i in terrain:
			_add_block(cell,terrain[cell])
		for cell: Vector3i in terrain:
			_refresh_block(cell)
	_materialize_encounters()
	_sync_gate()
	_travel(WOODLAND.LANDING if woodland else D.START)
	if woodland:live_window.prime(player.position)
	notice_time=0
	_commit_inventory()

func _materialize_encounters() -> void:
	venture_actors=Node3D.new()
	add_child(venture_actors)
	salvage_chest=PROPS.chest()
	salvage_chest.position=D.CHEST
	venture_actors.add_child(salvage_chest)
	if region>=0 and not woodland:
		_dress_region()
	if woodland:
		hunt_grid.region=Rect2i(117,-16,31,34)
		hunt_grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
		hunt_grid.update()
		_scan_ground()
		pack_delay=0
		hurt_delay=0
	for index in range(7 if region<0 else (6 if region==0 else 5)):
		var key := str(index)
		var boss := index==0
		var animal := region<0 and index>=5
		var locations := [D.BOSS,Vector3(130,.5,-5),Vector3(134,.5,-5),Vector3(128,.5,-9),Vector3(136,.5,-8),Vector3(130,.5,4),Vector3(135,.5,2)]
		var vitality := 15 if boss else (4 if animal else 6)
		if region>=0:
			vitality=[15,18,20,23][region] if boss else (4 if animal else [5,7,6,8][region])
			locations[5]=Vector3(132,.5,-4)
			locations[1]=Vector3(129,.5,-1)
			locations[2]=Vector3(135,.5,-1)
			locations[3]=Vector3(128,.5,-8)
			locations[4]=Vector3(136,.5,-8)
		if woodland:
			locations[0]=Vector3(132,.5,-11)
			locations[3]=Vector3(127,.5,-13)
			locations[4]=Vector3(137,.5,-13)
		var remaining: int = venture_health.get(key,vitality)
		if remaining==0:
			continue
		var actor := HUNTER.new() if woodland else FOE.new()
		actor.region=region
		actor.woodland=woodland
		actor.prepare(self,key,locations[index],remaining,boss,animal)
		venture_actors.add_child(actor)

	if woodland:
		live_window=preload("res://window.gd").new(self)

func _dress_region(local:Dictionary=blocks) -> void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=venture_seed
	for x in range(-13,14):
		for z in range(-12,13):
			if absi(x)<3 or (z<=-5 and absi(x)<=7): continue
			if woodland:rng.seed=hash(Vector3i(x,z,venture_seed))
			if rng.randf()>[.36,.17,.21,.63][region]: continue
			var at:=Vector3i(132+x,7,z)
			while at.y>0 and not local.has(at): at.y-=1
			if not local.has(at) or (woodland and local[at].get_meta("placed",false)) or local[at].get_meta("kind") not in [0,1]: continue
			var model:=MeshInstance3D.new()
			var styles:Array=[["bloom","grass","fern","mushroom"],["grass","bush"],["bush","grass"],["fern","mushroom","bush","bloom"]][region]
			var style:String=styles[rng.randi_range(0,styles.size()-1)]
			model.mesh=FOREST.model(style)
			model.name="WildGrowth"
			local[at].add_child(model)
			model.position.y=.5
			model.rotation.y=rng.randf()*TAU
			model.scale=Vector3.ONE*rng.randf_range(.75,1.75 if region==3 else 1.2)
			if region in [1,2]:
				var mat:=StandardMaterial3D.new()
				mat.albedo_color=Color("#b18a32" if region==1 else "#a8e8f8")
				model.material_override=mat

func _leave_sun():
	if sun_court!=null:
		sun_court.release()
		sun_court=null
		player.collision_mask &= ~16

func _recall() -> void:
	_leave_sun()
	if venture_seed==0:
		return
	if live_window!=null:
		live_window.close()
		live_window=null
		grove_edits={}
	var won_grove:bool=woodland and venture_health.get("0",15)==0
	if won_grove: grove_returns+=1
	# Recover memorial bags to the dock if the instance closes.
	for index in range(bags.size()):
		if bags[index].position.x>100.0:
			bags[index].position=Vector3(-4,.51,8.4)
			bag_nodes[index].position=bags[index].position
	for index in range(loot.size()-1,-1,-1):
		if loot[index].position.x>100.0:
			if loot_nodes[index]!=null:loot_nodes[index].queue_free()
			loot_nodes.remove_at(index)
			loot.remove_at(index)
	for cell: Vector3i in station_nodes.keys():
		if cell.x>100:
			station_nodes[cell].queue_free()
			station_nodes.erase(cell)
			stations.erase(cell)
	for cell: Vector3i in blocks.keys():
		if cell.x>100:
			blocks[cell].queue_free()
			blocks.erase(cell)
			block_hits.erase(cell)
			tree_shapes.erase(cell)
	if is_instance_valid(venture_actors):
		venture_actors.queue_free()
	salvage_chest=null
	venture_seed=0
	woodland=false
	region=-1
	for c:Vector3i in tree_shapes.keys():
		if c.x>100:
			tree_shapes.erase(c)
	venture_health.clear()
	storage["venture"]={}
	_sync_gate()
	_travel(TWIN.LANDING if twin_layout else Vector3(19,-6.62,-10.15))
	if _count("grove_bar")>=2 and _count("grove_blade")==0:
		_announce("Hainstahlklinge an der Schlüsselsteinschmiede herstellen")
	elif won_grove and _count("grove_bar")>0 and _count("fragment")>=2 and _count("dune_key")==0:
		_announce("Wüstenschlüssel schmieden  ·  2 Fragmente und 1 Hainstahl")
	else:
		_announce("Expedition beendet. Der Schlüsselstein ist verbraucht.")
	_commit_inventory()

func _arrow_hit(start: Vector3, stop: Vector3, damage: int) -> bool:
	if venture_seed==0 or not is_instance_valid(venture_actors):
		return super._arrow_hit(start,stop,damage)
	var best := INF
	var victim: Node3D
	for enemy in venture_actors.get_children():
		if enemy==salvage_chest or enemy.hp<=0 or enemy.process_mode==Node.PROCESS_MODE_DISABLED:
			continue
		var height := 1.29 if enemy.boss else (.46 if enemy.wild else .99)
		var center: Vector3 = enemy.global_position + Vector3.UP*height
		var distance := archery.contact(start,stop,center,.70 if enemy.boss else .53)
		if distance<best:
			best=distance
			victim=enemy
	if victim==null:
		return false
	var before: int = victim.hp
	victim.strike(damage)
	if victim.hp>0:
		_announce("Treffer  −%d    ·    %d Leben übrig" % [before-victim.hp,victim.hp])
		_commit_inventory()
	return true

func _attack_animal(tool: String) -> bool:
	if venture_seed!=0 and is_instance_valid(venture_actors):
		var closest: Node3D
		var best := 3.15
		var origin := camera.global_position
		var look := -camera.global_basis.z
		var wall := _target()
		if not wall.is_empty():
			best=minf(best,origin.distance_to(wall.position))
		for enemy in venture_actors.get_children():
			if enemy==salvage_chest or enemy.hp<=0 or enemy.process_mode==Node.PROCESS_MODE_DISABLED:
				continue
			var offset: Vector3=enemy.global_position+Vector3.UP*(1.29 if enemy.boss else (.46 if enemy.wild else .99))-origin
			var distance := offset.dot(look)
			if distance>0.04 and distance<best and (offset-distance*look).length()<(.70 if enemy.boss else .53):
				best=distance
				closest=enemy
		if is_instance_valid(closest):
			var damage:int=7 if region>=0 and tool==REALMS.IDS[region]+"_blade" else CRAFT.DAMAGE.get(tool,CRAFT.TOOL_DAMAGE.get(tool,3))
			if woodland and closest.stunned>0:
				damage+=2
				closest.stunned=0
				closest.recover=.46
				_announce("Konter! +2 Schaden")
			if woodland: archery.flash=.15
			closest.strike(damage)
			return true
	return super._attack_animal(tool)

func _finish_encounter(enemy: Node3D) -> void:
	if woodland and enemy.encounter_id in SUN.KEYS and sun_court!=null:
		sun_court.refresh()
		_announce("Beide Siegel gelöst!" if sun_court.unlocked() else "Ein Sonnensiegel leuchtet!")
	var drop := {"raw":1} if enemy.wild else {"gold":7}
	if enemy.shooter:
		drop={"arrow":6,"feather":1}
	if enemy.boss:
		stats[0]+=1
		drop={"gold":24,"fragment":3,"ingot":2}
		if region>=0:
			drop[REALMS.IDS[region]+"_ore"]=4
		_update_beacon()
		_announce("Wächter besiegt. Die Truhe ist frei.")
	if not enemy.wild:
		stats[2]+=1
	_spawn_loot(enemy.global_position,drop)
	_commit_inventory()

func _campaign_damage(amount: int, source: Node3D = null) -> void:
	if guard_time>0 and is_instance_valid(source) and _in_hand(guard_side)=="shield":
		var toward := (source.global_position-player.global_position).slide(Vector3.UP).normalized()
		if toward.dot(-player.global_basis.z) >= .45:
			var perfect:bool=woodland and guard_time>=.54 and source.has_method("parry") and not source.shooter and source.root_clock<=0
			guard_time=0
			if perfect:
				source.parry()
				energy=minf(STAMINA_MAX,energy+16)
			_announce("Pariert! Jetzt kontern!" if perfect else "Geblockt!")
			_commit_inventory()
			return
	if woodland:
		if hurt_delay>0: return
		hurt_delay=.95
	var reduction := int(CRAFT.breastplate(worn) in worn) + int(amount>=3 and "helm" in worn)
	if region>=0 and REALMS.IDS[region]+"_vest" in worn:
		reduction+=1
	amount = maxi(1, amount-reduction)
	health=maxi(0,health-amount)
	if health==0:
		_die(false)
	else:
		_announce("Getroffen: −%d Leben" % amount)
		_commit_inventory()

func _revive() -> void:
	super._revive()
	if venture_seed!=0:
		_travel(WOODLAND.LANDING if woodland else D.START)
		_save_island()

func _block_item(block:StaticBody3D,kind:int) -> String:
	if block.has_meta("finish") and block.get_meta("finish") in CRAFT.REGIONAL:
		return block.get_meta("finish")
	if block.position.x>100 and not block.get_meta("placed",false):
		if region==1 and kind in [0,2]: return "sand" if kind==0 else "sandstone"
		if region==2 and kind in [0,1,2]: return "ice" if kind==2 else "snow"
	if kind==3 and region>=0 and block.position.x>100 and not block.get_meta("placed",false):
		return REALMS.IDS[region]+"_ore"
	return super._block_item(block,kind)

func _refresh_block(cell:Vector3i) -> void:
	super._refresh_block(cell)
	if not blocks.get(cell) is StaticBody3D: return
	var body:StaticBody3D=blocks[cell]
	var kind:int=body.get_meta("kind")
	var visual:MeshInstance3D=body.get_node("Visual")
	if beach_layout and kind==4 and cell in STARTER.TIMBERS and not body.get_meta("placed",false):
		visual.mesh=null
		if not body.has_meta("salvage"):
			body.set_meta("salvage",true)
			vault.timber_bundle(visual,cell.x==-6)
			var bounds:CollisionShape3D=body.get_node("Bounds")
			var shape:=BoxShape3D.new()
			shape.size=Vector3(.96,.64,.76)
			bounds.shape=shape
			bounds.position.y=-.18
		return
	var climate:=region
	if body.has_meta("finish") and body.get_meta("finish") in CRAFT.REGIONAL:
		climate=CRAFT.REGIONAL[body.get_meta("finish")][1]
	elif body.get_meta("placed",false) or region<0 or cell.x<=100: return
	if visual.mesh==null or kind not in [0,1,2,3,6,10,11]: return
	var key:=climate*20+kind
	if not regional_materials.has(key):
		var mat:=material_cache[kind].duplicate() as ShaderMaterial
		mat.set_shader_parameter("climate",climate)
		regional_materials[key]=mat
	visual.material_override=regional_materials[key]

func _ore_tint(kind:int,body:Node3D) -> Color:
	if kind==3 and region>=0 and body.position.x>100 and not body.get_meta("placed",false):
		return Color(REALMS.TINT[region])
	return super._ore_tint(kind,body)

func _drop_block(cell: Vector3i, item: String) -> void:
	var piece := item
	if item=="gold_vein":
		piece="gold"
	super._drop_block(cell,piece)

func _use_selected(item: String) -> void:
	if item in ["fragment","gold","armor"] or item in REALMS.KEYS:
		return
	var before := _count(item)
	super._use_selected(item)
	if player.position.x<40.0 and (item in CRAFT.BLOCKS or item in CRAFT.REGIONAL) and _count(item)<before:
		stats[1]+=1
		_save_island()

func _craft(item:String, station:String) -> void:
	var previous := _count(item)
	super._craft(item,station)
	if station=="keystone_forge" and _count(item)>previous:
		vault.pulse()
		if is_instance_valid(panel):
			var icon := panel.find_child("RecipeIllustration",true,false) as TextureRect
			if icon != null:
				icon.pivot_offset=icon.size*.5
				icon.modulate=Color(2.25,1.95,1.18)
				var polish := create_tween()
				polish.tween_property(icon,"modulate",Color.WHITE,.58).set_trans(Tween.TRANS_QUAD)
				polish.parallel().tween_property(icon,"rotation",.21,.27).set_trans(Tween.TRANS_BACK)
				polish.tween_property(icon,"rotation",0.0,.40).set_trans(Tween.TRANS_BACK)

func _build_hud() -> void:
	super._build_hud()
	gold_caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	gold_caption.position=Vector2(974,24)
	gold_caption.custom_minimum_size.x=151
	FIELD.display(gold_caption)
	gold_caption.add_theme_color_override("font_outline_color",Color("#3a281e"))
	gold_caption.add_theme_constant_override("outline_size",7)
	hotbar.get_parent().add_child(gold_caption)
	var signals:=preload("res://hunt_display.gd").new()
	signals.game=self
	signals.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hotbar.get_parent().add_child(signals)
	signals.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _update_hud() -> void:
	super._update_hud()
	_update_beacon()
	_sync_gate()
	gold_caption.text="%d Gold" % _count("gold")
	if venture_seed==0 and not is_instance_valid(panel):
		if shore_start and not save_failed and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
			hint.text="W A S D   Bewegen     ·     Maus   Umsehen     ·     E   Interagieren     ·     B   Kamera"
			return
		hint.text="Testwelt   ·   L  Direkt zum Lichtwald   ·   "+hint.text
	if venture_seed!=0 and player.position.x>100:
		if woodland and player.position.x>=235:
			hint.text="Sonnenhof   ·   E  Untersuchen   ·   H  Proviant   ·   R  Heimkehr"
			return
		if woodland and player.position.x>=139 and player.position.x<235:
			hint.text="Oststeg   ·   Westen zur Burg   ·   Osten zum Sonnenhof   ·   R  Heimkehr"
			return
		if woodland and not _paired() and not _has_bow():
			hint.text="Maus L / R  Hände   ·   E  Aufheben   ·   H  Proviant ×%d   ·   R  Heimkehr"%(_count("cooked")+_count("mushroom"))
			return
		if _has_bow():
			hint.text="LMT halten / lösen  Schuss  ·  RMT  Abbrechen  ·  V  Pfeile  ·  E  Aufheben  ·  R  Heimkehr"
			return
		if _paired():
			hint.text="Maus L / R  Hammerschlag  ·  0  Lösen  ·  E  Aufheben / Truhe  ·  R  Heimkehr"
			return
		hint.text="WASD  Laufen  ·  Q  Hand wählen  ·  X  Tauschen  ·  E  Aufheben / Truhe  ·  R  Heimkehr (Schlüsselstein verbraucht)"

func _campaign_panel(title:String) -> VBoxContainer:
	archery.cancel()
	if is_instance_valid(panel):
		var layer := panel.get_parent().get_parent() as CanvasLayer
		layer.hide()
		layer.queue_free()
	panel=UI.overlay(self,Color("#102331c2"))
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	hotbar.get_parent().hide()
	var window:=UI.card(panel)
	FIELD.set_frame(window.get_parent(),"folio")
	window.custom_minimum_size.x=530
	FIELD.display(UI.title(window,title,31))
	return window

func _wide_button(window:Node, label:String, action:Callable, style:="action") -> Button:
	var button:=UI.button(window,label,action)
	FIELD.apply_button(button,style)
	return button

func _guild_panel(index:int) -> void:
	var guild: Dictionary=GUILDS[index]
	var window:=_campaign_panel(guild.title)
	UI.title(window,"%d Gold im Beutel" % _count("gold"),18)
	UI.title(window,guild.quest,16)
	if claimed[index]:
		UI.title(window,"Auftrag abgeschlossen",17)
	elif not accepted[index]:
		_wide_button(window,"Auftrag annehmen",_accept_quest.bind(index))
	else:
		var report:=_wide_button(window,"Fortschritt %d/%d  ·  %d Gold einlösen" % [mini(stats[index],guild.goal),guild.goal,guild.reward],_claim_quest.bind(index))
		report.disabled=stats[index]<guild.goal
	window.add_child(HSeparator.new())
	FIELD.display(UI.title(window,"Handel",21))
	for item in guild.shop:
		var offer: Array=guild.shop[item]
		var button:=UI.button(window,"%d × %s   ·   %d Gold" % [offer[0],CRAFT.LABELS[item],offer[1]],_buy.bind(index,item),CRAFT.icon(item))
		button.add_theme_constant_override("icon_max_width",35)
		FIELD.apply_button(button,"slot")
		button.disabled=_count("gold")<offer[1]
	_wide_button(window,"Schließen  [E]",_close_panel,"well")

func _accept_quest(index:int) -> void:
	accepted[index]=true
	_save_island()
	_guild_panel(index)

func _claim_quest(index:int) -> void:
	if not accepted[index] or claimed[index] or stats[index]<GUILDS[index].goal:
		return
	claimed[index]=true
	_gain("gold",GUILDS[index].reward)
	_commit_inventory()
	_guild_panel(index)

func _buy(index:int,item:String) -> void:
	var offer: Array=GUILDS[index].shop[item]
	if _count("gold")<offer[1]:
		return
	_gain("gold",-offer[1])
	_gain(item,offer[0])
	_commit_inventory()
	_guild_panel(index)

func _close_panel(keep_tray := false) -> void:
	super._close_panel(keep_tray)
	if is_instance_valid(displayed_chest):
		var lid := displayed_chest.get_node("Lid") as Node3D
		lid.rotation.x=0.0
		lid.position=Vector3(0,.48,0)
		displayed_chest=null

func _chest_panel(chest_id:String) -> void:
	var window:=_campaign_panel("Reisetruhe" if chest_id=="home" else ("Burgtruhe" if woodland else "Truhe der Ruine"))
	var locked := chest_id=="venture" and int(venture_health.get("0",15))>0
	if locked:
		UI.title(window,"Besiege zuerst den Wächter der Truhe.",19)
	else:
		displayed_chest=chest if chest_id=="home" else salvage_chest
		if is_instance_valid(displayed_chest):
			var lid:=displayed_chest.get_node("Lid") as Node3D
			lid.rotation.x=-.82
			lid.position=Vector3(0,.57,-.17)
		var columns:=HBoxContainer.new()
		window.add_child(columns)
		_transfer_column(columns,chest_id,false)
		_transfer_column(columns,chest_id,true)
		if woodland and chest_id=="venture" and _remaining_stacks()>0:
			_wide_button(window,"Alles einpacken",_take_grove_cache)
	_wide_button(window,"Schließen  [E]",_close_panel,"well")

func _take_grove_cache() -> void:
	if not woodland or venture_health.get("0",15)!=0 or not is_instance_valid(panel):return
	if not is_instance_valid(salvage_chest) or displayed_chest!=salvage_chest or _remaining_stacks()==0:return
	for item in storage.venture:
		var amount:int=storage.venture[item]
		if amount>0:
			storage.venture[item]=0
			_gain(item,amount)
	_commit_inventory()
	_close_panel()
	_update_beacon()
	_announce("Burgtruhe geleert  ·  R zur Heimkehr")

func _transfer_column(columns:HBoxContainer, chest_id:String, to_bag:bool) -> void:
	var column:=UI.card(columns)
	FIELD.set_frame(column.get_parent(),"well")
	column.custom_minimum_size.x=285
	FIELD.display(UI.title(column,"Truhe" if to_bag else "Rucksack",20))
	var scroll:=ScrollContainer.new()
	scroll.custom_minimum_size.y=303
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var list:=VBoxContainer.new()
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var stack: Dictionary=storage[chest_id]
	for item in CRAFT.LABELS:
		var count: int=int(stack.get(item,0)) if to_bag else _count(item)
		if count<=0:
			continue
		var button:=UI.button(list,"%s ×%d" % [CRAFT.LABELS[item],count],_transfer.bind(chest_id,item,to_bag),CRAFT.icon(item))
		button.add_theme_constant_override("icon_max_width",26)
		button.tooltip_text="Klick: eins verschieben · Umschalt+Klick: ganzer Stapel"
		FIELD.apply_button(button,"slot",true)

func _transfer(chest_id:String, item:String, to_bag:bool) -> void:
	var stack: Dictionary=storage[chest_id]
	var available: int=int(stack.get(item,0)) if to_bag else _count(item)
	var amount := available if Input.is_physical_key_pressed(KEY_SHIFT) else mini(available,1)
	if amount<=0:
		return
	var transfer := amount if to_bag else -amount
	stack[item]=int(stack.get(item,0))-transfer
	_gain(item,transfer)
	_commit_inventory()
	_chest_panel(chest_id)
