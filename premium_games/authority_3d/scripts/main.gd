extends Node3D

const WALK_SPEED := 4.2
const RUN_SPEED := 6.8
const MOUSE_SENSITIVITY := 0.0022
const ROOM_HALF := 6.0

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var player_visual: Node3D
var pitch := -0.12
var first_person := false
var clue_position := Vector3(0.0, 0.96, -2.05)
var clue_found := false
var story_stage := 0
var mission_label: Label
var owner_position := Vector3(2.0, 0.0, -1.15)
var owner_visual: Node3D
var warehouse_root: Node3D
var yard_root: Node3D
var garage_root: Node3D
var elevator_root: Node3D
var warehouse_clue_position := Vector3(0.0, 0.95, -2.0)
var walk_clock := 0.0
var player_parts: Array[Node3D] = []

var hint_label: Label
var mode_label: Label
var message_label: Label

var mat_wall: StandardMaterial3D
var mat_wood: StandardMaterial3D
var mat_floor: StandardMaterial3D
var mat_dark_wood: StandardMaterial3D
var mat_brass: StandardMaterial3D
var mat_metal: StandardMaterial3D
var mat_paper: StandardMaterial3D
var mat_suit: StandardMaterial3D
var mat_leather: StandardMaterial3D
var shared_surface_noise: NoiseTexture2D

func _ready() -> void:
	_setup_controls()
	_create_materials()
	_build_environment()
	_build_room()
	_build_desk()
	_build_cabinet()
	_build_window_details()
	_build_office_props()
	_build_owner()
	_build_warehouse()
	_build_yard()
	_build_garage()
	_build_elevator()
	_build_player()
	_build_interface()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_show_message("НОЯБРЬ 1996  •  Кабинет на окраине города")

func _setup_controls() -> void:
	_bind_key("move_forward", KEY_W)
	_bind_key("move_forward", KEY_UP)
	_bind_key("move_back", KEY_S)
	_bind_key("move_back", KEY_DOWN)
	_bind_key("move_left", KEY_A)
	_bind_key("move_left", KEY_LEFT)
	_bind_key("move_right", KEY_D)
	_bind_key("move_right", KEY_RIGHT)
	_bind_key("run", KEY_SHIFT)

