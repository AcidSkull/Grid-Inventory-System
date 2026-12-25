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
	var put_one := event.is_action_pressed("put_one_item")
	if not put_one and not event.is_action_pressed("pickup_item"): return
	
	var item := InventoryManager.picked_item_entry
	if item == null: return
	get_viewport().set_input_as_handled()
	
	var container := _get_hovered_container()
	
	if put_one:
		if container != null and not container is EquipmentSlot and container.try_drop(item, true):
			_finish_moving()
	elif container == null:
		InventoryManager.cancel_moving_item()
		queue_free()
	elif container.has_method("try_drop") and container.try_drop(item):
		_finish_moving()

func _get_hovered_container() -> Control:
	var container := get_viewport().gui_get_hovered_control()
	if container == null or not container.is_in_group("Item Drop Target"):
		return null
	return container

func _finish_moving() -> void:
	InventoryManager.put_down_item()
	queue_free()

func setup(item: ItemEntry, cell_size: int) -> void:
	texture = item.texture
	size = Vector2(item.width, item.height) * cell_size
	custom_maximum_size = Vector2(item.width, item.height) * cell_size
	item.update.connect(_update_quantity.bind(item))
	_update_quantity(item)

func _update_quantity(item: ItemEntry) -> void:
	quantity_label.text = str(item.quantity) if item.quantity > 1 else ""
