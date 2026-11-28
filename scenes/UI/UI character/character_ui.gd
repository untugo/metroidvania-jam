extends Node
class_name PlayerUI

@export var player: Player
@onready var ring_01: Sprite2D = $"MarginContainer/HBoxContainer/socket 01/ring 01"
@onready var ring_02: Sprite2D = $"MarginContainer/HBoxContainer/socket 02/ring 02"


func _ready() -> void:
	if !player: return
	await player.ready
	player.ring_manager.ring_collected.connect(update_rings)
	player.ring_manager.ring_lost.connect(update_rings)
	update_rings()


##yes, I'm a genius!
#func update_rings():
	#if player.ring_manager.pocket_rings.size() == 1:
		#ring_01.visible = true
		#ring_02.visible = false
	#elif player.ring_manager.pocket_rings.size() == 2:
		#ring_01.visible = true
		#ring_02.visible = true
	#else:
		#ring_01.visible = false
		#ring_02.visible = false


func update_rings():
	var ring_count = player.ring_manager.pocket_rings.size()
	ring_01.visible = ring_count >= 1
	ring_02.visible = ring_count >= 2
