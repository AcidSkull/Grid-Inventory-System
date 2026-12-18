extends PanelContainer
class_name InspectDialog

@onready var title_label: RichTextLabel = $MarginContainer/VBoxContainer/TitleLabel
@onready var description_label: RichTextLabel = $MarginContainer/VBoxContainer/DescriptionLabel
@onready var action_button: Button = $MarginContainer/VBoxContainer/HBoxContainer/ActionButton

static var current_instance: InspectDialog = null

var held_item: ItemEntry = null

func setup(item: ItemEntry) -> void:
	if current_instance != null: queue_free()
	held_item = item
	
	title_label.append_text("[b]%s[/b]" % held_item.name)
	description_label.append_text("%s" % held_item.description)
	current_instance = self
	
	if held_item.action != null:
		action_button.pressed.connect(_action_button_use_action)
		action_button.text = "Use"
	elif held_item.equip_slot != Item.EquipSlot.NONE:
		action_button.pressed.connect(_action_button_use_wear)
		action_button.text = "Wear"
	else:
		action_button.queue_free()

func _on_close_button_pressed() -> void:
	current_instance = null
	queue_free()

func _action_button_use_action() -> void:
	held_item.execute_action()
	if held_item.quantity <= 0: queue_free()

func _action_button_use_wear() -> void:
	pass
