extends Node

signal equipped(item: ItemEntry)
signal unequipped(item: ItemEntry)

@warning_ignore("unused_signal") signal highlight_equipment(type: Item.EquipSlot)
signal clear_highlight_equipment
signal moving_item_ended

var picked_item: ItemEntry
var picked_source: Object

const CELL_SIZE: int = 32
var items: Dictionary = {}

var player_inventory: InventoryData = preload("uid://d04yphajvry6o")
var storage_inventory: InventoryData = preload("uid://bbj7wf2qfwacq")
var storage_inventories: Dictionary = {}
var current_storage_id: String = ""
var equipment: EquipmentData = EquipmentData.new({
	"MainHand": Item.EquipSlot.MAIN_HAND,
	"Chest": Item.EquipSlot.CHEST,
	"LeftRing": Item.EquipSlot.RING,
	"RightRing": Item.EquipSlot.RING,
})

func _ready() -> void:
	items = _load_resources_from_folder_to_dict("res://Src/Resources/Items/")
	player_inventory.setup_cells()
	storage_inventory.setup_cells()
	equipment.equipped.connect(equipped.emit)
	equipment.unequipped.connect(unequipped.emit)

func _load_resources_from_folder_to_dict(path: String) -> Dictionary:
	var resources := {}
	
	for file_name in ResourceLoader.list_directory(path):
		if not file_name.ends_with(".tres"): continue
		var res = load(path.path_join(file_name))
		if res:
			resources[res.name] = res
	return resources

func get_item(item_name: String) -> Item:
	return items.get(item_name)

func pick_up_item(item: ItemEntry, source: Object) -> void:
	picked_item = item
	picked_source = source

func put_down_item() -> void:
	if picked_item == null: return
	picked_item = null
	picked_source = null
	clear_highlight_equipment.emit()
	moving_item_ended.emit()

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
	if picked_source == storage_inventory:
		put_down_item()
	
	storage_inventories[current_storage_id] = storage_inventory.save_to_array()
	current_storage_id = ""
