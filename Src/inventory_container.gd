@tool
extends Control

@export var inventory_cell_scene: PackedScene
@export var item_scene: PackedScene

@export var inventory: InventoryData

@onready var cell_grid: GridContainer = $CellGrid

func _ready() -> void:
	cell_grid.columns = inventory.cols
	for i in range(inventory.rows * inventory.cols):
		cell_grid.add_child(inventory_cell_scene.instantiate())
	
	if Engine.is_editor_hint():
		return
	
	inventory.setup_cells()
	
	# TODO delete this
	inventory.add_item(InventoryManager.get_item("Apple"))
	test()
	inventory.add_item(InventoryManager.get_item("Apple"))
	test()
	inventory.add_item(InventoryManager.get_item("Apple"))
	test()
	inventory.add_item(InventoryManager.get_item("Apple"))
	inventory.add_item(InventoryManager.get_item("Chestplate"))
	inventory.add_item(InventoryManager.get_item("Sword"))
	test()
	
	setup_items()

func setup_items() -> void:
	var cells := inventory.cells
	var seen := {}
	
	for x in range(inventory.rows):
		for y in range(inventory.cols):
			var item = cells[x][y]
			if item == null or seen.has(item.get_instance_id()): continue
			
			seen[item.get_instance_id()] = item
			
			var new_item_scene = item_scene.instantiate()
			new_item_scene.setup(item, x, y)
			add_child(new_item_scene)

func test():
	for row in inventory.cells:
		for item in row:
			if item != null:
				print(item.quantity, " (", item.max_quantity, ") --- ", item._item.name)
	print("=====================================")
