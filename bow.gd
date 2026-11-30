extends Node2D

@onready var player: Player = $".."

@onready var aim_pivot: Node2D = $"aim pivot"
@onready var arrow: Sprite2D = $"aim pivot/Arrow"
@onready var raycast: RayCast2D = $"aim pivot/RayCast"

var aim_time: float = 1.50
var aim_timer: float = 0.0

var aim_direction: Vector2 = Vector2.ZERO
var is_aiming: bool = false


func _process(delta: float) -> void:
	aim_pivot.look_at(get_global_mouse_position())
	if is_aiming: 
		start_aiming() 
		aim_timer -= delta / Engine.time_scale
		if aim_timer <= 0.0: shoot()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("SHOOT") and not event.is_echo(): if !is_aiming: start_aiming()
	if event.is_action_released("SHOOT") and is_aiming: shoot()


func start_aiming():
	if !is_aiming: aim_timer =aim_time

	is_aiming = true
	raycast.visible = true
	aim_direction = (get_global_mouse_position() - raycast.global_position).normalized()

	Engine.time_scale = 0.07
	player.camera_component.add_shake_intensity(0.00070)
	player.camera_component.pre_impact(-0.002)
	raycast.force_raycast_update()
	arrow.visible = true


func shoot():
	raycast.enabled = true
	arrow.visible = false
	
	if raycast.is_colliding():
		var colider = raycast.get_collider()
		var parent = colider.get_parent()
		parent.health -= 1
	
	raycast.enabled = false
	Engine.time_scale = 1.0
	
	is_aiming = false
	raycast.visible = false
	player.camera_component.impact(-12, 0.013)
	player.movement_component.set_control_mode(false, false)
	player.movement_component.set_velocity(Vector2.ZERO)
	player.movement_component.add_impulse(-aim_direction.normalized() * 670)
	player.movement_component.set_control_mode(true, true)
	player.movement_component.jump_cut_factor = 1.0 #I wish we invested in a state mashine at this point... get's reset on jump
