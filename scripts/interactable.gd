class_name Interactable
extends Node

enum InteractType {PassiveAnimal, StaticBreakable}

@export var interact_type: InteractType
@export var health: int = 10;
# the thing that should be destroyed upon death, the parent node, the name is derived from this node and it's children will be checked for child behaviors
@export var parent: Node3D
# should only be set if the object is movable
@export var body: RigidBody3D
@export var onhit_sound: AudioStreamPlayer3D
# no pet sound = not pettable
@export var onpet_sound: AudioStreamPlayer3D
@export var ground_check: RayCast3D

signal final_blow()
signal cleanup_after()

var is_dead: bool = false

var relationships: Dictionary[String, int]

var is_knocked_back: bool
var knockback_direction: Vector3
var knockback_force: float
@export var knockback_timer: Timer = Timer.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    final_blow.connect(_on_final_blow)
    cleanup_after.connect(_on_cleanup_after)
    knockback_timer.timeout.connect(_on_knockbacktimer_timeout)

func _physics_process(delta: float) -> void:
    if is_knocked_back:
        body.linear_velocity = _gravity(delta)
        body.move_and_collide(knockback_direction * knockback_force * delta)
        print("body pos", body.transform.origin)

### Events
func ev_interact(i: InteractionState) -> void:
    match interact_type:
        InteractType.PassiveAnimal:
            if i.is_feeling:
                ev_pet(i.name)
            else:
                ev_attack_hit(i)
        InteractType.StaticBreakable:
            if i.is_feeling:
                return
            ev_attack_hit(i)

@export var knockback_strength: float = 10
@export var knockback_time_secs: float = 1.0

func ev_attack_hit(i: InteractionState) -> void:
    if is_dead:
        # waiting to be cleaned up or revived from external systems
        return

    health -= i.damage
    print("Ouch i got hit for ", i.damage, " damage and have ", health, "!")
    onhit_sound.play()

    if body:
        knockback(i.pos, knockback_strength, knockback_time_secs)
    if health <= 0:
        is_dead = true
        final_blow.emit()

func knockback(attacker_pos: Vector3, _knockback_force: float, knockback_secs: float):
    knockback_direction = (body.global_position - attacker_pos).normalized()
    knockback_force = _knockback_force
    is_knocked_back = true
    knockback_timer.start(knockback_secs)

func _on_knockbacktimer_timeout():
    if !is_knocked_back:
        return

    print("knockback finished")
    is_knocked_back = false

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

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var grav_vel: Vector3 # Gravity velocity

func _gravity(delta: float) -> Vector3:
    grav_vel = Vector3.ZERO if ground_check.is_colliding() else grav_vel.move_toward(Vector3(0, body.linear_velocity.y - gravity, 0), gravity * delta)
    return grav_vel
