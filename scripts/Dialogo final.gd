extends Node

signal dialogue_finished

func show_dialogue_balloon(dialogue_path: String, start_node: String) -> void:
	# Cargar el recurso del diálogo
	var dialogue_resource = load("res://Dialogos/Final.dialogue")
	
	# Iniciar el diálogo (asumiendo que tienes una función que hace esto)_start_dialogue(dialogue_resource, start_node)

func _on_dialogue_end() -> void:
	# Emitir la señal cuando el diálogo termina (por ejemplo al detectar => END)
	emit_signal("dialogue_finished")
