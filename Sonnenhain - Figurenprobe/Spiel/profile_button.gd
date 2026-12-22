extends Button
## Native button behaviour with a cut brass bezel drawn at the current UI scale.
const GOLD := Color("#ffc452")
const BRASS := Color("#97612c")
const DARK := Color("#4b2f22")
const TEAL := Color("#0a5162")
const PAPER := Color("#fff1c1")
const WHITE := Color("#fffbe7")

var kind := "style"
var pictogram := ""
var chosen := false
var tint := Color.WHITE
var edge := 8.0
var pixels := 18

func _init():
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var blank:=StyleBoxEmpty.new()
	for state in ["normal","hover","pressed","hover_pressed","disabled","focus"]:
		add_theme_stylebox_override(state,blank)
	# Keep the original text for keyboard and screen-reader navigation.
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
		add_theme_color_override(state, Color.TRANSPARENT)
	add_theme_font_size_override("font_size",12)
	clip_text=true
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)

func _cut(r:Rect2,corner:float,top:Color,bottom:Color):
	var a:=r.position
	var z:=r.end
	var c:=minf(corner, minf(r.size.x,r.size.y)*.49)
	var pts:=PackedVector2Array([
		Vector2(a.x+c,a.y), Vector2(z.x-c,a.y), Vector2(z.x,a.y+c),
		Vector2(z.x,z.y-c), Vector2(z.x-c,z.y), Vector2(a.x+c,z.y),
		Vector2(a.x,z.y-c), Vector2(a.x,a.y+c)])
	draw_polygon(pts,PackedColorArray([top,top,top,bottom,bottom,bottom,bottom,top]))

func _plate(r:Rect2,top:Color,bottom:Color,accent:bool,hot:bool):
	_cut(Rect2(r.position+Vector2(0,3),r.size),edge,Color("#5b331a70"),Color("#441e1290"))
	_cut(r,edge,Color("#ac7936") if accent else Color("#916d3d"),DARK)
	if accent:
		_cut(r.grow(-2),edge-1,Color("#fff6ad"),Color("#d98828"))
		_cut(r.grow(-5),edge-3,Color("#ad6323"),Color("#fff199"))
		_cut(r.grow(-6),edge-4,top,bottom)
	else:
		_cut(r.grow(-2),edge-1,top,bottom)
	var y:=r.position.y+(7 if accent else 3)
	draw_line(Vector2(r.position.x+edge+2,y),Vector2(r.end.x-edge-2,y),Color(1,.99,.76,.57),1.5)
	if hot:
		_cut(r.grow(-2),edge-1,Color(1,1,.84,.18),Color(1,.94,.6,.08))

func _caption(center:Vector2,ink:Color,outline:Color=Color.TRANSPARENT):
	var f:=get_theme_font("font")
	var w:=f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x
	var at:=(center+Vector2(-w*.5,(f.get_ascent(pixels)-f.get_descent(pixels))*.5)).round()
	if outline.a>0:
		draw_string_outline(f,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,4,outline)
	else:
		draw_string(f,at+Vector2(0,1),text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,Color(1,1,.9,.55))
	draw_string(f,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,ink)

func _tick(center:Vector2,radius:float):
	var line:=PackedVector2Array([center+Vector2(-.8,-.09)*radius,center+Vector2(-.22,.5)*radius,center+Vector2(.85,-.58)*radius])
	draw_polyline(line,Color("#482f23"),5.3,true)
	draw_polyline(line,WHITE,2.8,true)

func _diamond(at:Vector2,rad:float,ink:Color):
	draw_colored_polygon(PackedVector2Array([at+Vector2.UP*rad,at+Vector2.RIGHT*rad,at+Vector2.DOWN*rad,at+Vector2.LEFT*rad]),ink)

