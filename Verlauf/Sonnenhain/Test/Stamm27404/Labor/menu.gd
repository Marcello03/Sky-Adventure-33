extends Node

const FIELD := preload("res://field_skin.gd")
const UI := preload("res://interface.gd")
const COVER := preload("res://art/reef/sonnenriff.webp")
const ISLAND := preload("res://main.tscn")
const SAVE_PREFIX := "user://ernte-27404-"
const ISLAND_NAME := "Sonnenriff"

const HERO := preload("res://adventurer_preview.gd")
var page: CenterContainer
var draft := {}
var hero: HERO
var world_name: LineEdit
var busy := false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not FileAccess.file_exists(_path(1)) and not FileAccess.file_exists(_path(2)) and not FileAccess.file_exists(_path(3)):
		_create(1)
	else:
		_show_menu()

func _path(slot:int) -> String:
	return SAVE_PREFIX+str(slot)+".cfg"

func _screen() -> VBoxContainer:
	if is_instance_valid(page):
		page.get_parent().get_parent().queue_free()
	page = UI.overlay(self,Color("#09182b76"))
	var back := TextureRect.new()
	back.texture=COVER
	back.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	back.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter=Control.MOUSE_FILTER_IGNORE
	back.z_index=-1
	page.get_parent().add_child(back)
	var card := UI.card(page)
	FIELD.set_frame(card.get_parent(),"folio")
	return card

func _button(host:Control,caption:String,callable:Callable,style:="slot") -> Button:
	var b:=UI.button(host,caption,callable)
	FIELD.apply_button(b,style)
	b.add_theme_font_override("font",FIELD.FONT)
	b.add_theme_font_size_override("font_size",17)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return b

func _title(host:Control,caption:String,size:int) -> void:
	FIELD.display(UI.title(host,caption,size))

func _show_menu() -> void:
	var card:=_screen()
	card.custom_minimum_size.x=650
	_title(card,"Deine Welten",39)
	for slot in range(1,4):
		var path:=_path(slot)
		var row:=HBoxContainer.new()
		card.add_child(row)
		row.add_theme_constant_override("separation",12)
		var labels:=VBoxContainer.new()
		labels.custom_minimum_size.x=300
		row.add_child(labels)
		if not FileAccess.file_exists(path):
			_title(labels,"Freie Insel "+str(slot),21)
			_button(row,"Neue Welt",_create.bind(slot),"action")
			continue
		var data:=ConfigFile.new()
		if data.load(path)!=OK or preload("res://main.gd").validated_blocks(data).is_empty():
			_title(labels,"Welt %d · Lesefehler" % slot,20)
			continue
		var p: Dictionary = data.get_value("survival","profile",{})
		var world:String=p.get("world","Sonnenriff "+str(slot))
		_title(labels,world,22)
		UI.title(labels,"%s   ·   %s" % [HERO.KINDS[p.get("kind",0)],data.get_value("island","updated","")],15)
		_button(row,"Fortsetzen",_open.bind(slot,false),"action")
		_button(row,"Löschen",_confirm.bind(slot,world),"well")
	_button(card,"Spiel beenden",get_tree().quit,"well")

func _confirm(slot:int,world:String) -> void:
	var card:=_screen()
	_title(card,world+" löschen?",28)
	UI.title(card,"Die Welt verschwindet aus der Liste. Eine Sicherung bleibt erhalten.",16)
	_button(card,"Abbrechen",_show_menu,"action")
	_button(card,"Welt entfernen",_archive.bind(slot,card),"well")

func _archive(slot:int,card:Control) -> void:
	var target:=_path(slot)+".archive-"+str(Time.get_unix_time_from_system())
	if FileAccess.file_exists(target) or DirAccess.rename_absolute(_path(slot),target)!=OK:
		UI.title(card,"Verschieben fehlgeschlagen. Die Welt bleibt erhalten.",16)
		return
	_show_menu()

