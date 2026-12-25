extends Node

const FIELD := preload("res://field_skin.gd")
const COVER := preload("res://art/reef/skyport.png")
const ISLAND := preload("res://main.tscn")
const SAVE_PREFIX := "user://sonnenhain-v1-"
const ISLAND_NAME := "Sonnenriff"
const HERO := preload("res://adventurer_preview.gd")
const DECOR := preload("res://sky_folio.gd")
const DESIGN := Vector2(1152,720)
const INK := Color("#45342c")
const TEAL := Color("#135960")
var page: Control
var draft := {}
var hero: HERO
var world_name: LineEdit
var hero_name: LineEdit
var busy := false
var creating := false
var dragging := false
var portrait_list := []
var bold := FontVariation.new()
var title_font := FontVariation.new()
var feedback: Label

const PICK := preload("res://profile_button.gd")
const CHANNELS := ["tone","eyes","hair","coat","scarf"]
const DEFAULTS := [
	{"kind":0,"tone":0,"hair":1,"eyes":0,"style":0,"marks":0,"coat":0,"scarf":0},
	{"kind":1,"tone":1,"hair":2,"eyes":2,"style":0,"marks":0,"coat":1,"scarf":1},
	{"kind":2,"tone":0,"hair":1,"eyes":1,"style":0,"marks":0,"coat":4,"scarf":1},
	{"kind":3,"tone":0,"hair":0,"eyes":0,"style":0,"marks":0,"coat":3,"scarf":2},
	{"kind":0,"tone":0,"hair":2,"eyes":3,"style":0,"marks":0,"coat":1,"scarf":3},
	{"kind":1,"tone":3,"hair":2,"eyes":0,"style":0,"marks":0,"coat":3,"scarf":1},
	{"kind":2,"tone":3,"hair":0,"eyes":2,"style":0,"marks":0,"coat":0,"scarf":1},
	{"kind":3,"tone":1,"hair":1,"eyes":1,"style":0,"marks":0,"coat":2,"scarf":2}
]
const TONE_NAMES := [
	["Pfirsich","Kupfer","Kastanie","Espresso"], ["Jade","Türkis","Olive","Amethyst"],
	["Honig","Vanille","Zimt","Terrakotta"], ["Haselnuss","Pflaume","Karamell","Kakao"]
]
const COLOR_NAMES := {
	"hair":["Mahagoni","Kupferrot","Gold","Nachtblau","Silber"],
	"eyes":["Lagune","Blattgrün","Bernstein","Kornblume","Veilchen"],
	"coat":["Türkis","Kobalt","Orchidee","Zinnober","Farn"],
	"scarf":["Koralle","Sonnengelb","Minze","Indigo","Creme"]
}
var variations: Array
var channels: Array[PICK]=[]
var swatches: Array[PICK]=[]
var style_faces: Array[HERO]=[]
var form_buttons: Array[PICK]=[]
var mark_buttons: Array[PICK]=[]
var color_name: Label
var channel: String
var shadow: Control
var zoom_button: PICK
var zoom_motion: Tween
var turn_motion: Tween
var turn_target:=0.
var closeup:=false

func _ready() -> void:
	bold.base_font=FIELD.FONT
	bold.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("weight"):750}
	title_font.base_font=FIELD.FONT
	title_font.variation_embolden=.85
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_viewport().size_changed.connect(_resize)
	_show_menu()

func _path(slot:int) -> String:
	return SAVE_PREFIX+str(slot)+".cfg"

func _resize():
	if not is_instance_valid(page):return
	var bounds:=get_viewport().get_visible_rect().size
	var factor=minf(bounds.x/DESIGN.x,bounds.y/DESIGN.y)
	page.scale=Vector2.ONE*factor
	page.position=(bounds-DESIGN*factor)*.5

func _place(parent:Control,node:Control,x:float,y:float,w:float,h:float):
	parent.add_child(node)
	node.position=Vector2(x,y)
	node.size=Vector2(w,h)
	return node

func _decor(mode:String,x:float,y:float,w:float,h:float,c:=Color.WHITE):
	return _place(page,DECOR.new(mode,c),x,y,w,h)

func _screen(editing:=false):
	if is_instance_valid(page):
		page.get_parent().hide()
		page.get_parent().queue_free()
	creating=editing
	dragging=false
	portrait_list.clear()
	channels.clear()
	swatches.clear()
	style_faces.clear()
	form_buttons.clear()
	mark_buttons.clear()
	var layer:=CanvasLayer.new()
	add_child(layer)
	var back:=TextureRect.new()
	back.texture=COVER
	back.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	back.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	layer.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page=Control.new()
	page.size=DESIGN
	layer.add_child(page)
	_resize()

