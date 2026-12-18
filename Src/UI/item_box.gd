extends TextureRect
class_name ItemBox

signal item_picked_up(item: ItemBox)

@export var tooltip_scene: PackedScene
@export var split_stack_scene: PackedScene

@onready var quantity_label: Label = $QuantityLabel
@onready var context_menu: MenuButton = $ContextMenu

var held_item: ItemEntry

func _gui_input(event: InputEvent) -> void:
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
	
	tooltip_text = """[b]%s[/b]""" % [held_item.name]
	
	context_menu.get_popup().id_pressed.connect(_on_context_menu_pressed)
	_build_context_menu()

func _build_context_menu() -> void:
	var action_list := context_menu.get_popup()
	action_list.clear()
	
	if held_item.equip_slot != Item.EquipSlot.NONE:
		action_list.add_item("Wear", 0)
	
	if held_item.action != null:
		action_list.add_item("Use", 1)
	
	if held_item.quantity > 1:
		action_list.add_item("Split", 2)
	
	action_list.add_item("Inspect", 3)
	action_list.add_item("Drop", 4)

func pick_up() -> void:
	item_picked_up.emit(self)
	hide()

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

func _make_custom_tooltip(for_text: String) -> Object:
	var tooltip = tooltip_scene.instantiate()
	tooltip.get_node("label").text = for_text
	if InventoryManager.picked_item: tooltip.hide()
	return tooltip

func _on_context_menu_pressed(id: int) -> void:
	match id:
		0:
			pass
		1:
			held_item.execute_action()
		2:
			show_split_stack_dialog()
		3:
			pass
		4:
			pass

func show_split_stack_dialog() -> void:
	var dialog = split_stack_scene.instantiate()
	dialog.split.connect(_on_split)
	add_child(dialog)
	dialog.set_max_value(held_item.quantity - 1)

func _on_split(amount: int) -> void:
	held_item.split.emit(held_item, amount)
