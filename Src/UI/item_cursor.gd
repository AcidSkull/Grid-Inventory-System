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
	if event.is_action_pressed("put_one_item"):
		if InventoryManager.picked_item != null:
			get_viewport().set_input_as_handled()
	
	if not event.is_action_pressed("pickup_item"): return
	var item := InventoryManager.picked_item_entry
	if item == null: return
	
	var containers := get_tree().get_nodes_in_group("inventory container")
	
	var container: InventoryContainer = null
	for c: InventoryContainer in containers:
		if c != null and c.is_mouse_inside():
			container = c
			break
	
	if container == null:
		InventoryManager.cancel_moving_item()
		queue_free()
	elif container.try_drop_item(item):
		InventoryManager.put_down_item()
		queue_free()
	get_viewport().set_input_as_handled()

func setup(item: ItemEntry, cell_size: int) -> void:
	texture = item.texture
	size = Vector2(item.width, item.height) * cell_size
	item.update.connect(_update_quantity.bind(item))
	_update_quantity(item)

func _update_quantity(item: ItemEntry) -> void:
	quantity_label.text = str(item.quantity) if item.max_quantity > 1 else ""