func _text(caption:String,x:float,y:float,w:float,h:float,px:int,ink:=INK,center:=false,stroke:=0,edge:=Color("#153c48")) -> Label:
	var label:=Label.new()
	label.text=caption
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font",title_font if px>=34 else bold)
	label.add_theme_font_size_override("font_size",px)
	label.add_theme_color_override("font_color",ink)
	label.add_theme_color_override("font_outline_color",edge)
	label.add_theme_constant_override("outline_size",stroke)
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	if center:label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_place(page,label,x,y,w,h)
	return label

func _frame(bg:Color,edge:Color,depth:=3,radius:=8)->StyleBoxFlat:
	var box:=StyleBoxFlat.new()
	box.bg_color=bg
	box.border_color=edge
	box.set_border_width_all(2)
	box.set_corner_radius_all(radius)
	box.shadow_color=Color("#44281665")
	box.shadow_size=depth
	box.shadow_offset=Vector2(0,depth*.65)
	box.set_content_margin_all(3)
	return box

func _style(b:Button,mode:String):
	var palette:Array={
		"sea":["#137f91","#104956"],"go":["#649b28","#355721"],
		"dark":["#244458","#153447"],
		"remove":["#ac4c32","#732e24"]
	}[mode]
	var base:=Color(palette[0])
	var rim:=Color(palette[1])
	b.add_theme_stylebox_override("normal",_frame(base,rim))
	b.add_theme_stylebox_override("hover",_frame(base.lightened(.12),Color("#fff4aa")))
	b.add_theme_stylebox_override("pressed",_frame(base.darkened(.15),rim,1))
	var focus:=_frame(Color.TRANSPARENT,Color("#fff9ac"),0)
	focus.expand_margin_left=2
	focus.expand_margin_right=2
	focus.expand_margin_top=2
	focus.expand_margin_bottom=2
	b.add_theme_stylebox_override("focus",focus)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(state, Color("#fffcec"))
	b.add_theme_color_override("font_outline_color",rim)
	b.add_theme_constant_override("outline_size",3)

func _button(caption:String,x:float,y:float,w:float,h:float,fn:Callable,mode:="sea",px:=19)->Button:
	var b:=Button.new()
	b.text=caption
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font",bold)
	b.add_theme_font_size_override("font_size",px)
	_style(b,mode)
	b.pressed.connect(fn)
	_place(page,b,x,y,w,h)
	return b

func _banner(title:String,x:float,y:float,w:float):
	_decor("banner",x,y,w,48)
	_text(title,x,y,w,48,27,Color("#fff9e5"),true,4)

func _portrait(parent:Control,p:Dictionary,x:int,y:int,w:int,h:int):
	var face:=HERO.new()
	face.profile=p.duplicate()
	parent.add_child(face)
	face.custom_minimum_size=Vector2.ZERO
	face.size=Vector2(w,h)*2
	face.scale=Vector2(.5,.5)
	face.position=Vector2(x,y)
	face.yaw=-.13
	face.refresh()
	var cam:Camera3D=face.get_child(0).get_camera_3d()
	cam.size=1.14
	cam.position.y=1.485
	face.get_child(0).render_target_update_mode=SubViewport.UPDATE_ONCE
	face.set_process(false)
	return face

func _valid_profile(data:Dictionary) -> bool:
	for key in ["kind","style","tone","eyes","hair","coat","scarf","marks","form"]:
		var limit:int={"kind":4,"style":3,"tone":4,"marks":3,"form":2}.get(key,5)
		var value=data.get(key,0)
		if not value is int or value<0 or value>=limit:return false
	return data.get("world","") is String and data.get("traveller","") is String

