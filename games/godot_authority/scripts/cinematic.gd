extends Control
class_name AuthorityCutscene

signal finished

var shots: Array = []
var shot_index := 0
var current_shot: Dictionary = {}
var camera_zoom := 1.0
var camera_shift := 0.0
var fade_alpha := 1.0
var flash_left := 0.0
var run_token := 0
var shot_tween: Tween
var subtitle_label: Label
var chapter_label: Label
var skip_button: Button

func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chapter_label = Label.new()
	chapter_label.position = Vector2(54, 34)
	chapter_label.add_theme_font_size_override("font_size", 15)
	chapter_label.add_theme_color_override("font_color", Color("#e5c88f"))
	add_child(chapter_label)
	subtitle_label = Label.new()
	subtitle_label.position = Vector2(90, 405)
	subtitle_label.size = Vector2(780, 76)
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle_label.add_theme_font_size_override("font_size", 21)
	subtitle_label.add_theme_color_override("font_color", Color("#fff4df"))
	add_child(subtitle_label)
	skip_button = Button.new()
	skip_button.text = "Пропустить  »"
	skip_button.position = Vector2(790, 34)
	skip_button.custom_minimum_size = Vector2(120, 38)
	skip_button.pressed.connect(_finish)
	add_child(skip_button)

func play(sequence: Array) -> void:
	shots = sequence.duplicate(true)
	shot_index = 0
	run_token += 1
	visible = true
	_process_shot(run_token)

func _process(delta: float) -> void:
	if visible:
		if flash_left > 0.0:
			flash_left = maxf(0.0, flash_left - delta)
		queue_redraw()

func _process_shot(token: int) -> void:
	if token != run_token or shot_index >= shots.size():
		_finish()
		return
	if shot_tween != null and shot_tween.is_running():
		shot_tween.kill()
	current_shot = shots[shot_index]
	flash_left = 0.16 if bool(current_shot.get("flash", false)) else 0.0
	camera_zoom = 1.0
	camera_shift = 0.0
	chapter_label.text = str(current_shot.get("chapter", "КРИМИНАЛЬНЫЙ АВТОРИТЕТ III"))
	if str(current_shot.get("tone", "")) == "black":
		chapter_label.position = Vector2(180, 185)
		chapter_label.size = Vector2(600, 70)
		chapter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chapter_label.add_theme_font_size_override("font_size", 34)
	else:
		chapter_label.position = Vector2(54, 34)
		chapter_label.size = Vector2(600, 40)
		chapter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		chapter_label.add_theme_font_size_override("font_size", 15)
	subtitle_label.text = str(current_shot.get("subtitle", ""))
	queue_redraw()
	shot_tween = create_tween()
	var tween := shot_tween
	var target_zoom := float(current_shot.get("zoom", 1.08))
	var target_shift := float(current_shot.get("shift", 0.0))
	fade_alpha = 1.0
	tween.set_parallel(true)
	tween.tween_property(self, "camera_zoom", target_zoom, 3.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "camera_shift", target_shift, 3.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "fade_alpha", 0.0, 0.9)
	await get_tree().create_timer(float(current_shot.get("duration", 4.0))).timeout
	if token != run_token or not visible:
		return
	shot_index += 1
	_process_shot(token)

func _finish() -> void:
	if not visible:
		return
	run_token += 1
	if shot_tween != null and shot_tween.is_running():
		shot_tween.kill()
	visible = false
	finished.emit()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_SPACE]:
			_finish()
			get_viewport().set_input_as_handled()

