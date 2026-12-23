extends Button

@onready var option_button: OptionButton = $"../AddItemOptionButton"

var item_name: String = "Apple"

func _ready() -> void:
	option_button.item_selected.connect(_on_item_selected)

func _on_item_selected(index: int) -> void:
	item_name = option_button.get_item_text(index)

func _on_pressed() -> void:
	InventoryManager.add_to_player_inventory(item_name)
