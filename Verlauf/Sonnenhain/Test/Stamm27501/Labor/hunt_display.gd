extends Control

var game:Node3D
const AMBER=Color("#ffb748")
const INK=Color("#172e43")

func _process(_delta:float) -> void:
	visible=game.woodland and not game.dead and not is_instance_valid(game.panel) and is_instance_valid(game.venture_actors)
	if visible: queue_redraw()

func _draw() -> void:
	if not game.woodland or not is_instance_valid(game.venture_actors): return
	var center:=size*.5
	for actor in game.venture_actors.get_children():
		if actor==game.salvage_chest or actor.hp<=0: continue
		var offset:Vector3=actor.position-game.player.position
		if actor.boss and game.player.position.z< -5:
			var left:=Vector2(center.x-145,41)
			draw_rect(Rect2(left-Vector2(4,4),Vector2(298,19)),INK)
			draw_rect(Rect2(left,Vector2(290.0*actor.hp/actor.full_health,11)),Color("#ff7756") if actor.furious else Color("#b7da58"))
			var label:String="Dornfang   %d / %d"%[actor.hp,actor.full_health]
			draw_string_outline(ThemeDB.fallback_font,left-Vector2(0,9),label,HORIZONTAL_ALIGNMENT_CENTER,290,19,5,INK)
			draw_string(ThemeDB.fallback_font,left-Vector2(0,9),label,HORIZONTAL_ALIGNMENT_CENTER,290,19,Color.WHITE)
		var time:float=actor.draw if actor.shooter else actor.tell
		if time<=0 and actor.rush<=0: continue
		var local:Vector3=game.player.global_basis.inverse()*offset
		var angle:=Vector2(local.x,local.z).angle()
		var tint:=AMBER if time>.3 else Color("#ff6045")
		draw_arc(center,76,angle-.2,angle+.2,16,INK,10,true)
		draw_arc(center,76,angle-.2,angle+.2,16,tint,5,true)
	if game.guard_time>0:
		draw_arc(center,39,0,TAU*game.guard_time/.85,48,Color("#6bffdd") if game.guard_time>=.54 else Color.WHITE,4,true)
