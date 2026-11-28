extends "res://scripts/enemy_boss.gd"

enum Attack { NONE, SWEEP, FOLLOWUP, VOLLEY, SEAL, LANES, GAP }

const PRESSURE_LANE_HALF_LENGTH := 65.0

var attack := Attack.NONE
var windup := 0.0
var windup_duration := 0.0
var heading := Vector2.DOWN
var sequence_position := 0
var combo_side := 1.0
var _pressure_origin := Vector2.ZERO
var _pressure_exit := Vector2.ZERO

func setup(enemy_kind: String, target: Node2D) -> void:
	super.setup(enemy_kind, target)
	boss_stage = 1
	boss_stage_total = 3
	facing = Vector2.DOWN

func _behavior(delta: float) -> void:
	if _boss_action_blocked(delta):
		return
	if attack != Attack.NONE:
		windup -= delta
		if windup <= 0.0:
			_resolve_attack()
		return
	var distance := global_position.distance_to(player.global_position)
	if boss_stage == 3:
		if attack_timer <= 0.0 and can_begin_attack() and distance <= config.zone_reach and sees_player():
			if _begin_pressure():
				return
		if distance > config.strike_trigger * 0.76 or not sees_player():
			move_towards(player.global_position, speed * delta)
		return
	if attack_timer <= 0.0 and can_begin_attack():
		var decision := _choose_attack(distance)
		if decision != Attack.NONE:
			_begin_attack(decision)
			return
	if distance > config.strike_trigger * 0.76 or not sees_player():
		move_towards(player.global_position, speed * delta)

func _choose_attack(distance: float) -> Attack:
	var in_melee: bool = distance <= config.strike_trigger and sees_player()
	var can_cast: bool = distance < config.reach and sees_player(ArenaLayout.PROJECTILE_RADIUS)
	var can_seal: bool = distance < config.zone_reach and sees_player()
	if sequence_position == 2 and can_cast:
		return Attack.VOLLEY
	if sequence_position == 1 and can_seal:
		return Attack.SEAL
	if in_melee:
		return Attack.SWEEP
	if sequence_position == 2 and can_seal:
		return Attack.SEAL
	if can_cast:
		return Attack.VOLLEY
	if can_seal:
		return Attack.SEAL
	return Attack.NONE

func _begin_attack(selected: Attack) -> void:
	heading = aim_at_player()
	var timing: float = config.get("phase_delay_factor", 1.0) if boss_stage > 1 else 1.0
	var target := player.global_position
	match selected:
		Attack.SWEEP:
			_prepare(selected, maxf(0.67, config.telegraph * timing), "melee", "lord_sweep_warn")
		Attack.VOLLEY:
			_prepare(selected, maxf(0.73, config.cast_telegraph * timing), "volley", "lord_volley_warn")
		Attack.SEAL:
			_prepare(selected, config.zone_delay, "zone", "lord_seal_warn")
			_place_seals(target)

func _prepare(selected: Attack, duration: float, pose: String, cue: String) -> void:
	attack = selected
	windup_duration = duration
	windup = duration
	_attack_art = pose
	sound_requested.emit(cue)

func _place_seals(target: Vector2) -> void:
	add_hazard(target, target, config.zone_radius, windup_duration, 0.28, config.zone_damage, "lord_seal_burst")
	if boss_stage == 1:
		return
	var flank: Vector2 = heading.orthogonal() * (config.zone_radius * 1.88)
	for offset in [-1, 1]:
		var at: Vector2 = target + flank * offset * combo_side + heading * (offset * 28.0)
		if not layout.is_walkable(at, 8.0) or not layout.has_clear_line(target, at):
			continue
		var delay := windup_duration + (0.24 if offset < 0 else 0.49)
		add_hazard(at, at, config.zone_radius * 0.8, delay, 0.26, config.zone_damage, "lord_seal_burst")

func _begin_pressure() -> bool:
	heading = aim_at_player()
	var target := player.global_position
	var exit_distance: float = config.zone_radius + ArenaLayout.PLAYER_FOOT_RADIUS + 20.0
	var escape_directions: Array[Vector2] = []
	# Prefer an escape toward the lord, so melee can use the recovery window.
	for turn in [0, 1, -1, 2, -2, 3, -3, 4]:
		var direction := -heading.rotated(turn * PI / 4.0 * combo_side)
		if layout.has_clear_line(target, target + direction * exit_distance, ArenaLayout.PLAYER_FOOT_RADIUS):
			escape_directions.append(direction)
	for width in [26.0, 18.0]:
		for direction in escape_directions:
			for side in [combo_side, -combo_side]:
				var clearance: float = width + ArenaLayout.PLAYER_FOOT_RADIUS + 10.0
				var flank: Vector2 = direction.orthogonal() * side * clearance
				var anchor := target + direction * (exit_distance * 0.5) + flank
				if _begin_pressure_lane(anchor, direction, width, PRESSURE_LANE_HALF_LENGTH):
					_lock_pressure_gap(target, direction, exit_distance)
					return true
	# In a narrow corridor, reserve the rear route and keep the forward exit open.
	for direction in escape_directions:
		const REAR_WIDTH := 14.0
		const REAR_HALF_LENGTH := 18.0
		var offset := REAR_WIDTH + REAR_HALF_LENGTH + ArenaLayout.PLAYER_FOOT_RADIUS + 6.0
		if _begin_pressure_lane(target - direction * offset, direction, REAR_WIDTH, REAR_HALF_LENGTH):
			_lock_pressure_gap(target, direction, exit_distance)
			return true
	return false

