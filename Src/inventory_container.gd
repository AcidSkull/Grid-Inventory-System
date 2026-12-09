@tool
extends Control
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

@onready var cell_grid: GridContainer = $CellGrid
@onready var item_layer: Control = $ItemLayer

const CELL_SIZE := 32

enum inv_type{
	NONE, PLAYER, STORAGE
}

func _ready() -> void:
	if Engine.is_editor_hint(): return
	
	match inventory_type:
		inv_type.PLAYER:
			inventory = InventoryManager.player_inventory
	
	if inventory == null: return
	
	cell_grid.columns = inventory.cols
	for i in range(inventory.rows * inventory.cols):
		cell_grid.add_child(inventory_cell_scene.instantiate())
	
	inventory.setup_cells()
	
	# TODO delete this
	inventory.add_item(InventoryManager.get_item("Apple"), 2)
	inventory.add_item(InventoryManager.get_item("Apple"), 2)
	inventory.add_item(InventoryManager.get_item("Apple"), 2)
	inventory.add_item(InventoryManager.get_item("Chestplate"))
	inventory.add_item(InventoryManager.get_item("Sword"))
	
	setup_items()

func _process(_delta: float) -> void:
	if Engine.is_editor_hint(): return
	
	for c in cell_grid.get_children():
		c.self_modulate = default_color
	
	var item := InventoryManager.picked_item_entry
	if item == null or not _is_mouse_inside(): return
	
	var origin := _get_drop_origin(item)
	var color := available_color if inventory.can_place_item_here(item, origin) else occupied_color
	for dx in range(item.width):
		for dy in range(item.height):
			var x := origin.x + dx
			var y := origin.y + dy
			if x < 0 or y < 0 or x >= inventory.cols or y >= inventory.rows: continue
			_get_cell_node(x, y).self_modulate = color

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
	new_item_scene.setup(item, x, y, CELL_SIZE)
	new_item_scene.item_picked_up.connect(_on_item_picked_up)
	item_layer.add_child(new_item_scene)

func _is_mouse_inside() -> bool:
	return cell_grid.get_global_rect().has_point(get_global_mouse_position())

func _get_cell_node(x: int, y: int) -> Control:
	return cell_grid.get_child(y * inventory.cols + x)

func _get_drop_origin(item: ItemEntry) -> Vector2i:
	var item_size := Vector2(item.width, item.height) * CELL_SIZE
	var top_left := cell_grid.get_local_mouse_position() - item_size * 0.5
	return Vector2i((top_left / CELL_SIZE).round())

func _on_item_picked_up(item: ItemBox) -> void:
	var cursor := item_cursor.instantiate()
	cursor.setup(item.held_item, CELL_SIZE)
	add_child(cursor)
	
	InventoryManager.pick_up_item(item, inventory)

func try_drop_item(item: ItemEntry) -> bool:
	if not _is_mouse_inside():
		return false
	
	var origin := _get_drop_origin(item)
	if not inventory.can_place_item_here(item, origin):
		return false
	
	inventory.remove_item(item)
	inventory.place_item(item, origin)
	_place_item_scene(item, origin.x, origin.y)
	return true
