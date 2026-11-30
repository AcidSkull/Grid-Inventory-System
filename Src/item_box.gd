extends TextureRect
class_name ItemBox

var held_item: ItemEntry

func setup(item: ItemEntry, x: int, y: int) -> void:
	held_item = item
	texture = held_item.texture
	
	move(x, y)
	
	held_item.update.connect(_on_update)

func move(x: int, y: int) -> void:
	position.x = x * InventoryManager.CELL_SIZE
	position.y = y * InventoryManager.CELL_SIZE

func _on_update() -> void:
	pass
