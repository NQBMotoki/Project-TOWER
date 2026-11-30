extends Control

signal skip_requested

const Cinematics = preload("res://scripts/run_cinematics.gd")
const END_TIME := Cinematics.OPENING_TIME
const GROUNDS_REVEAL_TIME := 80.6
const IMPACT_TIME := 41.6
const IMPACT_SCORE_REST := 0.85
const CROSSFADE_TIME := 0.32
# Computing elapsed from remaining can place an exact shot jump slightly below its boundary.
const TIME_EPSILON := 0.00000001
const SHOT_TABLE := [
	{start = 0.0, duration = 4.8, tex_a = preload("res://assets/upgrade/opening/opening_01.png"),
		text_key = "OPENING_01", motion = Vector3.ZERO, cues = [[0.6, "grounds", "music"]]},
	{start = 4.8, duration = 4.8, tex_a = preload("res://assets/upgrade/opening/opening_02.png"),
		text_key = "OPENING_02", motion = Vector3.ZERO},
	{start = 9.6, duration = 5.6, tex_a = preload("res://assets/upgrade/opening/opening_03a.png"),
		tex_b = preload("res://assets/upgrade/opening/opening_03b.png"), switch_at = 12.2,
		text_key = "OPENING_03", motion = Vector3(0, 3, 0.024), cues = [[12.2, "ui_close", "sfx"]]},
	{start = 15.2, duration = 5.4, tex_a = preload("res://assets/upgrade/opening/opening_04a.png"),
		tex_b = preload("res://assets/upgrade/opening/opening_04b.png"), switch_at = 17.8,
		text_key = "OPENING_04", motion = Vector3(5, 4, 0.035), cues = [[17.8, "corruption_enter", "sfx"]]},
	{start = 20.6, duration = 4.0, tex_a = preload("res://assets/upgrade/opening/opening_05.png"),
		text_key = "OPENING_05", motion = Vector3(-6, 3, 0.045), cues = [[20.6, "elite_charge", "sfx"]]},
	{start = 24.6, duration = 4.2, tex_a = preload("res://assets/upgrade/opening/opening_06.png"),
		text_key = "OPENING_06", motion = Vector3(-18, 0, 0.045),
		cues = [[24.6, "elite_step", "sfx"], [25.5, "elite_step", "sfx"], [26.4, "elite_step", "sfx"]]},
	{start = 28.8, duration = 4.6, tex_a = preload("res://assets/upgrade/opening/opening_07.png"),
		text_key = "OPENING_07", motion = Vector3(0, 6, 0.04),
		cues = [[28.8, "crystal_rumble", "sfx"], [28.8, "lord", "music"]]},
	{start = 33.4, duration = 4.2, tex_a = preload("res://assets/upgrade/opening/opening_08.png"),
		text_key = "OPENING_08", motion = Vector3(14, 0, 0.04), cues = [[33.4, "elite_wall", "sfx"]]},
	{start = 37.6, duration = 4.0, tex_a = preload("res://assets/upgrade/opening/opening_09.png"),
		text_key = "OPENING_09", motion = Vector3(0, -6, 0.06),
		cues = [[37.6, "hit_metal", "sfx"], [37.6, "elite", "music"]]},
	{start = IMPACT_TIME, duration = 4.0, tex_a = preload("res://assets/upgrade/opening/opening_10.png"),
		text_key = "OPENING_10", motion = Vector3(0, 0, 0.045), cues = [[IMPACT_TIME, "hit_flesh", "sfx"]]},
	{start = 45.6, duration = 4.2, tex_a = preload("res://assets/upgrade/opening/opening_11.png"),
		text_key = "OPENING_11", motion = Vector3(6, -6, 0.04), cues = [[45.6, "lord_sweep", "sfx"]]},
	{start = 49.8, duration = 4.6, tex_a = preload("res://assets/upgrade/opening/opening_12.png"),
		text_key = "OPENING_12", motion = Vector3(0, 0, 0.055), cues = [[49.8, "sky_darkening", "sfx"]]},
	{start = 54.4, duration = 4.4, tex_a = preload("res://assets/upgrade/opening/opening_13.png"),
		text_key = "OPENING_13", motion = Vector3(0, 4, 0.045), cues = [[54.4, "corrupt", "sfx"]]},
	{start = 58.8, duration = 5.2, tex_a = preload("res://assets/upgrade/opening/opening_14a.png"),
		tex_b = preload("res://assets/upgrade/opening/opening_14b.png"), switch_at = 61.3,
		text_key = "OPENING_14", motion = Vector3(5, 0, 0.03),
		cues = [[58.8, "lord_seal_burst", "sfx"], [61.3, "hit_metal", "sfx"]]},
	{start = 64.0, duration = 4.6, tex_a = preload("res://assets/upgrade/opening/opening_15.png"),
		text_key = "OPENING_15", motion = Vector3(0, 0, -0.05),
		cues = [[64.0, "rift", "music"], [64.0, "room_gust", "sfx"]]},
	{start = 68.6, duration = 4.6, tex_a = preload("res://assets/upgrade/opening/opening_16.png"),
		text_key = "OPENING_16", motion = Vector3(-5, 2, 0.035), cues = [[68.6, "book_page", "sfx"]]},
	{start = 73.2, duration = 4.8, tex_a = preload("res://assets/upgrade/opening/opening_17.png"),
		text_key = "OPENING_17", motion = Vector3(0, 8, 0.045),
		cues = [[73.2, "grounds", "music"], [73.2, "room_gust", "sfx"]]},
	{start = 78.0, duration = 4.0, tex_a = preload("res://assets/upgrade/opening/opening_18.png"),
		text_key = "OPENING_18", motion = Vector3.ZERO, cues = [[79.8, "room_gust", "sfx"]]},
]

