extends MarginContainer

@onready var name_label: RichTextLabel = $VBoxContainer/NameLabel
@onready var description_label: RichTextLabel = $VBoxContainer/DescriptionLabel

var _name_text := ""
var _description_text := ""

func _ready() -> void:
	name_label.text = "[b]%s[/b]" % _name_text
	description_label.text = _description_text

func setup(name_text: String, description_text: String) -> void:
	_name_text = name_text
	_description_text = description_text
