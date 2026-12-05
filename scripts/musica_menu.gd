extends AudioStreamPlayer

var allowed_scenes = ["res://escenas/menu.tscn", "res://escenas/Configuraciones.tscn"]

func _ready():
	# Si ya existe un audio persistente, este sobra
	if get_tree().get_nodes_in_group("persistent_audio").size() > 0:
		queue_free()
		return

	# La música del menú va al bus "Musica" y se reproduce en bucle
	bus = "Musica"
	if stream and ("loop" in stream):
		stream.set("loop", true)
	add_to_group("persistent_audio")

	# Mover al root para que sobreviva a los cambios de escena.
	# (Se difiere porque no se puede reparentar mientras el árbol se está construyendo.)
	call_deferred("_hacer_persistente")

func _hacer_persistente():
	var root = get_tree().root
	if get_parent() != root:
		reparent(root)

	await get_tree().process_frame
	check_scene_music()
	set_process(true)

func _process(_delta):
	check_scene_music()

func check_scene_music():
	var current_scene = get_tree().current_scene
	if current_scene == null:
		return

	# Antes se comparaba current_scene.name (el nombre del nodo) contra rutas
	# completas, así que nunca coincidía. Ahora se usa la ruta del archivo.
	var scene_path = current_scene.scene_file_path
	if scene_path in allowed_scenes:
		if not playing:
			play()
	else:
		if playing:
			stop()
