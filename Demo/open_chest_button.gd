extends Button

@onready var tab_container: TabContainer = $"../../../../../InventoryMenu/MarginContainer/VBoxContainer/TabContainer"
@onready var chest_id_spin_box: SpinBox = $"../ChestIdSpinBox"

func _on_pressed() -> void:
	tab_container.current_tab = 1
	InventoryManager.open_storage(str(chest_id_spin_box.value))
