class_name MovementComponent
extends Node

@onready var body: Player = self.get_parent()
@onready var ground_checker: RayCast2D = $"../Ground Checker"

var on_floor: bool  = true
var on_wall: bool  = false
var direction: float
var velocity: Vector2
var dash_target

@export var jump_velocity: float = -500.0
@export var peak_velocity_air: float = 300.0
@export var peak_velocity_ground: float = 500.0
var gravity_scale: Vector2
var def_gravity_scale: Vector2

var current_friction: float
@export var friction_air: float = 750.0
@export var friction_ground: float = 3400.0
@export var turn_around_friction: float = 10000.0

var current_accel_rate: float
@export var accel_rate_air: float = 1650.0
@export var accel_rate_ground: float = 2800.0

@export var jump_cut_factor: float = 0.35
@onready var hand: Hand = $"../Hand"

# these guys are for the walljump itself
@export var wall_jump_horizontal: float = 300.0
@export var wall_jump_up_velocity: float = 480.0
@export var wall_jump_decay: float = 85.42
@export var wall_jump_min_velocity: float = 220.0

# these three are for locking the movement
@export var wall_jump_lock_time: float = 0.2

var wall_jump_lock_timer: float = 0.0
var wall_jumps_used: int = 0

# good gamedesign fellas
@export var wall_coyote_time: float = 0.15

var wall_coyote_timer: float = 0.2
var last_wall_normal: Vector2 = Vector2.ZERO

# wall slide
@export var wall_slide_speed: float = 90.0
@export var wall_slide_max_speed: float = 380.0
@export var wall_slide_ramp_time: float = 1.0

var wall_slide_timer: float = 0.0

var temporal_lock_timer: float
var temporal_lock_time: float

var coyote_timer: float
var coyote_timer_time: float = 0.20

var jump_buffer_timer: float = 0.0
var jump_buffer_time: float = 0.12
#there's a wird glitch where jump release is ignored, doesn't break anything, skip for now

var available_jumps: int
var available_jumps_max: int = 1

#controll flags
var can_move: bool = true     #false to lock movement
var force_stop: bool = false  #true to kill velocity
var gravity: bool = true      #false to stop apply gravity gravity

# dash fix
var active_anchor: RingAnchor = null
@export var dash_speed: float = 2000.0
@export var dash_arrive_distance: float = 25.0

var can_dash: bool = true
var was_on_floor: bool = true

#could use for cool stuff later on
#var wall_normal: Vector2 = body.get_wall_normal()
#var on_wall_direction: float = sign(-wall_normal.x)


func _ready() -> void:
	gravity_scale = body.get_gravity()
	def_gravity_scale = body.get_gravity()


func _physics_process(delta: float):
	if !body: return

	corner_correction(6, delta)
	was_on_floor = on_floor
	on_floor = body.is_on_floor()
	on_wall = body.is_on_wall()

	if on_floor and !was_on_floor:
		can_dash = true

	on_floor = body.is_on_floor()
	on_wall = body.is_on_wall()

	apply_ground_alignement(delta)
	update_temporal_lock_timer(delta)
	update_wall_coyote(delta)

	if active_anchor != null:
		process_anchor_dash(delta)
	else:
		wall_slide(delta)
		if can_move:
			calculate_movement(delta)
			apply_movement(delta)
		if gravity and !on_floor:
			velocity += body.get_gravity() * delta

	body.velocity = velocity
	body.move_and_slide()
	if force_stop:
		body.velocity = lerp(velocity, Vector2.ZERO, 4 * delta)
	velocity = body.velocity


func apply_ground_alignement(delta):
	var normal = ground_checker.get_collision_normal()
	var target_rotation = normal.angle() + PI / 2
	body.global_rotation = lerp_angle(body.global_rotation, target_rotation, 20.0 * delta)
	if abs(target_rotation) > 1.12: body.global_rotation = lerp_angle(body.global_rotation, 0.0, 20.0 * delta)
	if !on_floor: body.rotation = 0.0


func calculate_movement(delta):
	direction = Input.get_action_strength("MOVE_RIGHT") - Input.get_action_strength("MOVE_LEFT")
	
	if on_floor and velocity.y >= 0.0:
		coyote_timer = coyote_timer_time
		available_jumps = available_jumps_max
	else: coyote_timer -= delta

	if Input.is_action_just_pressed("JUMP"): jump_buffer_timer = jump_buffer_time
	else: jump_buffer_timer -= delta
	
	# i modified this part 
	if jump_buffer_timer > 0.0:
		if on_floor or coyote_timer > 0.0:
			jump()
		elif wall_coyote_timer > 0.0:
			wall_jump()


#VolTer - Corner Correction in 3 minutes
func corner_correction(ammount: int, delta: float):
	#vetical corection
	#checks if moving the player at it's current y velocity will result in a collision
	if velocity.y <= 0.0 and body.test_move(body.global_transform, Vector2(0.0, velocity.y * delta)):
		#steps outward 1 pixel at a time up to the max forgiveness distance / ammount
		for i in range(1, ammount):
			#this bit is confusing
			for j in [-1.0, 1.0]:
				#pretends the player moved i pixels left or right and if the player can move straight up without colliding applies the offset
				if !body.test_move(body.global_transform.translated(Vector2(i * j, 0)), Vector2(0, velocity.y * delta)):
					body.translate(Vector2(i * j, 0))
					return

	#horizontal corection
	#checks if moving the player at it's current x velocity will result in a collision
	if !on_floor and velocity.x != 0.0 and body.test_move(body.global_transform, Vector2(velocity.x * delta, 0.0)):
		# Only step upward (-Y) to lift the player over a ledge
		for i in range(1, ammount * 1.5):
			var offset: Vector2 = Vector2(0.0, -i)
			#pretends the player moved -i pixels and if the player can move straight foeward without colliding applies the offset
			if !body.test_move(body.global_transform.translated(offset), Vector2(velocity.x * delta, 0.0)): 
				body.global_position += offset
				velocity * 6
				return