func _show_menu():
	_screen()
	_decor("wing",231,36,182,44)
	_text("SKY ADVENTURE",24,78,596,74,60,Color("#0a555f"),true,15)
	_text("SKY ADVENTURE",24,70,596,74,60,Color("#fff4c6"),true,10)
	_decor("paper",60,167,524,434)
	_banner("Meine Welten",113,188,418)
	for slot in range(1,4):
		var path:=_path(slot)
		var y:=253+(slot-1)*110
		var exists:=FileAccess.file_exists(path)
		_decor("badge",85,y,474,96,Color("#477e7b") if exists else Color("#e6c787"))
		_decor("badge",98,y+12,72,72,Color("#26586c") if exists else Color("#bc9755"))
		if not exists:
			_text(str(slot),98,y+11,72,72,34,Color("#fff0bf"),true,4,Color("#996832"))
			_text("Freie Insel",186,y,193,96,23)
			_button("Neue Welt",378,y+25,165,46,_create.bind(slot),"go" if slot==1 else "sea")
			continue
		var data:=ConfigFile.new()
		if data.load(path)!=OK or preload("res://main.gd").validated_blocks(data).is_empty() or not data.get_value("survival","profile",{}) is Dictionary:
			_text("Insel %d · Lesefehler"%slot,186,y,361,96,19,Color.WHITE)
			continue
		var p:Dictionary=data.get_value("survival","profile",{})
		if not _valid_profile(p):
			_text("Insel %d · Profil unlesbar"%slot,186,y,361,96,19,Color.WHITE)
			continue
		var world:=str(p.get("world",ISLAND_NAME+" "+str(slot)))
		_portrait(page,p,101,y+15,66,66)
		var lbl:=_text(world,181,y+7,193,30,21,Color("#fff3c4"))
		lbl.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		lbl.size.x=193
		var name_tag:=HERO.traveller(p)
		lbl=_text(name_tag,182,y+37,190,24,16,Color.WHITE)
		lbl.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		lbl.size.x=190
		_text(str(data.get_value("island","updated","")),182,y+60,193,22,15,Color("#b6ebdf"))
		_button("Fortsetzen",382,y+10,160,41,_open.bind(slot,false),"go")
		_button("Entfernen",382,y+56,160,30,_confirm.bind(slot,world),"dark",15)
	_button("Spiel beenden",225,632,194,44,get_tree().quit,"dark",18)

func _confirm(slot:int,world:String):
	_screen()
	_decor("paper",281,202,590,316)
	_banner("Welt entfernen?",340,225,472)
	var world_label:=_text(world,307,281,538,48,26,INK,true)
	world_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	world_label.size.x=538
	_text("Die Insel verschwindet aus der Liste.\nEine Sicherung bleibt erhalten.",307,337,538,66,19,INK,true)
	feedback=_text("",300,397,552,25,15,Color("#97382d"),true)
	_button("Abbrechen",332,428,222,48,_show_menu,"sea").grab_focus()
	_button("Welt entfernen",595,428,222,48,_archive.bind(slot),"remove")

func _archive(slot:int):
	var target:=_path(slot)+".archive-"+str(Time.get_unix_time_from_system())
	if FileAccess.file_exists(target) or DirAccess.rename_absolute(_path(slot),target)!=OK:
		feedback.text="Verschieben fehlgeschlagen. Die Welt bleibt erhalten."
		return
	_show_menu()

func _input_name(placeholder:String,x:int,y:int)->LineEdit:
	var field:=LineEdit.new()
	field.max_length=18
	field.placeholder_text=placeholder
	field.add_theme_font_override("font",bold)
	field.add_theme_font_size_override("font_size",18)
	field.add_theme_color_override("font_color",INK)
	field.add_theme_color_override("font_placeholder_color",Color("#906534"))
	field.add_theme_color_override("caret_color",TEAL)
	field.add_theme_color_override("selection_color",Color("#67caba"))
	for state in ["normal","focus"]:
		var s:=_frame(Color("#fffae2"),Color("#b68a48") if state=="normal" else TEAL,1)
		s.content_margin_left=9
		field.add_theme_stylebox_override(state,s)
	_place(page,field,x,y,228,44)
	return field

func _pick(caption:String,x:int,y:int,w:int,h:int,fn:Callable,kind:String,px:=18,icon:="")->PICK:
	var button:=PICK.new()
	button.kind=kind
	button.text=caption
	button.pixels=px
	button.pictogram=icon
	button.add_theme_font_override("font",bold)
	button.pressed.connect(fn)
	_place(page,button,x,y,w,h)
	return button

