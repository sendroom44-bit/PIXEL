extends Node3D

const WALK_SPEED := 4.2
const RUN_SPEED := 6.8
const MOUSE_SENSITIVITY := 0.0022

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var pitch := -0.12
var first_person := false
var clue_position := Vector3(0.0, 0.9, -2.1)
var clue_found := false

var hint_label: Label
var mode_label: Label
var message_label: Label

func _ready() -> void:
	_build_environment()
	_build_player()
	_build_interface()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_show_message("Ноябрь 1996 года. Кабинет на окраине города.")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		player.rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		pitch = clampf(pitch - event.relative.y * MOUSE_SENSITIVITY, -1.15, 0.75)
		camera_pivot.rotation.x = pitch
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.keycode == KEY_V:
			_toggle_camera()
		elif event.keycode == KEY_E:
			_interact()
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if player == null:
		return
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (player.transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	var speed := RUN_SPEED if Input.is_action_pressed("run") else WALK_SPEED
	if direction:
		player.velocity.x = direction.x * speed
		player.velocity.z = direction.z * speed
	else:
		player.velocity.x = move_toward(player.velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		player.velocity.z = move_toward(player.velocity.z, 0.0, WALK_SPEED * 5.0 * delta)
	if not player.is_on_floor():
		player.velocity.y -= 18.0 * delta
	else:
		player.velocity.y = -0.1
	player.move_and_slide()
	if not clue_found and player.global_position.distance_to(clue_position) < 2.2:
		hint_label.text = "E — осмотреть папку на столе"
	else:
		hint_label.text = "WASD — движение   Shift — бег   V — камера   Esc — курсор"

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.055, 0.075, 0.105)
	sky_mat.sky_horizon_color = Color(0.24, 0.22, 0.19)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.48, 0.52)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -28, 0)
	sun.light_energy = 0.45
	sun.shadow_enabled = true
	add_child(sun)

	_box("Floor", Vector3(0, -0.15, 0), Vector3(12, 0.3, 12), Color(0.19, 0.18, 0.16))
	_box("BackWall", Vector3(0, 2, -5.9), Vector3(12, 4, 0.25), Color(0.31, 0.29, 0.25))
	_box("LeftWall", Vector3(-5.9, 2, 0), Vector3(0.25, 4, 12), Color(0.27, 0.26, 0.23))
	_box("RightWall", Vector3(5.9, 2, 0), Vector3(0.25, 4, 12), Color(0.27, 0.26, 0.23))
	_box("Ceiling", Vector3(0, 4.1, 0), Vector3(12, 0.2, 12), Color(0.15, 0.15, 0.14))

	# Desk and period-appropriate office props.
	_box("DeskTop", Vector3(0, 0.85, -2.8), Vector3(2.7, 0.14, 1.15), Color(0.24, 0.13, 0.075))
	for x in [-1.15, 1.15]:
		for z in [-3.2, -2.4]:
			_box("DeskLeg", Vector3(x, 0.4, z), Vector3(0.12, 0.8, 0.12), Color(0.12, 0.09, 0.07))
	_box("Folder", clue_position, Vector3(0.55, 0.08, 0.38), Color(0.42, 0.12, 0.08))
	_box("FolderPaper", Vector3(0, 0.96, -2.1), Vector3(0.42, 0.015, 0.28), Color(0.72, 0.67, 0.54))
	_box("Cabinet", Vector3(-4.7, 1.0, -3.8), Vector3(1.0, 2.0, 0.7), Color(0.20, 0.18, 0.15))
	_box("Window", Vector3(0, 2.45, -5.72), Vector3(2.8, 1.5, 0.04), Color(0.10, 0.16, 0.20))
	_box("WindowFrameV", Vector3(0, 2.45, -5.66), Vector3(0.06, 1.55, 0.08), Color(0.12, 0.11, 0.10))
	_box("WindowFrameH", Vector3(0, 2.45, -5.66), Vector3(2.85, 0.06, 0.08), Color(0.12, 0.11, 0.10))
	_box("Radiator", Vector3(0, 0.45, -5.55), Vector3(2.3, 0.65, 0.25), Color(0.52, 0.50, 0.44))
	_box("CeilingLamp", Vector3(0, 3.95, 0), Vector3(1.1, 0.08, 0.35), Color(0.72, 0.65, 0.43))
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 3.55, 0)
	lamp.light_color = Color(1.0, 0.78, 0.52)
	lamp.light_energy = 1.1
	lamp.omni_range = 8.0
	add_child(lamp)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 0.05, 2.4)
	add_child(player)

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.75
	collision.shape = capsule
	collision.position.y = 0.88
	player.add_child(collision)

	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.34
	body_mesh.height = 1.75
	body.mesh = body_mesh
	body.position.y = 0.88
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.12, 0.14, 0.17)
	body_mat.roughness = 0.88
	body.material_override = body_mat
	player.add_child(body)

	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.55
	player.add_child(camera_pivot)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 74.0
	camera_pivot.add_child(camera)
	_apply_camera_mode()

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(22, 20)
	panel.custom_minimum_size = Vector2(390, 76)
	layer.add_child(panel)
	var labels := VBoxContainer.new()
	panel.add_child(labels)
	mode_label = Label.new()
	mode_label.text = "PIXEL  /  КРИМИНАЛЬНЫЙ АВТОРИТЕТ"
	labels.add_child(mode_label)
	hint_label = Label.new()
	hint_label.text = "WASD — движение   Shift — бег   V — камера"
	labels.add_child(hint_label)
	message_label = Label.new()
	message_label.position = Vector2(0, 610)
	message_label.size = Vector2(1280, 50)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 22)
	layer.add_child(message_label)

func _toggle_camera() -> void:
	first_person = not first_person
	_apply_camera_mode()

func _apply_camera_mode() -> void:
	if first_person:
		camera.position = Vector3(0, 0.02, 0.08)
		camera.rotation = Vector3.ZERO
		camera.fov = 82.0
		mode_label.text = "КАМЕРА: ПЕРВОЕ ЛИЦО  |  V — сменить"
	else:
		camera.position = Vector3(0, 0.35, 4.0)
		camera.rotation = Vector3(-0.10, 0, 0)
		camera.fov = 72.0
		mode_label.text = "КАМЕРА: ТРЕТЬЕ ЛИЦО  |  V — сменить"

func _interact() -> void:
	if clue_found:
		_show_message("Папка уже осмотрена. Внутри — первое зацепка расследования.")
		return
	if player.global_position.distance_to(clue_position) <= 2.2:
		clue_found = true
		_show_message("Вы осмотрели папку. Новая цель: поговорить с хозяином кабинета.")
	else:
		_show_message("Здесь пока нечего осматривать.")

func _show_message(text: String) -> void:
	if message_label:
		message_label.text = text

func _box(object_name: String, pos: Vector3, dimensions: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = object_name
	body.position = pos
	add_child(body)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