func _unhandled_input(event: InputEvent) -> void:
	#moved away to sync to process
	#if event.is_action_pressed("JUMP") and not event.is_echo():
		#jump()

	if event.is_action_released("JUMP") and velocity.y < -100.0: 
		velocity.y *= jump_cut_factor
		gravity_scale *= 800

	if event.is_action_pressed("DASH") and not event.is_echo():
		try_dash()


func apply_movement(delta: float):
	if wall_jump_lock_timer > 0.0:
		wall_jump_lock_timer = max(wall_jump_lock_timer - get_physics_process_delta_time(), 0.0)
		return
	
	on_floor = body.is_on_floor()
	on_wall = body.is_on_wall()
	var target_speed: float = peak_velocity_ground if on_floor else peak_velocity_air
	
	current_accel_rate = accel_rate_ground if on_floor else accel_rate_air
	current_friction = friction_ground if on_floor else friction_air
	
	if direction != 0.0:
		var alignment: float = Vector2(velocity.x, 0.0).dot(Vector2(direction, 0.0))
		if on_floor and alignment < 0.0:
			velocity.x = move_toward(velocity.x, 0.0, 9850 * delta)
		else:
			velocity.x = move_toward(velocity.x, direction * target_speed, current_accel_rate * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, current_friction * delta)


func apply_gravity(delta):
	if gravity:
		if !on_floor:
			velocity += gravity_scale * delta
			print(gravity_scale)
		else:
			gravity_scale = def_gravity_scale


func jump():
	if (on_floor or coyote_timer > 0.0) and available_jumps > 0:
		available_jumps -= 1
		velocity.y = jump_velocity
		coyote_timer = 0.0
		jump_buffer_timer = 0.0
		jump_cut_factor = 0.35
		wall_jumps_used = 0


func try_dash():
	if !can_dash or active_anchor != null:
		return

	if dash_target is Ring:
		ring_dash(dash_target)
	elif dash_target is RingAnchor:
		anchor_dash(dash_target)
	else:
		hand.confusion()


func anchor_dash(anchor: RingAnchor):
	if not is_instance_valid(anchor) or !can_dash:
		return

	can_dash = false
	active_anchor = anchor
	dash_target = null
	set_control_mode(false, false, false)


func process_anchor_dash(_delta: float):
	if not is_instance_valid(active_anchor):
		finish_dash()
		return

	var to_anchor: Vector2 = active_anchor.global_position - body.global_position
	if to_anchor.length() <= dash_arrive_distance:
		finish_dash()
		return

	velocity = to_anchor.normalized() * dash_speed


func finish_dash():
	active_anchor = null
	dash_target = null
	velocity *= 0.5
	set_control_mode(true, true, false)


#unlockable..?
func ring_dash(ring: Ring): pass


#used by player states
func set_control_mode(moving: bool, gravity: bool = true, stop: bool = false):
	can_move = moving
	force_stop = stop
	gravity = gravity


func temporal_lock(duration: float):
	set_control_mode(false, false)
	temporal_lock_time = duration
	temporal_lock_timer = temporal_lock_time


func update_temporal_lock_timer(delta: float):
	if temporal_lock_timer > 0.0:
		temporal_lock_timer -= delta
		if temporal_lock_timer <= 0.0:
			set_control_mode(true, true)


func add_impulse(impulse: Vector2):
	velocity += impulse

func set_velocity(new_vel: Vector2):
	velocity = new_vel
	

func update_wall_coyote(delta: float):
	if body.is_on_wall() and !body.is_on_floor():
		wall_coyote_timer = wall_coyote_time
		last_wall_normal = body.get_wall_normal()
	else:
		wall_coyote_timer = max(wall_coyote_timer - delta, 0.0)


func wall_jump():
	if wall_coyote_timer <= 0.0:
		return

	var jump_strength = max(
		wall_jump_up_velocity - wall_jumps_used * wall_jump_decay,
		wall_jump_min_velocity
	)

	wall_jumps_used += 1

	velocity.x = last_wall_normal.x * wall_jump_horizontal
	velocity.y = -jump_strength

	wall_jump_lock_timer = wall_jump_lock_time
	wall_coyote_timer = 0.0
	jump_buffer_timer = 0.0
	coyote_timer = 0.0
	available_jumps = 0
	body.camera_component.set_state(body.camera_component.STATES.DEFAULT)


func wall_slide(delta: float):
	
	if body.is_on_wall() and !body.is_on_floor() and velocity.y > 0.0:
		wall_slide_timer += delta
		
		#tbh im not sure what the clamp/lerp/min f thingies do, thats something the ai suggested to do the proper math
		var progress = clampf(wall_slide_timer / wall_slide_ramp_time, 0.0, 1.0)

		var target_speed = lerpf(
			wall_slide_speed,
			wall_slide_max_speed,
			progress
		)

		velocity.y = minf(velocity.y, target_speed)
	else:
		wall_slide_timer = 0.0
