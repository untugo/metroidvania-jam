extends Node

#specify type later
var focus_pivot: Marker2D

var focus_arrows_node: Node2D
var anchor_arrows: Node2D
var enemy_arrows: Node2D
var ring_arrows: Node2D

var arrows: Dictionary = {}
var target: Targetable


func _ready() -> void:
	GLOBAL_SIGNALS.target_focused.connect(focus_arrows)


func _process(delta: float) -> void:
	if !target: return

	var arrow = arrows.get(target.target_type)
	arrow.global_position = target.global_position
	focus_pivot.rotation += 22.0 * delta


func focus_arrows(focus_target: Targetable):
	for ui_element in arrows.values(): ui_element.visible = false; target = focus_target
	if !target: target = null; set_process(false); focus_arrows_node.visible = false; return

	var ui_element_type = arrows.get(target.target_type)
	if !ui_element_type: target = null; set_process(false); return

	focus_arrows_node.visible = true
	ui_element_type.visible = true
	set_process(true)
