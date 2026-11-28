extends CanvasLayer

@onready var claimed_ability_hint: Node2D = $MarginContainer/claimed_ability_hint
@onready var ability_name: Label = $"MarginContainer/claimed_ability_hint/ability name"
@onready var ability_descryption: Label = $"MarginContainer/claimed_ability_hint/ability descryption"
@export var player: Player


func _ready() -> void:
	self.visible = false
	GLOBAL_SIGNALS.ability_unlocked.connect(on_ability_unlocked)


func on_ability_unlocked(ability_id: StringName, ability_type: int, ability_resource: AbilityResource):
	print("game_ui.gd: on_ability_unlocked")
	ability_name.text = ability_resource.ability_name + " claimed"
	ability_descryption.text = ability_resource.ability_dsecryption
	player.movement_component.set_control_mode(false, true, true)
	show_ui()


func _unhandled_input(event: InputEvent) -> void:
	if !player: return
	if event.is_action_pressed("ACTION_03") and not event.is_echo():
		player.movement_component.set_control_mode(true, true, false)
		close_ui()


func show_ui():
	#add audio + animations
	
	self.visible = true

func close_ui():
	self.visible = false
