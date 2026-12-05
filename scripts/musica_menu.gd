extends AudioStreamPlayer

var allowed_scenes = ["res://escenas/menu_principal.tscn", "res://escenas/Configuraciones.tscn"]
var moved_to_root := false

func _ready():
	# Solo si aún no existe uno
	if get_tree().has_group("persistent_audio"):
		queue_free()
		return

	add_to_group("persistent_audio")

	# Mover al root del árbol para que no se destruya
	if !moved_to_root:
		get_tree().get_root().add_child(self)  # Añadir al nodo raíz
		moved_to_root = true

	# Reproducir si estamos en una escena permitida
	await get_tree().process_frame
	check_scene_music()

	set_process(true)

func _process(_delta):
	check_scene_music()

func check_scene_music():
	var current_scene = get_tree().current_scene
	if current_scene == null:
		return

	var scene_name = current_scene.name
	if scene_name in allowed_scenes:
		if !playing:
			play()
	else:
		if playing:
			stop()
