extends ConfirmationDialog

signal split(amount: int)

@onready var spin_box: SpinBox = $SpinBox

func set_max_value(new_value: int) -> void:
	spin_box.max_value = new_value

func _on_canceled() -> void:
	queue_free()

func _on_confirmed() -> void:
	spin_box.apply()
	split.emit(int(spin_box.value))
	queue_free()
