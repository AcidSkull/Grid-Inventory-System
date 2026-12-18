extends Resource
class_name Item

enum Type { WEAPON, ARMOR, CONSUMABLE, QUEST, MATERIAL, MISC }
enum EquipSlot { NONE, HEAD, CHEST, LEGS, FEET, HANDS, MAIN_HAND, OFF_HAND, RING, AMULET }

@export var texture: Texture2D
@export var name: String
@export var width: int = 1
@export var height: int = 1
@export var type: Type = Type.MISC
@export var equip_slot: EquipSlot = EquipSlot.NONE
@export var value: int = 1
@export var max_quantity: int = 1
@export var action: ItemAction = null
@export_multiline() var description: String = ""
