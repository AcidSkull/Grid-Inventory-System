extends PanelContainer
class_name InspectDialog

@onready var title_label: RichTextLabel = $MarginContainer/VBoxContainer/TitleLabel
@onready var description_label: RichTextLabel = $MarginContainer/VBoxContainer/DescriptionLabel

static var current_instance: InspectDialog = null

func setup(item: ItemEntry) -> void:
	if current_instance != null: queue_free()
	
	title_label.append_text("[b]%s[/b]" % [item.name])
	description_label.append_text("%s" % [item.description])
	current_instance = self

func _on_close_button_pressed() -> void:
	current_instance = null
	queue_free()
