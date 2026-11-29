extends Node2D

@export var health: int = 3
var damage: int = 1
var velocity: Vector2


func _physics_process(_delta: float) -> void:
	if health <= 0:
		queue_free()


func _on_hitbox_body_entered(body: Node2D) -> void:
	# Player deals damage to enemy
	if body.get_collision_layer_value(7):
		health -= 1
		print("Enemy health: ", health)

	# Enemy deals damage to player
	if body is Player:
		GLOBAL_SIGNALS.player_took_damage.emit(damage)
