class_name Enemy
extends Targetable

@onready var enemy: Enemy = $"."
@onready var sprite: Sprite2D = $Sprite2D
@onready var debug: Label = $Debug
@export var health: int = 3
var damage: int = 1


func _physics_process(_delta: float) -> void:
	if health <= 0: queue_free()
	debug.text = str("HEALTH: ", health)


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is Player:
		body.hurtbox.enemy = enemy
		GLOBAL_SIGNALS.player_took_damage.emit(damage)


func take_damage(ammount: int):
	health -= ammount
	#sprite.modulate
