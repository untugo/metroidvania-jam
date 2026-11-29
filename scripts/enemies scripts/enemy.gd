extends Node2D
#could make an enemy base class if enemies share a lot of logic such as takeing damage or dealing it

var health: int = 3
var damage: int = 1
var velocity: Vector2


#could use signals here as well, sword hits > signal is emited > enemy takes damage
func _physics_process(_delta: float) -> void:
	if health <= 0: self.queue_free()


func _on_hitbox_body_entered(body: Player) -> void:
	if body is Player: GLOBAL_SIGNALS.player_took_damage.emit(damage)
