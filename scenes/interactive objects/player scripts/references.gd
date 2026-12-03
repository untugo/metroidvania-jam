class_name Player
extends CharacterBody2D

#I'm tired of exports...
@onready var hand: Hand = $Hand
@onready var camera_component: CameraComponent = $"Camera Component"
@onready var movement_component: MovementComponent = $"Movement Component"
@onready var ring_manager: RingManager = $"Ring Manager"
@onready var character_ui: CanvasLayer = $CharacterUI
@onready var hurtbox: Hurtbox = $Hurtbox
