extends Node3D

var asphalt: StandardMaterial3D
var concrete: StandardMaterial3D
var brick: StandardMaterial3D
var faded_green: StandardMaterial3D
var rust: StandardMaterial3D
var dark_metal: StandardMaterial3D
var wood: StandardMaterial3D
var snow: StandardMaterial3D
var glass: StandardMaterial3D
var rubber: StandardMaterial3D
var paint_white: StandardMaterial3D
var paint_yellow: StandardMaterial3D
var shared_surface_noise: NoiseTexture2D
var traffic_buses: Array[Node3D] = []
var traffic_bus_speeds: Array[float] = []

func _ready() -> void:
	_build_materials()
	_build_ground()
	_build_road_network()
	_build_bus_stop()
	_build_roadside_blocks()
	_build_fence_and_gate()
	_build_garage_blocks()
	_build_guard_booth()
	_build_guard_character()
	_build_utility_pole()
	_build_truck()
	_build_lada()
	_build_yard_clutter()
	_build_snow_and_wet_marks()
	_build_lighting()
	_build_signage()

func _process(delta: float) -> void:
	for i in range(traffic_buses.size()):
		var bus := traffic_buses[i]
		bus.position.x += traffic_bus_speeds[i] * delta
		if traffic_bus_speeds[i] > 0.0 and bus.position.x > 34.0:
			bus.position.x = -34.0
		elif traffic_bus_speeds[i] < 0.0 and bus.position.x < -34.0:
			bus.position.x = 34.0

