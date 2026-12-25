extends CharacterBody3D

@export var mass_kg: float = 1100.0
@export var cargo_kg: float = 0.0
var fuel: float = 30.0
var speed: float = 0.0
var throttle: float = 0.0
var brake: float = 0.0
var steering: float = 0.0
var reverse: bool = false
var handbrake: bool = false
var trunk_open: bool = false

func _physics_process(delta: float) -> void:
	var drive := clampf(throttle, 0, 1) if fuel > 0 else 0.0
	var acceleration := 4.5 * mass_kg / maxf(mass_kg + cargo_kg, 1)
	var target := drive * (-7.0 if reverse else 27.0)
	speed = move_toward(speed, target, acceleration * delta)
	speed = move_toward(speed, 0, (clampf(brake, 0, 1)*12.0 + (18.0 if handbrake else 0.0)) * delta)
	rotation.y -= clampf(steering, -1, 1) * clampf(speed / 6.0, -1, 1) * 1.2 * delta
	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()
	if is_on_wall():
		speed *= 0.35
	fuel = maxf(0, fuel - absf(speed) * delta * 0.00008)
