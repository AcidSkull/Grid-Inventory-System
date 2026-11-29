extends Node

const CELL_SIZE := 32
var items = {}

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
