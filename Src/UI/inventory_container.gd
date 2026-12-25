@tool
extends MarginContainer
class_name InventoryContainer

@export_category("Inventory scenes")
@export var inventory_cell_scene: PackedScene
@export var item_scene: PackedScene
@export var item_cursor: PackedScene

@export_category("Inventory cell colors")
@export var default_color: Color = self_modulate
@export var available_color: Color = Color.GREEN
@export var occupied_color: Color = Color.RED

@export_category("Inventory resources")
@export var inventory_type: inv_type:
	set(new_value):
		inventory_type = new_value
		notify_property_list_changed()
@export var inventory: InventoryData

@export_category("Testing")
@export var preview_width: int = 0:
	set(new_value):
		preview_width = new_value
		_build_cells(preview_width, preview_height)
@export var preview_height: int = 0:
	set(new_value):
		preview_height = new_value
		_build_cells(preview_width, preview_height)

@onready var cell_grid: GridContainer = $CellGrid
@onready var item_layer: Control = $ItemLayer

var CELL_SIZE: int = InventoryManager.CELL_SIZE

enum inv_type{
	NONE, PLAYER, STORAGE
}

func _ready() -> void:
	if Engine.is_editor_hint():
		_build_cells(preview_width, preview_height)
		return
	
	match inventory_type:
		inv_type.PLAYER:
			inventory = InventoryManager.player_inventory
		inv_type.STORAGE:
			inventory = InventoryManager.storage_inventory
	
	if inventory == null: return
	
	cell_grid.columns = inventory.cols
	_build_cells(inventory.rows, inventory.cols)
	
	inventory.contents_changed.connect(_refresh)
	inventory.setup_cells()
	
	setup_items()

func _process(_delta: float) -> void:
	if Engine.is_editor_hint(): return
	
	for c in cell_grid.get_children():
		c.self_modulate = default_color
	
	var item := InventoryManager.picked_item_entry
	if item == null or not is_mouse_inside(): return
	
	var origin := _get_drop_origin(item)
	var can_drop := inventory.check_for_stack_target(item, origin) != null or inventory.can_place_item_here(item, origin)
	_paint_area(origin, item.width, item.height, available_color if can_drop else occupied_color)

func _build_cells(rows: int, cols: int) -> void:
	if inventory_cell_scene == null or cell_grid == null or rows <= 0 or cols <= 0: return
	
	for i in range(rows * cols):
		cell_grid.add_child(inventory_cell_scene.instantiate())

func _paint_area(origin: Vector2i, w: int, h: int, color: Color) -> void:
	for dx in range(w):
		for dy in range(h):
			var x := origin.x + dx
			var y := origin.y + dy
			if x < 0 or y < 0 or x >= inventory.cols or y >= inventory.rows: continue
			_get_cell_node(x, y).self_modulate = color

func _refresh() -> void:
	for item in item_layer.get_children():
		item.queue_free()
	setup_items()

func _validate_property(property: Dictionary) -> void:
	match property.name:
		"inventory":
			if inventory_type != inv_type.NONE:
				property.usage = PROPERTY_USAGE_NO_EDITOR

func setup_items() -> void:
	var cells := inventory.cells
	var seen := {}
	
	for y in range(inventory.rows):
		for x in range(inventory.cols):
			var item = cells[x][y]
			if item == null or seen.has(item): continue
			
			seen[item] = true
			_place_item_scene(item, x, y)

func _place_item_scene(item: ItemEntry, x: int, y: int) -> void:
	var new_item_scene = item_scene.instantiate()
	item_layer.add_child(new_item_scene)
	new_item_scene.setup(item, x, y, CELL_SIZE)
	new_item_scene.item_picked_up.connect(_on_item_picked_up)

func is_mouse_inside() -> bool:
	return cell_grid.get_global_rect().has_point(get_global_mouse_position())

func _get_cell_node(x: int, y: int) -> Control:
	return cell_grid.get_child(y * inventory.cols + x)

func _get_drop_origin(item: ItemEntry) -> Vector2i:
	var item_size := Vector2(item.width, item.height) * CELL_SIZE
	var top_left := cell_grid.get_local_mouse_position() - item_size * 0.5
	return Vector2i((top_left / CELL_SIZE).round())

func _on_item_picked_up(item: ItemBox) -> void:
	var cursor := item_cursor.instantiate()
	add_child(cursor)
	cursor.setup(item.held_item, CELL_SIZE)
	
	InventoryManager.pick_up_item(item, inventory)

func try_drop(item: ItemEntry, one := false) -> bool:
	var origin := _get_drop_origin(item)
	var target := inventory.check_for_stack_target(item, origin)
	var moved := 1
	
	if target != null:
		var amount := 1 if one else item.quantity
		moved = amount - target.add(amount)
	else:
		var placed := ItemEntry.new(item.item, 1) if one else item
		if not inventory.can_place_item_here(placed, origin): return false
		if not one and InventoryManager.picked_inventory != null:
			InventoryManager.picked_inventory.remove_item(item)
		
		inventory.place_item(placed, origin)
		_place_item_scene(placed, origin.x, origin.y)
		if not one: return true
	
	item.quantity -= moved
	
	if item.quantity > 0: return false
	if not one and InventoryManager.picked_inventory != null:
		InventoryManager.picked_inventory.remove_item(item)
	return true
