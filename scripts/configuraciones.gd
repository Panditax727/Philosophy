extends Control

@onready var window_option: OptionButton = $Panel/VBox/FilaVentana/WindowOption
@onready var vsync_check: CheckBox        = $Panel/VBox/FilaVsync/VsyncCheck
@onready var master_slider: HSlider       = $Panel/VBox/FilaMaster/MasterSlider
@onready var master_value: Label          = $Panel/VBox/FilaMaster/MasterValue
@onready var music_slider: HSlider        = $Panel/VBox/FilaMusica/MusicSlider
@onready var music_value: Label           = $Panel/VBox/FilaMusica/MusicValue
@onready var sfx_slider: HSlider          = $Panel/VBox/FilaEfectos/SfxSlider
@onready var sfx_value: Label             = $Panel/VBox/FilaEfectos/SfxValue
@onready var back_button: Button          = $Panel/VBox/Volver

func _ready():
	# Poblar el modo de ventana
	window_option.clear()
	window_option.add_item("Pantalla completa", 0)
	window_option.add_item("Ventana", 1)
	window_option.add_item("Sin bordes", 2)

	# Reflejar en la UI lo que hay guardado (antes de conectar señales,
	# para no disparar guardados innecesarios)
	window_option.selected = Ajustes.window_mode
	vsync_check.button_pressed = Ajustes.vsync
	master_slider.value = Ajustes.master_db
	music_slider.value  = Ajustes.music_db
	sfx_slider.value    = Ajustes.sfx_db
	_actualizar_etiqueta(master_value, Ajustes.master_db)
	_actualizar_etiqueta(music_value, Ajustes.music_db)
	_actualizar_etiqueta(sfx_value, Ajustes.sfx_db)

	# Conectar señales (en código, para evitar errores de conexión en la escena)
	window_option.item_selected.connect(_on_window_mode_selected)
	vsync_check.toggled.connect(_on_vsync_toggled)
	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	back_button.pressed.connect(_on_volver_pressed)

func _actualizar_etiqueta(label: Label, db: float) -> void:
	label.text = "%d dB" % int(round(db))

# ─── Video ──────────────────────────────────────────────────
func _on_window_mode_selected(index: int) -> void:
	Ajustes.window_mode = index
	Ajustes.apply_window()
	Ajustes.save_settings()

func _on_vsync_toggled(activo: bool) -> void:
	Ajustes.vsync = activo
	Ajustes.apply_vsync()
	Ajustes.save_settings()

# ─── Audio ──────────────────────────────────────────────────
func _on_master_changed(value: float) -> void:
	Ajustes.master_db = value
	Ajustes.apply_audio()
	_actualizar_etiqueta(master_value, value)
	Ajustes.save_settings()

func _on_music_changed(value: float) -> void:
	Ajustes.music_db = value
	Ajustes.apply_audio()
	_actualizar_etiqueta(music_value, value)
	Ajustes.save_settings()

func _on_sfx_changed(value: float) -> void:
	Ajustes.sfx_db = value
	Ajustes.apply_audio()
	_actualizar_etiqueta(sfx_value, value)
	Ajustes.save_settings()

# ─── Volver ─────────────────────────────────────────────────
func _on_volver_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/menu.tscn")
