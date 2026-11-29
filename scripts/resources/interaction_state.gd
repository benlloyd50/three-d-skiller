class_name InteractionState
extends Resource

@export var always_hostile: bool
@export var damage: int
@export var name: String
@export var held_item: HeldItem

enum HeldItem {Hand, Pickaxe, Axe}