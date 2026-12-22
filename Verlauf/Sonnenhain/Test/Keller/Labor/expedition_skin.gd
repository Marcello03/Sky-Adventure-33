extends RefCounted

const FIELD := preload("res://field_skin.gd")
const UI := preload("res://interface.gd")
const INK := Color("#192333")
const BRASS := Color("#e6a44c")
const CREAM := Color("#ffe5a0")

static func cut(c: Control, rect: Rect2, r: float, color: Color) -> void:
	var a := rect.position
	var b := rect.end
	c.draw_colored_polygon(PackedVector2Array([a+Vector2(r,0),Vector2(b.x-r,a.y),Vector2(b.x,a.y+r),b-Vector2(0,r),b-Vector2(r,0),Vector2(a.x+r,b.y),Vector2(a.x,b.y-r),a+Vector2(0,r)]), color)

static func pin(c: Control, at: Vector2, radius: float) -> void:
	for i in 3:
		var r := radius-i*2.0
		var d := Vector2(r,0)
		var h := Vector2(0,r)
		c.draw_colored_polygon(PackedVector2Array([at-d,at-h,at+d,at+h]),[INK,BRASS,Color("#67efdf")][i])

static func paint(c: Control, leather: bool) -> void:
	var rect := Rect2(Vector2.ZERO,c.size)
	var w := c.size.x
	var h := c.size.y
	cut(c,Rect2(2,6,w,h),15,Color("#10142188"))
	cut(c,rect,15,INK)
	cut(c,rect.grow(-3),13,Color("#ae6639") if leather else Color("#598697"))
	cut(c,rect.grow(-6),11,Color("#613528") if leather else Color("#1e394c"))
	if leather:
		for x in [11,w-11]:
			c.draw_dashed_line(Vector2(x,52),Vector2(x,h-17),Color("#c28956"),1.4,4)
	cut(c,Rect2(-3,1,w+6,48),12,INK)
	cut(c,Rect2(0,3,w,43),10,BRASS)
	cut(c,Rect2(1,5,w-2,39),9,Color("#733822") if leather else Color("#164252"))
	cut(c,Rect2(3,6,w-6,31),7,Color("#99532f") if leather else Color("#246274"))
	c.draw_line(Vector2(12,7),Vector2(w-12,7),Color("#ffffff4b"),2)
	for x in [19,w-19]:
		pin(c,Vector2(x,24),10)
		pin(c,Vector2(x,h-13),6)

static func card(parent: Control, title: String, width: int, leather := false) -> VBoxContainer:
	var body := UI.card(parent)
	var c := body.get_parent() as PanelContainer
	var empty := StyleBoxEmpty.new()
	empty.set_content_margin_all(16)
	empty.content_margin_top=0
	c.add_theme_stylebox_override("panel",empty)
	c.draw.connect(paint.bind(c,leather))
	body.custom_minimum_size.x=width
	body.add_theme_constant_override("separation",8)
	var label := UI.title(body,title,22)
	label.custom_minimum_size.y=48
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_shadow_color",INK)
	label.add_theme_constant_override("shadow_offset_y",2)
	FIELD.display(label,Color("#fff3cf"))
	return body

static func style(bg:String, edge:String, radius:=7) -> StyleBoxFlat:
	var box := UI.panel(bg,edge,radius)
	box.set_content_margin_all(4)
	box.border_width_bottom=3
	box.corner_detail=1
	return box

static func button(b:Button, selected:=false, leather:=false) -> void:
	var base := style("#42251e","#a3663d") if leather else style("#132937","#456777")
	b.add_theme_stylebox_override("normal",style("#22655e","#ffc353") if selected else base)
	b.add_theme_stylebox_override("hover",style("#257978","#ffe6a0"))
	b.add_theme_stylebox_override("pressed",style("#b95a2e","#fff0af"))
	b.add_theme_stylebox_override("disabled",style("#453e39","#726455"))
	b.add_theme_color_override("font_color",Color("#fff4d9"))
	b.add_theme_font_override("font",FIELD.FONT)
	b.add_theme_font_size_override("font_size",15)
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
