
extends CanvasLayer

var panel: PanelContainer
var stats: Label
var elapsed: float = 0.0

func _ready() -> void:
	layer = 100

	panel = PanelContainer.new()
	panel.position = Vector2(16, 16)
	panel.custom_minimum_size = Vector2(290, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.055, 0.075, 0.92)
	style.set_corner_radius_all(8)
	style.set_border_width_all(1)
	style.border_color = Color(0.35, 0.55, 0.4, 0.8)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12

	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	stats = Label.new()
	stats.add_theme_font_size_override("font_size", 14)
	stats.add_theme_color_override(
		"font_color", Color(0.85, 0.95, 0.85)
	)
	stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(stats)

	panel.hide()

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_F3:
				panel.visible = not panel.visible
				if panel.visible:
					_update_stats()

func _process(delta: float) -> void:
	if not panel.visible:
		return

	elapsed += delta
	if elapsed >= 0.25:
		elapsed = 0.0
		_update_stats()

func _update_stats() -> void:
	var fps := Engine.get_frames_per_second()
	var frame_ms := 1000.0 / maxf(float(fps), 1.0)

	var nodes := Performance.get_monitor(
		Performance.OBJECT_NODE_COUNT
	)
	var draws := Performance.get_monitor(
		Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME
	)
	var objects := Performance.get_monitor(
		Performance.RENDER_TOTAL_OBJECTS_IN_FRAME
	)
	var memory := Performance.get_monitor(
		Performance.MEMORY_STATIC
	) / 1048576.0
	var physics := Performance.get_monitor(
		Performance.PHYSICS_3D_ACTIVE_OBJECTS
	)

	stats.text = (
		"SKY ADVENTURE | DEBUG\n"
		+ "──────────────────────\n"
		+ "FPS: %d\n" % fps
		+ "Frame-Zeit: %.2f ms\n" % frame_ms
		+ "Szenenknoten: %d\n" % int(nodes)
		+ "Draw Calls: %d\n" % int(draws)
		+ "Render-Objekte: %d\n" % int(objects)
		+ "Speicher: %.1f MB\n" % memory
		+ "Aktive Physikobjekte: %d\n" % int(physics)
		+ "──────────────────────\n"
		+ "F3 - Anzeige umschalten"
	)
