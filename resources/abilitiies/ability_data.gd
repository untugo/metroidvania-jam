class_name AbilityResource
extends Resource

#maybe I should mve type flags here (check lost_item.gd)
@export_category("Ability Name (match player's ability manager names)")
@export var ability_name: String = "(<< null >> check ability resource)"

@export_category("Ability Type (1 = player ability, 2 = ring ability)")
@export var ability_type: int = 1

@export_category("Ability Descryption")
@export var ability_dsecryption: String = "(<< null >> check ability resource)"
