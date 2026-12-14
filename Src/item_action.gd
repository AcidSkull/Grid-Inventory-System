@abstract
extends Resource
class_name ItemAction

@export var remove_after_use: bool = true

@abstract func execute() -> bool
