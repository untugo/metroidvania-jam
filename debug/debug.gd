extends Label

@onready var controls: Label = $controls
@onready var debug: Label = $"."
@export var body: CharacterBody2D

@export var ring_manager: RingManager
@export var camera: CameraComponent
@export var hurtbox: Hurtbox
@export var hand: Hand


func _process(delta: float) -> void:
	debug.text = (
	str("FPS: ", Engine.get_frames_per_second()) + "\n" +
	"\n" +
	"player health: " + str(hurtbox.health) + "\n" +
	"\n" +
	str("velocity X: " + "%d" % abs(body.velocity.x)) + "\n" +
	str("velocity Y: " + "%d" % abs(body.velocity.y)) + "\n" +
	"\n" +
	"target: " + str(hand.targeted_object) + "\n" +
	"proximity objects: " + str(hand.proximity_objects.size()) + "\n" +
	"held object: " + str(hand.held_object) + "\n" +
	"previously held object: " + str(hand.previous_held_object) + "\n" +
	"\n" +
	str("camera state: ", camera.state) + "\n" +
	"0: DEFAULT" + "\n" +
	"1: MOVING" + "\n" +
	"2: PRE-IMPACT" + "\n" +
	"3: POST-IMPACT" + "\n" +
	"4: IMPACT" + "\n" +
	"5: CENTERING" + "\n" +
	"\n" +
	"poket rings: " + str(ring_manager.pocket_rings) + "\n" +
	"world rings: " + str(ring_manager.world_rings) + "\n" +
	"\n" +
	"Aim Target: " + str(hand.targeted_object)


)


	if hand.held_object: controls.visible = true
	else: controls.visible = false
