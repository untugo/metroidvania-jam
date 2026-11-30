class_name Ring
extends Pickable


func _process(delta: float) -> void:
	update_position(current_holder, delta)
	

func set_state(new_state: STATES):
	if state == new_state: return
	state = new_state
	
	if state == STATES.LOCKED: GLOBAL_SIGNALS.ring_hit_anchor.emit()


func pick_up(holder):
	if !landed.is_connected(trigger_ground_impact): landed.connect(trigger_ground_impact)
	set_state(STATES.HELD)
	object.freeze = true
	#object.visible = disabled for debuging
	object.angular_velocity = 0.0
	object.linear_velocity = Vector2.ZERO
	current_holder = holder
	gravity_scale = 2.0
	linear_damp = 2.0
	visible = false
	#sorry the base sctipt isn't thought out and I'm exhausted


func update_position(current_holder, delta):
	if !current_anchor: unlock()
	
	if state == STATES.LOCKED:
		global_position = global_position.lerp(current_anchor.global_position, 25.0 * delta)
	
	elif !current_holder: return
	else:
		object.global_position = current_holder.global_position
		object.rotation = current_holder.global_rotation


func request_lock(anchor: RingAnchor):
	if state == STATES.DROPPED or state == STATES.HELD: return
	set_state(STATES.LOCKED)
	
	freeze = true
	current_anchor = anchor


func unlock():
	if state == STATES.LOCKED:
		set_state(STATES.DROPPED)
		gravity_scale = 2.0
		linear_damp = 2.0
		current_anchor = null
		freeze = false
		linear_velocity.y -= 400
		linear_velocity.x += randf_range(-100, +100)


#not sure how this could work yet
func recall():
	set_state(STATES.RETURNING)


func can_dash() -> bool:
	return state == STATES.LOCKED or state == STATES.THROWN


func drop():
	pass
