extends TextureRect
class_name ItemBox

signal item_picked_up(item: ItemBox)

const ITEM_BOX_TOOLTIP = preload("res://Src/ItemBoxTooltip.tscn")

var held_item: ItemEntry

@onready var quantity_label: Label = $QuantityLabel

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

func pick_up() -> void:
	item_picked_up.emit(self)
	hide()

func _update_quantity_label() -> void:
	if held_item.max_quantity > 1:
		quantity_label.text = str(held_item.quantity)
	else:
		quantity_label.text = ""

func _on_update() -> void:
	_update_quantity_label()

func _make_custom_tooltip(for_text: String) -> Object:
	var tooltip = ITEM_BOX_TOOLTIP.instantiate()
	tooltip.get_node("label").text = for_text
	return tooltip
