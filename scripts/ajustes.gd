extends Node
# Autoload "Ajustes": crea los buses de audio, guarda/carga la configuración
# en disco y la aplica al iniciar el juego.

const PATH := "user://settings.cfg"

# Audio (en dB, rango -40..0; 0 = volumen máximo)
var master_db := 0.0
var music_db := 0.0
var sfx_db := 0.0

# Video
var window_mode := 1   # 0 = Pantalla completa, 1 = Ventana, 2 = Sin bordes
var vsync := true

func _ready() -> void:
	_ensure_buses()
	load_settings()
	apply_all()

# ─── Buses de audio ─────────────────────────────────────────
func _ensure_buses() -> void:
	for bus_name in ["Musica", "Efectos"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var idx := AudioServer.get_bus_count()
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")

# ─── Guardar / cargar ───────────────────────────────────────
func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		master_db = cfg.get_value("audio", "master", master_db)
		music_db  = cfg.get_value("audio", "music", music_db)
		sfx_db    = cfg.get_value("audio", "sfx", sfx_db)
		window_mode = cfg.get_value("video", "window_mode", window_mode)
		vsync = cfg.get_value("video", "vsync", vsync)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_db)
	cfg.set_value("audio", "music", music_db)
	cfg.set_value("audio", "sfx", sfx_db)
	cfg.set_value("video", "window_mode", window_mode)
	cfg.set_value("video", "vsync", vsync)
	cfg.save(PATH)

# ─── Aplicar ────────────────────────────────────────────────
func apply_all() -> void:
	apply_audio()
	apply_window()
	apply_vsync()

func apply_audio() -> void:
	_set_bus_db("Master", master_db)
	_set_bus_db("Musica", music_db)
	_set_bus_db("Efectos", sfx_db)

func _set_bus_db(bus_name: String, db: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx != -1:
		AudioServer.set_bus_volume_db(idx, db)

func apply_window() -> void:
	match window_mode:
		0:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
		2:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
		_:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)

func apply_vsync() -> void:
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
	)
