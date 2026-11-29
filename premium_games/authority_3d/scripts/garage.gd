extends Node3D

var concrete: StandardMaterial3D
var dark_concrete: StandardMaterial3D
var brick: StandardMaterial3D
var enamel: StandardMaterial3D
var rust: StandardMaterial3D
var steel: StandardMaterial3D
var wood: StandardMaterial3D
var rubber: StandardMaterial3D
var paper: StandardMaterial3D
var oil: StandardMaterial3D

func _ready() -> void:
	_build_materials()
	_build_shell()
	_build_pit_and_floor()
	_build_lift()
	_build_workbench()
	_build_tool_wall()
	_build_shelves()
	_build_engine_parts()
	_build_tires_and_drums()
	_build_car()
	_build_electrics()
	_build_period_details()
	_build_evidence()

func _mat(c: Color, rough: float, metal: float = 0.0, freq: float = 18.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n.frequency = freq
	n.fractal_octaves = 3
	var t := NoiseTexture2D.new()
	t.noise = n
	t.width = 256
	t.height = 256
	t.seamless = true
	m.albedo_texture = t
	return m

func _build_materials() -> void:
	concrete = _mat(Color(0.30, 0.30, 0.27), 0.98, 0.0, 22.0)
	dark_concrete = _mat(Color(0.09, 0.095, 0.09), 0.99, 0.0, 27.0)
	brick = _mat(Color(0.27, 0.18, 0.14), 0.98, 0.0, 14.0)
	enamel = _mat(Color(0.20, 0.28, 0.22), 0.82, 0.08, 19.0)
	rust = _mat(Color(0.31, 0.14, 0.08), 0.86, 0.28, 18.0)
	steel = _mat(Color(0.14, 0.16, 0.16), 0.55, 0.65, 26.0)
	wood = _mat(Color(0.32, 0.23, 0.14), 0.94, 0.0, 10.0)
	rubber = _mat(Color(0.035, 0.04, 0.04), 0.98, 0.0, 30.0)
	paper = _mat(Color(0.64, 0.58, 0.45), 0.98, 0.0, 32.0)
	oil = _mat(Color(0.045, 0.055, 0.05), 0.24, 0.15, 22.0)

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

func _label(value: String, p: Vector3, size: int, color: Color, rot: Vector3 = Vector3.ZERO) -> void:
	var l := Label3D.new()
	l.text = value
	l.position = p
	l.rotation = rot
	l.font_size = size
	l.modulate = color
	l.outline_size = 6
	l.outline_modulate = Color(0.035, 0.035, 0.03)
	add_child(l)

func _build_shell() -> void:
	_box("GarageFloor", Vector3(0, -0.22, 0), Vector3(18, 0.44, 16), concrete, true)
	_box("RearWall", Vector3(0, 2.6, -7.85), Vector3(18, 5.2, 0.35), brick, true)
	_box("LeftWall", Vector3(-8.85, 2.6, 0), Vector3(0.3, 5.2, 16), brick, true)
	_box("RightWall", Vector3(8.85, 2.6, 0), Vector3(0.3, 5.2, 16), concrete, true)
	_box("FrontWallLeft", Vector3(-6.8, 2.6, 7.85), Vector3(4.0, 5.2, 0.35), brick, true)
	_box("FrontWallRight", Vector3(6.8, 2.6, 7.85), Vector3(4.0, 5.2, 0.35), brick, true)
	_box("FrontLintel", Vector3(0, 4.95, 7.85), Vector3(9.8, 0.5, 0.35), brick, true)
	_box("Roof", Vector3(0, 5.25, 0), Vector3(18, 0.3, 16), dark_concrete, true)
	for z in [-6.8, -3.4, 0.0, 3.4, 6.8]:
		_box("RoofSteelBeam", Vector3(0, 4.98, z), Vector3(17.4, 0.16, 0.18), steel)
	for x in [-8.2, 8.2]:
		for z in [-6.8, -2.2, 2.2, 6.8]:
			_box("GarageSupportColumn", Vector3(x, 2.55, z), Vector3(0.22, 5.0, 0.22), steel)
	_box("GarageDoorLeaf", Vector3(0, 2.55, 7.57), Vector3(9.5, 4.75, 0.10), enamel)
	for y in range(24):
		_box("GarageDoorSlat", Vector3(0, 0.25 + y * 0.19, 7.49), Vector3(9.35, 0.035, 0.045), steel)
	for x in [-4.9, 4.9]:
		_box("GarageDoorGuide", Vector3(x, 2.55, 7.38), Vector3(0.14, 5.0, 0.22), rust)
	for x in [-7.2, 7.2]:
		_box("HighWindowFrame", Vector3(x, 4.0, -7.63), Vector3(1.6, 1.1, 0.08), steel)
		_box("HighWindowGlass", Vector3(x, 4.0, -7.57), Vector3(1.42, 0.92, 0.025), paper)
		_box("HighWindowCross", Vector3(x, 4.0, -7.51), Vector3(1.42, 0.045, 0.04), rust)

func _build_pit_and_floor() -> void:
	_box("InspectionPitDark", Vector3(0, -0.02, -1.2), Vector3(1.45, 0.12, 6.0), dark_concrete)
	for x in [-0.82, 0.82]:
		_box("InspectionPitLip", Vector3(x, 0.08, -1.2), Vector3(0.12, 0.12, 6.2), steel)
	for z in [-3.6, 1.2]:
		_box("PitEndWall", Vector3(0, 0.10, z), Vector3(1.55, 0.25, 0.12), concrete)
	for x in [-0.52, 0.52]:
		_box("PitLadderRail", Vector3(x, 0.34, -3.5), Vector3(0.055, 0.65, 0.055), rust)
	for y in [0.15, 0.32, 0.49]:
		_box("PitLadderStep", Vector3(0, y, -3.5), Vector3(1.0, 0.045, 0.06), steel)
	for i in range(16):
		var x := -8.0 + float((i * 7) % 16)
		var z := -6.5 + float((i * 11) % 13)
		var patch := _cyl("GreaseStain", Vector3(x, 0.02, z), 0.25 + float(i % 3) * 0.12, 0.012, oil)
		patch.scale.z = 0.42
	for x in [-7.0, 7.0]:
		_box("YellowFloorLine", Vector3(x, 0.028, 0), Vector3(0.08, 0.018, 14.8), rust)

func _build_lift() -> void:
	for x in [-2.7, 2.7]:
		_box("LiftColumn", Vector3(x, 1.55, 0.3), Vector3(0.32, 3.1, 0.42), enamel, true)
		_box("LiftArm", Vector3(x * 0.62, 0.75, -0.2), Vector3(1.5, 0.16, 0.28), steel)
		_box("LiftPad", Vector3(x * 0.62, 0.86, -0.2), Vector3(0.48, 0.10, 0.40), rubber)
		for y in [0.35, 0.65, 0.95, 1.25, 1.55, 1.85, 2.15, 2.45]:
			_box("LiftColumnRib", Vector3(x + (0.18 if x < 0 else -0.18), y, 0.3), Vector3(0.05, 0.09, 0.36), rust)
	_box("LiftControlBox", Vector3(-2.45, 1.2, 0.62), Vector3(0.20, 0.52, 0.18), steel)
	for y in [1.08, 1.25, 1.42]:
		_cyl("LiftControlButton", Vector3(-2.32, y, 0.62), 0.045, 0.035, rust, Vector3(0, 0, PI / 2))

func _build_workbench() -> void:
	var p := Vector3(6.0, 0.0, -2.8)
	_box("WorkbenchTop", p + Vector3(0, 1.0, 0), Vector3(3.1, 0.16, 0.95), wood)
	_box("WorkbenchApron", p + Vector3(0, 0.83, 0), Vector3(2.95, 0.20, 0.78), dark_concrete)
	for x in [-1.35, 1.35]:
		for z in [-0.34, 0.34]:
			_box("WorkbenchLeg", p + Vector3(x, 0.42, z), Vector3(0.13, 0.84, 0.13), steel)
	for x in [-0.95, 0.0, 0.95]:
		_box("WorkbenchDrawer", p + Vector3(x, 0.68, 0.42), Vector3(0.78, 0.22, 0.045), enamel)
		_box("WorkbenchDrawerPull", p + Vector3(x, 0.68, 0.47), Vector3(0.18, 0.035, 0.04), rust)
	_box("BenchViceBase", p + Vector3(-1.08, 1.15, -0.20), Vector3(0.38, 0.12, 0.32), steel)
	_box("BenchViceJawA", p + Vector3(-1.08, 1.29, -0.28), Vector3(0.34, 0.14, 0.08), rust)
	_box("BenchViceJawB", p + Vector3(-1.08, 1.29, -0.02), Vector3(0.34, 0.14, 0.08), rust)
	_cyl("ViceScrew", p + Vector3(-1.08, 1.20, 0.0), 0.035, 0.42, steel, Vector3(PI / 2, 0, 0))
	_box("HammerHandle", p + Vector3(0.35, 1.20, -0.12), Vector3(0.055, 0.42, 0.055), wood, false, Vector3(0, 0, 0.25))
	_box("HammerHead", p + Vector3(0.30, 1.43, -0.12), Vector3(0.30, 0.10, 0.12), steel)
	for i in range(4):
		_box("OpenEndedSpanner", p + Vector3(0.25 + i * 0.20, 1.10, 0.22), Vector3(0.055, 0.025, 0.42), steel, false, Vector3(0, 0, i * 0.08))
	_box("OilRag", p + Vector3(0.95, 1.10, -0.18), Vector3(0.40, 0.035, 0.30), rubber, false, Vector3(0, 0, 0.15))
	_box("WorkbenchLampBase", p + Vector3(1.18, 1.12, -0.25), Vector3(0.24, 0.05, 0.22), steel)
	_cyl("WorkbenchLampStem", p + Vector3(1.18, 1.42, -0.25), 0.025, 0.58, rust)
	_box("WorkbenchLampShade", p + Vector3(1.18, 1.70, -0.25), Vector3(0.38, 0.16, 0.30), enamel)
	var light := OmniLight3D.new()
	light.position = p + Vector3(1.18, 1.55, -0.25)
	light.light_color = Color(1.0, 0.72, 0.44)
	light.light_energy = 0.65
	light.omni_range = 3.2
	add_child(light)

func _build_tool_wall() -> void:
	_box("ToolBoardFrame", Vector3(0, 2.65, -7.57), Vector3(5.6, 2.0, 0.12), rust)
	_box("ToolBoard", Vector3(0, 2.65, -7.48), Vector3(5.4, 1.82, 0.05), wood)
	for i in range(12):
		var x := -2.35 + i * 0.42
		_box("ToolHook", Vector3(x, 3.25, -7.40), Vector3(0.035, 0.20, 0.05), steel)
		_box("HangingToolHandle", Vector3(x, 2.86, -7.39), Vector3(0.055, 0.58, 0.06), wood, false, Vector3(0, 0, (i % 3 - 1) * 0.08))
		_box("HangingToolHead", Vector3(x, 3.18, -7.38), Vector3(0.22, 0.09, 0.07), steel)
	_box("ToolBoardLabel", Vector3(0, 3.72, -7.39), Vector3(1.8, 0.22, 0.035), enamel)
	_label("ИНСТРУМЕНТ", Vector3(0, 3.72, -7.35), 22, Color(0.76, 0.68, 0.50))

func _build_shelves() -> void:
	for x in [-7.0, 7.2]:
		for y in [0.25, 1.25, 2.25, 3.25]:
			_box("PartsShelfBoard", Vector3(x, y, -4.6), Vector3(2.0, 0.12, 1.3), wood)
		for z in [-5.2, -4.0]:
			_box("PartsShelfPost", Vector3(x, 1.8, z), Vector3(0.10, 3.6, 0.10), steel)
	for i in range(12):
		var x := -7.7 + float(i % 6) * 0.28
		var y := 0.48 + float(i / 6) * 1.0
		_cyl("SparePartCan", Vector3(x, y, -4.55), 0.11, 0.32, enamel)
	for i in range(5):
		_box("OldCardboardPartsBox", Vector3(6.4 + (i % 2) * 0.48, 0.55 + (i / 2) * 0.52, -4.3), Vector3(0.48, 0.42, 0.52), wood)

func _build_engine_parts() -> void:
	_box("EngineStandBase", Vector3(-5.8, 0.18, 1.0), Vector3(1.5, 0.18, 1.1), steel)
	for x in [-0.55, 0.55]:
		_box("EngineStandLeg", Vector3(-5.8 + x, 0.72, 1.0), Vector3(0.10, 1.0, 0.10), rust)
	_box("EngineBlock", Vector3(-5.8, 1.25, 1.0), Vector3(1.20, 0.75, 0.82), enamel)
	_box("CylinderHead", Vector3(-5.8, 1.70, 1.0), Vector3(1.15, 0.18, 0.76), steel)
	for i in range(4):
		_cyl("SparkPlug", Vector3(-6.18 + i * 0.25, 1.82, 0.78), 0.035, 0.15, paper)
	for x in [-6.15, -5.45]:
		_cyl("EnginePulley", Vector3(x, 1.20, 0.52), 0.22, 0.08, rust, Vector3(PI / 2, 0, 0))
	_box("GearboxHousing", Vector3(-4.8, 0.62, 1.0), Vector3(0.82, 0.55, 0.72), dark_concrete, false, Vector3(0.1, 0.0, 0.15))
	_cyl("GearboxOutputShaft", Vector3(-4.8, 0.65, 0.58), 0.09, 0.48, steel, Vector3(PI / 2, 0, 0))

func _build_tires_and_drums() -> void:
	for i in range(6):
		var x := -7.2 + float(i % 3) * 0.65
		var z := 2.8 + float(i / 3) * 0.70
		_cyl("StackedWorkshopTyre", Vector3(x, 0.30, z), 0.42, 0.18, rubber)
		if i % 2 == 0:
			_cyl("SecondWorkshopTyre", Vector3(x, 0.49, z), 0.40, 0.16, rubber)
	for i in range(3):
		var p := Vector3(6.8 + i * 0.62, 0.0, 2.2)
		_cyl("OilDrum", p + Vector3(0, 0.55, 0), 0.34, 1.10, enamel)
		for y in [0.2, 0.5, 0.9]:
			_cyl("OilDrumRim", p + Vector3(0, y, 0), 0.36, 0.045, rust)

func _build_car() -> void:
	var p := Vector3(0, 1.35, 0.2)
	var body := _mat(Color(0.33, 0.30, 0.22), 0.54, 0.18, 23.0)
	_box("VAZ2106Underbody", p, Vector3(1.65, 0.34, 3.45), dark_concrete)
	_box("VAZ2106Body", p + Vector3(0, 0.30, 0), Vector3(1.78, 0.48, 3.55), body)
	_box("VAZ2106Roof", p + Vector3(0, 0.94, 0.05), Vector3(1.50, 0.14, 1.70), body)
	_box("VAZ2106Cab", p + Vector3(0, 0.67, 0.05), Vector3(1.55, 0.58, 1.78), body)
	var window := StandardMaterial3D.new()
	window.albedo_color = Color(0.12, 0.17, 0.18, 0.55)
	window.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	window.roughness = 0.22
	for x in [-0.79, 0.79]:
		_box("VAZSideWindow", p + Vector3(x, 0.90, 0.05), Vector3(0.035, 0.40, 1.35), window)
	for z in [-1.05, 1.05]:
		for x in [-0.90, 0.90]:
			_cyl("VAZWheel", p + Vector3(x, -0.02, z), 0.34, 0.18, rubber, Vector3(0, 0, PI / 2))
			_cyl("VAZHub", p + Vector3(x * 1.01, -0.02, z), 0.16, 0.20, steel, Vector3(0, 0, PI / 2))
	_box("VAZFrontBumper", p + Vector3(0, 0.05, -1.88), Vector3(1.95, 0.14, 0.13), steel)
	_box("VAZRearBumper", p + Vector3(0, 0.05, 1.88), Vector3(1.95, 0.14, 0.13), steel)
	_box("VAZOpenBonnet", p + Vector3(0, 0.82, -1.42), Vector3(1.55, 0.10, 0.92), body, false, Vector3(0.42, 0, 0))
	_box("VAZEngineBay", p + Vector3(0, 0.48, -1.15), Vector3(1.10, 0.30, 0.85), steel)
	_box("VAZEngineHead", p + Vector3(0, 0.66, -1.16), Vector3(0.74, 0.18, 0.52), enamel)
	for x in [-0.38, 0.38]:
		_cyl("VAZHeadlamp", p + Vector3(x, 0.28, -1.86), 0.13, 0.05, paper, Vector3(PI / 2, 0, 0))
	_box("VAZMissingWheelHub", p + Vector3(0.92, -0.02, -1.05), Vector3(0.10, 0.22, 0.22), rust)

func _build_electrics() -> void:
	_box("DistributionBoard", Vector3(-8.55, 2.5, -2.0), Vector3(0.22, 1.6, 1.45), enamel)
	_box("DistributionDoor", Vector3(-8.40, 2.5, -2.0), Vector3(0.04, 1.42, 1.28), steel)
	for z in [-2.45, -2.0, -1.55]:
		_cyl("OldBreakerSwitch", Vector3(-8.34, 2.3, z), 0.08, 0.04, rust, Vector3(0, 0, PI / 2))
	_box("FuseBoxLabel", Vector3(-8.34, 3.0, -2.0), Vector3(0.035, 0.25, 0.75), paper)
	for x in [-5.5, -1.8, 1.8, 5.5]:
		_cyl("FluorescentTube", Vector3(x, 4.75, 0), 0.055, 2.7, paper, Vector3(0, 0, PI / 2))
		var light := OmniLight3D.new()
		light.position = Vector3(x, 4.5, 0)
		light.light_color = Color(0.77, 0.83, 0.77)
		light.light_energy = 0.58
		light.omni_range = 7.0
		add_child(light)

func _build_period_details() -> void:
	_box("GarageCalendarFrame", Vector3(8.55, 3.3, 1.2), Vector3(0.08, 1.1, 0.85), rust)
	_box("GarageCalendarPaper", Vector3(8.48, 3.3, 1.2), Vector3(0.03, 0.98, 0.72), paper)
	_label("НОЯБРЬ\n1996", Vector3(8.44, 3.3, 1.2), 22, Color(0.20, 0.16, 0.12), Vector3(0, PI / 2, 0))
	_box("WorkshopNoticeBoard", Vector3(8.55, 2.0, -1.1), Vector3(0.08, 0.95, 1.5), wood)
	for i in range(4):
		_box("WorkshopPinnedPaper", Vector3(8.48, 1.7 + (i % 2) * 0.38, -1.55 + i * 0.28), Vector3(0.025, 0.25, 0.22), paper)
	_box("WallTelephone", Vector3(-8.55, 2.2, 2.4), Vector3(0.16, 0.48, 0.32), rubber)
	_cyl("WallPhoneDial", Vector3(-8.43, 2.2, 2.4), 0.12, 0.03, steel, Vector3(0, 0, PI / 2))
	_cyl("CompressorTank", Vector3(-6.7, 0.72, -0.2), 0.42, 1.45, enamel, Vector3(0, 0, PI / 2))
	for x in [-7.1, -6.3]:
		_cyl("CompressorFoot", Vector3(x, 0.18, -0.2), 0.07, 0.34, steel)
	_cyl("CompressorGauge", Vector3(-6.65, 1.2, -0.56), 0.09, 0.04, paper, Vector3(PI / 2, 0, 0))
	_box("WorkshopHeater", Vector3(8.48, 0.75, 4.0), Vector3(0.25, 1.3, 1.55), enamel)
	for i in range(8):
		_box("HeaterRib", Vector3(8.32, 0.22 + i * 0.15, 4.0), Vector3(0.12, 0.10, 1.38), steel)
	_box("WorkshopSign", Vector3(0, 4.3, -7.56), Vector3(2.8, 0.46, 0.06), enamel)
	_label("РЕМОНТНЫЙ БОКС № 6", Vector3(0, 4.3, -7.50), 28, Color(0.76, 0.68, 0.50))

func _build_evidence() -> void:
	var p := Vector3(6.0, 1.13, -2.8)
	_box("CarbonCopySheet", p, Vector3(0.70, 0.025, 0.48), paper, false, Vector3(0, 0.06, 0))
	_box("CarbonPaper", p + Vector3(0.03, -0.018, 0.02), Vector3(0.70, 0.018, 0.48), enamel, false, Vector3(0, 0.06, 0))
	_label("ПУТЕВОЙ ЛИСТ  /  КОПИЯ", p + Vector3(0, 0.035, -0.06), 18, Color(0.16, 0.13, 0.10))
	_label("ЭЛЕВАТОР  •  КОРПУС 2", p + Vector3(0, 0.04, 0.10), 16, Color(0.16, 0.13, 0.10))
	var lamp := OmniLight3D.new()
	lamp.position = p + Vector3(0, 1.8, 0)
	lamp.light_color = Color(1.0, 0.70, 0.40)
	lamp.light_energy = 0.42
	lamp.omni_range = 3.5
	add_child(lamp)
