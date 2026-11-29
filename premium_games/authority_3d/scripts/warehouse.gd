extends Node3D

var concrete: StandardMaterial3D
var dark_concrete: StandardMaterial3D
var brick: StandardMaterial3D
var rust: StandardMaterial3D
var steel: StandardMaterial3D
var wood: StandardMaterial3D
var green: StandardMaterial3D
var paper: StandardMaterial3D
var rubber: StandardMaterial3D

func _ready() -> void:
	_build_materials()
	_build_shell()
	_build_roof_structure()
	_build_floor_wear()
	_build_loading_door()
	_build_windows()
	_build_pipework()
	_build_electrics()
	_build_electrics()
	_build_storage_racks()
	_build_cargo_stacks()
	_build_pallets()
	_build_forklift()
	_build_drums()
	_build_lighting()
	_build_office_corner()
	_build_post_soviet_details()
	_build_evidence()

func _mat(color: Color, rough: float, metal: float, noise_frequency: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = noise_frequency
	noise.fractal_octaves = 3
	var tex := NoiseTexture2D.new()
	tex.noise = noise
	tex.width = 256
	tex.height = 256
	tex.seamless = true
	m.albedo_texture = tex
	return m

func _build_materials() -> void:
	concrete = _mat(Color(0.27, 0.28, 0.27), 0.98, 0.02, 21.0)
	dark_concrete = _mat(Color(0.13, 0.145, 0.14), 0.99, 0.02, 27.0)
	brick = _mat(Color(0.29, 0.19, 0.15), 0.96, 0.0, 13.0)
	rust = _mat(Color(0.30, 0.13, 0.075), 0.82, 0.28, 19.0)
	steel = _mat(Color(0.12, 0.15, 0.16), 0.55, 0.68, 32.0)
	wood = _mat(Color(0.34, 0.25, 0.15), 0.93, 0.0, 10.0)
	green = _mat(Color(0.19, 0.24, 0.19), 0.9, 0.08, 18.0)
	paper = _mat(Color(0.58, 0.53, 0.42), 0.98, 0.0, 35.0)
	rubber = StandardMaterial3D.new()
	rubber.albedo_color = Color(0.035, 0.04, 0.04)
	rubber.roughness = 0.96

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
		body.name = n + "_Collision"
		body.position = p
		body.rotation = rot
		add_child(body)
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.add_child(shape)
	return mi

func _cyl(n: String, p: Vector3, radius: float, height: float, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 32
	mi.mesh = mesh
	mi.position = p
	mi.rotation = rot
	mi.material_override = mat
	add_child(mi)
	return mi

func _build_shell() -> void:
	_box("ConcreteFloor", Vector3(0, -0.22, 0), Vector3(22, 0.44, 18), concrete, true)
	_box("RearBrickWall", Vector3(0, 3.3, -8.9), Vector3(22, 6.6, 0.38), brick, true)
	_box("LeftWall", Vector3(-10.9, 3.3, 0), Vector3(0.38, 6.6, 18), concrete, true)
	_box("RightWall", Vector3(10.9, 3.3, 0), Vector3(0.38, 6.6, 18), concrete, true)
	_box("FrontLeftWall", Vector3(-8.3, 3.3, 8.9), Vector3(5.2, 6.6, 0.38), brick, true)
	_box("FrontRightWall", Vector3(8.3, 3.3, 8.9), Vector3(5.2, 6.6, 0.38), brick, true)
	_box("FrontLintel", Vector3(0, 6.0, 8.9), Vector3(11.4, 1.2, 0.38), brick, true)
	_box("RoofSlab", Vector3(0, 6.65, 0), Vector3(22, 0.3, 18), dark_concrete, true)
	_box("RearWallDampBand", Vector3(0, 0.55, -8.68), Vector3(21.5, 1.05, 0.035), dark_concrete)
	_box("LeftWallDampBand", Vector3(-10.68, 0.55, 0), Vector3(0.035, 1.05, 17.6), dark_concrete)
	_box("RightWallDampBand", Vector3(10.68, 0.55, 0), Vector3(0.035, 1.05, 17.6), dark_concrete)
	for x in range(-10, 11, 2):
		_box("WallBrickCourse", Vector3(float(x), 2.0, -8.68), Vector3(1.85, 0.035, 0.035), rust)

func _build_roof_structure() -> void:
	for z in [-7.6, -3.8, 0.0, 3.8, 7.2]:
		_box("SteelRoofGirder", Vector3(0, 6.28, z), Vector3(21.2, 0.18, 0.22), steel)
		_box("TrussDiagonalLeft", Vector3(-5.2, 6.05, z), Vector3(7.0, 0.12, 0.14), rust, false, Vector3(0, 0, -0.19))
		_box("TrussDiagonalRight", Vector3(5.2, 6.05, z), Vector3(7.0, 0.12, 0.14), rust, false, Vector3(0, 0, 0.19))
		for x in [-9.85, 9.85]:
			_box("IBeamColumn", Vector3(x, 3.25, z), Vector3(0.28, 6.2, 0.28), steel)
			for y in [0.5, 1.7, 2.9, 4.1, 5.3]:
				_box("ColumnRivetPlate", Vector3(x + (0.17 if x < 0 else -0.17), y, z), Vector3(0.035, 0.12, 0.34), rust)
	for x in range(-9, 10, 3):
		_box("RoofPurlin", Vector3(float(x), 6.48, 0), Vector3(0.11, 0.12, 16.8), steel)
	for z in [-8.2, 8.2]:
		_box("Gutter", Vector3(0, 6.42, z), Vector3(20.5, 0.16, 0.18), rust)

func _build_floor_wear() -> void:
	for x in [-8.0, -4.0, 0.0, 4.0, 8.0]:
		_box("FloorExpansionJoint", Vector3(x, 0.008, 0), Vector3(0.035, 0.012, 17.5), dark_concrete)
	for z in [-7.0, -3.5, 0.0, 3.5, 7.0]:
		_box("FloorExpansionJoint", Vector3(0, 0.009, z), Vector3(21.5, 0.012, 0.035), dark_concrete)
	for i in range(11):
		var stain := _cyl("OilStain", Vector3(-8.0 + float((i * 7) % 15), 0.018, -6.5 + float((i * 11) % 13)), 0.34 + float(i % 3) * 0.15, 0.012, rubber)
		stain.scale.z = 0.42
	for z in [-6.2, 5.8]:
		_box("DrainFrame", Vector3(-7.5, 0.025, z), Vector3(0.75, 0.045, 0.55), steel)
		for i in range(7):
			_box("DrainSlot", Vector3(-7.78 + i * 0.095, 0.052, z), Vector3(0.035, 0.012, 0.42), rubber)
	for i in range(32):
		var dx := -9.5 + float((i * 13) % 19)
		var dz := -8.0 + float((i * 7) % 16)
		_box("FloorDebris", Vector3(dx, 0.045, dz), Vector3(0.08 + float(i % 3) * 0.035, 0.045, 0.07), dark_concrete, false, Vector3(0, float(i) * 0.43, 0))

func _build_loading_door() -> void:
	_box("LoadingShutter", Vector3(0, 3.0, 8.63), Vector3(5.6, 5.7, 0.12), green)
	for y in range(57):
		_box("ShutterSlat", Vector3(0, 0.28 + y * 0.095, 8.54), Vector3(5.45, 0.025, 0.045), steel)
	for x in [-2.92, 2.92]:
		_box("ShutterRail", Vector3(x, 3.0, 8.48), Vector3(0.14, 6.0, 0.22), rust)
	_cyl("ShutterShaft", Vector3(0, 5.92, 8.45), 0.13, 5.9, steel, Vector3(0, 0, PI / 2))
	for i in range(12):
		_box("YellowSafetyMark", Vector3(-2.5 + i * 0.45, 0.18, 8.35), Vector3(0.24, 0.12, 0.035), _mat(Color(0.66, 0.43, 0.10), 0.88, 0.0, 4.0))

func _build_windows() -> void:
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12, 0.18, 0.20, 0.42)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.18
	for x in [-7.2, -4.8, 4.8, 7.2]:
		_box("HighWindowFrame", Vector3(x, 4.85, -8.66), Vector3(1.75, 1.75, 0.06), steel)
		_box("DirtyWindowGlass", Vector3(x, 4.85, -8.60), Vector3(1.55, 1.55, 0.025), glass)
		for dx in [-0.52, 0.0, 0.52]:
			_box("WindowMullion", Vector3(x + dx, 4.85, -8.52), Vector3(0.045, 1.65, 0.08), rust)
		for y in [4.32, 4.85, 5.38]:
			_box("WindowCrossbar", Vector3(x, y, -8.52), Vector3(1.65, 0.045, 0.08), rust)
	_box("BoardedBrokenPane", Vector3(-7.2, 4.84, -8.45), Vector3(1.52, 0.18, 0.08), wood, false, Vector3(0, 0, -0.12))
	_box("LongWindowSill", Vector3(0, 3.92, -8.48), Vector3(20.2, 0.14, 0.34), concrete)

func _build_pipework() -> void:
	for x in [-9.9, 9.9]:
		_cyl("MainVerticalPipe", Vector3(x, 3.1, -1.0), 0.09, 5.9, rust)
		for y in [0.5, 1.7, 2.9, 4.1, 5.3]:
			_box("PipeClamp", Vector3(x, y, -0.83), Vector3(0.24, 0.07, 0.12), steel)
	_cyl("RearWaterMain", Vector3(0, 5.45, -8.35), 0.075, 19.8, rust, Vector3(0, 0, PI / 2))
	_cyl("FrontCableConduit", Vector3(0, 5.95, 7.95), 0.035, 19.0, steel, Vector3(0, 0, PI / 2))
	for x in [-8.5, -5.0, 0.0, 5.0, 8.5]:
		_box("PipeHanger", Vector3(x, 6.05, 7.95), Vector3(0.06, 0.28, 0.06), rust)
	_cyl("ValveWheelStem", Vector3(-9.62, 2.0, -1.0), 0.035, 0.45, steel)
	_cyl("ValveWheel", Vector3(-9.62, 2.24, -1.0), 0.20, 0.035, rust, Vector3(PI / 2, 0, 0))
	for i in range(6):
		_box("WallCableTray", Vector3(-10.58, 1.1 + i * 0.72, -3.0), Vector3(0.06, 0.09, 4.4), steel)

func _build_electrics() -> void:
	_box("ElectricalCabinet", Vector3(-10.55, 2.45, -5.4), Vector3(0.28, 1.65, 1.55), green)
	_box("ElectricalCabinetDoor", Vector3(-10.37, 2.45, -5.4), Vector3(0.055, 1.48, 1.37), steel)
	_box("ElectricalWarningPlate", Vector3(-10.33, 2.82, -5.4), Vector3(0.025, 0.28, 0.70), _mat(Color(0.68, 0.49, 0.14), 0.9, 0.0, 5.0))
	for z in [-5.85, -5.4, -4.95]:
		_cyl("OldSwitchButton", Vector3(-10.31, 2.23, z), 0.075, 0.035, rust, Vector3(0, 0, PI / 2))
	var label := Label3D.new()
	label.text = "380 V  /  СЕТЬ"
	label.position = Vector3(-10.30, 3.15, -5.4)
	label.rotation.y = PI / 2
	label.font_size = 32
	label.modulate = Color(0.82, 0.72, 0.48)
	add_child(label)

func _build_storage_racks() -> void:
	for rack_x in [-8.0, 7.8]:
		for z in [-5.0, -1.0, 3.0]:
			for y in [0.15, 1.75, 3.35]:
				_box("RackUpright", Vector3(rack_x, y + 0.75, z), Vector3(0.12, 1.5, 0.12), steel)
				_box("RackShelfBeam", Vector3(rack_x, y, z), Vector3(2.7, 0.12, 1.15), rust)
				_box("RackCrossBrace", Vector3(rack_x, y + 0.70, z), Vector3(2.5, 0.07, 0.07), steel, false, Vector3(0, 0, 0.52))
			for row in range(2):
				for item in range(3):
					var p := Vector3(rack_x - 0.75 + item * 0.72, 0.58 + row * 1.58, z - 0.22 + row * 0.46)
					_crate(p, Vector3(0.62, 0.72, 0.62), wood, steel)

func _crate(p: Vector3, dims: Vector3, body_mat: Material, trim_mat: Material) -> void:
	_box("ShippingCrate", p, dims, body_mat, true)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_box("CrateCornerIron", p + Vector3(sx * dims.x * 0.47, 0, sz * dims.z * 0.47), Vector3(0.075, dims.y + 0.05, 0.075), trim_mat)
	for offset in [-0.34, 0.0, 0.34]:
		_box("CrateFrontSlat", p + Vector3(0, offset * dims.y, dims.z * 0.505), Vector3(dims.x * 0.92, 0.055, 0.025), trim_mat)
		_box("CrateSideSlat", p + Vector3(dims.x * 0.505, offset * dims.y, 0), Vector3(0.025, 0.055, dims.z * 0.92), trim_mat)
	for offset in [-0.35, 0.35]:
		_box("CrateTopBoard", p + Vector3(offset * dims.x, dims.y * 0.505, 0), Vector3(dims.x * 0.22, 0.035, dims.z * 0.88), trim_mat)

func _build_cargo_stacks() -> void:
	for stack in range(4):
		var sx := -3.8 + float(stack) * 2.45
		_crate(Vector3(sx, 0.55, -4.7), Vector3(1.75, 1.05, 1.45), wood, steel)
		_crate(Vector3(sx + 0.10, 1.70, -4.72), Vector3(1.48, 1.12, 1.25), green, rust)
		if stack % 2 == 0:
			_crate(Vector3(sx - 0.12, 2.82, -4.72), Vector3(1.30, 1.08, 1.10), wood, steel)
	for x in [-5.5, 5.5]:
		for z in [0.0, 3.2]:
			_crate(Vector3(x, 0.58, z), Vector3(1.65, 1.12, 1.5), wood, steel)
	for i in range(14):
		var p := Vector3(-8.5 + float((i * 7) % 17), 0.45 + float(i % 3) * 0.72, -7.2 + float((i * 5) % 13))
		_box("LooseCargoBox", p, Vector3(0.55 + float(i % 3) * 0.18, 0.65, 0.52), green if i % 2 == 0 else wood, true)

func _build_pallets() -> void:
	for i in range(7):
		var px := -7.0 + float(i) * 2.1
		var pz := 6.1 if i % 2 == 0 else 4.7
		for k in range(5):
			_box("PalletDeckSlat", Vector3(px - 0.65 + k * 0.32, 0.18, pz), Vector3(0.27, 0.11, 1.18), wood)
		for k in range(3):
			_box("PalletRunner", Vector3(px, 0.09, pz - 0.48 + k * 0.48), Vector3(1.75, 0.14, 0.18), dark_concrete)
	for i in range(18):
		_box("LooseTimber", Vector3(-8.0 + float((i * 5) % 16), 0.12 + float(i % 3) * 0.035, -7.0 + float((i * 3) % 14)), Vector3(0.85 + float(i % 4) * 0.25, 0.055, 0.09), wood, false, Vector3(0, float(i) * 0.19, float(i % 3) * 0.08))

func _build_forklift() -> void:
	# Старый складской погрузчик: корпус, кабина, мачта, вилы и отдельные колёса.
	var p := Vector3(-3.55, 0.0, 2.25)
	var yellow := _mat(Color(0.48, 0.34, 0.12), 0.78, 0.12, 16.0)
	var seat_mat := _mat(Color(0.075, 0.065, 0.052), 0.9, 0.0, 24.0)
	_box("ForkliftLowerChassis", p + Vector3(0, 0.52, 0), Vector3(1.42, 0.42, 2.0), yellow, true)
	_box("ForkliftRearCounterweight", p + Vector3(0, 0.72, 0.72), Vector3(1.32, 0.72, 0.70), steel)
	_box("ForkliftEngineCover", p + Vector3(0, 0.92, 0.68), Vector3(1.16, 0.24, 0.58), yellow)
	_box("ForkliftFootwell", p + Vector3(0, 0.84, -0.18), Vector3(1.05, 0.10, 0.68), rubber)
	_box("ForkliftSeatBase", p + Vector3(0, 1.05, 0.30), Vector3(0.42, 0.18, 0.40), steel)
	_box("ForkliftSeatCushion", p + Vector3(0, 1.22, 0.30), Vector3(0.48, 0.16, 0.44), seat_mat)
	_box("ForkliftSeatBack", p + Vector3(0, 1.48, 0.50), Vector3(0.48, 0.48, 0.14), seat_mat, false, Vector3(-0.12, 0, 0))
	_cyl("ForkliftSteeringColumn", p + Vector3(0, 1.22, -0.30), 0.035, 0.48, steel, Vector3(-0.30, 0, 0))
	_cyl("ForkliftSteeringWheel", p + Vector3(0, 1.45, -0.42), 0.22, 0.035, rubber, Vector3(PI / 2, 0, 0))
	# Protective overhead cage and crossbars.
	for x in [-0.58, 0.58]:
		for z in [-0.55, 0.58]:
			_box("ForkliftGuardPost", p + Vector3(x, 2.05, z), Vector3(0.075, 1.65, 0.075), steel)
	for y in [2.78, 2.92]:
		_box("ForkliftRoofGuard", p + Vector3(0, y, 0.02), Vector3(1.42, 0.09, 1.42), steel)
	for x in [-0.47, 0.47]:
		_box("ForkliftRoofCrossbar", p + Vector3(x, 2.88, 0.02), Vector3(0.07, 0.08, 1.42), rust)
	# Front mast, hydraulic cylinders and raised fork carriage.
	for x in [-0.49, 0.49]:
		_box("ForkliftMastRail", p + Vector3(x, 1.65, -0.94), Vector3(0.12, 2.75, 0.16), steel)
		_cyl("ForkliftHydraulicCylinder", p + Vector3(x * 0.72, 1.75, -0.78), 0.055, 2.0, rust)
	_box("ForkliftCarriage", p + Vector3(0, 1.08, -1.02), Vector3(1.18, 0.72, 0.18), steel)
	for x in [-0.39, 0.39]:
		_box("ForkliftFork", p + Vector3(x, 0.48, -1.72), Vector3(0.16, 0.12, 1.48), steel)
		_box("ForkHeel", p + Vector3(x, 0.62, -1.02), Vector3(0.16, 0.34, 0.16), steel)
	# Solid rubber tyres with separate hubs and bolts.
	for x in [-0.76, 0.76]:
		for z in [-0.62, 0.66]:
			_cyl("ForkliftTyre", p + Vector3(x, 0.39, z), 0.34 if z < 0 else 0.30, 0.20, rubber, Vector3(0, 0, PI / 2))
			_cyl("ForkliftWheelHub", p + Vector3(x * 1.01, 0.39, z), 0.16, 0.22, steel, Vector3(0, 0, PI / 2))
			for bolt in range(6):
				var angle := float(bolt) * TAU / 6.0
				_cyl("WheelLug", p + Vector3(x * 1.02, 0.39 + cos(angle) * 0.105, z + sin(angle) * 0.105), 0.025, 0.035, rust, Vector3(0, 0, PI / 2))
	# Rear lights, headlamps, warning plate and a small operator step.
	for x in [-0.48, 0.48]:
		_box("ForkliftHeadlamp", p + Vector3(x, 1.08, -0.92), Vector3(0.18, 0.14, 0.08), paper)
		_box("ForkliftRearLamp", p + Vector3(x, 0.94, 1.08), Vector3(0.16, 0.12, 0.06), rust)
	_box("ForkliftSideStep", p + Vector3(x * 0.98, 0.50, -0.05), Vector3(0.24, 0.07, 0.38), steel)
	_box("ForkliftWarningPlate", p + Vector3(0, 1.00, 1.09), Vector3(0.46, 0.20, 0.035), yellow)
	var plate := Label3D.new()
	plate.text = "ЭП-103"
	plate.position = p + Vector3(0, 1.02, 1.12)
	plate.font_size = 28
	plate.modulate = Color(0.10, 0.10, 0.08)
	add_child(plate)

func _barrel(p: Vector3, barrel_mat: Material) -> void:
	_cyl("IndustrialDrum", p + Vector3(0, 0.58, 0), 0.39, 1.16, barrel_mat)
	for y in [0.18, 0.52, 0.90]:
		_cyl("DrumRim", p + Vector3(0, y, 0), 0.405, 0.055, steel)
	_cyl("DrumTop", p + Vector3(0, 1.17, 0), 0.38, 0.035, steel)
	_cyl("DrumCap", p + Vector3(0.14, 1.20, 0.05), 0.07, 0.035, rust)
	_cyl("DrumPlug", p + Vector3(-0.14, 1.20, -0.05), 0.045, 0.035, rubber)

func _build_drums() -> void:
	for i in range(8):
		var p := Vector3(-8.5 + float(i % 4) * 1.05, 0.0, -0.8 + float(i / 4) * 1.35)
		_barrel(p, green if i % 2 == 0 else rust)
	for i in range(4):
		_barrel(Vector3(6.1 + (i % 2) * 0.85, 0.0, 5.8 + (i / 2) * 0.9), rust)

func _build_lighting() -> void:
	for x in [-6.8, -2.3, 2.3, 6.8]:
		for z in [-5.8, 0.0, 5.6]:
			_cyl("LampCable", Vector3(x, 6.02, z), 0.025, 0.52, rubber)
			_cyl("LampCanopy", Vector3(x, 5.73, z), 0.18, 0.11, steel)
			_cyl("FactoryLampShade", Vector3(x, 5.55, z), 0.42, 0.22, rust)
			_cyl("LampBulb", Vector3(x, 5.42, z), 0.20, 0.035, paper)
	for p in [Vector3(-5.5, 5.2, -4.8), Vector3(5.5, 5.2, -4.8), Vector3(0, 5.2, 3.0), Vector3(0, 5.2, -7.0)]:
		var light := OmniLight3D.new()
		light.position = p
		light.light_color = Color(1.0, 0.68, 0.40)
		light.light_energy = 0.85
		light.omni_range = 7.0
		add_child(light)
	var cold_fill := OmniLight3D.new()
	cold_fill.position = Vector3(0, 4.8, -7.5)
	cold_fill.light_color = Color(0.54, 0.67, 0.78)
	cold_fill.light_energy = 0.42
	cold_fill.omni_range = 10.0
	add_child(cold_fill)

func _build_office_corner() -> void:
	_box("NoticeBoardFrame", Vector3(10.62, 2.8, 2.2), Vector3(0.12, 1.25, 2.4), rust)
	_box("NoticeBoard", Vector3(10.53, 2.8, 2.2), Vector3(0.05, 1.10, 2.2), wood)
	for i in range(5):
		_box("PinnedNotice", Vector3(10.48, 2.5 + (i % 2) * 0.42, 1.45 + i * 0.31), Vector3(0.025, 0.25, 0.22), paper, false, Vector3(0, 0, (i - 2) * 0.06))
	_box("WarehouseDeskTop", Vector3(9.25, 0.95, -6.4), Vector3(2.0, 0.13, 1.0), wood)
	for x in [8.5, 10.0]:
		for z in [-6.75, -6.05]:
			_box("WarehouseDeskLeg", Vector3(x, 0.45, z), Vector3(0.10, 0.9, 0.10), steel)
	_box("LedgerBook", Vector3(8.95, 1.04, -6.35), Vector3(0.52, 0.08, 0.38), green, false, Vector3(0, 0.08, -0.04))
	_box("DeskPaper", Vector3(9.55, 1.04, -6.25), Vector3(0.48, 0.025, 0.34), paper, false, Vector3(0, 0.0, 0.08))
	var sign := Label3D.new()
	sign.text = "СКЛАД  /  СЕКТОР Б"
	sign.position = Vector3(0, 5.0, -8.55)
	sign.font_size = 48
	sign.modulate = Color(0.72, 0.60, 0.42)
	add_child(sign)


func _build_post_soviet_details() -> void:
	# Складская бытовая и производственная среда середины 1990-х.
	var faded_poster := _mat(Color(0.48, 0.43, 0.31), 0.98, 0.0, 30.0)
	var enamel := _mat(Color(0.23, 0.30, 0.25), 0.72, 0.12, 20.0)
	# Старый огнетушитель с шлангом, рычагом, манометром и табличкой.
	_cyl("FireExtinguisherBody", Vector3(-9.85, 0.72, 4.2), 0.16, 0.95, rust)
	_cyl("ExtinguisherNeck", Vector3(-9.85, 1.22, 4.2), 0.075, 0.12, steel)
	_box("ExtinguisherHandle", Vector3(-9.85, 1.31, 4.2), Vector3(0.24, 0.055, 0.10), steel)
	_cyl("ExtinguisherGauge", Vector3(-9.85, 1.27, 4.08), 0.07, 0.035, paper, Vector3(PI / 2, 0, 0))
	_cyl("ExtinguisherHose", Vector3(-9.65, 0.95, 4.12), 0.025, 0.52, rubber, Vector3(0, 0, 0.4))
	var extinguisher_tag := Label3D.new()
	extinguisher_tag.text = "ОУ-5"
	extinguisher_tag.position = Vector3(-9.84, 0.82, 4.035)
	extinguisher_tag.font_size = 20
	extinguisher_tag.modulate = Color(0.88, 0.77, 0.58)
	add_child(extinguisher_tag)
	# Пожелтевший календарь за ноябрь 1996-го и заводские памятки.
	_box("CalendarFrame", Vector3(10.60, 3.25, -1.1), Vector3(0.12, 1.22, 0.92), rust)
	_box("CalendarPaper", Vector3(10.51, 3.25, -1.1), Vector3(0.045, 1.08, 0.78), paper)
	var calendar := Label3D.new()
	calendar.text = "НОЯБРЬ\n1996\nПН ВТ СР ЧТ ПТ"
	calendar.position = Vector3(10.47, 3.25, -1.1)
	calendar.rotation.y = PI / 2
	calendar.font_size = 23
	calendar.modulate = Color(0.24, 0.20, 0.15)
	add_child(calendar)
	_box("SafetyPosterFrame", Vector3(10.60, 2.0, 1.0), Vector3(0.10, 1.10, 1.55), rust)
	_box("SafetyPoster", Vector3(10.52, 2.0, 1.0), Vector3(0.035, 0.98, 1.42), faded_poster)
	var poster := Label3D.new()
	poster.text = "БЕРЕГИ\nИНСТРУМЕНТ\nИ ТЕХНИКУ"
	poster.position = Vector3(10.48, 2.0, 1.0)
	poster.rotation.y = PI / 2
	poster.font_size = 24
	poster.modulate = Color(0.80, 0.70, 0.48)
	add_child(poster)
	# Старая настенная телефонная коробка и толстый витой провод.
	_box("WallPhoneBackplate", Vector3(-10.52, 2.0, 2.6), Vector3(0.12, 0.72, 0.42), enamel)
	_box("WallPhoneBody", Vector3(-10.42, 2.0, 2.6), Vector3(0.16, 0.48, 0.30), rubber)
	_cyl("WallPhoneDial", Vector3(-10.31, 2.0, 2.6), 0.13, 0.035, steel, Vector3(0, 0, PI / 2))
	_cyl("WallPhoneBell", Vector3(-10.40, 2.28, 2.6), 0.09, 0.08, rust)
	for i in range(7):
		_cyl("PhoneCordLoop", Vector3(-10.28, 1.77 - i * 0.055, 2.78), 0.035, 0.025, rubber, Vector3(PI / 2, 0, 0))
	# Wooden bench, thermos, enamel mug and work gloves in the corner.
	_box("BreakBenchSeat", Vector3(8.6, 0.52, 3.9), Vector3(1.65, 0.12, 0.48), wood)
	for x in [7.95, 9.25]:
		_box("BreakBenchLeg", Vector3(x, 0.25, 3.9), Vector3(0.10, 0.50, 0.10), steel)
	_cyl("OldThermos", Vector3(8.12, 0.91, 3.85), 0.095, 0.52, enamel)
	_cyl("ThermosCap", Vector3(8.12, 1.19, 3.85), 0.10, 0.08, rust)
	_cyl("EnamelMug", Vector3(8.48, 0.72, 3.85), 0.09, 0.16, paper)
	_box("WorkGloveLeft", Vector3(8.95, 0.60, 3.84), Vector3(0.22, 0.06, 0.12), faded_green, false, Vector3(0, 0, 0.12))
	_box("WorkGloveRight", Vector3(9.08, 0.61, 3.92), Vector3(0.22, 0.06, 0.12), faded_green, false, Vector3(0, 0, -0.16))
	# Handwritten shipping marks and faded stencil codes on a few visible crates.
	for i in range(5):
		var x := -5.0 + i * 2.2
		var stamp := Label3D.new()
		stamp.text = ["ГРУЗ 184", "НЕ КАНТОВАТЬ", "ЦЕХ № 2", "1994 г.", "ОСТОРОЖНО"][i]
		stamp.position = Vector3(x, 1.15, -3.94)
		stamp.font_size = 17
		stamp.modulate = Color(0.75, 0.66, 0.48)
		add_child(stamp)
	# Floor safety lane, worn paint and old loading-zone numbering.
	_box("LoadingLaneYellow", Vector3(0, 0.028, 1.0), Vector3(0.12, 0.018, 12.5), _mat(Color(0.48, 0.34, 0.12), 0.98, 0.0, 12.0))
	_box("LoadingLaneWhite", Vector3(1.15, 0.029, 1.0), Vector3(0.07, 0.018, 12.5), paper)
	var sector := Label3D.new()
	sector.text = "ЗОНА ПОГРУЗКИ  /  № 2"
	sector.position = Vector3(-2.4, 0.04, 6.9)
	sector.font_size = 30
	sector.modulate = Color(0.48, 0.38, 0.22)
	sector.rotation.x = -PI / 2
	add_child(sector)

func _build_evidence() -> void:
	var p := Vector3(0.0, 0.95, -2.0)
	_crate(p + Vector3(0, -0.45, 0), Vector3(1.35, 0.90, 0.95), wood, steel)
	_box("EvidenceEnvelope", p + Vector3(0, 0.48, 0), Vector3(0.52, 0.035, 0.36), paper, false, Vector3(0, 0.08, 0))
	_box("DeliverySlip", p + Vector3(0.18, 0.505, -0.12), Vector3(0.35, 0.018, 0.25), paper, false, Vector3(0, -0.12, 0))
	var lamp := OmniLight3D.new()
	lamp.position = p + Vector3(0, 1.7, 0)
	lamp.light_color = Color(1.0, 0.67, 0.34)
	lamp.light_energy = 0.38
	lamp.omni_range = 3.4
	add_child(lamp)
