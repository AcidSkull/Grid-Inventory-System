extends Node

var picked_item: ItemBox
var picked_item_entry: ItemEntry
var picked_inventory: InventoryData

var items = {}

var player_inventory: InventoryData = preload("uid://d04yphajvry6o")
var storage_inventory: InventoryData = null

func _ready() -> void:
	items = _load_resources_from_folder_to_dict("res://Src/Items/")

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

func put_down_item() -> void:
	picked_item_entry = null
	picked_inventory = null
	picked_item.queue_free()
