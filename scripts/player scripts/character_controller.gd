class_name MovementComponent
extends Node

@onready var body = self.get_parent()

var direction: float
var velocity: Vector2
var dash_target

@export var jump_velocity: float = -480.0
@export var peak_velocity_air: float = 300.0
@export var peak_velocity_ground: float = 350.0

var current_friction: float
@export var friction_air: float = 100.0
@export var friction_ground: float = 2200.0
@export var turn_around_friction: float = 9850.0

var current_accel_rate: float
@export var accel_rate_air: float = 900.0
@export var accel_rate_ground: float = 2200.0

#var jump_time_timer: float
#var jump_time_timer_time: float = 2
@export var jump_cut_factor: float = 0.35
@onready var hand: Hand = $"../Hand"

var temporal_lock_timer: float
var temporal_lock_time: float


#controll flags
var can_move: bool = true           #false to lock movement
var force_stop: bool = false        #true to kill velocity
var apply_gravity: bool = true      #false to stop apply gravity gravity
var on_floor: bool  = true
var previous_dash_position: Vector2


func _physics_process(delta: float):
	if !body: return
	update_temporal_lock_timer(delta)

	if can_move:
		calculate_movement()
		apply_movement(delta)

	body.velocity = velocity
	body.move_and_slide()
	if force_stop: body.velocity = lerp(velocity, Vector2.ZERO, 4 * delta)
	velocity = body.velocity


func calculate_movement():
	direction = Input.get_action_strength("MOVE_RIGHT") - Input.get_action_strength("MOVE_LEFT")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("JUMP") and not event.is_echo():
		jump()

	if event.is_action_released("JUMP") and velocity.y < -100.0: 
		velocity.y *= jump_cut_factor

	#if event.is_action_pressed("DASH") and not event.is_echo():
		#if !hand.previous_held_object: return
		#if !hand.previous_held_object.locked: return
		#if hand.previous_held_object.has_method("can_dash") and hand.previous_held_object.can_dash():
			#dash_target = hand.previous_held_object.current_anchor
			#try_dash()


#add input buffer + coyote time later
func apply_movement(delta: float):
	on_floor = body.is_on_floor()
	var target_speed: float = peak_velocity_ground if on_floor else peak_velocity_air
	
	current_accel_rate = accel_rate_ground if on_floor else accel_rate_air
	current_friction = friction_ground if on_floor else friction_air

	if !on_floor and apply_gravity: velocity += body.get_gravity() * delta
	
	if direction != 0.0:
		var alignment: float = Vector2(velocity.x, 0.0).dot(Vector2(direction, 0.0))
		
		if alignment < 0.0:
			velocity.x = move_toward(velocity.x, 0.0, 9850 * delta)
		else:
			velocity.x = move_toward(velocity.x, direction * target_speed, current_accel_rate * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, current_friction * delta)


func jump():
	if !on_floor: return 
	velocity.y = jump_velocity


func try_dash():
	print(dash_target)
	if dash_target is Ring: ring_dash(dash_target)
	elif dash_target is RingAnchor: anchor_dash(dash_target)
	
	#debug
	else: hand.confusion()


func anchor_dash(anchor: RingAnchor):
	var dash_direction = body.global_position.direction_to(anchor.global_position)

	set_control_mode(false, false, false)
	set_velocity(Vector2.ZERO)
	set_velocity(dash_direction * 2000)


#unlockable..?
func ring_dash(ring: Ring): pass


func finish_dash():
	dash_target = null
	set_control_mode(true)
	body.velocity = velocity / 2


#used by player states
func set_control_mode(moving: bool, gravity: bool = true, stop: bool = false):
	can_move = moving
	force_stop = stop
	apply_gravity = gravity


func temporal_lock(duration: float):
	set_control_mode(false, false)
	temporal_lock_time = duration
	temporal_lock_timer = temporal_lock_time
	set_velocity(Vector2.ZERO)


func update_temporal_lock_timer(delta: float):
	if temporal_lock_timer > 0.0:
		temporal_lock_timer -= delta
		if temporal_lock_timer <= 0.0:
			set_control_mode(true, true)



func add_impulse(impulse: Vector2):
	velocity += impulse


func set_velocity(new_vel: Vector2):
	velocity = new_vel