func _bind_key(action_name: StringName, key_code: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventKey and existing.physical_keycode == key_code:
			return
	var key_event := InputEventKey.new()
	key_event.physical_keycode = key_code
	InputMap.action_add_event(action_name, key_event)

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
	var moving := direction.length() > 0.05
	var speed := RUN_SPEED if Input.is_action_pressed("run") else WALK_SPEED
	if moving:
		player.velocity.x = direction.x * speed
		player.velocity.z = direction.z * speed
		walk_clock += delta * (10.0 if speed == RUN_SPEED else 7.0)
	else:
		player.velocity.x = move_toward(player.velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		player.velocity.z = move_toward(player.velocity.z, 0.0, WALK_SPEED * 5.0 * delta)
	if not player.is_on_floor():
		player.velocity.y -= 18.0 * delta
	else:
		player.velocity.y = -0.1
	player.move_and_slide()
	_animate_player(moving)
	var target := clue_position
	if story_stage == 4:
		target = Vector3(0.0, 0.0, 5.15)
	elif story_stage == 5:
		target = warehouse_clue_position
	elif story_stage == 6:
		target = Vector3(9.25, 0.95, -6.4)
	elif story_stage == 7:
		target = Vector3(0.0, 0.0, 7.4)
	elif story_stage == 8:
		target = Vector3(-4.2, 0.0, -2.35)
	elif story_stage == 9:
		target = Vector3(5.35, 0.0, -0.75)
	elif story_stage == 10:
		target = Vector3(-4.6, 0.0, -7.8)
	elif story_stage == 12:
		target = Vector3(6.0, 1.13, -2.8)
	elif story_stage == 13:
		target = Vector3(0.0, 0.0, 7.4)
	elif story_stage == 14:
		target = Vector3(5.8, 0.95, -3.8)
	elif story_stage == 15:
		target = Vector3(-7.2, 1.0, -5.2)
	if story_stage == 1:
		target = Vector3(-1.02, 1.10, -3.0)
	elif story_stage >= 2 and story_stage < 4:
		target = owner_position + Vector3(0, 1.0, 0)
	var target_distance := player.global_position.distance_to(target)
	if story_stage < 16 and target_distance < 2.35:
		var action_text := "ОСМОТРЕТЬ ПАПКУ"
		if story_stage == 1:
			action_text = "ОТВЕТИТЬ НА ЗВОНОК"
		elif story_stage == 2:
			action_text = "ПОГОВОРИТЬ С ХОЗЯИНОМ"
		elif story_stage == 3:
			action_text = "ПРОДОЛЖИТЬ РАЗГОВОР"
		elif story_stage == 4:
			action_text = "ВОЙТИ НА СТАРЫЙ СКЛАД"
		elif story_stage == 5:
			action_text = "ОСМОТРЕТЬ ДОКУМЕНТЫ"
		elif story_stage == 6:
			action_text = "ИЗУЧИТЬ ЖУРНАЛ ВЫДАЧИ"
		elif story_stage == 7:
			action_text = "ВЫЙТИ ВО ДВОР"
		elif story_stage == 8:
			action_text = "ОСМОТРЕТЬ ГРУЗОВИК"
		elif story_stage == 9:
			action_text = "ПОГОВОРИТЬ С ДЕЖУРНЫМ"
		elif story_stage == 10:
			action_text = "ВОЙТИ В РЕМОНТНЫЙ БОКС № 6"
		elif story_stage == 12:
			action_text = "ИЗУЧИТЬ КОПИЮ ПУТЕВОГО ЛИСТА"
		elif story_stage == 13:
			action_text = "ВОЙТИ В ЗДАНИЕ ЭЛЕВАТОРА"
		elif story_stage == 14:
			action_text = "ИЗУЧИТЬ ЖУРНАЛ ВЕСОВОЙ"
		elif story_stage == 15:
			action_text = "ОСМОТРЕТЬ СТОЛ ДИСПЕТЧЕРА"
		elif story_stage == 13:
			action_text = "ВОЙТИ В ЗДАНИЕ ЭЛЕВАТОРА"
		elif story_stage == 14:
			action_text = "ИЗУЧИТЬ ЖУРНАЛ ВЕСОВОЙ"
		elif story_stage == 15:
			action_text = "ОСМОТРЕТЬ СТОЛ ДИСПЕТЧЕРА"
		hint_label.text = "E  •  " + action_text
	else:
		hint_label.text = "WASD / СТРЕЛКИ  движение     SHIFT  бег     V  камера     E  действие"

func _create_materials() -> void:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 24.0
	noise.fractal_octaves = 2
	shared_surface_noise = NoiseTexture2D.new()
	shared_surface_noise.noise = noise
	shared_surface_noise.width = 128
	shared_surface_noise.height = 128
	shared_surface_noise.seamless = true
	mat_wall = _textured_material(Color(0.43, 0.40, 0.34), 0.94, 0.075, 18.0)
	mat_wood = _textured_material(Color(0.34, 0.19, 0.105), 0.48, 0.12, 7.0)
	mat_dark_wood = _textured_material(Color(0.16, 0.095, 0.055), 0.55, 0.09, 9.0)
	mat_floor = _textured_material(Color(0.22, 0.16, 0.11), 0.68, 0.11, 12.0)
	mat_brass = _solid_material(Color(0.48, 0.34, 0.15), 0.3, 0.0, 0.0)
	mat_metal = _textured_material(Color(0.31, 0.32, 0.30), 0.34, 0.045, 24.0)
	mat_paper = _textured_material(Color(0.72, 0.67, 0.55), 0.95, 0.035, 34.0)
	mat_suit = _textured_material(Color(0.105, 0.12, 0.14), 0.9, 0.035, 48.0)
	mat_leather = _textured_material(Color(0.12, 0.075, 0.045), 0.35, 0.025, 32.0)

func _textured_material(color: Color, roughness: float, strength: float, frequency: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	if strength > 0.0 and shared_surface_noise != null:
		material.albedo_texture = shared_surface_noise
		var detail_scale := clampf(frequency / 18.0, 0.55, 2.2)
		material.uv1_scale = Vector3(detail_scale, detail_scale, 1.0)
	return material

func _solid_material(color: Color, roughness: float, metallic: float, emission: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	if emission > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission
	return material

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.025, 0.04, 0.075)
	sky_mat.sky_horizon_color = Color(0.20, 0.19, 0.17)
	sky_mat.ground_bottom_color = Color(0.055, 0.06, 0.065)
	sky_mat.ground_horizon_color = Color(0.16, 0.15, 0.14)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.49, 0.53)
	env.ambient_light_energy = 0.48
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.92
	env.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -28, 0)
	sun.light_color = Color(0.72, 0.78, 0.91)
	sun.light_energy = 0.34
	# Shadow maps are disabled for stable frame times on older integrated GPUs.
	sun.shadow_enabled = false
	sun.directional_shadow_max_distance = 28.0
	add_child(sun)

func _build_room() -> void:
	_static_box("FloorBase", Vector3(0, -0.16, 0), Vector3(12, 0.32, 12), mat_floor)
	_static_box("BackWallLeft", Vector3(-4.10, 2.0, -5.92), Vector3(3.80, 4.0, 0.22), mat_wall)
	_static_box("BackWallRight", Vector3(4.10, 2.0, -5.92), Vector3(3.80, 4.0, 0.22), mat_wall)
	_static_box("BackWallBelowWindow", Vector3(0, 0.81, -5.92), Vector3(4.40, 1.62, 0.22), mat_wall)
	_static_box("BackWallAboveWindow", Vector3(0, 3.74, -5.92), Vector3(4.40, 0.52, 0.22), mat_wall)
	_static_box("LeftWall", Vector3(-5.92, 2.0, 0), Vector3(0.22, 4.0, 12), mat_wall)
	_static_box("RightWall", Vector3(5.92, 2.0, 0), Vector3(0.22, 4.0, 12), mat_wall)
	_static_box("Ceiling", Vector3(0, 4.12, 0), Vector3(12, 0.18, 12), _solid_material(Color(0.20, 0.19, 0.17), 0.98, 0.0, 0.0))
	# Dark skirting boards and a worn parquet floor laid in individual boards.
	for x in range(-5, 6):
		for z in range(-5, 6):
			var board_mat := mat_floor if (x + z) % 3 != 0 else mat_dark_wood
			_mesh_box("ParquetBoard", Vector3(float(x) + 0.5, 0.012, float(z) + 0.5), Vector3(0.98, 0.035, 0.98), board_mat, self)
	for x in [-5.78, 5.78]:
		_static_box("Skirting", Vector3(x, 0.13, 0), Vector3(0.06, 0.24, 11.6), mat_dark_wood)
	_static_box("BackSkirting", Vector3(0, 0.13, -5.78), Vector3(11.6, 0.24, 0.06), mat_dark_wood)
	# Aged plaster moulding around the ceiling.
	_static_box("CrownBack", Vector3(0, 3.88, -5.77), Vector3(11.6, 0.12, 0.08), mat_dark_wood)
	_static_box("CrownLeft", Vector3(-5.77, 3.88, 0), Vector3(0.08, 0.12, 11.6), mat_dark_wood)
	_static_box("CrownRight", Vector3(5.77, 3.88, 0), Vector3(0.08, 0.12, 11.6), mat_dark_wood)

func _build_desk() -> void:
	var desk := Node3D.new()
	desk.name = "ExecutiveDesk"
	desk.position = Vector3(0, 0, -2.75)
	add_child(desk)
	_mesh_box("DeskTop", Vector3(0, 0.91, 0), Vector3(2.85, 0.16, 1.25), mat_wood, desk)
	_mesh_box("DeskEdge", Vector3(0, 0.82, 0), Vector3(2.9, 0.07, 1.29), mat_dark_wood, desk)
	for x in [-1.23, 1.23]:
		for z in [-0.48, 0.48]:
			_mesh_box("DeskLeg", Vector3(x, 0.42, z), Vector3(0.14, 0.78, 0.14), mat_dark_wood, desk)
	# Drawer pedestals, fronts, brass pulls and keyholes.
	for x in [-0.92, 0.92]:
		_mesh_box("DrawerBlock", Vector3(x, 0.53, 0), Vector3(0.48, 0.53, 0.88), mat_dark_wood, desk)
		for y in [0.38, 0.62]:
			_mesh_box("DrawerFront", Vector3(x, y, 0.455), Vector3(0.43, 0.19, 0.035), mat_wood, desk)
			_mesh_box("DrawerPull", Vector3(x, y, 0.49), Vector3(0.12, 0.025, 0.035), mat_brass, desk)
	# Leather writing pad.
	_mesh_box("WritingPad", Vector3(-0.12, 1.005, 0.03), Vector3(1.18, 0.025, 0.72), mat_leather, desk)
	# Folder and loose, slightly offset papers.
	_mesh_box("CaseFolder", Vector3(0.30, 1.045, -0.24), Vector3(0.60, 0.07, 0.43), _solid_material(Color(0.34, 0.075, 0.055), 0.72, 0.0, 0.0), desk)
	_mesh_box("FolderLabel", Vector3(0.30, 1.083, -0.24), Vector3(0.20, 0.008, 0.07), mat_paper, desk)
	for i in range(3):
		_mesh_box("LoosePaper", Vector3(-0.62 + i * 0.035, 1.035 + i * 0.006, -0.12 + i * 0.04), Vector3(0.42, 0.012, 0.29), mat_paper, desk)
	# Heavy glass ashtray (decorative, no interaction).
	_mesh_cylinder("GlassPaperweight", Vector3(0.98, 1.045, 0.34), 0.105, 0.045, _solid_material(Color(0.35, 0.42, 0.40, 0.82), 0.12, 0.05, 0.0), desk)
	# Old office telephone.
	_mesh_box("TelephoneBase", Vector3(-1.02, 1.10, -0.25), Vector3(0.38, 0.12, 0.30), _solid_material(Color(0.075, 0.075, 0.07), 0.42, 0.0, 0.0), desk)
	_mesh_box("PhoneDial", Vector3(-1.02, 1.17, -0.25), Vector3(0.23, 0.018, 0.20), mat_metal, desk)
	_mesh_cylinder("PhoneDialRing", Vector3(-1.02, 1.185, -0.25), 0.082, 0.012, mat_brass, desk)
	_mesh_box("PhoneHandset", Vector3(-1.02, 1.23, -0.25), Vector3(0.38, 0.055, 0.07), _solid_material(Color(0.055, 0.055, 0.052), 0.4, 0.0, 0.0), desk)
	# Desk lamp with articulated-looking stem and warm shade.
	_mesh_cylinder("LampFoot", Vector3(1.08, 1.06, -0.35), 0.16, 0.035, mat_brass, desk)
	_mesh_cylinder("LampStem", Vector3(1.08, 1.28, -0.35), 0.025, 0.42, mat_metal, desk)
	_mesh_cylinder("LampShade", Vector3(1.08, 1.50, -0.35), 0.17, 0.13, _solid_material(Color(0.30, 0.27, 0.20), 0.5, 0.25, 0.0), desk)
	var desk_light := OmniLight3D.new()
	desk_light.position = Vector3(1.08, 1.45, -0.35)
	desk_light.light_color = Color(1.0, 0.72, 0.42)
	desk_light.light_energy = 0.75
	desk_light.omni_range = 3.6
	desk.add_child(desk_light)

func _build_cabinet() -> void:
	var cabinet := Node3D.new()
	cabinet.name = "FilingCabinet"
	cabinet.position = Vector3(-4.55, 0, -3.55)
	add_child(cabinet)
	_static_box_local("CabinetBody", Vector3(0, 1.05, 0), Vector3(1.25, 2.1, 0.72), mat_metal, cabinet)
	for y in [0.34, 0.82, 1.30, 1.78]:
		_mesh_box("CabinetDrawer", Vector3(0, y, 0.37), Vector3(1.17, 0.43, 0.045), _solid_material(Color(0.36, 0.37, 0.35), 0.46, 0.3, 0.0), cabinet)
		_mesh_box("DrawerHandle", Vector3(0, y, 0.415), Vector3(0.22, 0.035, 0.045), mat_brass, cabinet)
		_mesh_box("LabelHolder", Vector3(-0.34, y, 0.415), Vector3(0.22, 0.10, 0.018), mat_dark_wood, cabinet)
	_mesh_box("CabinetTop", Vector3(0, 2.13, 0), Vector3(1.34, 0.08, 0.80), mat_metal, cabinet)
	# Open shelving unit on the opposite side, with individual old folders.
	var shelf := Node3D.new()
	shelf.position = Vector3(4.75, 0, -3.8)
	add_child(shelf)
	_mesh_box("ShelfBack", Vector3(0, 1.45, 0), Vector3(1.45, 2.9, 0.12), mat_dark_wood, shelf)
	for y in [0.08, 0.78, 1.48, 2.18, 2.88]:
		_mesh_box("ShelfBoard", Vector3(0, y, 0.0), Vector3(1.5, 0.08, 0.62), mat_wood, shelf)
	for row in range(4):
		for i in range(5):
			var h := 0.42 + float((i + row) % 3) * 0.08
			var folder_mat := _solid_material([Color(0.28,0.16,0.10), Color(0.20,0.23,0.22), Color(0.36,0.22,0.13)][(i + row) % 3], 0.9, 0.0, 0.0)
			_mesh_box("ArchiveFolder", Vector3(-0.53 + i * 0.25, 0.38 + row * 0.70 + h * 0.5, 0.12), Vector3(0.21, h, 0.36), folder_mat, shelf)

func _build_window_details() -> void:
	# Window recess, frame, panes and thick curtains.
	_static_box("WindowGlass", Vector3(0, 2.55, -5.77), Vector3(3.25, 1.75, 0.035), _solid_material(Color(0.075, 0.12, 0.17), 0.16, 0.12, 0.12))
	for x in [-1.68, 0.0, 1.68]:
		_static_box("WindowVerticalFrame", Vector3(x, 2.55, -5.68), Vector3(0.075, 1.92, 0.12), mat_dark_wood)
	for y in [1.62, 2.55, 3.48]:
		_static_box("WindowHorizontalFrame", Vector3(0, y, -5.68), Vector3(3.42, 0.075, 0.12), mat_dark_wood)
	_static_box("WindowSill", Vector3(0, 1.57, -5.52), Vector3(3.65, 0.12, 0.38), mat_wood)
	_static_box("CurtainRod", Vector3(0, 3.65, -5.48), Vector3(4.1, 0.055, 0.055), mat_brass)
	for x in [-1.88, 1.88]:
		_static_box("Curtain", Vector3(x, 2.58, -5.45), Vector3(0.48, 2.05, 0.20), _textured_material(Color(0.22, 0.18, 0.16), 0.96, 0.06, 26.0))
	# City silhouettes outside the glass, intentionally soft and distant.
	for i in range(7):
		var bx := -3.0 + i * 0.95
		var bh := 0.55 + float((i * 7) % 5) * 0.19
		_mesh_box("DistantBuilding", Vector3(bx, 1.0 + bh * 0.5, -6.8), Vector3(0.78, bh, 0.35), _solid_material(Color(0.09, 0.12, 0.15), 1.0, 0.0, 0.0), self)
	# Old cast-iron radiator with separate ribs and exposed pipes.
	_static_box("RadiatorHeader", Vector3(0, 0.62, -5.48), Vector3(2.25, 0.11, 0.32), mat_metal)
	_static_box("RadiatorFooter", Vector3(0, 0.23, -5.48), Vector3(2.25, 0.11, 0.32), mat_metal)
	for i in range(13):
		var x := -1.02 + i * 0.17
		_mesh_box("RadiatorRib", Vector3(x, 0.43, -5.48), Vector3(0.105, 0.39, 0.28), mat_metal, self)
	_static_box("RadiatorPipe", Vector3(1.25, 0.34, -5.38), Vector3(0.07, 0.66, 0.07), mat_brass)
	_static_box("RadiatorValve", Vector3(1.25, 0.70, -5.38), Vector3(0.22, 0.055, 0.055), mat_brass)

func _build_office_props() -> void:
	# Ceiling light fixture, warm pool of light.
	_mesh_box("CeilingFixture", Vector3(0, 3.98, 0), Vector3(1.45, 0.10, 0.48), _solid_material(Color(0.52, 0.48, 0.38), 0.42, 0.1, 0.35), self)
	var ceiling_light := OmniLight3D.new()
	ceiling_light.position = Vector3(0, 3.60, 0)
	ceiling_light.light_color = Color(1.0, 0.78, 0.57)
	ceiling_light.light_energy = 0.82
	ceiling_light.omni_range = 9.0
	add_child(ceiling_light)
	# Wall clock.
	_mesh_cylinder("ClockBody", Vector3(4.95, 3.15, -5.72), 0.34, 0.10, mat_dark_wood, self, Vector3(PI / 2, 0, 0))
	_mesh_cylinder("ClockFace", Vector3(4.95, 3.15, -5.65), 0.285, 0.025, mat_paper, self, Vector3(PI / 2, 0, 0))
	_mesh_box("ClockHandVertical", Vector3(4.95, 3.25, -5.62), Vector3(0.018, 0.19, 0.012), mat_dark_wood, self)
	_mesh_box("ClockHandHorizontal", Vector3(5.04, 3.15, -5.62), Vector3(0.18, 0.018, 0.012), mat_dark_wood, self)
	# A battered radiator-side waste bin and a coat stand.
	_mesh_cylinder("WasteBin", Vector3(-4.75, 0.30, 1.5), 0.25, 0.52, mat_metal, self)
	_mesh_cylinder("CoatStandBase", Vector3(4.8, 0.08, 1.8), 0.25, 0.12, mat_dark_wood, self)
	_mesh_cylinder("CoatStandPole", Vector3(4.8, 1.0, 1.8), 0.045, 1.8, mat_dark_wood, self)
	for angle in [0.0, 2.1, 4.2]:
		var arm := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.025
		mesh.bottom_radius = 0.025
		mesh.height = 0.48
		arm.mesh = mesh
		arm.position = Vector3(4.8, 1.78, 1.8) + Vector3(cos(angle), 0, sin(angle)) * 0.19
		arm.rotation.z = -0.65
		arm.material_override = mat_dark_wood
		add_child(arm)
	# Wall-mounted framed city map (abstract, no real map labels).
	_static_box("MapFrame", Vector3(-5.72, 2.55, 0.0), Vector3(0.07, 1.45, 2.0), mat_dark_wood)
	_static_box("MapPaper", Vector3(-5.665, 2.55, 0.0), Vector3(0.025, 1.28, 1.82), mat_paper)
	for i in range(5):
		_mesh_box("MapRoad", Vector3(-5.64, 2.15 + i * 0.18, -0.45 + i * 0.17), Vector3(0.018, 0.018, 1.35), _solid_material(Color(0.48, 0.43, 0.34), 1.0, 0.0, 0.0), self)

func _build_owner() -> void:
	# Кабинетный хозяин: отдельный силуэт, одежда и черты лица.
	owner_visual = Node3D.new()
	owner_visual.name = "OfficeOwner"
	owner_visual.position = owner_position
	add_child(owner_visual)
	var skin := _solid_material(Color(0.61, 0.43, 0.32), 0.94, 0.0, 0.0)
	var shirt := _solid_material(Color(0.68, 0.65, 0.57), 0.88, 0.0, 0.0)
	var tie := _solid_material(Color(0.24, 0.055, 0.045), 0.62, 0.0, 0.0)
	var jacket := _textured_material(Color(0.12, 0.105, 0.095), 0.9, 0.025, 45.0)
	var hair := _solid_material(Color(0.12, 0.09, 0.07), 0.95, 0.0, 0.0)
	_mesh_capsule("OwnerTorso", Vector3(0, 1.12, 0), 0.34, 0.78, jacket, owner_visual)
	_mesh_sphere("OwnerHead", Vector3(0, 1.78, 0), Vector3(0.22, 0.27, 0.22), skin, owner_visual)
	_mesh_sphere("OwnerHair", Vector3(0, 1.96, -0.02), Vector3(0.225, 0.12, 0.23), hair, owner_visual)
	_mesh_box("OwnerShirt", Vector3(0, 1.45, 0.285), Vector3(0.20, 0.45, 0.035), shirt, owner_visual)
	_mesh_box("OwnerTie", Vector3(0, 1.42, 0.31), Vector3(0.055, 0.34, 0.025), tie, owner_visual)
	_mesh_sphere("OwnerNose", Vector3(0, 1.77, 0.215), Vector3(0.045, 0.07, 0.055), skin, owner_visual)
	for side in [-1.0, 1.0]:
		_mesh_capsule("OwnerArm", Vector3(side * 0.39, 1.12, 0), 0.105, 0.66, jacket, owner_visual, Vector3(0, 0, side * -0.10))
		_mesh_sphere("OwnerHand", Vector3(side * 0.40, 0.76, 0.02), Vector3(0.09, 0.11, 0.085), skin, owner_visual)
		_mesh_capsule("OwnerLeg", Vector3(side * 0.16, 0.48, 0), 0.13, 0.72, mat_suit, owner_visual)
		_mesh_box("OwnerShoe", Vector3(side * 0.16, 0.12, 0.09), Vector3(0.23, 0.16, 0.38), mat_dark_wood, owner_visual)
	_add_character_finish(owner_visual, skin, shirt, jacket, tie, mat_suit, mat_dark_wood)
	# A small desk-side lamp gives the NPC a readable silhouette.
	var owner_light := OmniLight3D.new()
	owner_light.position = Vector3(-0.55, 2.25, 0.15)
	owner_light.light_color = Color(1.0, 0.76, 0.56)
	owner_light.light_energy = 0.22
	owner_light.omni_range = 2.2
	owner_visual.add_child(owner_light)


func _build_warehouse() -> void:
	warehouse_root = load("res://scenes/warehouse.tscn").instantiate()
	warehouse_root.name = "OldWarehouse"
	warehouse_root.visible = false
	add_child(warehouse_root)

func _enter_warehouse() -> void:
	for child in get_children():
		if child == player or child == warehouse_root or child is WorldEnvironment or child is DirectionalLight3D or child is CanvasLayer:
			continue
		if child is Node3D:
			child.visible = false
	warehouse_root.visible = true
	player.global_position = Vector3(0.0, 0.08, 6.4)
	player.rotation.y = 0.0
	camera_pivot.rotation.x = -0.08
	story_stage = 5
	mission_label.text = "ЗАДАНИЕ  •  Осмотрите ящики у дальней стены"
	_show_message("СТАРЫЙ СКЛАД  •  Сырость, машинное масло и гул старых ламп. Среди груза оставили документы.")

func _build_yard() -> void:
	yard_root = Node3D.new()
	yard_root.set_script(load("res://scripts/yard.gd"))
	yard_root.name = "MotorDepotYard"
	yard_root.visible = false
	add_child(yard_root)

func _enter_yard() -> void:
	warehouse_root.visible = false
	yard_root.visible = true
	player.global_position = Vector3(0.0, 0.08, 10.0)
	player.rotation.y = 0.0
	camera_pivot.rotation.x = -0.10
	story_stage = 8
	mission_label.text = "ЗАДАНИЕ  •  Найдите грузовик с номером А 734 МК"
	_show_message("ВНУТРЕННИЙ ДВОР АВТОБАЗЫ № 4  •  Ноябрь 1996 года. Сырой снег, тусклые фонари и старые служебные машины.")

func _build_garage() -> void:
	garage_root = load("res://scenes/garage.tscn").instantiate()
	garage_root.name = "RepairGarageSix"
	garage_root.visible = false
	add_child(garage_root)

func _enter_garage() -> void:
	yard_root.visible = false
	garage_root.visible = true
	player.global_position = Vector3(0.0, 0.08, 5.4)
	player.rotation.y = 0.0
	camera_pivot.rotation.x = -0.10
	story_stage = 12
	mission_label.text = "ЗАДАНИЕ  •  Найдите копию путевого листа на верстаке"
	_show_message("РЕМОНТНЫЙ БОКС № 6  •  Внутри пахнет машинным маслом, мокрой спецовкой и холодным железом. На верстаке оставили бумаги.")

func _build_elevator() -> void:
	elevator_root = Node3D.new()
	elevator_root.name = "OldElevatorComplex"
	elevator_root.set_script(load("res://scripts/elevator.gd"))
	elevator_root.visible = false
	add_child(elevator_root)

func _enter_elevator() -> void:
	garage_root.visible = false
	elevator_root.visible = true
	player.global_position = Vector3(0.0, 0.08, 7.2)
	player.rotation.y = 0.0
	camera_pivot.rotation.x = -0.08
	story_stage = 14
	mission_label.text = "ЗАДАНИЕ  •  Найдите запись о машине А 734 МК в журнале весовой"
	_show_message("СТАРЫЙ ЭЛЕВАТОР  •  Ноябрь 1996 года. Скрипят транспортёры, за стеной гудит зерносушилка. В журнале должны остаться следы ночной разгрузки.")

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 0.05, 2.4)
	add_child(player)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.31
	capsule.height = 1.78
	collision.shape = capsule
	collision.position.y = 0.89
	player.add_child(collision)

	player_visual = Node3D.new()
	player_visual.name = "CharacterModel"
	player.add_child(player_visual)
	var visual := player_visual
	var skin := _solid_material(Color(0.66, 0.49, 0.37), 0.92, 0.0, 0.0)
	var shirt := _solid_material(Color(0.66, 0.64, 0.58), 0.88, 0.0, 0.0)
	var tie := _solid_material(Color(0.30, 0.055, 0.045), 0.62, 0.0, 0.0)
	var trousers := _solid_material(Color(0.075, 0.085, 0.095), 0.92, 0.0, 0.0)
	var shoes := _solid_material(Color(0.045, 0.038, 0.032), 0.28, 0.0, 0.0)
	_mesh_capsule("SuitTorso", Vector3(0, 1.12, 0), 0.34, 0.78, mat_suit, visual)
	_mesh_sphere("Head", Vector3(0, 1.78, 0), Vector3(0.22, 0.27, 0.22), skin, visual)
	_mesh_sphere("Hair", Vector3(0, 1.96, -0.025), Vector3(0.225, 0.13, 0.23), _solid_material(Color(0.10,0.075,0.06), 0.95, 0.0, 0.0), visual)
	_mesh_box("ShirtFront", Vector3(0, 1.45, 0.285), Vector3(0.20, 0.48, 0.035), shirt, visual)
	_mesh_box("Tie", Vector3(0, 1.43, 0.31), Vector3(0.055, 0.36, 0.025), tie, visual)
	for side in [-1.0, 1.0]:
		var arm_name := "LeftArm" if side < 0.0 else "RightArm"
		_mesh_capsule(arm_name, Vector3(side * 0.39, 1.13, 0), 0.105, 0.66, mat_suit, visual, Vector3(0, 0, side * -0.10))
		_mesh_sphere("Hand", Vector3(side * 0.40, 0.76, 0.015), Vector3(0.095, 0.12, 0.09), skin, visual)
		var leg_name := "LeftLeg" if side < 0.0 else "RightLeg"
		_mesh_capsule(leg_name, Vector3(side * 0.16, 0.48, 0), 0.13, 0.72, trousers, visual)
		_mesh_box("Shoe", Vector3(side * 0.16, 0.12, 0.09), Vector3(0.23, 0.16, 0.38), shoes, visual)
	_add_character_finish(visual, skin, shirt, mat_suit, tie, trousers, shoes)
	# Camera rig: third person by default, with first-person toggle.
	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.62
	player.add_child(camera_pivot)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 72.0
	camera_pivot.add_child(camera)
	_apply_camera_mode()


