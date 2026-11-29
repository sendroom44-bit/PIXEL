extends Node3D

# Пятый игровой участок: старый элеватор, корпус 2.
# Геометрия создаётся из отдельных элементов, чтобы сцена оставалась лёгкой для Web.

var concrete: StandardMaterial3D
var plaster: StandardMaterial3D
var brick: StandardMaterial3D
var rust: StandardMaterial3D
var steel: StandardMaterial3D
var dark_steel: StandardMaterial3D
var wood: StandardMaterial3D
var paper: StandardMaterial3D
var glass: StandardMaterial3D
var faded_green: StandardMaterial3D
var grain: StandardMaterial3D

func _ready() -> void:
	_make_materials()
	_build_ground_and_shell()
	_build_silos_and_conveyor()
	_build_interior_machinery()
	_build_weighbridge_office()
	_build_period_props()
	_build_lighting()

func _make_materials() -> void:
	concrete = _mat(Color(0.31,0.30,0.27),0.98)
	plaster = _mat(Color(0.49,0.45,0.36),0.96)
	brick = _mat(Color(0.30,0.16,0.12),0.94)
	rust = _mat(Color(0.30,0.16,0.09),0.82)
	steel = _mat(Color(0.36,0.38,0.36),0.52,0.48)
	dark_steel = _mat(Color(0.10,0.12,0.12),0.65,0.25)
	wood = _mat(Color(0.25,0.16,0.09),0.95)
	paper = _mat(Color(0.68,0.62,0.48),0.98)
	glass = _mat(Color(0.09,0.15,0.17),0.2,0.12)
	faded_green = _mat(Color(0.22,0.29,0.24),0.84)
	grain = _mat(Color(0.42,0.34,0.22),1.0)

