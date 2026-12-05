extends Node2D

@onready var label = $RichTextLabel
@onready var maxi: AudioStreamPlayer = $Maxi
@onready var juan: AudioStreamPlayer = $Juan

var typing_speed = 0.03

# Suponiendo que estás usando el DialogueManager
func _ready():
	DialogueManager.show_dialogue_balloon(load("res://Dialogos/Dialogo.dialogue"), "start")

# Función que muestra el texto letra por letra
func mostrar_texto(line):
	var texto = line.text
	var hablante = line.character
	
	label.text = ""
	for c in texto:
		label.text += c
		if not c.is_whitespace():  # No reproducir sonido con espacios
			_reproducir_bip(hablante)
		await get_tree().create_timer(typing_speed).timeout

# Función para reproducir el sonido adecuado dependiendo del personaje
func _reproducir_bip(hablante: String):
	match hablante:
		"Juan":
			juan.play()  # Sonido para Juan
		"Max":
			maxi.play()  # Sonido para Max
		_:
			pass  # No suena nada si el hablante no es reconocido
