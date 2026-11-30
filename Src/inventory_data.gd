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
	
	var remaining := item_quantity
	
	for row in cells:
		for cell in row:
			if cell == null or !cell.compare_item(item) or cell.is_stack_full(): continue
			remaining = cell.add(remaining)
			cell.update.emit()
			if remaining <= 0: return 
	
	while remaining > 0:
		var cords: Vector2i = check_for_free_spot(item)
		if cords.x == -1: return
		
		var entry := ItemEntry.new(item)
		entry.quantity = mini(remaining, entry.max_quantity)
		remaining -= entry.quantity
		
		for x in range(cords.x, cords.x + item.width):
			for y in range(cords.y, cords.y + item.height):
				cells[x][y] = entry
		entry.update.emit() 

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