func _mat(color: Color, rough: float, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	return m

func _build_ground_and_shell() -> void:
	_box("ConcreteFloor",Vector3(0,-0.18,0),Vector3(25,0.36,19),concrete,true)
	_box("RearWall",Vector3(0,4.2,-9.45),Vector3(25,8.4,0.35),brick,true)
	_box("LeftWall",Vector3(-12.35,4.2,0),Vector3(0.35,8.4,19),brick,true)
	_box("RightWall",Vector3(12.35,4.2,0),Vector3(0.35,8.4,19),brick,true)
	_box("FrontLeftPier",Vector3(-9.4,4.2,9.45),Vector3(5.9,8.4,0.35),brick,true)
	_box("FrontRightPier",Vector3(9.4,4.2,9.45),Vector3(5.9,8.4,0.35),brick,true)
	_box("FrontLintel",Vector3(0,7.8,9.45),Vector3(12.8,1.2,0.35),brick,true)
	_box("Roof",Vector3(0,8.45,0),Vector3(25,0.28,19),dark_steel,true)
	for x in [-11.9,-8.0,-4.0,0.0,4.0,8.0,11.9]:
		_box("StructuralColumn",Vector3(x,4.0,-1.0),Vector3(0.34,8.0,0.34),steel,true)
	for x in [-10.0,-5.0,0.0,5.0,10.0]:
		_box("RoofTrussBeam",Vector3(x,8.15,-0.5),Vector3(0.12,0.16,17.0),rust)
	for z in [-8.8,-5.0,-1.0,3.0,7.0]:
		_box("FloorExpansionJoint",Vector3(0,0.012,z),Vector3(24,0.025,0.045),dark_steel)
	# Пятна, потёртости и старые ремонтные заплаты на полу.
	for i in range(24):
		var x := -10.5 + float((i*7)%21)
		var z := -7.5 + float((i*11)%15)
		var stain := _cyl("OilAndDustPatch",Vector3(x,0.018,z),0.22+float(i%4)*0.10,0.018,grain)
		stain.scale.z = 0.45

func _build_silos_and_conveyor() -> void:
	for i in range(4):
		var x := -8.5 + i*5.7
		_cyl("GrainSilo",Vector3(x,5.6,-14.0),2.25,11.2,steel)
		_cyl("SiloRoof",Vector3(x,11.25,-14.0),2.28,0.65,rust)
		_cyl("SiloFoot",Vector3(x,0.3,-14.0),2.28,0.6,dark_steel)
		for y in [2.0,4.0,6.0,8.0]:
			_ring("SiloRib",Vector3(x,y,-14.0),2.28,0.08,rust)
		_box("SiloInspectionDoor",Vector3(x,1.2,-11.72),Vector3(0.62,1.25,0.10),dark_steel)
		_box("SiloWarningPlate",Vector3(x,3.0,-11.70),Vector3(0.75,0.38,0.06),faded_green)
	# Закрытый кожух транспортёра под потолком и опорные фермы.
	_box("EnclosedGrainConveyor",Vector3(0,6.8,-4.0),Vector3(19.0,0.72,1.1),faded_green)
	for x in range(-9,10,3):
		_box("ConveyorSupport",Vector3(float(x),5.8,-4.0),Vector3(0.12,2.0,0.12),rust)
	for x in [-8.5,8.5]:
		_box("ConveyorAccessPlatform",Vector3(x,5.4,-4.0),Vector3(2.0,0.12,2.0),steel)
		for z in [-4.8,-3.2]:
			_box("PlatformRail",Vector3(x,6.0,z),Vector3(2.0,0.08,0.08),rust)
	# Вертикальные трубы аспирации и циклонный фильтр.
	for x in [-10.0,10.0]:
		_cyl("DustExtractionPipe",Vector3(x,4.5,-1.5),0.22,8.5,steel)
		_box("PipeBracket",Vector3(x,2.0,-1.5),Vector3(0.7,0.12,0.5),rust)
	_cyl("CycloneBody",Vector3(10.0,6.4,-1.5),0.85,2.2,faded_green)
	_cyl("CycloneCone",Vector3(10.0,4.8,-1.5),0.72,1.2,rust)

func _build_interior_machinery() -> void:
	# Низкий конвейер с роликами, рамой и старым приводом.
	for x in [-5.0,5.0]:
		_box("BeltFrameSide",Vector3(x,1.05,-1.0),Vector3(0.16,0.22,10.5),dark_steel)
		_box("BeltLeg",Vector3(x,0.52,-1.0),Vector3(0.14,1.0,0.14),rust)
	_box("ConveyorBelt",Vector3(0,1.13,-1.0),Vector3(10.0,0.12,10.5),dark_steel)
	for z in range(-6,5):
		_cyl("ConveyorRoller",Vector3(0,1.22,float(z)),0.10,9.8,steel,Vector3(0,0,PI/2))
	# Зерновые мешки, деревянные поддоны и следы недавней работы.
	for i in range(9):
		var x := -8.0 + float(i%3)*1.0
		var z := 2.0 + float(i/3)*1.0
		_box("OldPallet",Vector3(x,0.12,z),Vector3(0.92,0.20,0.92),wood)
		_box("SackBottom",Vector3(x,0.55,z),Vector3(0.72,0.62,0.62),grain)
		_box("SackTop",Vector3(x+0.08,0.98,z-0.02),Vector3(0.68,0.32,0.58),paper)
	for i in range(5):
		_cyl("GrainDustBarrel",Vector3(8.0,0.62,2.0+i*1.0),0.38,1.2,faded_green)
		_ring("BarrelRim",Vector3(8.0,1.15,2.0+i*1.0),0.39,0.06,rust)
	# Редуктор и электромотор на отдельной станине.
	_box("DriveMotorBase",Vector3(-7.5,0.35,-5.5),Vector3(2.3,0.3,1.6),steel)
	_box("DriveMotor",Vector3(-7.5,1.15,-5.5),Vector3(1.55,1.2,1.1),faded_green)
	_cyl("MotorFanCover",Vector3(-7.5,1.15,-4.88),0.43,0.15,dark_steel,Vector3(PI/2,0,0))
	for i in range(10):
		var a := TAU*float(i)/10.0
		_box("MotorVent",Vector3(-7.5+cos(a)*0.31,1.15+sin(a)*0.31,-4.78),Vector3(0.04,0.22,0.035),steel)

func _build_weighbridge_office() -> void:
	# Конторка весовой: приподнятое окно, деревянный стол, журнал и шкаф.
	_box("WeighOfficeBack",Vector3(7.5,2.1,-7.2),Vector3(8.5,4.2,0.22),plaster,true)
	_box("WeighOfficeLeft",Vector3(3.35,2.1,-5.1),Vector3(0.22,4.2,4.0),plaster,true)
	_box("WeighOfficeRight",Vector3(11.65,2.1,-5.1),Vector3(0.22,4.2,4.0),plaster,true)
	_box("WeighWindowGlass",Vector3(7.5,2.65,-7.05),Vector3(3.8,1.2,0.045),glass)
	_box("WindowMullion",Vector3(7.5,2.65,-7.0),Vector3(0.08,1.2,0.08),rust)
	_box("WeighCounter",Vector3(7.5,1.0,-5.3),Vector3(4.5,0.18,0.85),wood)
	_box("LedgerBook",Vector3(5.8,1.14,-5.35),Vector3(1.1,0.12,0.72),paper)
	_box("LedgerCover",Vector3(5.8,1.22,-5.35),Vector3(1.14,0.04,0.75),faded_green)
	_box("DeskLampBase",Vector3(9.1,1.15,-5.35),Vector3(0.32,0.07,0.32),steel)
	_cyl("DeskLampStem",Vector3(9.1,1.48,-5.35),0.035,0.62,rust)
	_box("DeskLampShade",Vector3(9.1,1.82,-5.35),Vector3(0.42,0.18,0.34),faded_green)
	_box("WeighScaleCabinet",Vector3(4.2,1.0,-4.3),Vector3(1.0,1.8,0.75),dark_steel)
	_box("ScaleDial",Vector3(4.2,2.05,-3.9),Vector3(0.68,0.58,0.08),paper)
	_box("DialNeedle",Vector3(4.2,2.05,-3.84),Vector3(0.025,0.32,0.025),rust,false,Vector3(0,0,0.22))
	_label("ВЕСОВАЯ  /  ЖУРНАЛ",Vector3(7.5,3.55,-7.0),24,Color(0.24,0.19,0.13))
	# Desk and drawer area for the final paper clue.
	_box("DispatcherDesk",Vector3(-7.0,0.95,-5.4),Vector3(3.3,0.16,1.35),wood)
	for x in [-8.2,-5.8]:
		for z in [-5.85,-4.95]:
			_box("DispatcherDeskLeg",Vector3(x,0.45,z),Vector3(0.12,0.9,0.12),dark_steel)
	_box("DispatcherDrawer",Vector3(-7.0,0.58,-4.72),Vector3(2.8,0.35,0.28),faded_green)
	_box("DispatchAct",Vector3(-7.0,1.08,-5.42),Vector3(1.1,0.025,0.78),paper)
	_box("CarbonCopy",Vector3(-6.82,1.10,-5.34),Vector3(1.0,0.018,0.68),paper)
	_box("Pencil",Vector3(-6.3,1.14,-5.0),Vector3(0.48,0.025,0.025),rust,false,Vector3(0,0,0.12))
	_box("DeskInTray",Vector3(-8.0,1.16,-5.2),Vector3(0.42,0.08,0.32),faded_green)
	_label("ДИСПЕТЧЕР",Vector3(-7.0,2.85,-6.2),22,Color(0.24,0.19,0.13))

func _build_period_props() -> void:
	# Доска сменных заданий, советские таблички и календарь ноября 1996 года.
	_box("ShiftBoardFrame",Vector3(-11.9,3.0,3.0),Vector3(0.12,1.8,3.2),rust)
	_box("ShiftBoard",Vector3(-11.8,3.0,3.0),Vector3(0.06,1.62,3.0),wood)
	for i in range(5):
		_box("ShiftNotice",Vector3(-11.72,2.48+float(i%3)*0.38,1.9+float(i)*0.43),Vector3(0.035,0.25,0.34),paper)
	_box("CalendarBoard",Vector3(11.8,3.3,3.5),Vector3(0.08,1.2,1.0),rust)
	_box("CalendarPaper",Vector3(11.74,3.3,3.5),Vector3(0.025,1.05,0.85),paper)
	_label("НОЯБРЬ 1996",Vector3(11.7,3.3,3.5),18,Color(0.18,0.15,0.12),Vector3(0,PI/2,0))
	_box("FireSafetyPoster",Vector3(11.8,2.1,-2.0),Vector3(0.08,1.0,1.3),faded_green)
	_label("ПОЖАРНЫЙ\nПОСТ",Vector3(11.7,2.1,-2.0),16,Color(0.82,0.75,0.57),Vector3(0,PI/2,0))
	_cyl("OldWallFan",Vector3(0,7.7,8.9),0.72,0.18,steel,Vector3(PI/2,0,0))
	for x in [-9.0,-3.0,3.0,9.0]:
		_cyl("FluorescentHousing",Vector3(x,8.1,0),0.10,3.0,paper,Vector3(0,0,PI/2))
	for i in range(7):
		_box("CableTray",Vector3(-10.0+i*3.3,7.8,5.5),Vector3(0.08,0.08,6.0),rust)

func _build_lighting() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.07,0.075,0.07)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48,0.46,0.40)
	env.ambient_light_energy = 0.52
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env_node.environment = env
	add_child(env_node)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-34,-22,0)
	sun.light_color = Color(0.72,0.76,0.80)
	sun.light_energy = 0.26
	sun.shadow_enabled = true
	add_child(sun)
	for p in [Vector3(0,6.9,3.0),Vector3(-8,5.0,-2.0),Vector3(8,4.8,-2.0)]:
		var lamp := OmniLight3D.new()
		lamp.position = p
		lamp.light_color = Color(1.0,0.76,0.48)
		lamp.light_energy = 0.62
		lamp.omni_range = 8.0
		add_child(lamp)

