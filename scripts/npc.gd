extends CharacterBody2D


# --- Sonidos precargados ---
@export var juan_voice = preload("res://Sonidos/Juan Voice.mp3")  # NPC
@export var max_voice  = preload("res://Sonidos/Maxi voice.mp3")  # Player
@onready var interaction_label: Label = $InteractionLabel if has_node("InteractionLabel") else null

# --- Configuración del diálogo ---
@export var dialogueResource: DialogueResource
@export var dialogueStart: String = "Comienzo"

# --- Reproductor de voz ---
var current_voice_player: AudioStreamPlayer
var player_in_range := false
var dialogue_active   := false

# Duración del "bip" de voz por línea (el audio completo es muy largo)
const BLIP_DURACION := 0.12

func _ready():
	add_to_group("npc")
	print("Este NPC pertenece a:", get_groups())

	# ——— Label de interacción ———
	interaction_label = get_node_or_null("InteractionLabel")
	if not interaction_label:
		interaction_label = Label.new()
		interaction_label.name     = "InteractionLabel"
		interaction_label.text     = "[E]"
		interaction_label.position = Vector2(-6, -30)
		interaction_label.add_theme_font_size_override("font_size", 10)
		interaction_label.add_theme_color_override("font_color", Color.WHITE)
		interaction_label.add_theme_color_override("font_shadow_color", Color.BLACK)
		add_child(interaction_label)
	interaction_label.visible = false

	# ——— AudioStreamPlayer ———
	current_voice_player = AudioStreamPlayer.new()
	current_voice_player.bus = "Efectos"   # las voces van al bus de efectos
	add_child(current_voice_player)

	# ——— Conectar señales del Area2D (sin duplicados) ———
	var area = $Area2D
	if not area.is_connected("body_entered", Callable(self, "_on_area_2d_body_entered")):
		area.connect("body_entered", Callable(self, "_on_area_2d_body_entered"))
	if not area.is_connected("body_exited", Callable(self, "_on_area_2d_body_exited")):
		area.connect("body_exited",  Callable(self, "_on_area_2d_body_exited"))

func talk():
	# 1) Bloquea al jugador y oculta el prompt
	Variables.in_dialogo = true
	toggle_interaction_prompt(false)

	# 2) Conecta la señal para cada línea de diálogo
	DialogueManager.connect(
		"got_dialogue",
		Callable(self, "_on_dialogue_line"),
		CONNECT_DEFERRED
	)

	# 3) Muestra el diálogo
	var dialogue_resource = preload("res://Dialogos/Comienzo.dialogue")
	DialogueManager.show_dialogue_balloon(dialogue_resource, "Comienzo")

	# 4) Espera a que termine todo el diálogo
	await DialogueManager.dialogue_ended
	print("Termino de diálogos")

	# 5) Limpieza: detén audio y desconecta señal
	if current_voice_player.playing:
		current_voice_player.stop()
	if DialogueManager.is_connected("got_dialogue", Callable(self, "_on_dialogue_line")):
		DialogueManager.disconnect("got_dialogue", Callable(self, "_on_dialogue_line"))

	Variables.in_dialogo = false

	# 6) Cambia a la escena final
	Transicion.change_scene("res://escenas/final.tscn")
	print("ABRE PASO EL FINAL")


func _on_phrase_spoken(dialogue_line: Dictionary):
	var character = dialogue_line.get("character", "")
	var text      = dialogue_line.get("text", "")

	match character:
		"Juan":
			current_voice_player.stream      = juan_voice
			current_voice_player.pitch_scale = randf_range(0.85, 1.0)
		"Max":
			current_voice_player.stream      = max_voice
			current_voice_player.pitch_scale = randf_range(1.0, 1.15)

	if "[shake]" in text:
		get_tree().call_group("camera", "apply_shake", 0.3, 15.0)
		text = text.replace("[shake]", "").replace("[/shake]", "")

	if current_voice_player.stream:
		current_voice_player.play()

	print("[DIÁLOGO] %s: %s" % [character, text])

func _on_dialogue_line(line) -> void:
	# got_dialogue entrega un objeto DialogueLine (no un diccionario),
	# así que se lee la propiedad .character directamente.
	var personaje = line.character

	# Elige el audio según quién habla (con un poco de variación de tono)
	match personaje:
		"Juan":
			current_voice_player.stream = juan_voice
			current_voice_player.pitch_scale = randf_range(0.9, 1.0)
		"Max":
			current_voice_player.stream = max_voice
			current_voice_player.pitch_scale = randf_range(1.0, 1.1)
		_:
			return  # si es otro, no suena nada

	# Reproduce un "bip" corto: suena un instante y se corta, en vez de
	# reproducir toda la pista de voz (que es muy larga).
	current_voice_player.play()
	await get_tree().create_timer(BLIP_DURACION).timeout
	if current_voice_player.playing:
		current_voice_player.stop()


func toggle_interaction_prompt(enable: bool):
	if not interaction_label:
		push_warning("InteractionLabel no encontrado en ", name)
		return

	interaction_label.visible = enable
	if enable:
		create_tween()\
			.tween_property(interaction_label, "modulate:a", 1.0, 0.2)\
			.from(0.0)\
			.set_ease(Tween.EASE_OUT)
	else:
		interaction_label.modulate.a = 0

# ——— Callbacks del Area2D ———

func _on_area_2d_body_entered(body: Node2D):
	if body.is_in_group("player"):
		player_in_range = true
		toggle_interaction_prompt(true)

func _on_area_2d_body_exited(body: Node2D):
	if body.is_in_group("player"):
		player_in_range = false
		toggle_interaction_prompt(false)
