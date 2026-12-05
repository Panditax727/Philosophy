extends Node2D

@onready var Animacion = $AnimationPlayer

func _ready() -> void:
	Animacion.play("Disparo")
	Animacion.animation_finished.connect(_on_animation_finished)

func _on_animation_finished(anim_name: String) -> void:
	if anim_name == "Disparo":
		Transicion.change_scene("res://escenas/Creditos.tscn")
