extends CanvasLayer
# Autoload "Pausa": menú de pausa global. Con ESC (ui_cancel) se pausa el
# juego durante el gameplay y se puede reanudar o volver al menú principal.

@onready var menu: Control        = $Menu
@onready var boton_reanudar: Button = $Menu/VBox/Reanudar
@onready var boton_volver: Button   = $Menu/VBox/Volver

# Escenas donde NO se debe poder pausar (menú, configuración, etc.)
var no_pausar := [
	"res://escenas/menu.tscn",
	"res://escenas/Configuraciones.tscn",
	"res://escenas/Creditos.tscn",
	"res://escenas/final.tscn",
]

func _ready() -> void:
	# El menú de pausa debe seguir funcionando mientras el árbol está pausado
	process_mode = Node.PROCESS_MODE_ALWAYS
	menu.visible = false
	boton_reanudar.pressed.connect(_reanudar)
	boton_volver.pressed.connect(_on_volver_pressed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if menu.visible:
			_reanudar()
		elif _puede_pausar():
			_pausar()

func _puede_pausar() -> bool:
	var cs := get_tree().current_scene
	if cs == null:
		return false
	return not (cs.scene_file_path in no_pausar)

func _pausar() -> void:
	menu.visible = true
	get_tree().paused = true

func _reanudar() -> void:
	get_tree().paused = false
	menu.visible = false

func _on_volver_pressed() -> void:
	# Hay que despausar antes de cambiar de escena (la transición se anima).
	get_tree().paused = false
	menu.visible = false
	Transicion.change_scene("res://escenas/menu.tscn")
