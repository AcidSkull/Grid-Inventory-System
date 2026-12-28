extends RefCounted
class_name ItemTransfer

static func equip(item: ItemEntry, source: Object, equipment: EquipmentData, slot: String = "") -> bool:
	if slot.is_empty():
		slot = equipment.find_slot_for(item)
	if not equipment.fits(slot, item): return false
	if equipment.get_item(slot) == item: return true
	
	if source is EquipmentData:
		var from: String = source.find_slot(item)
		if from.is_empty(): return false
		var other := equipment.get_item(slot)
		equipment.clear(from)
		if other != null:
			equipment.clear(slot)
			equipment.set_item(from, other)
		equipment.set_item(slot, item)
		return true
	
	var inventory := source as InventoryData
	if inventory == null: return false
	var origin := inventory.search_for_item(item)
	if origin.x == -1: return false
	
	var old := equipment.get_item(slot)
	inventory.remove_item(item)
	
	if old != null:
		var target := origin
		if not inventory.can_place_item_here(old, target):
			target = inventory.check_for_free_spot(old)
		if target.x == -1:
			inventory.place_item(item, origin)
			return false
		equipment.clear(slot)
		inventory.place_item(old, target)
	
	equipment.set_item(slot, item)
	inventory.contents_changed.emit()
	return true

static func unequip(slot: String, equipment: EquipmentData, target: InventoryData) -> bool:
	var item := equipment.get_item(slot)
	if item == null: return false
	var spot := target.check_for_free_spot(item)
	if spot.x == -1: return false
	
	equipment.clear(slot)
	target.place_item(item, spot)
	target.contents_changed.emit()
	return true

static func move(item: ItemEntry, source: Object, target: InventoryData, at: Vector2i, one := false) -> bool:
	var stack := target.check_for_stack_target(item, at)
	if stack != null:
		var amount := 1 if one else item.quantity
		var moved := amount - stack.add(amount)
		item.quantity -= moved
		
		if item.quantity > 0:
			return false
		
		_detach(item, source)
		return true
	
	if one and item.quantity > 1:
		var piece := ItemEntry.new(item.item, 1)
		if not target.can_place_item_here(piece, at):
			return false
		
		target.place_item(piece, at)
		item.quantity -= 1
		target.contents_changed.emit()
		return false
	
	if not target.can_place_item_here(item, at):
		return false
	
	_detach(item, source)
	target.place_item(item, at)
	target.contents_changed.emit()
	
	return true

static func _detach(item: ItemEntry, source: Object) -> void:
	if source is InventoryData:
		source.remove_item(item)
		source.contents_changed.emit()
	elif source is EquipmentData:
		source.clear(source.find_slot(item))
