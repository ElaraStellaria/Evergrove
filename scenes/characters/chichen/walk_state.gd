extends NodeState

@export var character: CharacterBody2D
@export var animated_sprite_2d: AnimatedSprite2D
@export var navigation_agent_2d: NavigationAgent2D
@export var min_speed: float = 5.0
@export var max_speed:float = 10.0

var speed: float

func _ready() -> void:
	call_deferred("character_setup")

func character_setup() -> void:
	await get_tree().physics_frame
	
	set_movemant_target()

func set_movemant_target() -> void:
	var targrt_position: Vector2 = NavigationServer2D.map_get_random_point(navigation_agent_2d.get_navigation_map(),navigation_agent_2d.navigation_layers,false)
	navigation_agent_2d.target_position = targrt_position
	speed = randf_range(min_speed,max_speed)
	

func _on_process(_delta : float) -> void:
	pass


func _on_physics_process(_delta : float) -> void:
	if navigation_agent_2d.is_navigation_finished():
		set_movemant_target()
		return
	
	var targrt_position: Vector2 = navigation_agent_2d.get_next_path_position()
	var targrt_direction: Vector2 = character.global_position.direction_to(targrt_position)
	animated_sprite_2d.flip_h = targrt_direction.x < 0
	character.velocity = targrt_direction * speed
	character.move_and_slide()

func _on_next_transitions() -> void:
	if navigation_agent_2d.is_navigation_finished():
		character.velocity = Vector2.ZERO
		transition.emit("Idle")


func _on_enter() -> void:
	animated_sprite_2d.play("walk")


func _on_exit() -> void:
	animated_sprite_2d.stop()