func _box(n: String, p: Vector3, s: Vector3, m: Material, collision: bool = false, rot: Vector3 = Vector3.ZERO) -> void:
	if collision:
		var body := StaticBody3D.new()
		body.name = n
		body.position = p
		add_child(body)
		var mesh := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = s
		mesh.mesh = bm
		mesh.material_override = m
		body.add_child(mesh)
		var shape := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = s
		shape.shape = bs
		body.add_child(shape)
	else:
		var mesh := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = s
		mesh.mesh = bm
		mesh.position = p
		mesh.rotation = rot
		mesh.material_override = m
		add_child(mesh)

func _cyl(n: String, p: Vector3, radius: float, height: float, m: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.name = n
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 24
	mesh.mesh = cm
	mesh.position = p
	mesh.rotation = rot
	mesh.material_override = m
	add_child(mesh)
	return mesh

func _ring(n: String, p: Vector3, radius: float, thickness: float, m: Material) -> void:
	var mesh := MeshInstance3D.new()
	mesh.name = n
	var torus := TorusMesh.new()
	torus.inner_radius = radius-thickness
	torus.outer_radius = radius+thickness
	mesh.mesh = torus
	mesh.position = p
	mesh.material_override = m
	add_child(mesh)

func _label(t: String, p: Vector3, size: int, color: Color, rot: Vector3 = Vector3.ZERO) -> void:
	var label := Label3D.new()
	label.text = t
	label.position = p
	label.rotation = rot
	label.font_size = size
	label.modulate = color
	label.pixel_size = 0.006
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	add_child(label)
