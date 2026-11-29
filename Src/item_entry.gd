extends RefCounted
class_name ItemEntry

@warning_ignore("unused_signal") signal update

var _item: Item

var quantity: int = 1
var texture: Texture:
	get():
		return _item.texture
var name: String:
	get():
		return _item.name
var width: int:
	get():
		return _item.width
var height: int:
	get():
		return _item.height
var type: Item.ItemType:
	get():
		return _item.type
var is_usable: bool:
	get():
		return _item.is_usable
var value: int:
	get():
		return _item.value
var max_quantity: int:
	get():
		return _item.max_quantity

func _init(item_to_set: Item) -> void:
	_item = item_to_set

func compare_item(other: Item) -> bool:
	return other != null and _item.name == other.name

func is_stack_full() -> bool:
	return quantity >= max_quantity

func add(increment: int) -> int:
	var space_left := max_quantity - quantity
	var to_add := mini(increment, space_left)
	quantity += to_add
	return increment - to_add
