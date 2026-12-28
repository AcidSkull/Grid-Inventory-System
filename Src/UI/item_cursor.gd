extends TextureRect
class_name ItemCursor

@onready var quantity_label: Label = $QuantityLabel

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	InventoryManager.moving_item_ended.connect(queue_free)

func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _process(_delta: float) -> void:
	global_position = get_global_mouse_position() - size * 0.5

func _input(event: InputEvent) -> void:
	var put_one := event.is_action_pressed("put_one_item")
	if not put_one and not event.is_action_pressed("pickup_item"): return
	
	var item := InventoryManager.picked_item
	if item == null: return
	get_viewport().set_input_as_handled()
	
	var container := _get_hovered_container()
	
	if container == null:
		if not put_one: InventoryManager.put_down_item()
	elif container.try_drop(item, put_one):
		InventoryManager.put_down_item()

func _get_hovered_container() -> Control:
	var node: Node = get_viewport().gui_get_hovered_control()
	while node != null:
		if node.is_in_group("Item Drop Target") and node.has_method("try_drop"):
			return node as Control
		node = node.get_parent()
	return null

func setup(item: ItemEntry, cell_size: int) -> void:
	texture = item.texture
	size = Vector2(item.width, item.height) * cell_size
	custom_maximum_size = Vector2(item.width, item.height) * cell_size
	item.update.connect(_update_quantity.bind(item))
	_update_quantity(item)

func _update_quantity(item: ItemEntry) -> void:
	quantity_label.text = str(item.quantity) if item.quantity > 1 else ""
