extends TextureRect
class_name ItemBox

signal item_picked_up(item: ItemBox)
signal equip_requested(box: ItemBox)
signal unequip_requested(box: ItemBox)

enum MenuAction { UNEQUIP, EQUIP, USE, SPLIT, INSPECT, DROP }

@export var tooltip_scene: PackedScene
@export var input_dialog_scene: PackedScene
@export var inspect_dialog_scene: PackedScene

@onready var quantity_label: Label = $QuantityLabel
@onready var context_menu: MenuButton = $ContextMenu

var held_item: ItemEntry

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		tooltip_text = "" if InventoryManager.picked_item != null else held_item.name
	
	if event.is_action_pressed("pickup_item") and InventoryManager.picked_item == null:
		pick_up()
		accept_event()

func setup(item: ItemEntry, x: int, y: int, cell_size: int) -> void:
	held_item = item
	texture = held_item.texture
	position = Vector2(x, y) * cell_size
	size = Vector2(item.width, item.height) * cell_size
	held_item.update.connect(_on_update)
	
	_update_quantity_label()
	
	tooltip_text = ""
	
	context_menu.get_popup().id_pressed.connect(_on_context_menu_pressed)
	_build_context_menu()

func _build_context_menu() -> void:
	var action_list := context_menu.get_popup()
	action_list.clear()
	
	if held_item.equip_slot != Item.EquipSlot.NONE:
		if get_parent() is EquipmentSlot:
			action_list.add_item("Unequip", MenuAction.UNEQUIP)
		else:
			action_list.add_item("Equip", MenuAction.EQUIP)
	
	if held_item.action != null:
		action_list.add_item("Use", MenuAction.USE)
	
	if held_item.quantity > 1:
		action_list.add_item("Split", MenuAction.SPLIT)
	
	action_list.add_item("Inspect", MenuAction.INSPECT)
	action_list.add_item("Drop", MenuAction.DROP)

func pick_up() -> void:
	item_picked_up.emit(self)
	hide()
	if is_instance_valid(InspectDialog.current_instance):
		InspectDialog.current_instance.queue_free()
	if held_item.equip_slot != Item.EquipSlot.NONE:
		InventoryManager.highlight_equipment.emit(held_item.equip_slot)

func _update_quantity_label() -> void:
	if held_item.quantity > 1:
		quantity_label.text = str(held_item.quantity)
	else:
		quantity_label.text = ""

func _on_update() -> void:
	if held_item.quantity <= 0:
		queue_free()
	_update_quantity_label()
	_build_context_menu()

func _make_custom_tooltip(_for_text: String) -> Object:
	if tooltip_scene == null: return
	var tooltip = tooltip_scene.instantiate()
	tooltip.setup(held_item.name, held_item.description)
	return tooltip

func _on_context_menu_pressed(id: int) -> void:
	match id:
		MenuAction.UNEQUIP:
			unequip_requested.emit(self)
		MenuAction.EQUIP:
			equip_requested.emit(self)
		MenuAction.USE:
			held_item.execute_action()
		MenuAction.SPLIT:
			var dialog := _create_input_dialog()
			dialog.get_amount.connect(_split_stack)
			dialog.setup("Split stack", held_item.quantity - 1, 1)
		MenuAction.INSPECT:
			var dialog := inspect_dialog_scene.instantiate()
			add_child(dialog)
			dialog.setup(held_item)
		MenuAction.DROP:
			if held_item.quantity > 1:
				var dialog := _create_input_dialog()
				dialog.get_amount.connect(_drop_items)
				dialog.setup("Drop items", held_item.quantity, 0)
			else:
				_drop_items(1)

func _create_input_dialog() -> InputDialog:
	var dialog = input_dialog_scene.instantiate()
	add_child(dialog)
	return dialog

func _split_stack(amount: int) -> void:
	held_item.split.emit(held_item, amount)

func _drop_items(amount: int) -> void:
	held_item.quantity -= amount
	if held_item.quantity <= 0:
		held_item.remove.emit()
		queue_free()
