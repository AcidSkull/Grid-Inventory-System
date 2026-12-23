extends Button

@onready var tab_container: TabContainer = $"../../../../InventoryMenu/MarginContainer/VBoxContainer/TabContainer"

func _on_pressed() -> void:
	tab_container.current_tab = 0
	InventoryManager.close_storage()
