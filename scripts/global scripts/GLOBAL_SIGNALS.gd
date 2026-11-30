extends Node

#fuck signals (ended up using it everywhere)
signal ring_hit_anchor
signal target_focused

#global events signals
signal ability_unlocked(ability_ID: StringName, ability_type: int, item_resource: AbilityResource)
signal player_took_damage(damage_value: int)
signal player_died