func _create(slot:int):
	_screen(true)
	variations=DEFAULTS.duplicate(true)
	for i in variations.size():
		variations[i].form=int(i>=4)
	draft=variations[0]
	channel="tone"
	closeup=false
	_pick("Meine Welten",32,26,194,48,_show_menu,"nav",18,"left")
	_decor("paper",580,19,534,682)
	_decor("ribbon",561,32,572,66)
	_text("Deine Figur",645,33,404,55,31,Color("#fff8d7"),true,5)
	for i in 4:
		var b:=_pick(["Mensch","Echse","Löwe","Affe"][i],612+120*i,110,110,110,_select.bind("kind",i),"portrait",17)
		b.tooltip_text=HERO.KINDS[i]
		portrait_list.append(_portrait(b,variations[i],16,5,78,75))
	for i in 3:
		var b:=_pick("",612+160*i,235,150,61,_select.bind("style",i),"style",17)
		var p:=draft.duplicate()
		p.style=i
		style_faces.append(_portrait(b,p,6,4,52,52))
	for i in 2:
		var b:=_pick(["Held","Heldin"][i],612+i*88,309,84,36,_select.bind("form",i),"form",16)
		b.tooltip_text="Figur · "+b.text
		form_buttons.append(b)
	_decor("split",788,312,10,30)
	for i in 3:
		var b:=_pick(["Natur","Sterne","Streifen"][i],802+i*95,309,90,36,_select.bind("marks",i),"mark",15)
		b.tooltip_text=["Ohne Gesichtszeichen","Sterne auf den Wangen","Streifen auf den Wangen"][i]
		mark_buttons.append(b)
	for i in CHANNELS.size():
		var k:String=CHANNELS[i]
		var b:=_pick("",612+95*i,360,90,67,_channel.bind(k),"channel",16,k)
		channels.append(b)
	_decor("well",612,437,470,58)
	color_name=_text("",623,440,148,52,18,INK,true)
	for i in 5:
		var b:=_pick("",775+i*61,445,53,42,_swatch.bind(i),"swatch")
		swatches.append(b)
	_text("Dein Name",615,509,200,29,18,TEAL)
	_text("Weltname",857,509,200,29,18,TEAL)
	hero_name=_input_name("Reisender",612,542)
	world_name=_input_name(ISLAND_NAME+" "+str(slot),854,542)
	hero_name.text_submitted.connect(func(_t):world_name.grab_focus())
	world_name.text_submitted.connect(func(_t):world_name.release_focus())
	_pick("Zufall",612,607,153,55,_randomize,"sea",19,"die").tooltip_text="Aussehen des gewählten Volkes auswürfeln"
	_pick("Welt erschaffen",781,605,301,59,_open.bind(slot,true),"go",22)
	shadow=_decor("shadow",153,571,321,75)
	hero=HERO.new()
	hero.profile=draft
	hero.created=true
	var mount:=ShaderMaterial.new()
	mount.shader=preload("res://portrait.gdshader")
	mount.set_shader_parameter("zoom",0.)
	hero.material=mount
	_place(page,hero,70,119,974,1062)
	hero.scale=Vector2(.5,.5)
	hero.yaw=-.31
	_pick("",93,632,58,48,_turn.bind(-1),"sea",18,"left").tooltip_text="Nach links drehen"
	var walk:=_pick("Gehen",161,632,119,48,_walk,"nav",18)
	walk.name="Walk"
	_pick("",290,632,58,48,_turn.bind(1),"sea",18,"right").tooltip_text="Nach rechts drehen"
	zoom_button=_pick("Porträt",372,632,157,48,_zoom,"nav",18,"zoom")
	_paint()

func _turn(direction:int):
	if turn_motion and turn_motion.is_valid():
		turn_motion.kill()
	else:
		turn_target=hero.yaw
	turn_target+=direction*PI*.25
	turn_motion=hero.create_tween().set_trans(Tween.TRANS_SINE)
	turn_motion.tween_property(hero,"yaw",turn_target,.24)

func _walk():
	hero.greeting=0.
	hero.walking=not hero.walking
	page.get_node("Walk").text="Stehen" if hero.walking else "Gehen"

func _zoom():
	hero.greeting=0.
	closeup=not closeup
	zoom_button.text="Ganzkörper" if closeup else "Porträt"
	zoom_button.pictogram="out" if closeup else "zoom"
	shadow.visible=not closeup
	var cam:=hero.get_child(0).get_camera_3d() as Camera3D
	if zoom_motion and zoom_motion.is_valid():zoom_motion.kill()
	zoom_motion=hero.create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	zoom_motion.tween_property(hero,"position:y",103. if closeup else 119.,.22)
	zoom_motion.tween_property(hero.material,"shader_parameter/zoom",1. if closeup else 0.,.22)
	zoom_motion.tween_property(cam,"size",1.49 if closeup else 2.26,.22)
	zoom_motion.tween_property(cam,"position:y",1.37 if closeup else .95,.22)

func _randomize():
	# The species is a deliberate choice. Vary only its appearance.
	var last_style:int=draft.style
	draft.style=(last_style+randi_range(1,2))%3
	draft.marks=randi_range(0,2)
	if not closeup and not hero.walking:hero.greeting=1.
	for key in CHANNELS:
		draft[key]=randi_range(0,TONE_NAMES[draft.kind].size()-1 if key=="tone" else 4)
	_paint()

