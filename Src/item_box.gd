extends TextureRect
class_name ItemBox

var held_item: ItemEntry

func setup(item: ItemEntry, x: int, y: int) -> void:
	held_item = item
	texture = held_item.texture
	
	move(x, y)
	
	held_item.update.connect(_on_update)

func move(row: int, col: int) -> void:
	position.x = col * InventoryManager.CELL_SIZE
	position.y = row * InventoryManager.CELL_SIZE

func _on_update() -> void:
	pass
