extends Node3D

var player: CharacterBody3D
var camera: Camera3D
var touch_origin := Vector2.ZERO
var movement := Vector2.ZERO
var finger := -1

func _ready() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	add_child(sun)
	var ground := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(100, 1, 100)
	collision.shape = shape
	ground.add_child(collision)
	ground.position.y = -0.5
	add_child(ground)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = shape.size
	mesh.mesh = box
	ground.add_child(mesh)
	player = CharacterBody3D.new()
	var capsule := CollisionShape3D.new()
	capsule.shape = CapsuleShape3D.new()
	player.add_child(capsule)
	player.position.y = 2
	add_child(player)
	camera = Camera3D.new()
	add_child(camera)
	camera.current = true
	var hud := CanvasLayer.new()
	add_child(hud)
	var label := Label.new()
	label.text = "ŞEHİR 34 | Teknik hareket testi — sol tarafta sürükle"
	label.position = Vector2(24, 24)
	hud.add_child(label)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and finger == -1 and event.position.x < get_viewport().get_visible_rect().size.x * 0.5:
			finger = event.index
			touch_origin = event.position
		elif not event.pressed and event.index == finger:
			finger = -1
			movement = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == finger:
		movement = ((event.position - touch_origin) / 80.0).limit_length()

func _physics_process(delta: float) -> void:
	var direction := movement + Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	direction = direction.limit_length()
	player.velocity.x = direction.x * 4.0
	player.velocity.z = direction.y * 4.0
	if not player.is_on_floor():
		player.velocity.y -= 9.8 * delta
	player.move_and_slide()
	camera.position = player.position + Vector3(0, 5, 8)
	camera.look_at(player.position)
