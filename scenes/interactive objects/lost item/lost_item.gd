extends Node2D


@export_category("item resources")
@export var ability_resource: AbilityResource

@export_category("item type (choose one I guess)")
#isn't used yet
@export var is_item: bool = false
@export var is_note: bool = false
@export var is_ability: bool = false

@onready var lost_item: Node2D = $"."
@onready var sprite: Sprite2D = $Visuals/Sprite

@onready var visuals: Node2D = $Visuals
@onready var placeholder: Label = $Visuals/placeholder
@onready var pickup_ui_anim: AnimatedSprite2D = $"Visuals/PickupUI Anim"

var player: Player = null


func _process(delta: float) -> void:
	if player: visuals.global_position = lerp(visuals.global_position, player.global_position, 2 * delta)
	else: visuals.global_position = lerp(visuals.global_position, lost_item.global_position, 12 * delta)


func _unhandled_input(event: InputEvent) -> void:
	if !player: return
	if event.is_action_pressed("ACTION_01") and not event.is_echo():
		#ability focused for now
		if !ability_resource: 
			print("lost_item.gd: lost item: resource missing")
			return
		var ability_name = ability_resource.ability_name
		var ability_type = ability_resource.ability_type
		GLOBAL_SIGNALS.ability_unlocked.emit(ability_name, ability_type, ability_resource)
		#maybe play some fade away, then free it
		lost_item.queue_free()


func _ready() -> void:
	pickup_ui_anim.visible = false
	placeholder.visible = false


func _on_area_body_entered(body: Player) -> void:
	player = body
	pickup_ui_anim.visible = true
	placeholder.visible = true


func _on_area_body_exited(body: Player) -> void:
	player = null
	pickup_ui_anim.visible = false
	placeholder.visible = false
