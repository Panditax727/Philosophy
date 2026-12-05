extends Control

func _ready():
	print("Inicio game")
# Presionando el boton te lleva a la escena del "JUEGO"
func _on_jugar_pressed() -> void:
	print("Iniciando juego")
	Transicion.change_scene("res://escenas/inicio.tscn")
	
# Presionando el boton te lleva a la escena de "CONFIGURACION"
func _on_configuracion_pressed() -> void:
	print("Iniciando Configuraciones")
	get_tree().change_scene_to_file("res://escenas/Configuraciones.tscn")

# Presionando el boton te lleva a la escena de "CREDITOS"
func _on_creditos_pressed() -> void:
	print("Iniciando Creditos")
	Transicion.change_scene("res://escenas/Creditos.tscn")
	
# Presionando el boton cierra el juego
func _on_salir_pressed() -> void:
	print("Saliendo...")
	get_tree().quit()
