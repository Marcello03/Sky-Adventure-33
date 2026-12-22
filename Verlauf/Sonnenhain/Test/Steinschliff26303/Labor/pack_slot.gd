extends Button

signal received(index: int, item: String)
signal ingredient_received(item: String)

var item := ""
var accepted_item := ""
var index := -1
var item_texture: Texture2D

func _get_drag_data(_position: Vector2) -> Variant:
	if item.is_empty():
		return null
	var preview := TextureRect.new()
	preview.texture = item_texture
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.size = Vector2(57, 57)
	set_drag_preview(preview)
	return {"rucksack_item": item}

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	if not data is Dictionary or not data.get("rucksack_item") is String:
		return false
	return index >= 0 or (not accepted_item.is_empty() and accepted_item == data.rucksack_item)

func _drop_data(position: Vector2, data: Variant) -> void:
	if _can_drop_data(position, data):
		if index >= 0:
			received.emit(index, data.rucksack_item)
		else:
			ingredient_received.emit(data.rucksack_item)
