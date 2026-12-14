extends ItemAction
class_name HealItemAction

@export var amount: int = 0

func execute() -> bool:
	print("Healed ", amount, " health points")
	return true
