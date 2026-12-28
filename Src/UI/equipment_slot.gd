extends TextureRect
class_name EquipmentSlot

@export_category("Scenes")
@export var item_scene: PackedScene
@export var item_cursor: PackedScene

@export_category("Color for highlight")
@export var can_equip_color: Color = Color.GREEN
@export var default_color: Color = self_modulate

@export_category("Requirments")
@export var slot_id: String = ""

var CELL_SIZE: int = InventoryManager.CELL_SIZE
var current_item_scene: ItemBox
var slot_type: Item.EquipSlot = Item.EquipSlot.NONE

func _ready() -> void:
	if slot_id.is_empty():
		slot_id = name
	slot_type = InventoryManager.equipment.get_type(slot_id)
	InventoryManager.equipment.changed.connect(_refresh)
	InventoryManager.moving_item_ended.connect(_refresh)
	InventoryManager.highlight_equipment.connect(_on_highlight_equipment)
	InventoryManager.clear_highlight_equipment.connect(_on_clear_highlight_equipment)
	_refresh()

func _refresh() -> void:
	if is_instance_valid(current_item_scene):
		current_item_scene.queue_free()
	current_item_scene = null
	
	var item := InventoryManager.equipment.get_item(slot_id)
	if item == null: return
	
	current_item_scene = item_scene.instantiate()
	add_child(current_item_scene)
	current_item_scene.setup(item, 0, 0, CELL_SIZE)
	current_item_scene.item_picked_up.connect(_on_item_picked_up)
	current_item_scene.unequip_requested.connect(_on_unequip_requested)
	current_item_scene.size = size
	
	var held := InventoryManager.picked_item
	if held == item:
		current_item_scene.hide()

func try_drop(item: ItemEntry, one: bool = false) -> bool:
	if one or item.equip_slot != slot_type:
		return false
	return ItemTransfer.equip(item, InventoryManager.picked_source, InventoryManager.equipment, slot_id)

func _on_item_picked_up(item: ItemBox) -> void:
	var cursor := item_cursor.instantiate()
	add_child(cursor)
	cursor.setup(item.held_item, CELL_SIZE)
	
	InventoryManager.pick_up_item(item.held_item, InventoryManager.equipment)

func _on_highlight_equipment(type: Item.EquipSlot) -> void:
	if slot_type == type:
		self_modulate = can_equip_color

func _on_clear_highlight_equipment() -> void:
	self_modulate = default_color

func _on_unequip_requested(_itembox: ItemBox) -> void:
	ItemTransfer.unequip(slot_id, InventoryManager.equipment, InventoryManager.player_inventory)