func _create(slot:int) -> void:
	draft={"kind":0,"tone":0,"hair":1,"eyes":0,"style":0,"coat":0,"scarf":0}
	var card:=_screen()
	var head:=HBoxContainer.new()
	card.add_child(head)
	_title(head,"Wer bricht auf?",36)
	var gap:=Control.new()
	gap.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	head.add_child(gap)
	_button(head,"Meine Welten",_show_menu,"well").size_flags_horizontal=Control.SIZE_SHRINK_END
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",32)
	card.add_child(row)
	var left:=VBoxContainer.new()
	row.add_child(left)
	var stage:=UI.card(left)
	FIELD.set_frame(stage.get_parent(),"well")
	hero=HERO.new()
	hero.profile=draft
	hero.created=true
	stage.add_child(hero)
	var turn:=HBoxContainer.new()
	left.add_child(turn)
	_button(turn,"‹   Drehen",func(): hero.yaw-=PI*.25)
	_button(turn,"Drehen   ›",func(): hero.yaw+=PI*.25)
	var walk:=_button(turn,"Gehen",func(): hero.walking=not hero.walking)
	walk.toggle_mode=true
	walk.set_meta("human_walk",true)
	var scarf:=HBoxContainer.new()
	left.add_child(scarf)
	scarf.set_meta("human_only",true)
	UI.title(scarf,"Halstuch",17).custom_minimum_size.x=102
	_options(scarf,"scarf",[])
	var right:=VBoxContainer.new()
	right.add_theme_constant_override("separation",10)
	right.custom_minimum_size.x=390
	row.add_child(right)
	_title(right,"Herkunft",20)
	var grid:=GridContainer.new()
	grid.columns=2
	right.add_child(grid)
	_options(grid,"kind",HERO.KINDS)
	_title(right,"Frisur",20)
	var row2:=HBoxContainer.new()
	right.add_child(row2)
	_options(row2,"style",["Wind","Zopf","Kamm"])
	for k in ["tone","eyes","hair","coat"]:
		var stripe:=HBoxContainer.new()
		right.add_child(stripe)
		var caption:=UI.title(stripe,{"tone":"Hautton","eyes":"Augen","hair":"Haar","coat":"Jacke"}[k],17)
		caption.custom_minimum_size.x=116
		caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		_options(stripe,k,[])
	_title(right,"Name der Welt",19)
	world_name=LineEdit.new()
	world_name.max_length=18
	world_name.placeholder_text="Sonnenriff "+str(slot)
	world_name.custom_minimum_size.y=40
	right.add_child(world_name)
	_button(right,"Welt erschaffen   ›",_open.bind(slot,true),"action")
	_paint()

func _options(host:Control,key:String,labels:Array) -> void:
	for i in (labels.size() if not labels.is_empty() else (3 if key=="tone" else 5)):
		var b:=_button(host,labels[i] if labels.size() else "",_select.bind(key,i))
		b.set_meta("option",key)
		b.set_meta("index",i)
		if labels.is_empty():
			var chip:=ColorRect.new()
			chip.mouse_filter=Control.MOUSE_FILTER_IGNORE
			b.add_child(chip)
			chip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			chip.offset_left=7
			chip.offset_right=-7
			chip.offset_top=7
			chip.offset_bottom=-7
			b.custom_minimum_size.y=37

func _select(key:String,i:int) -> void:
	draft[key]=i
	hero.refresh()
	_paint()

func _paint() -> void:
	for row in page.find_children("*","HBoxContainer",true,false):
		if row.has_meta("human_only"):row.visible=draft.kind==0
	for b in page.find_children("*","Button",true,false):
		if b.has_meta("human_walk"):b.visible=draft.kind==0
		if b.has_meta("option"):
			var key:String=b.get_meta("option")
			var i:int=b.get_meta("index")
			FIELD.apply_button(b,"action" if draft[key]==i else "slot")
			if b.text=="":
				var data:=draft.duplicate()
				data[key]=i
				b.get_child(0).color=HERO.color_for(data,key)

func _open(slot:int,fresh:bool) -> void:
	if busy or fresh==FileAccess.file_exists(_path(slot)):
		return
	busy=true
	var island=ISLAND.instantiate()
	island.save_path=_path(slot)
	if fresh:
		draft.world=world_name.text.strip_edges()
		if draft.world.is_empty():
			draft.world=world_name.placeholder_text
		island.profile=draft.duplicate()
	island.menu_requested.connect(_return_to_menu.bind(island))
	add_child(island)
	page.get_parent().get_parent().queue_free()
	if island.load_failed:
		_return_to_menu(island)
	elif fresh:
		var dawn:=CanvasLayer.new()
		dawn.layer=20
		island.add_child(dawn)
		var veil:=ColorRect.new()
		veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
		veil.color=Color("#172f44")
		dawn.add_child(veil)
		var wake:=dawn.create_tween()
		wake.tween_property(veil,"modulate:a",0.0,.78).set_trans(Tween.TRANS_SINE)
		wake.tween_callback(dawn.queue_free)
		island._announce("Willkommen auf "+draft.world+"!   ·   E zum Aufheben")
	busy=false

func _return_to_menu(island:Node) -> void:
	remove_child(island)
	island.queue_free()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	_show_menu()
