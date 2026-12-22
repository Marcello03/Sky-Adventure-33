extends Control

const INK := Color("#101923")
const GOLD := Color("#edaf50")
const LIGHT := Color("#ffebac")
const CRAFT := preload("res://crafting.gd")
var worn := []
var selected := -1
var second := -1
var life := -1
var stamina := -1

func sync(index: int, other: int, hp: int, power: int) -> void:
	if other != second or index != selected or hp != life or power != stamina:
		selected = index
		second = other
		life = hp
		stamina = power
		queue_redraw()

func plate(x: float,y: float,w: float,h: float,r: float,c: Color) -> void:
	var points := PackedVector2Array([Vector2(x+r,y),Vector2(x+w-r,y),Vector2(x+w,y+r),Vector2(x+w,y+h-r),Vector2(x+w-r,y+h),Vector2(x+r,y+h),Vector2(x,y+h-r),Vector2(x,y+r)])
	draw_colored_polygon(points,c)

func gem(x: float,y: float,r: float,c: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r),Vector2(x-r,y)]),c)

func set_armor(parts: Array) -> void:
	if worn != parts:
		worn = parts.duplicate()
		queue_redraw()

func _draw() -> void:
	# The four sockets extend the right end of the belt.
	plate(664,37,207,54,12,INK)
	plate(666,39,203,50,11,GOLD)
	plate(668,41,199,46,10,Color("#395666"))
	for i in CRAFT.WEAR.size():
		var x := 687+i*44
		var key: String = CRAFT.WEAR[i]
		if key=="armor":
			key=CRAFT.breastplate(worn)
		var active := key in worn
		plate(x,43,42,42,6,Color("#43ddc3") if active else INK)
		plate(x+2,45,38,38,5,Color("#163443") if active else Color("#1e2836"))
		draw_texture_rect(CRAFT.icon(key),Rect2(x+1,44,40,40),false,Color.WHITE if active else Color(.7,.8,.9,.34))
	# Recessed enamel sockets and a brass spine.
	plate(21,32,646,65,16,INK)
	plate(23,34,642,59,14,GOLD)
	plate(25,36,638,55,12,Color("#395666"))
	plate(28,39,632,51,10,INK)
	for i in 10:
		var x := 36+i*62
		if i%2==0:
			plate(x-1,35,122,56,8,Color("#d09543") if i/2==selected/2 else Color("#608794"))
		var on := i==selected
		if i==second:
			plate(x-1,34,58,58,10,Color("#46e9db"))
		if on:
			plate(x-3,30,62,67,11,INK)
			plate(x-1,32,58,62,10,GOLD)
			plate(x,33,56,55,9,LIGHT)
			gem(x+28,95,8,INK)
			gem(x+28,94,6,GOLD)
			gem(x+28,93,3,LIGHT)
		plate(x+1,37,54,52,8,Color("#9d5526" if on else "#547384"))
		plate(x+3,38,50,48,7,Color("#482a20" if on else "#101d2b"))
		plate(x+4,42,48,43,6,Color("#ac6029" if on else "#203344"))
		plate(x+5,57,46,27,5,Color("#c37a30" if on else "#294355"))
	for x in [21,667]:
		gem(x,63,21,INK)
		gem(x,62,18,GOLD)
		gem(x,60,15,LIGHT)
		gem(x,61,13,INK)
		gem(x,61,10,Color("#118d98"))
		gem(x,58,7,Color("#64f6d7"))
		gem(x,56,3,Color.WHITE)
	# Health and sprint in a raised central crest.
	plate(110,2,468,32,12,INK)
	plate(112,4,464,28,11,GOLD)
	plate(114,6,460,26,10,Color("#1b2b38"))
	for i in 8:
		var x := 139+i*23
		var full := i<life
		draw_set_transform(Vector2(x,19))
		draw_colored_polygon(PackedVector2Array([Vector2(-9,-4),Vector2(-6,-7),Vector2(-3,-7),Vector2(0,-4),Vector2(3,-7),Vector2(6,-7),Vector2(9,-4),Vector2(9,0),Vector2(0,9),Vector2(-9,0)]),Color("#fc5445" if full else "#4a5962"))
		if full:
			draw_line(Vector2(-6,-3),Vector2(-3,-4),LIGHT,2)
			draw_line(Vector2(0,7),Vector2(7,0),Color("#be283a"),2)
	draw_set_transform(Vector2.ZERO)
	plate(368,12,190,14,5,INK)
	for i in 10:
		var fill := clampf((stamina-10*i)*.1,0,1)
		draw_rect(Rect2(372+i*18,14,16,10),Color("#354955"))
		if fill>0:
			draw_rect(Rect2(372+i*18,14,16*fill,10),Color("#21bfa7"))
			draw_rect(Rect2(372+i*18,14,16*fill,3),Color("#96ffd1"))
	gem(344,19,19,GOLD)
	gem(344,19,16,INK)
	draw_colored_polygon(PackedVector2Array([Vector2(345,8),Vector2(337,20),Vector2(343,20),Vector2(341,30),Vector2(352,16),Vector2(346,16),Vector2(349,8)]),LIGHT)
