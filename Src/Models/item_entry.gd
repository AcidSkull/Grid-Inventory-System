extends RefCounted
class_name ItemEntry

signal update
signal remove
@warning_ignore("unused_signal") signal split(item: ItemEntry, new_stack_quantity: int)

var item: Item

var quantity: int = 1:
	set(new_value):
		quantity = new_value
		update.emit()
var texture: Texture:
	get():
		return item.texture
var name: String:
	get():
		return item.name
var width: int:
	get():
		return item.width
var height: int:
	get():
		return item.height
var type: Item.Type:
	get():
		return item.type
var equip_slot: Item.EquipSlot:
	get():
		return item.equip_slot
var action: ItemAction:
	get():
		return item.action
var value: int:
	get():
		return item.value
var max_quantity: int:
	get():
		return item.max_quantity
var description: String:
	get():
		return item.description

func _init(item_to_set: Item, start_quantity: int = 1) -> void:
	item = item_to_set
	quantity = start_quantity

func compare_item(other: Item) -> bool:
	return other != null and item == other

func compare_item_entry(other: ItemEntry) -> bool:
	return other != null and item == other.item

func is_stack_full() -> bool:
	return quantity >= max_quantity

func add(increment: int) -> int:
	var space_left := max_quantity - quantity
	var to_add := mini(increment, space_left)
	quantity += to_add
	return increment - to_add

func merge_into(target: ItemEntry) -> void:
	quantity = target.add(quantity)

func execute_action() -> void:
	action.execute()
	if action.remove_after_use:
		quantity -= 1
		if quantity <= 0:
			remove.emit()
