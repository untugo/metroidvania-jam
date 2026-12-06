class_name Hand
extends Node2D

@export var aim_pivot: Node2D
@export var ray_cast: RayCast2D

@export var movement_component: MovementComponent
@export var ring_manager: RingManager

@export var hand_socket: Marker2D
@export var camera: CameraComponent

var is_aiming: bool = false
var proximity_objects: Array = []
var targeted_object: Node2D = null
var throw_direction: Vector2

var held_object: Pickable = null
var previous_held_object: Pickable = null
var collider_parent: Node2D


func _process(_delta: float) -> void:
	if is_aiming and aim_pivot: 
		aim_pivot.look_at(get_global_mouse_position())
		Engine.time_scale = 0.07
		if !movement_component.on_floor: camera.center_player(0.99)
	update_target()


func _on_reach_body_entered(body: Pickable) -> void:
	proximity_objects.append(body)

func _on_reach_body_exited(body: Node2D) -> void:
	proximity_objects.erase(body)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ACTION_01") and not event.is_echo():
		#if held_object: held_object.drop() #doesn't work at the moment
		try_pick()

	if event.is_action_pressed("ACTION_02") and not event.is_echo() and !is_aiming:
		if held_object: start_aiming()
		else: equip_ring_from_inventory()

	if event.is_action_released("ACTION_02") and is_aiming:
		try_throw()

	#I think I could've done this on the anchor itself...
	if event.is_action_pressed("ACTION_03") and not event.is_echo():
		if ring_manager.world_rings.is_empty(): return
		var ring: Ring = ring_manager.world_rings.get(0)
		if ring and ring.state != ring.STATES.THROWN: 
			ring.unlock()
			ring_manager.world_rings.pop_front()
		else: confusion()


func start_aiming():
	ray_cast.enabled = true
	is_aiming = true
	if aim_pivot: aim_pivot.visible = true
	Engine.time_scale = 0.0
	
	#if movement_component.on_floor:
		#movement_component.add_impulse(Vector2(0.0, -300.0)) meh...
	#a signal based approach might be better for modularity
	camera.pre_impact()


func stop_aiming():
	is_aiming = false
	if aim_pivot: aim_pivot.visible = false
	Engine.time_scale = 1.0
	#a signal based approach might be better for modularity
	camera.impact()


func update_target():
	var new_target: Node2D = null
	var collider: Area2D
	
	if is_aiming and ray_cast.is_colliding(): collider = ray_cast.get_collider()
	if collider: new_target = collider.get_parent()
	if targeted_object == new_target: return

	targeted_object = new_target
	if targeted_object is Targetable: GLOBAL_UI.focus_arrows(targeted_object)
	else: GLOBAL_UI.focus_arrows(null)
	#else: ... for other types..?

	#targeted_object is Interactable:
		#GLOBAL_UI.show_interaction_prompt(targeted_object) expansion..?


#placeholder
func confusion():
	print("nothing happened")


func try_pick():
	for object: Pickable in proximity_objects:
		if object == held_object or object.state == object.STATES.HELD:
			continue
		
		pick_up(object); return


func pick_up(object: Pickable):
	if !object: return

	if object is Ring:
		object.pick_up(hand_socket)
		ring_manager.register_ring(object)
		if !held_object is Ring: drop_held_object()
	else: 
		object.pick_up(hand_socket)

	if object.state == object.STATES.HELD: held_object = object


func drop_held_object():
	if !held_object: return
	held_object.set_state(held_object.STATES.DROPPED)
	held_object.current_holder = null
	held_object.freeze = false
	held_object.visible = true
	held_object = null


func try_throw():
	if is_instance_valid(targeted_object) and targeted_object is RingAnchor and held_object is Ring: 
		throw_held_object_at_anchor(targeted_object)
	
	else: throw_held_object()


func equip_ring_from_inventory():
	if held_object: return
	var ring: Ring = ring_manager.get_available_ring()

	if !ring or held_object: 
		confusion(); return

	held_object = ring
	held_object.state = held_object.STATES.HELD
	start_aiming()


func throw_held_object():
	if !held_object: 
		stop_aiming(); return

	throw_direction = Vector2.RIGHT.rotated(aim_pivot.global_rotation).normalized()
	held_object.throw(throw_direction, 300.242)
	stop_aiming()

	if held_object is Ring: 
		ring_manager.get_last_thrown_ring(held_object)
		ring_manager.unregister_ring(held_object)

	movement_component.add_impulse(Vector2(throw_direction.x, 0.0) * 130)
	previous_held_object = held_object
	held_object = null


func throw_held_object_at_anchor(anchor: RingAnchor):
	if !held_object or !anchor: return
	
	var object: Ring = held_object
	var anchor_position: Vector2 = anchor.global_position
	var throw_power: float = 900.242
	throw_direction = object.global_position.direction_to(anchor_position)
	stop_aiming()

	if !anchor.locked_ring:
		object.gravity_scale = 0.0
		object.linear_damp = 0.0
		object.throw(throw_direction, throw_power)
		movement_component.set_control_mode(false, false)
		movement_component.set_velocity(Vector2.ZERO)
		movement_component.add_impulse(-throw_direction * 700)
		movement_component.set_control_mode(true, true)
		
		ring_manager.unregister_ring(object)
	else: throw_held_object(); return

	previous_held_object = object
	held_object = null
