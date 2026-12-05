extends Control

@onready var volume_label: Label = $Panel/HBoxContainer/Label
@onready var fullscreen_button: CheckBox = $Panel/checkPantallaCompleta
@onready var volume_slider: HSlider = $Panel/HBoxContainer/HSlider

func _ready():
	print_tree()  # Imprime toda la jerarquía


func _on_h_slider_changed(value: float):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), value)
	volume_label.text = str(round(value)) + " dB"


func _on_volver_pressed():
	get_tree().change_scene_to_file("res://escenas/menu.tscn")
