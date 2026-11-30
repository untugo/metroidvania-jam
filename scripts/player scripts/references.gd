class_name Player
extends CharacterBody2D

#I'm tired of exports...
@onready var hand: Hand = $Hand
@onready var camera_component: CameraComponent = $"Camera Component"
@onready var movement_component: MovementComponent = $"Movement Component"
@onready var ring_manager: RingManager = $"Ring Manager"
@onready var character_ui: CanvasLayer = $CharacterUI
@onready var ground_checker: RayCast2D = $"Ground Checker"


#fix later
func _physics_process(delta: float) -> void:
	var normal = ground_checker.get_collision_normal()
	var target_rotation = normal.angle() + PI / 2
	global_rotation = lerp_angle(rotation, target_rotation, 20.0 * delta)
