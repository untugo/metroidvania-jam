extends Pickable

# 0.003 platform is not floor
# 0.005 platform is floor

# We could make the platform break to avoid players abusing it
# It respawns shortly after tho

@export var phycical: bool = true
@export var respawnable: bool = false
@export var respawn_time: float = 2.0
@export var on_floor: bool = false

@onready var falling_timer: Timer = $FallingTimer
@onready var respawn_timer: Timer = $RespawningTimer
@onready var ground_detector: RayCast2D = $GroundDetection

@onready var initial_position: Vector2 = self.position
@onready var initial_rotation: float = self.rotation

var dropp_check_timer: float
var drop_check_time: float = 0.15


func _ready() -> void:
	freeze_mode = self.FREEZE_MODE_KINEMATIC
	self.freeze = not phycical


func _physics_process(delta: float) -> void:
	self.freeze = not phycical

	if state == STATES.THROWN and linear_velocity.length() < 10.0:
		dropp_check_timer -= delta
	else:
		dropp_check_timer = drop_check_time

	if dropp_check_timer <= 0.0:
		pick_up_locked = false
		set_state(STATES.DROPPED)
		set_physics_process(false)
		
	on_floor = ground_detector.is_colliding()


func pick_up(holder):
	if !pick_up_locked:
		if !landed.is_connected(trigger_ground_impact):
			landed.connect(trigger_ground_impact)
		state = STATES.HELD
		phycical = false
		object.freeze = true
		object.angular_velocity = 0.0
		object.linear_velocity = Vector2.ZERO
		set_physics_process(false)


func throw(direction: Vector2, power: float):
	if state == STATES.HELD or state == STATES.DROPPED:
		pick_up_locked = true
		dropp_check_timer = drop_check_time
		visible = true
		current_holder = null
		set_state(STATES.THROWN)
		phycical = true
		respawn_timer.start()
		freeze = false

		linear_velocity = Vector2.ZERO
		angular_velocity = 0.0

		apply_central_impulse(direction.normalized() * power)
		if apply_torque_on_throw:
			apply_torque_impulse(randf_range(-200, 200))
		set_physics_process(true)


func _on_pickable_area_body_exited(body: Player) -> void:
	if state == STATES.HELD:
		body.hand.drop_held_object()


func _on_player_checker_area_entered(_area: Area2D) -> void:
	falling_timer.start()


func _on_falling_timer_timeout() -> void:
	phycical = true
	if respawnable:
		respawn_timer.wait_time = respawn_time
		respawn_timer.start()


func _on_respawning_timer_timeout() -> void:
	phycical = false
	freeze = true
	global_position = initial_position
	global_rotation = initial_rotation
	set_physics_process(false)
