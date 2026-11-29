   
extends Node2D

@onready var raycast: RayCast2D = $RayCast2D

@export var camera: CameraComponent

var is_aiming: bool = false

func _process(_delta: float) -> void:
	if is_aiming:
		var mouse_pos = get_global_mouse_position()
		var direction = (mouse_pos - raycast.global_position).normalized()

		raycast.target_position = raycast.to_local(
			raycast.global_position + direction * 1000
		)

		raycast.force_raycast_update()
		
		Engine.time_scale = 0.07

func _unhandled_input(event: InputEvent) -> void:
	
	if event.is_action_pressed("SHOOT") and not event.is_echo():
		if !is_aiming:
			start_aiming()
		else:
			shoot()


func start_aiming():
	Engine.time_scale = 0.07
	is_aiming = true
	raycast.visible = true
	camera.pre_impact()


func shoot():
	raycast.enabled = true
	
	if raycast.is_colliding():
		var colider = raycast.get_collider()
		
		var parent = colider.get_parent()
		parent.health -= 1
		
	raycast.enabled = false
	
	Engine.time_scale = 1.0
	is_aiming = false
	raycast.visible = false
	
	camera.impact()   
