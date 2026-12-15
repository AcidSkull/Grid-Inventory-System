extends TextureRect
class_name ItemBox

signal item_picked_up(item: ItemBox)

@export var tooltip_scene: PackedScene

var held_item: ItemEntry

@onready var quantity_label: Label = $QuantityLabel
@onready var context_menu: MenuButton = $ContextMenu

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
	
	var action_list := context_menu.get_popup()
	action_list.id_pressed.connect(_on_context_menu_pressed)
	
	if item.equip_slot != Item.EquipSlot.NONE:
		action_list.add_item("Wear", 0)
	
	if item.action != null:
		action_list.add_item("Use", 1)
	
	if item.max_quantity > 1:
		action_list.add_item("Split", 2)
	
	action_list.add_item("Drop", 3)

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
			pass
		3:
			pass
