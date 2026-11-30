class_name CameraComponent
extends Node

var world: Node
@export var camera: Camera2D
@export var body: CharacterBody2D

enum STATES { DEFAULT, MOVING, PRE_IMPACT, POST_IMPACT, IMPACT, CENTERED}
var state: STATES = STATES.DEFAULT

var min_zoom: Vector2 = Vector2(1.4, 1.4)
var max_zoom: Vector2 = Vector2(0.90, 0.90)
var target_zoom: Vector2

var centering_zoom: Vector2 = Vector2.ZERO
var base_zoom: Vector2 = Vector2(1.1, 1.1)
var base_offset: Vector2 = Vector2(0, -180)


var movement_zoom: Vector2
var impact_base_zoom: Vector2= Vector2.ZERO
var impact_zoom_ofset: Vector2 = Vector2.ZERO

var reset_zoom_timer: float
var reset_zoom_time: float = 2.5

var update_zoom_timer: float
var update_zoom_time: float = 1.0

var idle_timer: float
var idle_timer_time: float = 7.0
#var default_position: Vector2

var reset_delay_time: float = 1.2
var reset_delay: float

var impact_timer: float
var lerp_speed: float

var decay: float = 0.8
var shake_intensity: float = 0.0

var max_shake_offset: Vector2 = Vector2(100, 75)
var max_shake_roll: float = 0.1

var current_shake_offset: Vector2 = Vector2.ZERO
var current_shake_roll: float = 0.0

var lock_updates: bool = false


func _ready() -> void:
	world = get_viewport().get_tree().current_scene
	call_deferred("reparent_camera")
	
	camera.zoom = base_zoom
	target_zoom = base_zoom
	idle_timer = idle_timer_time
	reset_zoom_timer = reset_zoom_time
	update_zoom_timer = update_zoom_time
	camera.global_position = body.global_position
	
	GLOBAL_SIGNALS.ring_hit_anchor.connect(on_ring_hit_anchor)


func reparent_camera():
	camera.reparent(world, true)
	camera.global_position = body.global_position


func _process(delta: float) -> void:
	if !body: return

	apply_shake(delta)
	#if !lock_updates:
	update_state(delta)
	update_movement_state(delta)
	update_camera(delta)


func set_state(new_state: STATES):
	if state == new_state: return
	state = new_state

	match state:
		STATES.DEFAULT:
			target_zoom = base_zoom
			lerp_speed = 0.8
		
		STATES.MOVING:
			target_zoom = max_zoom
			lerp_speed = 0.8

		STATES.PRE_IMPACT: 
			lerp_speed = 1

		STATES.IMPACT:
			lerp_speed = 1

		STATES.POST_IMPACT:
			target_zoom = base_zoom
			lerp_speed = 8

		STATES.CENTERED:
			target_zoom = centering_zoom
			lerp_speed = 50


func update_state(delta: float):
	if state == STATES.IMPACT:
		impact_timer -= delta * 2
		if impact_timer <= 0.0: post_impact(0.9)

	if state == STATES.POST_IMPACT:
		impact_timer -= delta
		if impact_timer <= 0.0: set_state(STATES.DEFAULT)


func update_movement_state(delta: float):
	var velocity: float = absf(body.velocity.x)

	if state == STATES.DEFAULT:
		if velocity >= 200.0:
			reset_zoom_timer = reset_zoom_time
			update_zoom_timer -= 1 * delta
			if update_zoom_timer <= 0.0: set_state(STATES.MOVING)

	if state == STATES.MOVING and velocity <= 0.0:
		update_zoom_timer = update_zoom_time
		reset_zoom_timer -= 1 * delta
		if reset_zoom_timer <= 0.0: set_state(STATES.DEFAULT)

	if body.velocity.y >= 500.0:
		base_offset.y = lerp(base_offset.y, 620.0, 0.9 * delta)
	else: base_offset.y = lerp(base_offset.y, -180.0, 1.6 * delta)


func update_camera(delta: float):
	if state == STATES.CENTERED:
		camera.global_position.x = lerp(camera.global_position.x, body.global_position.x, lerp_speed * delta)
		base_offset = base_offset.lerp(Vector2.ZERO, lerp_speed * delta)
		camera.offset = base_offset + current_shake_offset
		camera.zoom = camera.zoom.lerp(target_zoom, delta * lerp_speed)
		camera.rotation = current_shake_roll
		
		if camera.global_position.distance_to(body.global_position) <= 2.0 and base_offset.length() <= 2.0: release_centering()
		return

	camera.global_position.x = lerp(camera.global_position.x, body.global_position.x, 4.0 * delta)
	camera.global_position.y = lerp(camera.global_position.y, body.global_position.y, 12.0 * delta)
	camera.offset = base_offset + current_shake_offset
	camera.zoom = camera.zoom.lerp(target_zoom, delta * lerp_speed)
	camera.rotation = current_shake_roll


func pre_impact(force: float = 0.2):
	set_state(STATES.PRE_IMPACT)
	target_zoom -= Vector2(force, force)


func impact(force: float = -0.013, duration: float = 0.15):
	impact_base_zoom = target_zoom
	impact_zoom_ofset = Vector2(force, force)
	target_zoom = impact_base_zoom + impact_zoom_ofset
	impact_timer = duration
	set_state(STATES.IMPACT)
	add_shake_intensity(0.03)


func post_impact(duration: float = 1.25):
	target_zoom = base_zoom
	impact_timer = duration
	set_state(STATES.POST_IMPACT)


#...no one will ever know...
func on_ring_hit_anchor():
	add_shake_intensity(0.1)


func add_shake_intensity(ammount: float = 0.2):
	shake_intensity = min(shake_intensity + ammount, 1.0)


func apply_shake(delta: float) -> void:
	if shake_intensity > 0.0:
		shake_intensity = max(shake_intensity - decay * delta, 0.0)

		current_shake_roll = max_shake_roll * shake_intensity * randf_range(-1, 1)
		current_shake_offset.x = max_shake_offset.x * shake_intensity * randf_range(-1, 1)
		current_shake_offset.y = max_shake_offset.y * shake_intensity * randf_range(-1, 1)
	else:
		current_shake_offset = Vector2.ZERO
		current_shake_roll = 0.0


func lock_camera_updates(lock: bool = true):
	lock_updates = lock


func center_player(zoom: float):
	centering_zoom = Vector2(zoom, zoom)
	set_state(STATES.CENTERED)


func release_centering():
	set_state(STATES.DEFAULT)


func move_camera_to_marker(delta: float, target: Marker2D, zoom: float):
	var target_zoom = Vector2(zoom, zoom)
	camera.global_position = lerp(camera.global_position, target.global_position, 25 * delta)
	camera.zoom = lerp(camera.zoom, target_zoom, 10 * delta)


#func update_ring_camera(delta):
	##if !alt_camera: return
	##if alt_camera.is_current():
	
	#var target_position: Vector2 = marker.global_position
	#camera.drag_horizontal_enabled = false
	#camera.global_position = lerp(camera.global_position, target_position, 150 * delta)
	#else: return
