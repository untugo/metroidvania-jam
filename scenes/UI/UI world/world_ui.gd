extends Node

@onready var focus_arrows: Node2D = $focus_arrows
@onready var focus_pivot: Marker2D = $"focus_arrows/focus pivot"
@onready var anchor_arrows: Node2D = $"focus_arrows/focus pivot/anchor arrows"
@onready var enemy_arrows: Node2D = $"focus_arrows/focus pivot/enemy arrows"
var world: Node


func _ready() -> void:
	GLOBAL_UI.focus_arrows_node = focus_arrows
	GLOBAL_UI.focus_pivot = focus_pivot
	focus_arrows.visible = false
	
	
	GLOBAL_UI.arrows = {
		Targetable.TARGET_TYPE.ANCHOR: anchor_arrows,
		Targetable.TARGET_TYPE.ENEMY: enemy_arrows,
		#Targetable.TARGET_TYPE.RING: ring_arrows
	}
