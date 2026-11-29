extends Resource
class_name Item

enum ItemType{
	COMMON,
	WEAPON,
	FOOD,
	POTION,
	HEAD,
	BODY,
	BOOTS,
	RING
}

@export var texture: Texture2D
@export var name: String
@export var width: int = 1
@export var height: int = 1
@export var type: ItemType = ItemType.COMMON
@export var is_usable: bool = false
@export var value: int = 1
@export var max_quantity: int = 1