func _add_character_finish(parent: Node3D, skin: Material, shirt: Material, jacket: Material, tie: Material, trousers: Material, shoes: Material) -> void:
	# Лицо: глаза, брови, нос, уши и короткая линия рта.
	var dark := _solid_material(Color(0.075, 0.055, 0.045), 0.92, 0.0, 0.0)
	var eye_white := _solid_material(Color(0.70, 0.66, 0.57), 0.82, 0.0, 0.0)
	for side in [-1.0, 1.0]:
		_mesh_sphere("Ear", Vector3(side * 0.215, 1.78, 0.005), Vector3(0.045, 0.065, 0.055), skin, parent)
		_mesh_sphere("EyeWhite", Vector3(side * 0.078, 1.82, 0.192), Vector3(0.035, 0.025, 0.018), eye_white, parent)
		_mesh_sphere("Pupil", Vector3(side * 0.078, 1.82, 0.209), Vector3(0.012, 0.016, 0.009), dark, parent)
		_mesh_box("Eyebrow", Vector3(side * 0.078, 1.875, 0.19), Vector3(0.085, 0.018, 0.022), dark, parent)
		_mesh_box("JacketLapel", Vector3(side * 0.125, 1.49, 0.292), Vector3(0.13, 0.34, 0.045), jacket, parent)
		_mesh_box("ShirtCollar", Vector3(side * 0.065, 1.66, 0.305), Vector3(0.11, 0.12, 0.045), shirt, parent)
		_mesh_box("JacketCuff", Vector3(side * 0.395, 0.84, 0.005), Vector3(0.22, 0.10, 0.22), jacket, parent)
		_mesh_box("TrouserCrease", Vector3(side * 0.16, 0.48, 0.135), Vector3(0.018, 0.48, 0.012), dark, parent)
		_mesh_box("ShoeSole", Vector3(side * 0.16, 0.045, 0.11), Vector3(0.24, 0.045, 0.40), dark, parent)
		for lace in range(3):
			_mesh_box("ShoeLace", Vector3(side * 0.16, 0.15, 0.16 + lace * 0.045), Vector3(0.13, 0.012, 0.018), eye_white, parent)
	_mesh_sphere("Nose", Vector3(0, 1.77, 0.225), Vector3(0.045, 0.065, 0.055), skin, parent)
	_mesh_box("Mouth", Vector3(0, 1.68, 0.207), Vector3(0.085, 0.012, 0.012), dark, parent)
	# Shirt buttons and jacket details are small, but catch the warm office light.
	for y in [1.56, 1.43, 1.30]:
		_mesh_sphere("ShirtButton", Vector3(0, y, 0.307), Vector3(0.018, 0.018, 0.012), mat_brass, parent)
	for side in [-1.0, 1.0]:
		_mesh_box("ChestPocket", Vector3(side * 0.22, 1.31, 0.315), Vector3(0.16, 0.17, 0.035), jacket, parent)
		_mesh_box("PocketFlap", Vector3(side * 0.22, 1.40, 0.34), Vector3(0.17, 0.045, 0.025), tie, parent)
	_mesh_box("JacketHem", Vector3(0, 0.80, 0.20), Vector3(0.58, 0.045, 0.035), jacket, parent)
	_mesh_box("TrouserWaist", Vector3(0, 0.78, 0.015), Vector3(0.52, 0.08, 0.30), trousers, parent)
	_mesh_box("BeltBuckle", Vector3(0, 0.79, 0.17), Vector3(0.10, 0.07, 0.035), mat_brass, parent)

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(22, 20)
	panel.custom_minimum_size = Vector2(560, 112)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.04, 0.045, 0.88)
	style.border_color = Color(0.47, 0.34, 0.18, 0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var labels := VBoxContainer.new()
	panel.add_child(labels)
	mode_label = Label.new()
	mode_label.text = "PIXEL  /  КРИМИНАЛЬНЫЙ АВТОРИТЕТ"
	mode_label.add_theme_color_override("font_color", Color(0.88, 0.78, 0.59))
	mode_label.add_theme_font_size_override("font_size", 15)
	labels.add_child(mode_label)
	hint_label = Label.new()
	hint_label.text = "WASD / СТРЕЛКИ  движение     SHIFT  бег     V  камера"
	hint_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.76))
	hint_label.add_theme_font_size_override("font_size", 12)
	labels.add_child(hint_label)
	mission_label = Label.new()
	mission_label.text = "ЗАДАНИЕ  •  Осмотрите папку на письменном столе"
	mission_label.add_theme_color_override("font_color", Color(0.82, 0.72, 0.53))
	mission_label.add_theme_font_size_override("font_size", 13)
	labels.add_child(mission_label)
	message_label = Label.new()
	message_label.position = Vector2(0, 610)
	message_label.size = Vector2(1280, 50)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_color_override("font_color", Color(0.93, 0.85, 0.68))
	message_label.add_theme_font_size_override("font_size", 21)
	layer.add_child(message_label)

