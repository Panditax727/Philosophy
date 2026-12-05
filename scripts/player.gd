extends CharacterBody2D

const COMIENZO = preload("res://Dialogos/Comienzo.dialogue")
# --- Movimiento ---
var move_speed := 160.0
var last_direction := "Abajo"

# --- NPC cercano ---
var nearest_npc: Node2D = null

# --- Nodos hijos ---
@onready var sprite: AnimatedSprite2D = $Maxi
@onready var interaction_area: Area2D  = $Area2D2

func _ready() -> void:
	# 1. Conectar las señales del Area2D
	interaction_area.body_entered.connect(Callable(self, "_on_interaction_area_body_entered"))
	interaction_area.body_exited.connect(Callable(self, "_on_interaction_area_body_exited"))
	# (opcional) Ajusta capas si lo necesitas
	interaction_area.collision_layer = 2
	interaction_area.collision_mask  = 1  # Para detectar NPCs en capa 1

func _physics_process(_delta: float) -> void:
	# 2. No moverse si estamos en diálogo
	if Variables.in_dialogo:
		velocity = Vector2.ZERO
		return

	# 3. Lectura del input y movimiento
	var input_vec := Vector2(
		Input.get_action_strength("D") - Input.get_action_strength("A"),
		Input.get_action_strength("S") - Input.get_action_strength("W")
	).normalized()
	velocity = input_vec * move_speed
	move_and_slide()

	# 4. Animaciones según dirección
	_update_animation(input_vec)

	# 5. Interacción con NPC
	if nearest_npc and Input.is_action_just_pressed("E"):
		DialogueManager.show_dialogue_balloon(COMIENZO, "Comienzo")
		nearest_npc.talk()
		print("Hay un NPC en el area")
		return

func _update_animation(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		sprite.stop()
		sprite.animation = last_direction
		sprite.frame     = 0
	else:
		if abs(dir.x) > abs(dir.y):
			if dir.x > 0:
				sprite.play("Derecha")
				last_direction = "Derecha"
			else:
				sprite.play("Izquierda")
				last_direction = "Izquierda"
		else:
			if dir.y > 0:
				sprite.play("Abajo")
				last_direction = "Abajo"
			else:
				sprite.play("Arriba")
				last_direction = "Arriba"


# ─── Señales del Area2D ─────────────────────────────────────

func _on_interaction_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("npc"):
		nearest_npc = body
		body.toggle_interaction_prompt(true)

func _on_interaction_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("npc") and nearest_npc == body:
		body.toggle_interaction_prompt(false)
		nearest_npc = null