func _lock_pressure_gap(target: Vector2, direction: Vector2, length: float) -> void:
	_pressure_origin = target
	_pressure_exit = target + direction * length

func _begin_pressure_lane(anchor: Vector2, direction: Vector2, width: float, half_length: float) -> bool:
	if not layout.is_walkable(anchor, width):
		return false
	var line := PackedVector2Array()
	for side in [-1.0, 1.0]:
		var end: Vector2 = anchor + direction * half_length * side
		var block := layout.first_block(anchor, end, width)
		line.append(end if block == INF else anchor.lerp(end, maxf(0.0, block - 0.01)))
	if line[0].distance_to(line[1]) < minf(42.0, half_length + 6.0):
		return false
	var warning_time: float = config.zone_delay + 0.15
	_prepare(Attack.LANES, warning_time, "zone", "lord_lanes_warn")
	add_hazard(line[0], line[1], width, warning_time, config.zone_delay, config.zone_damage, "")
	# Keep the side blocked through the gap warning using the lingering hazard policy.
	var lane: Node2D = _hazards.back()
	lane.burst = false
	lane.hit_cooldown = 0.72
	return true

func _resolve_attack() -> void:
	match attack:
		Attack.SWEEP, Attack.FOLLOWUP:
			show_attack_release()
			if target_in_sector(_sweep_heading(), config.strike_reach, config.strike_angle):
				player.take_damage(damage, "enemy")
			sound_requested.emit("lord_sweep")
			if attack == Attack.SWEEP and boss_stage > 1:
				_prepare(Attack.FOLLOWUP, 0.54, "melee", "lord_sweep_warn")
				return
		Attack.VOLLEY:
			fire_fan(heading, config.shots, config.spread, "lord_volley")
		Attack.SEAL:
			show_attack_release()
		Attack.LANES:
			show_attack_release()
			sound_requested.emit("lord_lanes")
			_prepare(Attack.GAP, config.zone_delay, "volley", "lord_seal_warn")
			add_hazard(_pressure_origin, _pressure_origin, config.zone_radius, windup_duration, 0.28,
				config.zone_damage, "lord_seal_burst")
			return
		Attack.GAP:
			show_attack_release()
			attack = Attack.NONE
			_recover_for(config.long_recovery)
			combo_side = -combo_side
			return
	attack = Attack.NONE
	_recover_for(0.55 if boss_stage == 1 else 0.68)
	sequence_position = (sequence_position + 1) % 3
	if sequence_position == 0:
		combo_side = -combo_side

func _sweep_heading() -> Vector2:
	if boss_stage == 1:
		return heading
	return heading.rotated((-0.25 if attack == Attack.SWEEP else 0.25) * combo_side)

func holding_attack_slot() -> bool:
	return attack != Attack.NONE

func _stage_for_health() -> int:
	var ratio := hp / max_hp
	if ratio <= config.get("final_phase_threshold", 0.35):
		return 3
	return 2 if ratio <= config.phase_threshold else 1

func _phase_cue() -> String:
	return "lord_phase" if boss_stage == 2 else "lord_final_phase"

func _reset_actions() -> void:
	attack = Attack.NONE
	sequence_position = 0

func _prepare_action_pose() -> void:
	super._prepare_action_pose()
	if attack != Attack.NONE:
		set_action_pose(ActorMotion.Phase.WINDUP, windup, windup_duration)

func _draw_warning() -> void:
	super._draw_warning()
	if attack == Attack.NONE:
		if boss_stage == 3 and recovery > 0.0:
			var size := hit_radius + 5.0
			var angle := facing.angle()
			var color := Color(0.87, 0.78, 0.59, 0.36 + 0.35 * recovery / recovery_total)
			for side in [-1.0, 1.0]:
				var at: float = angle + side * PI / 2.0
				_warning.draw_arc(Vector2.ZERO, size, at - 0.45, at + 0.45, 12, color, 2.0)
		return
	var progress := clampf(1.0 - windup / windup_duration, 0.0, 1.0)
	match attack:
		Attack.SWEEP, Attack.FOLLOWUP:
			draw_sector(_sweep_heading(), config.strike_reach, config.strike_angle, progress, Color("ff9f93"))
		Attack.VOLLEY:
			draw_magic_guides(heading, config.reach, config.shots, config.spread, progress, Color("eaa3d6"))
		Attack.SEAL, Attack.LANES, Attack.GAP:
			_warning.draw_arc(Vector2.ZERO, hit_radius + 4.0, -PI / 2.0, TAU * progress - PI / 2.0,
				24, Color("f2afef"), 2.0)
			if attack == Attack.GAP:
				var direction := _pressure_origin.direction_to(_pressure_exit)
				var start := to_local(_pressure_origin + direction * (config.zone_radius + 6.0))
				var end := to_local(_pressure_exit)
				var flank := direction.orthogonal() * 13.0
				var color := Color(0.60, 0.89, 0.79, 0.48 + 0.34 * progress)
				for offset in [-flank, flank]:
					_warning.draw_dashed_line(start + offset, end + offset, color, 1.5, 5.0)
				_warning.draw_polyline(PackedVector2Array([end - direction * 7.0 - flank * 0.5,
					end, end - direction * 7.0 + flank * 0.5]), color, 2.0)
