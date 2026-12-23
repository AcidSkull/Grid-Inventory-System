extends OptionButton

@onready var button: Button = $"../AddItemButton"

func _ready() -> void:
	var items := InventoryManager.items
	for i in items.keys():
		get_popup().add_item(i)
		if i == button.item_name:
			selected = item_count- 1
