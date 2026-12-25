extends Node

signal equiped(item: ItemEntry)
signal unequipped(item: ItemEntry)

@warning_ignore("unused_signal") signal highlight_equipment(type: Item.EquipSlot)
signal clear_highlight_equipment

var picked_item: ItemBox
var picked_item_entry: ItemEntry
var picked_inventory: InventoryData
var picked_slot: String = ""

const CELL_SIZE: int = 32
var items: Dictionary = {}

var player_inventory: InventoryData = preload("uid://d04yphajvry6o")
var storage_inventory: InventoryData = preload("uid://bbj7wf2qfwacq")
var storage_inventories: Dictionary = {}
var current_storage_id: String = ""
var equipment: Dictionary = {}

func _ready() -> void:
	items = _load_resources_from_folder_to_dict("res://Src/Resources/Items/")
	player_inventory.setup_cells()

func _load_resources_from_folder_to_dict(path: String) -> Dictionary:
	var resources := {}
	var dir = DirAccess.open(path)
	
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		
		while file_name != "":
			if !dir.current_is_dir() and file_name.ends_with(".tres"):
				var res = load(path + "/" + file_name)
				if res:
					resources[res.name] = res
			file_name = dir.get_next()
	else:
		printerr("Can't open folder: ", path)
	
	return resources

func get_item(item_name: String) -> Item:
	return items.get(item_name)

func pick_up_item(item: ItemBox, inventory: InventoryData) -> void:
	picked_item = item
	picked_item_entry = item.held_item
	picked_inventory = inventory

func pick_up_equiped_item(item: ItemBox, slot: String) -> void:
	picked_item = item
	picked_item_entry = item.held_item
	picked_slot = slot

func put_down_item() -> void:
	if is_instance_valid(picked_item):
		picked_item.queue_free()
	picked_item = null
	picked_item_entry = null
	picked_inventory = null
	picked_slot = ""
	clear_highlight_equipment.emit()

func cancel_moving_item() -> void:
	picked_item_entry = null
	picked_inventory = null
	if is_instance_valid(picked_item):
		picked_item.show()
	picked_item = null
	picked_slot = ""
	clear_highlight_equipment.emit()

func add_to_player_inventory(item_name: String, qunatity: int = 1) -> void:
	var item := get_item(item_name)
	player_inventory.add_item(item, qunatity)

func open_storage(storage_id: String) -> void:
	if storage_id == current_storage_id: return
	
	close_storage()
	current_storage_id = storage_id
	
	var item_arr: Array = storage_inventories.get(storage_id, [])
	storage_inventory.load_from_array(item_arr)

func close_storage() -> void:
	if current_storage_id == "": return
	
	storage_inventories[current_storage_id] = storage_inventory.save_to_array()
	current_storage_id = ""

func equip_item(key: String, item: ItemEntry) -> void:
	equipment[key] = item
	item.remove.connect(unequip_item.bind(key))
	equiped.emit(item)

func unequip_item(key: String) -> void:
	var item: ItemEntry = equipment.get(key)
	if item == null: return
	item.remove.disconnect(unequip_item.bind(key))
	equipment.erase(key)
	unequipped.emit(item)

func remove_from_source() -> void:
	if picked_inventory != null:
		picked_inventory.remove_item(picked_item_entry)
	elif picked_slot != "":
		unequip_item(picked_slot)
	picked_inventory = null
	picked_slot = ""