func _mat(c: Color, rough: float, metal: float = 0.0, freq: float = 15.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	if shared_surface_noise != null:
		m.albedo_texture = shared_surface_noise
		var detail_scale := clampf(freq / 18.0, 0.55, 2.2)
		m.uv1_scale = Vector3(detail_scale, detail_scale, 1.0)
	return m

func _build_materials() -> void:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 24.0
	noise.fractal_octaves = 2
	shared_surface_noise = NoiseTexture2D.new()
	shared_surface_noise.noise = noise
	shared_surface_noise.width = 128
	shared_surface_noise.height = 128
	shared_surface_noise.seamless = true
	asphalt = _mat(Color(0.12, 0.13, 0.13), 0.97, 0.0, 24.0)
	concrete = _mat(Color(0.31, 0.31, 0.28), 0.96, 0.0, 20.0)
	brick = _mat(Color(0.29, 0.20, 0.16), 0.98, 0.0, 12.0)
	faded_green = _mat(Color(0.20, 0.27, 0.22), 0.91, 0.03, 18.0)
	rust = _mat(Color(0.29, 0.13, 0.075), 0.86, 0.25, 17.0)
	dark_metal = _mat(Color(0.075, 0.085, 0.085), 0.58, 0.62, 26.0)
	wood = _mat(Color(0.31, 0.22, 0.13), 0.94, 0.0, 9.0)
	snow = _mat(Color(0.67, 0.70, 0.72), 0.98, 0.0, 27.0)
	rubber = _mat(Color(0.035, 0.04, 0.04), 0.98, 0.0, 32.0)
	paint_white = _mat(Color(0.68, 0.66, 0.57), 0.86, 0.0, 18.0)
	paint_yellow = _mat(Color(0.54, 0.40, 0.16), 0.88, 0.0, 14.0)
	glass = StandardMaterial3D.new()
	glass.albedo_color = Color(0.10, 0.16, 0.18, 0.46)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.25

func _batch_boxes(object_name: String, positions: Array[Vector3], dimensions: Vector3, material: Material, parent: Node3D, rotation: Vector3 = Vector3.ZERO) -> void:
	if positions.is_empty():
		return
	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3.ONE
	box_mesh.material = material
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = box_mesh
	batch.instance_count = positions.size()
	var basis := Basis.from_euler(rotation).scaled(dimensions)
	for index in range(positions.size()):
		batch.set_instance_transform(index, Transform3D(basis, positions[index]))
	var instance := MultiMeshInstance3D.new()
	instance.name = object_name + "Batch"
	instance.multimesh = batch
	parent.add_child(instance)

func _box(n: String, p: Vector3, size: Vector3, mat: Material, solid: bool = false, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.position = p
	mi.rotation = rot
	mi.material_override = mat
	add_child(mi)
	if solid:
		var body := StaticBody3D.new()
		body.position = p
		body.rotation = rot
		add_child(body)
		var shape := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		shape.shape = bs
		body.add_child(shape)
	return mi

func _cyl(n: String, p: Vector3, radius: float, height: float, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 28
	mi.mesh = mesh
	mi.position = p
	mi.rotation = rot
	mi.material_override = mat
	add_child(mi)
	return mi

func _label(text_value: String, p: Vector3, size: int, color: Color, rot: Vector3 = Vector3.ZERO) -> void:
	var l := Label3D.new()
	l.text = text_value
	l.position = p
	l.rotation = rot
	l.font_size = size
	l.modulate = color
	l.outline_size = 6
	l.outline_modulate = Color(0.035, 0.035, 0.03)
	add_child(l)

func _build_ground() -> void:
	_box("FrozenAsphaltYard", Vector3(0, -0.24, 0), Vector3(42, 0.48, 34), asphalt, true)
	_box("ConcreteApron", Vector3(0, 0.015, 7.0), Vector3(23, 0.06, 9.0), concrete)
	for x in range(-19, 20, 4):
		_box("ConcreteExpansionSeam", Vector3(float(x), 0.02, 7.0), Vector3(0.025, 0.012, 8.8), dark_metal)
	for z in [-7.0, -2.0, 3.0, 8.0, 12.0]:
		_box("RoadCrack", Vector3(-3.0, 0.018, z), Vector3(11.0, 0.018, 0.025), dark_metal, false, Vector3(0, 0, 0.03))
	for i in range(18):
		var p := Vector3(-18.0 + float((i * 11) % 36), 0.035, -13.0 + float((i * 7) % 26))
		var patch := _cyl("OilAndMudPatch", p, 0.40 + float(i % 4) * 0.16, 0.018, rubber)
		patch.scale.z = 0.36
	for x in [-13.0, 13.0]:
		_box("DrainChannel", Vector3(x, 0.045, 5.0), Vector3(0.55, 0.07, 5.0), dark_metal)
		for i in range(16):
			_box("DrainGrate", Vector3(x, 0.09, 2.8 + i * 0.29), Vector3(0.48, 0.025, 0.035), rust)

func _build_fence_and_gate() -> void:
	for x in range(-20, 21, 2):
		_box("FencePost", Vector3(float(x), 1.45, -15.7), Vector3(0.13, 2.9, 0.13), dark_metal)
		_box("FencePostCap", Vector3(float(x), 2.94, -15.7), Vector3(0.22, 0.12, 0.22), rust)
	for y in [0.35, 1.0, 1.65, 2.3, 2.8]:
		_box("FenceHorizontalRail", Vector3(0, y, -15.7), Vector3(40, 0.07, 0.07), dark_metal)
	var fence_mesh_positions: Array[Vector3] = []
	for x in range(-19, 20):
		fence_mesh_positions.append(Vector3(float(x), 1.58, -15.64))
	_batch_boxes("FenceMeshVertical", fence_mesh_positions, Vector3(0.018, 2.45, 0.018), rust, self)
	_box("GateLeftLeaf", Vector3(-3.2, 1.55, -15.55), Vector3(5.8, 2.65, 0.13), faded_green)
	_box("GateRightLeaf", Vector3(3.2, 1.55, -15.55), Vector3(5.8, 2.65, 0.13), faded_green)
	for x in [-6.0, -3.2, 0.0, 3.2, 6.0]:
		_box("GateFrameBar", Vector3(x, 1.55, -15.43), Vector3(0.11, 2.65, 0.10), rust)
	for x in [-5.5, -4.6, -3.7, -2.8, -1.9, -1.0, 1.0, 1.9, 2.8, 3.7, 4.6, 5.5]:
		_box("GateVerticalRib", Vector3(x, 1.55, -15.42), Vector3(0.045, 2.45, 0.08), dark_metal)
	_box("GateWarningStripe", Vector3(0, 0.18, -15.35), Vector3(12.1, 0.16, 0.05), paint_yellow)
	for x in [-6.15, 6.15]:
		_cyl("GateHinge", Vector3(x, 1.5, -15.38), 0.10, 2.7, rust)
	_box("GateLock", Vector3(0, 1.15, -15.28), Vector3(0.28, 0.42, 0.12), dark_metal)
	_box("BarbedWireSupport", Vector3(0, 3.0, -15.7), Vector3(40, 0.10, 0.10), rust)
	var fence_spike_positions: Array[Vector3] = []
	for i in range(42):
		var x := -19.5 + float(i) * 0.95
		fence_spike_positions.append(Vector3(x, 3.13, -15.7))
	_batch_boxes("FenceWireSpike", fence_spike_positions, Vector3(0.06, 0.20, 0.06), rust, self, Vector3(0, 0, 0.45))

func _build_garage_blocks() -> void:
	for i in range(3):
		var x := -15.0 + i * 5.2
		_box("GarageConcreteShell", Vector3(x, 2.0, -11.5), Vector3(4.8, 4.0, 5.0), concrete, true)
		_box("GarageRoof", Vector3(x, 4.08, -11.5), Vector3(5.0, 0.18, 5.2), dark_metal)
		_box("GarageRollDoor", Vector3(x, 1.45, -8.94), Vector3(3.65, 2.85, 0.10), faded_green)
		var door_rib_positions: Array[Vector3] = []
		for y in range(13):
			door_rib_positions.append(Vector3(x, 0.18 + y * 0.205, -8.86))
		_batch_boxes("GarageDoorRib", door_rib_positions, Vector3(3.58, 0.035, 0.045), rust, self)
		_box("GarageNumberPlate", Vector3(x, 3.25, -8.83), Vector3(0.65, 0.34, 0.05), paint_white)
		_label("ГАРАЖ  " + str(i + 4), Vector3(x, 3.22, -8.79), 24, Color(0.12, 0.12, 0.10), Vector3(0, 0, 0))
	for i in range(7):
		_box("GarageRoofSeam", Vector3(-20.0 + i * 1.1, 4.19, -11.5), Vector3(0.025, 0.025, 4.8), rust)

func _build_guard_booth() -> void:
	var p := Vector3(7.2, 0.0, -2.8)
	_box("GuardBoothBase", p + Vector3(0, 0.12, 0), Vector3(3.6, 0.24, 3.0), concrete, true)
	_box("GuardBoothBody", p + Vector3(0, 1.45, 0), Vector3(3.5, 2.65, 2.9), faded_green, true)
	_box("GuardBoothWindowFront", p + Vector3(0, 1.75, 1.49), Vector3(2.35, 1.05, 0.035), glass)
	_box("GuardBoothWindowLeft", p + Vector3(-1.76, 1.75, 0), Vector3(0.035, 1.05, 2.25), glass)
	_box("BoothWindowSill", p + Vector3(0, 1.18, 1.53), Vector3(2.55, 0.12, 0.16), rust)
	for x in [-1.23, 0.0, 1.23]:
		_box("BoothWindowBar", p + Vector3(x, 1.75, 1.54), Vector3(0.045, 1.1, 0.06), dark_metal)
	_box("BoothDoor", p + Vector3(1.05, 1.10, -1.48), Vector3(0.78, 2.15, 0.07), wood)
	_box("BoothDoorHandle", p + Vector3(0.77, 1.12, -1.42), Vector3(0.08, 0.16, 0.08), rust)
	_box("BoothRoof", p + Vector3(0, 2.83, 0), Vector3(3.9, 0.20, 3.3), rust)
	_box("BoothSign", p + Vector3(0, 2.5, 1.55), Vector3(1.85, 0.34, 0.05), paint_white)
	_label("ДЕЖУРНЫЙ", p + Vector3(0, 2.47, 1.59), 24, Color(0.12, 0.12, 0.10))
	_box("BoothHeaterPipe", p + Vector3(-1.35, 0.6, -0.9), Vector3(0.08, 0.95, 0.08), rust)
	for y in [0.35, 0.55, 0.75, 0.95]:
		_box("BoothRadiatorRib", p + Vector3(-1.35, y, -0.78), Vector3(0.12, 0.12, 0.55), dark_metal)
	_box("BoothNotice", p + Vector3(-1.35, 1.55, 1.52), Vector3(0.42, 0.36, 0.025), paint_white)
	_label("ГРАФИК", p + Vector3(-1.35, 1.57, 1.55), 13, Color(0.15, 0.13, 0.10))
	# Old dispatch desk and objects visible through the guard booth glazing.
	_box("GuardDesk", p + Vector3(0, 1.03, 0.52), Vector3(2.15, 0.12, 0.78), wood)
	for x in [-0.9, 0.9]:
		_box("GuardDeskLeg", p + Vector3(x, 0.54, 0.52), Vector3(0.08, 0.95, 0.08), dark_metal)
	_box("GuardLedger", p + Vector3(-0.45, 1.12, 0.48), Vector3(0.52, 0.06, 0.42), paint_white)
	_box("GuardLogBook", p + Vector3(0.25, 1.12, 0.48), Vector3(0.42, 0.07, 0.32), faded_green)
	_cyl("GuardMug", p + Vector3(0.78, 1.22, 0.48), 0.09, 0.18, paint_white)
	_box("GuardRadio", p + Vector3(-0.82, 1.18, 0.50), Vector3(0.32, 0.22, 0.20), rubber)
	for i in range(5):
		_cyl("RadioDial", p + Vector3(-0.82 + i * 0.045, 1.22, 0.395), 0.018, 0.018, rust, Vector3(PI / 2, 0, 0))
	_box("GuardWallCalendar", p + Vector3(1.50, 2.02, -1.42), Vector3(0.04, 0.62, 0.42), paint_white)
	_label("1996", p + Vector3(1.47, 2.02, -1.40), 20, Color(0.12, 0.10, 0.08), Vector3(0, PI / 2, 0))


func _build_guard_character() -> void:
	# Дежурный автобазы: ватная куртка, форменная фуражка, шарф и папка.
	var npc := Node3D.new()
	npc.name = "DepotWatchman"
	npc.position = Vector3(5.35, 0.0, -0.75)
	add_child(npc)
	var coat := _mat(Color(0.085, 0.11, 0.105), 0.94, 0.0, 34.0)
	var trousers := _mat(Color(0.12, 0.13, 0.13), 0.92, 0.0, 27.0)
	var skin := _mat(Color(0.50, 0.37, 0.28), 0.94, 0.0, 22.0)
	var cap := _mat(Color(0.13, 0.17, 0.14), 0.92, 0.0, 20.0)
	var scarf := _mat(Color(0.25, 0.20, 0.15), 0.98, 0.0, 24.0)
	var boot := _mat(Color(0.035, 0.04, 0.04), 0.52, 0.08, 18.0)
	var badge := _mat(Color(0.43, 0.34, 0.17), 0.45, 0.42, 6.0)
	var torso := MeshInstance3D.new()
	var torso_mesh := BoxMesh.new()
	torso_mesh.size = Vector3(0.68, 0.92, 0.36)
	torso.mesh = torso_mesh
	torso.position = Vector3(0, 1.10, 0)
	torso.material_override = coat
	npc.add_child(torso)
	var collar := MeshInstance3D.new()
	var collar_mesh := BoxMesh.new()
	collar_mesh.size = Vector3(0.48, 0.15, 0.39)
	collar.mesh = collar_mesh
	collar.position = Vector3(0, 1.56, -0.01)
	collar.material_override = scarf
	npc.add_child(collar)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.22
	head_mesh.height = 0.48
	head.mesh = head_mesh
	head.position = Vector3(0, 1.82, -0.015)
	head.material_override = skin
	npc.add_child(head)
	var nose := MeshInstance3D.new()
	var nose_mesh := BoxMesh.new()
	nose_mesh.size = Vector3(0.07, 0.09, 0.10)
	nose.mesh = nose_mesh
	nose.position = Vector3(0, 1.80, -0.22)
	nose.material_override = skin
	npc.add_child(nose)
	var hat_crown := MeshInstance3D.new()
	var hat_mesh := CylinderMesh.new()
	hat_mesh.top_radius = 0.16
	hat_mesh.bottom_radius = 0.22
	hat_mesh.height = 0.19
	hat_crown.mesh = hat_mesh
	hat_crown.position = Vector3(0, 2.08, -0.01)
	hat_crown.material_override = cap
	npc.add_child(hat_crown)
	var hat_peak := MeshInstance3D.new()
	var peak_mesh := BoxMesh.new()
	peak_mesh.size = Vector3(0.40, 0.045, 0.20)
	hat_peak.mesh = peak_mesh
	hat_peak.position = Vector3(0, 2.00, -0.13)
	hat_peak.material_override = cap
	npc.add_child(hat_peak)
	for side in [-1.0, 1.0]:
		var arm := MeshInstance3D.new()
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.105
		arm_mesh.height = 0.72
		arm.mesh = arm_mesh
		arm.position = Vector3(side * 0.40, 1.12, 0.015)
		arm.rotation.z = side * -0.12
		arm.material_override = coat
		npc.add_child(arm)
		var hand := MeshInstance3D.new()
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.09
		hand_mesh.height = 0.18
		hand.mesh = hand_mesh
		hand.position = Vector3(side * 0.42, 0.72, -0.04)
		hand.material_override = skin
		npc.add_child(hand)
		var leg := MeshInstance3D.new()
		var leg_mesh := CapsuleMesh.new()
		leg_mesh.radius = 0.13
		leg_mesh.height = 0.78
		leg.mesh = leg_mesh
		leg.position = Vector3(side * 0.17, 0.43, 0.015)
		leg.material_override = trousers
		npc.add_child(leg)
		var shoe := MeshInstance3D.new()
		var shoe_mesh := BoxMesh.new()
		shoe_mesh.size = Vector3(0.25, 0.15, 0.38)
		shoe.mesh = shoe_mesh
		shoe.position = Vector3(side * 0.17, 0.10, -0.06)
		shoe.material_override = boot
		npc.add_child(shoe)
	# Buttons, shoulder boards, belt buckle and a small service badge.
	for y in [1.30, 1.12, 0.94]:
		var button := MeshInstance3D.new()
		var button_mesh := SphereMesh.new()
		button_mesh.radius = 0.027
		button_mesh.height = 0.054
		button.mesh = button_mesh
		button.position = Vector3(0, y, -0.19)
		button.material_override = badge
		npc.add_child(button)
	for side in [-1.0, 1.0]:
		var board := MeshInstance3D.new()
		var board_mesh := BoxMesh.new()
		board_mesh.size = Vector3(0.20, 0.055, 0.10)
		board.mesh = board_mesh
		board.position = Vector3(side * 0.26, 1.57, -0.01)
		board.material_override = cap
		npc.add_child(board)
	var belt := MeshInstance3D.new()
	var belt_mesh := BoxMesh.new()
	belt_mesh.size = Vector3(0.66, 0.08, 0.38)
	belt.mesh = belt_mesh
	belt.position = Vector3(0, 0.76, 0)
	belt.material_override = boot
	npc.add_child(belt)
	var buckle := MeshInstance3D.new()
	var buckle_mesh := BoxMesh.new()
	buckle_mesh.size = Vector3(0.10, 0.07, 0.035)
	buckle.mesh = buckle_mesh
	buckle.position = Vector3(0, 0.76, -0.205)
	buckle.material_override = badge
	npc.add_child(buckle)
	var clipboard := MeshInstance3D.new()
	var clipboard_mesh := BoxMesh.new()
	clipboard_mesh.size = Vector3(0.28, 0.36, 0.035)
	clipboard.mesh = clipboard_mesh
	clipboard.position = Vector3(-0.43, 0.88, -0.13)
	clipboard.rotation.z = -0.18
	clipboard.material_override = wood
	npc.add_child(clipboard)
	var nameplate := Label3D.new()
	nameplate.text = "ДЕЖУРНЫЙ"
	nameplate.position = Vector3(0, 1.39, -0.205)
	nameplate.font_size = 14
	nameplate.modulate = Color(0.76, 0.68, 0.48)
	npc.add_child(nameplate)

func _build_utility_pole() -> void:
	var p := Vector3(-10.5, 0, 4.2)
	_cyl("ConcreteUtilityPole", p + Vector3(0, 5.0, 0), 0.19, 10.0, concrete)
	_box("PoleCrossArm", p + Vector3(0, 8.2, 0), Vector3(2.2, 0.14, 0.18), wood)
	for x in [-0.85, 0.0, 0.85]:
		_cyl("PorcelainInsulator", p + Vector3(x, 8.42, 0), 0.10, 0.25, paint_white)
	for x in [-0.85, 0.85]:
		_box("PowerCable", p + Vector3(x * 1.6, 8.25, -1.0), Vector3(0.035, 0.035, 13.0), dark_metal, false, Vector3(0.08, 0, 0))
	_box("PoleWarningPlate", p + Vector3(0, 2.6, 0.2), Vector3(0.45, 0.65, 0.06), paint_yellow)
	_label("НЕ ЛЕЗЬ", p + Vector3(0, 2.62, 0.24), 16, Color(0.12, 0.10, 0.07))

func _wheel(p: Vector3, radius: float) -> void:
	_cyl("TruckTyre", p, radius, 0.22, rubber, Vector3(0, 0, PI / 2))
	_cyl("TruckHub", p + Vector3(0.015, 0, 0), radius * 0.48, 0.24, rust, Vector3(0, 0, PI / 2))
	for i in range(8):
		var a := float(i) * TAU / 8.0
		_cyl("WheelBolt", p + Vector3(0.14, cos(a) * radius * 0.31, sin(a) * radius * 0.31), 0.025, 0.025, paint_white, Vector3(0, 0, PI / 2))

func _build_truck() -> void:
	# ГАЗ-53-подобный бортовой грузовик середины 1990-х, не современный транспорт.
	var p := Vector3(-4.2, 0.0, -2.2)
	var cab := _mat(Color(0.40, 0.43, 0.34), 0.82, 0.06, 19.0)
	var bed := _mat(Color(0.31, 0.34, 0.28), 0.9, 0.04, 16.0)
	_box("GAZ53Chassis", p + Vector3(0, 0.78, 0), Vector3(1.72, 0.35, 4.25), dark_metal, true)
	_box("GAZ53Bonnet", p + Vector3(0, 1.20, -1.25), Vector3(1.62, 0.78, 1.45), cab)
	_box("GAZ53Cab", p + Vector3(0, 1.85, -0.15), Vector3(1.72, 1.48, 1.55), cab)
	_box("GAZ53Roof", p + Vector3(0, 2.63, -0.15), Vector3(1.82, 0.16, 1.68), cab)
	_box("GAZ53Windshield", p + Vector3(0, 2.05, -0.945), Vector3(1.48, 0.72, 0.035), glass, false, Vector3(-0.12, 0, 0))
	_box("GAZ53RearWindow", p + Vector3(0, 2.08, 0.64), Vector3(1.18, 0.48, 0.035), glass)
	for x in [-0.82, 0.82]:
		_box("GAZ53Door", p + Vector3(x, 1.78, -0.10), Vector3(0.055, 1.05, 1.20), cab)
		_box("GAZ53DoorWindow", p + Vector3(x * 1.02, 2.15, -0.12), Vector3(0.035, 0.53, 0.84), glass)
		_box("GAZ53MirrorArm", p + Vector3(x * 1.32, 2.02, -0.52), Vector3(0.045, 0.045, 0.38), dark_metal, false, Vector3(0.0, 0.2, 0.0))
		_box("GAZ53Mirror", p + Vector3(x * 1.36, 2.12, -0.68), Vector3(0.07, 0.24, 0.18), dark_metal)
		_box("GAZ53Step", p + Vector3(x * 1.02, 0.75, 0.05), Vector3(0.25, 0.10, 0.55), rust)
	_box("GAZ53FrontGrille", p + Vector3(0, 1.15, -2.00), Vector3(0.82, 0.44, 0.06), dark_metal)
	for x in [-0.27, -0.09, 0.09, 0.27]:
		_box("GAZ53GrilleSlat", p + Vector3(x, 1.15, -2.045), Vector3(0.035, 0.36, 0.025), rust)
	for x in [-0.62, 0.62]:
		_cyl("GAZ53Headlight", p + Vector3(x, 1.30, -2.06), 0.17, 0.09, paint_white, Vector3(PI / 2, 0, 0))
		_box("GAZ53TurnSignal", p + Vector3(x, 0.99, -2.05), Vector3(0.19, 0.09, 0.05), paint_yellow)
	_box("GAZ53Bumper", p + Vector3(0, 0.80, -2.16), Vector3(1.92, 0.16, 0.22), dark_metal)
	_box("GAZ53CargoBedFloor", p + Vector3(0, 1.10, 1.45), Vector3(1.72, 0.14, 1.92), bed)
	for x in [-0.85, 0.85]:
		_box("GAZ53CargoSide", p + Vector3(x, 1.58, 1.45), Vector3(0.10, 0.92, 1.98), bed)
		for i in range(5):
			_box("CargoBoardRib", p + Vector3(x * 1.04, 1.24 + i * 0.17, 1.45), Vector3(0.045, 0.045, 1.88), rust)
	_box("GAZ53Tailgate", p + Vector3(0, 1.56, 2.43), Vector3(1.72, 0.90, 0.10), bed)
	for x in [-0.62, 0.62]:
		_box("GAZ53RearLamp", p + Vector3(x, 1.05, 2.52), Vector3(0.16, 0.24, 0.06), rust)
		_box("GAZ53Mudflap", p + Vector3(x, 0.48, 1.82), Vector3(0.22, 0.48, 0.06), rubber)
	for x in [-0.95, 0.95]:
		for z in [-1.25, 1.55]:
			_wheel(p + Vector3(x, 0.58, z), 0.48 if z > 0 else 0.43)
	_box("GAZ53LicensePlate", p + Vector3(0, 0.98, -2.18), Vector3(0.48, 0.15, 0.025), paint_white)
	_label("А 734 МК", p + Vector3(0, 0.98, -2.205), 18, Color(0.08, 0.08, 0.07))
	_box("GAZ53DoorNumber", p + Vector3(-0.855, 1.68, -0.12), Vector3(0.025, 0.22, 0.35), paint_white)
	_label("04", p + Vector3(-0.88, 1.68, -0.12), 24, Color(0.08, 0.08, 0.07), Vector3(0, PI / 2, 0))
	_box("GAZ53FuelCap", p + Vector3(0.88, 1.35, 0.55), Vector3(0.06, 0.12, 0.12), rust)
	_box("GAZ53Exhaust", p + Vector3(0.60, 1.15, 0.65), Vector3(0.08, 0.08, 1.4), dark_metal)
	_box("GAZ53ExhaustTip", p + Vector3(0.60, 1.22, 1.28), Vector3(0.09, 0.18, 0.10), rust)
	# Interior details visible through the old cab windows.
	_box("GAZ53Dashboard", p + Vector3(0, 1.70, -0.78), Vector3(1.42, 0.20, 0.28), dark_metal)
	_box("GAZ53InstrumentPanel", p + Vector3(0, 1.79, -0.62), Vector3(0.72, 0.16, 0.045), rubber)
	for x in [-0.25, 0.0, 0.25]:
		_cyl("GAZ53Gauge", p + Vector3(x, 1.80, -0.585), 0.055, 0.018, paint_white, Vector3(PI / 2, 0, 0))
	_cyl("GAZ53SteeringColumn", p + Vector3(-0.40, 1.72, -0.55), 0.035, 0.38, dark_metal, Vector3(-0.25, 0, 0))
	_cyl("GAZ53SteeringWheel", p + Vector3(-0.40, 1.90, -0.47), 0.22, 0.035, rubber, Vector3(PI / 2, 0, 0))
	for x in [-0.40, 0.40]:
		_box("GAZ53SeatBase", p + Vector3(x, 1.32, 0.28), Vector3(0.52, 0.14, 0.48), rubber)
		_box("GAZ53SeatBack", p + Vector3(x, 1.62, 0.48), Vector3(0.52, 0.52, 0.13), rubber, false, Vector3(-0.12, 0, 0))
	for x in [-0.52, 0.52]:
		_box("GAZ53WindshieldWiperArm", p + Vector3(x, 2.43, -0.97), Vector3(0.035, 0.035, 0.52), dark_metal, false, Vector3(0, 0, -0.24 if x < 0 else 0.24))
		_box("GAZ53WiperBlade", p + Vector3(x, 2.42, -1.12), Vector3(0.36, 0.035, 0.035), rubber)
	_box("GAZ53DoorHandleLeft", p + Vector3(-0.89, 1.62, 0.18), Vector3(0.06, 0.05, 0.22), paint_white)
	_box("GAZ53DoorHandleRight", p + Vector3(0.89, 1.62, 0.18), Vector3(0.06, 0.05, 0.22), paint_white)
	# The flatbed carries tied-down wooden freight cases.
	for i in range(3):
		var crate_x := -0.48 + i * 0.48
		_box("TruckCargoCase", p + Vector3(crate_x, 1.53, 1.45), Vector3(0.42, 0.72, 0.72), wood)
		for y in [1.25, 1.55, 1.85]:
			_box("TruckCaseBand", p + Vector3(crate_x, y, 1.08), Vector3(0.43, 0.035, 0.035), rust)
	_box("TruckCargoTarpFold", p + Vector3(0.15, 2.02, 1.55), Vector3(1.30, 0.10, 0.78), faded_green, false, Vector3(0.08, 0.04, -0.05))
	for x in [-0.58, 0.58]:
		_box("TruckTarpTieDown", p + Vector3(x, 1.30, 2.05), Vector3(0.035, 0.38, 0.035), rubber)

func _build_lada() -> void:
	# Старая «шестёрка» дежурного: квадратный кузов, хром и простые бамперы.
	var p := Vector3(12.0, 0.0, 7.0)
	var body := _mat(Color(0.36, 0.31, 0.20), 0.46, 0.28, 22.0)
	_box("VAZ2106Body", p + Vector3(0, 0.72, 0), Vector3(1.78, 0.56, 3.65), body)
	_box("VAZ2106Hood", p + Vector3(0, 1.05, -1.12), Vector3(1.72, 0.16, 1.0), body)
	_box("VAZ2106Roof", p + Vector3(0, 1.56, 0.12), Vector3(1.55, 0.16, 1.65), body)
	_box("VAZ2106Cab", p + Vector3(0, 1.30, 0.10), Vector3(1.58, 0.62, 1.72), body)
	for x in [-0.79, 0.79]:
		_box("VAZ2106SideGlass", p + Vector3(x, 1.54, 0.08), Vector3(0.035, 0.42, 1.36), glass)
		for z in [-1.15, 1.15]:
			_cyl("VAZ2106Wheel", p + Vector3(x, 0.52, z), 0.34, 0.18, rubber, Vector3(0, 0, PI / 2))
			_cyl("VAZ2106Hubcap", p + Vector3(x * 1.02, 0.52, z), 0.19, 0.20, rust, Vector3(0, 0, PI / 2))
	_box("VAZ2106ChromeBumperFront", p + Vector3(0, 0.60, -1.90), Vector3(1.95, 0.13, 0.13), paint_white)
	_box("VAZ2106ChromeBumperRear", p + Vector3(0, 0.60, 1.90), Vector3(1.95, 0.13, 0.13), paint_white)
	for x in [-0.60, -0.20, 0.20, 0.60]:
		_cyl("VAZ2106RoundHeadlamp", p + Vector3(x, 0.94, -1.86), 0.12, 0.055, paint_white, Vector3(PI / 2, 0, 0))
	_box("VAZ2106Grille", p + Vector3(0, 0.94, -1.84), Vector3(0.62, 0.25, 0.045), dark_metal)

func _build_yard_clutter() -> void:
	# Stacks of old tyres, wooden cable reels, broken boards, bins and workshop leftovers.
	for i in range(5):
		var p := Vector3(-17.0 + i * 1.05, 0.28, 2.0 + (i % 2) * 0.55)
		_cyl("DiscardedTyre", p, 0.42, 0.18, rubber)
		if i % 2 == 0:
			_cyl("TyreStack", p + Vector3(0, 0.19, 0), 0.39, 0.16, rubber)
	for x in [-18.0, 18.0]:
		_box("ScrapPile", Vector3(x, 0.42, 8.5), Vector3(1.5, 0.75, 1.8), rust)
		for i in range(6):
			_box("ScrapBar", Vector3(x + (i % 2) * 0.4, 0.88 + (i % 3) * 0.08, 8.0 + i * 0.12), Vector3(1.4, 0.06, 0.08), dark_metal, false, Vector3(0, 0, i * 0.04))
	for i in range(4):
		var x := -14.0 + i * 1.0
		_cyl("CableReelCore", Vector3(x, 0.48, 5.5), 0.12, 0.75, dark_metal, Vector3(PI / 2, 0, 0))
		_cyl("CableReelFlangeA", Vector3(x, 0.48, 5.12), 0.50, 0.08, wood, Vector3(PI / 2, 0, 0))
		_cyl("CableReelFlangeB", Vector3(x, 0.48, 5.88), 0.50, 0.08, wood, Vector3(PI / 2, 0, 0))
	for i in range(20):
		_box("BrokenBoard", Vector3(-18.0 + float((i * 7) % 35), 0.12, -5.0 + float((i * 3) % 18)), Vector3(0.75 + float(i % 3) * 0.2, 0.05, 0.10), wood, false, Vector3(0, i * 0.21, 0.05))
	_box("WasteContainer", Vector3(17.2, 0.72, -2.0), Vector3(1.2, 1.4, 1.25), faded_green)
	_box("WasteContainerLid", Vector3(17.2, 1.45, -2.0), Vector3(1.3, 0.12, 1.35), rust)
	for x in [-17.0, 17.0]:
		_box("ConcreteBoundaryBlock", Vector3(x, 0.38, -1.0), Vector3(1.0, 0.76, 0.8), concrete)

func _build_snow_and_wet_marks() -> void:
	for i in range(35):
		var x := -19.0 + float((i * 17) % 38)
		var z := -14.0 + float((i * 9) % 27)
		var patch := _cyl("DirtySnowPatch", Vector3(x, 0.025, z), 0.35 + float(i % 4) * 0.18, 0.035, snow)
		patch.scale.z = 0.48
	for i in range(12):
		var x := -15.0 + float((i * 13) % 30)
		var z := -9.0 + float((i * 7) % 18)
		var puddle := _cyl("MeltwaterPuddle", Vector3(x, 0.035, z), 0.48 + float(i % 3) * 0.16, 0.018, glass)
		puddle.scale.z = 0.34
	for i in range(24):
		var x := -18.0 + float((i * 5) % 36)
		var z := -13.0 + float((i * 11) % 25)
		_box("FrozenWeed", Vector3(x, 0.12, z), Vector3(0.035, 0.22 + float(i % 3) * 0.08, 0.035), faded_green, false, Vector3(0, i * 0.4, 0.18))

func _build_lighting() -> void:
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-28, 32, 0)
	moon.light_color = Color(0.58, 0.67, 0.80)
	moon.light_energy = 0.45
	moon.shadow_enabled = true
	add_child(moon)
	for p in [Vector3(-1.0, 5.5, -14.0), Vector3(10.0, 4.0, 4.0), Vector3(-12.0, 4.0, 8.0)]:
		var pole := _cyl("YardLampPost", p + Vector3(0, -2.1, 0), 0.075, 4.2, dark_metal)
		var arm := _box("YardLampArm", p + Vector3(0.42, -0.12, 0), Vector3(0.85, 0.07, 0.07), dark_metal)
		var shade := _box("YardLampShade", p + Vector3(0.82, -0.18, 0), Vector3(0.45, 0.16, 0.30), rust)
		var bulb := _box("YardLampBulb", p + Vector3(0.82, -0.28, 0), Vector3(0.28, 0.04, 0.18), paint_yellow)
		var light := OmniLight3D.new()
		light.position = p + Vector3(0.82, -0.40, 0)
		light.light_color = Color(1.0, 0.69, 0.39)
		light.light_energy = 0.48
		light.omni_range = 6.0
		add_child(light)


func _build_road_network() -> void:
	# Улица проходит за ограждением автобазы; две полосы, тротуары и зимняя обочина.
	var road_mat := _mat(Color(0.105, 0.115, 0.12), 0.99, 0.0, 31.0)
	var curb_mat := _mat(Color(0.34, 0.34, 0.31), 0.96, 0.0, 18.0)
	var line_mat := _mat(Color(0.70, 0.68, 0.57), 0.94, 0.0, 8.0)
	var wet_mat := StandardMaterial3D.new()
	wet_mat.albedo_color = Color(0.075, 0.095, 0.105, 0.72)
	wet_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wet_mat.roughness = 0.16
	_box("PublicRoadAsphalt", Vector3(0, -0.035, -22.0), Vector3(70, 0.20, 9.0), road_mat)
	_box("NorthSidewalk", Vector3(0, 0.015, -17.05), Vector3(70, 0.12, 0.85), concrete)
	_box("SouthSidewalk", Vector3(0, 0.015, -26.95), Vector3(70, 0.12, 0.85), concrete)
	for z in [-17.48, -26.52]:
		_box("RaisedRoadCurb", Vector3(0, 0.13, z), Vector3(70, 0.22, 0.18), curb_mat)
	var sidewalk_joint_positions: Array[Vector3] = []
	for x in range(-34, 35, 2):
		sidewalk_joint_positions.append(Vector3(float(x), 0.079, -17.05))
		sidewalk_joint_positions.append(Vector3(float(x), 0.079, -26.95))
	_batch_boxes("SidewalkJoint", sidewalk_joint_positions, Vector3(0.035, 0.012, 0.76), dark_metal, self)
	# Прерывистая осевая разметка и остатки старой краски по краям.
	var center_line_positions: Array[Vector3] = []
	for i in range(25):
		var x := -33.0 + float(i) * 2.75
		center_line_positions.append(Vector3(x, 0.075, -22.0))
	_batch_boxes("BrokenCenterLine", center_line_positions, Vector3(1.35, 0.018, 0.105), line_mat, self)
	for z in [-18.35, -25.65]:
		_box("RoadEdgeLine", Vector3(0, 0.072, z), Vector3(68, 0.014, 0.055), line_mat)
	# Лужи, выбоины, заплаты и грязный снег вдоль проезжей части.
	for i in range(18):
		var x := -31.0 + float((i * 13) % 62)
		var z := -25.0 + float((i * 7) % 6)
		var puddle := _cyl("RoadMeltwater", Vector3(x, 0.078, z), 0.38 + float(i % 4) * 0.17, 0.012, wet_mat)
		puddle.scale.z = 0.28
	for i in range(12):
		var x := -30.0 + float((i * 17) % 60)
		_box("OldAsphaltPatch", Vector3(x, 0.073, -19.0 - float(i % 5) * 1.45), Vector3(0.75 + float(i % 3) * 0.35, 0.018, 0.42), dark_metal, false, Vector3(0, float(i) * 0.17, 0))
	for x in [-29.0, -17.0, -5.0, 7.0, 19.0, 31.0]:
		for z in [-17.0, -27.0]:
			_cyl("StreetLampPole", Vector3(x, 3.0, z), 0.075, 6.0, dark_metal)
			_box("StreetLampArm", Vector3(x + 0.32, 5.85, z), Vector3(0.72, 0.075, 0.08), dark_metal)
			_box("StreetLampShade", Vector3(x + 0.65, 5.72, z), Vector3(0.42, 0.16, 0.32), rust)
			_box("StreetLampGlass", Vector3(x + 0.65, 5.61, z), Vector3(0.27, 0.045, 0.20), paint_yellow)
			var lamp := OmniLight3D.new()
			lamp.position = Vector3(x + 0.65, 5.45, z)
			lamp.light_color = Color(1.0, 0.70, 0.43)
			lamp.light_energy = 0.48
			lamp.omni_range = 8.0
			add_child(lamp)
	# Два автобуса идут в противоположных направлениях по своим полосам.
	var bus_a := _build_ikarus_280(-34.0, -20.0, 1.0)
	var bus_b := _build_ikarus_280(34.0, -24.0, -1.0)
	traffic_buses.append(bus_a)
	traffic_bus_speeds.append(5.2)
	traffic_buses.append(bus_b)
	traffic_bus_speeds.append(-4.5)

func _build_bus_stop() -> void:
	var p := Vector3(13.0, 0.0, -17.05)
	var frame := _mat(Color(0.16, 0.19, 0.18), 0.72, 0.35, 16.0)
	var roof := _mat(Color(0.22, 0.25, 0.23), 0.88, 0.18, 19.0)
	var glass_panel := StandardMaterial3D.new()
	glass_panel.albedo_color = Color(0.30, 0.40, 0.42, 0.28)
	glass_panel.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_panel.roughness = 0.2
	_box("BusStopBase", p + Vector3(0, 0.08, 0.0), Vector3(4.8, 0.16, 1.25), concrete)
	for x in [-2.1, 2.1]:
		for z in [-0.48, 0.48]:
			_box("BusStopPost", p + Vector3(x, 1.35, z), Vector3(0.09, 2.7, 0.09), frame)
	_box("BusStopRoof", p + Vector3(0, 2.75, 0), Vector3(5.0, 0.16, 1.55), roof)
	_box("BusStopBackGlass", p + Vector3(0, 1.42, 0.52), Vector3(4.0, 2.25, 0.035), glass_panel)
	for x in [-1.35, 0.0, 1.35]:
		_box("BusStopGlassDivider", p + Vector3(x, 1.42, 0.49), Vector3(0.045, 2.2, 0.06), frame)
	_box("BusStopBenchSeat", p + Vector3(0, 0.62, 0.12), Vector3(2.65, 0.12, 0.42), wood)
	for x in [-1.1, 1.1]:
		_box("BusStopBenchLeg", p + Vector3(x, 0.34, 0.12), Vector3(0.10, 0.52, 0.10), frame)
	_box("BusStopSign", p + Vector3(-2.65, 2.30, -0.10), Vector3(0.55, 0.72, 0.10), paint_white)
	_label("А", p + Vector3(-2.65, 2.31, -0.035), 38, Color(0.10, 0.17, 0.14))
	_label("АВТОБУС", p + Vector3(0, 2.30, -0.73), 17, Color(0.78, 0.72, 0.55))
	_label("№  4", p + Vector3(0, 2.02, -0.73), 14, Color(0.78, 0.72, 0.55))

func _build_roadside_blocks() -> void:
	# Низкие панельные дома и коммунальные детали за дорогой — фон окраины 1996 года.
	var facade := _mat(Color(0.37, 0.36, 0.32), 0.98, 0.0, 17.0)
	var facade_alt := _mat(Color(0.31, 0.34, 0.33), 0.98, 0.0, 14.0)
	var balcony := _mat(Color(0.17, 0.20, 0.19), 0.82, 0.2, 18.0)
	var window_glass := StandardMaterial3D.new()
	window_glass.albedo_color = Color(0.075, 0.11, 0.14, 0.92)
	window_glass.roughness = 0.24
	for b in range(5):
		var x := -25.0 + float(b) * 12.5
		var height := 8.0 + float((b * 3) % 4) * 1.15
		var width := 9.0 + float(b % 2) * 1.5
		var building := _box("DistantPanelHouse", Vector3(x, height * 0.5, -33.0), Vector3(width, height, 3.8), facade if b % 2 == 0 else facade_alt)
		building.rotation.y = 0.0
		for floor_index in range(2, int(height / 2.0) + 1):
			for col in range(3):
				var wx := x - width * 0.34 + float(col) * width * 0.34
				var wy := 0.9 + float(floor_index) * 1.75
				_box("HouseWindowRecess", Vector3(wx, wy, -31.04), Vector3(1.45, 1.12, 0.055), dark_metal)
				_box("HouseWindowGlass", Vector3(wx, wy, -30.99), Vector3(1.28, 0.94, 0.035), window_glass)
				_box("WindowSill", Vector3(wx, wy - 0.60, -30.94), Vector3(1.50, 0.07, 0.16), concrete)
				if (col + floor_index + b) % 3 == 0:
					_box("OldBalconySlab", Vector3(wx, wy - 0.85, -30.72), Vector3(1.75, 0.10, 0.55), concrete)
					_box("OldBalconyRail", Vector3(wx, wy - 0.47, -30.48), Vector3(1.72, 0.62, 0.045), balcony)
		for seam in range(1, int(height / 2.0)):
			_box("PanelJoint", Vector3(x, float(seam) * 2.0, -30.98), Vector3(width - 0.15, 0.025, 0.025), concrete)
	# Теплотрасса, трансформаторный ящик и провисающие провода.
	for x in [-28.0, -8.0, 12.0, 28.0]:
		_cyl("StreetUtilityPole", Vector3(x, 4.0, -28.3), 0.12, 8.0, wood)
		_box("UtilityCrossarm", Vector3(x, 7.45, -28.3), Vector3(1.7, 0.10, 0.12), dark_metal)
		for dx in [-0.58, 0.0, 0.58]:
			_cyl("UtilityInsulator", Vector3(x + dx, 7.68, -28.3), 0.07, 0.18, paint_white)
	_box("TransformerCabinet", Vector3(-16.5, 1.15, -28.8), Vector3(1.65, 2.3, 1.15), faded_green)
	for x in [-27.0, -7.0, 13.0, 29.0]:
		_box("SnowBank", Vector3(x, 0.24, -27.75), Vector3(3.0, 0.48, 0.52), snow)

func _build_ikarus_280(start_x: float, lane_z: float, direction: float) -> Node3D:
	var bus := Node3D.new()
	bus.name = "Ikarus280_Traffic"
	bus.position = Vector3(start_x, 0.04, lane_z)
	bus.rotation.y = -PI / 2.0 if direction > 0.0 else PI / 2.0
	add_child(bus)
	var red := _mat(Color(0.48, 0.12, 0.075), 0.76, 0.08, 19.0)
	var cream := _mat(Color(0.72, 0.65, 0.48), 0.86, 0.03, 15.0)
	var dark := _mat(Color(0.075, 0.085, 0.082), 0.72, 0.22, 24.0)
	var seat := _mat(Color(0.22, 0.16, 0.12), 0.94, 0.0, 22.0)
	var rubber_mat := StandardMaterial3D.new()
	rubber_mat.albedo_color = Color(0.025, 0.03, 0.03)
	rubber_mat.roughness = 0.98
	var bus_glass := StandardMaterial3D.new()
	bus_glass.albedo_color = Color(0.075, 0.13, 0.16, 0.82)
	bus_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bus_glass.roughness = 0.16
	# Передняя секция с округлённой кабиной и задняя секция.
	for section_z in [-3.35, 3.85]:
		var front_section: bool = float(section_z) < 0.0
		var body_mat: Material = red
		_box("IkarusLowerChassis", Vector3(0, 0.78, section_z), Vector3(2.34, 0.42, 6.15), dark)
		_box("IkarusBody", Vector3(0, 1.78, section_z), Vector3(2.48, 2.12, 6.12), body_mat)
		_box("IkarusCreamWaistBand", Vector3(0, 1.24, section_z), Vector3(2.50, 0.24, 6.14), cream)
		_box("IkarusLowerRedSkirt", Vector3(0, 0.98, section_z), Vector3(2.49, 0.22, 6.12), red)
		_box("IkarusRoof", Vector3(0, 2.91, section_z), Vector3(2.48, 0.18, 6.18), cream)
		# Ряд отдельных окон, уплотнители, стойки и нижние панели.
		for side in [-1.0, 1.0]:
			for w in range(5):
				var wz: float = float(section_z) - 2.42 + float(w) * 1.18
				_box("IkarusWindowRubber", Vector3(side * 1.245, 2.12, wz), Vector3(0.055, 0.91, 0.98), dark)
				_box("IkarusSideGlass", Vector3(side * 1.282, 2.12, wz), Vector3(0.025, 0.79, 0.86), bus_glass)
				_box("IkarusWindowDivider", Vector3(side * 1.30, 2.12, wz), Vector3(0.035, 0.82, 0.035), cream)
				_box("IkarusWindowBottom", Vector3(side * 1.30, 1.56, wz), Vector3(0.045, 0.055, 0.92), cream)
			_box("IkarusWheelArchFront", Vector3(side * 1.245, 0.78, section_z - 1.90), Vector3(0.12, 0.94, 1.32), dark)
	# Складчатая гармошка между секциями.
	for rib in range(8):
		var rz := -0.42 + float(rib) * 0.17
		_box("IkarusAccordionRib", Vector3(0, 1.78, rz), Vector3(2.28, 2.05, 0.075), dark)
	_box("IkarusAccordionRoof", Vector3(0, 2.84, 0.22), Vector3(2.25, 0.10, 1.05), dark)
	_box("IkarusAccordionFloor", Vector3(0, 0.91, 0.22), Vector3(2.24, 0.10, 1.05), dark)
	# Лобовое стекло, панель маршрута, фары и бамперы.
	_box("IkarusWindshieldSeal", Vector3(0, 2.12, -6.47), Vector3(2.20, 1.12, 0.10), dark)
	_box("IkarusWindshield", Vector3(0, 2.14, -6.53), Vector3(2.02, 0.94, 0.045), bus_glass)
	_box("IkarusDestinationBox", Vector3(0, 2.78, -6.52), Vector3(1.20, 0.30, 0.06), dark)
	_label("4  АВТОБАЗА", Vector3(0, 2.77, -6.57), 15, Color(0.93, 0.82, 0.58))
	_box("IkarusFrontBumper", Vector3(0, 0.72, -6.62), Vector3(2.45, 0.18, 0.20), dark)
	for side in [-1.0, 1.0]:
		_cyl("IkarusHeadlight", Vector3(side * 0.86, 1.18, -6.60), 0.19, 0.08, paint_white, Vector3(PI / 2, 0, 0))
		_box("IkarusIndicator", Vector3(side * 0.88, 0.96, -6.61), Vector3(0.20, 0.10, 0.055), paint_yellow)
		_box("IkarusMirrorArm", Vector3(side * 1.43, 2.15, -5.65), Vector3(0.06, 0.06, 0.70), dark)
		_box("IkarusMirror", Vector3(side * 1.47, 2.25, -5.98), Vector3(0.10, 0.28, 0.24), cream)
	# Три оси и шесть колёс, включая заднюю тележку.
	for axle_z in [-4.95, -1.10, 4.85]:
		for side in [-1.0, 1.0]:
			var wheel_pos := Vector3(side * 1.29, 0.55, axle_z)
			_cyl("IkarusTyre", wheel_pos, 0.48, 0.28, rubber_mat, Vector3(0, 0, PI / 2))
			_cyl("IkarusHub", wheel_pos + Vector3(side * 0.15, 0, 0), 0.25, 0.045, cream, Vector3(0, 0, PI / 2))
			for bolt in range(8):
				var a := float(bolt) * TAU / 8.0
				_cyl("IkarusWheelBolt", wheel_pos + Vector3(side * 0.18, cos(a) * 0.16, sin(a) * 0.16), 0.025, 0.025, dark, Vector3(0, 0, PI / 2))
	# Кабина водителя и поручни, заметные сквозь лобовое стекло.
	_box("IkarusDashboard", Vector3(0, 1.55, -5.88), Vector3(1.85, 0.18, 0.48), dark)
	_box("IkarusDriverSeat", Vector3(-0.55, 1.28, -5.18), Vector3(0.48, 0.58, 0.48), seat)
	_cyl("IkarusSteeringWheel", Vector3(-0.55, 1.76, -5.70), 0.22, 0.035, dark, Vector3(PI / 2, 0, 0))
	for side in [-1.0, 1.0]:
		for seat_z in [-2.5, -0.8, 1.7, 4.0]:
			_box("IkarusPassengerSeat", Vector3(side * 0.62, 1.20, seat_z), Vector3(0.48, 0.52, 0.56), seat)
	# Задняя светотехника и регистрационная табличка.
	_box("IkarusRearWindow", Vector3(0, 2.12, 6.94), Vector3(1.90, 0.86, 0.045), bus_glass)
	_box("IkarusRearBumper", Vector3(0, 0.72, 7.08), Vector3(2.45, 0.18, 0.20), dark)
	for side in [-1.0, 1.0]:
		_box("IkarusTailLamp", Vector3(side * 0.91, 1.12, 7.06), Vector3(0.18, 0.44, 0.07), rust)
	_box("IkarusRearPlate", Vector3(0, 0.96, 7.12), Vector3(0.54, 0.15, 0.035), paint_white)
	_label("А 046 МН", Vector3(0, 0.97, 7.15), 14, Color(0.08, 0.08, 0.07))
	return bus

func _build_signage() -> void:
	_box("FactorySignFrame", Vector3(0, 4.7, -15.2), Vector3(5.8, 1.15, 0.18), rust)
	_box("FactorySignBoard", Vector3(0, 4.7, -15.08), Vector3(5.55, 0.94, 0.08), faded_green)
	_label("АВТОБАЗА № 4", Vector3(0, 4.85, -15.01), 40, Color(0.78, 0.72, 0.55))
	_label("СЛУЖЕБНЫЙ ВЪЕЗД", Vector3(0, 4.43, -15.01), 20, Color(0.72, 0.68, 0.57))
	_box("GatehouseWarning", Vector3(6.0, 3.1, -15.1), Vector3(1.2, 0.62, 0.08), paint_yellow)
	_label("ПОСТ  1", Vector3(6.0, 3.08, -15.02), 20, Color(0.12, 0.10, 0.08))
	_box("WallClockFace", Vector3(8.97, 2.35, -4.28), Vector3(0.48, 0.48, 0.04), paint_white)
	_label("06:40", Vector3(8.97, 2.37, -4.23), 16, Color(0.10, 0.10, 0.08))
