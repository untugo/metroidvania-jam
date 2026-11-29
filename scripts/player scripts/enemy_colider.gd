class_name Hurtbox
extends Node2D

@onready var player = self.get_parent()
@onready var velocity: Vector2 = player.velocity


#I'd separate logic further but we can keep this here for the sake of the Jam
var damage: int = 0
var health: int = 3
var max_health: int = 25


func _ready() -> void:
	
	GLOBAL_SIGNALS.player_took_damage.connect(take_damage)
	GLOBAL_SIGNALS.player_died.connect(trigger_death)
	#we'll use this in our game manager to restart the level, no idea how exactly that'll work tho


func take_damage(damage_value):
	health = clamp(health - damage_value, 0, max_health)
	if health <= 0: GLOBAL_SIGNALS.emit_signal("player_died")


func trigger_death():
	print("i mean you're kinda dead but i'll make you invisible for now")
	GLOBAL_SIGNALS.player_died.disconnect(trigger_death)
	player.visible = false


#I keep it in case u want this implementation back, but otherwise we can remove it
#func _on_area_2d_area_entered(area: Area2D) -> void:
	#if area.is_in_group("enemies"): health -= 1
