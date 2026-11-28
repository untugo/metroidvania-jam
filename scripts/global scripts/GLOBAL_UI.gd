extends Node

var focus_pivot: Marker2D
#specify type later
var target: RingAnchor
var arrows


func _process(delta: float) -> void:
	if !focus_pivot or !target: return
	arrows.global_position = target.global_position
	focus_pivot.rotation += 24 * delta


func focus_arrows(target_anchor: RingAnchor):
	target = target_anchor
	if !target: 
		arrows.visible = false
		set_process(false)
		return
	if target:
		arrows.global_position = target.global_position
		arrows.visible = true
		set_process(true)