func _toggle_camera() -> void:
	first_person = not first_person
	_apply_camera_mode()

func _apply_camera_mode() -> void:
	if player_visual:
		player_visual.visible = not first_person
	if first_person:
		camera.position = Vector3(0, 0.02, 0.08)
		camera.rotation = Vector3.ZERO
		camera.fov = 82.0
		mode_label.text = "КАМЕРА: ПЕРВОЕ ЛИЦО  |  V — СМЕНИТЬ"
	else:
		camera.position = Vector3(0, 0.32, 4.15)
		camera.rotation = Vector3(-0.10, 0, 0)
		camera.fov = 72.0
		mode_label.text = "КАМЕРА: ТРЕТЬЕ ЛИЦО  |  V — СМЕНИТЬ"

func _interact() -> void:
	if story_stage == 0:
		if player.global_position.distance_to(clue_position) <= 2.15:
			clue_found = true
			story_stage = 1
			mission_label.text = "ЗАДАНИЕ  •  Ответьте на звонок старого телефона"
			_show_message("В папке — короткая записка о сорванной встрече. Телефон неожиданно звонит.")
		else:
			_show_message("Сначала подойдите к папке на письменном столе.")
	elif story_stage == 1:
		var phone_position := Vector3(-1.02, 1.10, -3.0)
		if player.global_position.distance_to(phone_position) <= 2.15:
			story_stage = 2
			mission_label.text = "ЗАДАНИЕ  •  Поговорите с хозяином кабинета"
			_show_message("Голос в трубке: «Не задавайте вопросов по телефону. Поговорите с хозяином кабинета — он объяснит, что произошло».")
		else:
			_show_message("Телефон звонит на письменном столе. Нужно подойти ближе.")
	elif story_stage == 2:
		if player.global_position.distance_to(owner_position) <= 2.35:
			story_stage = 3
			_show_message("ХОЗЯИН: «Вы пришли из-за записки? Тогда слушайте внимательно. Вчера мне передали документы, которых здесь быть не должно».")
		else:
			_show_message("Хозяин кабинета ждёт у окна. Подойдите к нему.")
	elif story_stage == 3:
		story_stage = 4
		mission_label.text = "ЗАДАНИЕ  •  Доберитесь до старого склада"
		_show_message("ХОЗЯИН: «На документах указан старый склад. Там вы поймёте, почему я волнуюсь». Придётся проверить адрес самому.")
	elif story_stage == 4:
		if player.global_position.distance_to(Vector3(0.0, 0.0, 5.15)) <= 2.5:
			_enter_warehouse()
		else:
			_show_message("Выход из кабинета находится за спиной. Нужно покинуть здание.")
	elif story_stage == 5:
		if player.global_position.distance_to(warehouse_clue_position) <= 2.5:
			story_stage = 6
			mission_label.text = "ЗАДАНИЕ  •  Найдите журнал выдачи на столе кладовщика"
			_show_message("НАКЛАДНАЯ № 184/96. В графе «транспорт» от руки вписано: ГАЗ-53, А 734 МК. Время погрузки — 06:40. На полях: «сверить с журналом».")
		else:
			_show_message("Документы должны быть среди ящиков у дальней стены.")
	elif story_stage == 6:
		if player.global_position.distance_to(Vector3(9.25, 0.95, -6.4)) <= 2.5:
			story_stage = 7
			mission_label.text = "ЗАДАНИЕ  •  Проверьте машину во дворе автобазы"
			_show_message("В журнале есть запись: машина А 734 МК выехала без подписи получателя. Водитель — «С. Ильин». Время выезда совпадает с накладной. Нужно осмотреть грузовик.")
		else:
			_show_message("Журнал выдачи должен лежать на столе кладовщика у правой стены.")
	elif story_stage == 7:
		if player.global_position.distance_to(Vector3(0.0, 0.0, 7.4)) <= 2.5:
			_enter_yard()
		else:
			_show_message("Выход во внутренний двор — через большие погрузочные ворота.")
	elif story_stage == 8:
		if player.global_position.distance_to(Vector3(-4.2, 0.0, -2.35)) <= 2.7:
			story_stage = 9
			mission_label.text = "ЗАДАНИЕ  •  Узнайте у дежурного, кто забирал машину"
			_show_message("На табличке грузовика тот же номер: А 734 МК. На борту — свежая грязь и следы старой белой краски. Дежурная будка освещена.")
		else:
			_show_message("Грузовик стоит у дальней стороны двора. Осмотрите его перед разговором с дежурным.")
	elif story_stage == 9:
		if player.global_position.distance_to(Vector3(5.35, 0.0, -0.75)) <= 2.7:
			story_stage = 10
			mission_label.text = "ЗАДАНИЕ  •  Проверьте ремонтный бокс № 6"
			_show_message("ДЕЖУРНЫЙ: «Ильин? Да, забирал машину под утро. Не один приехал. Второй был в длинном сером пальто. Начальник смены велел загнать грузовик в шестой бокс. Сам потом уехал к элеватору».")
		else:
			_show_message("Дежурный стоит у окна будки. Подойдите и поговорите с ним.")
	elif story_stage == 10:
		if player.global_position.distance_to(Vector3(-4.6, 0.0, -7.8)) <= 2.8:
			_enter_garage()
		else:
			_show_message("Ремонтный бокс № 6 — третий гараж слева. Подойдите к воротам.")
	elif story_stage == 12:
		if player.global_position.distance_to(Vector3(6.0, 1.13, -2.8)) <= 2.5:
			story_stage = 13
			mission_label.text = "ЗАДАНИЕ  •  Новая точка расследования — старый элеватор"
			_show_message("КОПИЯ ПУТЕВОГО ЛИСТА: «ГАЗ-53 А 734 МК — элеватор, корпус 2». В графе ответственного стоит подпись начальника смены: КАРПОВ. На обороте карандашом: «не проводить через общую проходную».")
		else:
			_show_message("Копия путевого листа лежит на верстаке у дальней правой стены.")
	elif story_stage == 13:
		if player.global_position.distance_to(Vector3(0.0, 0.0, 7.4)) <= 2.8:
			_enter_elevator()
		else:
			_show_message("Сначала нужно добраться до старого элеватора, корпуса 2.")
	elif story_stage == 14:
		if player.global_position.distance_to(Vector3(5.8, 0.95, -3.8)) <= 2.7:
			story_stage = 15
			mission_label.text = "ЗАДАНИЕ  •  Проверьте стол диспетчера у внутреннего окна"
			_show_message("ЖУРНАЛ ВЕСОВОЙ: ночью прошли две машины. Запись по ГАЗ-53 А 734 МК исправлена поверх старой строки; вместо массы груза вписано «тара». Подпись — КАРПОВ. Рядом приписка: «акт оставить у диспетчера».")
		else:
			_show_message("Журнал весовой лежит на конторке справа от входа, рядом с весами.")
	elif story_stage == 15:
		if player.global_position.distance_to(Vector3(-7.2, 1.0, -5.2)) <= 2.7:
			story_stage = 16
			mission_label.text = "ГЛАВА 1  •  Следующая зацепка найдена"
			_show_message("В ящике диспетчера — копия акта и короткая записка: «Ильин груз не принимал. До проверки бумаги держать отдельно». На обороте — адрес конторы перевозчика и дата: 18 ноября 1996 года. История оказывается куда запутаннее обычной недостачи.")
		else:
			_show_message("Стол диспетчера стоит у внутреннего окна в дальней левой части конторы.")
	elif story_stage >= 16:
		_show_message("ГЛАВА 1 ЗАВЕРШЕНА. Впереди — контора перевозчика и разговор, который объяснит, почему документы переписывали задним числом.");

