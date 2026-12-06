extends Node2D

@onready var hand: Hand = %Hand
@onready var sword: Node2D = %Sword
@onready var aim_pivot: Node2D = $"aim pivot"
@onready var camera_component: CameraComponent = %"Camera Component"
@onready var movement_component: MovementComponent = $"../Movement Component"
@onready var hit_area: Area2D = %"hit area"

var damage: int = 2

var is_slashing: bool = false
var hitstoped: bool = false

var slash_timer: float = 0.0
var slash_time: float = 0.2

var cooldown_timer: float = 0.0
var cooldown_time: float = 0.3

var hitstop_timer: float = 0.0
var hitstop_time: float = 0.2


func _ready() -> void:
	hit_area.visible = false
	hit_area.monitoring = false


func _process(delta: float) -> void:
	aim_pivot.look_at(get_global_mouse_position())
	process_slash(delta)
	apply_hitstop(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ACTION_01") and !hand.proximity_objects: 
		if cooldown_timer <= 0.0: start_slash()


func start_slash():
	is_slashing = true
	hit_area.visible = true
	hit_area.monitoring = true
	sword.global_rotation = aim_pivot.global_rotation
	
	slash_timer = slash_time
	cooldown_timer = cooldown_time
	on_slash()


func process_slash(delta: float):
	if is_slashing:
		slash_timer -= delta
		if slash_timer <= 0.0:
			end_slash()
	elif cooldown_timer > 0.0:
		cooldown_timer -= delta


func end_slash():
	is_slashing = false
	hit_area.visible = false
	hit_area.monitoring = false


func on_slash():
	camera_component.impact(0.2)
	camera_component.add_shake_intensity(0.07)


func sword_body_entered(body: Node2D):
	if body is Enemy: apply_hit(body)


func apply_hitstop(delta: float):
	if !hitstoped: return

	Engine.time_scale = 0.1
	hitstop_timer -= delta / Engine.time_scale 
	
	if hitstop_timer <= 0.0: 
		Engine.time_scale = 1.0
		hitstoped = false


func _on_hit_area_area_entered(area: Area2D) -> void:
	apply_hit(area)


func apply_hit(target: Node2D):
	hitstoped = true
	hitstop_timer = hitstop_time

	var knockback_direction = (target.global_position - sword.global_position).normalized()
	if target.get_parent() is RigidBody2D: target.get_parent().apply_central_impulse(knockback_direction * 450)
	elif "velocity" in target.get_parent(): target.get_parent().velocity += knockback_direction * 200

	if target.get_parent().has_method("take_damage"): target.get_parent().take_damage(damage)
	movement_component.add_impulse(-knockback_direction * 800)
