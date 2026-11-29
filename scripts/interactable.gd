class_name Interactable
extends Node

enum InteractType {PassiveAnimal, StaticBreakable}

@export var interact_type: InteractType
@export var health: int = 10;
# the thing that should be destroyed upon death, the parent node, the name is derived from this node and it's children will be checked for child behaviors
@export var parent: Node3D
@export var onhit_sound: AudioStreamPlayer3D
# no pet sound = not pettable
@export var onpet_sound: AudioStreamPlayer3D

signal attack_hit(damage: int)
signal final_blow()
signal cleanup_after()

var is_dead: bool = false

var relationships: Dictionary[String, int]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    final_blow.connect(_on_final_blow)
    cleanup_after.connect(_on_cleanup_after)

### Events
func ev_interact(i: InteractionState) -> void:
    match interact_type:
        InteractType.PassiveAnimal:
            if i.is_feeling:
                ev_pet(i.name)
            else:
                ev_attack_hit(i.damage)
        InteractType.StaticBreakable:
            if i.is_feeling:
                return
            ev_attack_hit(i.damage)


func ev_attack_hit(damage: int) -> void:
    if is_dead:
        # waiting to be cleaned up or revived from external systems
        return

    health -= damage
    attack_hit.emit(damage)
    print("Ouch i got hit for ", damage, " damage and have ", health, "!")
    onhit_sound.play()

    if health <= 0:
        is_dead = true
        final_blow.emit()

func ev_pet(who: String) -> void:
    if !onpet_sound:
        return

    if relationships.has(who):
        relationships[who] += 1
    else:
        relationships.set(who, 1)

    if relationships[who] >= 1000 and relationships[who] <= 1003:
        print(parent.name, " really likes you")

    if !onpet_sound.playing:
        onpet_sound.play()


func _on_final_blow() -> void:
    # any other kill logic goes in this fn
    # if the sound is playing we'll queue up the cleanup for later
    if onhit_sound.playing:
        onhit_sound.finished.connect(_on_cleanup_after)
        return
    else:
        _on_cleanup_after()

func _on_cleanup_after() -> void:
    if parent:
        parent.queue_free()
