class_name Enemy
extends Targetable

@onready var debug: Label = $Debug
@onready var enemy: Node2D = $"."
@export var health: int = 3
var damage: int = 1
var velocity: Vector2




func _physics_process(_delta: float) -> void:
	if health <= 0: queue_free()
	debug.text = str("HEALTH: ", health)


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.get_collision_layer_value(7): health -= 1;

	if body is Player:
		body.hurtbox.enemy = enemy
		GLOBAL_SIGNALS.player_took_damage.emit(damage)