func _emblem(center:Vector2):
	# Pictograms use the actual colours of this draft.
	var line:=Color("#50392d")
	var shade:=tint.darkened(.29)
	var light:=tint.lightened(.38)
	draw_set_transform(center)
	match pictogram:
		"tone":
			_cut(Rect2(-14,-13,28,27),7,line,line)
			_cut(Rect2(-12,-11,24,23),6,light,tint)
			for dx in [-5,5]:
				draw_rect(Rect2(dx-1.5,-3,3,5),line)
			draw_polyline(PackedVector2Array([Vector2(-4,5),Vector2(0,6),Vector2(4,5)]),line,1.7,true)
		"eyes":
			draw_colored_polygon(PackedVector2Array([Vector2(-19,-4),Vector2(-5,-12),Vector2(6,-12),Vector2(19,-4),Vector2(10,9),Vector2(0,12),Vector2(-11,9)]),line)
			draw_colored_polygon(PackedVector2Array([Vector2(-16,-3),Vector2(-5,-9),Vector2(5,-9),Vector2(16,-3),Vector2(9,7),Vector2(0,10),Vector2(-9,7)]),WHITE)
			draw_circle(Vector2.ZERO,10,shade)
			draw_circle(Vector2(0,1),8,tint)
			draw_circle(Vector2(0,-1),4.5,line)
			draw_circle(Vector2(-3,-4),2.5,Color.WHITE)
		"hair":
			var tuft:=PackedVector2Array([Vector2(-16,9),Vector2(-15,-4),Vector2(-6,-12),Vector2(-6,-7),Vector2(9,-15),Vector2(6,-8),Vector2(17,-9),Vector2(10,4),Vector2(-3,12),Vector2(-2,6)])
			draw_colored_polygon(tuft,tint)
			draw_colored_polygon(PackedVector2Array([Vector2(-15,8),Vector2(-10,-2),Vector2(8,-14),Vector2(-2,0)]),light)
			tuft.append(tuft[0])
			draw_polyline(tuft,line,1.6,true)
		"coat":
			var shape:=PackedVector2Array([Vector2(-7,-12),Vector2(-17,-7),Vector2(-14,2),Vector2(-10,1),Vector2(-10,12),Vector2(10,12),Vector2(10,1),Vector2(14,2),Vector2(17,-7),Vector2(7,-12),Vector2(0,-5)])
			draw_colored_polygon(shape,tint)
			shape.append(shape[0])
			draw_polyline(shape,line,2,true)
			draw_line(Vector2(0,-5),Vector2(0,12),shade,2)
			draw_rect(Rect2(-10,4,20,4),line)
			_diamond(Vector2(0,6),4,GOLD)
		"scarf":
			var form:=PackedVector2Array([Vector2(-17,-9),Vector2(-11,-12),Vector2(11,-10),Vector2(16,-6),Vector2(12,0),Vector2(13,12),Vector2(5,9),Vector2(4,4),Vector2(-1,10),Vector2(-14,1)])
			draw_colored_polygon(form,tint)
			draw_colored_polygon(PackedVector2Array([Vector2(-15,-7),Vector2(10,-2),Vector2(-1,8)]),shade)
			form.append(form[0])
			draw_polyline(form,line,2,true)
			_diamond(Vector2(8,-3),5,GOLD)
	draw_set_transform(Vector2.ZERO)

func _icon(at:Vector2):
	var c:=WHITE
	draw_set_transform(at)
	match pictogram:
		"die":
			draw_set_transform(at,-.25)
			_cut(Rect2(-11,-11,22,22),4,c,Color("#ffe59a"))
			for p in [Vector2.ZERO,Vector2(-5,-5),Vector2(5,5),Vector2(-5,5),Vector2(5,-5)]:draw_circle(p,1.8,TEAL)
		"left","right":
			var sign_x:=1 if pictogram=="right" else -1
			for i in 2:
				var tip:=float(7-i*9)*sign_x
				draw_polyline(PackedVector2Array([Vector2(tip-7*sign_x,-9),Vector2(tip+2*sign_x,0),Vector2(tip-7*sign_x,9)]),c if i==0 else GOLD,3.5,true)
		"zoom","out":
			draw_line(Vector2(3,3),Vector2(11,11),GOLD,5,true)
			draw_arc(Vector2(-3,-3),8.7,0,TAU,24,c,2.5,true)
			draw_line(Vector2(-8,-3),Vector2(2,-3),c,2,true)
			if pictogram=="zoom":draw_line(Vector2(-3,-8),Vector2(-3,2),c,2,true)
	draw_set_transform(Vector2.ZERO)

