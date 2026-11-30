class_name InteractionState
extends Resource

@export var always_hostile: bool
@export var damage: int
@export var name: String
@export var held_item: HeldItem
@export var is_feeling: bool
# interactor's pos
@export var pos: Vector3

enum HeldItem {Hand, Pickaxe, Axe}