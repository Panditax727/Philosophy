extends Node2D

@onready var musica: AudioStreamPlayer = $AudioStreamPlayer
@onready var Movimiento = $AnimationPlayer


# Al ejecutarlo Reproducira la musica con la animacion de "scroll"
func _ready() -> void:
	musica.play()
	Movimiento.play("Scroll")

# Apretando cualquier tecla vuelve al "MENU PRINCIPAL"
func _on_back_pressed() -> void:
	Transicion.change_scene("res://escenas/menu.tscn")