func _draw():
	var r:=Rect2(Vector2.ZERO,size)
	var mid:=r.get_center()
	var hot:=is_hovered() or has_focus()
	if is_pressed():r.position.y+=2
	if has_focus():
		_cut(r.grow(3),edge+2,Color("#fff998"),Color("#ffab28"))
	match kind:
		"portrait":
			_plate(r,Color("#ffcf53") if chosen else Color("#568f98"),Color("#d57d24") if chosen else Color("#174356"),chosen,hot)
			var band:=Rect2(5,size.y-31,size.x-10,26)
			_cut(band,5,Color("#fff1ab") if chosen else Color("#173d4c"),Color("#ffcb55") if chosen else Color("#102e39"))
			_caption(band.get_center(),DARK if chosen else WHITE,Color.TRANSPARENT if chosen else TEAL)
			if chosen:
				_diamond(Vector2(9,11),14,BRASS)
				_diamond(Vector2(9,11),12,Color("#127973"))
				_tick(Vector2(9,11),7)
		"form":
			var chip:=r.grow(-1)
			_cut(chip,7,Color("#bb7c25") if chosen else Color("#c29b60"),BRASS if chosen else Color("#fffbdb"))
			_cut(chip.grow(-2),6,Color("#fff5b4") if chosen else Color("#fff6d8"),Color("#ffb640") if chosen else Color("#f6dba1"))
			if hot:_cut(chip.grow(-2),6,Color(1,1,1,.24),Color(1,1,1,.1))
			if chosen:
				_diamond(Vector2(9,mid.y),4,BRASS)
				_diamond(Vector2(size.x-9,mid.y),4,BRASS)
			_caption(mid,DARK)
		"mark":
			var chip:=r.grow(-1)
			_cut(chip,7,TEAL if chosen else Color("#c29b60"),Color("#79502b") if chosen else Color("#fffbdb"))
			_cut(chip.grow(-2),6,Color("#299e9e") if chosen else Color("#fff6d8"),Color("#157080") if chosen else Color("#f6dba1"))
			if hot:_cut(chip.grow(-2),6,Color(1,1,1,.22),Color(1,1,1,.1))
			if chosen:
				_diamond(Vector2(12,mid.y),4,GOLD)
				_diamond(Vector2(size.x-12,mid.y),4,GOLD)
			_caption(mid,WHITE if chosen else DARK,TEAL if chosen else Color.TRANSPARENT)
		"style","channel":
			_plate(r,Color("#40b6ae") if chosen else Color("#fff5ce"),Color("#117882") if chosen else Color("#ebce90"),chosen,hot)
			if kind=="channel":
				_emblem(Vector2(mid.x,25))
				_caption(Vector2(mid.x,51),WHITE if chosen else DARK,TEAL if chosen else Color.TRANSPARENT)
			else:
				_caption(mid+Vector2(24,0),WHITE if chosen else DARK,TEAL if chosen else Color.TRANSPARENT)
		"swatch":
			_cut(r,edge,Color("#197d83") if chosen else BRASS,TEAL if chosen else DARK)
			_cut(r.grow(-2),edge-1,Color("#fffeaf") if chosen else PAPER,Color("#ffa52c") if chosen else BRASS)
			var core:=r.grow(-5 if chosen else -3)
			_cut(core,5,tint.lightened(.4),tint.darkened(.45))
			_cut(core.grow(-4),3,tint,tint)
			if hot:_cut(core,5,Color(1,1,1,.26),Color(1,1,1,.12))
			if chosen:_tick(mid,10)
		_:
			var colors:Array={
				"go":[Color("#a0d83c"),Color("#438520"),Color("#38611e")],
				"nav":[Color("#37607a"),Color("#18384f"),Color("#102c37")],
				"sea":[Color("#42c4ce"),Color("#117792"),Color("#075468")]
			}[kind]
			_plate(r,colors[0],colors[1],true,hot)
			if pictogram!="":
				_icon(mid if text.is_empty() else Vector2(29,mid.y))
			if not text.is_empty():
				_caption(mid+Vector2(14 if pictogram!="" else 0,0),WHITE,colors[2])
			if kind=="go":
				for x in [21,size.x-21]:
					_diamond(Vector2(x,mid.y),7,colors[2])
					_diamond(Vector2(x,mid.y),5,PAPER)
					_diamond(Vector2(x,mid.y),2,GOLD)
