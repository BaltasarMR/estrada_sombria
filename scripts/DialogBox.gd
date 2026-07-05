extends Panel

var lines: Array[String] = []
var current_line: int = 0
var is_active: bool = false

@onready var speaker_label: Label = $SpeakerLabel
@onready var text_label: Label = $TextLabel

func show_dialog(speaker: String, dialog: Array[String]) -> void:
	if dialog.is_empty():
		return
	lines = dialog
	current_line = 0
	is_active = true
	visible = true
	speaker_label.text = speaker
	text_label.text = lines[0]

func advance() -> void:
	current_line += 1
	if current_line >= lines.size():
		_close()
	else:
		text_label.text = lines[current_line]

func _close() -> void:
	is_active = false
	visible = false
	lines = []
	current_line = 0