class Effects extends Control:
	var shot := -1
	var age := 0.0
	var reduced_motion := false

	func _draw() -> void:
		var scale_factor := size.y / 720.0
		match shot:
			0, 4, 7, 16:
				if not reduced_motion:
					_draw_particles(scale_factor)
			6:
				if not reduced_motion:
					_draw_circle_seal(size * Vector2(0.76, 0.25), scale_factor)
			9:
				if not reduced_motion and age < 0.12:
					draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.97, 1.0, 0.78 * (1.0 - age / 0.12)))
			11, 12:
				_draw_violet_energy(scale_factor)

	func _draw_circle_seal(center: Vector2, scale_factor: float) -> void:
		var radius := 105.0 * scale_factor
		var ink := Color(0.36, 0.16, 0.51, 0.42 * smoothstep(0.0, 0.45, age))
		for ring in [1.0, 0.88, 0.62]:
			draw_arc(center, radius * ring, 0.0, TAU, 60, ink, 2.5 * scale_factor, true)
		for i in 12:
			var spoke := Vector2.from_angle(i * TAU / 12.0 + age * 0.35)
			var point := center + spoke * radius * 0.70
			var tangent := spoke.orthogonal() * radius * 0.09
			draw_line(point + tangent, center + spoke * radius * 0.86, ink, 2.0 * scale_factor, true)
			draw_line(center + spoke * radius * 0.86, point - tangent, ink, 2.0 * scale_factor, true)
		for i in 5:
			var angle := i * TAU / 5.0 - age * 0.22
			draw_line(center + Vector2.from_angle(angle) * radius * 0.61,
				center + Vector2.from_angle(angle + TAU * 0.4) * radius * 0.61, ink, 2.0 * scale_factor, true)

	func _draw_particles(scale_factor: float) -> void:
		var embers := shot in [4, 7]
		var leaves := shot == 16
		var ink := Color(1.0, 0.55, 0.22, 0.55) if embers else Color(0.85, 0.7, 0.44, 0.32)
		for i in 24:
			var x := fposmod(i * 0.137 + age * (0.024 if embers else 0.067), 1.0)
			var y := fposmod(i * 0.217 + age * (-0.08 if embers else 0.028), 1.0)
			var point := (Vector2(x, 0.15 + y * 0.65) * size).round()
			var width := (3.0 + sin(i + age * 5.0) if leaves else 2.0) * scale_factor
			draw_rect(Rect2(point, Vector2(width, scale_factor * (3.0 if leaves else 2.0))), ink)

	func _draw_violet_energy(scale_factor: float) -> void:
		var center := size * (Vector2(0.50, 0.30) if shot == 11 else Vector2(0.19, 0.30))
		var intensity := 0.42 if reduced_motion else (0.48 + 0.21 * sin(age * 8.0))
		for i in range(5, 0, -1):
			draw_circle(center, i * 16.0 * scale_factor, Color(0.59, 0.26, 0.88, intensity * 0.16))
		for i in range(-2, 3):
			var base := center + Vector2(i * 13.0 * scale_factor, 0.0)
			var height := (64.0 + 120.0 * intensity - absf(i) * 14.0) * scale_factor
			draw_line(base, base - Vector2(i * 9.0 * scale_factor, height),
				Color(0.69, 0.40, 0.98, intensity * 0.34), scale_factor * 2.0, true)

