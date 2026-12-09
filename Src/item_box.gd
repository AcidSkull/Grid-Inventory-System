extends TextureRect
class_name ItemBox

signal item_picked_up(item: ItemBox)

var held_item: ItemEntry

func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("pickup_item") and InventoryManager.picked_item == null:
		pick_up()
		accept_event()

func setup(item: ItemEntry, x: int, y: int, cell_size: int) -> void:
	held_item = item
	texture = held_item.texture
	
	position = Vector2(x, y) * cell_size
	size = Vector2(item.width, item.height) * cell_size
	
	held_item.update.connect(_on_update)

func pick_up() -> void:
	item_picked_up.emit(self)
	hide()

func _on_update() -> void:
	pass