func _draw() -> void:
	var tone := str(current_shot.get("tone", "office"))
	var sky := Color("#11151e")
	if tone == "black":
		draw_rect(Rect2(0, 0, 960, 540), Color("#000000"))
		draw_rect(Rect2(0, 0, 960, 540), Color(0.0, 0.0, 0.0, fade_alpha))
	if flash_left > 0.0:
		draw_rect(Rect2(0, 0, 960, 540), Color(1.0, 0.94, 0.82, clampf(flash_left * 5.0, 0.0, 0.72)))
	# Лёгкая виньетка по краям кадра.
	draw_rect(Rect2(0, 66, 24, 420), Color(0.0, 0.0, 0.0, 0.16))
	draw_rect(Rect2(936, 66, 24, 420), Color(0.0, 0.0, 0.0, 0.16))
		return
	var wall := Color("#292b32")
	if tone == "street":
		sky = Color("#101a28")
		wall = Color("#27313c")
	elif tone == "hospital":
		sky = Color("#18252a")
		wall = Color("#35464a")
	elif tone == "warehouse":
		sky = Color("#111318")
		wall = Color("#292a2e")
	elif tone == "documents":
		sky = Color("#1b1720")
		wall = Color("#39303a")
	draw_rect(Rect2(0, 0, 960, 540), sky)
	draw_set_transform(Vector2(-480.0 * (camera_zoom - 1.0) + camera_shift, -270.0 * (camera_zoom - 1.0)), 0.0, Vector2(camera_zoom, camera_zoom))
	draw_rect(Rect2(0, 90, 960, 340), wall)
	for i in range(6):
		var wx := 48.0 + float(i) * 170.0
		draw_rect(Rect2(wx, 125, 94, 118), Color("#56616a") if tone != "hospital" else Color("#9aaeb0"))
		draw_rect(Rect2(wx + 8, 133, 78, 102), Color("#202c39") if tone != "hospital" else Color("#b9c8c7"))
		draw_line(Vector2(wx + 47, 133), Vector2(wx + 47, 235), Color("#56616a"), 3.0)
	if tone == "street":
		draw_rect(Rect2(0, 350, 960, 80), Color("#31333a"))
		draw_line(Vector2(0, 392), Vector2(960, 392), Color("#b5a98b"), 3.0)
		for i in range(5):
			var bx := 70.0 + float(i) * 210.0
			draw_rect(Rect2(bx, 210, 80, 180), Color("#171d27"))
			draw_circle(Vector2(bx + 40, 185), 12, Color("#d2b48c"))
	elif tone == "hospital":
		draw_rect(Rect2(120, 300, 720, 70), Color("#c2c8c4"))
		draw_rect(Rect2(150, 285, 650, 18), Color("#e0e2dc"))
		draw_rect(Rect2(180, 250, 210, 36), Color("#8ea5a6"))
	elif tone == "warehouse":
		for i in range(5):
			var cx := 80.0 + float(i) * 190.0
			draw_rect(Rect2(cx, 250, 90, 145), Color("#625440"))
			draw_line(Vector2(cx, 250), Vector2(cx + 90, 395), Color("#8c795c"), 3.0)
			draw_line(Vector2(cx + 90, 250), Vector2(cx, 395), Color("#8c795c"), 3.0)
		draw_rect(Rect2(0, 425, 960, 5), Color("#8b7a61"))
	elif tone == "documents":
		draw_rect(Rect2(160, 315, 640, 34), Color("#694f3c"))
		draw_rect(Rect2(410, 270, 150, 8), Color("#d4c19c"))
		draw_rect(Rect2(430, 245, 110, 25), Color("#e3d6b9"))
	else:
		draw_rect(Rect2(170, 315, 620, 35), Color("#604936"))
		draw_rect(Rect2(190, 350, 18, 75), Color("#604936"))
		draw_rect(Rect2(750, 350, 18, 75), Color("#604936"))
	# Свет от уличных фонарей и окон добавляет глубину кадру.
	if tone == "street":
		for lamp_x in [145.0, 480.0, 815.0]:
			draw_circle(Vector2(lamp_x, 170), 66, Color(0.92, 0.72, 0.43, 0.055))
			draw_circle(Vector2(lamp_x, 170), 28, Color(0.96, 0.82, 0.59, 0.12))
	if tone == "office" or tone == "documents":
		draw_rect(Rect2(0, 300, 960, 130), Color(0.02, 0.02, 0.025, 0.16))

	var people: Array = current_shot.get("people", [])
	for person in people:
		var px := float(person.get("x", 480.0))
		var py := float(person.get("y", 330.0))
		var coat := Color(str(person.get("color", "#24252b")))
		if str(person.get("pose", "standing")) == "fallen":
			draw_rect(Rect2(px - 46, py - 13, 92, 25), coat)
			draw_circle(Vector2(px - 55, py - 2), 15, Color("#b99170"))
			draw_line(Vector2(px - 5, py + 2), Vector2(px + 40, py + 11), coat.lightened(0.12), 4.0)
		else:
			draw_circle(Vector2(px + 3, py + 3), 25, Color(0.0, 0.0, 0.0, 0.22))
			draw_circle(Vector2(px, py - 84), 22, Color("#c5a17e"))
			draw_rect(Rect2(px - 27, py - 60, 54, 95), coat)
			draw_rect(Rect2(px - 31, py + 28, 24, 48), Color("#17191e"))
			draw_rect(Rect2(px + 7, py + 28, 24, 48), Color("#17191e"))
			draw_line(Vector2(px - 17, py - 42), Vector2(px - 31, py + 7), coat.lightened(0.10), 8.0)
			draw_line(Vector2(px + 17, py - 42), Vector2(px + 30, py + 4), coat.darkened(0.12), 8.0)
			draw_line(Vector2(px, py - 58), Vector2(px, py + 14), Color("#b49a7d", 0.55), 2.0)

	if bool(current_shot.get("rain", false)):
		for i in range(54):
			var rx := float((i * 137 + 41) % 960)
			var ry := float((i * 83 + 17) % 430)
			draw_line(Vector2(rx, ry), Vector2(rx - 7, ry + 19), Color(0.76, 0.82, 0.9, 0.22), 1.0)

	if bool(current_shot.get("smoke", false)):
		for i in range(18):
			var sx := float((i * 83) % 960)
			var sy := float(230 + (i * 47) % 170)
			draw_circle(Vector2(sx, sy), 35.0 + float(i % 4) * 10.0, Color(0.72, 0.73, 0.75, 0.16))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_rect(Rect2(0, 0, 960, 66), Color("#050608"))
	draw_rect(Rect2(0, 486, 960, 54), Color("#050608"))
	draw_rect(Rect2(0, 66, 960, 2), Color(0.78, 0.68, 0.49, 0.7))
	draw_rect(Rect2(0, 0, 960, 540), Color(0.0, 0.0, 0.0, fade_alpha))