var _loc: Node
var _shot := -1
var _elapsed := 0.0
var _effects: Effects
@onready var _viewport: Control = $FrameViewport
@onready var _intro_black: ColorRect = $FrameViewport/IntroBlack
@onready var _previous: TextureRect = $FrameViewport/Previous
@onready var _current: TextureRect = $FrameViewport/Current
@onready var _subtitle: Label = $Subtitle
@onready var _next_prompt: Label = $Next
@onready var skip_button: Button = $Skip

func _ready() -> void:
	_effects = Effects.new()
	_effects.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewport.add_child(_effects)
	_effects.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_viewport.resized.connect(func():
		if _shot >= 0:
			show_at(_elapsed, _effects.reduced_motion))
	skip_button.pressed.connect(func(): skip_requested.emit())

func setup(service: Node) -> void:
	_loc = service
	refresh_text()

func show_at(elapsed: float, reduced_motion: bool) -> void:
	_elapsed = elapsed
	var time := clampf(elapsed, 0.0, END_TIME) + TIME_EPSILON
	var index := _shot_index(time)
	var shot: Dictionary = SHOT_TABLE[index]
	var age: float = time - shot.start
	_intro_black.visible = index == 0 and age < 0.5
	_previous.visible = index > 0 and age < CROSSFADE_TIME
	if _previous.visible:
		var previous: Dictionary = SHOT_TABLE[index - 1]
		_set_frame(_previous, previous, previous.start + previous.duration, reduced_motion)
	_set_frame(_current, shot, time, reduced_motion)
	_current.modulate.a = smoothstep(0.0, 0.5 if index == 0 else CROSSFADE_TIME, age)
	modulate.a = 1.0 - smoothstep(GROUNDS_REVEAL_TIME, END_TIME, time)
	_effects.shot = index
	_effects.age = age
	_effects.reduced_motion = reduced_motion
	_effects.modulate.a = _current.modulate.a if index != 9 else 1.0
	_effects.queue_redraw()
	if _shot != index:
		_shot = index
		_refresh_subtitle()

func _set_frame(layer: TextureRect, shot: Dictionary, time: float, reduced_motion: bool) -> void:
	layer.texture = shot.tex_b if shot.has("tex_b") and time >= shot.switch_at else shot.tex_a
	var age: float = time - shot.start
	var progress := clampf(age / shot.duration, 0.0, 1.0)
	var motion: Vector3 = Vector3.ZERO if reduced_motion else shot.motion
	var view_size := _viewport.size
	var max_shake := 0.0
	var shake := Vector2.ZERO
	if not reduced_motion and shot.text_key in ["OPENING_05", "OPENING_10"]:
		max_shake = 3.0 if shot.text_key == "OPENING_05" else 11.0
		var impact := 1.0 - smoothstep(0.0, 0.5, age)
		shake = Vector2(sin(age * 83.0), cos(age * 67.0)) * impact * max_shake
	if motion.is_zero_approx() and is_zero_approx(max_shake):
		layer.position = Vector2.ZERO
		layer.size = view_size
		return
	var pan := Vector2(motion.x, motion.y) * progress + shake
	var max_pan := Vector2(absf(motion.x), absf(motion.y)) + Vector2.ONE * max_shake
	var cur_scale := 1.0 + absf(motion.z) * (progress if motion.z >= 0.0 else 1.0 - progress)
	var target_size := view_size * cur_scale + max_pan * 2.0
	layer.size = target_size
	layer.position = (view_size - target_size) * 0.5 + pan

func _shot_index(time: float) -> int:
	for i in range(SHOT_TABLE.size() - 1, 0, -1):
		if time >= SHOT_TABLE[i].start:
			return i
	return 0

func next_shot_time(elapsed: float) -> float:
	var next := _shot_index(elapsed + TIME_EPSILON) + 1
	return SHOT_TABLE[next].start if next < SHOT_TABLE.size() else END_TIME

func cues_between(previous: float, current: float) -> Array:
	var result := []
	for shot: Dictionary in SHOT_TABLE:
		for cue: Array in shot.get("cues", []):
			if previous + TIME_EPSILON < cue[0] and current + TIME_EPSILON >= cue[0]:
				result.append({"kind": cue[1], "mode": cue[2]})
	return result

func refresh_text() -> void:
	if _loc == null:
		return
	skip_button.text = _loc.text("UI_OPENING_SKIP")
	_next_prompt.text = _loc.text("UI_OPENING_NEXT", {"next": _loc.binding("next")})
	_refresh_subtitle()

func _refresh_subtitle() -> void:
	if _loc != null:
		_subtitle.text = _loc.text(SHOT_TABLE[_shot].text_key) if _shot >= 0 else ""

func clear() -> void:
	_shot = -1
	_previous.texture = null
	_current.texture = null
	_effects.shot = -1
	_effects.queue_redraw()
	_subtitle.text = ""
	modulate.a = 1.0
	hide()