func _select(key:String,i:int):
	if key in ["kind","form"]:
		var kind:int=i if key=="kind" else draft.kind
		var form:int=i if key=="form" else draft.form
		draft=variations[kind+4*form]
		hero.profile=draft
		hero.greeting=0.
	else:
		draft[key]=i
	_paint()

func _swatch(i:int):
	_select(channel,i)

func _channel(key:String):
	channel=key
	_paint_colors()

func _paint_colors():
	var names:Array=["Haut","Augen","Haare","Jacke","Halstuch"]
	if draft.kind==1:
		names[0]="Schuppen"
		names[2]="Kamm"
	elif draft.kind>1:
		names[0]="Fell"
		names[2]="Mähne" if draft.kind==2 else "Schopf"
	for i in channels.size():
		var button:PICK=channels[i]
		var key:String=CHANNELS[i]
		button.text=names[i]
		button.pixels=15 if names[i].length()>7 else 16
		button.chosen=channel==key
		button.tint=HERO.color_for(draft,key)
		button.queue_redraw()
	var colors:Array=TONE_NAMES[draft.kind] if channel=="tone" else COLOR_NAMES[channel]
	color_name.text=colors[draft[channel]]
	for i in swatches.size():
		var button:PICK=swatches[i]
		button.visible=i<colors.size()
		if not button.visible:continue
		button.position.x=775+i*61+(5-colors.size())*30
		var data:=draft.duplicate()
		data[channel]=i
		button.tint=HERO.color_for(data,channel)
		button.chosen=draft[channel]==i
		button.tooltip_text=colors[i]
		button.queue_redraw()

func _update_face(face:HERO,appearance:Dictionary,selected:bool):
	var b:PICK=face.get_parent()
	b.chosen=selected
	b.queue_redraw()
	if face.profile==appearance:return
	face.profile=appearance.duplicate()
	face.refresh()
	face.get_child(0).render_target_update_mode=SubViewport.UPDATE_ONCE

func _paint():
	hero_name.placeholder_text=HERO.traveller(draft)
	hero.refresh()
	_paint_colors()
	for i in form_buttons.size():
		form_buttons[i].chosen=draft.form==i
		form_buttons[i].queue_redraw()
	for i in mark_buttons.size():
		mark_buttons[i].chosen=draft.marks==i
		mark_buttons[i].queue_redraw()
	for i in portrait_list.size():
		var button:PICK=portrait_list[i].get_parent()
		button.text=["Mensch","Echse","Löwin","Äffin"][i] if draft.form==1 else ["Mensch","Echse","Löwe","Affe"][i]
		_update_face(portrait_list[i],variations[i+4*draft.form],draft.kind==i)
	for i in style_faces.size():
		var look:=draft.duplicate()
		look.style=i
		var b:PICK=style_faces[i].get_parent()
		b.text=HERO.STYLES[HERO.model_index(draft)][i]
		b.tooltip_text=["Frisur","Kamm","Mähne","Schopf"][draft.kind]+" · "+b.text
		_update_face(style_faces[i],look,draft.style==i)

func _input(event):
	if not creating or busy:return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		var field:=get_viewport().gui_get_focus_owner()
		if field is LineEdit:
			field.release_focus()
		else:
			_show_menu()
	elif event is InputEventMouseButton:
		var inside:bool=hero.get_global_rect().has_point(event.position) and event.position.y<zoom_button.global_position.y
		if event.button_index==MOUSE_BUTTON_LEFT:
			dragging=event.pressed and inside
			if dragging and turn_motion and turn_motion.is_valid():turn_motion.kill()
		elif inside and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			if closeup!=(event.button_index==MOUSE_BUTTON_WHEEL_UP):_zoom()
	elif event is InputEventMouseMotion and dragging:
		hero.yaw+=event.relative.x*.012/page.scale.x

func _open(slot:int,fresh:bool) -> void:
	if busy or fresh==FileAccess.file_exists(_path(slot)):
		return
	busy=true
	creating=false
	var island=ISLAND.instantiate()
	island.save_path=_path(slot)
	if fresh:
		draft.traveller=hero_name.text.strip_edges()
		draft.world=world_name.text.strip_edges()
		if draft.world.is_empty():
			draft.world=world_name.placeholder_text
		island.profile=draft.duplicate()
	island.menu_requested.connect(_return_to_menu.bind(island))
	add_child(island)
	page.get_parent().queue_free()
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
