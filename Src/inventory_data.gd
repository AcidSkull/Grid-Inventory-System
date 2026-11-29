extends Resource
class_name InventoryData

@export var rows: int = 1
@export var cols: int = 1

var cells: Array = []

func setup_cells() -> void:
	cells.clear()
	for x in range(cols):
		cells.append([])
		for y in range(rows):
			cells[x].append(null)

func add_item(item: Item, item_quantity: int = 1) -> void:
	if cells.is_empty() or item == null: return
	
	var item_to_add := ItemEntry.new(item)
	item_to_add.quantity = item_quantity
	
	for row in cells:
		for cell in row:
			if cell == null or !cell.compare_item(item) or cell.is_stack_full(): continue
			if cell.add(item_to_add.quantity) <= 0: 
				item_to_add.update.emit()
				return
	
	var cords: Vector2i = check_for_free_spot(item)
	if cords.x != -1:
		for row in range(cords.x, cords.x + item.width):
			for col in range(cords.y, cords.y + item.height):
				cells[row][col] = item_to_add
	
	item_to_add.update.emit()

func check_for_free_spot(item: Item) -> Vector2i:
	for x in range(cols - item.width + 1):
		for y in range(rows - item.height + 1):
			if is_area_free(x, y, item.width, item.height):
				return Vector2i(x, y)
	return Vector2i(-1, -1)

func is_area_free(start_x: int, start_y: int, w: int, h: int) -> bool:
	for x in range(start_x, start_x + w):
		for y in range(start_y, start_y + h):
			if cells[x][y] != null:
				return false
	return true
