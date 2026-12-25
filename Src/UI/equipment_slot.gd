extends TextureRect
class_name EquipmentSlot

@export var item_scene: PackedScene
@export var item_cursor: PackedScene
@export var slot_type: Item.EquipSlot = Item.EquipSlot.NONE

var equiped_item: ItemEntry
var CELL_SIZE: int = InventoryManager.CELL_SIZE

func _ready() -> void:
	InventoryManager.unequipped.connect(_on_unequipped)
	if InventoryManager.equipment.has(name):
		equiped_item = InventoryManager.equipment[name]
		_create_item_scene()
	else:
		InventoryManager.equipment[name] = null

func _create_item_scene() -> void:
	if equiped_item == null: return
	var new_item_scene = item_scene.instantiate()
	add_child(new_item_scene)
	new_item_scene.setup(equiped_item, 0, 0, CELL_SIZE)
	new_item_scene.item_picked_up.connect(_on_item_picked_up)

func try_drop(item: ItemEntry) -> bool:
	if equiped_item != null or item.equip_slot != slot_type:
		return false
	
	equip(item)
	return true

func equip(item: ItemEntry) -> void:
	if InventoryManager.picked_inventory != null:
		InventoryManager.picked_inventory.remove_item(item)
	equiped_item = item
	InventoryManager.equip_item(name, equiped_item)
	_create_item_scene()

func _on_item_picked_up(item: ItemBox) -> void:
	var cursor := item_cursor.instantiate()
	add_child(cursor)
	cursor.setup(item.held_item, CELL_SIZE)
	
	InventoryManager.pick_up_equiped_item(item, name)

func _on_unequipped(_item: ItemEntry) -> void:
	equiped_item = null
