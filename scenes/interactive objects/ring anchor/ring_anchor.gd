class_name RingAnchor
extends Targetable

@export var anchor_locked: bool = false
@onready var ring_anchor: RingAnchor = $"."
@onready var anchor_area: Area2D = $"Anchor Area"

@onready var left: Sprite2D = $"outer layer/left"
@onready var right: Sprite2D = $"outer layer/right"
@onready var debug: Label = $debug

var can_lock: bool = false
var locked_ring: Ring = null
var locked_rings: int = 0


func _process(delta: float) -> void:
	#debug
	if locked_ring != null: debug.text = str("LOCKED RING: ", locked_ring.name) + "\n" + "PRESS  F  TO UNLOCK"
	else: debug.text = ""
	
	if locked_rings > 1: return
	if !can_lock or anchor_locked: return
	locked_ring.request_lock(ring_anchor)


func _on_anchor_area_body_entered(body: Ring) -> void:
	can_lock = true
	locked_rings += 1
	if !locked_ring:
		locked_ring = body

	if locked_rings != 2:
		left.position += Vector2(8, 0)
		right.position -= Vector2(8, 0)

func _on_anchor_area_body_exited(body: Ring) -> void:
		can_lock = false
		locked_rings -= 1

		if locked_rings == 0:
			locked_ring = null
			left.position -= Vector2(8, 0)
			right.position += Vector2(8, 0)


func _on_anchor_proximity_area_body_entered(body: Player) -> void:
	body.movement_component.dash_target = self

func _on_anchor_proximity_area_body_exited(body: Player) -> void:
	body.movement_component.dash_target = null
