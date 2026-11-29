class_name Pickable
extends RigidBody2D

signal landed
signal left_floor

@export var apply_torque_on_throw: bool = false
enum STATES { HELD, THROWN, LOCKED, RETURNING, DROPPED }
var state: STATES = STATES.DROPPED

var object: RigidBody2D = self
var current_holder: Node2D = null
var current_anchor: RingAnchor = null
var pick_up_locked: bool = false

var is_on_floor: bool = false
var was_on_floor: bool = false


func _ready() -> void:
	gravity_scale = 2.0
	linear_damp = 2.0
	freeze = false
	
	contact_monitor = true
	max_contacts_reported = 4


func set_state(new_state: STATES):
	if state == new_state: return
	state = new_state


#right now the holder is set from the player's "hand" when calling pick_up()
#we can use process in the sub classes to move the objects
func pick_up(holder):
	if !pick_up_locked:
		state = STATES.HELD
		object.freeze = true
		object.angular_velocity = 0.0
		object.linear_velocity = Vector2.ZERO
		current_holder = holder
		#set_physics_process(false)


func throw(direction: Vector2, power: float):
	if state == STATES.HELD or state == STATES.DROPPED:
		visible = true
		current_holder = null #there has to be a better way to do this
		set_state(STATES.THROWN)
		freeze = false
		
		linear_velocity = Vector2.ZERO
		angular_velocity = 0.0

		apply_central_impulse(direction.normalized() * power)
		if apply_torque_on_throw: apply_torque_impulse(randf_range(-200, 200))
		#set_physics_process(true)


func drop():
	pass


#AI - and I don't think this is a good implementation
func _integrate_forces(phys_state: PhysicsDirectBodyState2D) -> void:
	var found_floor := false
	var floor_normal := Vector2.UP

	# 1. Check all active contacts this physics frame
	for i in range(phys_state.get_contact_count()):
		var normal := phys_state.get_contact_local_normal(i)
		if normal.dot(Vector2.UP) > 0.7: # Floor angle threshold (~45 deg)
			found_floor = true
			floor_normal = normal
			break

	is_on_floor = found_floor

	# 2. Emit signals only on state transitions (edges)
	if is_on_floor and not was_on_floor:
		landed.emit()
	elif not is_on_floor and was_on_floor:
		left_floor.emit()

	# 3. Save current state for the next frame
	was_on_floor = is_on_floor

func trigger_ground_impact():
	GLOBAL_SIGNALS.ring_hit_anchor.emit()
