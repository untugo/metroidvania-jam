class_name RingManager
extends Node

signal ring_collected
signal ring_lost

var pocket_rings: Array[Ring] = []
var world_rings: Array[Ring] = []
var last_thrown_ring: Ring = null


func register_ring(ring: Ring):
	pocket_rings.append(ring)
	world_rings.erase(ring)
	ring_collected.emit()
	ring.set_collision_layer_value(6, false)
	ring.set_collision_layer_value(16, true)


func unregister_ring(ring: Ring):
	pocket_rings.erase(ring)
	world_rings.push_front(ring)
	ring_lost.emit()
	ring.set_collision_layer_value(6, true)
	ring.set_collision_layer_value(16, false)


func get_last_thrown_ring(ring: Ring):
	last_thrown_ring = ring


func get_available_ring():
	for ring in pocket_rings:
		if !ring: return
		return ring


func get_dash_target(origin: Vector2, preferred_ring: Ring = null) -> Ring:
	#get targeted ring
	if preferred_ring and preferred_ring.can_dash_to(): return preferred_ring
	if last_thrown_ring and last_thrown_ring.can_dash_to(): return last_thrown_ring
	#get last thrown ring

	#get closest ring
	var closest_ring: Ring = null
	var closest_distance: float = INF

	for ring in pocket_rings:
		if !(ring):
			continue

		if !ring.can_dash_to():
			continue

		var distance: float = origin.distance_to(ring.global_position)

		if distance < closest_distance:
			closest_distance = distance
			closest_ring = ring
	return closest_ring
