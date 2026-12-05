extends CanvasLayer

@onready var anim: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	layer = -1
	
func change_scene(path: String) -> void:
	
	layer = 1
	anim.play("trans")
	await anim.animation_finished
	get_tree().change_scene_to_file(path)
	anim.play_backwards("trans")
	layer = -1
	
