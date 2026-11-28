extends Node


#anchor jump, anchor slam..?
var player_abilities: Dictionary = {"ring": false, "ground_slam": false}
var ring_abilities: Dictionary = {"anchor_dash": false, "ring_dash": false}


func _ready() -> void:
	GLOBAL_SIGNALS.ability_unlocked.connect(unlock_ability)


func unlock_ability(ability_name: StringName, ability_type: int, ability_resource: AbilityResource):
	var target_dictionary: Dictionary

	match ability_type:
		1: target_dictionary = player_abilities
		2: target_dictionary = ring_abilities

	if not target_dictionary.has(ability_name):
		print("ability_manager.gd: match the ability name inside the ability resource")
		return

	print("ability_manager.gd: ability_unlocked: " + ability_name)
	target_dictionary[ability_name] = true
