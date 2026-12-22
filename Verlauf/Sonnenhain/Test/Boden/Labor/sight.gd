extends Control

var hit := false
var power := 0.0
func _draw() -> void:
	var c := size*.5
	if hit:
		for i in 4:
			var ray := Vector2.RIGHT.rotated(PI*.25+i*PI*.5)
			draw_line(c+ray*9,c+ray*17,Color("#3d2540"),5,true)
			draw_line(c+ray*9,c+ray*17,Color("#fff3a5"),3,true)
		return
	var cyan := Color("#68ffe1") if power>=1 else Color("#ffbe52")
	for i in 2:
		var a := PI*.66 + PI*i
		draw_arc(c,20,a,a+2.1,28,Color("#112437"),6,true)
		if power>0:
			draw_arc(c,20,a,a+2.1*power,28,cyan,3,true)
	for i in 3:
		var p := c+Vector2(0,10+i*6)
		draw_line(p-Vector2(3,0),p+Vector2(3,0),Color.WHITE,1)
