extends Node2D

@onready var player: Player = $".."
@onready var aim_pivot: Node2D = $"aim pivot"
@onready var arrow: Sprite2D = $"aim pivot/Arrow"
@onready var raycast: RayCast2D = $"aim pivot/RayCast"

var damage: int = 1

var aim_time: float = 1.50
var aim_timer: float = 1.50

var current_collider
var aim_direction: Vector2 = Vector2.ZERO
var is_aiming: bool = false


func _process(delta: float) -> void:
	aim_pivot.look_at(get_global_mouse_position())
	aim_direction = (get_global_mouse_position() - raycast.global_position).normalized()

	if is_aiming: 
		start_aiming()
		aim_timer -= delta / Engine.time_scale
		if aim_timer <= 0.0: shoot()


#fun fact, I'm not getting paid enough... in fact, I'm not getting paied at all!
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("SHOOT") and not event.is_echo(): if !is_aiming: start_aiming()
	if event.is_action_released("SHOOT") and is_aiming: shoot()


#not everything needs to be in process
func start_aiming():
	is_aiming = true
	arrow.visible = true
	raycast.enabled = true 
	raycast.visible = true
	raycast.force_raycast_update()

	Engine.time_scale = 0.07
	player.camera_component.add_shake_intensity(0.00072)
	player.camera_component.pre_impact(-0.008)
	player.camera_component.center_player(0.90)

	if raycast.is_colliding(): 
		current_collider = raycast.get_collider()
		if current_collider.get_parent() is Targetable: 
			GLOBAL_UI.focus_arrows(current_collider.get_parent())
	else:
		current_collider = null
		GLOBAL_UI.focus_arrows(null)


func shoot():
	is_aiming = false
	aim_timer = aim_time
	arrow.visible = false
	raycast.enabled = false
	raycast.visible = false
	GLOBAL_UI.focus_arrows(null)

	Engine.time_scale = 1.0
	player.camera_component.impact(-12, 0.013)
	player.movement_component.set_control_mode(false, false)
	player.movement_component.jump_cut_factor = 1.0 #I wish we just invested in a state machine at this point... get's reset on jump
	player.movement_component.set_velocity(Vector2.ZERO)
	player.movement_component.set_velocity(-aim_direction.normalized() * 670)
	player.movement_component.friction_air = 100
	player.movement_component.set_control_mode(true, true)

	#signalssignalssignals...
	if !current_collider: return
	if current_collider.get_parent() is Enemy:
		current_collider.get_parent().take_damage(damage)
		current_collider = null
