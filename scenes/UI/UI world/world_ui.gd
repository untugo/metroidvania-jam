extends Node


@export var focus_arrows: Node2D
@export var focus_pivot: Marker2D
var world: Node

func _ready() -> void:
	focus_arrows.visible = false
	GLOBAL_UI.arrows = focus_arrows
	GLOBAL_UI.focus_pivot = focus_pivot