func _animate_player(moving: bool) -> void:
	if player_parts.is_empty():
		return
	var swing := sin(walk_clock) * (0.34 if moving else 0.0)
	for i in range(player_parts.size()):
		var part := player_parts[i]
		if part.name == "LeftLeg":
			part.rotation.x = swing
		elif part.name == "RightLeg":
			part.rotation.x = -swing
		elif part.name == "LeftArm":
			part.rotation.x = -swing * 0.65
		elif part.name == "RightArm":
			part.rotation.x = swing * 0.65

func _show_message(text: String) -> void:
	if message_label:
		message_label.text = text

func _mesh_box(object_name: String, pos: Vector3, dimensions: Vector3, material: Material, parent: Node) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = object_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _static_box(object_name: String, pos: Vector3, dimensions: Vector3, material: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = object_name
	body.position = pos
	add_child(body)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	return body

func _static_box_local(object_name: String, pos: Vector3, dimensions: Vector3, material: Material, parent: Node3D) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = object_name
	body.position = pos
	parent.add_child(body)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	return body

func _mesh_cylinder(object_name: String, pos: Vector3, radius: float, height: float, material: Material, parent: Node, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = object_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 24
	instance.mesh = mesh
	instance.position = pos
	instance.rotation = rotation
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _mesh_sphere(object_name: String, pos: Vector3, scale: Vector3, material: Material, parent: Node) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = object_name
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 24
	mesh.rings = 12
	instance.mesh = mesh
	instance.position = pos
	instance.scale = scale * 2.0
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _mesh_capsule(object_name: String, pos: Vector3, radius: float, height: float, material: Material, parent: Node, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = object_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	instance.mesh = mesh
	instance.position = pos
	instance.rotation = rotation
	instance.material_override = material
	parent.add_child(instance)
	if object_name == "LeftLeg" or object_name == "RightLeg" or object_name == "LeftArm" or object_name == "RightArm":
		player_parts.append(instance)
	return instance
