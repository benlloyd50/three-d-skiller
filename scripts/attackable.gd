extends Node

@export var health: int = 10;
@export var despawn_on_death: Node3D
@export var onhit_sound: AudioStreamPlayer3D

signal attack_hit(damage: int)
signal final_blow()
signal cleanup_after()

var is_dead: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    final_blow.connect(_on_final_blow)
    cleanup_after.connect(_on_cleanup_after)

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

func _on_final_blow() -> void:
    # any other kill logic goes in this fn
    # if the sound is playing we'll queue up the cleanup for later
    if onhit_sound.playing:
        onhit_sound.finished.connect(_on_cleanup_after)
        return
    else:
        _on_cleanup_after()

func _on_cleanup_after() -> void:
    if despawn_on_death:
        despawn_on_death.queue_free()
