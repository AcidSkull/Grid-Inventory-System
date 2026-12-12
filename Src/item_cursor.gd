extends TextureRect
class_name ItemCursor

@onready var quantity_label: Label = $QuantityLabel

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _process(_delta: float) -> void:
	global_position = get_global_mouse_position() - size * 0.5

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("pickup_item"): return
	var item := InventoryManager.picked_item_entry
	if item == null: return
	
	for container: InventoryContainer  in get_tree().get_nodes_in_group("inventory container"):
		if !container.is_mouse_inside(): continue
		if container.try_drop_item(item):
			get_viewport().set_input_as_handled()
			InventoryManager.put_down_item()
			queue_free()

func setup(item: ItemEntry, cell_size: int) -> void:
	texture = item.texture
	size = Vector2(item.width, item.height) * cell_size
	item.update.connect(_update_quantity.bind(item))
	_update_quantity(item)

func _update_quantity(item: ItemEntry) -> void:
	quantity_label.text = str(item.quantity) if item.max_quantity > 1 else ""
