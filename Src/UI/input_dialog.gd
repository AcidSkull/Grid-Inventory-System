extends ConfirmationDialog
class_name InputDialog

signal get_amount(amount: int)

@onready var spin_box: SpinBox = $SpinBox

func setup(new_title: String, new_max_value: int, new_min_value: int) -> void:
	title = new_title
	spin_box.max_value = new_max_value
	spin_box.min_value = new_min_value

func _on_canceled() -> void:
	queue_free()

func _on_confirmed() -> void:
	spin_box.apply()
	get_amount.emit(int(spin_box.value))
	queue_free()
