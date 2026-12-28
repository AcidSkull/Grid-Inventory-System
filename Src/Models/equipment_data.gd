extends RefCounted
class_name EquipmentData

signal equipped(item: ItemEntry)
signal unequipped(item: ItemEntry)
signal changed

var _slots: Dictionary = {}
var _types: Dictionary

func _init(types: Dictionary) -> void:
	_types = types

func fits(id: String, item: ItemEntry) -> bool:
	return item.equip_slot != Item.EquipSlot.NONE and _types.get(id) == item.equip_slot

func find_slot_for(item: ItemEntry) -> String:
	var occupied := ""
	for id in _types:
		if not fits(id, item): continue
		if not _slots.has(id): return id
		if occupied.is_empty(): occupied = id
	return occupied

func get_type(id: String) -> Item.EquipSlot:
	return _types.get(id, Item.EquipSlot.NONE)

func get_item(id: String) -> ItemEntry:
	return _slots.get(id)

func find_slot(item: ItemEntry) -> String:
	for id in _slots:
		if _slots[id] == item:
			return id
	return ""

func set_item(id: String, item: ItemEntry) -> void:
	assert(not _slots.has(id))
	_slots[id] = item
	item.remove.connect(clear.bind(id))
	equipped.emit(item)
	changed.emit()

func clear(id: String) -> void:
	var item := get_item(id)
	if item == null: return
	item.remove.disconnect(clear.bind(id))
	_slots.erase(id)
	unequipped.emit(item)
	changed.emit()
