extends Resource
class_name InventoryData

signal contents_changed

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
	if item == null or item_quantity <= 0: return
	if cells.is_empty(): setup_cells()
	
	var remaining := item_quantity
	var visited := {}
	
	for y in range(rows):
		for x in range(cols):
			var entry: ItemEntry = cells[x][y]
			if entry == null or visited.has(entry): continue
			
			visited[entry] = true
			if not entry.compare_item(item) or entry.is_stack_full(): continue
			
			remaining = entry.add(remaining)
			entry.update.emit()
			if remaining <= 0: return 
	
	var placed_new: bool = false
	while remaining > 0:
		var cords: Vector2i = check_for_free_spot(item)
		if cords.x == -1: return
		
		var entry := ItemEntry.new(item)
		entry.quantity = 0
		remaining = entry.add(remaining)
		
		place_item(entry, cords)
		placed_new = true
		entry.update.emit() 
	
	if placed_new:
		contents_changed.emit()

func check_for_free_spot(item: Item) -> Vector2i:
	for y in range(rows - item.height + 1):
		for x in range(cols - item.width + 1):
			if is_area_free(x, y, item.width, item.height):
				return Vector2i(x, y)
	return Vector2i(-1, -1)

func is_area_free(start_x: int, start_y: int, w: int, h: int) -> bool:
	for x in range(start_x, start_x + w):
		for y in range(start_y, start_y + h):
			if cells[x][y] != null:
				return false
	return true

func check_for_stack_target(item: ItemEntry, origin: Vector2i) -> ItemEntry:
	if origin.x < 0 or origin.y < 0 or origin.x >= cols or origin.y >= rows: return null
	
	var entry: ItemEntry = cells[origin.x][origin.y]
	if entry == null or entry == item: return null
	if item.is_stack_full(): return null
	if not entry.compare_item_entry(item) or entry.is_stack_full(): return null
	if search_for_item(entry) != origin: return null
	return entry

func can_place_item_here(item: ItemEntry, coords: Vector2i) -> bool:
	if coords.x < 0 or coords.y < 0: return false
	if coords.x + item.width > cols: return false
	if coords.y + item.height > rows: return false
	
	for x in range(coords.x, coords.x + item.width):
		for y in range(coords.y, coords.y + item.height):
			var entry: ItemEntry = cells[x][y]
			if entry == item: continue
			if entry != null: 
				return false
	return true

func place_item(item: ItemEntry, cords: Vector2i) -> void:
	for x in range(cords.x, cords.x + item.width):
		for y in range(cords.y, cords.y + item.height):
			cells[x][y] = item

func search_for_item(item: ItemEntry) -> Vector2i:
	for y in range(rows):
		for x in range(cols):
			if cells[x][y] == item:
				return Vector2i(x, y)
	return Vector2i(-1, -1)

func remove_item(item: ItemEntry) -> void:
	var coords := search_for_item(item)
	if coords.x == -1: return
	
	for x in range(coords.x, coords.x + item.width):
		for y in range(coords.y,  coords.y + item.height):
			cells[x][y] = null
