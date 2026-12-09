extends OptionButton


func _ready() -> void:
	var items := InventoryManager.items
	for i in items.keys():
		get_popup().add_item(i)
