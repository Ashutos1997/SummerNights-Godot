extends Node3D
## Summer Nights 3D - Water Gun vs The Sun

const WET_MARK_TEX = preload("res://assets/ui_circle.png")

# ─── Game State ──────────────────────────────────────────────────────────────
var temperature: float    = 100.0
const MAX_TEMP: float     = 100.0
var current_max_temp: float = MAX_TEMP

# Heat Surge (Thermal Flash) Mechanic State (Endless Wave 25+)
var heat_suppression_timer: float = 0.0
var heat_surge_cooldown: float = 0.0
var is_heat_surge_warning: bool = false
var heat_surge_warning_timer: float = 0.0

func _get_current_max_temp() -> float:
	if GameState.is_survival_mode and GameState.current_wave > 20:
		return MAX_TEMP * (1.0 + float(GameState.current_wave - 20) * 0.022)
	return MAX_TEMP

var water_tank: float     = 100.0
var MAX_WATER: float      = 100.0
var current_weapon_power: float = 14.0
var current_weapon_crit: float = 2.0
var current_weapon_recharge: float = 15.0
var WATER_DRAIN_RATE: float = 8.75 # Base drain rate
var is_shooting: bool     = false
var is_firing: bool       = false
var fire_stop_timer: float = 0.0
const FIRE_STOP_DELAY: float = 0.12
var hit_cooldown: float    = 0.0
const HIT_COOLDOWN: float  = 0.08
var can_shoot: bool       = true
var game_over: bool       = false
var defeat_triggered: bool = false
var round_start_time: float = 0.0

# Continuous Spray Thermal Falloff (Lever 4)
var continuous_spray_timer: float = 0.0
var last_spray_hit_pos: Vector3 = Vector3.ZERO
var spray_idle_timer: float = 0.0
var current_spray_efficiency: float = 1.0
signal heat_changed(value: float, max_value: float)
signal water_changed(value: float, max_value: float)
signal sun_defeated(level: int)
signal game_complete()
signal projectile_hit()
signal level_config_loaded(timer_duration: float)
signal timer_tick(seconds_remaining: float)
signal timer_expired()
signal phase2_started()
signal supernova_triggered()
var hud: CanvasLayer
var post_process_mat: ShaderMaterial
var shoot_loop_sfx: AudioStreamPlayer
var hit_sfx: AudioStreamPlayer
var sun_defeated_sfx: AudioStreamPlayer
var water_empty_sfx: AudioStreamPlayer
var ambient_sfx: AudioStreamPlayer
var heartbeat_sfx: AudioStreamPlayer
var is_heat_critical: bool = false
var heat_warning_tween: Tween

# Shield Mechanic State
var is_sun_shielded: bool = false
var sun_shield_cooldown: float = 2.5
var sun_shield_mesh: MeshInstance3D
var shield_deflect_sfx: AudioStreamPlayer
var shield_deflect_cooldown: float = 0.0
var shield_deflect_particles: GPUParticles3D
var shield_hit_tween: Tween
var shield_ripple_time: float = 999.0
var shield_spray_duration: float = 0.0
var is_drone_shield_active: bool = false
var drone_shield_spray_duration: float = 0.0
var master_bus_idx: int = -1
var master_lp_idx: int = -1

# Solar Disruption State (Normal Wave Micro-Events)
var disruption_event_type: String = "none" # "none", "thermal_barrier", "flare_barrage"
var disruption_trigger_time: float = -1.0
var disruption_has_triggered: bool = false
var is_thermal_barrier_active: bool = false
var thermal_barrier_timer: float = 0.0
var flare_barrage_remaining: int = 0
var flare_barrage_spawn_interval: float = 0.0
var heat_vignette_color: Color = Color(0, 0, 0, 0):
	set(value):
		heat_vignette_color = value
		if post_process_mat:
			post_process_mat.set_shader_parameter("heat_border_color", value)

var heat_flash_mix: float = 0.0:
	set(value):
		heat_flash_mix = value
		if post_process_mat:
			post_process_mat.set_shader_parameter("flash_mix", value)

var flare_impact_sfx: AudioStreamPlayer
var empty_sfx_timer: float = 0.0
var _base_weapon_pitch: float = 1.0
var sun_hit_tween: Tween
var is_shaking: bool = false
var level: int            = 1
var mouse_sensitivity: float = 1.0
var gamepad_sensitivity: float = 800.0
var reduce_motion: bool   = false
signal crosshair_moved(screen_pos: Vector2, is_behind: bool)

# ─── Diagnostics & Testing ──────────────────────────────────────────────────
var cooldown_timer: float = 0.0
var is_measuring: bool = false
var water_refill_count: int = 0

# ─── New Level Config Variables ──────────────────────────────────────────────
var current_config: Dictionary = {}
var heat_regen_base: float = 2.0
var sun_sway_amplitude: float = 0.0
var sun_sway_speed: float = 0.0
var sun_figure8: bool = false
var sun_move_time: float = 0.0
var level_timer: float = 0.0
var is_overtime: bool = false
var overtime_elapsed: float = 0.0
var overtime_score_burned: int = 0
var overtime_burn_accumulator: float = 0.0
var wave_timer: float = 0.0
var ocean_wave_timer: Timer
var is_vertical_wave_active: bool = false
var is_horizontal_wave_active: bool = false
var sand_wetness: float = 0.0
var timer_running: bool = false
var max_survival_ice_charges: int = 3
var is_two_phase: bool = false
var phase2_triggered: bool = false
var phase2_heat: float = 0.0

# ─── Solar Wind Hazard ───────────────────────────────────────────────────────
var solar_wind_enabled: bool = false
var wind_state: int = 0  # 0=idle, 1=warning, 2=active
var wind_timer: float = 0.0
var wind_direction: float = 0.0  # -1.0 or 1.0
var wind_strength: float = 0.0  # Current drift force (pixels/sec)
var current_wind_knots: float = 0.0  # Wind speed in knots (14-50 kts)
const WIND_IDLE_MIN: float = 12.0
const WIND_IDLE_MAX: float = 16.0
const WIND_WARN_DURATION: float = 1.5
const WIND_ACTIVE_DURATION: float = 3.0
const WIND_DRIFT_SPEED: float = 280.0  # pixels/sec at full strength (level 4 base)
var wind_particles: GPUParticles3D = null
var wind_warn_label: Label3D = null
var wind_sfx: AudioStreamPlayer = null
var wind_elapsed: float = 0.0  # time accumulator for turbulence
var wind_level_mult: float = 1.0  # scales intensity per level

var title_screen_ui: Control = null
var title_screen_layer: CanvasLayer = null
var is_title_screen: bool = true
var title_cam_angle: float = 0.0


# ─── Sky colours at each temp threshold ──────────────────────────────────────
const SKY := [
	{"t": 100, "bg": Color(0.88, 0.14, 0.03)},
	{"t":  75, "bg": Color(1.00, 0.40, 0.00)},
	{"t":  50, "bg": Color(1.00, 0.68, 0.00)},
	{"t":  25, "bg": Color(0.38, 0.73, 0.93)},
	{"t":   0, "bg": Color(0.08, 0.53, 0.85)},
]

var gun_model: Node3D
var is_swapping_weapon: bool = false
var weapon_swap_tween: Tween
var kitsune_water_materials: Array[StandardMaterial3D] = []
var blaster_fluid_core: MeshInstance3D = null
var blaster_fluid_mat: StandardMaterial3D = null
var kitsune_tube_pulse_phase: float = 0.0
var kitsune_cyl_spin_speed: float = 0.0
var kitsune_cyl_spin_angle: float = 0.0
var kitsune_slosh_angle: Vector2 = Vector2.ZERO
var kitsune_slosh_vel: Vector2 = Vector2.ZERO
var prev_virtual_mouse_pos: Vector2 = Vector2.ZERO

func _on_weapon_changed(w_id: String) -> void:
	if GameState.current_weapon_id == w_id: return
	
	if is_celestial_awakened and w_id != "kitsune":
		end_celestial_awakening()
		
	is_swapping_weapon = true
	if weapon_swap_tween and weapon_swap_tween.is_valid():
		weapon_swap_tween.kill()
		
	weapon_swap_tween = create_tween()
	
	# If we have a current gun model, animate it dropping down and out of sight
	if gun_model:
		weapon_swap_tween.tween_property(gun_model, "position:y", -1.5, 0.15).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
		weapon_swap_tween.parallel().tween_property(gun_model, "rotation_degrees:x", -30.0, 0.15)
		weapon_swap_tween.tween_callback(_do_weapon_swap.bind(w_id))
	else:
		_do_weapon_swap(w_id)

func _do_weapon_swap(w_id: String) -> void:
	if is_celestial_awakened and w_id != "kitsune":
		end_celestial_awakening()
	GameState.current_weapon_id = w_id
	continuous_spray_timer = 0.0
	current_spray_efficiency = 1.0
	last_spray_hit_pos = Vector3.ZERO
	if not w_id in GameState.weapons_used_this_run:
		GameState.weapons_used_this_run.append(w_id)
		if GameState.weapons_used_this_run.size() >= 5:
			GameState.unlock_achievement("weapon_mastery")
	_load_weapon_model()
	
	# The model is now loaded at default position. Let's hide it and animate it popping up.
	if gun_model:
		var target_y = gun_model.position.y
		gun_model.position.y = -1.5
		gun_model.rotation_degrees.x = -30.0
		
		weapon_swap_tween = create_tween()
		weapon_swap_tween.tween_property(gun_model, "position:y", target_y, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SPRING)
		weapon_swap_tween.parallel().tween_property(gun_model, "rotation_degrees:x", 0.0, 0.2)
		weapon_swap_tween.tween_callback(func(): is_swapping_weapon = false)
	else:
		is_swapping_weapon = false

func _load_weapon_model() -> void:
	kitsune_water_materials.clear()
	kitsune_tube_pulse_phase = 0.0
	kitsune_cyl_spin_speed = 0.0
	kitsune_cyl_spin_angle = 0.0
	kitsune_slosh_angle = Vector2.ZERO
	kitsune_slosh_vel = Vector2.ZERO
	if gun_model:
		gun_model.queue_free()
		
	var w_cfg = GameState.WEAPONS[GameState.current_weapon_id]
	var model_path = w_cfg.model
	if GameState.current_weapon_id == "kitsune":
		model_path = "res://assets/blaster_kitsune_unified.glb"
	gun_model = load(model_path).instantiate()
	gun_model.rotation_degrees = Vector3(0, 180, 0)
	gun_model.scale = w_cfg.scale
	gun_model.position = Vector3(0, -0.3, -0.1)
	
	if GameState.current_weapon_id == "tidal":
		# Tidal Gatling model pivot is slightly offset, push it left to center the barrels
		gun_model.position.x -= 0.15
	elif GameState.current_weapon_id == "scatter":
		# Scatter Nozzle model is oriented 180 degrees opposite, rotate to face forward
		gun_model.rotation_degrees = Vector3(0, 0, 0)
	elif GameState.current_weapon_id == "kitsune":
		_apply_kitsune_mode_visuals(GameState.kitsune_mode, true)
		
	_adjust_gun_materials(gun_model)
	_setup_blaster_water_reservoir(gun_model)
	gun.add_child(gun_model)
	
	_recalculate_stats()
	
	# Notify crosshair of new weapon style
	if hud and hud.has_method("notify_weapon_style"):
		var style_id = GameState.current_weapon_id
		if style_id == "kitsune" and GameState.kitsune_mode == "blade":
			style_id = "kitsune_blade"
		hud.notify_weapon_style(style_id)
	
	if shoot_loop_sfx:
		if GameState.current_weapon_id == "heavy":
			_base_weapon_pitch = 0.6
		elif GameState.current_weapon_id == "precision":
			_base_weapon_pitch = 1.5
		elif GameState.current_weapon_id == "tidal":
			_base_weapon_pitch = 0.5
		elif GameState.current_weapon_id == "kitsune":
			_base_weapon_pitch = 1.3
		else:
			_base_weapon_pitch = 1.0
		shoot_loop_sfx.pitch_scale = _base_weapon_pitch

func toggle_kitsune_mode() -> void:
	if GameState.current_weapon_id != "kitsune" or is_swapping_weapon:
		return
	
	if GameState.kitsune_mode == "cannon":
		GameState.kitsune_mode = "blade"
	else:
		GameState.kitsune_mode = "cannon"
	
	# Cut continuous cannon spray if entering blade mode
	if GameState.kitsune_mode == "blade":
		gun_spray.emitting = false
		if shoot_loop_sfx.playing:
			shoot_loop_sfx.stop()
		if celestial_hydro_cannon:
			celestial_hydro_cannon.set_firing(false, Vector3.ZERO, Vector3.ZERO)
	
	_animate_kitsune_mode_transition(GameState.kitsune_mode)
	
	if hud and hud.has_method("notify_weapon_style"):
		hud.notify_weapon_style("kitsune_blade" if GameState.kitsune_mode == "blade" else "kitsune")
	if hud and hud.has_method("update_kitsune_mode_display"):
		hud.update_kitsune_mode_display(GameState.kitsune_mode)

func _apply_kitsune_mode_visuals(mode: String, _instant: bool = true) -> void:
	if not gun_model or not is_instance_valid(gun_model):
		return
	if GameState.current_weapon_id != "kitsune":
		return
		
	var barrel = gun_model.find_child("BarrelAssembly", true, false)
	var tsuba_l = gun_model.find_child("TsubaLeft", true, false)
	var tsuba_r = gun_model.find_child("TsubaRight", true, false)
	var blade = gun_model.find_child("BladeAssembly", true, false)
	
	if mode == "cannon":
		if barrel:
			barrel.position = Vector3(0.0, 0.48, 0.55)
			barrel.scale = Vector3.ONE
			barrel.visible = true
		if tsuba_l:
			tsuba_l.rotation_degrees = Vector3(0.0, 0.0, -35.0)
			tsuba_l.scale = Vector3(0.7, 0.7, 0.7)
			tsuba_l.visible = true
		if tsuba_r:
			tsuba_r.rotation_degrees = Vector3(0.0, 0.0, 35.0)
			tsuba_r.scale = Vector3(0.7, 0.7, 0.7)
			tsuba_r.visible = true
		if blade:
			blade.position = Vector3(0.0, 0.48, 0.40)
			blade.scale = Vector3(1.0, 1.0, 0.001)
			blade.visible = false
		gun_model.position = Vector3(0.0, -0.30, -0.10)
		gun_model.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	else: # blade mode
		if barrel:
			barrel.position = Vector3(0.0, 0.48, 0.35)
			barrel.scale = Vector3(0.01, 0.01, 0.01)
			barrel.visible = false
		if tsuba_l:
			tsuba_l.rotation_degrees = Vector3.ZERO
			tsuba_l.scale = Vector3.ONE
			tsuba_l.visible = true
		if tsuba_r:
			tsuba_r.rotation_degrees = Vector3.ZERO
			tsuba_r.scale = Vector3.ONE
			tsuba_r.visible = true
		if blade:
			blade.position = Vector3(0.0, 0.48, 0.60)
			blade.scale = Vector3.ONE
			blade.visible = true
		gun_model.position = Vector3(0.06, -0.26, -0.05)
		gun_model.rotation_degrees = Vector3(-12.0, 162.0, 24.0)

func _animate_kitsune_mode_transition(to_mode: String) -> void:
	if not gun_model or not is_instance_valid(gun_model):
		return
		
	var cyl = gun_model.find_child("Cylinder", true, false)
	var barrel = gun_model.find_child("BarrelAssembly", true, false)
	var tsuba_l = gun_model.find_child("TsubaLeft", true, false)
	var tsuba_r = gun_model.find_child("TsubaRight", true, false)
	var blade = gun_model.find_child("BladeAssembly", true, false)
	
	is_swapping_weapon = true
	
	if kitsune_mode_switch_sfx:
		if to_mode == "blade" and sfx_blade_draw:
			kitsune_mode_switch_sfx.stream = sfx_blade_draw
			kitsune_mode_switch_sfx.pitch_scale = randf_range(0.98, 1.03)
			kitsune_mode_switch_sfx.volume_db = 1.0
		elif sfx_cannon_lock:
			kitsune_mode_switch_sfx.stream = sfx_cannon_lock
			kitsune_mode_switch_sfx.pitch_scale = randf_range(1.05, 1.15)
			kitsune_mode_switch_sfx.volume_db = 2.0
		kitsune_mode_switch_sfx.play()
		
	var tw = create_tween().set_parallel(true)
	
	if to_mode == "blade":
		# 1. Cylinder Chamber 360° accelerated spin
		if cyl:
			tw.tween_property(cyl, "rotation_degrees:z", cyl.rotation_degrees.z + 360.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			
		# 2. Barrel retracts into receiver and scales down
		if barrel:
			barrel.visible = true
			tw.tween_property(barrel, "position:z", 0.35, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			tw.tween_property(barrel, "scale", Vector3(0.01, 0.01, 0.01), 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			
		# 3. Tsuba crossguard wings unfold outward with spring bounce
		if tsuba_l:
			tsuba_l.visible = true
			tw.tween_property(tsuba_l, "rotation_degrees:z", 0.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(tsuba_l, "scale", Vector3.ONE, 0.22)
		if tsuba_r:
			tsuba_r.visible = true
			tw.tween_property(tsuba_r, "rotation_degrees:z", 0.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(tsuba_r, "scale", Vector3.ONE, 0.22)
			
		# 4. Katana Blade telescopes forward with an elastic snap
		if blade:
			blade.visible = true
			blade.scale = Vector3(1.0, 1.0, 0.01)
			blade.position = Vector3(0.0, 0.48, 0.40)
			var b_tw = create_tween().set_parallel(true)
			b_tw.tween_interval(0.08)
			b_tw.chain().tween_property(blade, "position:z", 0.60, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			b_tw.parallel().tween_property(blade, "scale", Vector3.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			
		# 5. First-person viewmodel stance tilts dynamically into Katana guard
		tw.tween_property(gun_model, "position", Vector3(0.02, -0.34, -0.12), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.chain().tween_property(gun_model, "position", Vector3(0.06, -0.26, -0.05), 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(gun_model, "rotation_degrees", Vector3(-12.0, 162.0, 24.0), 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		
	else:
		# 1. Cylinder Chamber 360° reverse spin
		if cyl:
			tw.tween_property(cyl, "rotation_degrees:z", cyl.rotation_degrees.z - 360.0, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			
		# 2. Katana Blade retracts inside receiver
		if blade:
			tw.tween_property(blade, "position:z", 0.40, 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			tw.tween_property(blade, "scale", Vector3(1.0, 1.0, 0.001), 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			
		# 3. Tsuba wings fold flush against collar
		if tsuba_l:
			tw.tween_property(tsuba_l, "rotation_degrees:z", -35.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tw.tween_property(tsuba_l, "scale", Vector3(0.7, 0.7, 0.7), 0.18)
		if tsuba_r:
			tw.tween_property(tsuba_r, "rotation_degrees:z", 35.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tw.tween_property(tsuba_r, "scale", Vector3(0.7, 0.7, 0.7), 0.18)
			
		# 4. Barrel slides forward into locked firing position
		if barrel:
			barrel.visible = true
			barrel.scale = Vector3(0.01, 0.01, 0.01)
			barrel.position = Vector3(0.0, 0.48, 0.35)
			var bar_tw = create_tween().set_parallel(true)
			bar_tw.tween_interval(0.08)
			bar_tw.chain().tween_property(barrel, "position:z", 0.55, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			bar_tw.parallel().tween_property(barrel, "scale", Vector3.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			
		# 5. First-person viewmodel stance returns to centered level sightline
		tw.tween_property(gun_model, "position", Vector3(0.0, -0.30, -0.10), 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(gun_model, "rotation_degrees", Vector3(0.0, 180.0, 0.0), 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tw.chain().tween_callback(func():
		is_swapping_weapon = false
		_apply_kitsune_mode_visuals(to_mode, true)
	)

func _process_kitsune_visuals(delta: float) -> void:
	# ── 1. Rotational Cylinder Spin Momentum ─────────────────────────────
	var firing = is_shooting and can_shoot and not is_swapping_weapon
	if firing and GameState.kitsune_mode == "cannon":
		var target_speed = 22.0 if is_celestial_awakened else 11.0
		kitsune_cyl_spin_speed = lerp(kitsune_cyl_spin_speed, target_speed, delta * 9.0)
	else:
		# Smooth rotational deceleration with viscous fluid drag
		kitsune_cyl_spin_speed = lerp(kitsune_cyl_spin_speed, 0.0, delta * 4.5)
	
	kitsune_cyl_spin_angle += kitsune_cyl_spin_speed * delta
	if kitsune_cyl_spin_angle > TAU:
		kitsune_cyl_spin_angle = fmod(kitsune_cyl_spin_angle, TAU)
		
	# ── 2. Fluid Slosh Inertia (Liquid mass angular momentum) ───────────
	if gun_model and is_instance_valid(gun_model):
		var cyl = gun_model.find_child("Cylinder", true, false)
		if cyl:
			if not reduce_motion and not is_swapping_weapon:
				# Slosh tilt: X is pitch tilt, Y is yaw tilt, Z is continuous spin
				cyl.rotation = Vector3(kitsune_slosh_angle.x, kitsune_slosh_angle.y, kitsune_cyl_spin_angle)
				
				# Micro fluid mass displacement inside the chamber
				var slosh_x = kitsune_slosh_angle.y * 0.03
				var slosh_y = 0.48 - kitsune_slosh_angle.x * 0.03
				cyl.position = Vector3(slosh_x, slosh_y, 0.18)
			elif not is_swapping_weapon:
				cyl.rotation = Vector3(0.0, 0.0, kitsune_cyl_spin_angle)
				cyl.position = Vector3(0.0, 0.48, 0.18)
			elif is_swapping_weapon:
				kitsune_cyl_spin_angle = cyl.rotation.z
	
	# ── 3. Hydro-Conduit & Vial Emissive Pulse ────────────────────────────
	if kitsune_water_materials.is_empty():
		return
	
	var pulse_speed: float = 2.8 # Calm oceanic breathing pulse
	if firing:
		pulse_speed = 10.0 # Rapid hydrodynamic discharge surge
	elif is_celestial_awakened:
		pulse_speed = 4.5 # Radiant celestial hum
	
	if reduce_motion:
		pulse_speed = 1.0 # Ultra-gentle slow modulation for accessibility
	
	kitsune_tube_pulse_phase += pulse_speed * delta
	if kitsune_tube_pulse_phase > TAU:
		kitsune_tube_pulse_phase = fmod(kitsune_tube_pulse_phase, TAU)
	
	var wave = sin(kitsune_tube_pulse_phase)
	var norm_wave = 0.5 + 0.5 * wave # [0.0, 1.0]
	
	var water_pct = clampf(water_tank / maxf(MAX_WATER, 0.001), 0.0, 1.0)
	
	var col: Color
	var energy: float
	
	if is_celestial_awakened:
		# Overcharged celestial starlight cyan with radiant bloom
		col = Color(0.68, 0.96, 1.0)
		var base_e = 2.6 if not reduce_motion else 2.8
		var amp = 1.0 if not reduce_motion else 0.2
		energy = base_e + amp * norm_wave
	elif water_pct <= 0.001:
		# Depleted reservoir: dim exhausted twilight cyan
		col = Color(0.12, 0.35, 0.45)
		energy = 0.15 + 0.05 * norm_wave
	elif water_pct < 0.25:
		# Low water emergency warning: shifts toward hot amber/orange
		var warn_t = 1.0 - (water_pct / 0.25)
		var cyan_col = Color(0.22, 0.92, 1.0)
		var amber_col = Color(1.0, 0.48, 0.12)
		col = cyan_col.lerp(amber_col, warn_t)
		var base_e = 0.8 if not firing else 1.6
		var amp = 1.2 if not reduce_motion else 0.25
		energy = base_e + amp * norm_wave
	else:
		# Standard oceanic hydro-conduit glow
		col = Color(0.22, 0.92, 1.0)
		if firing:
			var base_e = 1.6 if not reduce_motion else 1.8
			var amp = 1.0 if not reduce_motion else 0.2
			energy = base_e + amp * norm_wave
		else:
			var base_e = 0.9 if not reduce_motion else 1.2
			var amp = 0.7 if not reduce_motion else 0.15
			energy = base_e + amp * norm_wave
	
	for mat in kitsune_water_materials:
		if not is_instance_valid(mat):
			continue
		mat.emission_enabled = true
		mat.emission = col
		mat.emission_energy_multiplier = energy
		mat.albedo_color = Color(col.r, col.g, col.b, mat.albedo_color.a)
		
func _recalculate_stats() -> void:
	var w_cfg = GameState.WEAPONS[GameState.current_weapon_id]
	var old_max = MAX_WATER
	var old_water = water_tank
	MAX_WATER = w_cfg.water_capacity * GameState.max_water_mult
	
	if old_max > 0.0:
		water_tank = MAX_WATER * (old_water / old_max)
	else:
		water_tank = MAX_WATER
	current_weapon_power = w_cfg.cooling_power * GameState.cooling_power_mult
	current_weapon_crit = w_cfg.crit_multiplier
	current_weapon_recharge = w_cfg.recharge_rate
	
	var base_drain = 8.75
	if current_config and current_config.has("water_drain"):
		base_drain = current_config.water_drain
	WATER_DRAIN_RATE = base_drain + w_cfg.water_drain

	if gun_spray:
		var p_mat = gun_spray.process_material as ParticleProcessMaterial
		var g_mesh = gun_spray.draw_pass_1 as BoxMesh
		var g_mat = g_mesh.material as StandardMaterial3D
		if GameState.current_weapon_id == "heavy":
			gun_spray.amount = 200
			p_mat.spread = 15.0 # Bumped from 12.0 for more splash
			g_mesh.size = Vector3(0.3, 0.3, 0.3)
			g_mat.albedo_color = Color(0.1, 0.6, 1.0, 0.9) # Brighter heavy blue
		elif GameState.current_weapon_id == "precision":
			gun_spray.amount = 60
			p_mat.spread = 1.0 # Bumped from 0.5
			g_mesh.size = Vector3(0.05, 0.05, 0.5)
			g_mat.albedo_color = Color(0.8, 0.95, 1.0, 0.8) # Brighter laser blue
			p_mat.initial_velocity_min = 35.0
			p_mat.initial_velocity_max = 45.0
		elif GameState.current_weapon_id == "tidal":
			gun_spray.amount = 300
			p_mat.spread = 20.0 
			g_mesh.size = Vector3(0.1, 0.1, 0.1)
			g_mat.albedo_color = Color(0.2, 0.7, 1.0, 0.8) 
			p_mat.initial_velocity_min = 25.0
			p_mat.initial_velocity_max = 35.0
		elif GameState.current_weapon_id == "kitsune":
			gun_spray.amount = 220
			p_mat.spread = 4.0
			g_mesh.size = Vector3(0.12, 0.12, 0.4)
			g_mat.albedo_color = Color(0.3, 0.95, 1.0, 0.95)
			p_mat.initial_velocity_min = 34.0
			p_mat.initial_velocity_max = 44.0
		else: # Standard / Scatter
			gun_spray.amount = 100
			p_mat.spread = 8.0 # Preserving new splashy spread
			g_mesh.size = Vector3(0.15, 0.15, 0.15)
			g_mat.albedo_color = Color(0.2, 0.9, 1.0, 0.8) # Preserving new vibrant cyan
			p_mat.initial_velocity_min = 20.0
			p_mat.initial_velocity_max = 30.0
			
	
	water_changed.emit(water_tank, MAX_WATER)

# ─── End Game & Level Transitions ─────────────────────────────────────────

# ─── Node references ─────────────────────────────────────────────────────────
var world_env:   WorldEnvironment
var env_res:     Environment
var sky_mat:     ProceduralSkyMaterial
var _sky_shader_mat: ShaderMaterial
var haze_mat:    ShaderMaterial
var steam_particles: GPUParticles3D
var sun_sizzle_steam: GPUParticles3D
var sun_sizzle_process_mat: ParticleProcessMaterial
var sun_sizzle_mesh_mat: StandardMaterial3D
var splash_particles_pool: Array[GPUParticles3D] = []
var splash_idx: int = 0
var flare_explosion_pool: Array[GPUParticles3D] = []
var flare_ember_pool: Array[GPUParticles3D] = []
var flare_explosion_idx: int = 0
var dir_light:   DirectionalLight3D
var camera:      Camera3D
var celestial_tails: CelestialTails
var celestial_hydro_cannon: CelestialHydroCannon
const CelestialHydroBladeScript = preload("res://scripts/CelestialHydroBlade.gd")
var celestial_hydro_blade: Node3D
const SolarConvergenceManagerScript = preload("res://scripts/SolarConvergenceManager.gd")
var solar_convergence_mgr: Node3D
var celestial_henshin_sfx: AudioStreamPlayer
var celestial_deactivate_sfx: AudioStreamPlayer
var celestial_slash_sfx: AudioStreamPlayer
var kitsune_mode_switch_sfx: AudioStreamPlayer
var sfx_blade_draw: AudioStream
var sfx_cannon_lock: AudioStream
var blade_slash_cooldown: float = 0.0
var blade_slash_dir: int = 1
var is_celestial_awakened: bool = false
var celestial_awakened_timer: float = 0.0
var celestial_filter_tween: Tween = null
var celestial_shockwave_tween: Tween = null
var sun:         Node3D
var sun_mesh:    MeshInstance3D
var sun_mat:     StandardMaterial3D
var sun_ray_mat: StandardMaterial3D
var sun_rays_node: Node3D
var sun_corona_mesh: MeshInstance3D
var sky_god_rays_node: Node3D
var sky_god_rays_mesh: MeshInstance3D
var sky_god_rays_mat: ShaderMaterial
var sun_face:    Sprite3D
var face_textures: Dictionary = {}
const SUN_FACE_BASE_POS: Vector3 = Vector3(0, 0, 3.4)
var sun_hit_reaction_timer: float = 0.0
var sun_hit_was_crit: bool = false
var sun_face_shake: float = 0.0
var gun:         Node3D
var frost_aura:  GPUParticles3D
var muzzle:      Marker3D
var seagull_layer: Node3D = null
var cloud_layer: Node3D = null
var virtual_mouse_pos: Vector2
var blasts:      Node3D
var particles:   GPUParticles3D
var high_heat_steam: GPUParticles3D
var sun_shatter_particles: GPUParticles3D
signal critical_hit
var sunspot_node: MeshInstance3D
var sunspot_timer: float = 0.0
var sunspot_local_pos: Vector3 = Vector3.ZERO
var sunspot_tween: Tween
var sizzle_sfx: AudioStreamPlayer

var ice_blast_scene = preload("res://scenes/IceBlast.tscn")
var ice_shoot_sfx: AudioStreamPlayer
var ice_hit_sfx: AudioStreamPlayer
var shield_spawn_sfx: AudioStreamPlayer
var shield_break_sfx: AudioStreamPlayer
var is_sun_frozen: bool = false
var sun_freeze_timer: float = 0.0

var active_flares: Array[Dictionary] = []
var flare_spawn_timer: float = 8.0
var flare_mat: StandardMaterial3D
var flare_intercept_sfx: AudioStreamPlayer
var audio_duck_timer: float = 0.0

# Weather system
var is_dragging_sun: bool = false
var is_catastrom_active: bool = false
var catastrom_buff: float = 1.0
var was_catastrom_charged: bool = false
var has_shown_celestial_ready_toast: bool = false
var catastrom_sfx: AudioStreamPlayer
var active_weather: String = "none" # "none", "rain", "eclipse", "coronal_eclipse"
var weather_timer: float = 0.0
var weather_duration: float = 0.0
var sunspot_illumination_timer: float = 0.0
var weather_rain_particles: GPUParticles3D
var fireflies_particles: GPUParticles3D
var ambient_motes_particles: GPUParticles3D = null
var ambient_motes_mat: StandardMaterial3D = null
var weather_blend: float = 0.0

var foliage_props: Array[Node3D] = []

var combo_timer: float = 0.0
var combo_grace_timer: float = 0.0
var combo_active: bool = false

var magma_rock_prefabs: Array[PackedScene] = [
	preload("res://ultimate-stylized-nature/prefabs/rock_1.tscn"),
	preload("res://ultimate-stylized-nature/prefabs/rock_2.tscn"),
	preload("res://ultimate-stylized-nature/prefabs/rock_3.tscn"),
	preload("res://ultimate-stylized-nature/prefabs/rock_4.tscn"),
	preload("res://ultimate-stylized-nature/prefabs/rock_5.tscn")
]
var active_magma_rocks: Array[RigidBody3D] = []

var water_mat:   Material
var ground_mat:  StandardMaterial3D

var sun_time:    float = 0.0
var sun_base_pos := Vector3(0, 13.5, -42) # Elevated height so sun sits majestically in upper sky and drone orbit clears beach
var gun_base_pos := Vector3(0, -1.0, 2.8) # Raised to match crosshair better
var sun_bob_speed := 1.5
var sun_bob_amp := 0.8

# Heat Mirage
var active_mirages: Array = []
var mirage_cooldown: float = 5.0
var mirage_duration: float = 0.0
var max_mirage_hp: float = 0.0
var mirage_hp: float = 0.0
var sun_mirage_offset: float = 0.0
var sun_mirage_target: float = 0.0

var gun_spray:   GPUParticles3D
var wet_spawn_timer: float = 0.0



func _ready() -> void:
	round_start_time = Time.get_unix_time_from_system()
	_setup_post_process()
	catastrom_buff = 1.1 if "slam_dunk" in GameState.unlocked_achievements else 1.0
	ice_shoot_sfx = AudioStreamPlayer.new()
	ice_shoot_sfx.stream = preload("res://assets/audio/sfx/ice_shoot.ogg")
	ice_shoot_sfx.volume_db = -5.0
	add_child(ice_shoot_sfx)
	
	ice_hit_sfx = AudioStreamPlayer.new()
	ice_hit_sfx.stream = preload("res://assets/audio/sfx/ice_hit.ogg")
	ice_hit_sfx.volume_db = -2.0
	add_child(ice_hit_sfx)
	
	shield_spawn_sfx = AudioStreamPlayer.new()
	shield_spawn_sfx.stream = preload("res://assets/audio/sfx/shield_spawn.wav")
	shield_spawn_sfx.volume_db = -1.0
	add_child(shield_spawn_sfx)
	
	shield_break_sfx = AudioStreamPlayer.new()
	shield_break_sfx.stream = preload("res://assets/audio/sfx/shield_break.ogg")
	shield_break_sfx.volume_db = 0.0
	add_child(shield_break_sfx)
	
	shield_deflect_sfx = AudioStreamPlayer.new()
	shield_deflect_sfx.stream = preload("res://assets/audio/sfx/shield_deflect.wav")
	shield_deflect_sfx.volume_db = -1.5
	add_child(shield_deflect_sfx)
	
	flare_intercept_sfx = AudioStreamPlayer.new()
	flare_intercept_sfx.stream = preload("res://assets/audio/sfx/hit_sun.ogg")
	flare_intercept_sfx.pitch_scale = 0.6
	flare_intercept_sfx.volume_db = -4.0
	add_child(flare_intercept_sfx)
	
	catastrom_sfx = AudioStreamPlayer.new()
	if OS.has_feature("safe_audio"):
		catastrom_sfx.stream = preload("res://assets/audio/sfx/catastrom_safe.wav")
	else:
		catastrom_sfx.stream = preload("res://assets/audio/sfx/catastrom_dunk.mp3")
	catastrom_sfx.volume_db = 0.0
	add_child(catastrom_sfx)
	
	celestial_henshin_sfx = AudioStreamPlayer.new()
	celestial_henshin_sfx.stream = preload("res://assets/audio/sfx/celestial_activate.wav")
	celestial_henshin_sfx.volume_db = 0.0
	celestial_henshin_sfx.bus = "SFX_WEAPON"
	add_child(celestial_henshin_sfx)
	
	celestial_deactivate_sfx = AudioStreamPlayer.new()
	celestial_deactivate_sfx.stream = preload("res://assets/audio/sfx/celestial_deactivate.wav")
	celestial_deactivate_sfx.volume_db = 0.0
	celestial_deactivate_sfx.bus = "SFX_WEAPON"
	add_child(celestial_deactivate_sfx)
	
	celestial_slash_sfx = AudioStreamPlayer.new()
	celestial_slash_sfx.stream = preload("res://assets/audio/sfx/celestial_slash.wav")
	celestial_slash_sfx.volume_db = 1.0
	celestial_slash_sfx.bus = "SFX_WEAPON"
	add_child(celestial_slash_sfx)
	
	sfx_blade_draw = load("res://assets/audio/sfx/kitsune_blade_draw.wav")
	sfx_cannon_lock = load("res://assets/audio/sfx/kitsune_cannon_lock.ogg")
	kitsune_mode_switch_sfx = AudioStreamPlayer.new()
	kitsune_mode_switch_sfx.stream = sfx_blade_draw
	kitsune_mode_switch_sfx.volume_db = 1.0
	kitsune_mode_switch_sfx.bus = "SFX_WEAPON"
	add_child(kitsune_mode_switch_sfx)
	
	var hum_gen = AudioStreamGenerator.new()
	hum_gen.mix_rate = 44100
	
	ambient_sfx = AudioStreamPlayer.new()
	var ocean_stream = load("res://assets/audio/sfx/ocean_waves.wav")
	ambient_sfx.stream = ocean_stream
	ambient_sfx.bus = "BGM"  # Route to dedicated BGM/ambient music bus
	ambient_sfx.volume_db = -80.0  # Start silent, fade in below
	add_child(ambient_sfx)
	ambient_sfx.play()
	ambient_sfx.finished.connect(func(): ambient_sfx.play())
	# Fade in ocean ambient on title screen, delayed to not clash with PS1 startup sound
	var ocean_tw = create_tween()
	ocean_tw.tween_property(ambient_sfx, "volume_db", -8.0, 3.0).set_delay(4.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

	# Heat Haze screen distortion overlay (drawn under HUD text)
	var haze_layer = CanvasLayer.new()
	haze_layer.layer = 0 # HUD CanvasLayer is layer 1, so layer 0 is under HUD text
	add_child(haze_layer)
	
	var haze_rect = ColorRect.new()
	haze_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 0)
	haze_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	haze_mat = ShaderMaterial.new()
	haze_mat.shader = load("res://assets/heat_haze.gdshader")
	haze_mat.set_shader_parameter("heat_ratio", 1.0)
	haze_rect.material = haze_mat
	haze_layer.add_child(haze_rect)

	_build_scene()
	_build_environment()
	_update_sky(true)
	_sync_light_to_sun()
	
	# Procedural Solar Flare Shield Mesh
	sun_shield_mesh = MeshInstance3D.new()
	var shield_shape = SphereMesh.new()
	shield_shape.radius = 10.0 # Large enough to clear the sun model
	shield_shape.height = 20.0
	sun_shield_mesh.mesh = shield_shape
	
	var shield_mat = ShaderMaterial.new()
	shield_mat.shader = load("res://assets/shaders/energy_shield.gdshader")
	shield_mat.set_shader_parameter("shield_color", Color(0.2, 0.8, 1.0, 0.9))
	shield_mat.set_shader_parameter("fresnel_power", 2.5)
	shield_mat.set_shader_parameter("pulse_speed", 3.0)
	shield_mat.set_shader_parameter("pulse_intensity", 0.4)
	shield_mat.set_shader_parameter("base_alpha", 0.15)
	sun_shield_mesh.material_override = shield_mat
	sun_shield_mesh.visible = false
	if sun:
		sun.add_child(sun_shield_mesh)
	
	# Procedural Water Deflection Particles
	shield_deflect_particles = GPUParticles3D.new()
	shield_deflect_particles.emitting = false
	shield_deflect_particles.one_shot = true
	shield_deflect_particles.explosiveness = 0.85
	shield_deflect_particles.amount = 16
	shield_deflect_particles.lifetime = 0.35
	
	var deflect_pmat = ParticleProcessMaterial.new()
	deflect_pmat.direction = Vector3(0, 0, 1)
	deflect_pmat.spread = 50.0
	deflect_pmat.initial_velocity_min = 10.0
	deflect_pmat.initial_velocity_max = 22.0
	deflect_pmat.gravity = Vector3(0, -9.8, 0)
	deflect_pmat.scale_min = 0.2
	deflect_pmat.scale_max = 0.45
	deflect_pmat.color = Color(0.5, 0.9, 1.0, 0.85)
	shield_deflect_particles.process_material = deflect_pmat
	
	var deflect_mesh = SphereMesh.new()
	deflect_mesh.radius = 0.12
	deflect_mesh.height = 0.24
	var splash_mat = StandardMaterial3D.new()
	splash_mat.shading_mode = StandardMaterial3D.SHADING_MODE_UNSHADED
	splash_mat.albedo_color = Color(0.65, 0.95, 1.0, 0.9)
	splash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	deflect_mesh.material = splash_mat
	shield_deflect_particles.draw_pass_1 = deflect_mesh
	add_child(shield_deflect_particles)
	
	# Occasional Rogue Wave Spawner
	ocean_wave_timer = Timer.new()
	ocean_wave_timer.name = "OceanWaveTimer"
	ocean_wave_timer.wait_time = randf_range(12.0, 20.0)
	ocean_wave_timer.autostart = true
	ocean_wave_timer.one_shot = false
	ocean_wave_timer.timeout.connect(func():
		if is_vertical_wave_active or is_horizontal_wave_active:
			ocean_wave_timer.start(5.0) # Wait for active wave to finish
			return
			
		if water_mat and water_mat is ShaderMaterial:
			is_vertical_wave_active = true
			var target_height = randf_range(5.5, 8.0)
			var target_curl = randf_range(0.7, 0.95)
			var speed = randf_range(14.0, 18.0)
				
			var start_pos = -110.0 # Start just beyond visible water mesh edge (-100.0)
			var end_pos = 65.0 # Traverses entirely across the island (shoreline at -40, center at 0, back at +40)
			var travel_dist = end_pos - start_pos # 175.0
			var duration = travel_dist / speed
			
			# Animate the wave position smoothly across the entire beach
			water_mat.set_shader_parameter("wave_pulse_offset", start_pos)
			var w_tween = create_tween()
			w_tween.tween_method(func(v): water_mat.set_shader_parameter("wave_pulse_offset", v), start_pos, end_pos, duration)
			
			# Animate wave swelling, sustained beach wash, and gentle exit subsidence
			water_mat.set_shader_parameter("pulse_height", 0.0)
			water_mat.set_shader_parameter("pulse_curl", 0.0)
			
			var swell_tween = create_tween()
			# 1. Swell up and curl as the wave approaches the shoreline (-110.0 to -40.0)
			swell_tween.tween_method(func(v): water_mat.set_shader_parameter("pulse_height", v), 0.0, target_height, duration * 0.40).set_ease(Tween.EASE_OUT)
			swell_tween.parallel().tween_method(func(v): water_mat.set_shader_parameter("pulse_curl", v), 0.0, target_curl, duration * 0.40).set_ease(Tween.EASE_IN_OUT)
			
			# 2. Maintain full wave wash completely throughout the beach (shoreline at -40 to back beach at +35)
			swell_tween.tween_interval(duration * 0.43)
			
			# 3. Gracefully subside and uncurl as it washes off the back edge of the island (+35 to +65)
			swell_tween.tween_method(func(v): water_mat.set_shader_parameter("pulse_height", v), target_height, 0.0, duration * 0.17).set_ease(Tween.EASE_IN)
			swell_tween.parallel().tween_method(func(v): water_mat.set_shader_parameter("pulse_curl", v), target_curl, 0.0, duration * 0.17).set_ease(Tween.EASE_IN)
			
			# 4. Clean up shader parameters and release lock once wave has fully finished
			swell_tween.tween_callback(func():
				is_vertical_wave_active = false
				water_mat.set_shader_parameter("wave_pulse_offset", -1000.0)
				water_mat.set_shader_parameter("pulse_height", 0.0)
				water_mat.set_shader_parameter("pulse_curl", 0.0)
			)
			
			ocean_wave_timer.wait_time = randf_range(25.0, 40.0)
			
			# Wet sand effect
			if ground_mat:
				var t = create_tween()
				var hit_delay = ((-40.0) - start_pos) / speed # Time for wave to reach shoreline
				
				# Fade to wet (darker, lower roughness, high specular for reflections)
				t.tween_property(self, "sand_wetness", 1.0, 1.0).set_delay(hit_delay)
				
				# Stay wet while the wave washes throughout the beach, then slowly dry off
				t.tween_property(self, "sand_wetness", 0.0, 8.0).set_delay(3.0)
	)
	add_child(ocean_wave_timer)
	
	# Horizontal Background Ocean Wave Spawner
	var bg_wave_timer = Timer.new()
	bg_wave_timer.name = "BgWaveTimer"
	bg_wave_timer.wait_time = randf_range(12.0, 22.0)
	bg_wave_timer.autostart = true
	bg_wave_timer.one_shot = false
	bg_wave_timer.timeout.connect(func():
		if is_vertical_wave_active or is_horizontal_wave_active:
			bg_wave_timer.start(5.0) # Wait for active wave to finish
			return
			
		if water_mat and water_mat is ShaderMaterial:
			is_horizontal_wave_active = true
			var target_height = randf_range(4.0, 7.0)
			var speed = randf_range(18.0, 25.0)
			
			# Randomly choose left-to-right or right-to-left
			var from_left = randf() > 0.5
			var start_pos = -250.0 if from_left else 250.0
			var end_pos = 250.0 if from_left else -250.0
			var travel_dist = 500.0
			var duration = travel_dist / speed
			
			var w_tween = create_tween()
			water_mat.set_shader_parameter("bg_wave_offset", start_pos)
			w_tween.tween_method(func(v): water_mat.set_shader_parameter("bg_wave_offset", v), start_pos, end_pos, duration)
			
			water_mat.set_shader_parameter("bg_pulse_height", 0.0)
			var swell_tween = create_tween()
			swell_tween.tween_method(func(v): water_mat.set_shader_parameter("bg_pulse_height", v), 0.0, target_height, duration * 0.3).set_ease(Tween.EASE_OUT)
			swell_tween.tween_interval(duration * 0.3)
			swell_tween.tween_method(func(v): water_mat.set_shader_parameter("bg_pulse_height", v), target_height, 0.0, duration * 0.4).set_ease(Tween.EASE_IN)
			swell_tween.tween_callback(func():
				is_horizontal_wave_active = false
				water_mat.set_shader_parameter("bg_wave_offset", -1000.0)
				water_mat.set_shader_parameter("bg_pulse_height", 0.0)
			)
			
			bg_wave_timer.wait_time = randf_range(20.0, 35.0)
	)
	add_child(bg_wave_timer)


	Engine.time_scale = 1.0
	level = GameState.level
	defeat_triggered = false
	cooldown_timer = 0.0
	water_refill_count = 0
	is_measuring = true

	current_config = GameState.LEVEL_CONFIG[GameState.level]
	var cfg = current_config
	WATER_DRAIN_RATE = cfg.water_drain + GameState.WEAPONS[GameState.current_weapon_id].water_drain
	heat_regen_base = cfg.heat_regen_base
	sun_sway_amplitude = cfg.sun_sway_amplitude
	sun_sway_speed = cfg.sun_sway_speed
	sun_figure8 = cfg.sun_figure8
	is_two_phase = cfg.two_phase
	phase2_heat = cfg.phase2_heat
	phase2_triggered = false
	if GameState.is_survival_mode and GameState.current_wave % 5 == 0:
		is_two_phase = true
		phase2_heat = min(95.0, 60.0 + (GameState.current_wave * 1.0))
	
	solar_wind_enabled = cfg.get("solar_wind", false)
	wind_state = 0
	wind_timer = randf_range(WIND_IDLE_MIN, WIND_IDLE_MAX)
	wind_strength = 0.0
	wind_elapsed = 0.0
	# Level 5 gets 30% stronger, more frequent gusts
	wind_level_mult = 1.3 if GameState.level >= 5 else 1.0
	_setup_wave_wind()

	heat_regen_base = cfg.heat_regen_base
	if GameState.is_survival_mode:
		level_timer = 60.0
		wave_timer = 0.0
		heat_regen_base = 2.5 # Initial base heat for Wave 1
	else:
		level_timer = cfg.timer
	timer_running = true
	_reset_weather()

	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	hud = load("res://scenes/HUD.tscn").instantiate()
	add_child(hud)
	
	var flare_rings = Control.new()
	flare_rings.name = "FlareRings"
	flare_rings.set_script(preload("res://scripts/FlareRings.gd"))
	flare_rings.set("main_scene", self)
	var hud_control = hud.get_node_or_null("HUD")
	if hud_control:
		hud_control.add_child(flare_rings)
		var pause_screen_node = hud_control.get_node_or_null("pause_screen")
		if pause_screen_node:
			hud_control.move_child(flare_rings, pause_screen_node.get_index())
	else:
		hud.add_child(flare_rings)
	
	hud.visible = false
	gun.visible = false
	
	heat_changed.connect(hud._on_heat_changed)
	water_changed.connect(hud._on_water_changed)
	sun_defeated.connect(hud._on_sun_defeated)
	game_complete.connect(hud.show_end_screen)
	hud.game_paused.connect(_on_game_paused)
	hud.game_resumed.connect(_on_game_resumed)
	hud.weapon_changed.connect(_on_weapon_changed)
	
	if hud and current_wind_knots > 0.0:
		hud.update_wind_indicator(current_wind_knots, wind_direction, false)
	
	if GameState.is_survival_mode:
		GameState.ice_charges_remaining = GameState.bonus_ice_charges # Start with bonus ice in Endless Mode
		if hud:
			hud.update_ice_charges(GameState.ice_charges_remaining, max_survival_ice_charges + GameState.bonus_ice_charges)
			if GameState.current_wave < 2 and GameState.ice_charges_remaining <= 0:
				hud.ice_row.visible = false
	else:
		GameState.ice_charges_remaining = cfg.ice_charges + GameState.bonus_ice_charges
		if hud:
			hud.update_ice_charges(GameState.ice_charges_remaining, cfg.ice_charges + GameState.bonus_ice_charges)
		if GameState.level == 2:
			hud.show_weapon_unlock()
		elif GameState.level == 3:
			hud.show_ice_unlock()
		elif GameState.level == 4:
			if GameState.current_weapon_id != "kitsune":
				hud.show_catastrom_unlock()
		
	projectile_hit.connect(hud._on_projectile_hit)
	timer_tick.connect(hud._on_timer_tick)
	timer_expired.connect(hud._on_timer_expired)
	phase2_started.connect(hud._on_phase2_started)
	supernova_triggered.connect(hud._on_supernova_triggered)
	emit_signal("level_config_loaded", cfg.timer)
	crosshair_moved.connect(hud._on_crosshair_moved)
	hud.sensitivity_changed.connect(func(val): GameState.mouse_sensitivity = val)
	hud.reduce_motion_changed.connect(func(enabled):
		reduce_motion = enabled
		_update_post_process_settings()
		if enabled and is_instance_valid(sunspot_tween):
			sunspot_tween.kill()
			if sunspot_node: sunspot_node.scale = Vector3(1.0, 1.0, 1.0)
	)
	hud.filter_color_depth_changed.connect(func(_enabled):
		_update_post_process_settings()
	)
	hud.filter_dithering_changed.connect(func(_enabled):
		_update_post_process_settings()
	)
	hud.filter_ps1_changed.connect(func(_enabled):
		_update_post_process_settings()
	)
	hud.filter_heatwave_changed.connect(func(_enabled):
		_update_post_process_settings()
	)
	hud.gold_skin_toggled.connect(func(_enabled):
		_load_weapon_model()
	)
	mouse_sensitivity = GameState.mouse_sensitivity
	reduce_motion = GameState.reduce_motion
	current_max_temp = _get_current_max_temp()
	temperature = current_max_temp
	heat_changed.emit(temperature, current_max_temp)
	water_changed.emit(water_tank, MAX_WATER)

	shoot_loop_sfx = _create_sfx("res://assets/audio/sfx/shoot_loop.ogg", -10.0, 1, "SFX_WEAPON")
	hit_sfx = _create_sfx("res://assets/audio/sfx/hit_sun.ogg", -2.0, 2, "SFX_WEAPON")
	sun_defeated_sfx = _create_sfx("res://assets/audio/sfx/sun_defeated.ogg", 0.0, 1, "SFX_UI")
	water_empty_sfx = _create_sfx("res://assets/audio/sfx/water_empty.wav", -8.0, 1, "SFX_UI")
	sizzle_sfx = _create_sfx("res://assets/sizzle.ogg", -4.0, 2, "SFX_WEAPON")
	
	flare_impact_sfx = _create_sfx("res://assets/audio/sfx/hit_sun.ogg", -6.0, 3, "SFX_WEAPON")
	flare_impact_sfx.pitch_scale = 0.4
	
	heartbeat_sfx = AudioStreamPlayer.new()
	# Load real heartbeat audio downloaded from Wikimedia Commons
	heartbeat_sfx.stream = preload("res://assets/audio/sfx/heartbeat.wav")
	heartbeat_sfx.volume_db = 5.0
	heartbeat_sfx.pitch_scale = 1.0
	heartbeat_sfx.bus = "Master"
	add_child(heartbeat_sfx)
	
	master_bus_idx = AudioServer.get_bus_index("Master")
	var master_bus = master_bus_idx
	var has_lp = false
	for i in range(AudioServer.get_bus_effect_count(master_bus)):
		if AudioServer.get_bus_effect(master_bus, i) is AudioEffectLowPassFilter:
			has_lp = true
			master_lp_idx = i
			break
	if not has_lp:
		var lp = AudioEffectLowPassFilter.new()
		lp.cutoff_hz = 20500
		AudioServer.add_bus_effect(master_bus, lp)
		master_lp_idx = AudioServer.get_bus_effect_count(master_bus) - 1
		
	if hud and hud.has_method("_on_critical_hit"):
		critical_hit.connect(hud._on_critical_hit)

	flare_mat = StandardMaterial3D.new()
	flare_mat.albedo_color = Color(1.0, 0.35, 0.05)
	flare_mat.emission_enabled = true
	flare_mat.emission = Color(1.0, 0.45, 0.05)
	flare_mat.emission_energy_multiplier = 4.0
	
	frost_aura = GPUParticles3D.new()
	var fa_mat = ParticleProcessMaterial.new()
	fa_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	fa_mat.emission_sphere_radius = 6.0
	fa_mat.gravity = Vector3(0, -1.0, 0)
	fa_mat.scale_min = 0.2
	fa_mat.scale_max = 0.6
	var fa_mesh = BoxMesh.new()
	var fa_mmat = StandardMaterial3D.new()
	fa_mmat.albedo_color = Color(0.8, 0.9, 1.0, 0.5)
	fa_mmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fa_mesh.material = fa_mmat
	frost_aura.process_material = fa_mat
	frost_aura.draw_pass_1 = fa_mesh
	frost_aura.amount = 50
	frost_aura.lifetime = 2.0
	frost_aura.emitting = false
	if sun:
		sun.add_child(frost_aura)
		


	
	_load_weapon_model()

	if not GameState.is_retrying:
		title_screen_layer = CanvasLayer.new()
		title_screen_layer.name = "TitleScreenLayer"
		title_screen_layer.layer = 10
		title_screen_ui = load("res://scenes/TitleScreen.tscn").instantiate()
		title_screen_layer.add_child(title_screen_ui)
		add_child(title_screen_layer)
		title_screen_ui.start_game.connect(_on_title_start_game)
	else:
		GameState.is_retrying = false
		_on_title_start_game(GameState.is_survival_mode)

	# Handshake with persistent LoadingScreen on root viewport
	var persistent_loader = get_tree().root.get_node_or_null("LoadingScreen")
	if persistent_loader and persistent_loader.has_method("finish_sequence"):
		await persistent_loader.finish_sequence(level)
	else:
		var overlay = ColorRect.new()
		overlay.color = Color(0, 0, 0, 1)
		overlay.anchor_right = 1.0
		overlay.anchor_bottom = 1.0
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.z_index = 100
		add_child(overlay)
		var tw = create_tween()
		tw.tween_property(overlay, "modulate:a", 0.0, 0.3)
		tw.tween_callback(overlay.queue_free)

func _on_title_start_game(is_survival: bool) -> void:
	if title_screen_layer:
		var layer_to_free = title_screen_layer
		var tw = create_tween()
		if title_screen_ui:
			tw.tween_property(title_screen_ui, "modulate:a", 0.0, 0.5)
		tw.tween_callback(func():
			if is_instance_valid(title_screen_ui):
				title_screen_ui.queue_free()
				title_screen_ui = null
			if is_instance_valid(layer_to_free):
				layer_to_free.queue_free()
				title_screen_layer = null
		)
	elif title_screen_ui:
		var tw = create_tween()
		tw.tween_property(title_screen_ui, "modulate:a", 0.0, 0.5)
		tw.tween_callback(title_screen_ui.queue_free)
	
	# Duck ocean ambient during gameplay
	if ambient_sfx:
		var vol_tw = create_tween()
		vol_tw.tween_property(ambient_sfx, "volume_db", -20.0, 1.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	
	is_title_screen = false
	_end_overtime()
	Engine.time_scale = 1.0
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	hud._apply_language(GameState.language)
	hud.visible = true
	hud.present_wave_timer(level_timer)
	
	gun.visible = true
	gun.position.y = gun_base_pos.y - 1.0
	var gtw = create_tween()
	gtw.tween_property(gun, "position:y", gun_base_pos.y, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	
	var cam_tw = create_tween()
	cam_tw.set_parallel(true)
	cam_tw.tween_property(camera, "position", Vector3(0, 0, 5), 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	cam_tw.tween_property(camera, "rotation", Vector3.ZERO, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	cam_tw.tween_property(camera, "fov", 75.0, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	
	if GameState.is_survival_mode and GameState.current_wave > 1:
		heat_regen_base = min(26.0, 2.5 + (GameState.current_wave * 0.45))
		sun_figure8 = GameState.current_wave >= 3
		solar_wind_enabled = GameState.current_wave >= 4
		flare_spawn_timer = min(flare_spawn_timer, max(4.0, 8.0 - (GameState.current_wave * 0.25)))
		if GameState.flare_rate_mult > 1.0:
			flare_spawn_timer = max(1.2, flare_spawn_timer / GameState.flare_rate_mult)
		sun_sway_amplitude = min(8.0, 3.0 + (GameState.current_wave * 0.6))
		sun_sway_speed = min(1.3, 0.5 + (GameState.current_wave * 0.05))
		wind_level_mult = min(1.75, 1.0 + (GameState.current_wave - 4) * 0.08)
		if GameState.current_wave % 5 == 0:
			is_two_phase = true
			phase2_heat = min(95.0, 60.0 + (GameState.current_wave * 1.0))
	if GameState.is_survival_mode and hud:
		hud.update_ice_charges(GameState.ice_charges_remaining, max_survival_ice_charges + GameState.bonus_ice_charges)
		if GameState.current_wave < 2 and GameState.ice_charges_remaining <= 0:
			hud.ice_row.visible = false
	if GameState.is_survival_mode:
		_roll_wave_disruption()
	
	current_max_temp = _get_current_max_temp()
	temperature = current_max_temp
	heat_changed.emit(temperature, current_max_temp)
	heat_suppression_timer = 0.0
	heat_surge_cooldown = 4.0
	is_heat_surge_warning = false
	heat_surge_warning_timer = 0.0
	timer_running = true
	virtual_mouse_pos = get_viewport().get_visible_rect().size / 2.0
	prev_virtual_mouse_pos = virtual_mouse_pos
	if is_survival:
		_reset_weather()
	
	if GameState.level == 1 and not GameState.is_survival_mode and not GameState.has_completed_tutorial:
		if hud and hud.has_method("show_tutorial_prompt"):
			hud.show_tutorial_prompt()

# ─────────────────────────────────────────────────────────────────────────────
# Build Scene
# ─────────────────────────────────────────────────────────────────────────────
func _build_scene() -> void:
	# ── Environment ──────────────────────────────────────────────────────────
	world_env = WorldEnvironment.new()
	env_res = Environment.new()
	env_res.background_mode = Environment.BG_SKY
	
	var sky = Sky.new()
	var sky_shader_mat = ShaderMaterial.new()
	sky_shader_mat.shader = load("res://assets/summer_night_sky.gdshader")
	sky_shader_mat.set_shader_parameter("sun_heat", 1.0)
	# Store reference for runtime updates via _update_sky
	sky_mat = null  # ProceduralSkyMaterial cleared; use sky_shader_mat directly
	_sky_shader_mat = sky_shader_mat
	sky.sky_material = sky_shader_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	
	env_res.sky = sky
	
	# Ambient: warm neutral beige fill (no blue-purple tint)
	env_res.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env_res.ambient_light_color = Color(0.75, 0.65, 0.6) # Warm neutral beige
	env_res.ambient_light_sky_contribution = 0.5
	env_res.ambient_light_energy = 0.55
	
	# ── Tone Mapping — Filmic for cinematic highlight roll-off
	env_res.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env_res.tonemap_exposure = 1.15
	env_res.tonemap_white = 5.5
	
	# ── Glow — Enabled for cinematic bloom and cohesive lighting
	env_res.glow_enabled = true
	env_res.glow_intensity = 0.5
	env_res.glow_strength = 0.8
	env_res.glow_bloom = 0.1
	env_res.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env_res.glow_hdr_threshold = 1.0
	env_res.glow_hdr_scale = 1.5
	
	# ── SSAO — rich contact ambient occlusion under palm trees & model bases
	env_res.ssao_enabled = true
	env_res.ssao_radius = 1.5
	env_res.ssao_intensity = 1.8
	env_res.ssao_power = 1.2
	env_res.ssao_detail = 0.5
	env_res.ssao_horizon = 0.06
	env_res.ssao_sharpness = 0.98
	
	# ── SSIL — near-field indirect light bleeding
	env_res.ssil_enabled = true
	env_res.ssil_radius = 5.0
	env_res.ssil_intensity = 1.0
	env_res.ssil_sharpness = 0.98
	
	# ── SSR — ocean reflections
	env_res.ssr_enabled = true
	env_res.ssr_max_steps = 48
	env_res.ssr_fade_in = 0.15
	env_res.ssr_fade_out = 2.0
	env_res.ssr_depth_tolerance = 0.2
	
	# ── Volumetric Fog & Crepuscular God Rays ──
	env_res.volumetric_fog_enabled = true
	env_res.volumetric_fog_density = 0.0075 # Balanced to catch god rays without obscuring ocean
	env_res.volumetric_fog_albedo = Color(0.95, 0.68, 0.35, 1.0)
	env_res.volumetric_fog_emission = Color(0.0, 0.0, 0.0)
	env_res.volumetric_fog_emission_energy = 0.0
	env_res.volumetric_fog_gi_inject = 1.0
	env_res.volumetric_fog_anisotropy = 0.72 # Strong forward Mie scattering produces brilliant god rays toward camera
	env_res.volumetric_fog_length = 72.0
	env_res.volumetric_fog_sky_affect = 0.25
	
	# Color grading
	env_res.adjustment_enabled = true
	env_res.adjustment_brightness = 1.0
	env_res.adjustment_contrast = 1.12
	env_res.adjustment_saturation = 1.08
	
	world_env.environment = env_res
	add_child(world_env)
	
	# Main DirectionalLight (Key Light / Sun) — high resolution, soft penumbra shadows
	dir_light = DirectionalLight3D.new()
	dir_light.light_color = Color(1.0, 0.75, 0.35)  # Warm golden
	dir_light.light_energy = 1.35
	dir_light.light_volumetric_fog_energy = 1.7 # Punchy radiant sunbeams
	dir_light.light_specular = 0.0 # Prevent shiny reflection spots on the sand
	dir_light.shadow_enabled = true
	dir_light.shadow_blur = 3.5
	dir_light.shadow_bias = 0.03
	dir_light.shadow_normal_bias = 2.0
	dir_light.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	dir_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	dir_light.directional_shadow_max_distance = 55.0
	dir_light.directional_shadow_blend_splits = true
	add_child(dir_light)
	
	# Enable high quality soft shadow filtering
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	
	# Fill Light (Soft Warm Shadow Fill — prevents harsh purple cast)
	var fill_light = DirectionalLight3D.new()
	fill_light.light_color = Color(0.55, 0.45, 0.4) # Soft warm shadow fill
	fill_light.light_energy = 0.4
	fill_light.position = Vector3(0, 5, 20)
	fill_light.shadow_enabled = false
	fill_light.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	add_child(fill_light)
	fill_light.look_at(Vector3.ZERO, Vector3.UP)

	# ── ReflectionProbe — wide-field ocean reflections
	var ref_probe = ReflectionProbe.new()
	ref_probe.position = Vector3(0, 2.5, -20)           # Above ocean midpoint
	ref_probe.size = Vector3(60, 6, 80)                  # Wide X/Z, shallow Y
	ref_probe.update_mode = ReflectionProbe.UPDATE_ALWAYS
	ref_probe.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	ref_probe.interior = false
	ref_probe.enable_shadows = true
	add_child(ref_probe)

	# ── Camera ───────────────────────────────────────────────────────────────
	camera = Camera3D.new()
	camera.position = Vector3(0, 0, 5)
	add_child(camera)
	
	# ── Celestial Tails & Hydro-Cannon (Fox Nine Awakening) ───────────────────
	celestial_tails = CelestialTails.new()
	celestial_tails.name = "CelestialTails"
	camera.add_child(celestial_tails)
	
	celestial_hydro_cannon = CelestialHydroCannon.new()
	celestial_hydro_cannon.name = "CelestialHydroCannon"
	add_child(celestial_hydro_cannon)
	
	celestial_hydro_blade = CelestialHydroBladeScript.new()
	celestial_hydro_blade.name = "CelestialHydroBlade"
	add_child(celestial_hydro_blade)
	
	# ── Solar Convergence Manager (Regad Omega Boss Mechanics) ────────────────
	solar_convergence_mgr = SolarConvergenceManagerScript.new()
	solar_convergence_mgr.name = "SolarConvergenceManager"
	add_child(solar_convergence_mgr)
	solar_convergence_mgr.drone_destroyed.connect(_on_solar_drone_destroyed)
	solar_convergence_mgr.drone_shattered_by_ice.connect(_on_solar_drone_ice_shattered)
	solar_convergence_mgr.convergence_completed.connect(shatter_drone_shield)
	solar_convergence_mgr.solar_driver_equipped.connect(_on_solar_driver_equipped)
	solar_convergence_mgr.harmonic_tether_severed.connect(_on_harmonic_tether_severed)
	solar_convergence_mgr.harmonic_matrix_collapsed.connect(_on_harmonic_matrix_collapsed)
	solar_convergence_mgr.interceptor_destroyed.connect(_on_interceptor_destroyed)
	solar_convergence_mgr.swarm_started.connect(func(tot: int, harm: bool, teth: int):
		if hud and hud.has_method("show_boss_drone_telemetry"):
			hud.show_boss_drone_telemetry(tot, harm, teth)
	)
	solar_convergence_mgr.swarm_cleared.connect(func():
		if hud and hud.has_method("hide_boss_drone_telemetry"):
			hud.hide_boss_drone_telemetry()
	)
	
	# ── Weather Rain Particles ───────────────────────────────────────────────
	weather_rain_particles = GPUParticles3D.new()
	weather_rain_particles.name = "RainStorm"
	
	var rain_mat = StandardMaterial3D.new()
	rain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_mat.albedo_color = Color(0.6, 0.8, 1.0, 0.4)
	rain_mat.emission_enabled = true
	rain_mat.emission = Color(0.3, 0.5, 0.8)
	rain_mat.emission_energy_multiplier = 0.2
	rain_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	var rain_mesh = QuadMesh.new()
	rain_mesh.size = Vector2(0.04, 1.2)
	rain_mesh.material = rain_mat
	
	weather_rain_particles.draw_pass_1 = rain_mesh
	weather_rain_particles.amount = 800
	weather_rain_particles.lifetime = 1.0
	weather_rain_particles.fixed_fps = 60
	weather_rain_particles.visibility_aabb = AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100))
	
	var rain_proc = ParticleProcessMaterial.new()
	rain_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	rain_proc.emission_box_extents = Vector3(40.0, 2.0, 40.0)
	rain_proc.direction = Vector3(0, -1, 0)
	rain_proc.spread = 5.0
	rain_proc.initial_velocity_min = 35.0
	rain_proc.initial_velocity_max = 45.0
	rain_proc.gravity = Vector3(0, -20.0, 0)
	weather_rain_particles.process_material = rain_proc
	
	camera.add_child(weather_rain_particles)
	weather_rain_particles.position = Vector3(0, 15, 0)
	weather_rain_particles.emitting = false

	# ── Fireflies ────────────────────────────────────────────────────────────
	fireflies_particles = GPUParticles3D.new()
	fireflies_particles.name = "Fireflies"
	
	var ff_mesh = ArrayMesh.new()
	var st = SurfaceTool.new()
	
	# Bug Body
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body_box = BoxMesh.new()
	body_box.size = Vector3(0.05, 0.1, 0.05)
	st.append_from(body_box, 0, Transform3D(Basis(), Vector3(0, 0.03, 0)))
	st.generate_normals()
	ff_mesh = st.commit(ff_mesh)
	var body_mat = StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.1, 0.1, 0.1)
	ff_mesh.surface_set_material(0, body_mat)
	
	# Glowing Butt
	st.clear()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var butt_box = BoxMesh.new()
	butt_box.size = Vector3(0.06, 0.06, 0.06)
	st.append_from(butt_box, 0, Transform3D(Basis(), Vector3(0, -0.04, 0)))
	st.generate_normals()
	ff_mesh = st.commit(ff_mesh)
	var butt_mat = StandardMaterial3D.new()
	butt_mat.albedo_color = Color(1.0, 0.8, 0.2)
	butt_mat.emission_enabled = true
	butt_mat.emission = Color(1.0, 0.8, 0.2)
	butt_mat.emission_energy_multiplier = 3.0
	ff_mesh.surface_set_material(1, butt_mat)
	
	var ff_proc = ParticleProcessMaterial.new()
	ff_proc.particle_flag_align_y = true # Make bugs point in the direction they fly!
	ff_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	ff_proc.emission_box_extents = Vector3(15.0, 1.0, 10.0) # Spread across the beach
	ff_proc.direction = Vector3(0, 1, 0)
	ff_proc.spread = 20.0
	ff_proc.initial_velocity_min = 0.2
	ff_proc.initial_velocity_max = 0.6
	ff_proc.gravity = Vector3(0, 0.1, 0)
	ff_proc.scale_min = 0.5
	ff_proc.scale_max = 1.2
	
	var ff_gradient = Gradient.new()
	ff_gradient.add_point(0.0, Color(1.0, 0.9, 0.4, 0.0))
	ff_gradient.add_point(0.2, Color(1.0, 0.9, 0.4, 1.0))
	ff_gradient.add_point(0.8, Color(1.0, 0.5, 0.1, 1.0))
	ff_gradient.add_point(1.0, Color(1.0, 0.5, 0.1, 0.0))
	var ff_gradient_tex = GradientTexture1D.new()
	ff_gradient_tex.gradient = ff_gradient
	ff_proc.color_ramp = ff_gradient_tex
	
	fireflies_particles.process_material = ff_proc
	fireflies_particles.draw_pass_1 = ff_mesh
	fireflies_particles.amount = 50
	fireflies_particles.lifetime = 8.0
	fireflies_particles.explosiveness = 0.0
	fireflies_particles.randomness = 1.0
	fireflies_particles.visibility_aabb = AABB(Vector3(-20, -5, -20), Vector3(40, 20, 40))
	
	add_child(fireflies_particles)
	fireflies_particles.position = Vector3(0, -1.0, 5.0) # Down near the sand, slightly back
	fireflies_particles.emitting = true

	_build_ambient_motes()


	# ── Animated Drifting Low-Poly 3D Cloud Layer ───────────────────────────
	var cloud_layer_script = load("res://scripts/CloudLayer.gd")
	if cloud_layer_script:
		var clouds_node = Node3D.new()
		clouds_node.name = "CloudLayer"
		clouds_node.set_script(cloud_layer_script)
		add_child(clouds_node)
		cloud_layer = clouds_node

	# ── Circling Low-Poly Seagulls ──────────────────────────────────────────
	var seagull_script = load("res://scripts/SeagullLayer.gd")
	if seagull_script:
		var gulls = Node3D.new()
		gulls.name = "SeagullLayer"
		gulls.set_script(seagull_script)
		add_child(gulls)
		seagull_layer = gulls

	blasts = Node3D.new()
	add_child(blasts)

	# ── Sun ──────────────────────────────────────────────────────────────────
	sun = Node3D.new()
	sun.position = sun_base_pos
	add_child(sun)

	var sun_model_instance = load("res://assets/models/sun_lowpoly.glb").instantiate()
	sun.add_child(sun_model_instance)
	sun_model_instance.scale = Vector3(0.32, 0.32, 0.32) # Increased Sun size by ~25%
	sun_mesh = _setup_sun_mesh_and_material(sun_model_instance)
	
	if solar_convergence_mgr:
		solar_convergence_mgr.setup(sun, camera)
	
	# Ray material (transparency-enabled for dynamic heat fading)
	sun_ray_mat = StandardMaterial3D.new()
	sun_ray_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sun_ray_mat.albedo_color = Color(1.0, 0.84, 0.3, 0.95)
	sun_ray_mat.emission_enabled = true
	sun_ray_mat.emission = Color(1.0, 0.72, 0.2)
	sun_ray_mat.emission_energy_multiplier = 1.4
	sun_ray_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	sun_rays_node = Node3D.new()
	sun.add_child(sun_rays_node)
	
	# Stylized Low-Poly Corona Ring (matches retro arcade 3D aesthetic)
	var corona_mesh = TorusMesh.new()
	corona_mesh.inner_radius = 3.35
	corona_mesh.outer_radius = 3.65
	corona_mesh.rings = 24
	corona_mesh.ring_segments = 8
	
	sun_corona_mesh = MeshInstance3D.new()
	sun_corona_mesh.mesh = corona_mesh
	sun_corona_mesh.material_override = sun_ray_mat
	sun_corona_mesh.rotation.x = PI / 2.0 # Face camera
	sun.add_child(sun_corona_mesh)
	
	# ── Coronal Halo & Concentric Heat Ripples (Atmospheric Solar Aura) ──
	sky_god_rays_mat = ShaderMaterial.new()
	sky_god_rays_mat.shader = load("res://assets/shaders/god_rays.gdshader")
	sky_god_rays_mat.set_shader_parameter("ray_color", Color(1.0, 0.86, 0.45, 0.38))
	sky_god_rays_mat.set_shader_parameter("heat_ratio", 1.0)
	sky_god_rays_mat.set_shader_parameter("wave_speed", 2.2)
	
	sky_god_rays_node = Node3D.new()
	sky_god_rays_node.position = Vector3(0, 0, -0.8) # Sits smoothly behind sun core
	sun.add_child(sky_god_rays_node)
	
	sky_god_rays_mesh = MeshInstance3D.new()
	sky_god_rays_mesh.mesh = _build_god_rays_mesh()
	sky_god_rays_mesh.material_override = sky_god_rays_mat
	sky_god_rays_node.add_child(sky_god_rays_mesh)
	
	sun_shatter_particles = GPUParticles3D.new()
	sun_shatter_particles.emitting = false
	sun_shatter_particles.amount = 120
	sun_shatter_particles.lifetime = 2.0
	sun_shatter_particles.visibility_aabb = AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100))
	
	var shatter_mat = ParticleProcessMaterial.new()
	shatter_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	shatter_mat.emission_sphere_radius = 5.0
	shatter_mat.direction = Vector3(0, 1, 0)
	shatter_mat.spread = 180.0
	shatter_mat.initial_velocity_min = 15.0
	shatter_mat.initial_velocity_max = 30.0
	shatter_mat.gravity = Vector3(0, 8.0, 0) # chunks float up slightly then fall or fly out
	shatter_mat.scale_min = 0.5
	shatter_mat.scale_max = 2.0
	sun_shatter_particles.process_material = shatter_mat
	
	var chunk_mesh = BoxMesh.new()
	chunk_mesh.size = Vector3(1.5, 1.5, 1.5)
	sun_shatter_particles.draw_pass_1 = chunk_mesh
	sun_shatter_particles.material_override = sun_ray_mat
	add_child(sun_shatter_particles)

 
	var sun_light = OmniLight3D.new()
	sun_light.light_color = Color(1.0, 0.7, 0.3)
	sun_light.light_energy = 2.0
	sun_light.light_specular = 0.0 # Prevent shiny reflection spots on the sand
	sun_light.omni_range = 30.0
	sun.add_child(sun_light)
	
	var face_sprite = Sprite3D.new()
	face_sprite.name = "SunFace"
	face_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	face_sprite.pixel_size = 0.08
	face_sprite.position = Vector3(0, 0, 3.4)
	face_sprite.no_depth_test = true
	face_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	sun.add_child(face_sprite)
	sun_face = face_sprite
	
	face_textures = {
		"angry":        _draw_face("angry"),
		"annoyed":      _draw_face("annoyed"),
		"neutral":      _draw_face("neutral"),
		"happy":        _draw_face("happy"),
		"dizzy":        _draw_face("dizzy"),
		"wince":        _draw_face("wince"),
		"crit_pain":    _draw_face("crit_pain"),
		"charging":     _draw_face("charging"),
		"dread":        _draw_face("dread"),
		"driver_smirk": _draw_face("driver_smirk"),
		"driver_fury":  _draw_face("driver_fury"),
		"overtime_shock": _draw_face("overtime_shock"),
	}
	sun_face.texture = face_textures["angry"]
	
	# ── Sunspot / White-Hot Critical Heat Vent Target ──────────────────
	# Balanced 1.6m White-Hot Core + Fiery Orange Outer Rim
	var spot_core_mesh = CylinderMesh.new()
	spot_core_mesh.top_radius = 0.9
	spot_core_mesh.bottom_radius = 1.2
	spot_core_mesh.height = 0.15
	
	var spot_mat = StandardMaterial3D.new()
	spot_mat.albedo_color = Color(1.0, 0.98, 0.8) # White-hot core
	spot_mat.emission_enabled = true
	spot_mat.emission = Color(1.0, 0.95, 0.7) # Intense golden-white glow
	spot_mat.emission_energy_multiplier = 5.0
	spot_mat.roughness = 0.1
	
	sunspot_node = MeshInstance3D.new()
	sunspot_node.mesh = spot_core_mesh
	sunspot_node.material_override = spot_mat
	
	# Outer Fiery Rim Ring
	var spot_rim_mesh = TorusMesh.new()
	spot_rim_mesh.inner_radius = 1.1
	spot_rim_mesh.outer_radius = 1.6
	spot_rim_mesh.rings = 18
	spot_rim_mesh.ring_segments = 8
	
	var rim_mat = StandardMaterial3D.new()
	rim_mat.albedo_color = Color(1.0, 0.35, 0.05) # Fiery orange-red
	rim_mat.emission_enabled = true
	rim_mat.emission = Color(1.0, 0.35, 0.05)
	rim_mat.emission_energy_multiplier = 4.0
	
	var rim_inst = MeshInstance3D.new()
	rim_inst.mesh = spot_rim_mesh
	rim_inst.material_override = rim_mat
	sunspot_node.add_child(rim_inst)
	
	# Continuous Steam Geyser Plume rising from vent location
	var vent_geyser = GPUParticles3D.new()
	var vg_mat = ParticleProcessMaterial.new()
	vg_mat.direction = Vector3(0, 1, 0)
	vg_mat.spread = 20.0
	vg_mat.initial_velocity_min = 3.0
	vg_mat.initial_velocity_max = 6.0
	vg_mat.gravity = Vector3(0, 6.0, 0) # Rises up into sky
	vg_mat.scale_min = 0.4
	vg_mat.scale_max = 1.6
	var vg_mesh = SphereMesh.new()
	vg_mesh.radius = 0.4
	vg_mesh.height = 0.8
	var vg_mesh_mat = StandardMaterial3D.new()
	vg_mesh_mat.albedo_color = Color(1.0, 1.0, 0.9, 0.6) # Bright steam plume
	vg_mesh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vg_mesh.material = vg_mesh_mat
	vent_geyser.process_material = vg_mat
	vent_geyser.draw_pass_1 = vg_mesh
	vent_geyser.amount = 20
	vent_geyser.lifetime = 0.9
	sunspot_node.add_child(vent_geyser)

	# Warm White-Hot OmniLight
	var spot_light = OmniLight3D.new()
	spot_light.light_color = Color(1.0, 0.9, 0.6)
	spot_light.light_energy = 5.0
	spot_light.omni_range = 12.0
	sunspot_node.add_child(spot_light)
	
	sun.add_child(sunspot_node)
	_relocate_sunspot()
	
	# Splash particles (vibrant cyan water splash drops falling down)
	particles = GPUParticles3D.new()
	var p_mat = ParticleProcessMaterial.new()
	p_mat.direction = Vector3(0, 1, 0)
	p_mat.spread = 60.0
	p_mat.initial_velocity_min = 5.0
	p_mat.initial_velocity_max = 10.0
	p_mat.gravity = Vector3(0, -12.0, 0) # drops down quickly
	p_mat.scale_min = 0.2
	p_mat.scale_max = 0.5
	var p_mesh = SphereMesh.new()
	p_mesh.radius = 0.3
	p_mesh.height = 0.6
	var p_mesh_mat = StandardMaterial3D.new()
	p_mesh_mat.albedo_color = Color(0.0, 0.8, 1.0, 0.7) # Cyan water drops
	p_mesh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	p_mesh_mat.emission_enabled = true
	p_mesh_mat.emission = Color(0.0, 0.4, 0.6)
	p_mesh_mat.emission_energy_multiplier = 0.5
	p_mesh.material = p_mesh_mat
	particles.process_material = p_mat
	particles.draw_pass_1 = p_mesh
	particles.emitting = false
	particles.one_shot = true
	particles.explosiveness = 0.8
	particles.amount = 20
	particles.lifetime = 0.8
	sun.add_child(particles)

	# Steam evaporation particles (expanding white steam clouds rising up)
	steam_particles = GPUParticles3D.new()
	var s_mat = ParticleProcessMaterial.new()
	s_mat.direction = Vector3(0, 1, 0)
	s_mat.spread = 45.0
	s_mat.initial_velocity_min = 2.0
	s_mat.initial_velocity_max = 4.0
	s_mat.gravity = Vector3(0, 6.0, 0) # rises up quickly
	s_mat.scale_min = 0.4
	s_mat.scale_max = 1.6
	var s_mesh = SphereMesh.new()
	s_mesh.radius = 0.4
	s_mesh.height = 0.8
	var s_mesh_mat = StandardMaterial3D.new()
	s_mesh_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.4) # Soft white steam cloud
	s_mesh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s_mesh.material = s_mesh_mat
	steam_particles.process_material = s_mat
	steam_particles.draw_pass_1 = s_mesh
	steam_particles.emitting = false
	steam_particles.one_shot = true
	steam_particles.explosiveness = 0.85
	steam_particles.amount = 15
	steam_particles.lifetime = 1.2
	sun.add_child(steam_particles)
	
	# High Heat Steam effect
	high_heat_steam = GPUParticles3D.new()
	var hh_mat = ParticleProcessMaterial.new()
	hh_mat.direction = Vector3(0, 1, 0)
	hh_mat.spread = 60.0
	hh_mat.initial_velocity_min = 2.0
	hh_mat.initial_velocity_max = 5.0
	hh_mat.gravity = Vector3(0, 4.0, 0)
	hh_mat.scale_min = 0.5
	hh_mat.scale_max = 2.0
	var hh_mesh = SphereMesh.new()
	hh_mesh.radius = 0.5
	hh_mesh.height = 1.0
	var hh_mesh_mat = StandardMaterial3D.new()
	hh_mesh_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.35)
	hh_mesh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hh_mesh.material = hh_mesh_mat
	high_heat_steam.process_material = hh_mat
	high_heat_steam.draw_pass_1 = hh_mesh
	high_heat_steam.emitting = false
	high_heat_steam.one_shot = false
	high_heat_steam.amount = 40
	high_heat_steam.lifetime = 1.5
	sun.add_child(high_heat_steam)
	
	# Dynamic Sun Sizzle Steam Plume (Water stream contact point on Sun's surface)
	sun_sizzle_steam = GPUParticles3D.new()
	sun_sizzle_steam.name = "SunSizzleSteam"
	sun_sizzle_steam.top_level = true
	sun_sizzle_process_mat = ParticleProcessMaterial.new()
	sun_sizzle_process_mat.direction = Vector3(0, 1, 0)
	sun_sizzle_process_mat.spread = 55.0
	sun_sizzle_process_mat.initial_velocity_min = 2.5
	sun_sizzle_process_mat.initial_velocity_max = 5.0
	sun_sizzle_process_mat.gravity = Vector3(0, 6.0, 0)
	sun_sizzle_process_mat.scale_min = 0.5
	sun_sizzle_process_mat.scale_max = 1.3
	sun_sizzle_process_mat.damping_min = 1.0
	sun_sizzle_process_mat.damping_max = 2.5
	
	var sizzle_mesh = SphereMesh.new()
	sizzle_mesh.radius = 0.35
	sizzle_mesh.height = 0.7
	sun_sizzle_mesh_mat = StandardMaterial3D.new()
	sun_sizzle_mesh_mat.albedo_color = Color(0.95, 0.98, 1.0, 0.38)
	sun_sizzle_mesh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sun_sizzle_mesh_mat.shading_mode = StandardMaterial3D.SHADING_MODE_UNSHADED
	sizzle_mesh.material = sun_sizzle_mesh_mat
	
	sun_sizzle_steam.process_material = sun_sizzle_process_mat
	sun_sizzle_steam.draw_pass_1 = sizzle_mesh
	sun_sizzle_steam.emitting = false
	sun_sizzle_steam.one_shot = false
	sun_sizzle_steam.amount = 32
	sun_sizzle_steam.lifetime = 0.7
	add_child(sun_sizzle_steam)
	
	# Water splash particles pool
	for i in range(10):
		var splash = GPUParticles3D.new()
		var sp_mat = ParticleProcessMaterial.new()
		sp_mat.direction = Vector3(0, 1, 0)
		sp_mat.spread = 70.0
		sp_mat.initial_velocity_min = 4.0
		sp_mat.initial_velocity_max = 8.0
		sp_mat.gravity = Vector3(0, -12.0, 0)
		sp_mat.scale_min = 0.1
		sp_mat.scale_max = 0.3
		var sp_mesh = SphereMesh.new()
		sp_mesh.radius = 0.2
		sp_mesh.height = 0.4
		var sp_mesh_mat = StandardMaterial3D.new()
		sp_mesh_mat.albedo_color = Color(0.2, 0.7, 1.0, 0.8)
		sp_mesh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sp_mesh_mat.emission_enabled = true
		sp_mesh_mat.emission = Color(0.1, 0.4, 0.6)
		sp_mesh_mat.emission_energy_multiplier = 0.5
		sp_mesh.material = sp_mesh_mat
		splash.process_material = sp_mat
		splash.draw_pass_1 = sp_mesh
		splash.emitting = false
		splash.one_shot = true
		splash.explosiveness = 0.95
		splash.amount = 25
		splash.lifetime = 0.6
		add_child(splash)
		splash_particles_pool.append(splash)

	# Flare explosion & ember particles pool (replaces per-explosion heap allocations)
	for i in range(8):
		var poof = GPUParticles3D.new()
		var pmat = ParticleProcessMaterial.new()
		pmat.direction = Vector3(0, 1, 0)
		pmat.spread = 180.0
		pmat.initial_velocity_min = 5.0
		pmat.initial_velocity_max = 10.0
		pmat.gravity = Vector3(0, 2.0, 0)
		pmat.scale_min = 0.5
		pmat.scale_max = 1.5
		
		var mesh = BoxMesh.new()
		mesh.size = Vector3(0.5, 0.5, 0.5)
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 1.0, 1.0, 0.6)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.6, 0.1) # Fiery orange sparks
		mat.emission_energy_multiplier = 3.0
		mesh.material = mat
		
		poof.process_material = pmat
		poof.draw_pass_1 = mesh
		poof.emitting = false
		poof.one_shot = true
		poof.explosiveness = 1.0
		poof.amount = 15
		poof.lifetime = 0.5
		add_child(poof)
		flare_explosion_pool.append(poof)

		var embers = GPUParticles3D.new()
		var e_mat = ParticleProcessMaterial.new()
		e_mat.direction = Vector3(0, 1, 0)
		e_mat.spread = 180.0
		e_mat.initial_velocity_min = 7.0
		e_mat.initial_velocity_max = 13.0
		e_mat.damping_min = 4.0
		e_mat.damping_max = 7.0
		e_mat.gravity = Vector3(0, -2.5, 0)
		e_mat.scale_min = 0.4
		e_mat.scale_max = 0.9
		
		var ember_mesh = QuadMesh.new()
		ember_mesh.size = Vector2(0.12, 0.12)
		var ember_mat = StandardMaterial3D.new()
		ember_mat.albedo_color = Color(1.0, 0.9, 0.4, 0.95) # Radiant gold
		ember_mat.emission_enabled = true
		ember_mat.emission = Color(1.0, 0.75, 0.2) # Warm gold-amber bloom
		ember_mat.emission_energy_multiplier = 5.0
		ember_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		ember_mesh.material = ember_mat
		
		embers.process_material = e_mat
		embers.draw_pass_1 = ember_mesh
		embers.emitting = false
		embers.one_shot = true
		embers.explosiveness = 0.95
		embers.amount = 28
		embers.lifetime = 0.65
		add_child(embers)
		flare_ember_pool.append(embers)
 
	# ── Gun ──────────────────────────────────────────────────────────────────
	gun = Node3D.new()
	gun.position = gun_base_pos
	add_child(gun)
	
	muzzle = Marker3D.new()
	muzzle.name = "Muzzle"
	muzzle.position = Vector3(0, 0.15, -1.25)
	gun.add_child(muzzle)
	
	
	# Water spray particles (attached to gun)
	gun_spray = GPUParticles3D.new()
	var g_mat = ParticleProcessMaterial.new()
	g_mat.direction = Vector3(0, 0, -1)
	g_mat.spread = 8.0
	g_mat.initial_velocity_min = 20.0
	g_mat.initial_velocity_max = 30.0
	g_mat.gravity = Vector3(0, -5.0, 0)
	# Tumbling behavior
	g_mat.angle_min = 0.0
	g_mat.angle_max = 360.0
	
	# Scale animation curve for juicy pop-and-shrink effect
	var scale_curve = Curve.new()
	scale_curve.add_point(Vector2(0, 0.5))
	scale_curve.add_point(Vector2(0.2, 1.2))
	scale_curve.add_point(Vector2(1.0, 0.0))
	var scale_tex = CurveTexture.new()
	scale_tex.curve = scale_curve
	g_mat.scale_curve = scale_tex
	
	# Low-poly tumbling cubes for water
	var g_mesh = BoxMesh.new()
	g_mesh.size = Vector3(0.15, 0.15, 0.15)
	
	var g_mesh_mat = StandardMaterial3D.new()
	g_mesh_mat.albedo_color = Color(0.2, 0.9, 1.0, 0.8) # 10% Accent: Brighter Vibrant Cyan Water
	g_mesh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	g_mesh_mat.emission_enabled = true
	g_mesh_mat.emission = Color(0.1, 0.5, 0.7)
	g_mesh_mat.emission_energy_multiplier = 0.5
	g_mesh.material = g_mesh_mat
	gun_spray.process_material = g_mat
	gun_spray.draw_pass_1 = g_mesh
	gun_spray.emitting = false
	gun_spray.amount = 100
	gun_spray.lifetime = 1.0
	gun_spray.position = Vector3(0, 0.15, -1.2) # Adjusted for blaster.glb barrel tip
	gun.add_child(gun_spray)


func _find_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node
	for child in node.get_children():
		var found = _find_mesh(child)
		if found:
			return found
	return null

func _build_environment() -> void:
	var env_node = Node3D.new()
	add_child(env_node)
	
	# Create Water (Ocean)
	var ocean = MeshInstance3D.new()
	var plane_water = PlaneMesh.new()
	plane_water.size = Vector2(200, 200)
	ocean.mesh = plane_water
	var ocean_mat = StandardMaterial3D.new()
	ocean_mat.albedo_color = Color(0.1, 0.45, 0.7, 0.8) # Soft tropical blue ocean
	ocean_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ocean_mat.roughness = 0.1
	ocean.material_override = ocean_mat
	ocean.position = Vector3(0, -3.8, 0)
	env_node.add_child(ocean)
	# Base island (Cylinder for a flat surface)
	var ground_mesh = CylinderMesh.new()
	ground_mesh.top_radius = 40.0
	ground_mesh.bottom_radius = 40.0
	ground_mesh.height = 2.0
	
	# Stylized PBR Sand Textures (Poly Haven Coast Sand 01)
	var sand_diff = load("res://assets/Textures/sand/coast_sand_01_diff_1k.jpg")
	var sand_rough = load("res://assets/Textures/sand/coast_sand_01_rough_1k.exr")
	
	ground_mat = StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.95, 0.88, 0.75) # Warm sunset tint on the sand
	ground_mat.albedo_texture = sand_diff
	ground_mat.uv1_scale = Vector3(16.0, 16.0, 16.0) # Tile the 1k texture to maintain crispness
	ground_mat.roughness = 1.0
	ground_mat.roughness_texture = sand_rough
	ground_mat.metallic_specular = 0.0 # Remove all environmental reflections so the sand looks dry and grainy
	
	ground_mat.emission_enabled = true
	ground_mat.emission = Color(0.95, 0.88, 0.75)
	ground_mat.emission_energy_multiplier = 0.15
	
	# Normal Map detail
	ground_mat.normal_enabled = false
	ground_mat.detail_enabled = false
	ground_mesh.material = ground_mat
	var ground = MeshInstance3D.new()
	ground.mesh = ground_mesh
	ground.position = Vector3(0, -3.0, 0) # Top of cylinder at Y = -2.0
	env_node.add_child(ground)
	ground.create_trimesh_collision()
	
	# Water
	var water_mesh = PlaneMesh.new()
	water_mesh.size = Vector2(200, 200)
	water_mesh.subdivide_width = 80
	water_mesh.subdivide_depth = 80
	
	water_mat = ShaderMaterial.new()
	water_mat.shader = load("res://assets/stylized_water.gdshader")
	water_mat.set_shader_parameter("wave_pulse_offset", -1000.0)
	water_mat.set_shader_parameter("pulse_height", 0.0)
	water_mat.set_shader_parameter("pulse_curl", 0.0)
	water_mat.set_shader_parameter("bg_wave_offset", -1000.0)
	water_mat.set_shader_parameter("bg_pulse_height", 0.0)
	water_mat.set_shader_parameter("sun_heat", 1.0)
	water_mat.set_shader_parameter("sun_position", sun_base_pos)
	
	water_mesh.material = water_mat
	var water = MeshInstance3D.new()
	water.mesh = water_mesh
	water.position = Vector3(0, -4.0, 0)
	env_node.add_child(water)
	
	var palm_tall = load("res://ultimate-stylized-nature/prefabs/palm_tree_1.tscn")
	var palm_short = load("res://ultimate-stylized-nature/prefabs/palm_tree_2.tscn")
	var rock_a = load("res://ultimate-stylized-nature/prefabs/rock_1.tscn")
	var rock_b = load("res://ultimate-stylized-nature/prefabs/rock_2.tscn")
	var bush = load("res://ultimate-stylized-nature/prefabs/bush_large.tscn")
	var grass = load("res://ultimate-stylized-nature/prefabs/grass_large.tscn")
	var flower = load("res://ultimate-stylized-nature/prefabs/flower_1_clump.tscn")
	
	# Scatter foliage and props
	seed("summer_nights".hash())
	
	for i in range(125):
		var x = randf_range(4.0, 40.0) # Right side only
		var z = randf_range(-40.0, 5.0)
		
		var dist_from_center = Vector2(x, z).length()
		if dist_from_center > 36.0: continue
		
		var y_pos = -2.0 # Flat cylinder top
		
		var prop_type = randf()
		var scale_mult = randf_range(1.0, 2.5)
		var rot = randf_range(0, 360)
		
		for side in [1.0, -1.0]:
			var prop: Node3D
			if prop_type > 0.95: prop = palm_tall.instantiate()
			elif prop_type > 0.90: prop = palm_short.instantiate()
			elif prop_type > 0.85: prop = rock_a.instantiate()
			elif prop_type > 0.80: prop = rock_b.instantiate()
			elif prop_type > 0.70: prop = bush.instantiate()
			elif prop_type > 0.35: prop = grass.instantiate()
			else: prop = flower.instantiate()
			
			prop.position = Vector3(x * side, y_pos, z)
			prop.rotation_degrees = Vector3(0, rot * side, 0) # Mirror rotation
			prop.scale = Vector3(scale_mult, scale_mult, scale_mult)
			
			if prop_type > 0.80:
				_add_collision_to_prop(prop)
				
			env_node.add_child(prop)
	
	# Set Dressing: Asset Clumping (Biomes) for deliberate level design
	var num_groves = 6
	for g in range(num_groves):
		var grove_x = randf_range(8.0, 35.0) # Right side only
		var grove_z = randf_range(-35.0, 4.0) 
		
		var props_in_grove = randi_range(12, 18)
		for i in range(props_in_grove):

			var angle = randf_range(0, TAU)
			var rad = randf_range(0.0, 6.0) # Cluster radius
			var x = grove_x + cos(angle) * rad
			var z = grove_z + sin(angle) * rad
			
			if z > 2.0: continue # Prevent bleeding too close
			if z < 0.0 and abs(x) < 4.5: continue # Keep central lane perfectly clear
			
			var dist_from_center = Vector2(x, z).length()
			if dist_from_center > 36.0: continue # Don't fall in water
			
			var y_drop = (40.0 - sqrt(max(0.0, 1600.0 - dist_from_center * dist_from_center))) * 0.1
			var y_pos = -2.0 - y_drop
			
			var r = randf()
			var scale_mult = randf_range(1.5, 3.5)
			var rot = randf_range(0, 360)
			
			for side in [1.0, -1.0]:
				var prop
				var current_scale = scale_mult
				if r > 0.8: prop = palm_tall.instantiate()
				elif r > 0.6: prop = palm_short.instantiate()
				elif r > 0.4: prop = rock_a.instantiate()
				elif r > 0.2: prop = rock_b.instantiate()
				else: 
					prop = bush.instantiate()
					current_scale *= 1.2
				
				prop.position = Vector3(x * side, y_pos, z)
				prop.rotation_degrees = Vector3(0, rot * side, 0)
				prop.scale = Vector3(current_scale, current_scale, current_scale)
				
				if r > 0.2:
					_add_collision_to_prop(prop)
					
				if r > 0.6 or r <= 0.2:
					foliage_props.append(prop)
					
				env_node.add_child(prop)
		
func _build_ambient_motes() -> void:
	ambient_motes_particles = GPUParticles3D.new()
	ambient_motes_particles.name = "AmbientMotes"
	
	var quad = QuadMesh.new()
	quad.size = Vector2(0.06, 0.06)
	
	ambient_motes_mat = StandardMaterial3D.new()
	ambient_motes_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ambient_motes_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ambient_motes_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	ambient_motes_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	ambient_motes_mat.albedo_color = Color(1.0, 0.80, 0.35, 0.85) # Solar heat ember
	quad.material = ambient_motes_mat
	
	var proc = ParticleProcessMaterial.new()
	proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc.emission_box_extents = Vector3(12.0, 4.0, 10.0)
	proc.direction = Vector3(0.0, 1.0, 0.1)
	proc.spread = 45.0
	proc.initial_velocity_min = 0.2
	proc.initial_velocity_max = 0.6
	proc.gravity = Vector3(0.0, 0.10, -0.04) # Lazy rising convection drift
	proc.scale_min = 0.5
	proc.scale_max = 1.3
	
	var scale_curve = Curve.new()
	scale_curve.add_point(Vector2(0.0, 0.0))
	scale_curve.add_point(Vector2(0.2, 1.0))
	scale_curve.add_point(Vector2(0.8, 1.0))
	scale_curve.add_point(Vector2(1.0, 0.0))
	var scale_tex = CurveTexture.new()
	scale_tex.curve = scale_curve
	proc.scale_curve = scale_tex
	
	ambient_motes_particles.process_material = proc
	ambient_motes_particles.draw_pass_1 = quad
	ambient_motes_particles.amount = 65
	ambient_motes_particles.lifetime = 6.0
	ambient_motes_particles.explosiveness = 0.0
	ambient_motes_particles.randomness = 0.8
	ambient_motes_particles.visibility_aabb = AABB(Vector3(-15, -5, -20), Vector3(30, 15, 30))
	
	add_child(ambient_motes_particles)
	ambient_motes_particles.position = Vector3(0, 1.0, -6.0)
	ambient_motes_particles.emitting = true


func _relocate_sunspot() -> void:
	sunspot_timer = 4.5
	var offset_x = randf_range(-2.0, 2.0)
	var offset_y = randf_range(-2.0, 2.0)
	var R = 3.3
	var offset_z = sqrt(max(0.2, R * R - offset_x * offset_x - offset_y * offset_y))
	sunspot_local_pos = Vector3(offset_x, offset_y, offset_z)
	if sunspot_node:
		sunspot_node.position = sunspot_local_pos
		sunspot_node.look_at(sunspot_node.global_position + sunspot_local_pos.normalized(), Vector3.UP)
		sunspot_node.rotate_object_local(Vector3(1, 0, 0), PI / 2.0)
		
		if is_instance_valid(sunspot_tween): sunspot_tween.kill()
		sunspot_node.scale = Vector3(1.0, 1.0, 1.0)
		if not reduce_motion:
			sunspot_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			sunspot_tween.tween_property(sunspot_node, "scale", Vector3(1.25, 1.25, 1.25), 0.5)
			sunspot_tween.tween_property(sunspot_node, "scale", Vector3(1.0, 1.0, 1.0), 0.5)

func _spawn_solar_flare() -> void:
	var lvl = float(GameState.level)
	if active_weather == "coronal_eclipse":
		flare_spawn_timer = randf_range(1.2, 2.2) # High-intensity coronal barrage
	elif active_weather == "eclipse":
		flare_spawn_timer = randf_range(2.0, 3.2) # Measured shadow flare pacing
	elif GameState.is_survival_mode:
		var floor_t = max(4.0, 8.0 - (GameState.current_wave * 0.25))
		flare_spawn_timer = randf_range(floor_t, floor_t + 2.0)
	else:
		flare_spawn_timer = randf_range(12.0 - lvl, 15.0 - lvl)
		
	if GameState.flare_rate_mult > 1.0:
		flare_spawn_timer = max(1.2, flare_spawn_timer / GameState.flare_rate_mult)
		
	var flare_count = 1
	if GameState.is_survival_mode and GameState.current_wave >= 10:
		flare_count = 2 if GameState.current_wave < 15 else 3
		
	for i in range(flare_count):
		var target_pos = Vector3(randf_range(-8.0, 8.0), -1.0, randf_range(1.0, 5.0))
		var duration = randf_range(3.8, 4.4) # Comfortable 4-second readable flight duration
		if active_weather == "coronal_eclipse":
			duration = randf_range(1.4, 2.0) # Ultra-fast coronal prominence ejections!
		elif active_weather == "eclipse":
			duration = randf_range(2.0, 2.6) # Swift shadow flares
		_create_flare_node(target_pos, duration)
		
	if sizzle_sfx and not sizzle_sfx.playing:
		sizzle_sfx.play()

func _create_flare_node(target_pos: Vector3, duration: float) -> void:
	var flare_root = Node3D.new()
	
	# Low-Poly Solar Mass Cluster (5 overlapping low-poly spheres matching CloudLayer style)
	var puff_offsets = [
		Vector3(0, 0, 0),
		Vector3(0.6, 0.2, 0.1),
		Vector3(-0.5, -0.2, -0.1),
		Vector3(0.2, 0.4, -0.2),
		Vector3(-0.3, -0.3, 0.2)
	]
	
	for offset in puff_offsets:
		var mesh_inst = MeshInstance3D.new()
		var sphere = SphereMesh.new()
		sphere.radius = randf_range(0.6, 1.0)
		sphere.height = sphere.radius * 2.0
		sphere.radial_segments = 8
		sphere.rings = 6
		mesh_inst.mesh = sphere
		if active_weather == "coronal_eclipse":
			var coronal_mat = StandardMaterial3D.new()
			coronal_mat.albedo_color = Color(0.12, 0.0, 0.18)
			coronal_mat.emission_enabled = true
			coronal_mat.emission = Color(1.0, 0.20, 0.95) # Intense neon magenta
			coronal_mat.emission_energy_multiplier = 5.0
			mesh_inst.material_override = coronal_mat
		elif active_weather == "eclipse":
			var shadow_mat = StandardMaterial3D.new()
			shadow_mat.albedo_color = Color(0.06, 0.08, 0.14) # Obsidian / midnight navy
			shadow_mat.emission_enabled = true
			shadow_mat.emission = Color(0.25, 0.42, 0.72) # Lunar shadow glow
			shadow_mat.emission_energy_multiplier = 2.8
			mesh_inst.material_override = shadow_mat
		else:
			mesh_inst.material_override = flare_mat
		mesh_inst.position = offset
		flare_root.add_child(mesh_inst)
		
	flare_root.visible = false
		
	var flare_spin_speed = Vector3(randf_range(-2.0, 2.0), randf_range(1.0, 3.0), randf_range(-2.0, 2.0))

	# Fiery OmniLight Aura
	var f_light = OmniLight3D.new()
	if active_weather == "coronal_eclipse":
		f_light.light_color = Color(1.0, 0.20, 0.90)
		f_light.light_energy = 5.0
	elif active_weather == "eclipse":
		f_light.light_color = Color(0.35, 0.50, 0.85)
		f_light.light_energy = 2.8
	else:
		f_light.light_color = Color(1.0, 0.55, 0.1)
		f_light.light_energy = 3.5
	f_light.omni_range = 8.0
	flare_root.add_child(f_light)

	# Embers trail
	var trail = GPUParticles3D.new()
	var t_mat = ParticleProcessMaterial.new()
	t_mat.direction = Vector3(0, 0, 1)
	t_mat.spread = 40.0
	t_mat.initial_velocity_min = 2.0
	t_mat.initial_velocity_max = 6.0
	t_mat.scale_min = 0.3
	t_mat.scale_max = 0.9
	var t_mesh = SphereMesh.new()
	t_mesh.radius = 0.3
	t_mesh.height = 0.6
	var t_mesh_mat = StandardMaterial3D.new()
	if active_weather == "coronal_eclipse":
		t_mesh_mat.albedo_color = Color(0.5, 0.05, 0.8)
		t_mesh_mat.emission_enabled = true
		t_mesh_mat.emission = Color(1.0, 0.25, 0.95)
		t_mesh_mat.emission_energy_multiplier = 5.0
	elif active_weather == "eclipse":
		t_mesh_mat.albedo_color = Color(0.1, 0.15, 0.3)
		t_mesh_mat.emission_enabled = true
		t_mesh_mat.emission = Color(0.30, 0.45, 0.80)
		t_mesh_mat.emission_energy_multiplier = 3.2
	else:
		t_mesh_mat.albedo_color = Color(1.0, 0.5, 0.1)
		t_mesh_mat.emission_enabled = true
		t_mesh_mat.emission = Color(1.0, 0.6, 0.1)
		t_mesh_mat.emission_energy_multiplier = 4.0
	t_mesh.material = t_mesh_mat
	trail.process_material = t_mat
	trail.draw_pass_1 = t_mesh
	trail.amount = 16
	flare_root.add_child(trail)
	
	add_child(flare_root)
	flare_root.global_position = sun.global_position
	
	var start_pos = sun.global_position
	active_flares.append({
		"node": flare_root,
		"start_pos": start_pos,
		"target_pos": target_pos,
		"progress": 0.0,
		"duration": duration,
		"spin": flare_spin_speed,
		"hp": 1.0,
		"charge_timer": 0.6
	})
		
	if sizzle_sfx and not sizzle_sfx.playing:
		sizzle_sfx.play()

func _update_flares(delta: float) -> void:
	var to_remove = []
	for flare in active_flares:
		var node = flare["node"] as Node3D
		if not is_instance_valid(node):
			to_remove.append(flare)
			continue
			
		if "charge_timer" in flare and flare["charge_timer"] > 0.0:
			flare["charge_timer"] -= delta
			node.global_position = sun.global_position
			if flare["charge_timer"] <= 0.0:
				node.visible = true
				flare["start_pos"] = sun.global_position
			continue
			
		flare["progress"] += delta / (flare["duration"] as float)
		var p = flare["progress"] as float
		
		# Tumbling spin rotation
		var spin = flare["spin"] as Vector3
		node.rotation += spin * delta
		
		if p >= 1.0:
			if steam_particles:
				steam_particles.global_position = node.global_position
				steam_particles.restart()
				
			var progression = GameState.current_wave if GameState.is_survival_mode else GameState.level
			var heat_dmg = min(12.0, 4.0 + (progression - 1) * 1.0)
			temperature = min(current_max_temp, temperature + heat_dmg)
			heat_changed.emit(temperature, current_max_temp)
			_vibrate(0.5, 0.0, 0.2)
			
			# Visceral Consequences
			shake(0.4, 0.2) # Screen shake (respects reduce_motion)
			if flare_impact_sfx:
				flare_impact_sfx.play()
			audio_duck_timer = 1.0
			
			# Gameplay Penalties (Missed Intercept)
			combo_timer = 0.0
			if combo_active:
				combo_active = false
			combo_grace_timer = 0.0
			
			var water_drain_pct = min(0.20, 0.10 + (progression - 1) * 0.015)
			water_tank = max(0.0, water_tank - (MAX_WATER * water_drain_pct))
			water_changed.emit(water_tank, MAX_WATER)
			
			var flash_tw = create_tween()
			if reduce_motion:
				# Gentle warming
				heat_flash_mix = 0.15
				flash_tw.tween_property(self, "heat_flash_mix", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
			else:
				# Sharp searing blast
				heat_flash_mix = 0.6
				flash_tw.tween_property(self, "heat_flash_mix", 0.0, 0.3).set_trans(Tween.TRANS_EXPO)
				
			node.queue_free()
			to_remove.append(flare)
		else:
			var curr_pos = (flare["start_pos"] as Vector3).lerp(flare["target_pos"] as Vector3, p)
			curr_pos.y += sin(p * PI) * 6.0
			node.global_position = curr_pos
			
	for f in to_remove:
		active_flares.erase(f)

# ─────────────────────────────────────────────────────────────────────────────
# Solar Disruptions (Normal Wave Micro-Events)
# ─────────────────────────────────────────────────────────────────────────────
func _roll_wave_disruption() -> void:
	disruption_event_type = "none"
	disruption_trigger_time = -1.0
	disruption_has_triggered = false
	is_thermal_barrier_active = false
	flare_barrage_remaining = 0
	
	if not GameState.is_survival_mode:
		return
	if GameState.current_wave < 6:
		return
	if GameState.current_wave % 5 == 0:
		return # Boss waves feature dedicated shield & drone matrix mechanics
		
	# Normal wave disruption chance: starts at 40%, scales up to 60% by wave 40
	var chance = clampf(0.40 + (GameState.current_wave - 6) * 0.008, 0.40, 0.60)
	if randf() < chance:
		var events = ["thermal_barrier", "flare_barrage"]
		disruption_event_type = events[randi() % events.size()]
		# Trigger between 4.5 and 8.0 seconds into the wave
		disruption_trigger_time = randf_range(4.5, 8.0)

func _process_solar_disruptions(delta: float) -> void:
	if not GameState.is_survival_mode or GameState.current_wave < 6:
		return
	if GameState.current_wave % 5 == 0:
		return
	if not timer_running or defeat_triggered or game_over or is_title_screen:
		return
	if is_catastrom_active:
		return

	# Handle countdown to trigger disruption
	if not disruption_has_triggered and disruption_trigger_time > 0.0:
		if not is_sun_frozen:
			disruption_trigger_time -= delta
			if disruption_trigger_time <= 0.0:
				disruption_has_triggered = true
				if disruption_event_type == "thermal_barrier":
					_trigger_thermal_barrier()
				elif disruption_event_type == "flare_barrage":
					_trigger_flare_barrage()
				disruption_event_type = "none"

	# Handle active Thermal Barrier countdown
	if is_thermal_barrier_active:
		thermal_barrier_timer -= delta
		if thermal_barrier_timer <= 0.0:
			_end_thermal_barrier(false)

	# Handle active Flare Barrage spawning sequence
	if flare_barrage_remaining > 0:
		flare_barrage_spawn_interval -= delta
		if flare_barrage_spawn_interval <= 0.0:
			_spawn_barrage_flare()

func _trigger_thermal_barrier() -> void:
	if is_sun_shielded or is_drone_shield_active:
		return
	is_thermal_barrier_active = true
	is_sun_shielded = true
	thermal_barrier_timer = randf_range(6.5, 8.0)
	
	if sun_shield_mesh:
		var mat = sun_shield_mesh.material_override as ShaderMaterial
		if mat:
			mat.set_shader_parameter("shield_color", Color(0.2, 0.8, 1.0, 0.9))
			mat.set_shader_parameter("ripple_color_tint", Vector3(0.6, 0.95, 1.0))
			mat.set_shader_parameter("shield_opacity", 0.0)
		sun_shield_mesh.scale = Vector3.ZERO
		sun_shield_mesh.visible = true
		var tw = create_tween().set_parallel()
		tw.tween_property(sun_shield_mesh, "scale", Vector3.ONE, 0.55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
		if mat:
			tw.tween_method(func(v): mat.set_shader_parameter("shield_opacity", v), 0.0, 1.0, 0.35).set_ease(Tween.EASE_IN)
	
	if is_instance_valid(shield_spawn_sfx):
		shield_spawn_sfx.pitch_scale = randf_range(1.05, 1.15)
		shield_spawn_sfx.play()
		
	if hud and hud.has_method("show_thermal_barrier_alert"):
		hud.show_thermal_barrier_alert()

func _end_thermal_barrier(silent: bool = false) -> void:
	if not is_thermal_barrier_active and not (is_sun_shielded and not is_drone_shield_active and (GameState.current_wave % 5 != 0)):
		return
	is_thermal_barrier_active = false
	is_sun_shielded = false
	
	if sun_shield_mesh:
		if silent or not sun_shield_mesh.visible:
			sun_shield_mesh.visible = false
			sun_shield_mesh.scale = Vector3.ONE
		else:
			# Gentle dissolve animation when barrier naturally times out
			var mat = sun_shield_mesh.material_override as ShaderMaterial
			var tw = create_tween().set_parallel()
			tw.tween_property(sun_shield_mesh, "scale", Vector3.ONE * 0.85, 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			if mat:
				tw.tween_method(func(v): mat.set_shader_parameter("shield_opacity", v), 1.0, 0.0, 0.4).set_ease(Tween.EASE_OUT)
			tw.chain().tween_callback(func():
				if is_instance_valid(sun_shield_mesh):
					sun_shield_mesh.visible = false
					sun_shield_mesh.scale = Vector3.ONE
					if mat:
						mat.set_shader_parameter("shield_opacity", 1.0)
			)
			if is_instance_valid(sizzle_sfx):
				sizzle_sfx.pitch_scale = 0.8
				sizzle_sfx.play()

func _trigger_flare_barrage() -> void:
	var count = 5
	if GameState.current_wave >= 40:
		count = 7
	elif GameState.current_wave >= 20:
		count = 6
	flare_barrage_remaining = count
	flare_barrage_spawn_interval = 0.1
	
	# Visual cue: brief sun expansion pulse
	if sun:
		var pulse_tw = create_tween()
		pulse_tw.tween_property(sun, "scale", Vector3.ONE * 1.15, 0.18).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		pulse_tw.tween_property(sun, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	if hud and hud.has_method("show_flare_barrage_alert"):
		hud.show_flare_barrage_alert()

func _spawn_barrage_flare() -> void:
	flare_barrage_remaining -= 1
	flare_barrage_spawn_interval = randf_range(0.35, 0.45)
	
	var target_pos = Vector3(randf_range(-8.5, 8.5), -1.0, randf_range(1.0, 5.0))
	var duration = randf_range(3.6, 4.2)
	_create_flare_node(target_pos, duration)
	
	if sizzle_sfx:
		sizzle_sfx.pitch_scale = randf_range(1.15, 1.45)
		sizzle_sfx.play()

func _process_heat_warning(_delta: float) -> void:
	if is_title_screen or game_over or temperature < 85.0:
		if is_heat_critical:
			is_heat_critical = false
			if is_instance_valid(heat_warning_tween): heat_warning_tween.kill()
			heat_warning_tween = create_tween().set_parallel(true)
			heat_warning_tween.tween_property(self, "heat_vignette_color", Color(0, 0, 0, 0), 1.0)
			if master_lp_idx >= 0:
				var lp = AudioServer.get_bus_effect(master_bus_idx, master_lp_idx)
				heat_warning_tween.tween_property(lp, "cutoff_hz", 20500.0, 1.0)
		return

	if temperature >= 85.0 and not is_heat_critical:
		is_heat_critical = true
		if is_instance_valid(heat_warning_tween): heat_warning_tween.kill()
		heat_warning_tween = create_tween().set_parallel(true)
		
		if master_lp_idx >= 0:
			var lp = AudioServer.get_bus_effect(master_bus_idx, master_lp_idx)
			heat_warning_tween.tween_property(lp, "cutoff_hz", 1500.0, 1.0)
			
		if reduce_motion:
			heat_warning_tween.tween_property(self, "heat_vignette_color", Color(0.8, 0.0, 0.0, 0.45), 1.0)
		else:
			# Sequence for pulsing (set_parallel false for this part)
			heat_warning_tween = create_tween()
			heat_warning_tween.tween_property(self, "heat_vignette_color", Color(0.8, 0.0, 0.0, 0.45), 0.6).set_trans(Tween.TRANS_SINE)
			heat_warning_tween.tween_property(self, "heat_vignette_color", Color(0.8, 0.0, 0.0, 0.2), 0.6).set_trans(Tween.TRANS_SINE)
			heat_warning_tween.set_loops()
			
			var lp = AudioServer.get_bus_effect(master_bus_idx, master_lp_idx)
			var par_tween = create_tween()
			par_tween.tween_property(lp, "cutoff_hz", 1500.0, 1.0)
		
	# Heartbeat audio logic - trigger every 1.2s when pulsing
	if is_heat_critical and not reduce_motion and heartbeat_sfx:
		var time = Time.get_ticks_msec() / 1000.0
		# Simple modulo check to play roughly every 1.2 seconds (matching the 1.2s total pulse loop)
		if fmod(time, 1.2) < 0.1 and not heartbeat_sfx.playing:
			heartbeat_sfx.play()

# ─────────────────────────────────────────────────────────────────────────────
# Main loop
# ─────────────────────────────────────────────────────────────────────────────
func _process(delta: float) -> void:
	if hud and "lose_screen" in hud and hud.lose_screen != null and hud.lose_screen.visible:
		return

	if audio_duck_timer > 0.0:
		audio_duck_timer -= delta
		AudioServer.set_bus_volume_db(master_bus_idx, -12.0)
	else:
		var current_db = AudioServer.get_bus_volume_db(master_bus_idx)
		if current_db < 0.0:
			AudioServer.set_bus_volume_db(master_bus_idx, lerp(current_db, 0.0, delta * 3.0))

	_process_heat_warning(delta)
	
	if GameState.current_weapon_id == "kitsune":
		_process_kitsune_visuals(delta)
	else:
		_process_blaster_water_reservoir(delta)
	
	# Celestial Awakening countdown, infinite reservoir & creation aura
	if is_celestial_awakened:
		if GameState.current_weapon_id != "kitsune":
			end_celestial_awakening()
		else:
			celestial_awakened_timer -= delta
			water_tank = MAX_WATER
			can_shoot = true
			_process_creation_aura(delta)
			if hud and hud.has_method("update_celestial_awakening"):
				hud.update_celestial_awakening(celestial_awakened_timer, 15.0)
			if celestial_awakened_timer <= 0.0:
				end_celestial_awakening()
	
	if celestial_hydro_blade:
		var blade_aura_active = is_celestial_awakened and GameState.current_weapon_id == "kitsune" and GameState.kitsune_mode == "blade"
		celestial_hydro_blade.set_blade_active(blade_aura_active, gun)
	
	if blade_slash_cooldown > 0.0:
		blade_slash_cooldown -= delta
	if shield_deflect_cooldown > 0.0:
		shield_deflect_cooldown -= delta
	if shield_ripple_time < 2.0:
		shield_ripple_time += delta
		if sun_shield_mesh and sun_shield_mesh.material_override:
			sun_shield_mesh.material_override.set_shader_parameter("hit_time", shield_ripple_time)
	
	var has_active_drones = (solar_convergence_mgr and solar_convergence_mgr.get_active_drone_count() > 0)
	var shield_needed = false
	if solar_convergence_mgr and solar_convergence_mgr.has_method("is_harmonic_shield_active"):
		shield_needed = solar_convergence_mgr.is_harmonic_shield_active()
	else:
		shield_needed = has_active_drones

	if shield_needed:
		# Golden Drone Shield is active while any orbital drones (or harmonic tethers) live!
		if not is_sun_shielded or not is_drone_shield_active:
			is_sun_shielded = true
			is_drone_shield_active = true
			if sun_shield_mesh:
				var mat = sun_shield_mesh.material_override as ShaderMaterial
				if mat:
					var init_col = Color(1.0, 0.82, 0.18, 0.95)
					if solar_convergence_mgr and solar_convergence_mgr.has_method("get_harmonic_shield_tint"):
						init_col = solar_convergence_mgr.get_harmonic_shield_tint()
					mat.set_shader_parameter("shield_color", init_col)
					mat.set_shader_parameter("ripple_color_tint", Vector3(init_col.r, init_col.g, init_col.b))
					mat.set_shader_parameter("shield_opacity", 0.0)
				sun_shield_mesh.scale = Vector3.ZERO
				sun_shield_mesh.visible = true
				var tw = create_tween().set_parallel()
				tw.tween_property(sun_shield_mesh, "scale", Vector3.ONE, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
				if mat:
					tw.tween_method(func(v): mat.set_shader_parameter("shield_opacity", v), 0.0, 1.0, 0.4).set_ease(Tween.EASE_IN)
			if is_instance_valid(shield_spawn_sfx):
				shield_spawn_sfx.pitch_scale = 1.15
				shield_spawn_sfx.play()
		else:
			# Dynamic harmonic chromatic resonance tinting while shield is up
			if is_drone_shield_active and sun_shield_mesh and sun_shield_mesh.visible:
				if solar_convergence_mgr and solar_convergence_mgr.has_method("get_harmonic_shield_tint"):
					var h_tint = solar_convergence_mgr.get_harmonic_shield_tint()
					var mat = sun_shield_mesh.material_override as ShaderMaterial
					if mat:
						mat.set_shader_parameter("shield_color", h_tint)
						mat.set_shader_parameter("ripple_color_tint", Vector3(h_tint.r, h_tint.g, h_tint.b))
	else:
		if is_drone_shield_active:
			is_drone_shield_active = false
			is_sun_shielded = false
			if sun_shield_mesh:
				sun_shield_mesh.visible = false
				sun_shield_mesh.scale = Vector3.ONE

		# Standard Boss Wave Cyan Shield (only on pre-Wave 30 boss encounters; Wave 30+ features Solar Driver & Drones)
		var is_boss_wave = (GameState.current_wave % 5 == 0)
		if GameState.is_survival_mode and GameState.current_wave >= 15 and is_boss_wave and GameState.current_wave < 30:
			if not is_sun_shielded:
				sun_shield_cooldown -= delta
				if sun_shield_cooldown <= 0.0:
					is_sun_shielded = true
					if sun_shield_mesh:
						var mat = sun_shield_mesh.material_override as ShaderMaterial
						if mat:
							mat.set_shader_parameter("shield_color", Color(0.2, 0.8, 1.0, 0.9))
							mat.set_shader_parameter("ripple_color_tint", Vector3(0.6, 0.95, 1.0))
							mat.set_shader_parameter("shield_opacity", 0.0)
						sun_shield_mesh.scale = Vector3.ZERO
						sun_shield_mesh.visible = true
						var tw = create_tween().set_parallel()
						tw.tween_property(sun_shield_mesh, "scale", Vector3.ONE, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
						if mat:
							tw.tween_method(func(v): mat.set_shader_parameter("shield_opacity", v), 0.0, 1.0, 0.4).set_ease(Tween.EASE_IN)
					if is_instance_valid(shield_spawn_sfx):
						shield_spawn_sfx.pitch_scale = randf_range(0.98, 1.02)
						shield_spawn_sfx.play()
		elif not is_thermal_barrier_active:
			if is_sun_shielded:
				is_sun_shielded = false
				if sun_shield_mesh:
					sun_shield_mesh.visible = false
					sun_shield_mesh.scale = Vector3.ONE
	
	if game_over:
		if is_instance_valid(shoot_loop_sfx):
			shoot_loop_sfx.stop()
		return
	if hud and (hud.settings_screen.visible or (hud.get("filters_screen") and hud.filters_screen.visible) or hud.credits_screen.visible or hud.pause_screen.visible):
		if gun_spray: gun_spray.emitting = false
		is_shooting = false
		timer_running = false
		if is_instance_valid(shoot_loop_sfx):
			shoot_loop_sfx.stop()
		return
		
	var is_wheel_open = hud and hud.weapon_wheel.active
	timer_running = true
	
	if is_title_screen:
		title_cam_angle += 0.3 * delta  # time accumulator (not a rotation angle)
		var swing = sin(title_cam_angle) * 0.52  # ±~30° arc in radians
		var cam_dist = 4.5
		# Bring camera slightly down, but look towards the sun, not straight up
		camera.position = Vector3(sin(swing) * cam_dist, 0.4, cos(swing) * cam_dist)
		camera.look_at(Vector3(0, 1.8, -10.0), Vector3.UP)
		camera.fov = 65.0 # Slightly tighter FOV, not too extreme
		
		# Slowly drift the sun and clouds
		if sun_mesh:
			sun_mesh.rotation.y += 0.2 * delta
		if sun_rays_node:
			sun_rays_node.rotation.z += 0.1 * delta
		if sky_god_rays_node:
			sky_god_rays_node.rotation.z = sin(title_cam_angle * 0.4) * 0.03
		return

	if timer_running and not defeat_triggered:
		if is_sun_frozen:
			sun_freeze_timer -= delta
			if sun_freeze_timer <= 0.0:
				is_sun_frozen = false
				if frost_aura:
					frost_aura.emitting = false
				if post_process_mat:
					var tw_frost = create_tween()
					tw_frost.tween_method(func(v): post_process_mat.set_shader_parameter("frost_mix", v), 1.0, 0.0, 0.5)
				if sun_mat:
					var tw = create_tween()
					tw.tween_property(sun_mat, "albedo_color", Color(1.0, 1.0, 1.0), 0.5)
					tw.parallel().tween_property(sun_mat, "emission", Color(1.0, 0.7, 0.2), 0.5)
				if sun_ray_mat:
					var tw2 = create_tween()
					tw2.tween_property(sun_ray_mat, "emission", Color(1.0, 0.5, 0.1), 0.5)
					
		var spd_mult = 0.0 if is_sun_frozen else 1.0
		sun_time += delta * spd_mult
		
		if not is_overtime:
			level_timer -= delta
			timer_tick.emit(level_timer)
			if level_timer <= 0.0:
				level_timer = 0.0
				if _is_boss_encounter() and GameState.current_score > 0:
					_start_overtime()
				else:
					_trigger_supernova_loss()
		else:
			timer_tick.emit(0.0)
			overtime_elapsed += delta
			var burn_rate: float = maxf(800.0, float(GameState.current_score) * 0.08) * (1.0 + overtime_elapsed * 0.25)
			overtime_burn_accumulator += burn_rate * delta
			var burn_points: int = int(overtime_burn_accumulator)
			if burn_points > 0:
				overtime_burn_accumulator -= float(burn_points)
				GameState.current_score = maxi(0, GameState.current_score - burn_points)
				overtime_score_burned += burn_points
				GameState.emit_signal("score_updated", GameState.current_score)
				if hud and hud.has_method("update_overtime_score_burn"):
					hud.update_overtime_score_burn(GameState.current_score, burn_points)
			
			if GameState.current_score <= 0:
				if hud and "was_bankruptcy_defeat" in hud:
					hud.was_bankruptcy_defeat = true
				_end_overtime()
				_trigger_supernova_loss()
			
		GameState.total_run_time += delta
		if GameState.is_survival_mode:
			GameState.survival_time += delta
			wave_timer += delta
			
			if wave_timer < 10.0:
				heat_regen_base = 2.0 # The Release
			else:
				heat_regen_base = min(26.0, 2.5 + (GameState.current_wave * 0.45)) # Balanced Tension (smooth curve capped at 26.0)
			
			if is_two_phase and phase2_triggered:
				heat_regen_base *= 1.15 # The Boss Phase is aggressive but beatable

		
		if not is_wheel_open:
			# Relocate sunspot on timer
			if sunspot_node:
				sunspot_timer -= delta
				if sunspot_timer <= 0.0:
					_relocate_sunspot()
				
				# Coronal Eclipse Sunspot Cloaking & Illumination
				var s_mat = sunspot_node.material_override as StandardMaterial3D if is_instance_valid(sunspot_node) else null
				if active_weather == "coronal_eclipse":
					if s_mat: s_mat.emission = Color(0.95, 0.35, 1.0) # Violet weakpoint
					if sunspot_illumination_timer > 0.0:
						sunspot_illumination_timer -= delta
						var ill_ratio = clamp(sunspot_illumination_timer / 1.0, 0.0, 1.0)
						sunspot_node.visible = true
						if s_mat: s_mat.emission_energy_multiplier = lerpf(0.0, 6.0, ill_ratio)
						var sl = sunspot_node.get_node_or_null("OmniLight3D")
						if sl:
							sl.light_color = Color(0.95, 0.35, 1.0)
							sl.light_energy = lerpf(0.0, 6.0, ill_ratio)
					else:
						sunspot_node.visible = false
						if s_mat: s_mat.emission_energy_multiplier = 0.0
						var sl = sunspot_node.get_node_or_null("OmniLight3D")
						if sl: sl.light_energy = 0.0
				else:
					if not sunspot_node.visible:
						sunspot_node.visible = true
					if s_mat:
						if active_weather == "eclipse":
							s_mat.emission = Color(0.85, 0.95, 1.0) # Cold lunar diamond-ring weakpoint
							s_mat.emission_energy_multiplier = 5.5
						else:
							s_mat.emission = Color(1.0, 0.95, 0.7) # Normal golden-white glow
							s_mat.emission_energy_multiplier = 5.0
					var sl = sunspot_node.get_node_or_null("OmniLight3D")
					if sl:
						sl.light_color = Color(0.85, 0.95, 1.0) if active_weather == "eclipse" else Color(1.0, 0.95, 0.7)
						sl.light_energy = 5.0
		
			# Solar flare spawn & movement
			flare_spawn_timer -= delta
			if flare_spawn_timer <= 0.0:
				_spawn_solar_flare()
			_update_flares(delta)
			_process_solar_disruptions(delta)
			
			# Weather system logic
			if active_weather == "none":
				weather_blend = max(0.0, weather_blend - delta * 1.5)
				if weather_timer > 0.0 and timer_running:
					weather_timer -= delta
					if (active_weather == "eclipse" or active_weather == "coronal_eclipse") and hud and hud.has_method("update_eclipse_timer"):
						hud.update_eclipse_timer(weather_timer)
					if weather_timer <= 0.0:
						_start_weather_event()
			else:
				weather_blend = min(1.0, weather_blend + delta * 1.5)
				if weather_duration > 0.0 and timer_running:
					weather_duration -= delta
					if weather_duration <= 0.0:
						_end_weather_event()
				
	# Weather Mechanics
	if active_weather == "rain":
		temperature = max(0.0, temperature - 5.0 * delta)
		water_tank = min(MAX_WATER, water_tank + 25.0 * delta)
	elif active_weather == "eclipse":
		# Cold Stasis: Sun actively cools down by 2.0°/s under the moon's shadow
		temperature = max(0.0, temperature - 2.0 * delta)
		
	# Dynamic Wind Sway on tropical foliage
	var wind_t = Time.get_ticks_msec() * 0.001
	var hazard_bend = 0.0
	if current_wind_knots > 0.0:
		var ambient_intensity = clamp(current_wind_knots / 50.0, 0.0, 1.0)
		hazard_bend = ambient_intensity * wind_direction * -0.07 # Subtle ambient lean matching prevailing wind
		if solar_wind_enabled and wind_state == 2:
			var surge_intensity = clamp(wind_strength / 280.0, 0.0, 1.0)
			hazard_bend += surge_intensity * wind_direction * -0.16 # Aggressive whipping during active solar surge
		
	for f_prop in foliage_props:
		if is_instance_valid(f_prop):
			# Gentle ambient sway
			var sway_z = sin(wind_t * 1.6 + f_prop.position.x * 0.1) * 0.055
			var sway_x = cos(wind_t * 1.2 + f_prop.position.z * 0.1) * 0.03
			
			# Add violent hazard bend + jitter
			if hazard_bend != 0.0:
				sway_z += hazard_bend + (sin(wind_t * 18.0 + f_prop.position.x) * 0.02 * abs(hazard_bend))
				
			f_prop.rotation.z = sway_z
			f_prop.rotation.x = sway_x
		
	# Dynamic Firefly Weather Reactions
	if is_instance_valid(fireflies_particles) and fireflies_particles.process_material:
		var ff_mat = fireflies_particles.process_material as ParticleProcessMaterial
		
		# 1. Rain (Hide)
		var target_ratio = 1.0
		if active_weather == "rain":
			target_ratio = 0.0
		fireflies_particles.amount_ratio = lerp(fireflies_particles.amount_ratio, target_ratio, delta * 0.5)
		
		# 2. Eclipse (Glow Brighter)
		var target_energy = 3.0
		if active_weather == "eclipse" or active_weather == "coronal_eclipse":
			target_energy = 8.0
		var mesh = fireflies_particles.draw_pass_1 as ArrayMesh
		if mesh:
			var mat = mesh.surface_get_material(1) as StandardMaterial3D
			if mat:
				mat.emission_energy_multiplier = lerp(mat.emission_energy_multiplier, target_energy, delta * 2.0)
				
		# 3. Solar & Atmospheric Winds (Sway)
		var target_gravity = Vector3(0, 0.1, 0)
		if current_wind_knots > 0.0:
			var base_drift = wind_direction * (current_wind_knots / 16.0)
			if wind_state == 2 and solar_wind_enabled:
				base_drift *= 2.0
			target_gravity.x = base_drift
		ff_mat.gravity = ff_mat.gravity.lerp(target_gravity, delta * 2.0)

	if is_instance_valid(ambient_motes_particles) and ambient_motes_particles.process_material:
		var motes_proc = ambient_motes_particles.process_material as ParticleProcessMaterial
		var target_drift = Vector3(0.0, 0.10, -0.04)
		if current_wind_knots > 0.0:
			var base_mote = wind_direction * (current_wind_knots / 12.0)
			if wind_state == 2 and solar_wind_enabled:
				base_mote *= 2.2
			target_drift.x = base_mote
		motes_proc.gravity = motes_proc.gravity.lerp(target_drift, delta * 2.0)

	if is_instance_valid(gun_spray) and gun_spray.process_material:
		var gs_mat = gun_spray.process_material as ParticleProcessMaterial
		if gs_mat:
			var target_spray_x = 0.0
			if current_wind_knots > 0.0:
				var weapon_sens = _get_weapon_wind_sensitivity()
				var gust_mult = (1.5 + sin(wind_elapsed * 6.0) * 0.25) if (wind_state == 2 and solar_wind_enabled) else 1.0
				target_spray_x = wind_direction * (current_wind_knots / 2.2) * weapon_sens * GameState.wind_drift_mult * gust_mult
			gs_mat.gravity.x = lerp(gs_mat.gravity.x, target_spray_x, delta * 6.0)

	# Increase difficulty based on level
	var regen_rate = heat_regen_base
		
	if is_measuring:
		cooldown_timer += delta

	# Sun bob and rotate
	if not is_dragging_sun:
		if is_catastrom_active:
			var high_pos = sun_base_pos + Vector3(0, 10.0, 0)
			sun.position = sun.position.lerp(high_pos, 3.0 * delta)
		elif sun_sway_amplitude > 0.0:
			var spd_mult = 0.0 if is_sun_frozen else 1.0
			var featherweight_amp = sun_sway_amplitude * (0.6 if "bird_watcher" in GameState.unlocked_achievements else 1.0)
			sun_move_time += delta * spd_mult
			var x_offset = sin(sun_move_time * sun_sway_speed * GameState.sun_sway_mult) * featherweight_amp
			sun_mirage_offset = lerp(sun_mirage_offset, sun_mirage_target, delta * 5.5)
			sun.position.x = sun_base_pos.x + x_offset + sun_mirage_offset
			
			if sun_figure8:
				var y_offset = sin(sun_move_time * sun_sway_speed * GameState.sun_sway_mult * 2.0) * (featherweight_amp * 0.5)
				sun.position.y = sun_base_pos.y + y_offset
				sun.position.z = sun_base_pos.z
			else:
				sun.position.y = sun_base_pos.y + sin(sun_time * sun_bob_speed) * sun_bob_amp
				sun.position.z = sun_base_pos.z
		else:
			sun_mirage_offset = lerp(sun_mirage_offset, sun_mirage_target, delta * 5.5)
			sun.position.x = sun_base_pos.x + sun_mirage_offset
			sun.position.y = sun_base_pos.y + sin(sun_time * sun_bob_speed) * sun_bob_amp
			sun.position.z = sun_base_pos.z

	var spd_mult = 0.0 if is_sun_frozen else 1.0
	if sun_mesh:
		sun_mesh.rotation.y += 0.5 * delta * spd_mult
	
	var sun_heat_ratio = clamp(temperature / current_max_temp, 0.0, 1.0)
	
	# 1. Stylized Corona Ring (Scale & rotate smoothly with temperature)
	if sun_corona_mesh:
		sun_corona_mesh.rotation.z += 0.15 * delta * spd_mult
		var corona_pulse = 1.0 + sin(sun_time * 3.0) * 0.02 * sun_heat_ratio
		var corona_scale = sun_heat_ratio * corona_pulse
		sun_corona_mesh.scale = Vector3(corona_scale, corona_scale, corona_scale)
		sun_corona_mesh.visible = sun_heat_ratio > 0.005

	# 2. Coronal Halo & Concentric Heat Ripples (Breathing celestial aura)
	if sky_god_rays_node:
		sky_god_rays_node.rotation.z += 0.02 * delta * spd_mult
		var halo_pulse = sin(sun_time * 2.0) * 0.025 * sun_heat_ratio
		var halo_scale = (0.75 + 0.25 * sun_heat_ratio) + halo_pulse
		sky_god_rays_node.scale = Vector3(halo_scale, halo_scale, 1.0)
		sky_god_rays_node.visible = true
	
	_sync_light_to_sun()
	# Breathing pulse & Temperature scaling
	var pulse = 1.0 + sin(sun_time * 4.0) * 0.02
	var ratio = temperature / current_max_temp
	var target_scale = (0.4 + 0.6 * ratio) * pulse
	
	if is_dragging_sun:
		var shrink_factor = clamp(sun.position.y / sun_base_pos.y, 0.1, 1.0)
		target_scale *= shrink_factor
		if sun_shatter_particles:
			sun_shatter_particles.global_position = sun.global_position
			if not sun_shatter_particles.emitting:
				sun_shatter_particles.emitting = true
	else:
		if sun_shatter_particles and sun_shatter_particles.emitting:
			sun_shatter_particles.emitting = false
			
	sun.scale = Vector3(target_scale, target_scale, target_scale)
	for m in active_mirages:
		if is_instance_valid(m["node"]):
			m["node"].scale = sun.scale
	
	# Decay hit reaction timer
	if sun_hit_reaction_timer > 0.0:
		sun_hit_reaction_timer = max(0.0, sun_hit_reaction_timer - delta)
		
	# Kinetic face shake / jitter decay
	if sun_face_shake > 0.0:
		sun_face_shake = max(0.0, sun_face_shake - delta * 4.0)
		if is_instance_valid(sun_face) and not reduce_motion:
			sun_face.position = SUN_FACE_BASE_POS + Vector3(
				randf_range(-sun_face_shake, sun_face_shake),
				randf_range(-sun_face_shake, sun_face_shake),
				0.0
			)
	elif is_instance_valid(sun_face):
		sun_face.position = SUN_FACE_BASE_POS
		
	_update_sun_face(ratio)
	
	# High Heat Steam Visual Warning
	if high_heat_steam:
		if temperature > 75.0 and not is_sun_frozen and active_weather != "eclipse":
			if not high_heat_steam.emitting: high_heat_steam.emitting = true
			var heat_ratio = clamp((temperature - 75.0) / 25.0, 0.0, 1.0)
			high_heat_steam.amount_ratio = max(0.1, heat_ratio)
			high_heat_steam.speed_scale = 1.0 + heat_ratio
		else:
			if high_heat_steam.emitting: high_heat_steam.emitting = false
	
	# Heat Regeneration (halved while Golden Drone Shield is active; throttled by 60% during Heat Mirage to prevent instant Supernova; halted during Overtime and Normal Eclipse)
	if temperature < current_max_temp and not is_sun_frozen and active_weather != "eclipse":
		var drone_shield_throttle = 0.5 if is_drone_shield_active else 1.0
		var mirage_throttle = 0.4 if active_mirages.size() > 0 else 1.0
		var overtime_throttle = 0.0 if is_overtime else 1.0
		temperature += (heat_regen_base * overtime_throttle * drone_shield_throttle * mirage_throttle * (1.0 - GameState.heat_resistance)) * delta # Sun gets hotter over time
		
		
	# ─── Reactive Solar Heat Surge Logic (Disabled — rethinking mechanic) ────
	# TODO: Reimplement when new design is ready.
	
	_update_sky(false)
	
	if hud and hud.grab_icon:
		if is_catastrom_active:
			hud.grab_icon.visible = true
			var pos = camera.unproject_position(sun.global_position)
			hud.grab_icon.position = pos - hud.grab_icon.size / 2.0
		else:
			hud.grab_icon.visible = false

	# Heat Mirage Event (balanced across all boss waves: Wave 5, 10, 15, 20, 25, 30, 35, 40...)
	var can_mirage = current_config.get("has_mirage", false) or (GameState.is_survival_mode and GameState.current_wave % 5 == 0)
	if timer_running and can_mirage and not is_sun_frozen and not is_catastrom_active:
		if active_mirages.size() == 0:
			mirage_cooldown -= delta
			var is_shield_blocking = is_drone_shield_active or (is_sun_shielded and GameState.current_wave < 30)
			if not is_shield_blocking and mirage_cooldown <= 0.0 and temperature > 30.0:
				_start_mirage()
		else:
			mirage_duration -= delta
			if mirage_duration <= 0.0:
				_end_mirage()
			else:
				# Move mirages
				for m in active_mirages:
					var node = m["node"] as Node3D
					if is_instance_valid(node):
						m["current_offset"] = lerp(m["current_offset"], m["offset_target"], delta * 5.5)
						# Calculate base x_offset of the sun without mirage offset
						var base_x_offset = 0.0
						if sun_sway_amplitude > 0.0:
							var featherweight_amp = sun_sway_amplitude * (0.6 if "bird_watcher" in GameState.unlocked_achievements else 1.0)
							base_x_offset = sin(sun_move_time * sun_sway_speed * GameState.sun_sway_mult) * featherweight_amp
						node.position.x = sun_base_pos.x + base_x_offset + m["current_offset"]
						node.position.y = sun.position.y + sin(sun_time * sun_bob_speed * 1.2) * 2.0
						node.position.z = sun.position.z + 2.0 # Slightly in front
						
						# Dynamically shrink based on HP ratio (scale the entire node so the face shrinks too)
						var hp_ratio = max(0.0, mirage_hp / max_mirage_hp) if max_mirage_hp > 0.0 else 0.0
						var scale_mult = lerp(0.45, 1.0, hp_ratio)
						node.scale = node.scale.lerp(Vector3(scale_mult, scale_mult, scale_mult), 12.0 * delta)

	# Solar Wind hazard
	if solar_wind_enabled and not is_title_screen:
		if not (hud and hud.weapon_wheel.active):
			_process_solar_wind(delta)
	else:
		wind_strength = 0.0
		if current_wind_knots > 0.0:
			current_wind_knots = 0.0
			if hud: hud.update_wind_indicator(0.0, 0.0, false)
		if wind_particles and wind_particles.emitting:
			wind_particles.emitting = false

	
	if seagull_layer:
		# Check if magma rocks hit seagulls
		var valid_rocks: Array[RigidBody3D] = []
		for r in active_magma_rocks:
			if is_instance_valid(r):
				valid_rocks.append(r)
				# 4.0 radius gives a nice generous scare zone
				seagull_layer.check_scare_at(r.global_position, 4.0)
		active_magma_rocks = valid_rocks
		

	# Gamepad Analog Aiming & Dragging
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED and not game_over and not is_title_screen:
		if is_dragging_sun:
			var aim_y = Input.get_axis("aim_up", "aim_down")
			if abs(aim_y) > 0.05:
				if aim_y > 0:
					sun.position.y -= aim_y * 15.0 * delta
				else:
					sun.position.y -= aim_y * 5.0 * delta
				sun.position.y = clamp(sun.position.y, -2.0, sun_base_pos.y + 15.0)
				if sun.position.y <= 0.0:
					_trigger_catastrom_dunk()
		else:
			var aim_vec = Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
			if aim_vec.length_squared() > 0.01:
				var friction = 1.0
				var r_orig = camera.project_ray_origin(virtual_mouse_pos)
				var r_norm = camera.project_ray_normal(virtual_mouse_pos)
				var r_norm_z = r_norm.z if abs(r_norm.z) > 1e-4 else -1e-4
				var current_t_pos = r_orig + r_norm * ((sun.position.z - r_orig.z) / r_norm_z)
				if current_t_pos.distance_to(sun.global_position) < 4.5:
					friction = 0.5
					if is_instance_valid(sunspot_node) and sunspot_node.visible:
						if current_t_pos.distance_to(sunspot_node.global_position) < 2.0:
							friction = 0.2
				
				virtual_mouse_pos += aim_vec * gamepad_sensitivity * mouse_sensitivity * friction * delta
				var viewport_size = get_viewport().get_visible_rect().size
				virtual_mouse_pos.x = clamp(virtual_mouse_pos.x, 0, viewport_size.x)
				virtual_mouse_pos.y = clamp(virtual_mouse_pos.y, 0, viewport_size.y)

	# Aim gun: apply lateral wind drift to crosshair (reticle and water stream drift together based on wind knots)
	if current_wind_knots > 0.0 and not is_dragging_sun and not is_title_screen and not game_over and not is_sun_frozen:
		if wind_state == 2 and wind_strength > 0.0:
			wind_elapsed += delta
		var weapon_sens = _get_weapon_wind_sensitivity()
		var gust_mult = (1.5 + sin(wind_elapsed * 6.0) * 0.25) if (wind_state == 2 and solar_wind_enabled) else 1.0
		var turbulence = (1.0 + sin(Time.get_ticks_msec() * 0.003) * 0.12) if (wind_state == 2 and solar_wind_enabled) else (1.0 + sin(Time.get_ticks_msec() * 0.0015) * 0.05)
		var drift_speed = current_wind_knots * 3.5 * gust_mult * turbulence * weapon_sens * GameState.wind_drift_mult
		if is_shooting and GameState.gyroscopic_spray_drift_reduction > 0.0:
			drift_speed *= max(0.20, 1.0 - GameState.gyroscopic_spray_drift_reduction)
		virtual_mouse_pos.x += wind_direction * drift_speed * delta
		var viewport_size = get_viewport().get_visible_rect().size
		virtual_mouse_pos.x = clamp(virtual_mouse_pos.x, 0, viewport_size.x)

	var mouse_pos = virtual_mouse_pos
	var ray_origin = camera.project_ray_origin(mouse_pos)
	var ray_normal = camera.project_ray_normal(mouse_pos)
	# Mouse / aim angular velocity for fluid inertia simulation
	var mouse_vel = (virtual_mouse_pos - prev_virtual_mouse_pos) / maxf(delta, 0.0001)
	prev_virtual_mouse_pos = virtual_mouse_pos
	
	if not reduce_motion:
		# Aim angular momentum impulse: whipping the camera exerts lateral/vertical g-force on liquid
		var target_tilt_pitch = clampf(-mouse_vel.y * 0.000035, -0.065, 0.065)
		var target_tilt_yaw   = clampf(-mouse_vel.x * 0.000035, -0.075, 0.075)
		
		var spring_k = 22.0
		var damping = 7.0
		var accel_pitch = (target_tilt_pitch - kitsune_slosh_angle.x) * spring_k - kitsune_slosh_vel.x * damping
		var accel_yaw   = (target_tilt_yaw - kitsune_slosh_angle.y) * spring_k - kitsune_slosh_vel.y * damping
		
		kitsune_slosh_vel.x += accel_pitch * delta
		kitsune_slosh_vel.y += accel_yaw * delta
		kitsune_slosh_angle.x += kitsune_slosh_vel.x * delta
		kitsune_slosh_angle.y += kitsune_slosh_vel.y * delta
	else:
		kitsune_slosh_angle = Vector2.ZERO
		kitsune_slosh_vel = Vector2.ZERO

	# Project to sun's Z depth
	var ray_norm_z = ray_normal.z if abs(ray_normal.z) > 1e-4 else -1e-4
	var dist = (sun.position.z - ray_origin.z) / ray_norm_z
	var target_pos = ray_origin + ray_normal * dist
	
	# Constrain target_pos so we can't aim too low (prevents clipping into ground)
	target_pos.y = max(target_pos.y, -2.0)
	
	# Water stream follows crosshair aim target (crosshair and water remain unified)
	var water_target_pos = target_pos
	
	# Gun follows mouse but returns to base when not shooting
	if is_shooting:
		var aim_target = target_pos
		# Constrain aim target so gun doesn't fly off screen
		aim_target.x = clamp(aim_target.x, -30.0, 30.0)
		aim_target.y = clamp(aim_target.y, -2.0, 20.0) # Restrict downward movement
	
	gun.look_at(target_pos, Vector3.UP)
	if not reduce_motion and not is_swapping_weapon:
		# Blaster fluid-weight inertia sway
		gun.rotate_object_local(Vector3.RIGHT, kitsune_slosh_angle.x * 0.35)
		gun.rotate_object_local(Vector3.FORWARD, -kitsune_slosh_angle.y * 0.50)
	
	# Smoothly return gun to base position if not actively recoiling
	# Recoil kicks Z forward (closer to camera) and Y up
	gun.position = gun.position.lerp(gun_base_pos, 10.0 * delta)

	# Camera recoil spring back (smoothly returns to target coordinate 0,0,5 and rotation 0)
	camera.position = camera.position.lerp(Vector3(0, 0, 5), 8.0 * delta)
	camera.rotation.x = lerp(camera.rotation.x, 0.0, 8.0 * delta)
	# Solar wind camera roll (subtle tilt to sell the push)
	var target_roll = 0.0
	if wind_state == 2 and wind_strength > 0.0 and not reduce_motion:
		target_roll = wind_direction * -0.03  # ~1.7° tilt opposite to drift
	camera.rotation.z = lerp(camera.rotation.z, target_roll, 5.0 * delta)
	
	# Dynamic FOV
	var target_fov = 75.0
	if is_shooting and can_shoot and not reduce_motion:
		if GameState.current_weapon_id == "heavy":
			target_fov = 83.0 # Wide, powerful pushback
		elif GameState.current_weapon_id == "precision":
			target_fov = 70.0 # Slight zoom-in for sniping focus
		elif GameState.current_weapon_id == "tidal":
			target_fov = 80.0 # Aggressive pushback for gatling recoil
		elif GameState.current_weapon_id == "kitsune":
			target_fov = 79.0 # Crisp push
		else:
			target_fov = 77.0 # Slight push
	
	if reduce_motion:
		camera.fov = 75.0
	else:
		camera.fov = lerp(camera.fov, target_fov, 8.0 * delta)
	
	
		
	# Update crosshair position to exactly match mouse pointer
	var space = get_world_3d().direct_space_state
	var aim_origin = muzzle.global_position
	var aim_dir = -muzzle.global_basis.z
	var ray_params = PhysicsRayQueryParameters3D.create(aim_origin, aim_origin + aim_dir * 200.0)
	var result = space.intersect_ray(ray_params)
	
	crosshair_moved.emit(virtual_mouse_pos, is_catastrom_active)
	
	if celestial_tails and celestial_tails.is_active:
		var vp_sz = get_viewport().get_visible_rect().size
		var norm_aim = Vector2(
			(virtual_mouse_pos.x - vp_sz.x * 0.5) / (vp_sz.x * 0.5),
			(virtual_mouse_pos.y - vp_sz.y * 0.5) / (vp_sz.y * 0.5)
		)
		celestial_tails.update_aim(norm_aim, delta)
			
	# Prevent sputtering when empty
	empty_sfx_timer -= delta
	if water_tank <= 0.0:
		can_shoot = false
	elif water_tank >= MAX_WATER * 0.25: # Must recharge to 25% before shooting again
		can_shoot = true
		
	if is_shooting and not can_shoot and not is_title_screen and not is_dragging_sun and not (hud and hud.weapon_wheel.active):
		if empty_sfx_timer <= 0.0:
			if is_instance_valid(water_empty_sfx):
				water_empty_sfx.play()
			empty_sfx_timer = 0.35
	
	# Shooting mechanics
	if is_shooting and can_shoot and not is_swapping_weapon and timer_running and not defeat_triggered:
		if GameState.current_weapon_id == "kitsune" and GameState.kitsune_mode == "blade":
			# Kitsune Buster IX - Blade Mode (Melee Arc Cadence)
			gun_spray.emitting = false
			if shoot_loop_sfx.playing:
				shoot_loop_sfx.stop()
			if celestial_hydro_cannon:
				celestial_hydro_cannon.set_firing(false, Vector3.ZERO, Vector3.ZERO)
			if blade_slash_cooldown <= 0.0:
				_perform_kitsune_blade_slash()
		else:
			_vibrate(0.1, 0.0, 0.1)
			is_firing = true
			if hud and hud.has_method("notify_firing"): hud.notify_firing(true)
			fire_stop_timer = FIRE_STOP_DELAY
			if not shoot_loop_sfx.playing:
				shoot_loop_sfx.play()
				
			if not is_celestial_awakened:
				water_tank -= WATER_DRAIN_RATE * GameState.water_drain_mult * delta
			else:
				water_tank = MAX_WATER
			GameState.total_water_sprayed += WATER_DRAIN_RATE * GameState.water_drain_mult * delta
			if not GameState.current_weapon_id in GameState.weapons_used_this_run:
				GameState.weapons_used_this_run.append(GameState.current_weapon_id)
				if GameState.weapons_used_this_run.size() >= 5:
					GameState.unlock_achievement("weapon_mastery")
			gun_spray.emitting = true
			
			if celestial_hydro_cannon:
				var target_pt = result.position if result else (aim_origin + aim_dir * 100.0)
				celestial_hydro_cannon.set_firing(is_celestial_awakened, aim_origin, target_pt)
			
			# Subtle accessibility-friendly recoil kick (push gun and camera back slightly)
			if not reduce_motion:
				gun.position.z += 0.06 * delta
				gun.position.y += 0.02 * delta
				camera.position.z += 0.015 * delta
				camera.rotation.x += 0.004 * delta
		
			# Spawn wet marks on environment when water spray hits it
			if result and wet_spawn_timer <= 0.0:
				var hit_pos = result.position
				var hit_normal = result.normal
				if hit_pos.distance_to(sun.position) > 4.5:
					_spawn_wet_mark(hit_pos, hit_normal)
					wet_spawn_timer = 0.08
					_spawn_splash(hit_pos)
				
			# Check Seagull Interception
			if is_instance_valid(seagull_layer):
				for bird in seagull_layer.birds:
					var state = bird.get("state", "")
					if state == "sitting" or state == "landing":
						var b_node = bird["node"] as Node3D
						if is_instance_valid(b_node):
							var b_pos = b_node.global_position
							var vec_to_bird = b_pos - aim_origin
							var proj_t = vec_to_bird.dot(aim_dir)
							if proj_t > 0.0:
								var closest_pt = aim_origin + aim_dir * proj_t
								if b_pos.distance_to(closest_pt) < 1.5:
									seagull_layer.scare_bird(bird)
									GameState.seagulls_shooed += 1
									if GameState.seagulls_shooed >= 50 and not "bird_watcher" in GameState.unlocked_achievements:
										GameState.unlock_achievement("bird_watcher")
		
			# Check Solar Flare Interception (Requires ~0.33s of tracking water spray)
			var water_stream_dir = (water_target_pos - aim_origin).normalized() if water_target_pos != aim_origin else aim_dir
			var intercepted_flares = []
			for flare in active_flares:
				var f_node = flare["node"] as Node3D
				if is_instance_valid(f_node):
					var flare_pos = f_node.global_position
					var vec_to_flare = flare_pos - aim_origin
					var proj_t = vec_to_flare.dot(water_stream_dir)
					if proj_t > 0.0:
						var closest_pt = aim_origin + water_stream_dir * proj_t
						var dist_to_ray = flare_pos.distance_to(closest_pt)
						if dist_to_ray < 2.8: # Focused 2.8m radius requiring tracking aim
							# Cool & shrink flare over 0.33s of sustained hit
							flare["hp"] = (flare["hp"] as float) - (3.0 * delta)
							var cur_hp = clamp(flare["hp"] as float, 0.0, 1.0)
							f_node.scale = Vector3(cur_hp, cur_hp, cur_hp)
						
							if steam_particles and randf() < 0.2:
								steam_particles.global_position = flare_pos
								steam_particles.restart()
							if randf() < 0.2:
								_spawn_splash(flare_pos)
							
							if cur_hp <= 0.0:
								intercepted_flares.append(flare)
					
			for flare in intercepted_flares:
				var f_node = flare["node"] as Node3D
				if is_instance_valid(f_node):
					var flare_pos = f_node.global_position
					steam_particles.global_position = flare_pos
					steam_particles.emitting = true
					if sizzle_sfx:
						sizzle_sfx.play()
					if flare_intercept_sfx:
						flare_intercept_sfx.play()
					shake(0.2, 0.03)
				
					_spawn_flare_explosion(flare_pos)
				
					# Reward: Instantly refill Water Tank & +2% Catastrom Charge (scaled by buff)!
					var refill_amount = 0.40 if "flare_catcher" in GameState.unlocked_achievements else 0.30
					water_tank = min(MAX_WATER, water_tank + (MAX_WATER * refill_amount))
					if GameState.current_weapon_id == "kitsune":
						if not is_celestial_awakened:
							GameState.celestial_charge = min(1.0, GameState.celestial_charge + (0.04 * catastrom_buff * GameState.catastrom_charge_mult))
					else:
						var can_catastrom = (GameState.level >= 4 or (GameState.is_survival_mode and GameState.current_wave >= 4))
						if can_catastrom:
							GameState.catastrom_charge = min(1.0, GameState.catastrom_charge + (0.02 * catastrom_buff * GameState.catastrom_charge_mult))
					var c_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2)) if combo_active else 1.0
					GameState.add_score(int(500.0 * c_mult))
					water_refill_count += 1
					water_changed.emit(water_tank, MAX_WATER)
				
					GameState.flares_intercepted += 1
					if active_weather == "coronal_eclipse":
						sunspot_illumination_timer = 2.5
					if GameState.flares_intercepted >= 10 and not "flare_catcher" in GameState.unlocked_achievements:
						GameState.unlock_achievement("flare_catcher")

				
					if hud and hud.has_method("_on_projectile_hit"):
						hud._on_projectile_hit()
					
					f_node.queue_free()
					active_flares.erase(flare)

			# Check Magma Rock Interception (Cleaning up debris)
			var rocks_to_free = []
			for rock in active_magma_rocks:
				if is_instance_valid(rock):
					var r_pos = rock.global_position
					var vec_to_rock = r_pos - aim_origin
					var proj_t = vec_to_rock.dot(water_stream_dir)
					if proj_t > 0.0:
						var closest_pt = aim_origin + water_stream_dir * proj_t
						var dist_to_ray = r_pos.distance_to(closest_pt)
						if dist_to_ray < 2.0: # Generous hitbox for rocks
							# Rock hit by water! Evaporate it visually
							rock.scale -= Vector3(1.0, 1.0, 1.0) * delta * 1.5
							if not "rock_solid" in GameState.unlocked_achievements:
								GameState.unlock_achievement("rock_solid")
							if steam_particles and randf() < 0.2:
								steam_particles.global_position = r_pos
								steam_particles.restart()
							if rock.scale.x <= 0.05:
								rocks_to_free.append(rock)
			for rock in rocks_to_free:
				if is_instance_valid(rock):
					if sizzle_sfx:
						sizzle_sfx.play()
					var c_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2)) if combo_active else 1.0
					GameState.add_score(int(150.0 * c_mult))
					rock.queue_free()
					active_magma_rocks.erase(rock)
					if not "rock_solid" in GameState.unlocked_achievements:
						GameState.unlock_achievement("rock_solid")
			
			# Check Solar Convergence Drone Interception (Physical Shielding)
			var hit_solar_drone: bool = false
			if solar_convergence_mgr:
				var wave_dmg_mult = 1.0
				if GameState.is_survival_mode and GameState.current_wave >= 5:
					wave_dmg_mult = 1.0 + (GameState.current_wave - 4) * 0.15
				var stream_dmg = current_weapon_power * wave_dmg_mult * delta
				var drone_hit = solar_convergence_mgr.check_water_stream_intercept(aim_origin, water_stream_dir, stream_dmg)
				if drone_hit.get("hit", false):
					hit_solar_drone = true
					var h_pos = drone_hit["position"]
					_spawn_splash(h_pos)
					if steam_particles and randf() < 0.25:
						steam_particles.global_position = h_pos
						steam_particles.restart()

			# Check Heat Mirage Hits
			var hit_mirage: bool = false
			var closest_mirage_dist = 999.0
			var closest_mirage_pos = Vector3.ZERO
			for m in active_mirages:
				var node = m["node"] as Node3D
				if is_instance_valid(node):
					var m_dist = water_target_pos.distance_to(node.position)
					if m_dist < 5.0 and m_dist < closest_mirage_dist:
						closest_mirage_dist = m_dist
						closest_mirage_pos = node.position
						hit_mirage = true
					
			# Check real sun hit
			var aim_dist = water_target_pos.distance_to(sun.position)
			if hit_solar_drone:
				_stop_sun_sizzle_steam()
				# Water intercepted and absorbed by orbiting drone shield (blocks damage to Sun)
				combo_timer += delta
				if combo_timer >= 1.5:
					if not combo_active:
						combo_active = true
						if hud and hud.has_method("show_combo"): hud.show_combo(true)
					var current_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2))
					if current_mult >= 3.0:
						GameState.unlock_achievement("untouchable")
					if hud and hud.has_method("update_combo_text"):
						hud.update_combo_text(current_mult)
				combo_grace_timer = 0.5 if "untouchable" in GameState.unlocked_achievements else 0.0
			elif hit_mirage and closest_mirage_dist < aim_dist:
				_stop_sun_sizzle_steam()
				# Hit a mirage! Deal damage to the mirage shield
				if steam_particles and randf() < 0.2:
					steam_particles.global_position = water_target_pos
					steam_particles.restart()
				if sizzle_sfx and not sizzle_sfx.playing and randf() < 0.3:
					sizzle_sfx.play()
				
				var damage_mult: float = 1.0
				if is_celestial_awakened:
					damage_mult *= 2.0
				if GameState.is_survival_mode and GameState.current_wave >= 5:
					damage_mult = 1.0 + (GameState.current_wave - 4) * 0.15
				if current_wind_knots > 0.0 and GameState.wind_cooling_per_knot > 0.0:
					damage_mult *= (1.0 + GameState.wind_cooling_per_knot * current_wind_knots)
				
				var mirage_crit = current_weapon_crit * GameState.crit_damage_mult
				if current_wind_knots >= 25.0 and GameState.slipstream_crit_bonus > 0.0:
					mirage_crit += GameState.slipstream_crit_bonus
				var dmg = current_weapon_power * mirage_crit * damage_mult * delta
				if mirage_hp > 0.0:
					mirage_hp -= dmg
					if hud and hud.has_method("update_mirage_hp"):
						hud.update_mirage_hp(mirage_hp, max_mirage_hp)
					if mirage_hp <= 0.0:
						_end_mirage()
						active_mirages.clear()
						if hud and hud.has_method("update_mirage_hp"):
							hud.update_mirage_hp(0, 100)
						
				combo_timer += delta
				if combo_timer >= 1.5:
					if not combo_active:
						combo_active = true
						if hud and hud.has_method("show_combo"): hud.show_combo(true)
					var current_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2))
					if current_mult >= 3.0:
						GameState.unlock_achievement("untouchable")
					if hud and hud.has_method("update_combo_text"):
						hud.update_combo_text(current_mult)
				combo_grace_timer = 0.5 if "untouchable" in GameState.unlocked_achievements else 0.0
			elif aim_dist < 5.0: # Close enough to hit the real sun
				if solar_convergence_mgr and solar_convergence_mgr.get_active_drone_count() > 0:
					# Coronal Drone Shield is active: Drones protect the Sun!
					_stop_sun_sizzle_steam()
					_on_shield_deflect(water_target_pos)
					drone_shield_spray_duration += delta
					if drone_shield_spray_duration >= 0.5:
						drone_shield_spray_duration = -2.5
						if hud and hud.has_method("show_drones_shield_hint"):
							hud.show_drones_shield_hint()
					combo_timer += delta
					if combo_timer >= 1.5:
						if not combo_active:
							combo_active = true
							if hud and hud.has_method("show_combo"): hud.show_combo(true)
						var current_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2))
						if current_mult >= 3.0:
							GameState.unlock_achievement("untouchable")
						if hud and hud.has_method("update_combo_text"):
							hud.update_combo_text(current_mult)
					combo_grace_timer = 0.5 if "untouchable" in GameState.unlocked_achievements else 0.0
				else:
					# Drones destroyed or inactive: Real Sun takes cooling damage!
					_on_hit(delta, water_target_pos)
					combo_timer += delta
					if combo_timer >= 1.5:
						if not combo_active:
							combo_active = true
							if hud and hud.has_method("show_combo"): hud.show_combo(true)
					
						var current_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2))
						if current_mult >= 3.0:
							GameState.unlock_achievement("untouchable")
						if hud and hud.has_method("update_combo_text"):
							hud.update_combo_text(current_mult)
					combo_grace_timer = 0.5 if "untouchable" in GameState.unlocked_achievements else 0.0
			else:
				_stop_sun_sizzle_steam()
				combo_timer = 0.0
				if combo_active:
					combo_active = false
					if hud and hud.has_method("show_combo"): hud.show_combo(false)
	else:
		_stop_sun_sizzle_steam()
		if combo_grace_timer > 0.0:
			combo_grace_timer -= delta
		else:
			combo_timer = max(0.0, combo_timer - delta)
			if combo_timer <= 0.0 and combo_active:
				combo_active = false
				if hud and hud.has_method("show_combo"): hud.show_combo(false)
			
		gun_spray.emitting = false
		if celestial_hydro_cannon:
			celestial_hydro_cannon.set_firing(false, Vector3.ZERO, Vector3.ZERO)
		var combo_regen_bonus = 0.0
		if combo_active:
			var c_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2))
			if c_mult >= 2.0:
				combo_regen_bonus = 6.0
		var wind_refill_boost = (1.0 + GameState.wind_refill_per_knot * current_wind_knots) if current_wind_knots > 0.0 else 1.0
		water_tank = min(MAX_WATER, water_tank + (current_weapon_recharge + combo_regen_bonus) * GameState.water_refill_mult * wind_refill_boost * delta)
			
	# Update Audio Pitch based on Combo
	if is_instance_valid(shoot_loop_sfx):
		var active_mult = 1.0
		if combo_active:
			active_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2))
		shoot_loop_sfx.pitch_scale = _base_weapon_pitch * (1.0 + (active_mult - 1.0) * 0.15)
			
	# Audio loop timer — stop loop layer after 0.12s of no firing
	if is_firing:
		fire_stop_timer -= delta
		if fire_stop_timer <= 0.0:
			is_firing = false
			if hud and hud.has_method("notify_firing"): hud.notify_firing(false)
			shoot_loop_sfx.stop()
	else:
		# Continuous Spray Thermal Falloff Idle Recovery
		spray_idle_timer += delta
		if spray_idle_timer >= 0.4:
			continuous_spray_timer = 0.0
			current_spray_efficiency = 1.0
			last_spray_hit_pos = Vector3.ZERO
		
	
	# Update UI progress bars
	hit_cooldown = max(0.0, hit_cooldown - delta)
	wet_spawn_timer = max(0.0, wet_spawn_timer - delta)
	water_changed.emit(water_tank, MAX_WATER)
		
	if water_mat and water_mat is StandardMaterial3D:
		water_mat.uv1_offset += Vector3(0.02 * delta, 0.02 * delta, 0) # Scrolling ripples

	if GameState.catastrom_charge >= 1.0:
		var is_kr = GameState.language == "KR"
		if GameState.current_weapon_id == "kitsune":
			if not has_shown_celestial_ready_toast:
				has_shown_celestial_ready_toast = true
				if hud and hud.has_method("show_toast"):
					var title = "신성의 각성 준비됨" if is_kr else "CELESTIAL AWAKENING READY"
					var desc = "구미호의 권능을 해방하라 [F]" if is_kr else "Unleash celestial power [F]"
					var icon_path = "res://assets/ui/hud_elements/meter_celestial.svg"
					hud.show_toast(title, desc, icon_path, Color(0.35, 0.95, 1.0, 1.0))
		else:
			if not was_catastrom_charged:
				was_catastrom_charged = true
				var can_catastrom = (GameState.level >= 4 or (GameState.is_survival_mode and GameState.current_wave >= 4))
				if can_catastrom and hud and hud.has_method("show_toast"):
					var title = "카타스트롬 준비됨" if is_kr else "CATASTROM READY"
					var desc = "태양을 바다로 덩크하라 [F]" if is_kr else "Dunk the Sun into the ocean [F]"
					var icon_path = "res://assets/ui/achievements/ball-glow.png" if OS.has_feature("safe_audio") else "res://assets/ui/Catastrom.png"
					hud.show_toast(title, desc, icon_path, Color(0.8, 0.4, 1.0, 1.0))
	elif GameState.catastrom_charge < 1.0:
		was_catastrom_charged = false
		has_shown_celestial_ready_toast = false

func _input(event: InputEvent) -> void:
	if is_title_screen:
		return
	if hud and "lose_screen" in hud and hud.lose_screen != null and hud.lose_screen.visible:
		return
	if hud and (hud.settings_screen.visible or (hud.get("filters_screen") and hud.filters_screen.visible) or hud.credits_screen.visible or hud.pause_screen.visible or (hud.get("controller_screen") and hud.controller_screen.visible)):
		is_shooting = false
		return # Input guard: ignore gameplay mouse/keyboard input while menus are open

	if game_over: return
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if not is_dragging_sun:
			virtual_mouse_pos += event.relative * mouse_sensitivity
			var viewport_size = get_viewport().get_visible_rect().size
			virtual_mouse_pos.x = clamp(virtual_mouse_pos.x, 0, viewport_size.x)
			virtual_mouse_pos.y = clamp(virtual_mouse_pos.y, 0, viewport_size.y)
		
	if event.is_action_pressed("ui_ice_blast") and not event.is_echo():
		if GameState.ice_charges_remaining > 0:
			_shoot_ice()

	# Mode switch for Kitsune Buster IX (Cannon <-> Blade)
	if GameState.current_weapon_id == "kitsune":
		var is_mode_key = (event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_X or event.keycode == KEY_C))
		var is_mode_mouse = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_MIDDLE)
		var is_mode_joy = (event is InputEventJoypadButton and event.pressed and (event.button_index == JOY_BUTTON_Y or event.button_index == JOY_BUTTON_X))
		if is_mode_key or is_mode_mouse or is_mode_joy:
			toggle_kitsune_mode()
	if event.is_action_pressed("ui_catastrom") and not event.is_echo():
		if GameState.current_weapon_id == "kitsune":
			if GameState.celestial_charge >= 1.0 and not is_celestial_awakened:
				start_celestial_awakening(15.0)
			return
		var can_catastrom = (GameState.level >= 4 or (GameState.is_survival_mode and GameState.current_wave >= 4))
		if can_catastrom and GameState.catastrom_charge >= 1.0 and not is_catastrom_active:
			is_catastrom_active = true
			is_shooting = false
			if gun: gun.visible = false
			_end_mirage()
			active_mirages.clear()
			return

	if event.is_action("ui_shoot"):
		if event.is_pressed():
			if not GameState.has_completed_tutorial:
				GameState.has_completed_tutorial = true
				GameState.save_settings()
				if hud and hud.has_method("hide_tutorial_prompt"):
					hud.hide_tutorial_prompt()
			if GameState.current_weapon_id == "kitsune" and GameState.kitsune_mode == "blade" and can_shoot and not is_swapping_weapon:
				if blade_slash_cooldown <= 0.0 and timer_running and not defeat_triggered and not game_over:
					_perform_kitsune_blade_slash()
		
		if is_catastrom_active and event.is_pressed() and not is_dragging_sun:
			is_dragging_sun = true
			is_shooting = false
			_vibrate(0.3, 0.3, 5.0) # Rumble while dragging
			if catastrom_sfx:
				catastrom_sfx.play()
			if hud and hud.grab_icon:
				hud.grab_icon.texture = preload("res://assets/ui/grab_closed.png")
			return
					
		if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE and event.is_pressed():
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		else:
			is_shooting = event.is_pressed()
			
	if is_dragging_sun and event is InputEventMouseMotion:
		# Directly modify sun position based on mouse motion
		# Mouse moving down = positive relative.y
		if event.relative.y > 0:
			sun.position.y -= event.relative.y * 0.015
		elif event.relative.y < 0:
			sun.position.y -= event.relative.y * 0.005 # Slight resistance when pushing up
			
		sun.position.y = clamp(sun.position.y, -2.0, sun_base_pos.y + 15.0)
		
		if sun.position.y <= 0.0:
			_trigger_catastrom_dunk()

func _is_boss_encounter() -> bool:
	if GameState.is_survival_mode:
		return (GameState.current_wave % 5 == 0)
	return GameState.level >= 5

func _start_overtime() -> void:
	is_overtime = true
	GameState.is_overtime_active = true
	overtime_elapsed = 0.0
	overtime_score_burned = 0
	overtime_burn_accumulator = 0.0
	level_timer = 0.0
	if hud and hud.has_method("start_overtime"):
		hud.start_overtime()
	_update_sun_face(temperature / current_max_temp)
	if not reduce_motion:
		shake(0.6, 0.08)
	if sizzle_sfx:
		sizzle_sfx.play()

func _end_overtime() -> void:
	if not is_overtime: return
	is_overtime = false
	GameState.is_overtime_active = false
	if hud and hud.has_method("end_overtime"):
		hud.end_overtime()

func _trigger_supernova_loss() -> void:
	timer_running = false
	game_over = true
	is_catastrom_active = false
	is_dragging_sun = false
	if hud and hud.grab_icon:
		hud.grab_icon.visible = false
	if is_celestial_awakened:
		end_celestial_awakening()
	GameState.total_deaths += 1
	GameState.save_settings()
	GameState.log_playtest_round("Loss", Time.get_unix_time_from_system() - round_start_time, GameState.current_weapon_id)
	is_shooting = false
	_stop_vibrate()
	_stop_sun_sizzle_steam()
	if gun_spray: gun_spray.emitting = false
	
	# Supernova Game Over Cinematic
	if not reduce_motion:
		shake(2.0, 0.15)
		
	if sun_mat:
		var tw = create_tween()
		tw.tween_property(sun_mat, "emission_energy_multiplier", 16.0, 1.2)
		tw.parallel().tween_property(sun_mat, "albedo_color", Color(5.0, 3.0, 1.5), 1.2)
		if sun_mesh:
			tw.parallel().tween_property(sun_mesh, "scale", Vector3(25.0, 25.0, 25.0), 1.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
			
	supernova_triggered.emit()

# ─────────────────────────────────────────────────────────────────────────────
# Sun Face Procedural Drawing
# ─────────────────────────────────────────────────────────────────────────────
const FACE_SIZE = 128
const FACE_COLOR = Color(1.0, 1.0, 1.0, 1.0)

func _draw_face(expression: String) -> ImageTexture:
	var img = Image.create_empty(FACE_SIZE, FACE_SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cx = FACE_SIZE / 2
	var cy = FACE_SIZE / 2
	match expression:
		"angry":        _draw_angry(img, cx, cy)
		"annoyed":      _draw_annoyed(img, cx, cy)
		"neutral":      _draw_neutral(img, cx, cy)
		"happy":        _draw_happy(img, cx, cy)
		"dizzy":        _draw_dizzy(img, cx, cy)
		"wince":        _draw_wince(img, cx, cy)
		"crit_pain":    _draw_crit_pain(img, cx, cy)
		"charging":     _draw_charging(img, cx, cy)
		"dread":        _draw_dread(img, cx, cy)
		"driver_smirk": _draw_driver_smirk(img, cx, cy)
		"driver_fury":  _draw_driver_fury(img, cx, cy)
		"overtime_shock": _draw_overtime_shock(img, cx, cy)
		
	# Add the dark orange outer stroke procedurally
	_add_outline_to_image(img, 4, Color(0.6, 0.2, 0.0, 1.0))
	
	return ImageTexture.create_from_image(img)

func _add_outline_to_image(img: Image, thickness: int, color: Color) -> void:
	var outline_dict = {}
	for x in range(FACE_SIZE):
		for y in range(FACE_SIZE):
			if img.get_pixel(x, y).a > 0.5:
				for dx in range(-thickness, thickness + 1):
					for dy in range(-thickness, thickness + 1):
						if dx*dx + dy*dy <= thickness*thickness:
							var nx = x + dx
							var ny = y + dy
							if nx >= 0 and nx < FACE_SIZE and ny >= 0 and ny < FACE_SIZE:
								if img.get_pixel(nx, ny).a < 0.5:
									outline_dict[Vector2(nx, ny)] = true
	for p in outline_dict:
		img.set_pixel(int(p.x), int(p.y), color)

func _draw_circle_on_image(img: Image, cx: int, cy: int, radius: int, color: Color) -> void:
	for x in range(cx - radius, cx + radius + 1):
		for y in range(cy - radius, cy + radius + 1):
			if (x - cx) * (x - cx) + (y - cy) * (y - cy) <= radius * radius:
				img.set_pixel(x, y, color)



func _draw_line_on_image(img: Image, x1: int, y1: int, x2: int, y2: int, thickness: int, color: Color) -> void:
	var dx = abs(x2 - x1)
	var dy = abs(y2 - y1)
	var steps = max(dx, dy)
	if steps == 0: return
	var sx = float(x2 - x1) / steps
	var sy = float(y2 - y1) / steps
	for i in range(steps + 1):
		var px = int(x1 + sx * i)
		var py = int(y1 + sy * i)
		for tx in range(-thickness/2, thickness/2 + 1):
			for ty in range(-thickness/2, thickness/2 + 1):
				var fx = px + tx
				var fy = py + ty
				if fx >= 0 and fx < FACE_SIZE and fy >= 0 and fy < FACE_SIZE:
					img.set_pixel(fx, fy, color)

func _draw_pill_on_image(img: Image, cx: int, cy: int, w: int, h: int, color: Color) -> void:
	var r = w / 2
	_draw_circle_on_image(img, cx, cy - h/2 + r, r, color)
	_draw_circle_on_image(img, cx, cy + h/2 - r, r, color)
	for x in range(cx - r, cx + r + 1):
		for y in range(cy - h/2 + r, cy + h/2 - r + 1):
			if x >= 0 and x < FACE_SIZE and y >= 0 and y < FACE_SIZE:
				img.set_pixel(x, y, color)

func _draw_half_circle_bottom(img: Image, cx: int, cy: int, radius: int, color: Color) -> void:
	for x in range(cx - radius, cx + radius + 1):
		for y in range(cy, cy + radius + 1):
			if (x - cx) * (x - cx) + (y - cy) * (y - cy) <= radius * radius:
				if x >= 0 and x < FACE_SIZE and y >= 0 and y < FACE_SIZE:
					img.set_pixel(x, y, color)

func _draw_half_circle_top(img: Image, cx: int, cy: int, radius: int, color: Color) -> void:
	for x in range(cx - radius, cx + radius + 1):
		for y in range(cy - radius, cy + 1):
			if (x - cx) * (x - cx) + (y - cy) * (y - cy) <= radius * radius:
				if x >= 0 and x < FACE_SIZE and y >= 0 and y < FACE_SIZE:
					img.set_pixel(x, y, color)

func _draw_half_pill_top(img: Image, cx: int, cy: int, w: int, h: int, color: Color) -> void:
	var r = w / 2
	_draw_circle_on_image(img, cx, cy - h/2 + r, r, color)
	for x in range(cx - r, cx + r + 1):
		for y in range(cy - h/2 + r, cy + h/2 + 1):
			if x >= 0 and x < FACE_SIZE and y >= 0 and y < FACE_SIZE:
				img.set_pixel(x, y, color)

func _draw_angry(img: Image, cx: int, cy: int):
	# Intense pill eyes (slightly shorter and moved down)
	_draw_pill_on_image(img, cx - 24, cy - 2, 12, 20, FACE_COLOR)
	_draw_pill_on_image(img, cx + 24, cy - 2, 12, 20, FACE_COLOR)
	# Aggressive thick eyebrows (moved higher to prevent outline merging)
	_draw_line_on_image(img, cx - 38, cy - 32, cx - 12, cy - 22, 8, FACE_COLOR)
	_draw_line_on_image(img, cx + 38, cy - 32, cx + 12, cy - 22, 8, FACE_COLOR)
	# Frown (top half of a circle)
	_draw_half_circle_top(img, cx, cy + 28, 16, FACE_COLOR)

func _draw_annoyed(img: Image, cx: int, cy: int):
	# Half-closed flat-bottom eyes
	_draw_half_pill_top(img, cx - 24, cy - 8, 12, 28, FACE_COLOR)
	_draw_half_pill_top(img, cx + 24, cy - 8, 12, 28, FACE_COLOR)
	# Small flat mouth
	_draw_pill_on_image(img, cx, cy + 24, 16, 8, FACE_COLOR)

func _draw_neutral(img: Image, cx: int, cy: int):
	# Standard soft pill eyes
	_draw_pill_on_image(img, cx - 24, cy - 8, 12, 28, FACE_COLOR)
	_draw_pill_on_image(img, cx + 24, cy - 8, 12, 28, FACE_COLOR)
	# Small dot mouth
	_draw_pill_on_image(img, cx, cy + 24, 12, 8, FACE_COLOR)

func _draw_happy(img: Image, cx: int, cy: int):
	# Large soft pill eyes
	_draw_pill_on_image(img, cx - 24, cy - 8, 14, 30, FACE_COLOR)
	_draw_pill_on_image(img, cx + 24, cy - 8, 14, 30, FACE_COLOR)
	# Big D-shaped smile
	_draw_half_circle_bottom(img, cx, cy + 12, 18, FACE_COLOR)
	# Soft blush
	_draw_circle_on_image(img, cx - 36, cy + 8, 8, Color(1.0, 0.4, 0.4, 0.8))
	_draw_circle_on_image(img, cx + 36, cy + 8, 8, Color(1.0, 0.4, 0.4, 0.8))

func _draw_dizzy(img: Image, cx: int, cy: int):
	# X eyes (left)
	_draw_line_on_image(img, cx - 34, cy - 18, cx - 14, cy + 2, 6, FACE_COLOR)
	_draw_line_on_image(img, cx - 34, cy + 2, cx - 14, cy - 18, 6, FACE_COLOR)
	# X eyes (right)
	_draw_line_on_image(img, cx + 14, cy - 18, cx + 34, cy + 2, 6, FACE_COLOR)
	_draw_line_on_image(img, cx + 14, cy + 2, cx + 34, cy - 18, 6, FACE_COLOR)
	# Squiggly mouth (Zig-zag)
	_draw_line_on_image(img, cx - 16, cy + 24, cx - 8, cy + 16, 6, FACE_COLOR)
	_draw_line_on_image(img, cx - 8, cy + 16, cx, cy + 24, 6, FACE_COLOR)
	_draw_line_on_image(img, cx, cy + 24, cx + 8, cy + 16, 6, FACE_COLOR)
	_draw_line_on_image(img, cx + 8, cy + 16, cx + 16, cy + 24, 6, FACE_COLOR)

# ── Dynamic Situational Face Expressions ─────────────────────────────────────

func _draw_wince(img: Image, cx: int, cy: int):
	# Squinting shut eyes (> <)
	# Left eye >
	_draw_line_on_image(img, cx - 34, cy - 8, cx - 16, cy - 1, 6, FACE_COLOR)
	_draw_line_on_image(img, cx - 34, cy + 7, cx - 16, cy - 1, 6, FACE_COLOR)
	# Right eye <
	_draw_line_on_image(img, cx + 34, cy - 8, cx + 16, cy - 1, 6, FACE_COLOR)
	_draw_line_on_image(img, cx + 34, cy + 7, cx + 16, cy - 1, 6, FACE_COLOR)
	# Furrowed brows (positioned high with plenty of room)
	_draw_line_on_image(img, cx - 38, cy - 32, cx - 14, cy - 22, 6, FACE_COLOR)
	_draw_line_on_image(img, cx + 38, cy - 32, cx + 14, cy - 22, 6, FACE_COLOR)
	# Clenched wavy grimace
	_draw_line_on_image(img, cx - 18, cy + 24, cx - 9, cy + 20, 6, FACE_COLOR)
	_draw_line_on_image(img, cx - 9, cy + 20, cx, cy + 24, 6, FACE_COLOR)
	_draw_line_on_image(img, cx, cy + 24, cx + 9, cy + 20, 6, FACE_COLOR)
	_draw_line_on_image(img, cx + 9, cy + 20, cx + 18, cy + 24, 6, FACE_COLOR)
	# Water splash / sweat bead floating at temple
	_draw_circle_on_image(img, cx + 46, cy - 14, 4, FACE_COLOR)

func _draw_crit_pain(img: Image, cx: int, cy: int):
	# Intense agony: eyes clamped shut with extra tension creases (> < with center bar)
	_draw_line_on_image(img, cx - 34, cy - 8, cx - 16, cy - 1, 7, FACE_COLOR)
	_draw_line_on_image(img, cx - 34, cy + 7, cx - 16, cy - 1, 7, FACE_COLOR)
	_draw_line_on_image(img, cx - 36, cy - 1, cx - 16, cy - 1, 4, FACE_COLOR) # Center crease
	
	_draw_line_on_image(img, cx + 34, cy - 8, cx + 16, cy - 1, 7, FACE_COLOR)
	_draw_line_on_image(img, cx + 34, cy + 7, cx + 16, cy - 1, 7, FACE_COLOR)
	_draw_line_on_image(img, cx + 36, cy - 1, cx + 16, cy - 1, 4, FACE_COLOR) # Center crease
	
	# Deeply angled brows pressing down
	_draw_line_on_image(img, cx - 40, cy - 34, cx - 14, cy - 22, 8, FACE_COLOR)
	_draw_line_on_image(img, cx + 40, cy - 34, cx + 14, cy - 22, 8, FACE_COLOR)
	
	# Wide open shouting/screaming mouth (D-shaped frown/open oval in agony)
	_draw_half_circle_top(img, cx, cy + 30, 16, FACE_COLOR)
	# Splash beads on both sides floating free
	_draw_circle_on_image(img, cx - 46, cy - 14, 4, FACE_COLOR)
	_draw_circle_on_image(img, cx + 46, cy - 14, 4, FACE_COLOR)

func _draw_charging(img: Image, cx: int, cy: int):
	# Wide round eyes with pupils (straining / gathering solar energy / panic)
	_draw_circle_on_image(img, cx - 24, cy - 6, 12, FACE_COLOR)
	_draw_circle_on_image(img, cx + 24, cy - 6, 12, FACE_COLOR)
	# Cut out pupil centers
	_draw_circle_on_image(img, cx - 24, cy - 6, 5, Color(0, 0, 0, 0))
	_draw_circle_on_image(img, cx + 24, cy - 6, 5, Color(0, 0, 0, 0))
	# Intense sharp brows angled inward
	_draw_line_on_image(img, cx - 38, cy - 32, cx - 12, cy - 22, 8, FACE_COLOR)
	_draw_line_on_image(img, cx + 38, cy - 32, cx + 12, cy - 22, 8, FACE_COLOR)
	# Strained gritted teeth / horizontal grimace mouth
	_draw_line_on_image(img, cx - 12, cy + 26, cx + 12, cy + 26, 8, FACE_COLOR)

func _draw_dread(img: Image, cx: int, cy: int):
	# Catastrom ultimate: eyes looking downward in terror
	_draw_pill_on_image(img, cx - 24, cy - 4, 14, 26, FACE_COLOR)
	_draw_pill_on_image(img, cx + 24, cy - 4, 14, 26, FACE_COLOR)
	# High worried eyebrows (slanted upward toward center)
	_draw_line_on_image(img, cx - 38, cy - 22, cx - 12, cy - 32, 7, FACE_COLOR)
	_draw_line_on_image(img, cx + 38, cy - 22, cx + 12, cy - 32, 7, FACE_COLOR)
	# Small shivering round open mouth
	_draw_circle_on_image(img, cx, cy + 24, 12, FACE_COLOR)
	_draw_circle_on_image(img, cx, cy + 24, 5, Color(0, 0, 0, 0))

func _draw_polygon_on_image(img: Image, pts: PackedVector2Array, color: Color) -> void:
	if pts.size() < 3: return
	var min_x = FACE_SIZE
	var max_x = 0
	var min_y = FACE_SIZE
	var max_y = 0
	for p in pts:
		min_x = mini(min_x, int(p.x))
		max_x = maxi(max_x, int(p.x))
		min_y = mini(min_y, int(p.y))
		max_y = maxi(max_y, int(p.y))
	min_x = clampi(min_x, 0, FACE_SIZE - 1)
	max_x = clampi(max_x, 0, FACE_SIZE - 1)
	min_y = clampi(min_y, 0, FACE_SIZE - 1)
	max_y = clampi(max_y, 0, FACE_SIZE - 1)
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x, y), pts):
				img.set_pixel(x, y, color)

func _draw_driver_smirk(img: Image, cx: int, cy: int) -> void:
	# 1. Menacing, predatory kitsune/boss eyes (angled almond shape slanted inward)
	var pts_l = PackedVector2Array([
		Vector2(cx - 36, cy - 8),  # outer upper peak
		Vector2(cx - 16, cy + 1),  # inner corner (slanted down)
		Vector2(cx - 22, cy + 7),  # inner lower
		Vector2(cx - 36, cy + 2)   # outer lower
	])
	_draw_polygon_on_image(img, pts_l, FACE_COLOR)
	
	var pts_r = PackedVector2Array([
		Vector2(cx + 36, cy - 8),  # outer upper peak
		Vector2(cx + 16, cy + 1),  # inner corner
		Vector2(cx + 22, cy + 7),  # inner lower
		Vector2(cx + 36, cy + 2)   # outer lower
	])
	_draw_polygon_on_image(img, pts_r, FACE_COLOR)
	
	# Sharp piercing slit pupil cutouts
	_draw_line_on_image(img, cx - 26, cy - 4, cx - 26, cy + 4, 3, Color(0, 0, 0, 0))
	_draw_line_on_image(img, cx + 26, cy - 4, cx + 26, cy + 4, 3, Color(0, 0, 0, 0))
	
	# 2. Sleek, arched demon eyebrows (placed high at cy - 25 to cy - 16)
	_draw_line_on_image(img, cx - 40, cy - 25, cx - 14, cy - 16, 7, FACE_COLOR)
	_draw_line_on_image(img, cx + 40, cy - 25, cx + 14, cy - 16, 7, FACE_COLOR)
	# Inner brow downward notch
	_draw_line_on_image(img, cx - 14, cy - 16, cx - 14, cy - 11, 5, FACE_COLOR)
	_draw_line_on_image(img, cx + 14, cy - 16, cx + 14, cy - 11, 5, FACE_COLOR)
	
	# 3. Smooth, arrogant villain smirk (confident upturn on right side)
	_draw_line_on_image(img, cx - 16, cy + 27, cx - 2, cy + 28, 6, FACE_COLOR)
	_draw_line_on_image(img, cx - 2, cy + 28, cx + 12, cy + 25, 6, FACE_COLOR)
	_draw_line_on_image(img, cx + 12, cy + 25, cx + 22, cy + 18, 6, FACE_COLOR)
	_draw_line_on_image(img, cx + 21, cy + 18, cx + 24, cy + 14, 4, FACE_COLOR)
	
	# 4. Forehead Solar Crest Emblem (matching the 16-ray Driver Corona!)
	var pts_crest = PackedVector2Array([
		Vector2(cx, cy - 43),
		Vector2(cx + 6, cy - 32),
		Vector2(cx, cy - 21),
		Vector2(cx - 6, cy - 32)
	])
	_draw_polygon_on_image(img, pts_crest, FACE_COLOR)
	# Radiant crown needles radiating left/right
	_draw_line_on_image(img, cx - 7, cy - 32, cx - 16, cy - 38, 4, FACE_COLOR)
	_draw_line_on_image(img, cx + 7, cy - 32, cx + 16, cy - 38, 4, FACE_COLOR)

func _draw_driver_fury(img: Image, cx: int, cy: int) -> void:
	# 1. Burning wide angled eyes with diamond core
	var pts_l = PackedVector2Array([
		Vector2(cx - 38, cy - 4),
		Vector2(cx - 24, cy - 12),
		Vector2(cx - 14, cy + 2),
		Vector2(cx - 24, cy + 8)
	])
	_draw_polygon_on_image(img, pts_l, FACE_COLOR)
	
	var pts_r = PackedVector2Array([
		Vector2(cx + 38, cy - 4),
		Vector2(cx + 24, cy - 12),
		Vector2(cx + 14, cy + 2),
		Vector2(cx + 24, cy + 8)
	])
	_draw_polygon_on_image(img, pts_r, FACE_COLOR)
	
	# Piercing pupil cutout
	_draw_circle_on_image(img, cx - 24, cy - 2, 4, Color(0, 0, 0, 0))
	_draw_circle_on_image(img, cx + 24, cy - 2, 4, Color(0, 0, 0, 0))
	
	# 2. Aggressive heavy brows
	_draw_line_on_image(img, cx - 42, cy - 28, cx - 12, cy - 18, 8, FACE_COLOR)
	_draw_line_on_image(img, cx + 42, cy - 28, cx + 12, cy - 18, 8, FACE_COLOR)
	
	# 3. Maniacal wide grin (clenched sharp teeth)
	var pts_mouth = PackedVector2Array([
		Vector2(cx - 22, cy + 22),
		Vector2(cx + 22, cy + 22),
		Vector2(cx + 18, cy + 32),
		Vector2(cx - 18, cy + 32)
	])
	_draw_polygon_on_image(img, pts_mouth, FACE_COLOR)
	# Tooth grid lines
	_draw_line_on_image(img, cx - 20, cy + 27, cx + 20, cy + 27, 2, Color(0, 0, 0, 0))
	_draw_line_on_image(img, cx - 7, cy + 23, cx - 7, cy + 31, 2, Color(0, 0, 0, 0))
	_draw_line_on_image(img, cx + 7, cy + 23, cx + 7, cy + 31, 2, Color(0, 0, 0, 0))
	
	# 4. Blazing Forehead Crest with 3 coronal rays
	var pts_crest = PackedVector2Array([
		Vector2(cx, cy - 44),
		Vector2(cx + 7, cy - 31),
		Vector2(cx, cy - 18),
		Vector2(cx - 7, cy - 31)
	])
	_draw_polygon_on_image(img, pts_crest, FACE_COLOR)
	_draw_line_on_image(img, cx - 8, cy - 34, cx - 18, cy - 41, 4, FACE_COLOR)
	_draw_line_on_image(img, cx + 8, cy - 34, cx + 18, cy - 41, 4, FACE_COLOR)

func _draw_overtime_shock(img: Image, cx: int, cy: int) -> void:
	# 1. Shrunk / contracted pill eyes (pupils shrunk to small pills in utter shock)
	_draw_pill_on_image(img, cx - 24, cy - 4, 8, 14, FACE_COLOR)
	_draw_pill_on_image(img, cx + 24, cy - 4, 8, 14, FACE_COLOR)
	
	# 2. High arched startled / worried eyebrows (angled high above contracted eyes)
	_draw_line_on_image(img, cx - 38, cy - 22, cx - 14, cy - 28, 6, FACE_COLOR)
	_draw_line_on_image(img, cx + 38, cy - 22, cx + 14, cy - 28, 6, FACE_COLOR)
	
	# 3. Gaping shivering round "O" jaw in disbelief
	_draw_circle_on_image(img, cx, cy + 25, 12, FACE_COLOR)
	_draw_circle_on_image(img, cx, cy + 25, 5, Color(0, 0, 0, 0))
	
	# 4. Prominent procedural sweat droplet bead on right temple
	_draw_circle_on_image(img, cx + 44, cy - 10, 6, FACE_COLOR)
	var pts_drop = PackedVector2Array([
		Vector2(cx + 47, cy - 22),
		Vector2(cx + 39, cy - 10),
		Vector2(cx + 49, cy - 10)
	])
	_draw_polygon_on_image(img, pts_drop, FACE_COLOR)
	_draw_circle_on_image(img, cx + 46, cy + 4, 3, FACE_COLOR)

func _update_sun_face(ratio: float) -> void:
	if not is_instance_valid(sun_face): return
	sun_face.visible = true
	var expression: String
	var target_color: Color = Color(2.0, 2.0, 2.0, 0.7) # Bright glowing white face (semi-transparent)
	
	var has_driver: bool = (solar_convergence_mgr != null and solar_convergence_mgr.is_driver_active())

	if has_driver:
		if phase2_triggered or (solar_convergence_mgr and solar_convergence_mgr.current_state == SolarConvergenceManager.State.OMEGA_SUN):
			expression = "driver_fury"
		else:
			expression = "driver_smirk"
	else:
		if ratio >= 0.75: 
			expression = "angry"
		elif ratio >= 0.50: 
			expression = "annoyed"
		elif ratio >= 0.25: 
			expression = "neutral"
		else: 
			expression = "happy"
		
	# Dynamic situational reaction overrides (hierarchical priority)
	# 1. Sustained water hit / critical hit on weakpoint
	if sun_hit_reaction_timer > 0.0:
		if sun_hit_was_crit:
			expression = "crit_pain"
		else:
			expression = "wince"
			
	# 2. Solar Flare charging / telegraph
	var has_charging_flare: bool = false
	for flare in active_flares:
		if "charge_timer" in flare and flare["charge_timer"] > 0.0:
			has_charging_flare = true
			break
	if has_charging_flare:
		if has_driver:
			expression = "driver_fury"
		else:
			expression = "charging"
		
	# 3. Catastrom black hole grab
	if is_catastrom_active:
		expression = "dread"
		
	# 4. Overtime "Paid in Full" shock
	if is_overtime:
		expression = "overtime_shock"
		
	# 5. Sun Frozen / Defeated (highest priority)
	if is_sun_frozen:
		expression = "dizzy"

	if sun_face.texture != face_textures.get(expression):
		sun_face.texture = face_textures.get(expression)
	
	if is_sun_frozen:
		sun_face.modulate = Color(0.2, 0.5, 2.5) # Deep icy blue flash
	elif is_overtime:
		sun_face.modulate = Color(2.4, 2.0, 1.4, 0.95) # Pale amber shock glow
	elif has_charging_flare:
		sun_face.modulate = Color(2.5, 1.4, 0.6, 0.95) # Fiery solar charge glow
	elif sun_hit_reaction_timer > 0.0 and sun_hit_was_crit:
		sun_face.modulate = Color(2.8, 2.8, 3.2, 0.95) # Brilliant white-hot critical flash
	elif has_driver:
		if expression == "driver_fury":
			sun_face.modulate = Color(2.6, 1.8, 0.8, 0.95) # Intense incandescent golden-amber radiance
		else:
			sun_face.modulate = Color(2.2, 2.2, 1.8, 0.85) # Superior golden-white apex luster
	else:
		sun_face.modulate = target_color
	
	sun_face.visible = sun.visible

func _vibrate(weak: float, strong: float, duration: float) -> void:
	if GameState.vibration_enabled:
		Input.start_joy_vibration(0, weak, strong, duration)

func _stop_vibrate() -> void:
	Input.stop_joy_vibration(0)

func shake(duration: float, strength: float) -> void:
	if reduce_motion:
		return
	is_shaking = true
	var origin = camera.position
	var elapsed = 0.0
	while elapsed < duration:
		if get_tree().paused:
			break
		var offset = Vector3(
			randf_range(-strength, strength),
			randf_range(-strength, strength),
			0
		)
		camera.position = origin + offset
		elapsed += get_process_delta_time()
		await get_tree().process_frame
	
	camera.position = origin
	is_shaking = false

func _sync_light_to_sun() -> void:
	if sun and dir_light:
		var ref_pos = gun.global_position if (gun and gun.is_inside_tree()) else gun_base_pos
		var sun_pos = sun.global_position if sun.is_inside_tree() else sun_base_pos
		var light_dir = (ref_pos - sun_pos).normalized()
		dir_light.transform.basis = Basis.looking_at(light_dir, Vector3.UP)

func _adjust_gun_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var count = node.get_surface_override_material_count()
		if count == 0 and node.mesh:
			count = node.mesh.get_surface_count()
		for i in range(count):
			var mat = node.get_surface_override_material(i)
			if not mat and node.mesh:
				mat = node.mesh.surface_get_material(i)
			if mat is StandardMaterial3D:
				var new_mat = mat.duplicate() as StandardMaterial3D
				if GameState.is_gold_skin_active():
					var is_energy_mat = false
					if GameState.current_weapon_id == "kitsune":
						var rname = mat.resource_name
						if "Cyan" in rname or "Hamon" in rname or "Translucent" in rname:
							is_energy_mat = true
					
					if not is_energy_mat:
						new_mat.albedo_color = Color(1.0, 0.85, 0.1) # Solid Gold!
						new_mat.albedo_texture = null
						new_mat.metallic = 0.85
						new_mat.roughness = 0.18
				elif GameState.current_weapon_id != "kitsune":
					# Stylized semi-gloss toon finish with warm horizon rim lighting
					new_mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
					new_mat.roughness = 0.36
					new_mat.metallic = 0.15
					new_mat.metallic_specular = 0.65
					new_mat.rim_enabled = true
					new_mat.rim = 0.50
					new_mat.rim_tint = 0.40
				node.set_surface_override_material(i, new_mat)
				
				if GameState.current_weapon_id == "kitsune":
					var rname = mat.resource_name
					if "Cyan" in rname or "Hamon" in rname or (new_mat.emission_enabled and (new_mat.emission.b > 0.5 or new_mat.albedo_color.b > 0.7)):
						if not kitsune_water_materials.has(new_mat):
							kitsune_water_materials.append(new_mat)
	for child in node.get_children():
		_adjust_gun_materials(child)

func _setup_blaster_water_reservoir(gun_root: Node3D) -> void:
	blaster_fluid_core = null
	blaster_fluid_mat = null
	
	if GameState.current_weapon_id == "kitsune":
		return
		
	var reservoir = Node3D.new()
	reservoir.name = "WaterReservoir"
	
	# Position horizontally on the upper-left of the blaster body in first-person view
	var pos = Vector3(-0.065, 0.11, 0.02)
	if GameState.current_weapon_id == "tidal":
		pos = Vector3(-0.085, 0.14, 0.06)
	elif GameState.current_weapon_id == "heavy":
		pos = Vector3(-0.075, 0.12, 0.0)
	elif GameState.current_weapon_id == "precision":
		pos = Vector3(-0.05, 0.09, 0.04)
	elif GameState.current_weapon_id == "scatter":
		pos = Vector3(0.065, 0.11, -0.02)
	reservoir.position = pos
	reservoir.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	
	# 1. Outer clear glass vial
	var glass_mesh = CylinderMesh.new()
	glass_mesh.top_radius = 0.022
	glass_mesh.bottom_radius = 0.022
	glass_mesh.height = 0.16
	
	var glass_mat = StandardMaterial3D.new()
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.albedo_color = Color(0.85, 0.98, 1.0, 0.25)
	glass_mat.roughness = 0.08
	glass_mat.metallic = 0.15
	glass_mat.rim_enabled = true
	glass_mat.rim = 0.6
	glass_mat.rim_tint = 0.5
	
	var glass_inst = MeshInstance3D.new()
	glass_inst.name = "GlassCasing"
	glass_inst.mesh = glass_mesh
	glass_inst.material_override = glass_mat
	reservoir.add_child(glass_inst)
	
	# 2. Mounting metal collars on ends
	var collar_mesh = CylinderMesh.new()
	collar_mesh.top_radius = 0.025
	collar_mesh.bottom_radius = 0.025
	collar_mesh.height = 0.016
	
	var collar_mat = StandardMaterial3D.new()
	collar_mat.albedo_color = Color(0.85, 0.72, 0.28) # Warm brass / cyber gold collar
	collar_mat.metallic = 0.8
	collar_mat.roughness = 0.25
	
	var collar_front = MeshInstance3D.new()
	collar_front.mesh = collar_mesh
	collar_front.material_override = collar_mat
	collar_front.position = Vector3(0, 0.075, 0)
	reservoir.add_child(collar_front)
	
	var collar_back = MeshInstance3D.new()
	collar_back.mesh = collar_mesh
	collar_back.material_override = collar_mat
	collar_back.position = Vector3(0, -0.075, 0)
	reservoir.add_child(collar_back)
	
	# 3. Inner glowing fluid core
	var fluid_mesh = CylinderMesh.new()
	fluid_mesh.top_radius = 0.018
	fluid_mesh.bottom_radius = 0.018
	fluid_mesh.height = 0.14
	
	blaster_fluid_mat = StandardMaterial3D.new()
	blaster_fluid_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blaster_fluid_mat.albedo_color = Color(0.2, 0.9, 1.0, 0.85)
	blaster_fluid_mat.emission_enabled = true
	blaster_fluid_mat.emission = Color(0.15, 0.75, 1.0)
	blaster_fluid_mat.emission_energy_multiplier = 1.3
	blaster_fluid_mat.roughness = 0.2
	
	blaster_fluid_core = MeshInstance3D.new()
	blaster_fluid_core.name = "FluidCore"
	blaster_fluid_core.mesh = fluid_mesh
	blaster_fluid_core.material_override = blaster_fluid_mat
	reservoir.add_child(blaster_fluid_core)
	
	gun_root.add_child(reservoir)

func _process_blaster_water_reservoir(delta: float) -> void:
	if not is_instance_valid(blaster_fluid_core) or not blaster_fluid_mat:
		return
	
	var water_pct = clampf(water_tank / maxf(MAX_WATER, 0.001), 0.0, 1.0)
	var target_scale_y = maxf(water_pct, 0.04)
	blaster_fluid_core.scale.y = lerpf(blaster_fluid_core.scale.y, target_scale_y, delta * 14.0)
	blaster_fluid_core.position.y = -0.07 * (1.0 - target_scale_y)
	
	var target_col: Color
	var target_energy: float
	if water_pct <= 0.001:
		target_col = Color(0.12, 0.35, 0.50)
		target_energy = 0.2
	elif water_pct < 0.25:
		var warn_t = 1.0 - (water_pct / 0.25)
		target_col = Color(0.2, 0.9, 1.0).lerp(Color(1.0, 0.48, 0.12), warn_t)
		target_energy = 1.0 + 0.8 * abs(sin(Time.get_ticks_msec() * 0.008))
	else:
		target_col = Color(0.2, 0.9, 1.0)
		target_energy = 1.5 if is_shooting else 1.0
	
	blaster_fluid_mat.emission = target_col
	blaster_fluid_mat.emission_energy_multiplier = target_energy
	blaster_fluid_mat.albedo_color = Color(target_col.r, target_col.g, target_col.b, 0.85)

func _setup_sun_mesh_and_material(node: Node) -> MeshInstance3D:
	var first_mesh: MeshInstance3D = null
	if node is MeshInstance3D:
		first_mesh = node
		var mat = node.mesh.surface_get_material(0) if node.mesh else null
		if mat:
			sun_mat = mat.duplicate() as StandardMaterial3D
		else:
			sun_mat = StandardMaterial3D.new()
		sun_mat.emission_enabled = true
		sun_mat.emission = Color(1.0, 0.7, 0.2)
		sun_mat.emission_energy_multiplier = 1.8
		node.set_surface_override_material(0, sun_mat)
	for child in node.get_children():
		var found = _setup_sun_mesh_and_material(child)
		if found and not first_mesh:
			first_mesh = found
	return first_mesh

func _build_god_rays_mesh() -> Mesh:
	var quad = QuadMesh.new()
	quad.size = Vector2(65.0, 65.0)
	return quad


# ─────────────────────────────────────────────────────────────────────────────
# On hit
# ─────────────────────────────────────────────────────────────────────────────
func _on_hit(delta: float, target_pos: Vector3) -> void:
	if not is_sun_shielded:
		_update_sun_sizzle_steam(target_pos, delta)
	else:
		_stop_sun_sizzle_steam()
		
	if is_instance_valid(sun_hit_tween):
		sun_hit_tween.kill()
	sun_hit_tween = create_tween()
	sun_hit_tween.tween_method(func(val): sun_mat.emission_energy_multiplier = val, 1.0, 3.5, 0.06)
	sun_hit_tween.tween_method(func(val): sun_mat.emission_energy_multiplier = val, 3.5, 1.0, 0.12)
	if not is_shaking:
		var strength = 0.015
		if GameState.current_weapon_id == "heavy": strength = 0.025
		elif GameState.current_weapon_id == "precision": strength = 0.005
		elif GameState.current_weapon_id == "tidal": strength = 0.035
		elif GameState.current_weapon_id == "kitsune": strength = 0.02
		shake(0.12, strength)
	var is_critical: bool = false
	if is_shooting:
		if sunspot_node:
			var spot_dist = target_pos.distance_to(sunspot_node.global_position)
			if spot_dist < 2.5:
				is_critical = true
			if active_weather == "coronal_eclipse" and spot_dist < 4.5:
				sunspot_illumination_timer = 2.5
				
		# Continuous Spray Thermal Falloff (Lever 4)
		if last_spray_hit_pos != Vector3.ZERO and target_pos.distance_to(last_spray_hit_pos) < 1.0:
			continuous_spray_timer += delta
		else:
			continuous_spray_timer = max(0.0, continuous_spray_timer - delta * 3.0)
		last_spray_hit_pos = target_pos
		spray_idle_timer = 0.0
		
		if continuous_spray_timer <= 3.0:
			current_spray_efficiency = 1.0
		else:
			var falloff_t = clamp((continuous_spray_timer - 3.0) / 3.0, 0.0, 1.0)
			current_spray_efficiency = lerpf(1.0, 0.70, falloff_t)
				
		var damage_mult: float = 1.0
		if is_celestial_awakened:
			damage_mult *= 2.0
		if GameState.is_survival_mode:
			if GameState.current_wave >= 5:
				damage_mult = 1.0 + (GameState.current_wave - 4) * 0.15 # +15% damage per wave past wave 4
			
			# Soft Resistance: Diminishing returns against continuous water damage at wave 100+
			if GameState.current_wave >= 100:
				var resist = max(0.2, 1.0 - (GameState.current_wave - 100) * 0.01)
				damage_mult *= resist
				
		# Soft Cover: Drifting Beach Clouds absorb 50% of water spray when passing in front
		if is_instance_valid(cloud_layer) and cloud_layer.has_method("check_water_spray"):
			var aim_origin = muzzle.global_position if is_instance_valid(muzzle) else (camera.global_position if is_instance_valid(camera) else Vector3.ZERO)
			var aim_dir = (target_pos - aim_origin).normalized() if target_pos != aim_origin else Vector3.FORWARD
			var cloud_hit = cloud_layer.check_water_spray(aim_origin, aim_dir)
			if cloud_hit.get("hit", false):
				damage_mult *= 0.5
				if steam_particles and randf() < 0.2:
					steam_particles.global_position = cloud_hit.get("hit_pos", target_pos)
					steam_particles.restart()
				GameState.add_score(int(15 * delta * 10))
				
		# Solar Wind Surge Thermal Evaporation: Light water spray partially vaporizes in the scorching coronal blast (negated by Solar Sail)
		if wind_state == 2 and solar_wind_enabled:
			if not GameState.solar_sail_active:
				if GameState.current_weapon_id != "heavy" and GameState.current_weapon_id != "precision":
					damage_mult *= 0.70 # -30% cooling efficiency on fine droplet sprays
					
		# Tailwind Drive: Boosts cooling power based on active wind knots
		if current_wind_knots > 0.0 and GameState.wind_cooling_per_knot > 0.0:
			damage_mult *= (1.0 + GameState.wind_cooling_per_knot * current_wind_knots)
				
		if is_critical:
			var crit_mult = current_weapon_crit * GameState.crit_damage_mult
			if current_wind_knots >= 25.0 and GameState.slipstream_crit_bonus > 0.0:
				crit_mult += GameState.slipstream_crit_bonus
			var dmg = current_weapon_power * crit_mult * damage_mult * current_spray_efficiency * delta
			if active_weather == "coronal_eclipse":
				dmg *= 1.5 # Coronal Weakpoint Exposure: +50% cooling damage on illuminated sunspot!
			if is_sun_shielded:
				dmg = 0.0 # Shield completely nullifies water damage
				_on_shield_deflect(target_pos)
				if is_drone_shield_active:
					drone_shield_spray_duration += delta
					if drone_shield_spray_duration >= 0.5:
						drone_shield_spray_duration = -2.5
						if hud and hud.has_method("show_drones_shield_hint"):
							hud.show_drones_shield_hint()
				else:
					shield_spray_duration += delta
					if shield_spray_duration >= 0.6:
						shield_spray_duration = -2.0
						if hud and hud.has_method("show_shield_shatter_hint"):
							hud.show_shield_shatter_hint()
			else:
				shield_spray_duration = max(0.0, shield_spray_duration - delta * 2.0)
				drone_shield_spray_duration = max(0.0, drone_shield_spray_duration - delta * 2.0)
				if active_mirages.size() > 0:
					# Striking the true Sun deals 1.5x bonus damage directly to the mirage overshield!
					mirage_hp -= dmg * 1.5
					if hud and hud.has_method("update_mirage_hp"):
						hud.update_mirage_hp(mirage_hp, max_mirage_hp)
					if mirage_hp <= 0.0:
						_end_mirage()
						active_mirages.clear()
						if hud and hud.has_method("update_mirage_hp"):
							hud.update_mirage_hp(0, 100)
				else:
					temperature = max(0.0, temperature - dmg)
					
				var c_mult = 1.0
				if combo_active:
					c_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2))
				var surge_ult_boost = (1.0 + GameState.solar_sail_ult_bonus) if (wind_state == 2 and solar_wind_enabled and GameState.solar_sail_active) else 1.0
				var ult_gain = (dmg * c_mult * catastrom_buff * GameState.catastrom_charge_mult * surge_ult_boost / 1200.0)
				if GameState.current_weapon_id == "kitsune":
					if not is_celestial_awakened:
						GameState.celestial_charge = min(1.0, GameState.celestial_charge + ult_gain)
				else:
					var can_catastrom = (GameState.level >= 4 or (GameState.is_survival_mode and GameState.current_wave >= 4))
					if can_catastrom:
						GameState.catastrom_charge = min(1.0, GameState.catastrom_charge + ult_gain)
				GameState.add_score(int(dmg * 10.0 * c_mult))
				if sizzle_sfx and not sizzle_sfx.playing:
					sizzle_sfx.play()
				if steam_particles:
					steam_particles.global_position = sunspot_node.global_position
					steam_particles.restart()
				critical_hit.emit()
		else:
			var dmg = current_weapon_power * GameState.base_cooling_mult * damage_mult * current_spray_efficiency * delta
			if is_sun_shielded:
				dmg = 0.0 # Shield completely nullifies water damage
				_on_shield_deflect(target_pos)
				if is_drone_shield_active:
					drone_shield_spray_duration += delta
					if drone_shield_spray_duration >= 0.5:
						drone_shield_spray_duration = -2.5
						if hud and hud.has_method("show_drones_shield_hint"):
							hud.show_drones_shield_hint()
				else:
					shield_spray_duration += delta
					if shield_spray_duration >= 0.6:
						shield_spray_duration = -2.0
						if hud and hud.has_method("show_shield_shatter_hint"):
							hud.show_shield_shatter_hint()
			else:
				shield_spray_duration = max(0.0, shield_spray_duration - delta * 2.0)
				drone_shield_spray_duration = max(0.0, drone_shield_spray_duration - delta * 2.0)
				if active_mirages.size() > 0:
					# Striking the true Sun deals 1.5x bonus damage directly to the mirage overshield!
					mirage_hp -= dmg * 1.5
					if hud and hud.has_method("update_mirage_hp"):
						hud.update_mirage_hp(mirage_hp, max_mirage_hp)
					if mirage_hp <= 0.0:
						_end_mirage()
						active_mirages.clear()
						if hud and hud.has_method("update_mirage_hp"):
							hud.update_mirage_hp(0, 100)
				else:
					temperature = max(0.0, temperature - dmg)
					
				var c_mult = 1.0
				if combo_active:
					c_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2))
				var surge_ult_boost_body = (1.0 + GameState.solar_sail_ult_bonus) if (wind_state == 2 and solar_wind_enabled and GameState.solar_sail_active) else 1.0
				var ult_gain_body = (dmg * c_mult * catastrom_buff * GameState.catastrom_charge_mult * surge_ult_boost_body / 1200.0)
				if GameState.current_weapon_id == "kitsune":
					if not is_celestial_awakened:
						GameState.celestial_charge = min(1.0, GameState.celestial_charge + ult_gain_body)
				else:
					var can_catastrom = (GameState.level >= 4 or (GameState.is_survival_mode and GameState.current_wave >= 4))
					if can_catastrom:
						GameState.catastrom_charge = min(1.0, GameState.catastrom_charge + ult_gain_body)
				GameState.add_score(int(dmg * 5.0 * c_mult))
				projectile_hit.emit()
				if sizzle_sfx and not sizzle_sfx.playing and randf() < 0.25:
					sizzle_sfx.pitch_scale = randf_range(0.95, 1.25)
					sizzle_sfx.play()
			
	if not is_sun_shielded and hit_cooldown <= 0.0:
		hit_sfx.play()
		hit_cooldown = HIT_COOLDOWN
		
		var damage_mult: float = 1.0
		if GameState.is_survival_mode and GameState.current_wave >= 5:
			damage_mult = 1.0 + (GameState.current_wave - 4) * 0.15
			
		# Spawn floating number (calculating DPS burst for the popup)
		var dmg_val = current_weapon_power * damage_mult
		if is_critical: dmg_val *= (current_weapon_crit * GameState.crit_damage_mult)
		_spawn_damage_number(dmg_val, is_critical, target_pos)
		
	_update_sky(false)
	
	if not particles.emitting:
		particles.restart()
	if not steam_particles.emitting:
		steam_particles.restart()
	if randf() < 0.3:
		_spawn_splash(sunspot_node.global_position)
	

		
	# Game Feel: Gun Recoil (Push gun back towards camera)
	gun.position.z += 0.05 
	gun.position.y += 0.02
	
	# Game Feel: Sun Hit Reaction & Kinetic Shake
	sun_hit_reaction_timer = 0.22
	sun_hit_was_crit = is_critical
	if is_critical:
		sun_face_shake = 0.08
	elif GameState.current_weapon_id == "heavy":
		sun_face_shake = 0.06
	else:
		sun_face_shake = 0.03
			
	# Game Feel: Hit Flashing (Sun flashes white/blue briefly)
	if not is_sun_frozen:
		sun_mat.emission = Color(1.5, 1.5, 2.0)
	# Force an immediate visual update override which will be reset next frame by _update_sky
	
	if temperature <= 0.0:
		_check_sun_defeat()

func _update_sun_sizzle_steam(target_pos: Vector3, _delta: float) -> void:
	if not is_instance_valid(sun_sizzle_steam): return
	
	sun_sizzle_steam.global_position = target_pos
	if not sun_sizzle_steam.emitting:
		sun_sizzle_steam.emitting = true
		
	var c_mult: float = 1.0
	if combo_active:
		c_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2))
	
	# Localized thermal falloff boost: superheated areas emit thicker, higher-velocity vapor plumes
	var thermal_boost: float = 1.0 + clamp(continuous_spray_timer / 3.0, 0.0, 1.2)
	var billow_scale: float = (1.0 + (c_mult - 1.0) * 0.35) * thermal_boost
	
	if sun_sizzle_process_mat:
		sun_sizzle_process_mat.scale_min = 0.45 * billow_scale
		sun_sizzle_process_mat.scale_max = 1.25 * billow_scale
		sun_sizzle_process_mat.initial_velocity_min = 2.5 * (1.0 + (c_mult - 1.0) * 0.25)
		sun_sizzle_process_mat.initial_velocity_max = 5.0 * (1.0 + (c_mult - 1.0) * 0.25)
		sun_sizzle_process_mat.gravity = Vector3(0.0, 5.0 + (thermal_boost - 1.0) * 4.0, 0.0)
	
	if sun_sizzle_mesh_mat:
		var target_alpha = clamp(0.32 + (c_mult - 1.0) * 0.08 + (thermal_boost - 1.0) * 0.12, 0.28, 0.58)
		sun_sizzle_mesh_mat.albedo_color.a = target_alpha

func _stop_sun_sizzle_steam() -> void:
	if is_instance_valid(sun_sizzle_steam) and sun_sizzle_steam.emitting:
		sun_sizzle_steam.emitting = false
# ─────────────────────────────────────────────────────────────────────────────
# Temp system / Middle States
# ─────────────────────────────────────────────────────────────────────────────
func _update_sky(instant: bool) -> void:
	var ratio = temperature / current_max_temp
	ratio = clamp(ratio, 0.0, 1.0)
	
	# Drive shader sky heat uniform — controls orange→blue sky transition
	if _sky_shader_mat:
		_sky_shader_mat.set_shader_parameter("sun_heat", ratio)
		_sky_shader_mat.set_shader_parameter("eclipse_mix", weather_blend if active_weather == "eclipse" else 0.0)
		_sky_shader_mat.set_shader_parameter("coronal_mix", weather_blend if active_weather == "coronal_eclipse" else 0.0)
		
	if seagull_layer and "current_weather" in seagull_layer:
		seagull_layer.current_weather = active_weather
		
	# Drive heat haze screen distortion based on temperature heat ratio
	if haze_mat:
		haze_mat.set_shader_parameter("heat_ratio", ratio)
		
	# Dynamic cool transition factor
	var cool_ratio = 1.0 - ratio
	
	# Drive water shader sun_heat and sun_position uniforms
	if water_mat and water_mat is ShaderMaterial:
		water_mat.set_shader_parameter("sun_heat", ratio)
		var s_pos = sun.global_position if is_instance_valid(sun) else sun_base_pos
		water_mat.set_shader_parameter("sun_position", s_pos)

	# Weather Overrides (Smoothly blended from dynamic heat base)
	var base_amb = Color(0.75, 0.65, 0.6).lerp(Color(0.40, 0.46, 0.68), cool_ratio * 0.70)
	var base_dir = Color(1.0, 0.75, 0.35).lerp(Color(0.68, 0.82, 1.0), cool_ratio * 0.75)
	var base_sand_emission = lerpf(0.15, 0.05, cool_ratio) # Dim sunset glow into gentle twilight ambient
	var base_sand_color = Color(0.95, 0.88, 0.75).lerp(Color(0.82, 0.80, 0.88), cool_ratio * 0.35)
	
	var target_amb = base_amb
	var target_dir = base_dir
	var target_sand_emission = base_sand_emission
	var target_sand_color = base_sand_color
	
	if active_weather == "rain":
		target_amb = Color(0.4, 0.45, 0.6)
		target_dir = Color(0.6, 0.65, 0.8)
		target_sand_color = Color(0.5, 0.55, 0.65) # Cool blue/grey sand
		target_sand_emission = 0.08
	elif active_weather == "eclipse":
		target_amb = Color(0.16, 0.22, 0.38) # Cold lunar indigo
		target_dir = Color(0.42, 0.54, 0.78) # Silvery moonlight
		target_sand_color = Color(0.32, 0.38, 0.50) # Moonlit silver-indigo sand
		target_sand_emission = 0.04
	elif active_weather == "coronal_eclipse":
		target_amb = Color(0.24, 0.05, 0.32) # Deep velvet violet
		target_dir = Color(0.50, 0.10, 0.60) # Searing neon magenta-violet prominence light
		target_sand_color = Color(0.30, 0.15, 0.40) # Dark velvet purple sand
		target_sand_emission = 0.07
		
	if world_env and world_env.environment:
		var env = world_env.environment
		env.ambient_light_color = base_amb.lerp(target_amb, weather_blend)
		var sunset_fog = Color(0.95, 0.68, 0.35)
		var twilight_fog = Color(0.48, 0.68, 0.92) # Luminous ethereal twilight azure (retains soft silver-blue god rays)
		var base_fog = sunset_fog.lerp(twilight_fog, cool_ratio * 0.85)
		if active_weather == "eclipse":
			env.volumetric_fog_albedo = base_fog.lerp(Color(0.14, 0.20, 0.34), weather_blend) # Eerie silver-blue mist
		elif active_weather == "coronal_eclipse":
			env.volumetric_fog_albedo = base_fog.lerp(Color(0.24, 0.05, 0.32), weather_blend) # Heavy magenta-violet ion haze
		else:
			env.volumetric_fog_albedo = base_fog.lerp(target_amb, weather_blend)
		env.volumetric_fog_density = lerpf(0.0075, 0.0055, cool_ratio) # Serene lower fog level in twilight so night sky remains crisp
		
	if ambient_motes_mat:
		var ember_col = Color(1.0, 0.78, 0.30, 0.85) # High heat solar ember
		var twilight_firefly_col = Color(0.35, 0.95, 0.70, 0.75) # Cool twilight firefly mote
		var target_col = ember_col.lerp(twilight_firefly_col, cool_ratio)
		if active_weather == "eclipse":
			target_col = Color(0.70, 0.88, 1.0, 0.85) # Crisp silver-blue starlight embers
		elif active_weather == "coronal_eclipse":
			target_col = Color(1.0, 0.25, 0.90, 0.90) # Electric neon magenta coronal spark embers
		elif active_weather == "rain":
			target_col = Color(0.60, 0.75, 0.90, 0.35) # Dim raindrop mist
		ambient_motes_mat.albedo_color = target_col
		
	if dir_light:
		dir_light.light_color = base_dir.lerp(target_dir, weather_blend)
		dir_light.light_energy = lerpf(1.35, 0.90, cool_ratio * 0.45)
		dir_light.light_volumetric_fog_energy = lerpf(1.7, 1.15, cool_ratio) # Soft, ethereal lower-level god rays in blue twilight
		
	if ground_mat:
		var current_emission_col = base_sand_color.lerp(target_sand_color, weather_blend)
		var current_emission_energy = lerp(base_sand_emission, target_sand_emission, weather_blend)
		
		# Wetness blending
		ground_mat.albedo_color = base_sand_color.lerp(base_sand_color.darkened(0.5), sand_wetness)
		ground_mat.roughness = lerp(1.0, 0.2, sand_wetness)
		ground_mat.metallic_specular = lerp(0.0, 0.8, sand_wetness)
		
		# Wet sand also extinguishes the glow
		ground_mat.emission = current_emission_col.lerp(current_emission_col.darkened(0.7), sand_wetness)
		ground_mat.emission_energy_multiplier = lerp(current_emission_energy, 0.0, sand_wetness)
		ground_mat.emission_enabled = true

	var clouds_node = get_node_or_null("CloudLayer")
	if clouds_node:
		if clouds_node.has_method("set_weather_blend"):
			clouds_node.set_weather_blend(active_weather, weather_blend)
		if clouds_node.has_method("set_sun_heat"):
			clouds_node.set_sun_heat(ratio)

	# Sun visual phases (Middle states)
	var sun_base_albedo = Color.WHITE
	var sun_base_emission = Color(1.0, 0.7, 0.2)
	var ray_base_emission = Color(0.95, 0.35, 0.1)
	var ray_base_albedo = Color(0.95, 0.35, 0.1)
	var t_bob_spd = 2.0
	var t_bob_amp = 0.8
	var emission_mult = 1.8
	
	if not is_sun_frozen:
		if temperature > 75.0:
			sun_base_emission = Color(1.0, 0.7, 0.2)
			ray_base_emission = Color(0.95, 0.35, 0.1)
			ray_base_albedo = Color(0.95, 0.35, 0.1)
			t_bob_spd = 2.0
			t_bob_amp = 0.8
		elif temperature > 40.0:
			sun_base_emission = Color(1.0, 0.85, 0.4)
			ray_base_emission = Color(0.85, 0.45, 0.2)
			ray_base_albedo = Color(0.85, 0.45, 0.2)
			t_bob_spd = 1.2
			t_bob_amp = 0.5
		else:
			sun_base_emission = Color(0.7, 0.7, 1.0)
			ray_base_emission = Color(0.35, 0.45, 0.75)
			ray_base_albedo = Color(0.35, 0.45, 0.75)
			t_bob_spd = 0.5
			t_bob_amp = 0.5
			
	if active_weather == "eclipse":
		sun_base_albedo = sun_base_albedo.lerp(Color(0.01, 0.015, 0.025), weather_blend)
		emission_mult = lerpf(1.8, 0.0, weather_blend) # Kill the sun's internal emission completely
		ray_base_emission = ray_base_emission.lerp(Color(0.88, 0.96, 1.0), weather_blend) # Radiant pearlescent silver-white diamond ring corona!
		ray_base_albedo = ray_base_albedo.lerp(Color(0.72, 0.85, 1.0), weather_blend) # Silvery-blue lunar halo
		t_bob_spd = lerpf(t_bob_spd, 0.15, weather_blend)
		t_bob_amp = lerpf(t_bob_amp, 0.15, weather_blend)
	elif active_weather == "coronal_eclipse":
		sun_base_albedo = sun_base_albedo.lerp(Color(0.005, 0.002, 0.01), weather_blend) # Pitch black silhouette
		emission_mult = lerpf(1.8, 0.0, weather_blend)
		ray_base_emission = ray_base_emission.lerp(Color(1.0, 0.15, 0.85), weather_blend) # Searing neon magenta coronal prominence
		ray_base_albedo = ray_base_albedo.lerp(Color(0.85, 0.10, 0.95), weather_blend) # Deep electric violet
		t_bob_spd = lerpf(t_bob_spd, 0.35, weather_blend)
		t_bob_amp = lerpf(t_bob_amp, 0.35, weather_blend)
		
	sun_mat.albedo_color = sun_base_albedo
	sun_mat.emission = sun_base_emission
	sun_mat.emission_energy_multiplier = emission_mult
	if sun_ray_mat:
		sun_ray_mat.emission = ray_base_emission
		var cool_ray_alpha = lerpf(0.30, 0.95, ratio) # Keeps subtle, low-opacity crown when cool
		sun_ray_mat.albedo_color = Color(ray_base_albedo.r, ray_base_albedo.g, ray_base_albedo.b, cool_ray_alpha)
		var base_mult = 1.5 if temperature > 75.0 else (1.1 if temperature > 40.0 else 0.6)
		var ray_mult = lerpf(0.35, 1.0, ratio)
		sun_ray_mat.emission_energy_multiplier = base_mult * ray_mult * lerpf(1.0, 2.5, weather_blend if (active_weather == "eclipse" or active_weather == "coronal_eclipse") else 0.0)
		
	if sky_god_rays_mat:
		var god_ray_heat = ratio
		if active_weather == "rain":
			god_ray_heat *= (1.0 - weather_blend * 0.75)
		sky_god_rays_mat.set_shader_parameter("heat_ratio", god_ray_heat)
		
		var ray_col = Color(1.0, 0.86, 0.45, 0.38) # Luminous soft golden sunlight
		var wave_spd = 2.2
		if active_weather == "eclipse":
			ray_col = Color(0.75, 0.88, 1.0, 0.32) # Soft ethereal silver-white moonbeams
			wave_spd = 1.2 # Calm, serene lunar drift
		elif active_weather == "coronal_eclipse":
			ray_col = Color(0.95, 0.18, 0.85, 0.55) # Turbulent neon magenta prominence beams
			wave_spd = 3.8 # Violent, fast pulsating prominence waves
		elif active_weather == "rain":
			ray_col = Color(0.82, 0.88, 0.96, 0.18) # Muted pale mist
			wave_spd = 1.4 # Sluggish humid waves
		elif is_sun_frozen:
			ray_col = Color(0.42, 0.78, 1.0, 0.28) # Frost icy flare
			wave_spd = 0.9 # Glacial crystal ripples
		elif temperature < 40.0:
			ray_col = Color(0.55, 0.78, 1.0, 0.30) # Twilight moonlit azure aura at lower opacity
			wave_spd = 1.2 # Calmer, serene twilight breathing
		sky_god_rays_mat.set_shader_parameter("ray_color", ray_col)
		sky_god_rays_mat.set_shader_parameter("wave_speed", wave_spd)
		
	sun_bob_speed = t_bob_spd
	sun_bob_amp = t_bob_amp
	heat_changed.emit(temperature, current_max_temp)
	
func _clear_active_hazards() -> void:
	for flare in active_flares:
		var n = flare.get("node")
		if is_instance_valid(n):
			n.queue_free()
	active_flares.clear()
	for rock in active_magma_rocks:
		if is_instance_valid(rock):
			rock.queue_free()
	active_magma_rocks.clear()
	
func _trigger_catastrom_dunk() -> void:
	_vibrate(1.0, 1.0, 0.5) # Massive dunk shockwave
	shake(1.5, 0.5)
	audio_duck_timer = 1.5
	GameState.unlock_achievement("slam_dunk")
	
	if sun_face:
		sun_face.texture = _draw_face("dizzy")
		
	sun_mat.emission = Color(0.0, 0.2, 1.0)
	sun_mat.albedo_color = Color(0.1, 0.5, 1.0)
	
	for i in range(5):
		var splash_pos = sun.global_position + Vector3(randf_range(-6.0, 6.0), 0, randf_range(-6.0, 6.0))
		splash_pos.y = 0.0
		_spawn_splash(splash_pos)
		
	GameState.catastrom_charge = 0.0
	is_dragging_sun = false
	is_catastrom_active = false
	_stop_vibrate()
	if gun: gun.visible = true
	if GameState.is_survival_mode and active_weather != "none":
		_reset_weather()
		if hud:
			hud.show_toast("Weather Cleared" if GameState.language != "KR" else "날씨 정화됨", "Catastrom dispelled the anomaly!" if GameState.language != "KR" else "카타스트롬이 이상 기후를 소멸시켰습니다!", "res://assets/ui/icons/minimap_icon_jewel_white.png", Color(0.8, 0.4, 1.0))
	_end_mirage()
	active_mirages.clear()
	if is_thermal_barrier_active:
		_end_thermal_barrier(true)
	flare_barrage_remaining = 0
	if hud and hud.grab_icon:
		hud.grab_icon.texture = preload("res://assets/ui/grab_open.png")
		hud.grab_icon.visible = false
		
	# Trigger wave cleared logic
	temperature = 0.0
	_on_hit(0.01, sun.global_position)

func _cinematic_boss_draft() -> void:
	game_over = true
	is_shooting = false
	_stop_sun_sizzle_steam()
	gun_spray.emitting = false
	_stop_vibrate()
	timer_running = false
	_clear_active_hazards()
	if ocean_wave_timer: ocean_wave_timer.paused = true
	
	# Bring up ocean ambient during the breather
	if ambient_sfx:
		var amb_tw = create_tween()
		amb_tw.tween_property(ambient_sfx, "volume_db", -5.0, 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	
	# Dying Ember: sun drains to dark maroon with steam burst
	var ember_tw = create_tween()
	ember_tw.tween_property(sun_mat, "albedo_color", Color(0.2, 0.05, 0.05), 1.0)
	ember_tw.parallel().tween_property(sun_mat, "emission", Color(0.0, 0.0, 0.0), 1.0)
	if steam_particles:
		steam_particles.global_position = sun.global_position
		steam_particles.amount = 40
		steam_particles.restart()
	
	# 1. Watch the ember die
	await get_tree().create_timer(0.8).timeout
	
	# 2. Fade to black
	if hud and hud.has_method("fade_to_black"):
		await hud.fade_to_black(0.5)
	
	# 3. Show drafting screen behind the black overlay
	get_tree().paused = true
	if hud.has_method("show_drafting_screen"):
		hud.show_drafting_screen()
	
	# 4. Fade from black, revealing the drafting screen (pause-aware)
	if hud.transition_overlay:
		var fb_tw = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		fb_tw.tween_property(hud.transition_overlay, "color:a", 0.0, 0.5)
		await fb_tw.finished
	
	# 5. Wait for player to pick a perk
	if hud.drafting_screen:
		await hud.drafting_screen.perk_selected
	
	# 6. Fade to black for the reset (pause-aware)
	if hud.transition_overlay:
		var ftb_tw = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		ftb_tw.tween_property(hud.transition_overlay, "color:a", 1.0, 0.5)
		await ftb_tw.finished
	
	# Hide drafting screen while black
	if hud.drafting_screen:
		hud.drafting_screen.hide()
	
	# 7. Reset sun visuals while black
	if sun_mat:
		sun_mat.albedo_color = Color(1.0, 1.0, 1.0)
		sun_mat.emission = Color(1.0, 0.7, 0.2)
		sun_mat.emission_energy_multiplier = 1.8
	if steam_particles:
		steam_particles.amount = 15
	if haze_mat:
		haze_mat.set_shader_parameter("heat_ratio", 1.0)
	_update_sky(true)
	
	# 8. Resume and fade from black
	game_over = false
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	timer_running = true
	if ocean_wave_timer: ocean_wave_timer.paused = false
	
	# Duck ocean ambient back down
	if ambient_sfx:
		var amb_tw2 = create_tween()
		amb_tw2.tween_property(ambient_sfx, "volume_db", -20.0, 1.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	
	if hud and hud.has_method("fade_from_black"):
		await hud.fade_from_black(0.8, false)

func _check_sun_defeat() -> void:
	if defeat_triggered or game_over or not timer_running or is_title_screen:
		return
	if temperature > 0.0:
		return
	
	if is_two_phase and not phase2_triggered:
		phase2_triggered = true
		_trigger_phase2()
	elif GameState.is_survival_mode:
		if sun_defeated_sfx: sun_defeated_sfx.play()
		GameState.current_wave += 1
		if not GameState.is_dev_mode:
			if GameState.current_wave > GameState.best_wave:
				GameState.best_wave = GameState.current_wave
				GameState.save_settings()
			if (GameState.current_wave - 1) >= 25:
				GameState.unlock_achievement("wave_survivor")
			if (GameState.current_wave - 1) >= 50:
				GameState.unlock_achievement("wave_master")
		GameState.ice_charges_remaining = min(10, GameState.ice_charges_remaining + 1)
		
		# Paid in Full Boss Overtime evaluation
		if is_overtime:
			if overtime_score_burned >= 5000:
				GameState.unlock_achievement("paid_in_full")
			_end_overtime()
			
		# Boss wave reward
		if (GameState.current_wave - 1) % 5 == 0:
			water_tank = MAX_WATER
			GameState.ice_charges_remaining += 1 + GameState.bonus_ice_charges
			water_changed.emit(water_tank, MAX_WATER)
			
			# Trigger Rogue-lite Drafting System after Boss Waves (cinematic transition)
			if hud:
				_cinematic_boss_draft()
			
		max_survival_ice_charges = max(max_survival_ice_charges, GameState.ice_charges_remaining)
		if hud:
			hud.update_ice_charges(GameState.ice_charges_remaining, max_survival_ice_charges + GameState.bonus_ice_charges)
			
			if GameState.current_wave == 2 or GameState.current_wave == 3 or GameState.current_wave == 4 or GameState.current_wave == 30:
				hud.show_weapon_unlock()
			if GameState.current_wave == 30 and not GameState.kitsune_first_unlock_awarded:
				GameState.kitsune_first_unlock_awarded = true
				GameState.catastrom_charge = 1.0
				GameState.celestial_charge = 1.0
				GameState.save_settings()
			if GameState.current_wave == 2:
				hud.show_ice_unlock()
			if GameState.current_wave == 4 and GameState.current_weapon_id != "kitsune" and hud.has_method("show_catastrom_unlock"):
				hud.show_catastrom_unlock()
				
			if GameState.language == "KR":
				hud.level_label.text = "웨이브 %02d" % GameState.current_wave
			else:
				hud.level_label.text = "WAVE %02d" % GameState.current_wave
			
			var flash = ColorRect.new()
			flash.color = Color(0.3, 0.7, 1.0, 0.6) if (GameState.current_wave - 1) % 5 == 0 else Color(1.0, 0.9, 0.5, 0.6)
			flash.anchor_right = 1.0
			flash.anchor_bottom = 1.0
			flash.z_index = 150
			flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hud.add_child(flash)
			var tw = create_tween()
			tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			tw.tween_property(flash, "modulate:a", 0.0, 0.4)
			tw.tween_callback(flash.queue_free)
			
		sun_figure8 = GameState.current_wave >= 3
		var prev_solar_wind = solar_wind_enabled
		solar_wind_enabled = GameState.current_wave >= 4
		flare_spawn_timer = min(flare_spawn_timer, max(4.0, 8.0 - (GameState.current_wave * 0.25)))
		
		sun_sway_amplitude = min(8.0, GameState.current_wave * 1.5)
		sun_sway_speed = min(1.3, 0.5 + GameState.current_wave * 0.05)
		
		# Reset Solar Disruption state
		_end_thermal_barrier(true)
		flare_barrage_remaining = 0

		# Prepare next boss wave
		if GameState.current_wave % 5 == 0:
			is_two_phase = true
			phase2_triggered = false
			phase2_heat = min(95.0, 60.0 + (GameState.current_wave * 1.0)) # Wave 30 is 90 HP (down from 150)
			sun_shield_cooldown = 2.5 # Initial delay before shield deploys on boss wave
			mirage_cooldown = 1.5 # Fast initial mirage readiness on boss waves!
			if GameState.current_wave >= 30 and solar_convergence_mgr:
				var d_count = 6 if GameState.current_wave < 40 else 8 # 8 drones for Wave 40+ Infinity Lattice (4 per ring)
				solar_convergence_mgr.start_orbital_swarm(d_count, GameState.current_wave)
		else:
			is_two_phase = false
			phase2_triggered = false
			is_sun_shielded = false
			if sun_shield_mesh:
				sun_shield_mesh.visible = false
				sun_shield_mesh.scale = Vector3.ONE
			if solar_convergence_mgr:
				solar_convergence_mgr.clear_drones()
				solar_convergence_mgr.remove_solar_driver(true)
			_roll_wave_disruption()
		
		wind_level_mult = min(1.75, 1.0 + (GameState.current_wave - 4) * 0.08)
		if solar_wind_enabled and not prev_solar_wind:
			wind_state = 0
			wind_timer = randf_range(4.0, 7.0)
			wind_strength = 0.0
			if wind_warn_label:
				wind_warn_label.visible = false
				wind_warn_label.modulate.a = 0.0
			if wind_particles: wind_particles.emitting = false
			if wind_sfx: wind_sfx.stop()
		_setup_wave_wind()
		
		current_max_temp = _get_current_max_temp()
		temperature = current_max_temp
		heat_changed.emit(temperature, current_max_temp)
		heat_suppression_timer = 0.0
		heat_surge_cooldown = 4.0
		is_heat_surge_warning = false
		heat_surge_warning_timer = 0.0
		var base_time = 75.0 if (GameState.current_wave >= 30 and GameState.current_wave % 5 == 0) else 60.0
		var max_time = 135.0 if (GameState.current_wave >= 30 and GameState.current_wave % 5 == 0) else 120.0
		level_timer = min(max_time, base_time + (level_timer * 0.5)) # Bank 50% of remaining time, extra breathing room on apex boss waves
		wave_timer = 0.0
		is_catastrom_active = false
		if hud:
			hud.present_wave_timer(level_timer)
		_end_mirage()
		active_mirages.clear()
		var viewport_size = get_viewport().get_visible_rect().size
		virtual_mouse_pos = viewport_size * 0.5
		if gun:
			gun.visible = true
			gun.position = gun_base_pos
			gun.rotation = Vector3.ZERO
	else:
		_win()

func _win() -> void:
	if defeat_triggered: return
	defeat_triggered = true
	game_over = true
	timer_running = false
	is_shooting = false
	can_shoot = false
	if is_overtime:
		if overtime_score_burned >= 5000:
			GameState.unlock_achievement("paid_in_full")
		_end_overtime()
	if is_celestial_awakened:
		end_celestial_awakening()
	if active_weather == "eclipse" or active_weather == "coronal_eclipse":
		GameState.unlock_achievement("shadow_walker")
	_end_mirage()
	active_mirages.clear()
	_clear_active_hazards()
	game_over = true
	GameState.log_playtest_round("Win", Time.get_unix_time_from_system() - round_start_time, GameState.current_weapon_id)
	is_shooting = false # Reset shooting state to prevent auto-firing on next level
	_stop_vibrate()
	timer_running = false # Stop the timer so we don't accidentally lose during the win transition
	gun_spray.emitting = false # Fix water getting stuck on when winning
	if ocean_wave_timer: ocean_wave_timer.paused = true

	if is_measuring:
		is_measuring = false
	
	sun_defeated_sfx.play()
	
	# Bring up ocean ambient during the breather
	if ambient_sfx:
		var amb_tw = create_tween()
		amb_tw.tween_property(ambient_sfx, "volume_db", -5.0, 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
		
	var tween = create_tween()
	tween.tween_property(sun_mat, "albedo_color", Color(0.2, 0.05, 0.05), 1.0)
	tween.parallel().tween_property(sun_mat, "emission", Color(0.0, 0.0, 0.0), 1.0)
	
	if steam_particles:
		steam_particles.global_position = sun.global_position
		steam_particles.amount = 40
		steam_particles.restart()
	
	if GameState.level >= 6 and not GameState.is_survival_mode:
		GameState.unlock_achievement("dawn_breaks")
		
	if GameState.level >= 6:
		game_complete.emit()
	else:
		# Seamless reload
		var reload = func():
			current_max_temp = _get_current_max_temp()
			temperature = current_max_temp
			heat_changed.emit(temperature, current_max_temp)
			water_tank = MAX_WATER
			game_over = false
			defeat_triggered = false
			is_shooting = false
			can_shoot = false
			cooldown_timer = 0.0
			water_refill_count = 0
			is_measuring = false
			is_catastrom_active = false
			_end_overtime()
			if is_celestial_awakened:
				end_celestial_awakening()
			_end_mirage()
			active_mirages.clear()
			_clear_active_hazards()
			var viewport_size = get_viewport().get_visible_rect().size
			virtual_mouse_pos = viewport_size * 0.5
			if gun:
				gun.visible = true
				gun.position = gun_base_pos
				gun.rotation = Vector3.ZERO
			
			current_config = GameState.LEVEL_CONFIG[GameState.level]
			var cfg = current_config
			WATER_DRAIN_RATE = cfg.water_drain + GameState.WEAPONS[GameState.current_weapon_id].water_drain
			heat_regen_base = cfg.heat_regen_base
			sun_sway_amplitude = cfg.sun_sway_amplitude
			sun_sway_speed = cfg.sun_sway_speed
			sun_figure8 = cfg.sun_figure8
			is_two_phase = cfg.two_phase
			phase2_heat = cfg.phase2_heat
			phase2_triggered = false
			
			var prev_solar_wind = solar_wind_enabled
			solar_wind_enabled = cfg.get("solar_wind", false)
			wind_level_mult = 1.3 if GameState.level >= 5 else 1.0
			
			if solar_wind_enabled and not prev_solar_wind:
				wind_state = 0
				wind_timer = randf_range(WIND_IDLE_MIN, WIND_IDLE_MAX)
				wind_strength = 0.0
				wind_elapsed = 0.0
				if wind_warn_label:
					wind_warn_label.visible = false
					wind_warn_label.modulate.a = 0.0
				if wind_particles: wind_particles.emitting = false
				if wind_sfx: wind_sfx.stop()
			
			level_timer = cfg.timer
			timer_running = false
			emit_signal("level_config_loaded", cfg.timer)
			
			# Duck ocean ambient back down
			if ambient_sfx:
				var amb_tw = create_tween()
				amb_tw.tween_property(ambient_sfx, "volume_db", -20.0, 1.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
			
			GameState.ice_charges_remaining = cfg.ice_charges + GameState.bonus_ice_charges
			if hud:
				hud.update_ice_charges(GameState.ice_charges_remaining, cfg.ice_charges + GameState.bonus_ice_charges)
			
			if sun_mat:
				sun_mat.albedo_color = Color(1.0, 1.0, 1.0)
				sun_mat.emission = Color(1.0, 0.7, 0.2)
				sun_mat.emission_energy_multiplier = 1.8
			if steam_particles:
				steam_particles.amount = 15 # reset to default amount
			if haze_mat:
				haze_mat.set_shader_parameter("heat_ratio", 1.0)
			_update_sky(true) # force update visuals back to scorching
			if hud and hud.has_method("hide_win_screen"):
				hud.hide_win_screen()
			
		# 1. Wait for player to see the sun die
		await get_tree().create_timer(0.8).timeout
		
		# 2. Fade to black
		if hud and hud.has_method("fade_to_black"):
			await hud.fade_to_black(0.5)
			
		# 3. Emit sun_defeated to show WinScreen text behind the black overlay
		sun_defeated.emit(level)
		
		# 4. Fade from black, revealing the WinScreen (keep it visible)
		if hud and hud.has_method("fade_from_black"):
			await hud.fade_from_black(0.5, false)
			
		# 5. Let player read the WinScreen
		await get_tree().create_timer(1.5).timeout
		
		# 6. Fade to black again for the actual reset
		if hud and hud.has_method("fade_to_black"):
			await hud.fade_to_black(0.6)
		else:
			await get_tree().create_timer(0.6).timeout
			
		# NOW increment the level
		GameState.level += 1
		level = GameState.level
		if hud:
			if GameState.is_survival_mode:
				hud.level_label.text = ("웨이브 %02d" if GameState.language == "KR" else "WAVE %02d") % GameState.current_wave
			else:
				hud.level_label.text = ("레벨 %02d" if GameState.language == "KR" else "LVL %02d") % GameState.level

		if level == 4:
			GameState.catastrom_charge = 1.0
			
		# 7. Seamless reload while black
		reload.call()
		
		# 8. Fade from black, hiding the WinScreen and revealing the new level
		if hud and hud.has_method("fade_from_black"):
			await hud.fade_from_black(0.8, true)
			
		is_measuring = true
		timer_running = true
		can_shoot = true
		is_shooting = false
		if ocean_wave_timer: ocean_wave_timer.paused = false
		if hud:
			hud.present_wave_timer(level_timer)
		
		# 9. Trigger unlock popups NOW that the level has fully started
		if hud:
			if GameState.level == 2:
				hud.show_weapon_unlock()
			if GameState.level == 3:
				hud.show_weapon_unlock()
				hud.show_ice_unlock()
			if GameState.level == 4:
				hud.show_weapon_unlock()
				hud.show_catastrom_unlock()


func _create_sfx(path: String, vol: float, poly: int, bus_name: String = "SFX_WEAPON") -> AudioStreamPlayer:
	var player = AudioStreamPlayer.new()
	player.stream = load(path)
	player.bus = bus_name
	player.volume_db = vol
	player.max_polyphony = poly
	add_child(player)
	return player

func _add_collision_to_prop(node: Node) -> void:
	if node is MeshInstance3D:
		node.create_trimesh_collision()
	for child in node.get_children():
		_add_collision_to_prop(child)

func _spawn_wet_mark(pos: Vector3, normal: Vector3) -> void:
	var decal = Decal.new()
	decal.size = Vector3(1.2, 1.2, 1.2)
	decal.texture_albedo = WET_MARK_TEX
	
	# Draw dark damp wet color (soft dark brown/grey)
	decal.modulate = Color(0.12, 0.08, 0.05, 0.75)
	decal.position = pos
	
	# Point decal along collision normal to lay flat on surfaces
	if normal.is_equal_approx(Vector3.UP):
		decal.rotation.x = PI / 2.0
	elif normal.is_equal_approx(Vector3.DOWN):
		decal.rotation.x = -PI / 2.0
	else:
		decal.look_at(pos + normal, Vector3.UP)
		
	add_child(decal)
	
	# Evaporate / dry up after 1.5 seconds delay over 2.5 seconds
	var tween = create_tween()
	tween.tween_property(decal, "modulate:a", 0.0, 2.5).set_delay(1.5)
	tween.tween_callback(decal.queue_free)

# ─────────────────────────────────────────────────────────────────────────────
# Solar Wind Hazard & Weapon Sensitivity
# ─────────────────────────────────────────────────────────────────────────────
func _get_weapon_wind_sensitivity() -> float:
	match GameState.current_weapon_id:
		"precision":
			return 0.0  # 100% immune: laser stream cuts through wind
		"heavy":
			return 0.25 # Heavy slug resists crosswind deflection
		"kitsune":
			if GameState.kitsune_mode == "blade":
				return 0.0  # Melee arc is immune
			return 0.35 # Focused buster blast has low drift
		"tidal":
			return 1.75 # Wide fine droplet mist sweeps heavily sideways
		"scatter":
			return 1.25 # Wide pattern catches crosswind
		_:
			return 1.0  # Standard blaster baseline

func _setup_wave_wind() -> void:
	if not solar_wind_enabled:
		current_wind_knots = 0.0
		wind_strength = 0.0
		if hud: hud.update_wind_indicator(0.0, 0.0, false)
		return
		
	wind_direction = [-1.0, 1.0].pick_random()
	
	if GameState.is_survival_mode:
		var wave = GameState.current_wave
		if wave < 4:
			current_wind_knots = 0.0
		elif wave <= 9:
			current_wind_knots = randf_range(14.0, 22.0)
		elif wave <= 19:
			current_wind_knots = randf_range(22.0, 30.0)
		elif wave <= 34:
			current_wind_knots = randf_range(30.0, 40.0)
		else:
			current_wind_knots = randf_range(40.0, 50.0)
	else:
		var lvl = GameState.level
		if lvl <= 3:
			current_wind_knots = 0.0
		elif lvl == 4:
			current_wind_knots = randf_range(16.0, 22.0)
		elif lvl == 5:
			current_wind_knots = randf_range(26.0, 34.0)
		else: # Level 6+
			current_wind_knots = randf_range(38.0, 48.0)
			
	if hud and current_wind_knots > 0.0:
		hud.update_wind_indicator(current_wind_knots, wind_direction, wind_state == 2)

func _process_solar_wind(delta: float) -> void:
	# Ice Burst suppresses wind entirely
	if is_sun_frozen:
		if wind_state == 2:
			wind_strength = 0.0
			if wind_particles: wind_particles.emitting = false
			if hud: hud.update_wind_indicator(current_wind_knots, wind_direction, false)
		return
	
	wind_timer -= delta
	
	match wind_state:
		0:  # Idle — waiting for next gust
			if wind_timer <= 0.0:
				wind_state = 1
				wind_timer = WIND_WARN_DURATION
				if wind_direction == 0.0:
					wind_direction = [-1.0, 1.0].pick_random()
				wind_elapsed = 0.0
				if hud and current_wind_knots > 0.0:
					hud.update_wind_indicator(current_wind_knots, wind_direction, false)
				# Show warning
				if not wind_warn_label:
					_setup_solar_wind_visuals()
				if wind_warn_label:
					var is_kr = GameState.language == "KR"
					wind_warn_label.font = load("res://assets/fonts/Galmuri11.ttf") if is_kr else preload("res://assets/ui/fonts/Fonts/Kenney Future.ttf")
					wind_warn_label.text = "⚠ 태양풍 접근!" if is_kr else "⚠ SOLAR WIND INCOMING!"
					wind_warn_label.modulate = Color(1.0, 0.9, 0.3, 1.0)
					wind_warn_label.visible = true
					wind_warn_label.modulate.a = 0.0
					var tw = create_tween()
					tw.tween_property(wind_warn_label, "modulate:a", 1.0, 0.3)
				# Start wind SFX building up
				if wind_sfx and not wind_sfx.playing:
					wind_sfx.play()
				var sfx_pb = wind_sfx.get_stream_playback() as AudioStreamGeneratorPlayback if wind_sfx else null
				if sfx_pb:
					_fill_wind_warning_audio(sfx_pb)
		1:  # Warning — pulsing label buildup
			# Pulse the warning label scale
			if wind_warn_label and not reduce_motion:
				var pulse = 1.0 + sin(wind_elapsed * 12.0) * 0.08
				wind_warn_label.pixel_size = 0.01 * pulse
			wind_elapsed += delta
			if wind_timer <= 0.0:
				wind_state = 2
				wind_timer = WIND_ACTIVE_DURATION
				wind_strength = current_wind_knots * 10.0 if current_wind_knots > 0.0 else WIND_DRIFT_SPEED
				wind_elapsed = 0.0
				if hud and current_wind_knots > 0.0:
					hud.update_wind_indicator(current_wind_knots, wind_direction, true)
				# Switch warning text
				if wind_warn_label:
					var is_kr = GameState.language == "KR"
					wind_warn_label.font = load("res://assets/fonts/Galmuri11.ttf") if is_kr else preload("res://assets/ui/fonts/Fonts/Kenney Future.ttf")
					wind_warn_label.text = "태양풍 돌풍!" if is_kr else "SOLAR WIND SURGE!"
					wind_warn_label.modulate = Color(1.0, 0.6, 0.1, 1.0)
					wind_warn_label.pixel_size = 0.01  # Reset pulse
				# Enable particle streaks (match wind direction)
				if wind_particles:
					var pmat = wind_particles.process_material as ParticleProcessMaterial
					if pmat:
						pmat.direction = Vector3(wind_direction, 0, 0)
					wind_particles.emitting = true
				# Fill active wind audio
				if wind_sfx:
					var sfx_pb = wind_sfx.get_stream_playback() as AudioStreamGeneratorPlayback
					if sfx_pb:
						_fill_wind_active_audio(sfx_pb)
		2:  # Active — drifting aim
			# Smooth ramp-down near end
			if wind_timer < 0.8:
				wind_strength = lerp(wind_strength, 0.0, 4.0 * delta)
			if wind_timer <= 0.0:
				wind_state = 0
				# Level 5: shorter cooldown between gusts
				var idle_min = WIND_IDLE_MIN * (0.7 if wind_level_mult > 1.0 else 1.0)
				var idle_max = WIND_IDLE_MAX * (0.7 if wind_level_mult > 1.0 else 1.0)
				wind_timer = randf_range(idle_min, idle_max)
				wind_strength = 0.0
				wind_direction = [-1.0, 1.0].pick_random()
				if hud and current_wind_knots > 0.0:
					hud.update_wind_indicator(current_wind_knots, wind_direction, false)
				# Hide warning and particles
				if wind_warn_label:
					var tw = create_tween()
					tw.tween_property(wind_warn_label, "modulate:a", 0.0, 0.3)
					tw.tween_callback(func(): wind_warn_label.visible = false)
				if wind_particles:
					wind_particles.emitting = false
				if wind_sfx:
					wind_sfx.stop()

	# Update visual reactivity to wind
	var wind_factor = clamp(wind_strength / WIND_DRIFT_SPEED, 0.0, 1.0)
	if haze_mat:
		haze_mat.set_shader_parameter("wind_strength", wind_factor)
		haze_mat.set_shader_parameter("wind_dir", wind_direction)
		
	if wind_state == 2 and sun_mat:
		# Base emission is 1.0. We pulse it up to 1.8 rapidly during wind
		sun_mat.emission_energy_multiplier = 1.0 + sin(wind_elapsed * 25.0) * 0.8 * wind_factor
	elif wind_state != 2 and sun_mat:
		sun_mat.emission_energy_multiplier = lerp(sun_mat.emission_energy_multiplier, 1.0, 5.0 * delta)

func _setup_solar_wind_visuals() -> void:
	# Warning label (3D text near the sun)
	wind_warn_label = Label3D.new()
	wind_warn_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	wind_warn_label.no_depth_test = true
	var is_kr = GameState.language == "KR"
	wind_warn_label.text = "⚠ 태양풍 접근!" if is_kr else "⚠ WIND INCOMING!"
	wind_warn_label.font = load("res://assets/fonts/Galmuri11.ttf") if is_kr else preload("res://assets/ui/fonts/Fonts/Kenney Future.ttf")
	wind_warn_label.font_size = 300
	wind_warn_label.modulate = Color(1.0, 0.9, 0.3, 1.0)
	wind_warn_label.outline_size = 16
	wind_warn_label.outline_modulate = Color.BLACK
	wind_warn_label.visible = false
	wind_warn_label.global_position = Vector3(0, 8, -15)
	add_child(wind_warn_label)
	
	# GPU Particle streaks — horizontal lines rushing across the screen
	wind_particles = GPUParticles3D.new()
	var pmat = ParticleProcessMaterial.new()
	pmat.direction = Vector3(1, 0, 0)  # Will be flipped by wind_direction
	pmat.spread = 10.0
	pmat.initial_velocity_min = 15.0
	pmat.initial_velocity_max = 25.0
	pmat.gravity = Vector3.ZERO
	pmat.scale_min = 0.3
	pmat.scale_max = 0.8
	# Alpha curve for smooth fade in/out
	var alpha_curve_tex = CurveTexture.new()
	var acurve = Curve.new()
	acurve.add_point(Vector2(0, 0))
	acurve.add_point(Vector2(0.2, 1.0))
	acurve.add_point(Vector2(0.8, 1.0))
	acurve.add_point(Vector2(1.0, 0.0))
	alpha_curve_tex.curve = acurve
	pmat.alpha_curve = alpha_curve_tex
	
	wind_particles.process_material = pmat
	wind_particles.trail_enabled = true
	wind_particles.trail_lifetime = 0.3
	
	var mesh = RibbonTrailMesh.new()
	mesh.size = 0.2
	var width_curve = Curve.new()
	width_curve.add_point(Vector2(0, 0.1))
	width_curve.add_point(Vector2(0.2, 1.0))
	width_curve.add_point(Vector2(1.0, 0.0))
	mesh.curve = width_curve
	
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.85, 0.3, 0.4)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.7, 0.2)
	mat.emission_energy_multiplier = 2.0
	mat.use_particle_trails = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material = mat
	wind_particles.draw_pass_1 = mesh
	
	wind_particles.amount = 100 # Increased amount since the volume is much larger
	wind_particles.lifetime = 0.8
	wind_particles.explosiveness = 0.0
	wind_particles.emitting = false
	wind_particles.global_position = Vector3(0, 3, -5)
	# Wide emission box so streaks fill the viewport
	var pmat2 = wind_particles.process_material as ParticleProcessMaterial
	if pmat2:
		pmat2.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		# Use a wide X extent (15.0) so particles spawn uniformly across the whole screen,
		# rather than just the center point.
		pmat2.emission_box_extents = Vector3(15.0, 6.0, 8.0)
	add_child(wind_particles)
	
	# Synthesized wind SFX
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	gen.buffer_length = 0.5
	wind_sfx = AudioStreamPlayer.new()
	wind_sfx.stream = gen
	wind_sfx.bus = "SFX_UI"
	wind_sfx.volume_db = -16.0
	add_child(wind_sfx)

func _fill_wind_warning_audio(pb: AudioStreamGeneratorPlayback) -> void:
	# Rising low hum to build tension
	var frames = 2000
	for i in range(frames):
		var t = float(i) / 22050.0
		var freq = lerp(120.0, 300.0, float(i) / float(frames))
		var envelope = float(i) / float(frames) * 0.15
		pb.push_frame(Vector2.ONE * sin(TAU * freq * t) * envelope)

func _fill_wind_active_audio(pb: AudioStreamGeneratorPlayback) -> void:
	# Sustained whoosh — noise-like sound with modulation
	var frames = 4000
	for i in range(frames):
		var t = float(i) / 22050.0
		var noise = sin(TAU * 180.0 * t) * 0.3 + sin(TAU * 340.0 * t) * 0.2 + sin(TAU * 90.0 * t) * 0.15
		var wobble = sin(TAU * 3.0 * t) * 0.5 + 0.5
		pb.push_frame(Vector2.ONE * noise * wobble * 0.2)

func _trigger_phase2() -> void:
	timer_running = false # pause timer briefly
	
	temperature = phase2_heat
	heat_changed.emit(temperature, current_max_temp)
	phase2_started.emit()
	
	sun_sway_speed = min(1.5, sun_sway_speed * 1.2)
	sun_sway_amplitude = min(10.0, sun_sway_amplitude * 1.15)
	
	# Visual flare — spike emission briefly
	if is_instance_valid(sun_hit_tween):
		sun_hit_tween.kill()
	var tw = create_tween()
	tw.tween_method(func(val): sun_mat.emission_energy_multiplier = val, 1.2, 4.0, 0.2)
	tw.tween_method(func(val): sun_mat.emission_energy_multiplier = val, 4.0, 2.0, 0.3)
	
	# Wave 30+ Solar Convergence Phase 2 Swarm Re-engagement
	if GameState.current_wave >= 30 and solar_convergence_mgr:
		var d_count = 4 if GameState.current_wave < 40 else 6 # Leaner, punchier Phase 2 Overdrive escort (3 per ring)
		solar_convergence_mgr.start_orbital_swarm(d_count, GameState.current_wave, true)
		if hud and hud.has_method("show_toast"):
			var is_kr = GameState.language == "KR"
			if GameState.current_wave >= 40:
				var title = "무한 과부하!" if is_kr else "INFINITY OVERDRIVE!"
				var desc = "고속 교차 드론 호위대 및 방어막 재기동!" if is_kr else "Fast escort swarm & golden shield re-engaged!"
				hud.show_toast(title, desc, "res://assets/ui/icons/driver_fury.png", Color(1.0, 0.35, 0.65))
			else:
				var title = "2페이즈 각성!" if is_kr else "PHASE 2 OVERDRIVE!"
				var desc = "폭주 드론 군체 및 황금 방어막 재기동!" if is_kr else "Overdrive drone swarm & golden shield re-engaged!"
				hud.show_toast(title, desc, "res://assets/ui/icons/driver_fury.png", Color(1.0, 0.45, 0.15))
	
	mirage_cooldown = 1.5 # Fast mirage readiness in Phase 2
	await get_tree().create_timer(0.6).timeout
	timer_running = true

func toggle_solar_drones() -> void:
	if not solar_convergence_mgr:
		return
	if solar_convergence_mgr.get_active_drone_count() > 0 or solar_convergence_mgr.is_driver_active():
		solar_convergence_mgr.clear_drones()
		solar_convergence_mgr.remove_solar_driver(true)
		if hud and hud.has_method("show_toast"):
			var is_kr = GameState.language == "KR"
			var title = "솔라 드라이버 해제" if is_kr else "SOLAR DRIVER RETRACTED"
			var desc = "적도 벨트 및 드론 군체 회수" if is_kr else "Planetary belt & drone swarm retracted"
			hud.show_toast(title, desc, "", Color(1.0, 0.5, 0.2))
	else:
		var test_wave = GameState.current_wave if GameState.is_survival_mode else 40
		var d_count = 6 if test_wave < 40 else 8
		solar_convergence_mgr.start_orbital_swarm(d_count, test_wave)

func _on_solar_driver_equipped(_pos: Vector3) -> void:
	if hud and hud.has_method("show_toast"):
		var is_kr = GameState.language == "KR"
		if GameState.current_wave >= 60:
			var title = "이중 요격기 전개!" if is_kr else "TWIN INTERCEPTORS!"
			var desc = "2기의 고속 요격 호위 드론 전개" if is_kr else "Dual high-speed interceptor escorts deployed"
			hud.show_toast(title, desc, "res://assets/ui/icons/driver_fury.png", Color(0.2, 0.90, 1.0))
		elif GameState.current_wave >= 55:
			var title = "요격 드론 전개!" if is_kr else "INTERCEPTOR ESCORT!"
			var desc = "물줄기 차단 고속 요격 드론 전개" if is_kr else "Water stream interceptor escort deployed"
			hud.show_toast(title, desc, "res://assets/ui/icons/driver_fury.png", Color(0.2, 0.90, 1.0))
		elif GameState.current_wave >= 50:
			var title = "조화 매트릭스!" if is_kr else "HARMONIC MATRIX!"
			var desc = "이중 공명 테더가 태양 방어막을 전개합니다" if is_kr else "Twin tethered pairs projecting harmonic barrier"
			hud.show_toast(title, desc, "res://assets/ui/icons/driver_fury.png", Color(1.0, 0.85, 0.25))
		elif GameState.current_wave >= 40:
			var title = "무한 격자 전개!" if is_kr else "INFINITY LATTICE!"
			var desc = "이중 교차 궤도 드론 군체 전개" if is_kr else "Dual-ring counter-rotating swarm deployed"
			hud.show_toast(title, desc, "res://assets/ui/icons/driver_fury.png", Color(0.95, 0.40, 1.0))
		else:
			var title = "드라이버 장착!" if is_kr else "SOLAR DRIVER EQUIPPED!"
			var desc = "적도 행성 벨트 및 드론 군체 전개" if is_kr else "Planetary belt & drone swarm deployed"
			hud.show_toast(title, desc, "res://assets/ui/icons/driver_smirk.png", Color(1.0, 0.80, 0.20))

func _on_harmonic_tether_severed(pair_idx: int, _pos: Vector3) -> void:
	shake(0.35, 0.05)
	water_tank = min(MAX_WATER, water_tank + (MAX_WATER * 0.25))
	water_changed.emit(water_tank, MAX_WATER)
	if hud and hud.has_method("show_toast"):
		var is_kr = GameState.language == "KR"
		var title = ""
		var desc = ""
		var col = Color(1.0, 0.85, 0.25)
		if pair_idx == 0:
			title = "태양 공명 주파수 단절!" if is_kr else "SOLAR HARMONIC SEVERED!"
			desc = "솔라 주파수 파괴! 코로나 바이올렛만 남음 (+25% 물)" if is_kr else "Solar Frequency Broken! Coronal Violet remaining (+25% Water)"
			col = Color(1.0, 0.82, 0.15)
		else:
			title = "코로나 공명 주파수 단절!" if is_kr else "CORONAL HARMONIC SEVERED!"
			desc = "코로나 주파수 파괴! 솔라 골드만 남음 (+25% 물)" if is_kr else "Coronal Frequency Broken! Solar Gold remaining (+25% Water)"
			col = Color(0.95, 0.35, 1.0)
	if hud and hud.has_method("update_harmonic_matrix_tethers"):
		var t_count = solar_convergence_mgr.active_tethers_count if solar_convergence_mgr else 0
		hud.update_harmonic_matrix_tethers(t_count)

func _on_harmonic_matrix_collapsed() -> void:
	shake(0.55, 0.08)
	is_sun_shielded = false
	is_drone_shield_active = false
	if hud and hud.has_method("update_harmonic_matrix_tethers"):
		hud.update_harmonic_matrix_tethers(0)
	if sun_shield_mesh and is_instance_valid(sun_shield_mesh):
		var tw = create_tween().set_parallel()
		tw.tween_property(sun_shield_mesh, "scale", Vector3(1.35, 1.35, 1.35), 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		var mat = sun_shield_mesh.material_override as ShaderMaterial
		if mat:
			tw.tween_method(func(v): mat.set_shader_parameter("shield_opacity", v), 1.0, 0.0, 0.35)
		tw.chain().tween_callback(func():
			if is_instance_valid(sun_shield_mesh):
				sun_shield_mesh.visible = false
				sun_shield_mesh.scale = Vector3.ONE
		)
	
	GameState.add_score(1500)
	water_tank = min(MAX_WATER, water_tank + (MAX_WATER * 0.50))
	water_changed.emit(water_tank, MAX_WATER)
	
	if GameState.current_weapon_id == "kitsune":
		if not is_celestial_awakened:
			GameState.celestial_charge = min(1.0, GameState.celestial_charge + (0.15 * catastrom_buff * GameState.catastrom_charge_mult))
	else:
		var can_catastrom = (GameState.level >= 4 or (GameState.is_survival_mode and GameState.current_wave >= 4))
		if can_catastrom:
			GameState.catastrom_charge = min(1.0, GameState.catastrom_charge + (0.15 * catastrom_buff * GameState.catastrom_charge_mult))
			
	if hud and hud.has_method("show_toast"):
		var is_kr = GameState.language == "KR"
		var title = "조화 방어막 파괴!" if is_kr else "HARMONIC SHIELD SHATTERED!"
		var desc = "공명 붕괴! 태양 핵 노출 (+1,500점)" if is_kr else "Resonance broken! Sun core exposed (+1,500 PTS)"
		hud.show_toast(title, desc, "res://assets/ui/icons/driver_fury.png", Color(0.35, 0.95, 1.0), null, "[ BARRIER COLLAPSE ]" if not is_kr else "[ 방어막 붕괴 ]")

func _on_interceptor_destroyed(_pos: Vector3) -> void:
	shake(0.35, 0.05)
	GameState.add_score(1000)
	water_tank = min(MAX_WATER, water_tank + (MAX_WATER * 0.25))
	water_changed.emit(water_tank, MAX_WATER)

	if GameState.current_weapon_id == "kitsune":
		if not is_celestial_awakened:
			GameState.celestial_charge = min(1.0, GameState.celestial_charge + (0.10 * catastrom_buff * GameState.catastrom_charge_mult))
	else:
		var can_catastrom = (GameState.level >= 4 or (GameState.is_survival_mode and GameState.current_wave >= 4))
		if can_catastrom:
			GameState.catastrom_charge = min(1.0, GameState.catastrom_charge + (0.10 * catastrom_buff * GameState.catastrom_charge_mult))

	if hud and hud.has_method("show_toast"):
		var is_kr = GameState.language == "KR"
		var title = "요격 드론 격추!" if is_kr else "INTERCEPTOR DOWN!"
		var desc = "물줄기 차단 호위 드론 격파 (+1,000점, +25% 물)" if is_kr else "Bodyguard interceptor destroyed! (+1,000 PTS, +25% Water)"
		hud.show_toast(title, desc, "res://assets/ui/icons/driver_fury.png", Color(0.2, 0.90, 1.0), null, "[ INTERCEPTOR SHATTERED ]" if not is_kr else "[ 요격기 격파 ]")

func toggle_solar_driver() -> void:
	toggle_solar_drones()

func trigger_solar_convergence() -> void:
	toggle_solar_drones()

func on_solar_convergence_sun_powerup() -> void:
	shatter_drone_shield()
	if is_instance_valid(sun_face) and face_textures.has("driver_fury"):
		sun_face.texture = face_textures["driver_fury"]
	elif is_instance_valid(sun_face) and face_textures.has("charging"):
		sun_face.texture = face_textures["charging"]
	sun_face_shake = 0.55
	if is_instance_valid(sun):
		var tw = create_tween()
		tw.tween_property(sun, "scale", Vector3(1.18, 1.18, 1.18), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func on_solar_convergence_completed() -> void:
	if is_instance_valid(sun_face):
		sun_face.visible = true
	if is_instance_valid(sun_mesh):
		sun_mesh.visible = true
	sun_face_shake = 0.0
	if is_instance_valid(sun):
		var tw = create_tween()
		tw.tween_property(sun, "scale", Vector3.ONE, 0.40).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_solar_drone_destroyed(pos: Vector3) -> void:
	GameState.add_score(250)
	shake(0.2, 0.03)
	# Coolant Vent Refund: +15% max water tank refill
	var refund = MAX_WATER * 0.15
	water_tank = min(MAX_WATER, water_tank + refund)
	water_changed.emit(water_tank, MAX_WATER)
	
	# Tactical Power Up Charge Refund (+5% charge)
	if GameState.current_weapon_id == "kitsune":
		if not is_celestial_awakened:
			GameState.celestial_charge = min(1.0, GameState.celestial_charge + (0.05 * catastrom_buff * GameState.catastrom_charge_mult))
	else:
		var can_catastrom = (GameState.level >= 4 or (GameState.is_survival_mode and GameState.current_wave >= 4))
		if can_catastrom:
			GameState.catastrom_charge = min(1.0, GameState.catastrom_charge + (0.05 * catastrom_buff * GameState.catastrom_charge_mult))

	_spawn_damage_number(25.0, false, pos)
	if hud and hud.has_method("update_boss_drone_telemetry"):
		var remaining = solar_convergence_mgr.get_active_drone_count() if solar_convergence_mgr else 0
		hud.update_boss_drone_telemetry(remaining)

func _on_solar_drone_ice_shattered(pos: Vector3) -> void:
	GameState.add_score(500)
	shake(0.35, 0.06)
	# Coolant Vent Refund: +20% max water tank refill on Ice Shatter
	var refund = MAX_WATER * 0.20
	water_tank = min(MAX_WATER, water_tank + refund)
	water_changed.emit(water_tank, MAX_WATER)
	
	# Cryo-Fracture Power Up Charge Refund (+8% charge)
	if GameState.current_weapon_id == "kitsune":
		if not is_celestial_awakened:
			GameState.celestial_charge = min(1.0, GameState.celestial_charge + (0.08 * catastrom_buff * GameState.catastrom_charge_mult))
	else:
		var can_catastrom = (GameState.level >= 4 or (GameState.is_survival_mode and GameState.current_wave >= 4))
		if can_catastrom:
			GameState.catastrom_charge = min(1.0, GameState.catastrom_charge + (0.08 * catastrom_buff * GameState.catastrom_charge_mult))

	_spawn_damage_number(50.0, true, pos)
	if hud and hud.has_method("update_boss_drone_telemetry"):
		var remaining = solar_convergence_mgr.get_active_drone_count() if solar_convergence_mgr else 0
		hud.update_boss_drone_telemetry(remaining)
	if hud and hud.has_method("show_toast"):
		var is_kr = GameState.language == "KR"
		var title = "냉기 분쇄!" if is_kr else "ICE SHATTER!"
		var desc = "+500점 · +20% 물 · +8% 궁극기" if is_kr else "+500 PTS · +20% Water · +8% Ult"
		hud.show_toast(title, desc, "res://assets/ui/icons/shatter.svg", Color(0.35, 0.95, 1.0))

func start_celestial_awakening(duration: float = 15.0) -> void:
	# Exclusively locked to Kitsune Buster IX
	if GameState.current_weapon_id != "kitsune":
		if hud and hud.has_method("show_toast"):
			var is_kr = GameState.language == "KR"
			var title = "구미호 버스터 IX 필요" if is_kr else "KITSUNE BUSTER IX REQUIRED"
			var desc = "신성의 각성은 구미호 버스터 전용입니다" if is_kr else "Celestial Awakening is exclusive to Kitsune Buster IX."
			hud.show_toast(title, desc, "res://assets/ui/hud_elements/meter_celestial.svg", Color(0.35, 0.95, 1.0))
		return

	is_celestial_awakened = true
	celestial_awakened_timer = duration
	GameState.celestial_charge = 0.0
	GameState.unlock_achievement("the_highlight")
	if celestial_tails:
		celestial_tails.activate_awakening()
	if celestial_deactivate_sfx and celestial_deactivate_sfx.is_playing():
		celestial_deactivate_sfx.stop()
	if celestial_henshin_sfx:
		celestial_henshin_sfx.play()
	if hud and hud.has_method("start_celestial_awakening"):
		hud.start_celestial_awakening(duration)
	if post_process_mat:
		if celestial_filter_tween and celestial_filter_tween.is_valid():
			celestial_filter_tween.kill()
		celestial_filter_tween = create_tween()
		celestial_filter_tween.tween_method(func(v: float): post_process_mat.set_shader_parameter("celestial_mix", v), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		
		# Tokusatsu Henshin Expanding Spacetime Shockwave (0.45s radial lens ripple)
		if not GameState.reduce_motion:
			if celestial_shockwave_tween and celestial_shockwave_tween.is_valid():
				celestial_shockwave_tween.kill()
			post_process_mat.set_shader_parameter("celestial_shockwave", 0.0)
			post_process_mat.set_shader_parameter("celestial_shockwave_intensity", 1.0)
			celestial_shockwave_tween = create_tween().set_parallel(true)
			celestial_shockwave_tween.tween_method(func(v: float): post_process_mat.set_shader_parameter("celestial_shockwave", v), 0.0, 1.35, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			celestial_shockwave_tween.tween_method(func(v: float): post_process_mat.set_shader_parameter("celestial_shockwave_intensity", v), 1.0, 0.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			celestial_shockwave_tween.chain().tween_callback(func():
				if post_process_mat:
					post_process_mat.set_shader_parameter("celestial_shockwave", 0.0)
					post_process_mat.set_shader_parameter("celestial_shockwave_intensity", 0.0)
			)

func end_celestial_awakening() -> void:
	var was_awakened = is_celestial_awakened
	is_celestial_awakened = false
	celestial_awakened_timer = 0.0
	if celestial_henshin_sfx and celestial_henshin_sfx.is_playing():
		celestial_henshin_sfx.stop()
	if was_awakened and celestial_deactivate_sfx:
		celestial_deactivate_sfx.play()
	if celestial_tails:
		celestial_tails.deactivate_awakening()
	if celestial_hydro_cannon:
		celestial_hydro_cannon.set_firing(false, Vector3.ZERO, Vector3.ZERO)
	if celestial_hydro_blade:
		celestial_hydro_blade.set_blade_active(false, null)
	if hud and hud.has_method("end_celestial_awakening"):
		hud.end_celestial_awakening()
	if post_process_mat:
		if celestial_shockwave_tween and celestial_shockwave_tween.is_valid():
			celestial_shockwave_tween.kill()
		post_process_mat.set_shader_parameter("celestial_shockwave", 0.0)
		post_process_mat.set_shader_parameter("celestial_shockwave_intensity", 0.0)
		if celestial_filter_tween and celestial_filter_tween.is_valid():
			celestial_filter_tween.kill()
		var cur_mix = post_process_mat.get_shader_parameter("celestial_mix")
		var start_v = cur_mix if cur_mix != null else 1.0
		celestial_filter_tween = create_tween()
		celestial_filter_tween.tween_method(func(v: float): post_process_mat.set_shader_parameter("celestial_mix", v), start_v, 0.0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func toggle_celestial_awakening() -> void:
	if is_celestial_awakened:
		end_celestial_awakening()
	else:
		start_celestial_awakening(15.0)

func sever_flare_by_blade(flare: Dictionary) -> void:
	if not active_flares.has(flare):
		return
	var f_node = flare.get("node") as Node3D
	var f_pos = f_node.global_position if is_instance_valid(f_node) else sun.global_position
	
	_spawn_flare_explosion(f_pos)
	if steam_particles:
		steam_particles.global_position = f_pos
		steam_particles.restart()
	if sizzle_sfx: sizzle_sfx.play()
	if shield_deflect_sfx: shield_deflect_sfx.play()
	_spawn_deflected_number(f_pos)
	
	# Water parry refund (15.0 base, boosted by blade_parry_bonus)
	var refund_amt = 15.0 * (1.0 + GameState.blade_parry_bonus * 0.01)
	water_tank = min(MAX_WATER, water_tank + refund_amt)
	water_changed.emit(water_tank, MAX_WATER)
	
	GameState.flares_intercepted += 1
	if active_weather == "coronal_eclipse":
		sunspot_illumination_timer = 3.5
	if not is_celestial_awakened:
		GameState.celestial_charge = min(1.0, GameState.celestial_charge + 0.10)
	
	if is_instance_valid(f_node):
		f_node.queue_free()
	active_flares.erase(flare)

func _perform_kitsune_blade_slash() -> void:
	if game_over or defeat_triggered or not timer_running or is_title_screen:
		return
	if is_swapping_weapon or not can_shoot:
		return
	if hud and (hud.settings_screen.visible or (hud.get("filters_screen") and hud.filters_screen.visible) or hud.credits_screen.visible or hud.pause_screen.visible or (hud.get("controller_screen") and hud.controller_screen.visible)):
		return
	
	blade_slash_cooldown = 0.35
	
	# Drain water unless Awakened
	if not is_celestial_awakened:
		water_tank = max(0.0, water_tank - 12.0)
	else:
		water_tank = MAX_WATER
	water_changed.emit(water_tank, MAX_WATER)
	
	# SFX & Haptics
	if celestial_slash_sfx:
		celestial_slash_sfx.pitch_scale = randf_range(1.20, 1.40) if is_celestial_awakened else randf_range(1.05, 1.25)
		celestial_slash_sfx.play()
	_vibrate(0.40 if is_celestial_awakened else 0.35, 0.40 if is_celestial_awakened else 0.35, 0.15)
	
	# Slash sweep animation on gun
	blade_slash_dir *= -1
	var end_rot_z = -45.0 * blade_slash_dir
	var end_x = 0.22 * blade_slash_dir
	
	var tw = create_tween().set_parallel(true)
	tw.tween_property(gun, "position:x", end_x, 0.12).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(gun, "position:z", gun_base_pos.z - 0.22, 0.10).set_trans(Tween.TRANS_BACK)
	tw.tween_property(gun, "rotation_degrees:z", end_rot_z, 0.12).set_trans(Tween.TRANS_EXPO)
	tw.tween_property(gun, "rotation_degrees:y", 180.0 + (25.0 * blade_slash_dir), 0.12)
	
	tw.chain().tween_property(gun, "position:x", 0.0, 0.16).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(gun, "position:z", gun_base_pos.z, 0.16)
	tw.parallel().tween_property(gun, "rotation_degrees:z", 0.0, 0.16)
	tw.parallel().tween_property(gun, "rotation_degrees:y", 180.0, 0.16)
	
	if gun_model and is_instance_valid(gun_model):
		kitsune_cyl_spin_speed = 32.0 * blade_slash_dir
	
	# Crosshair aim ray
	var ray_origin = camera.project_ray_origin(virtual_mouse_pos)
	var ray_normal = camera.project_ray_normal(virtual_mouse_pos)
	
	# Spawn Celestial Foxfire Slash Wave traveling toward crosshair
	if celestial_hydro_blade:
		celestial_hydro_blade.spawn_foxfire_slash(ray_origin, ray_normal, blade_slash_dir, is_celestial_awakened, self)
	
	# Melee flare cleaving / parry
	var flares_to_sever = []
	var slash_reach = 14.0 if not is_celestial_awakened else 18.0
	var slash_angle = 65.0 * (1.0 + GameState.blade_arc_bonus * 0.01)
	for flare in active_flares:
		var f_node = flare.get("node") as Node3D
		if is_instance_valid(f_node):
			var f_pos = f_node.global_position
			var to_f = f_pos - ray_origin
			var dist = to_f.length()
			if dist <= slash_reach:
				var angle = rad_to_deg(ray_normal.angle_to(to_f.normalized()))
				if angle <= slash_angle:
					flares_to_sever.append(flare)
			elif to_f.dot(ray_normal) > 0.0 and to_f.dot(ray_normal) < 22.0:
				var proj_pt = ray_origin + ray_normal * to_f.dot(ray_normal)
				if f_pos.distance_to(proj_pt) < 3.2:
					flares_to_sever.append(flare)
	
	for flare in flares_to_sever:
		sever_flare_by_blade(flare)

	
	# Check Solar Convergence Drone Interception
	var hit_solar_drone: bool = false
	if solar_convergence_mgr:
		var wave_dmg_mult = 1.0
		if GameState.is_survival_mode and GameState.current_wave >= 5:
			wave_dmg_mult = 1.0 + (GameState.current_wave - 4) * 0.15
		
		# Blade slash deals high burst damage against drones (~2-hit destroy, 1-hit if core crit or Awakened)
		var base_blade_drone_dmg = 24.0
		var blade_drone_dmg = base_blade_drone_dmg * wave_dmg_mult * GameState.cooling_power_mult
		if is_celestial_awakened:
			blade_drone_dmg *= 1.5
		
		var hit_radius = 3.0 if is_celestial_awakened else 2.6
		var drone_hit = solar_convergence_mgr.check_water_stream_intercept(ray_origin, ray_normal, blade_drone_dmg, hit_radius)
		if drone_hit.get("hit", false):
			hit_solar_drone = true
			var h_pos = drone_hit["position"]
			_spawn_splash(h_pos)
			if steam_particles:
				steam_particles.global_position = h_pos
				steam_particles.restart()
			
			var is_destroyed = drone_hit.get("destroyed", false)
			var is_core_crit = drone_hit.get("is_crit", false)
			if not is_destroyed:
				var display_dmg = blade_drone_dmg * (1.5 if is_core_crit else 1.0)
				_spawn_damage_number(display_dmg, is_core_crit, h_pos)
			
			if not is_celestial_awakened:
				GameState.celestial_charge = min(1.0, GameState.celestial_charge + 0.06)
			
			combo_timer += 0.35
			if combo_timer >= 1.5:
				if not combo_active:
					combo_active = true
					if hud and hud.has_method("show_combo"): hud.show_combo(true)
				var current_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2))
				if current_mult >= 3.0:
					GameState.unlock_achievement("untouchable")
				if hud and hud.has_method("update_combo_text"):
					hud.update_combo_text(current_mult)
	
	# Direct Strike on Sun or Heat Mirage — raycasts where the crosshair is aimed (matching guns)
	if not hit_solar_drone and abs(ray_normal.z) > 1e-4:
		var dist_to_sun_z = (sun.global_position.z - ray_origin.z) / ray_normal.z
		if dist_to_sun_z > 0.0:
			var crosshair_target = ray_origin + ray_normal * dist_to_sun_z
			
			# Check Heat Mirage hits
			var hit_mirage: bool = false
			var closest_mirage_dist = 999.0
			var closest_mirage_node: Node3D = null
			for m in active_mirages:
				var node = m.get("node") as Node3D
				if is_instance_valid(node):
					var xy_dist = Vector2(crosshair_target.x, crosshair_target.y).distance_to(Vector2(node.global_position.x, node.global_position.y))
					if xy_dist < 5.0 and xy_dist < closest_mirage_dist:
						closest_mirage_dist = xy_dist
						closest_mirage_node = node
						hit_mirage = true
			
			var aim_dist = Vector2(crosshair_target.x, crosshair_target.y).distance_to(Vector2(sun.global_position.x, sun.global_position.y))
			
			if hit_mirage and closest_mirage_dist < aim_dist and closest_mirage_dist < 5.0:
				# Hit a mirage with Kitsune Blade slash!
				var wave_dmg_mult = 1.0
				if GameState.is_survival_mode and GameState.current_wave >= 5:
					wave_dmg_mult = 1.0 + (GameState.current_wave - 4) * 0.15
				var base_blade_mirage_dmg = 14.0
				var total_dmg = base_blade_mirage_dmg * wave_dmg_mult * GameState.cooling_power_mult
				if is_celestial_awakened:
					total_dmg *= 2.0
				
				if mirage_hp > 0.0:
					mirage_hp -= total_dmg
					if hud and hud.has_method("update_mirage_hp"):
						hud.update_mirage_hp(mirage_hp, max_mirage_hp)
					if mirage_hp <= 0.0:
						_end_mirage()
						active_mirages.clear()
						if hud and hud.has_method("update_mirage_hp"):
							hud.update_mirage_hp(0, 100)
				
				# Hit effects & audio feedback
				_spawn_damage_number(total_dmg, false, crosshair_target)
				_spawn_splash(crosshair_target)
				if steam_particles:
					steam_particles.global_position = crosshair_target
					steam_particles.restart()
				if sizzle_sfx and not sizzle_sfx.playing:
					sizzle_sfx.play()
				
				# Reactive flinch on hit mirage
				if closest_mirage_node and is_instance_valid(closest_mirage_node):
					var orig_x = closest_mirage_node.position.x
					var m_tw = create_tween()
					m_tw.tween_property(closest_mirage_node, "position:x", orig_x + randf_range(-0.35, 0.35), 0.05)
					m_tw.tween_property(closest_mirage_node, "position:x", orig_x, 0.08)
				
				# Celestial charge & combo progression
				if not is_celestial_awakened:
					GameState.celestial_charge = min(1.0, GameState.celestial_charge + 0.06)
				
				combo_timer += 0.35
				if combo_timer >= 1.5:
					if not combo_active:
						combo_active = true
						if hud and hud.has_method("show_combo"): hud.show_combo(true)
					var current_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2))
					if current_mult >= 3.0:
						GameState.unlock_achievement("untouchable")
					if hud and hud.has_method("update_combo_text"):
						hud.update_combo_text(current_mult)
				
				GameState.add_score(int(total_dmg * 10.0))
			elif aim_dist < 4.8: # Matches gun hit detection radius for the Sun

				if is_sun_shielded:
					_on_shield_deflect(crosshair_target)
					if is_drone_shield_active:
						if hud and hud.has_method("show_drones_shield_hint"):
							hud.show_drones_shield_hint()
				else:
					var is_crit = false
					if sunspot_node and is_instance_valid(sunspot_node):
						if crosshair_target.distance_to(sunspot_node.global_position) < 2.5:
							is_crit = true
					elif aim_dist < 1.8:
						is_crit = true
					
					var wave_dmg_mult = 1.0
					if GameState.is_survival_mode and GameState.current_wave >= 5:
						wave_dmg_mult = 1.0 + (GameState.current_wave - 4) * 0.15
					if GameState.is_survival_mode and GameState.current_wave >= 100:
						var resist = max(0.2, 1.0 - (GameState.current_wave - 100) * 0.01)
						wave_dmg_mult *= resist
					
					var base_dmg = 8.5 # Balanced cadence cooling (~24 DPS base)
					var crit_m = 1.5 if is_crit else 1.0
					var total_dmg = base_dmg * crit_m * wave_dmg_mult * GameState.cooling_power_mult
					if is_celestial_awakened:
						total_dmg *= 1.5
					
					if active_mirages.size() > 0:
						# Slicing the true Sun with Kitsune Blade deals 1.5x bonus damage to the mirage overshield!
						mirage_hp -= total_dmg * 1.5
						if hud and hud.has_method("update_mirage_hp"):
							hud.update_mirage_hp(mirage_hp, max_mirage_hp)
						if mirage_hp <= 0.0:
							_end_mirage()
							active_mirages.clear()
							if hud and hud.has_method("update_mirage_hp"):
								hud.update_mirage_hp(0, 100)
					else:
						temperature = max(0.0, temperature - total_dmg)
						heat_changed.emit(temperature, current_max_temp)
					
					GameState.add_score(int(total_dmg * 10.0))
					
					_spawn_damage_number(total_dmg, is_crit, crosshair_target)
					sun_hit_reaction_timer = 0.22
					sun_hit_was_crit = is_crit
					sun_face_shake = 0.08 if is_crit else 0.04
					
					if not is_sun_frozen:
						sun_mat.emission = Color(1.8, 1.8, 2.4)
					
					if not is_celestial_awakened:
						GameState.celestial_charge = min(1.0, GameState.celestial_charge + 0.06)
					
					# Check victory
					if temperature <= 0.0:
						_check_sun_defeat()


func _shoot_ice() -> void:
	GameState.ice_charges_remaining -= 1
	GameState.total_ice_blasts += 1
	GameState.save_settings()
	if GameState.total_ice_blasts >= 50:
		GameState.unlock_achievement("ice_breaker")
	var total = max_survival_ice_charges if GameState.is_survival_mode else current_config.ice_charges
	total += GameState.bonus_ice_charges
	hud.update_ice_charges(GameState.ice_charges_remaining, total)
	
	if active_weather == "coronal_eclipse":
		sunspot_illumination_timer = 4.0
	ice_shoot_sfx.play()
	_vibrate(0.4, 0.4, 0.25)
	
	var tw = create_tween()
	tw.tween_property(gun, "position:y", gun_base_pos.y - 0.2, 0.05)
	tw.tween_property(gun, "position:y", gun_base_pos.y, 0.1)
	

	
	var blast = ice_blast_scene.instantiate()
	blasts.add_child(blast)
	
	# Compute camera ray through crosshair
	var ray_start = camera.project_ray_origin(virtual_mouse_pos)
	var ray_normal = camera.project_ray_normal(virtual_mouse_pos)
	
	# Determine depth of the Sun
	var sun_pos = sun.global_position if is_instance_valid(sun) else sun_base_pos
	var sun_z = sun_pos.z
	
	# Project ray to the sun's Z-depth (converging muzzle and crosshair on the sun plane)
	var div = ray_normal.z if abs(ray_normal.z) > 0.0001 else -1.0
	var t_sun = (sun_z - ray_start.z) / div
	var sun_aim_pt = ray_start + ray_normal * t_sun
	var aim_dist_to_sun = sun_aim_pt.distance_to(sun_pos)
	
	var target_pos = sun_aim_pt
	var is_aimed_at_sun = (aim_dist_to_sun <= 5.5)
	
	# Check if aiming at a closer obstacle (e.g. Magma Rock, Heat Mirage, or Solar Drone)
	var closest_target_dist = 9999.0
	for rock in active_magma_rocks:
		if is_instance_valid(rock):
			var r_pos = rock.global_position
			var to_r = r_pos - ray_start
			var proj = to_r.dot(ray_normal)
			if proj > 0.0 and proj < t_sun:
				var pt = ray_start + ray_normal * proj
				if r_pos.distance_to(pt) < 2.2 and proj < closest_target_dist:
					closest_target_dist = proj
					target_pos = r_pos
					is_aimed_at_sun = false
					
	for m in active_mirages:
		var m_node = m.get("node") as Node3D
		if is_instance_valid(m_node):
			var m_pos = m_node.global_position
			var to_m = m_pos - ray_start
			var proj = to_m.dot(ray_normal)
			if proj > 0.0:
				var pt = ray_start + ray_normal * proj
				if m_pos.distance_to(pt) < 5.0 and m_pos.distance_to(pt) < aim_dist_to_sun:
					target_pos = m_pos
					is_aimed_at_sun = false

	if solar_convergence_mgr:
		for drone in solar_convergence_mgr.active_drones:
			var d_node = drone.get("node") as Node3D
			if is_instance_valid(d_node):
				var d_pos = d_node.global_position
				var to_d = d_pos - ray_start
				var proj = to_d.dot(ray_normal)
				if proj > 0.0:
					var pt = ray_start + ray_normal * proj
					if d_pos.distance_to(pt) < 3.2 and proj < closest_target_dist:
						closest_target_dist = proj
						target_pos = d_pos
						is_aimed_at_sun = false

	# Position at muzzle and aim at converged target
	blast.global_position = muzzle.global_position
	blast.look_at(target_pos, Vector3.UP)
	if "targeted_sun" in blast:
		blast.targeted_sun = is_aimed_at_sun

func _spawn_damage_number(amount: float, is_crit: bool, pos: Vector3) -> void:
	var lbl = Label3D.new()
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.text = "-%d" % round(amount * 10.0)
	lbl.font = preload("res://assets/ui/fonts/Fonts/Kenney Future.ttf")
	lbl.font_size = 600 if is_crit else 350
	if is_celestial_awakened:
		lbl.modulate = Color(0.75, 1.0, 1.0) if is_crit else Color(0.17, 0.90, 1.0)
		lbl.outline_modulate = Color(0.04, 0.22, 0.38, 0.9)
	else:
		lbl.modulate = Color(1.0, 0.8, 0.1) if is_crit else Color(0.3, 0.8, 1.0)
		lbl.outline_modulate = Color.BLACK
	lbl.outline_size = 32
	
	var offset = Vector3(randf_range(-2.5, 2.5), randf_range(-1.5, 1.5), randf_range(-2.0, 2.0))
	add_child(lbl)
	lbl.global_position = pos + offset
	
	var tw = create_tween().set_parallel(true)
	tw.tween_property(lbl, "global_position:y", lbl.global_position.y + 5.0, 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
	tw.chain().tween_callback(lbl.queue_free)

func _spawn_deflected_number(pos: Vector3) -> void:
	var lbl = Label3D.new()
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.text = "DEFLECTED"
	lbl.font = preload("res://assets/ui/fonts/Fonts/Kenney Future.ttf")
	lbl.font_size = 420
	lbl.modulate = Color(0.3, 0.9, 1.0, 0.95)
	lbl.outline_size = 28
	lbl.outline_modulate = Color(0.0, 0.2, 0.4, 0.9)
	
	var offset = Vector3(randf_range(-2.0, 2.0), randf_range(0.5, 2.5), randf_range(-1.0, 1.0))
	add_child(lbl)
	lbl.global_position = pos + offset
	
	var tw = create_tween().set_parallel(true)
	tw.tween_property(lbl, "global_position:y", lbl.global_position.y + 3.5, 0.55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
	tw.chain().tween_callback(lbl.queue_free)

func _spawn_rewrite_floating_text(pos: Vector3) -> void:
	var lbl = Label3D.new()
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.text = "+REWRITE!"
	if hud and hud.has_method("play_hit_burst"):
		hud.play_hit_burst(Color(1.0, 0.85, 0.2, 1.0))
	lbl.font = preload("res://assets/ui/fonts/Fonts/Kenney Future.ttf")
	lbl.font_size = 460
	lbl.modulate = Color(1.0, 0.90, 0.35, 0.98) # Radiant Kitsune gold
	lbl.outline_size = 32
	lbl.outline_modulate = Color(0.12, 0.04, 0.0, 0.9)
	
	var offset = Vector3(randf_range(-1.0, 1.0), randf_range(0.8, 1.8), randf_range(-0.5, 0.5))
	add_child(lbl)
	lbl.global_position = pos + offset
	
	var tw = create_tween().set_parallel(true)
	tw.tween_property(lbl, "global_position:y", lbl.global_position.y + 4.2, 0.65).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.65).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
	tw.chain().tween_callback(lbl.queue_free)

func _process_creation_aura(_delta: float) -> void:
	if active_flares.is_empty():
		return
		
	var aura_intercepted = []
	var cam_pos = camera.global_position
	
	for flare in active_flares:
		var f_node = flare.get("node") as Node3D
		if is_instance_valid(f_node):
			var flare_pos = f_node.global_position
			var dist = flare_pos.distance_to(cam_pos)
			if dist < 5.5:
				aura_intercepted.append(flare)
				
	for flare in aura_intercepted:
		var f_node = flare.get("node") as Node3D
		if is_instance_valid(f_node):
			var flare_pos = f_node.global_position
			_spawn_flare_explosion(flare_pos)
			_spawn_rewrite_floating_text(flare_pos)
			if steam_particles:
				steam_particles.global_position = flare_pos
				steam_particles.restart()
			if sizzle_sfx:
				sizzle_sfx.play()
			if flare_intercept_sfx:
				flare_intercept_sfx.play()
			shake(0.2, 0.035)
			
			var c_mult = min(3.0, 1.0 + ((combo_timer - 1.5) * 0.2)) if combo_active else 1.0
			GameState.add_score(int(1000.0 * c_mult))
			GameState.flares_intercepted += 1
			if active_weather == "coronal_eclipse":
				sunspot_illumination_timer = 2.5
			f_node.queue_free()
			active_flares.erase(flare)
			
			if GameState.flares_intercepted >= 10 and not "flare_catcher" in GameState.unlocked_achievements:
				GameState.unlock_achievement("flare_catcher")
			else:
				GameState.save_settings()

func _on_shield_deflect(hit_world_pos: Vector3) -> void:
	# 1. Update Energy Shield Shader Ripple
	if sun_shield_mesh and sun_shield_mesh.material_override:
		var mat = sun_shield_mesh.material_override as ShaderMaterial
		if mat:
			var local_hit = sun_shield_mesh.to_local(hit_world_pos)
			mat.set_shader_parameter("hit_point", local_hit)
			mat.set_shader_parameter("hit_intensity", 1.0)
			mat.set_shader_parameter("hit_time", 0.0)
			shield_ripple_time = 0.0
			
			if is_instance_valid(shield_hit_tween):
				shield_hit_tween.kill()
			shield_hit_tween = create_tween()
			shield_hit_tween.tween_method(func(val): mat.set_shader_parameter("hit_intensity", val), 1.0, 0.0, 0.35).set_ease(Tween.EASE_OUT)

	# 2. Deflection Particles
	if is_instance_valid(shield_deflect_particles):
		shield_deflect_particles.global_position = hit_world_pos
		var deflect_dir = (camera.global_position - hit_world_pos).normalized()
		var pmat = shield_deflect_particles.process_material as ParticleProcessMaterial
		if pmat:
			pmat.direction = deflect_dir
			pmat.color = Color(1.0, 0.88, 0.25, 0.95) if is_drone_shield_active else Color(0.2, 0.8, 1.0, 0.9)
		shield_deflect_particles.restart()

	# 3. Deflection Sound (with rapid-fire throttle)
	if shield_deflect_cooldown <= 0.0:
		if is_instance_valid(shield_deflect_sfx):
			shield_deflect_sfx.pitch_scale = randf_range(0.95, 1.05)
			shield_deflect_sfx.play()
		shield_deflect_cooldown = 0.07

func _spawn_splash(pos: Vector3) -> void:
	if splash_particles_pool.is_empty(): return
	var splash = splash_particles_pool[splash_idx]
	splash.global_position = pos
	splash.restart()
	splash_idx = (splash_idx + 1) % splash_particles_pool.size()

func _spawn_flare_explosion(pos: Vector3) -> void:
	if not flare_explosion_pool.is_empty():
		var poof = flare_explosion_pool[flare_explosion_idx]
		poof.global_position = pos
		poof.restart()
	
	if not flare_ember_pool.is_empty():
		var embers = flare_ember_pool[flare_explosion_idx]
		embers.global_position = pos
		embers.restart()
		
	flare_explosion_idx = (flare_explosion_idx + 1) % 8
	
	# Spawn 3-5 magma rock debris
	var num_rocks = randi_range(3, 5)
	for i in range(num_rocks):
		var rock = RigidBody3D.new()
		var phys_mat = PhysicsMaterial.new()
		phys_mat.bounce = 0.0 # Heavy rock, no bounce on sand
		phys_mat.friction = 1.0
		rock.physics_material_override = phys_mat
		rock.mass = 5.0
		rock.gravity_scale = 1.2 # Slightly heavy, but realistic
		
		var rock_mesh_node = magma_rock_prefabs.pick_random().instantiate()
		rock_mesh_node.scale = Vector3(0.5, 0.5, 0.5)
		for c in rock_mesh_node.get_children():
			if c is MeshInstance3D:
				c.material_override = flare_mat
		rock_mesh_node.rotation = Vector3(randf() * TAU, randf() * TAU, randf() * TAU)
		
		var col = CollisionShape3D.new()
		var col_shape = SphereShape3D.new()
		col_shape.radius = 0.5
		col.shape = col_shape
		
		var offset = Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
		rock.add_child(rock_mesh_node)
		rock.add_child(col)
		rock.position = pos + offset
		add_child(rock)
		active_magma_rocks.append(rock)
		
		# Craft impulse specifically to create a realistic arc from the sun to the beach
		var imp_x = offset.x * randf_range(5.0, 15.0) # Spread out sideways
		var imp_y = randf_range(20.0, 45.0) # Pop upwards
		var imp_z = randf_range(45.0, 65.0) # Strong forward throw to cover the 24m distance
		
		rock.apply_central_impulse(Vector3(imp_x, imp_y, imp_z))
		rock.apply_torque_impulse(Vector3(randf_range(-10, 10), randf_range(-10, 10), randf_range(-10, 10)))
		
		# Allow rocks to persist on the beach indefinitely until shot, but cap at 20 max rocks
		if active_magma_rocks.size() > 20:
			var oldest = active_magma_rocks.pop_front()
			if is_instance_valid(oldest):
				oldest.queue_free()

func _spawn_ice_nova() -> void:
	if not sun: return
	var nova = GPUParticles3D.new()
	var pmat = ParticleProcessMaterial.new()
	pmat.direction = Vector3(0, 0, 1)
	pmat.spread = 180.0
	pmat.initial_velocity_min = 15.0
	pmat.initial_velocity_max = 25.0
	pmat.gravity = Vector3(0, 0, 0)
	pmat.scale_min = 0.5
	pmat.scale_max = 2.0
	
	var mesh = BoxMesh.new()
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.6, 0.8, 1.0, 0.8)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = Color(0.2, 0.5, 1.0)
	mesh.material = mat
	
	nova.process_material = pmat
	nova.draw_pass_1 = mesh
	nova.emitting = true
	nova.one_shot = true
	nova.explosiveness = 1.0
	nova.amount = 40
	nova.lifetime = 0.8
	nova.global_position = sun.global_position
	
	add_child(nova)
	get_tree().create_timer(1.0).timeout.connect(nova.queue_free)

func shatter_drone_shield() -> void:
	if not is_drone_shield_active and not is_sun_shielded:
		return
	is_drone_shield_active = false
	is_sun_shielded = false
	if hud and hud.has_method("on_boss_shield_collapsed"):
		hud.on_boss_shield_collapsed()
	if hud and hud.has_method("play_hit_burst"):
		hud.play_hit_burst(Color(0.2, 0.85, 1.0, 1.0))
	if is_instance_valid(shield_break_sfx):
		shield_break_sfx.pitch_scale = 0.85
		shield_break_sfx.play()
	
	if sun_shield_mesh:
		var mat = sun_shield_mesh.material_override as ShaderMaterial
		var tw = create_tween().set_parallel()
		tw.tween_property(sun_shield_mesh, "scale", Vector3.ONE * 1.8, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		if mat:
			tw.tween_method(func(v): mat.set_shader_parameter("shield_opacity", v), 1.0, 0.0, 0.3).set_ease(Tween.EASE_IN)
		tw.chain().tween_callback(func():
			sun_shield_mesh.visible = false
			sun_shield_mesh.scale = Vector3.ONE
			if mat:
				mat.set_shader_parameter("shield_opacity", 1.0)
				mat.set_shader_parameter("shield_color", Color(0.2, 0.8, 1.0, 0.9))
				mat.set_shader_parameter("ripple_color_tint", Vector3(0.6, 0.95, 1.0))
		)
		
		# Golden Shatter Particle Burst
		var burst = GPUParticles3D.new()
		var pmat = ParticleProcessMaterial.new()
		pmat.direction = Vector3(0, 0, 1)
		pmat.spread = 180.0
		pmat.initial_velocity_min = 12.0
		pmat.initial_velocity_max = 24.0
		pmat.gravity = Vector3(0, -3.0, 0)
		pmat.scale_min = 0.4
		pmat.scale_max = 1.0
		pmat.color = Color(1.0, 0.85, 0.20, 0.95)
		var pmesh = BoxMesh.new()
		pmesh.size = Vector3(0.35, 0.35, 0.08)
		var pmat3d = StandardMaterial3D.new()
		pmat3d.albedo_color = Color(1.0, 0.88, 0.25, 0.85)
		pmat3d.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		pmat3d.emission_enabled = true
		pmat3d.emission = Color(1.0, 0.80, 0.15)
		pmat3d.emission_energy_multiplier = 4.0
		pmat3d.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		pmesh.material = pmat3d
		burst.process_material = pmat
		burst.draw_pass_1 = pmesh
		burst.emitting = true
		burst.one_shot = true
		burst.explosiveness = 1.0
		burst.amount = 45
		burst.lifetime = 0.8
		burst.global_position = sun.global_position
		add_child(burst)
		get_tree().create_timer(1.2).timeout.connect(burst.queue_free)


func freeze_sun() -> void:

	if is_sun_shielded:
		if is_drone_shield_active:
			# Golden Drone Shield is powered by active orbital drones! Direct Ice Blast is deflected.
			_on_shield_deflect(sun.global_position)
			if hud and hud.has_method("show_drones_shield_hint"):
				hud.show_drones_shield_hint()
			return
		var was_thermal_barrier = is_thermal_barrier_active
		is_thermal_barrier_active = false
		is_sun_shielded = false
		sun_shield_cooldown = randf_range(20.0, 30.0)
		if shield_break_sfx:
			shield_break_sfx.pitch_scale = randf_range(0.95, 1.05)
			shield_break_sfx.play()
		if hud and hud.has_method("play_hit_burst"):
			hud.play_hit_burst(Color(0.2, 0.85, 1.0, 1.0))
		else:
			ice_hit_sfx.play()
		
		# Shatter animation: expand + dissolve + particle burst
		if sun_shield_mesh:
			var mat = sun_shield_mesh.material_override as ShaderMaterial
			var tw = create_tween().set_parallel()
			# Scale up rapidly (shield shatters outward)
			tw.tween_property(sun_shield_mesh, "scale", Vector3.ONE * 1.8, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
			# Fade out via shader
			if mat:
				tw.tween_method(func(v): mat.set_shader_parameter("shield_opacity", v), 1.0, 0.0, 0.3).set_ease(Tween.EASE_IN)
			tw.chain().tween_callback(func():
				sun_shield_mesh.visible = false
				sun_shield_mesh.scale = Vector3.ONE
				if mat:
					mat.set_shader_parameter("shield_opacity", 1.0)
			)
			
			# Shatter particle burst
			var burst = GPUParticles3D.new()
			var pmat = ParticleProcessMaterial.new()
			pmat.direction = Vector3(0, 0, 1)
			pmat.spread = 180.0
			pmat.initial_velocity_min = 10.0
			pmat.initial_velocity_max = 20.0
			pmat.gravity = Vector3(0, -2.0, 0)
			pmat.scale_min = 0.3
			pmat.scale_max = 0.8
			pmat.color = Color(0.2, 0.8, 1.0, 0.9)
			var pmesh = BoxMesh.new()
			pmesh.size = Vector3(0.3, 0.3, 0.05)
			var pmat3d = StandardMaterial3D.new()
			pmat3d.albedo_color = Color(0.2, 0.8, 1.0, 0.8)
			pmat3d.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			pmat3d.emission_enabled = true
			pmat3d.emission = Color(0.2, 0.8, 1.0)
			pmat3d.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			pmesh.material = pmat3d
			burst.process_material = pmat
			burst.draw_pass_1 = pmesh
			burst.emitting = true
			burst.one_shot = true
			burst.explosiveness = 1.0
			burst.amount = 30
			burst.lifetime = 0.6
			burst.global_position = sun.global_position
			add_child(burst)
			get_tree().create_timer(1.0).timeout.connect(burst.queue_free)
		
		# Hit-stop for shield shatter (crisp 30ms impact bite without locking mouse tracking)
		Engine.time_scale = 0.05
		var shatter_timer = get_tree().create_timer(0.03, true, false, true)
		shatter_timer.timeout.connect(func():
			Engine.time_scale = 1.0
			shake(0.6, 0.1)
		)
		if was_thermal_barrier:
			GameState.add_score(1000)
			if hud and hud.has_method("show_thermal_barrier_shattered"):
				hud.show_thermal_barrier_shattered()
		return # Shield absorbs the freeze, sun doesn't get frozen
		
	is_sun_frozen = true
	sun_freeze_timer = 3.0
	ice_hit_sfx.play()
	
	# Hit-Stop (Juice): Snappy 30ms pause to sell heavy impact without perceived lag spike
	Engine.time_scale = 0.05
	var hitstop_timer = get_tree().create_timer(0.03, true, false, true)
	hitstop_timer.timeout.connect(func():
		Engine.time_scale = 1.0
		shake(0.5, 0.1) # Bigger shake when time resumes
	)
	
	_spawn_ice_nova()
	if frost_aura:
		frost_aura.emitting = true
	if post_process_mat:
		var tw_frost = create_tween()
		tw_frost.tween_method(func(v): post_process_mat.set_shader_parameter("frost_mix", v), 0.0, 1.0, 0.3)
		
	if sun_mat:
		var tw = create_tween()
		tw.tween_property(sun_mat, "albedo_color", Color(0.8, 0.9, 1.0), 0.3)
		tw.parallel().tween_property(sun_mat, "emission", Color(0.1, 0.5, 1.0), 0.3)
	if sun_ray_mat:
		var tw2 = create_tween()
		tw2.tween_property(sun_ray_mat, "emission", Color(0.2, 0.6, 1.0), 0.3)

# ─────────────────────────────────────────────────────────────────────────────
# ─────────────────────────────────────────────────────────────────────────────


# ─────────────────────────────────────────────────────────────────────────────
# Heat Mirage Mechanic
# ─────────────────────────────────────────────────────────────────────────────
func _start_mirage() -> void:
	if active_mirages.size() > 0: return
	
	mirage_cooldown = randf_range(8.0, 12.0)
	mirage_duration = 18.0
	
	max_mirage_hp = 50.0 if not GameState.is_survival_mode else min(120.0, 25.0 + (GameState.current_wave * 2.2))
	mirage_hp = max_mirage_hp
	if hud and hud.has_method("update_mirage_hp"):
		hud.update_mirage_hp(mirage_hp, max_mirage_hp)
	
	# Entrance audio-visual pop
	if is_instance_valid(shield_spawn_sfx):
		shield_spawn_sfx.pitch_scale = 1.35
		shield_spawn_sfx.play()
	if steam_particles:
		steam_particles.global_position = sun.global_position
		steam_particles.restart()
	
	var positions = [-22.0, 0.0, 22.0]
	positions.shuffle()
	sun_mirage_target = positions[0]
	
	for i in range(2):
		var m_sun = Node3D.new()
		m_sun.position = sun.position
		m_sun.scale = Vector3.ZERO
		add_child(m_sun)
		
		# Snappy elastic pop-in tween
		var p_tw = create_tween()
		p_tw.tween_property(m_sun, "scale", Vector3.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		
		var m_model = load("res://assets/models/sun_lowpoly.glb").instantiate()
		m_model.scale = Vector3(0.32, 0.32, 0.32)
		m_sun.add_child(m_model)
		
		var m_mesh = null
		for child in m_model.get_children():
			if child is MeshInstance3D:
				m_mesh = child
				break
				
		if m_mesh:
			var m_mat = StandardMaterial3D.new()
			m_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m_mat.albedo_color = Color(1.0, 0.9, 0.7, 0.85) # Much closer to the real sun, higher opacity
			m_mat.emission_enabled = true
			m_mat.emission = Color(1.0, 0.65, 0.15)
			m_mat.emission_energy_multiplier = 1.6
			m_mesh.set_surface_override_material(0, m_mat)
			
		var m_face = Sprite3D.new()
		var m_has_driver: bool = (solar_convergence_mgr != null and solar_convergence_mgr.is_driver_active())
		var m_expr: String = "angry"
		if m_has_driver:
			m_expr = "driver_fury" if phase2_triggered else "driver_smirk"
			var driver_scene = load("res://assets/models/solar_driver.glb")
			if driver_scene:
				var m_drv = driver_scene.instantiate() as Node3D
				m_drv.position = Vector3(0.0, -3.85, 0.0)
				m_drv.rotation.x = deg_to_rad(14.0)
				m_sun.add_child(m_drv)
		m_face.texture = face_textures.get(m_expr) if face_textures.has(m_expr) else face_textures.get("angry")
		m_face.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		m_face.pixel_size = 0.08
		m_face.position = Vector3(0, 0, 3.4)
		m_face.no_depth_test = true
		m_face.modulate = Color(1.0, 1.0, 1.0, 0.8) # Slightly faded face
		m_sun.add_child(m_face)
			
		active_mirages.append({"node": m_sun, "offset_target": positions[i + 1], "current_offset": 0.0})

func _end_mirage() -> void:
	if hud and hud.has_method("update_mirage_hp"):
		hud.update_mirage_hp(0, 100)
	for m in active_mirages:
		var node = m["node"] as Node3D
		if is_instance_valid(node):
			var tw = create_tween()
			var m_mesh = null
			if node.get_child_count() > 0:
				for c in node.get_child(0).get_children():
					if c is MeshInstance3D:
						m_mesh = c
						break
			if m_mesh:
				var m_mat = m_mesh.get_surface_override_material(0)
				if m_mat:
					tw.tween_property(m_mat, "albedo_color:a", 0.0, 0.4)
			tw.parallel().tween_property(node, "scale", Vector3.ZERO, 0.3)
			tw.tween_callback(node.queue_free)
	active_mirages.clear()
	sun_mirage_target = 0.0

func _on_game_paused() -> void:
	if game_over: return
	_stop_vibrate()
	timer_running = false
	shoot_loop_sfx.stream_paused = true

func _on_game_resumed() -> void:
	if game_over or is_title_screen: return
	timer_running = true
	shoot_loop_sfx.stream_paused = false

# ─────────────────────────────────────────────────────────────────────────────
# Weather System
# ─────────────────────────────────────────────────────────────────────────────
func _reset_weather() -> void:
	_end_weather_event()
	var wave_len = GameState.LEVEL_CONFIG[GameState.level].timer if not GameState.is_survival_mode else 60.0
	weather_timer = randf_range(wave_len * 0.4, wave_len * 0.8)

func _start_weather_event(force_type: String = "") -> void:
	if active_weather != "none": return
	
	var chosen_type = ""
	
	if force_type != "":
		chosen_type = force_type
	else:
		var weights = GameState.LEVEL_CONFIG[GameState.level].get("weather_weights", {"none": 50, "rain": 50, "eclipse": 0})
		
		# Survival Mode dynamic scaling
		if GameState.is_survival_mode:
			var minutes_survived = GameState.survival_time / 60.0
			weights = weights.duplicate()
			weights["eclipse"] = min(90, weights["eclipse"] + int(minutes_survived * 5))
			weights["none"] = max(25, weights["none"] - int(minutes_survived * 4))
			if GameState.current_wave >= 45:
				weights["coronal_eclipse"] = min(80, 40 + int(minutes_survived * 3))
			
		var total_weight = 0
		for k in weights.keys():
			total_weight += int(weights[k])
		if total_weight <= 0:
			return # Failsafe
			
		var roll = randi() % total_weight
		var cumulative = 0
		for k in weights.keys():
			cumulative += int(weights[k])
			if roll < cumulative:
				chosen_type = k
				break

	if chosen_type == "none" or chosen_type == "":
		return

	var is_kr = GameState.language == "KR"
	
	if chosen_type == "rain":
		active_weather = "rain"
		weather_duration = 10.0
		hud.update_weather_icon("rain")
		weather_rain_particles.emitting = true
		if is_kr:
			hud.show_toast("기상 이변", "폭우! 물이 무한입니다.", "res://assets/ui/icons/minimap_icon_exclamation_white.png", Color(0.4, 0.8, 1.0))
		else:
			hud.show_toast("Weather Event", "Rainstorm! Water is endless.", "res://assets/ui/icons/minimap_icon_exclamation_white.png", Color(0.4, 0.8, 1.0))
	elif chosen_type == "coronal_eclipse":
		active_weather = "coronal_eclipse"
		weather_duration = 12.0
		sunspot_illumination_timer = 0.0
		hud.update_weather_icon("coronal_eclipse")
		if is_kr:
			hud.show_toast("기상 이변", "코로나 일식! 흑점 은폐 & 플레어 폭주! (조명 시 취약)", "res://assets/ui/icons_weather/eclipse-flare.svg", Color(0.95, 0.35, 1.0))
		else:
			hud.show_toast("Weather Event", "Coronal Eclipse! Weakpoint cloaked, heat rising. (+50% dmg when lit)", "res://assets/ui/icons_weather/eclipse-flare.svg", Color(0.95, 0.35, 1.0))
	else:
		active_weather = "eclipse"
		weather_duration = 10.0
		hud.update_weather_icon("eclipse")
		if is_kr:
			hud.show_toast("기상 이변", "개기일식! 한랭 정지 — 태양이 서서히 냉각됩니다.", "res://assets/ui/achievements/eclipse.png", Color(0.70, 0.88, 1.0))
		else:
			hud.show_toast("Weather Event", "Solar Eclipse! Cold Stasis — Sun passively cools.", "res://assets/ui/achievements/eclipse.png", Color(0.70, 0.88, 1.0))
	
	_update_sky(false)

func _end_weather_event() -> void:
	if active_weather == "none": return
	
	if active_weather == "rain":
		weather_rain_particles.emitting = false
	elif active_weather == "eclipse" or active_weather == "coronal_eclipse":
		GameState.unlock_achievement("shadow_walker")
		sunspot_illumination_timer = 0.0
		if is_instance_valid(sunspot_node):
			sunspot_node.visible = true
			var s_mat = sunspot_node.material_override as StandardMaterial3D
			if s_mat: s_mat.emission_energy_multiplier = 5.0
			var sl = sunspot_node.get_node_or_null("OmniLight3D")
			if sl: sl.light_energy = 5.0
		
	active_weather = "none"
	hud.update_weather_icon("none")
	if hud and hud.has_method("update_eclipse_timer"):
		hud.update_eclipse_timer(0.0)
	_update_sky(false)

func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_dev_mode and event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_B:
				if is_thermal_barrier_active:
					_end_thermal_barrier(false)
				else:
					_trigger_thermal_barrier()
			KEY_V:
				_trigger_flare_barrage()
			KEY_R:
				_end_weather_event()
				_start_weather_event("rain")
			KEY_E:
				_end_weather_event()
				_start_weather_event("eclipse")
			KEY_A:
				# Cheat: Unlock a random locked achievement to test the UI!
				var locked = []
				for id in GameState.ACHIEVEMENTS.keys():
					if not id in GameState.unlocked_achievements:
						locked.append(id)
				if locked.size() > 0:
					GameState.unlock_achievement(locked.pick_random())
				else:
					if hud:
						hud.show_toast("All Unlocked!", "Reset settings.cfg to test again.", "res://assets/ui/icons/padlock-open.svg", Color(1.0, 0.85, 0.2))

			KEY_W:
				if level_timer > 0.0:
					level_timer = 0.1 # Skip wave
			KEY_D:
				toggle_solar_drones()

func _setup_post_process() -> void:
	var post_process_layer = CanvasLayer.new()
	post_process_layer.name = "PostProcessLayer"
	post_process_layer.layer = 0 # Ensures it renders below the HUD (layer 10)
	
	var color_rect = ColorRect.new()
	color_rect.name = "PostProcessRect"
	color_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	post_process_mat = ShaderMaterial.new()
	post_process_mat.shader = load("res://assets/shaders/retro_postprocess.gdshader")
	color_rect.material = post_process_mat
	
	post_process_layer.add_child(color_rect)
	add_child(post_process_layer)
	
	_update_post_process_settings()

func _update_post_process_settings() -> void:
	if post_process_mat:
		post_process_mat.set_shader_parameter("reduce_motion", GameState.reduce_motion)
		post_process_mat.set_shader_parameter("color_reduction_enabled", GameState.filter_color_depth)
		post_process_mat.set_shader_parameter("dither_enabled", GameState.filter_dithering)
		post_process_mat.set_shader_parameter("ps1_shading_enabled", GameState.filter_ps1)
		post_process_mat.set_shader_parameter("heatwave_1984_enabled", GameState.filter_heatwave)
		if not is_celestial_awakened:
			post_process_mat.set_shader_parameter("celestial_mix", 0.0)
			if celestial_shockwave_tween == null or not celestial_shockwave_tween.is_valid():
				post_process_mat.set_shader_parameter("celestial_shockwave", 0.0)
				post_process_mat.set_shader_parameter("celestial_shockwave_intensity", 0.0)

# ─── Solar Heat Surge & Multi-Layered Shockwave Animation (Wave 25+) ──────────
func _start_heat_surge_warning() -> void:
	if is_heat_surge_warning or defeat_triggered or game_over or not timer_running:
		return
	is_heat_surge_warning = true
	heat_surge_warning_timer = 1.2
	if hud and hud.has_method("show_thermal_surge_warning"):
		hud.show_thermal_surge_warning()
	if sizzle_sfx and not sizzle_sfx.playing:
		sizzle_sfx.play()

func _disrupt_heat_surge(by_source: String) -> void:
	if not is_heat_surge_warning:
		return
	is_heat_surge_warning = false
	heat_suppression_timer = 0.0
	heat_surge_cooldown = 14.0
	
	# Freeze and thermally stun Sun for 3.5s
	is_sun_frozen = true
	sun_freeze_timer = 3.5
	
	# Tactical Score Bonus
	GameState.add_score(1500)
	
	# Feedback: SFX, camera jolt & haptics
	if ice_hit_sfx:
		ice_hit_sfx.play()
	shake(0.5, 0.2)
	_vibrate(0.5, 0.5, 0.2)
	
	# Cryogenic Azure Torus Disruption Ring
	_spawn_3d_thermal_shockwave_ring(sun.global_position, Color(0.2, 0.85, 1.0, 0.95), 0.52, 0.0)
	
	# HUD Toast Banner
	if hud and hud.has_method("show_thermal_surge_disrupted"):
		hud.show_thermal_surge_disrupted()

func _trigger_solar_heat_surge() -> void:
	if defeat_triggered or game_over:
		return
	
	# 1. Solar Heat Recovery (+25% of current max temp capacity)
	var surge_recovery = current_max_temp * 0.25
	temperature = min(current_max_temp, temperature + surge_recovery)
	heat_changed.emit(temperature, current_max_temp)
	heat_suppression_timer = 0.0
	heat_surge_cooldown = 18.0
	
	# 2. Camera Rumble & Heavy Controller Haptics
	shake(0.65, 0.35)
	_vibrate(0.7, 0.7, 0.35)
	
	# 3. Dynamic Sound FX: Bass Boom + Solar Roar
	if flare_impact_sfx:
		var orig_pitch = flare_impact_sfx.pitch_scale
		flare_impact_sfx.pitch_scale = 0.32
		flare_impact_sfx.play()
		get_tree().create_timer(0.4).timeout.connect(func():
			if is_instance_valid(flare_impact_sfx):
				flare_impact_sfx.pitch_scale = orig_pitch
		)
	if sizzle_sfx and not sizzle_sfx.playing:
		sizzle_sfx.play()
		
	# 4. Cinematic Retro Post-Process Radial Lens Distortion Ripple
	if not GameState.reduce_motion and post_process_mat:
		if celestial_shockwave_tween and celestial_shockwave_tween.is_valid():
			celestial_shockwave_tween.kill()
		post_process_mat.set_shader_parameter("celestial_shockwave", 0.0)
		post_process_mat.set_shader_parameter("celestial_shockwave_intensity", 1.25)
		celestial_shockwave_tween = create_tween().set_parallel(true)
		celestial_shockwave_tween.tween_method(func(v: float): post_process_mat.set_shader_parameter("celestial_shockwave", v), 0.0, 1.5, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		celestial_shockwave_tween.tween_method(func(v: float): post_process_mat.set_shader_parameter("celestial_shockwave_intensity", v), 1.25, 0.0, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		celestial_shockwave_tween.chain().tween_callback(func():
			if post_process_mat:
				post_process_mat.set_shader_parameter("celestial_shockwave", 0.0)
				post_process_mat.set_shader_parameter("celestial_shockwave_intensity", 0.0)
		)
	
	# 5. Dual Concentric 3D Expanding Torus Rings in World Space
	# Primary incandescent solar ring
	_spawn_3d_thermal_shockwave_ring(sun.global_position, Color(1.0, 0.45, 0.05, 0.95), 0.68, 0.0)
	# Secondary white-hot plasma wavefront (slightly delayed)
	_spawn_3d_thermal_shockwave_ring(sun.global_position, Color(1.0, 0.90, 0.50, 0.85), 0.60, 0.06)
	
	# 6. Screen Flash Overlay on HUD
	if hud:
		var flash = ColorRect.new()
		flash.color = Color(1.0, 0.45, 0.1, 0.35)
		flash.anchor_right = 1.0
		flash.anchor_bottom = 1.0
		flash.z_index = 140
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(flash)
		var ftw = create_tween()
		ftw.tween_property(flash, "modulate:a", 0.0, 0.35)
		ftw.tween_callback(flash.queue_free)
	
	# 7. Player Water Tank Vapor Evaporation (-10% water)
	water_tank = max(0.0, water_tank - 10.0)
	water_changed.emit(water_tank, MAX_WATER)
	if steam_particles:
		steam_particles.global_position = gun.global_position if is_instance_valid(gun) else Vector3(0, -0.5, 3.0)
		steam_particles.restart()
		
	# 8. 3-Way Ejected Solar Flares
	_spawn_heat_surge_flares()

func _spawn_3d_thermal_shockwave_ring(origin_pos: Vector3, ring_color: Color, duration: float, delay: float = 0.0) -> void:
	var ring_mesh_inst = MeshInstance3D.new()
	var torus = TorusMesh.new()
	torus.inner_radius = 0.88
	torus.outer_radius = 1.0
	torus.rings = 32
	torus.ring_segments = 16
	ring_mesh_inst.mesh = torus
	
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = ring_color
	mat.emission_enabled = true
	mat.emission = Color(ring_color.r, ring_color.g, ring_color.b)
	mat.emission_energy_multiplier = 3.5
	ring_mesh_inst.material_override = mat
	
	add_child(ring_mesh_inst)
	ring_mesh_inst.global_position = origin_pos
	
	# Orient ring so its circle plane faces the camera
	if camera and is_instance_valid(camera):
		ring_mesh_inst.look_at(camera.global_position, Vector3.UP)
		ring_mesh_inst.rotate_object_local(Vector3(1, 0, 0), PI / 2.0)
	
	ring_mesh_inst.scale = Vector3(0.4, 0.4, 0.4)
	ring_mesh_inst.visible = delay <= 0.0
	
	var tw = create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)
		tw.tween_callback(func():
			if is_instance_valid(ring_mesh_inst):
				ring_mesh_inst.visible = true
		)
	
	tw.set_parallel(true)
	tw.tween_property(ring_mesh_inst, "scale", Vector3(15.0, 15.0, 15.0), duration).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(mat, "emission_energy_multiplier", 0.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(ring_mesh_inst.queue_free)

func _spawn_heat_surge_flares() -> void:
	var spread_targets = [
		Vector3(-6.5, -1.0, 3.0),
		Vector3(0.0, -1.0, 3.5),
		Vector3(6.5, -1.0, 3.0)
	]
	for target in spread_targets:
		_create_flare_node(target, randf_range(3.2, 3.8))
	if sizzle_sfx and not sizzle_sfx.playing:
		sizzle_sfx.play()
