extends Control
## Die Kanten werden in der Entwurfsauflösung gezeichnet, einschliesslich der Fasen.
var variant: String
var tint: Color

func _init(style: String, color := Color.WHITE):
	variant = style
	tint = color
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _panel(r: Rect2, cut: float, top: Color, bottom: Color):
	var x = r.position.x
	var y = r.position.y
	var w = r.end.x
	var h = r.end.y
	var points = PackedVector2Array([Vector2(x+cut,y),Vector2(w-cut,y),Vector2(w,y+cut),Vector2(w,h-cut),Vector2(w-cut,h),Vector2(x+cut,h),Vector2(x,h-cut),Vector2(x,y+cut)])
	draw_polygon(points, PackedColorArray([top,top,top,bottom,bottom,bottom,bottom,top]))

func _curl(at: Vector2, flip: Vector2, ink: Color):
	var p:=PackedVector2Array()
	for v in [Vector2(0,23),Vector2(0,0),Vector2(22,0),Vector2(22,15),Vector2(10,15),Vector2(10,8)]:
		p.append(at+flip*v)
	draw_polyline(p,ink,4,true)

func _draw():
	var r:=Rect2(Vector2.ZERO,size)
	var mid:=size*.5
	match variant:
		"paper":
			for i in range(7,0,-1):
				_panel(Rect2(0,6,size.x,size.y).grow(i),18,Color(0.05,.1,.16,.035),Color(.1,.07,.08,.075))
			_panel(r,15,Color("#73542e"),Color("#452d25"))
			_panel(r.grow(-3),14,Color("#fff7bb"),Color("#c08a46"))
			_panel(r.grow(-6),11,Color("#cfaa62"),Color("#956132"))
			_panel(r.grow(-8),10,Color("#fff4cd"),Color("#ebcf96"))
			_panel(r.grow(-13),7,Color("#fff3cc"),Color("#fae4ac"))
			var rng:=RandomNumberGenerator.new()
			rng.seed=5020
			for i in 1100:
				var p:=Vector2(rng.randf_range(16,size.x-18),rng.randf_range(16,size.y-16))
				draw_rect(Rect2(p,Vector2(rng.randf_range(1,4),1)),Color(.46,.29,.12,.05))
			for s in [Vector2.ONE,Vector2(-1,1),Vector2(-1,-1),Vector2(1,-1)]:
				_curl(mid-(mid-Vector2(18,18))*s,s,Color("#caa262"))
		"banner":
			_panel(Rect2(0,3,size.x,size.y),13,Color("#a57943"),Color("#b18949"))
			_panel(r,13,Color("#116677"),Color("#104653"))
			_panel(r.grow(-2),12,Color("#49b4ae"),Color("#188286"))
			draw_line(Vector2(16,4),Vector2(size.x-16,4),Color("#97ddd0"),1.4)
			for sign_x in [1,-1]:
				_curl(mid+Vector2((23-mid.x)*sign_x,-10),Vector2(sign_x,1),Color("#f6dfa0"))
		"badge":
			_panel(r,10,Color("#ac8546"),Color("#fff5d4"))
			_panel(r.grow(-2),9,tint.darkened(.28),tint)
		"shadow":
			draw_set_transform(mid,0,Vector2(1,size.y/size.x))
			for i in 20:
				draw_circle(Vector2.ZERO,mid.x*(1-i*.035),Color(.06,.03,.09,.052))
		"wing":
			for sx in [-1,1]:
				draw_set_transform(mid,0,Vector2(sx,1))
				for i in 3:
					var width:float=mid.x-12-i*16
					var y:float=i*7-10
					var ps:=PackedVector2Array([Vector2(11,y),Vector2(width,y-4),Vector2(width-6,y+1),Vector2(11,y+5)])
					draw_colored_polygon(ps,Color("#734528"))
					draw_colored_polygon(PackedVector2Array([ps[0],ps[1],ps[2]-Vector2(0,2),ps[3]-Vector2(0,2)]),Color("#ffdb77"))
			draw_set_transform(mid,PI/4)
			for i in 3:
				var a:=float(14-i*3)
				var c:Color=[Color("#593324"),Color("#ffdc75"),Color("#0e7187")][i]
				draw_rect(Rect2(-a,-a,2*a,2*a),c)
			draw_rect(Rect2(-6,-6,8,8),Color("#9affef"))
		"gem":
			_panel(r,7,Color("#805c34"),Color("#fff8d8"))
			_panel(r.grow(-2),6,tint.lightened(.45),tint.darkened(.5))
			_panel(r.grow(-5),4,tint.lightened(.09),tint)
			draw_line(Vector2(8,4),Vector2(size.x-8,4),Color(1,1,1,.42),1.5)
		"tick":
			draw_polyline(PackedVector2Array([Vector2(0,5),Vector2(5,10),Vector2(15,0)]),Color("#292225"),6,true)
			draw_polyline(PackedVector2Array([Vector2(0,5),Vector2(5,10),Vector2(15,0)]),Color.WHITE,3,true)
		"split":
			draw_line(Vector2(4,0),Vector2(4,30),Color("#b98140"),1.5)
			draw_line(Vector2(6,0),Vector2(6,30),Color("#fffacc"),1.5)
			draw_set_transform(mid,PI/4)
			draw_rect(Rect2(-3,-3,6,6),Color("#bf8742"))
		"well":
			_panel(r,10,Color("#ae814d"),Color("#fff9d4"))
			_panel(r.grow(-2),9,Color("#daba79"),Color("#f0d899"))
			draw_line(Vector2(147,10),Vector2(147,52),Color("#b88b4d"),2)
			draw_line(Vector2(149,10),Vector2(149,52),Color("#fff0c3"),1)
		"ribbon":
			for side in [-1,1]:
				draw_set_transform(mid,0,Vector2(side,1))
				var xx:=mid.x
				var fold:=PackedVector2Array([Vector2(xx-72,-15),Vector2(xx,-15),Vector2(xx-13,8),Vector2(xx,32),Vector2(xx-72,32)])
				draw_colored_polygon(fold,Color("#134a55"))
				fold.append(fold[0])
				draw_polyline(fold,Color("#ac702e"),3,true)
				draw_colored_polygon(PackedVector2Array([Vector2(xx-72,32),Vector2(xx-72,14),Vector2(xx-29,22)]),Color("#0a303d"))
			draw_set_transform(Vector2.ZERO)
			var frame:=Rect2(28,0,size.x-56,56)
			_panel(frame,10,Color("#905126"),Color("#663f25"))
			_panel(frame.grow(-2),9,Color("#ffed9f"),Color("#d0842d"))
			_panel(frame.grow(-5),7,Color("#0c5860"),Color("#0c4655"))
			_panel(frame.grow(-7),6,Color("#46c3b1"),Color("#08727e"))
			draw_line(Vector2(42,8),Vector2(size.x-42,8),Color("#86e3c8"),1.6)
			for sx in [-1,1]:
				_curl(mid+Vector2(sx*210,-16),Vector2(-sx,1),Color("#ffdd89"))
