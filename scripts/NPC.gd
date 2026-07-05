extends StaticBody2D

@export var npc_name: String = "Stranger"
@export var dialog_lines: Array[String] = []

func get_dialog() -> Array[String]:
	return dialog_lines
