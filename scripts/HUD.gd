extends CanvasLayer

signal sensitivity_changed(value: float)
signal reduce_motion_changed(enabled: bool)
signal filter_color_depth_changed(enabled: bool)
signal filter_dithering_changed(enabled: bool)
signal filter_ps1_changed(enabled: bool)
signal filter_heatwave_changed(enabled: bool)
signal weapon_changed(weapon_id: String)
signal gold_skin_toggled(enabled: bool)


@onready var weapon_wheel = $HUD/WeaponWheel
@onready var heat_bar = $HUD/SunHeatBar/BarContainer/HeatBar
@onready var mirage_bar = $HUD/SunHeatBar/BarContainer/MirageBar
@onready var heat_label = $HUD/SunHeatBar/Label
var heat_val_label: Label = null
@onready var tutorial_prompt = $HUD/TutorialPrompt
@onready var tutorial_aim_label = $HUD/TutorialPrompt/VBoxContainer/AimLabel
@onready var tutorial_shoot_label = $HUD/TutorialPrompt/VBoxContainer/ShootLabel
@onready var water_bar_container = $HUD/resource_container/water_row
@onready var water_plate = $HUD/resource_container/water_row/IconPlate
@onready var water_bar = $HUD/resource_container/water_row/WaterBar
@onready var water_icon = $HUD/resource_container/water_row/IconPlate/Icon
var water_label: Label = null

@onready var ice_row = $HUD/resource_container/ice_row
@onready var ice_plate = $HUD/resource_container/ice_row/IconPlate
@onready var ice_icon = $HUD/resource_container/ice_row/IconPlate/Icon
@onready var ice_bar_container = $HUD/resource_container/ice_row/IceBarContainer
@onready var ice_bar = $HUD/resource_container/ice_row/IceBarContainer/IceBar
@onready var ice_notch_overlay = $HUD/resource_container/ice_row/IceBarContainer/IceBar/NotchOverlay
@onready var ice_count_label = $HUD/resource_container/ice_row/IceBarContainer/IceBar/CountLabel
var ice_label: Label = null

@onready var catastrom_row = $HUD/resource_container/catastrom_row
@onready var catastrom_plate = $HUD/resource_container/catastrom_row/IconPlate
@onready var catastrom_icon = $HUD/resource_container/catastrom_row/IconPlate/Icon
@onready var catastrom_bar = $HUD/resource_container/catastrom_row/CatastromBar
@onready var ready_label = $HUD/resource_container/catastrom_row/CatastromBar/ReadyLabel
var catastrom_label: Label = null
var _prev_weapon_id_for_meter: String = ""
const METER_CELESTIAL_TEX = preload("res://assets/ui/hud_elements/meter_celestial.svg")
const METER_CATASTROM_TEX = preload("res://assets/ui/hud_elements/meter_catastrom.svg")
const METER_READY_AURA_TEX = preload("res://assets/ui/vfx/meter_ready_sheet.png")
const HIT_BURST_TEX = preload("res://assets/ui/vfx/hit_burst_sheet.png")
const ALERT_SWEEP_TEX = preload("res://assets/ui/vfx/alert_sweep_sheet.png")
const GUST_RIPPLE_TEX = preload("res://assets/ui/vfx/gust_ripple_sheet.png")
const DRONE_SHATTER_TEX = preload("res://assets/ui/vfx/drone_shatter_sheet.png")
const CARD_GLINT_TEX = preload("res://assets/ui/vfx/card_glint_sheet.png")
const TOAST_BURST_TEX = preload("res://assets/ui/vfx/toast_burst_sheet.png")
const WEATHER_SUN_TEX = preload("res://assets/ui/icons/sun.svg")
const WEATHER_RAIN_TEX = preload("res://assets/ui/icons/minimap_icon_exclamation_white.png")
const WEATHER_ECLIPSE_TEX = preload("res://assets/ui/achievements/eclipse.png")
const WEATHER_CORONAL_TEX = preload("res://assets/ui/icons_weather/eclipse-flare.svg")
const BOSS_SHIELD_ICON_TEX = preload("res://assets/ui/icons/icon_shield_drone.svg")
const BOSS_HARMONIC_ICON_TEX = preload("res://assets/ui/icons/icon_harmonic_tether.svg")
const BOSS_DRONE_PIP_TEX = preload("res://assets/ui/icons/icon_drone_pip.svg")
const SFX_PERK_HOVER = preload("res://assets/audio/sfx/perk_hover.wav")
var _shared_add_mat: CanvasItemMaterial = null
var _gust_ripple_sprite: Sprite2D = null
var _gust_ripple_tween: Tween = null
var _catastrom_ready_aura: Sprite2D = null
var _ice_ready_aura: Sprite2D = null
var _meter_aura_time: float = 0.0
var _ice_is_full: bool = false
var _hit_burst_sprite: Sprite2D = null
var _hit_burst_tween: Tween = null
@onready var grab_icon = $HUD/GrabIcon

@onready var toast_container = $HUD/ToastContainer
var last_toast_exit_time: float = 0.0
var achievement_toast_container: Control
var buff_toast_container: Control
@onready var crosshair = $HUD/Crosshair
@onready var win_screen = $HUD/WinScreen
var transition_overlay: ColorRect
@onready var level_label = $HUD/LevelLabel
@onready var win_title_lbl = $HUD/WinScreen/VBoxContainer/Title
@onready var win_level_lbl = $HUD/WinScreen/VBoxContainer/LevelLbl
@onready var win_loading_lbl = $HUD/WinScreen/VBoxContainer/LoadingLbl

@onready var end_screen            = $HUD/EndScreen
@onready var end_title_lbl         = $HUD/EndScreen/CenterContainer/VBoxContainer/Title
@onready var end_subtitle_lbl      = $HUD/EndScreen/CenterContainer/VBoxContainer/Subtitle
@onready var end_diamond_lbl       = $HUD/EndScreen/CenterContainer/VBoxContainer/DividerHBox/DiamondLbl
@onready var end_unlock_lbl        = $HUD/EndScreen/CenterContainer/VBoxContainer/UnlockPrompt
@onready var end_level_name_lbl    = $HUD/EndScreen/CenterContainer/VBoxContainer/StatsContainer/Row1/HBoxContainer/LevelNameLbl
@onready var end_level_val_lbl     = $HUD/EndScreen/CenterContainer/VBoxContainer/StatsContainer/Row1/HBoxContainer/LevelValLbl
@onready var end_time_name_lbl     = $HUD/EndScreen/CenterContainer/VBoxContainer/StatsContainer/Row2/HBoxContainer/TimeNameLbl
@onready var end_time_val_lbl      = $HUD/EndScreen/CenterContainer/VBoxContainer/StatsContainer/Row2/HBoxContainer/TimeValLbl
@onready var end_score_name_lbl    = $HUD/EndScreen/CenterContainer/VBoxContainer/StatsContainer/Row3/HBoxContainer/ScoreNameLbl
@onready var end_score_val_lbl     = $HUD/EndScreen/CenterContainer/VBoxContainer/StatsContainer/Row3/HBoxContainer/ScoreValLbl
@onready var end_play_again_btn    = $HUD/EndScreen/CenterContainer/VBoxContainer/ButtonContainer/PlayAgainBtn
@onready var end_menu_btn          = $HUD/EndScreen/CenterContainer/VBoxContainer/ButtonContainer/MenuBtn

@onready var timer_label       = $HUD/TopRightInfo/TimerLabel
@onready var weather_icon_container = $HUD/WeatherIconContainer
@onready var weather_icon       = $HUD/WeatherIconContainer/Icon
@onready var score_label       = $HUD/TopRightInfo/ScoreLabel
@onready var combo_label       = $HUD/ComboLabel
var callout_label: Label
var active_perks_hud: HFlowContainer
var _ignore_focus_out_until: int = 0
var last_callout_tier: int = 0
var wind_container: PanelContainer = null
var wind_direction_box: PanelContainer = null
var wind_direction_label: Label = null
var wind_label: Label = null
var wind_kicker_label: Label = null
var wind_divider: Panel = null
var weather_well: PanelContainer = null
var wind_pips: Array[Panel] = []
var _last_wind_active: bool = false
var _current_knots: float = 0.0
var _current_wind_direction: float = 0.0
var _current_wind_is_active: bool = false
@onready var phase2_label      = $HUD/Phase2Label
@onready var lose_screen       = $HUD/LoseScreen
@onready var lose_title_lbl    = $HUD/LoseScreen/VBoxContainer/Title
@onready var lose_title2_lbl   = $HUD/LoseScreen/VBoxContainer/Title2
@onready var lose_subtitle_lbl = $HUD/LoseScreen/VBoxContainer/Subtitle
@onready var lose_level_lbl    = $HUD/LoseScreen/VBoxContainer/LevelLbl
@onready var lose_wave_time_lbl= $HUD/LoseScreen/VBoxContainer/WaveTimeLbl
@onready var retry_btn         = $HUD/LoseScreen/VBoxContainer/HBoxContainer/RetryBtn
@onready var menu_btn          = $HUD/LoseScreen/VBoxContainer/HBoxContainer/MenuBtn

var is_overtime: bool = false
var overtime_tween: Tween = null
var was_bankruptcy_defeat: bool = false

# ── Boss Encounter Drone & Shield Telemetry HUD (Wave 30+) ───────────────────
var boss_telemetry_plate: PanelContainer = null
var boss_shield_plate: PanelContainer = null
var boss_shield_icon: TextureRect = null
var boss_shield_kicker: Label = null
var boss_shield_label: Label = null
var boss_pips_container: HBoxContainer = null
var boss_harmonic_box: HBoxContainer = null
var boss_harmonic_plate: PanelContainer = null
var boss_harmonic_icon: TextureRect = null
var boss_harmonic_kicker: Label = null
var boss_harmonic_label: Label = null
var boss_accent_bar: ColorRect = null
var boss_pip_wells: Array[PanelContainer] = []
var boss_pips: Array[TextureRect] = []
var boss_total_drones: int = 0
var boss_active_drones: int = 0
var boss_has_harmonic: bool = false
var boss_active_tethers: int = 0
var boss_telemetry_tween: Tween = null
@onready var pause_screen       = $HUD/pause_screen
@onready var pause_title        = $HUD/pause_screen/ColorRect/CenterContainer/VBoxContainer/TitleRow/Title
@onready var pause_resume_btn   = $HUD/pause_screen/ColorRect/CenterContainer/VBoxContainer/ResumeBtn
@onready var settings_btn       = $HUD/pause_screen/ColorRect/CenterContainer/VBoxContainer/SettingsBtn
@onready var filters_btn        = $HUD/pause_screen/ColorRect/CenterContainer/VBoxContainer/FiltersBtn
@onready var credits_btn        = $HUD/pause_screen/ColorRect/CenterContainer/VBoxContainer/CreditsBtn
@onready var controller_btn     = $HUD/pause_screen/ColorRect/CenterContainer/VBoxContainer/ControllerBtn
@onready var pause_menu_btn     = $HUD/pause_screen/ColorRect/CenterContainer/VBoxContainer/MainMenuBtn
@onready var esc_hint_label     = $HUD/esc_hint_label

var achievements_btn: Button
var buffs_btn: Button
var achievements_prompt: Label = null
var buffs_prompt: Label = null

@onready var keyboard_row = $HUD/ControllerScreen/CenterContainer/VBoxContainer/KeyboardRow
@onready var xbox_row = $HUD/ControllerScreen/CenterContainer/VBoxContainer/XboxRow

@onready var settings_screen   = $HUD/SettingsScreen
@onready var settings_bg       = $HUD/SettingsScreen/BG
@onready var settings_title    = $HUD/SettingsScreen/CenterContainer/VBoxContainer/TitleRow/Title
@onready var settings_prompt   = $HUD/SettingsScreen/CenterContainer/VBoxContainer/ClosePrompt
@onready var bgm_slider        = $HUD/SettingsScreen/CenterContainer/VBoxContainer/RowBGM/Slider
@onready var bgm_val_lbl       = $HUD/SettingsScreen/CenterContainer/VBoxContainer/RowBGM/ValLabel
@onready var sfx_slider        = $HUD/SettingsScreen/CenterContainer/VBoxContainer/RowSFX/Slider
@onready var sfx_val_lbl       = $HUD/SettingsScreen/CenterContainer/VBoxContainer/RowSFX/ValLabel
@onready var sens_slider       = $HUD/SettingsScreen/CenterContainer/VBoxContainer/RowSens/Slider
@onready var sens_val_lbl      = $HUD/SettingsScreen/CenterContainer/VBoxContainer/RowSens/ValLabel
@onready var motion_check      = $HUD/SettingsScreen/CenterContainer/VBoxContainer/RowMotion/Check
@onready var vibration_check   = $HUD/SettingsScreen/CenterContainer/VBoxContainer/RowVibration/Check
@onready var fullscreen_check  = $HUD/SettingsScreen/CenterContainer/VBoxContainer/RowFullscreen/Check
@onready var row_gold_skin     = $HUD/SettingsScreen/CenterContainer/VBoxContainer/RowGoldSkin
@onready var gold_skin_check   = $HUD/SettingsScreen/CenterContainer/VBoxContainer/RowGoldSkin/Check
@onready var settings_back_btn = $HUD/SettingsScreen/CenterContainer/VBoxContainer/BackBtn
var settings_cat_audio_lbl: Label = null
var settings_cat_gameplay_lbl: Label = null
var settings_cat_display_lbl: Label = null
var settings_cat_system_lbl: Label = null

var abandon_modal: Control = null
var abandon_yes_btn: Button = null
var abandon_no_btn: Button = null
var abandon_message_lbl: Label = null

@onready var filters_screen    = $HUD/FiltersScreen
@onready var filters_bg        = $HUD/FiltersScreen/BG
@onready var filters_title     = $HUD/FiltersScreen/CenterContainer/VBoxContainer/TitleRow/Title
@onready var filters_prompt    = $HUD/FiltersScreen/CenterContainer/VBoxContainer/ClosePrompt
@onready var color_depth_check = $HUD/FiltersScreen/CenterContainer/VBoxContainer/RowColorDepth/Check
@onready var dithering_check   = $HUD/FiltersScreen/CenterContainer/VBoxContainer/RowDithering/Check
@onready var ps1_check         = $HUD/FiltersScreen/CenterContainer/VBoxContainer/RowPS1/Check
@onready var heatwave_check    = $HUD/FiltersScreen/CenterContainer/VBoxContainer/RowHeatwave/Check
@onready var filters_back_btn  = $HUD/FiltersScreen/CenterContainer/VBoxContainer/BackBtn

@onready var controller_screen   = $HUD/ControllerScreen
@onready var controller_title    = $HUD/ControllerScreen/CenterContainer/VBoxContainer/TitleRow/Title
@onready var controller_prompt   = $HUD/ControllerScreen/CenterContainer/VBoxContainer/ClosePrompt
@onready var controller_back_btn = $HUD/ControllerScreen/CenterContainer/VBoxContainer/BackBtn

var kenney_font: Font
var galmuri_font: Font
var inter_font: Font
var lang_btn_en: Button
var lang_btn_kr: Button

@onready var credits_screen   = $HUD/CreditsScreen
@onready var credits_bg       = $HUD/CreditsScreen/BG
@onready var credits_title    = $HUD/CreditsScreen/CenterContainer/VBoxContainer/TitleRow/Title
@onready var credits_prompt   = $HUD/CreditsScreen/CenterContainer/VBoxContainer/ClosePrompt
@onready var credits_vbox     = $HUD/CreditsScreen/CenterContainer/VBoxContainer
@onready var credits_back_btn = $HUD/CreditsScreen/CenterContainer/VBoxContainer/BackBtn

var achievements_screen: Control
var achievement_list: VBoxContainer

var buffs_screen: Control
var buffs_list: VBoxContainer

signal game_paused
signal game_resumed
var opened_from_pause: bool = false

var water_tween: Tween
var hit_tween: Tween
var heat_tween: Tween
var weather_timer_lbl: Label

# Weapon HUD
var hud_weapon_panel: PanelContainer = null
var hud_weapon_crosshair: WeaponCrosshairIcon
var hud_weapon_bg: ColorRect
var hud_weapon_name_label: Label
var celestial_weapon_plate_tween: Tween = null

# Celestial Awakening Energy Aura State
var celestial_vignette: ColorRect = null
var celestial_vignette_tween: Tween = null
var is_celestial_active: bool = false
var celestial_time_left: float = 0.0
var celestial_max_time: float = 15.0

var reduce_motion: bool = false
var vibration_enabled: bool = true
var cursor_screen_pos: Vector2 = Vector2.ZERO  # Tracks virtual mouse for captured mode
var target_heat: float = 100.0
var _last_displayed_temp: int = -1
var target_mirage_hp: float = 100.0
var target_water: float = 100.0

var ui_tick_player: AudioStreamPlayer = null

var display_score: int = 0
var score_tween: Tween

var credits_scroll_acc: float = 0.0


var _weather_pulse_tween: Tween

var drafting_screen = null

func show_drafting_screen() -> void:
	_finish_timer_intro_immediately()
	if not drafting_screen:
		drafting_screen = load("res://scripts/DraftingScreen.gd").new()
		drafting_screen.name = "DraftingScreen"
		drafting_screen.z_index = 50
		$HUD.add_child(drafting_screen)
		# Keep transition overlay on top for fade-to-black during cinematic
		if transition_overlay:
			$HUD.move_child(transition_overlay, -1)
	else:
		drafting_screen.z_index = 50
	drafting_screen.show_draft()

func update_active_perks_hud() -> void:
	_ignore_focus_out_until = Time.get_ticks_msec() + 500
	if not active_perks_hud: return
	
	for c in active_perks_hud.get_children():
		c.queue_free()
		
	var counts = {}
	for p in GameState.active_wave_perks:
		counts[p] = counts.get(p, 0) + 1
		
	for p in counts.keys():
		var p_cfg = GameState.WAVE_PERKS.get(p)
		if not p_cfg: continue
		
		var panel = Panel.new()
		panel.custom_minimum_size = Vector2(32, 32)
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0, 0, 0, 0.4)
		style.corner_radius_top_left = 4
		style.corner_radius_top_right = 4
		style.corner_radius_bottom_left = 4
		style.corner_radius_bottom_right = 4
		style.border_width_left = 1
		style.border_width_right = 1
		style.border_width_top = 1
		style.border_width_bottom = 1
		style.border_color = Color(1, 0.85, 0.2, 0.6)
		panel.add_theme_stylebox_override("panel", style)
		
		var icon = TextureRect.new()
		icon.texture = load(p_cfg.icon)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		icon.offset_left = 4
		icon.offset_top = 4
		icon.offset_right = -4
		icon.offset_bottom = -4
		panel.add_child(icon)
		
		if counts[p] > 1:
			var badge = Label.new()
			badge.text = "x" + str(counts[p])
			var ls = LabelSettings.new()
			ls.font = load("res://assets/fonts/Galmuri11.ttf") if GameState.language == "KR" else load("res://assets/ui/fonts/Fonts/Kenney Future.ttf")
			ls.font_size = 12
			ls.font_color = Color(1.0, 0.9, 0.3)
			ls.outline_size = 4
			ls.outline_color = Color.BLACK
			badge.label_settings = ls
			badge.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			# Small offset to push it slightly outside the box for standard pop
			badge.offset_left = -24
			badge.offset_top = -14
			badge.offset_right = 4
			badge.offset_bottom = 4
			badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			badge.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			panel.add_child(badge)
			
		active_perks_hud.add_child(panel)

func update_weather_icon(weather_type: String) -> void:
	if not weather_icon_container or not weather_icon: return
	
	weather_icon_container.visible = true
	
	if weather_type == "none":
		weather_icon.texture = WEATHER_SUN_TEX
		weather_icon.modulate = Color(1.0, 0.85, 0.25, 1.0)
		if _weather_pulse_tween:
			_weather_pulse_tween.kill()
		if weather_icon:
			weather_icon.scale = Vector2.ONE
		else:
			weather_icon_container.scale = Vector2.ONE
		return
		
	if weather_type == "rain":
		weather_icon.texture = WEATHER_RAIN_TEX
		weather_icon.modulate = Color(0.4, 0.85, 1.0, 1.0)
		_play_gust_ripple(Color(0.4, 0.85, 1.0, 1.0), false)
	elif weather_type == "eclipse":
		weather_icon.texture = WEATHER_ECLIPSE_TEX
		weather_icon.modulate = Color(0.85, 0.95, 1.0, 1.0)
		_play_gust_ripple(Color(0.85, 0.95, 1.0, 1.0), false)
	elif weather_type == "coronal_eclipse":
		weather_icon.texture = WEATHER_CORONAL_TEX
		weather_icon.modulate = Color(0.95, 0.45, 1.0, 1.0)
		_play_gust_ripple(Color(0.95, 0.35, 1.0, 1.0), true)
		
	if _weather_pulse_tween:
		_weather_pulse_tween.kill()
		
	var target_pulse_node: Control = weather_icon if weather_icon else weather_icon_container
	target_pulse_node.scale = Vector2(1, 1)
	target_pulse_node.pivot_offset = target_pulse_node.size / 2.0
	
	if not reduce_motion:
		_weather_pulse_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_weather_pulse_tween.tween_property(target_pulse_node, "scale", Vector2(1.15, 1.15), 0.6)
		_weather_pulse_tween.tween_property(target_pulse_node, "scale", Vector2(1.0, 1.0), 0.6)

# ── Dynamic Wind Indicator HUD (Aero-Vector Station) ──────────────────────────
func _setup_wind_indicator() -> void:
	if not weather_icon_container: return
	if wind_direction_label: return # Already configured
	
	if not kenney_font:
		kenney_font = load("res://assets/ui/fonts/Fonts/Kenney Future.ttf")
	if not galmuri_font:
		galmuri_font = load("res://assets/fonts/Galmuri11.ttf")
	if not inter_font:
		inter_font = load("res://assets/fonts/Inter-Medium.ttf")
		
	var is_kr = GameState.language == "KR"
	
	# Master Capsule geometry (172x44px retro plate, strictly adhering to design system)
	weather_icon_container.anchors_preset = Control.PRESET_TOP_RIGHT
	weather_icon_container.anchor_left = 1.0
	weather_icon_container.anchor_right = 1.0
	weather_icon_container.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	weather_icon_container.offset_left = -196.0
	weather_icon_container.offset_top = 92.0
	weather_icon_container.offset_right = -24.0
	weather_icon_container.offset_bottom = 136.0
	weather_icon_container.visible = true
	weather_icon_container.pivot_offset = Vector2(86, 22)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.02, 0.06, 0.82)
	style.border_color = Color(1.0, 0.85, 0.2, 0.4)
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	weather_icon_container.add_theme_stylebox_override("panel", style)
	
	wind_container = weather_icon_container
	
	if weather_icon and weather_icon.get_parent() == weather_icon_container:
		weather_icon_container.remove_child(weather_icon)
		
	var aero_hbox = HBoxContainer.new()
	aero_hbox.name = "AeroHBox"
	aero_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aero_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	aero_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	aero_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	aero_hbox.add_theme_constant_override("separation", 6)
	weather_icon_container.add_child(aero_hbox)
	
	# 1. Clean Direction Arrow Label (Direct placement, perfectly centered vector glyph)
	wind_direction_label = Label.new()
	wind_direction_label.name = "DirectionLabel"
	wind_direction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wind_direction_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	wind_direction_label.custom_minimum_size = Vector2(16, 20)
	wind_direction_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wind_direction_label.pivot_offset = Vector2(8, 10)
	wind_direction_label.label_settings = LabelSettings.new()
	wind_direction_label.label_settings.font = inter_font if inter_font else galmuri_font
	wind_direction_label.label_settings.font_size = 14
	wind_direction_label.label_settings.font_color = Color(1.0, 0.85, 0.3, 0.95)
	wind_direction_label.label_settings.outline_size = 2
	wind_direction_label.label_settings.outline_color = Color.BLACK
	wind_direction_label.text = "●"
	aero_hbox.add_child(wind_direction_label)
	
	# 2. Main Wind Data Label
	wind_label = Label.new()
	wind_label.name = "WindLabel"
	wind_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	wind_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wind_label.label_settings = LabelSettings.new()
	wind_label.label_settings.font = galmuri_font if is_kr else kenney_font
	wind_label.label_settings.font_size = 14 if is_kr else 14
	wind_label.label_settings.font_color = Color(1.0, 0.85, 0.3, 0.9)
	wind_label.label_settings.outline_size = 2
	wind_label.label_settings.outline_color = Color.BLACK
	wind_label.text = "바람 없음" if is_kr else "CALM"
	aero_hbox.add_child(wind_label)
	
	# 3. Wind Severity Gauge (3 Tall Pips)
	var wind_pips_container = HBoxContainer.new()
	wind_pips_container.name = "WindPipsContainer"
	wind_pips_container.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wind_pips_container.add_theme_constant_override("separation", 3)
	aero_hbox.add_child(wind_pips_container)
	
	wind_pips.clear()
	for i in range(3):
		var pip = Panel.new()
		pip.name = "Pip%d" % (i + 1)
		pip.custom_minimum_size = Vector2(5, 16)
		var pip_style = StyleBoxFlat.new()
		pip_style.bg_color = Color(0.18, 0.14, 0.24, 0.65)
		pip_style.border_color = Color(0.3, 0.25, 0.35, 0.5)
		pip_style.border_width_left = 1
		pip_style.border_width_right = 1
		pip_style.border_width_top = 1
		pip_style.border_width_bottom = 1
		pip_style.corner_radius_top_left = 2
		pip_style.corner_radius_top_right = 2
		pip_style.corner_radius_bottom_left = 2
		pip_style.corner_radius_bottom_right = 2
		pip.add_theme_stylebox_override("panel", pip_style)
		wind_pips_container.add_child(pip)
		wind_pips.append(pip)
		
	# 4. Vertical Hairline Divider
	wind_divider = Panel.new()
	wind_divider.name = "AeroDivider"
	wind_divider.custom_minimum_size = Vector2(1, 20)
	wind_divider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var div_style = StyleBoxFlat.new()
	div_style.bg_color = Color(1.0, 0.85, 0.2, 0.25)
	wind_divider.add_theme_stylebox_override("panel", div_style)
	aero_hbox.add_child(wind_divider)
	
	# 5. Weather Icon (Direct placement, perfectly centered)
	if weather_icon:
		weather_icon.custom_minimum_size = Vector2(22, 22)
		weather_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		weather_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		weather_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		weather_icon.pivot_offset = Vector2(11, 11)
		aero_hbox.add_child(weather_icon)
		
	if not weather_timer_lbl:
		weather_timer_lbl = Label.new()
		weather_timer_lbl.label_settings = LabelSettings.new()
		weather_timer_lbl.label_settings.font = galmuri_font if is_kr else kenney_font
		weather_timer_lbl.label_settings.font_size = 14
		weather_timer_lbl.label_settings.font_color = Color(1.0, 0.4, 0.4)
		weather_timer_lbl.label_settings.outline_size = 4
		weather_timer_lbl.label_settings.outline_color = Color.BLACK
		weather_timer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		weather_icon_container.get_parent().add_child(weather_timer_lbl)
		weather_timer_lbl.visible = false

func _set_wind_pips(active_count: int, is_gust: bool) -> void:
	for i in range(wind_pips.size()):
		var pip = wind_pips[i]
		var p_style = pip.get_theme_stylebox("panel") as StyleBoxFlat
		if not p_style: continue
		if i < active_count:
			if is_gust:
				p_style.bg_color = Color(0.2, 0.85, 1.0, 1.0)
				p_style.border_color = Color(0.4, 0.95, 1.0, 0.9)
			else:
				p_style.bg_color = Color(1.0, 0.82, 0.18, 1.0)
				p_style.border_color = Color(1.0, 0.9, 0.3, 0.8)
		else:
			p_style.bg_color = Color(0.18, 0.14, 0.24, 0.65)
			p_style.border_color = Color(0.3, 0.25, 0.35, 0.5)

func update_wind_indicator(knots: float, direction: float, is_active: bool) -> void:
	if not weather_icon_container or not wind_label:
		return
		
	_current_knots = knots
	_current_wind_direction = direction
	_current_wind_is_active = is_active
	
	var is_kr = GameState.language == "KR"
	var plate_style = weather_icon_container.get_theme_stylebox("panel") as StyleBoxFlat
	var div_style = wind_divider.get_theme_stylebox("panel") as StyleBoxFlat if wind_divider else null
	
	if knots <= 0.0:
		_last_wind_active = false
		if wind_direction_label:
			wind_direction_label.text = "●"
			wind_direction_label.label_settings.font_color = Color(1.0, 0.85, 0.3, 0.5)
		wind_label.text = "바람 없음" if is_kr else "CALM"
		wind_label.label_settings.font_size = 14 if is_kr else 14
		wind_label.label_settings.font_color = Color(1.0, 0.85, 0.3, 0.6)
		_set_wind_pips(0, false)
		if plate_style:
			plate_style.border_color = Color(1.0, 0.85, 0.2, 0.4)
			plate_style.bg_color = Color(0.03, 0.02, 0.06, 0.82)
		if div_style:
			div_style.bg_color = Color(1.0, 0.85, 0.2, 0.2)
		return
		
	var arrow = "◀" if direction < 0.0 else ("▶" if direction > 0.0 else "●")
	if wind_direction_label:
		wind_direction_label.text = arrow
		
	wind_label.text = "%d KTS" % int(round(knots))
	wind_label.label_settings.font_size = 15 if is_kr else 16
	
	var tier = 1
	if knots >= 36.0:
		tier = 3
	elif knots >= 24.0:
		tier = 2
	_set_wind_pips(tier, is_active)
	
	if is_active:
		if plate_style:
			plate_style.border_color = Color(0.2, 0.85, 1.0, 0.95)
			plate_style.bg_color = Color(0.015, 0.08, 0.14, 0.82)
		if div_style:
			div_style.bg_color = Color(0.2, 0.85, 1.0, 0.4)
		if wind_direction_label:
			wind_direction_label.label_settings.font_color = Color(0.3, 0.95, 1.0, 1.0)
		wind_label.label_settings.font_color = Color(0.3, 0.95, 1.0, 1.0)
		
		# Juice pop on gust initiation
		if not _last_wind_active:
			_last_wind_active = true
			if not reduce_motion:
				weather_icon_container.scale = Vector2(1.12, 1.12)
				var tw = create_tween()
				tw.tween_property(weather_icon_container, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				if wind_direction_label:
					wind_direction_label.scale = Vector2(1.25, 1.25)
					var tw_dir = create_tween()
					tw_dir.tween_property(wind_direction_label, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BOUNCE)
				_play_gust_ripple(Color(0.2, 0.85, 1.0, 1.0), direction < 0.0)
	else:
		_last_wind_active = false
		if plate_style:
			plate_style.border_color = Color(1.0, 0.85, 0.2, 0.4)
			plate_style.bg_color = Color(0.03, 0.02, 0.06, 0.82)
		if div_style:
			div_style.bg_color = Color(1.0, 0.85, 0.2, 0.25)
		if wind_direction_label:
			wind_direction_label.label_settings.font_color = Color(1.0, 0.85, 0.3, 0.95)
		wind_label.label_settings.font_color = Color(1.0, 0.85, 0.3, 0.9)

func update_eclipse_timer(time_left: float) -> void:
	if not weather_timer_lbl: return
	if time_left > 0.0:
		weather_timer_lbl.visible = true
		weather_timer_lbl.text = "%ds" % int(ceil(time_left))
		if weather_icon_container:
			weather_timer_lbl.global_position = Vector2(
				weather_icon_container.global_position.x + weather_icon_container.size.x - 26,
				weather_icon_container.global_position.y + weather_icon_container.size.y + 4
			)
	else:
		weather_timer_lbl.visible = false

func _process(delta: float) -> void:	
	if heat_bar:
		if reduce_motion:
			heat_bar.value = target_heat
		else:
			heat_bar.value = lerp(heat_bar.value, target_heat, 12.0 * delta)
			if abs(heat_bar.value - target_heat) < 0.05:
				heat_bar.value = target_heat
		_update_heat_display(heat_bar.value)
			
	if mirage_bar and mirage_bar.visible:
		if reduce_motion:
			mirage_bar.value = target_mirage_hp
		else:
			mirage_bar.value = lerp(mirage_bar.value, target_mirage_hp, 4.0 * delta)
			
	if water_bar:
		if reduce_motion:
			water_bar.value = target_water
		else:
			water_bar.value = lerp(water_bar.value, target_water, 12.0 * delta)
			
	if catastrom_bar:
		var is_kitsune = (GameState.current_weapon_id == "kitsune")
		var is_kr = (GameState.language == "KR")
		var target_charge: float = 0.0
		var can_show: bool = false
		
		if is_kitsune:
			can_show = true
			if is_celestial_active:
				target_charge = clamp(celestial_time_left / max(0.001, celestial_max_time), 0.0, 1.0)
			else:
				target_charge = clamp(GameState.celestial_charge, 0.0, 1.0)
		else:
			can_show = (GameState.level >= 4 or (GameState.is_survival_mode and GameState.current_wave >= 4))
			target_charge = clamp(GameState.catastrom_charge, 0.0, 1.0)
			
		if catastrom_row.visible != can_show:
			catastrom_row.visible = can_show
			
		if _prev_weapon_id_for_meter != GameState.current_weapon_id:
			_prev_weapon_id_for_meter = GameState.current_weapon_id
			catastrom_bar.value = target_charge
		elif reduce_motion:
			catastrom_bar.value = target_charge
		else:
			catastrom_bar.value = lerp(catastrom_bar.value, float(target_charge), 12.0 * delta)
			
		var pulse = (sin(Time.get_ticks_msec() * 0.008) * 0.5 + 0.5)
		var ready_font = galmuri_font if is_kr else kenney_font
		
		if is_kitsune:
			if catastrom_icon and is_instance_valid(catastrom_icon):
				if catastrom_icon.texture != METER_CELESTIAL_TEX:
					catastrom_icon.texture = METER_CELESTIAL_TEX
				catastrom_icon.modulate = Color(0.35, 0.95, 1.0, 1.0)
			
			if is_celestial_active:
				if ready_label:
					ready_label.visible = true
					if ready_font: ready_label.add_theme_font_override("font", ready_font)
					ready_label.text = "신성의 각성 (%.1f초)" % celestial_time_left if is_kr else "AWAKENED (%.1fs)" % celestial_time_left
					ready_label.modulate.a = 0.85 + pulse * 0.15
					ready_label.add_theme_color_override("font_color", Color(0.35, 0.95, 1.0, 1.0))
				if is_instance_valid(catastrom_plate):
					var p_sb = catastrom_plate.get_theme_stylebox("panel") as StyleBoxFlat
					if p_sb:
						p_sb.border_color = Color(0.40, 0.95, 1.0, 0.70 + pulse * 0.30)
				_set_meter_aura_state(true, Color(0.35, 0.95, 1.0, 1.0), delta)
				catastrom_bar.tint_progress = Color(0.20, 0.88, 1.0, 1.0)
			elif catastrom_bar.value >= 0.99:
				if ready_label:
					ready_label.visible = true
					if ready_font: ready_label.add_theme_font_override("font", ready_font)
					ready_label.text = "각성 준비 완료! [F]" if is_kr else "CELESTIAL AWAKEN! [F]"
					ready_label.modulate.a = 0.75 + pulse * 0.25
					ready_label.add_theme_color_override("font_color", Color(0.45, 0.98, 1.0, 1.0))
				if is_instance_valid(catastrom_plate):
					var p_sb = catastrom_plate.get_theme_stylebox("panel") as StyleBoxFlat
					if p_sb:
						p_sb.border_color = Color(0.35, 0.95, 1.0, 0.6 + pulse * 0.4)
				_set_meter_aura_state(true, Color(0.35, 0.95, 1.0, 1.0), delta)
				catastrom_bar.tint_progress = Color(0.18, 0.75, 1.0, 1.0).lerp(Color(0.50, 0.98, 1.0, 1.0), pulse)
			else:
				if ready_label:
					ready_label.visible = false
				if is_instance_valid(catastrom_plate):
					var p_sb = catastrom_plate.get_theme_stylebox("panel") as StyleBoxFlat
					if p_sb:
						p_sb.border_color = Color(0.20, 0.70, 0.90, 0.60)
				_set_meter_aura_state(false, Color.WHITE, delta)
				catastrom_bar.tint_progress = Color(0.15, 0.70, 0.95, 1.0)
		else:
			if catastrom_icon and is_instance_valid(catastrom_icon):
				if catastrom_icon.texture != METER_CATASTROM_TEX:
					catastrom_icon.texture = METER_CATASTROM_TEX
				catastrom_icon.modulate = Color(0.8, 0.4, 1.0, 1.0)
			
			if catastrom_bar.value >= 0.99:
				if ready_label:
					ready_label.visible = true
					if ready_font: ready_label.add_theme_font_override("font", ready_font)
					ready_label.text = "카타스트롬 준비 완료! [F]" if is_kr else "CATASTROM READY! [F]"
					ready_label.modulate.a = 0.75 + pulse * 0.25
					ready_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
				if is_instance_valid(catastrom_plate):
					var p_sb = catastrom_plate.get_theme_stylebox("panel") as StyleBoxFlat
					if p_sb:
						p_sb.border_color = Color(1.0, 0.85, 0.2, 0.6 + pulse * 0.4)
				_set_meter_aura_state(true, Color(1.0, 0.85, 0.2, 1.0), delta)
				catastrom_bar.tint_progress = Color(0.60, 0.0, 1.0, 1.0).lerp(Color(0.80, 0.40, 1.0, 1.0), pulse)
			else:
				if ready_label:
					ready_label.visible = false
				if is_instance_valid(catastrom_plate):
					var p_sb = catastrom_plate.get_theme_stylebox("panel") as StyleBoxFlat
					if p_sb:
						p_sb.border_color = Color(0.8, 0.4, 1.0, 0.6)
				_set_meter_aura_state(false, Color.WHITE, delta)
				catastrom_bar.tint_progress = Color(0.6, 0.0, 1.0, 1.0)
			

	if credits_screen and credits_screen.visible:
		var scroll_area = credits_vbox.get_node_or_null("ScrollArea") if credits_vbox else null
		if scroll_area:
			credits_scroll_acc += 25.0 * delta
			if credits_scroll_acc >= 1.0:
				var amt = int(credits_scroll_acc)
				scroll_area.scroll_vertical += amt
				credits_scroll_acc -= amt
		
func reset() -> void:
	_stop_timer_pulse()
	# Hide prompt on reset by default
	if tutorial_prompt:
		tutorial_prompt.hide()
		tutorial_prompt.modulate.a = 1.0
	update_active_perks_hud()

func show_tutorial_prompt() -> void:
	if not tutorial_prompt: return
	
	var is_kr = GameState.language == "KR"
	tutorial_aim_label.text = "조준: 마우스 / 우측 스틱" if is_kr else "Aim: Mouse / Right Stick"
	tutorial_shoot_label.text = "발사: 좌클릭 / RT" if is_kr else "Shoot: Left Click / RT"
	
	tutorial_prompt.modulate.a = 0.0
	tutorial_prompt.show()
	
	var t = create_tween()
	t.tween_property(tutorial_prompt, "modulate:a", 1.0, 0.5)

func hide_tutorial_prompt() -> void:
	if not tutorial_prompt or not tutorial_prompt.visible: return
	
	var t = create_tween()
	t.tween_property(tutorial_prompt, "modulate:a", 0.0, 0.5)
	t.tween_callback(tutorial_prompt.hide)

func _ready() -> void:

	if heat_bar: heat_bar.step = 0.0
	if mirage_bar: mirage_bar.step = 0.0
	heat_label.scale = Vector2(1.0, 1.0)
	phase2_label.visible = false
	combo_label.visible = false
	timer_label.text = ""
	timer_label.modulate.a = 0.0
	_stop_timer_pulse()
	
	if is_instance_valid(ice_notch_overlay):
		ice_notch_overlay.draw.connect(_draw_ice_notches)
	
	active_perks_hud = HFlowContainer.new()
	active_perks_hud.position = Vector2(24, 60)
	active_perks_hud.size = Vector2(240, 200)
	active_perks_hud.add_theme_constant_override("h_separation", 8)
	active_perks_hud.add_theme_constant_override("v_separation", 8)
	$HUD.add_child(active_perks_hud)
	$HUD.move_child(active_perks_hud, 0)
	
	# Celestial Awakening energy vignette overlay (shader-driven, starts invisible)
	celestial_vignette = ColorRect.new()
	celestial_vignette.name = "CelestialVignette"
	celestial_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	celestial_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vignette_shader = load("res://assets/shaders/celestial_vignette.gdshader")
	if vignette_shader:
		var mat = ShaderMaterial.new()
		mat.shader = vignette_shader
		mat.set_shader_parameter("energy_color", Color(0.17, 0.90, 1.0, 1.0))
		mat.set_shader_parameter("energy_alpha", 0.0)
		mat.set_shader_parameter("pulse_speed", 3.0)
		mat.set_shader_parameter("pulse_depth", 0.08)
		celestial_vignette.material = mat
	$HUD.add_child(celestial_vignette)
	$HUD.move_child(celestial_vignette, 0)
	
	callout_label = Label.new()
	combo_label.add_sibling(callout_label)
	callout_label.visible = false
	callout_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	callout_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	callout_label.position = combo_label.position + Vector2(0, 40)
	callout_label.set_anchors_preset(Control.PRESET_CENTER)
	
	_setup_wind_indicator()
		
	update_weather_icon("none")
	
	GameState.score_updated.connect(_on_score_updated)
	_on_score_updated(GameState.current_score)
	
	# Hide all screens initially except for crosshair and HUD elements
	win_screen.visible = false
	
	transition_overlay = ColorRect.new()
	transition_overlay.name = "TransitionOverlay"
	transition_overlay.color = Color(0, 0, 0, 0)
	transition_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	transition_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$HUD.add_child(transition_overlay)
	# Ensure it is absolutely on top
	$HUD.move_child(transition_overlay, -1)
	pause_screen.visible = false
	lose_screen.visible = false
	settings_screen.visible = false
	if filters_screen: filters_screen.visible = false
	if controller_screen: controller_screen.visible = false
	credits_screen.visible = false
	end_screen.visible = false
	if mirage_bar:
		mirage_bar.visible = false
	
	# Ensure all overlay menus draw strictly on top of HUD gameplay elements (z_index = 50)
	if pause_screen: pause_screen.z_index = 50
	if settings_screen: settings_screen.z_index = 50
	if filters_screen: filters_screen.z_index = 50
	if controller_screen: controller_screen.z_index = 50
	if credits_screen: credits_screen.z_index = 50
	if win_screen: win_screen.z_index = 50
	if end_screen: end_screen.z_index = 50
	if lose_screen: lose_screen.z_index = 50
	if weapon_wheel: weapon_wheel.z_index = 50
	if transition_overlay: transition_overlay.z_index = 100
	

		
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# UI tick player for button hover SFX
	ui_tick_player = _make_ui_tick_player()

	# ───────────────────────────────────────────────
	# Achievements System UI Injection
	# ───────────────────────────────────────────────
	achievement_toast_container = Control.new()
	achievement_toast_container.name = "AchievementToastContainer"
	achievement_toast_container.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 0)
	achievement_toast_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$HUD.add_child(achievement_toast_container)
	
	buff_toast_container = Control.new()
	buff_toast_container.name = "BuffToastContainer"
	buff_toast_container.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 0)
	buff_toast_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$HUD.add_child(buff_toast_container)
	if pause_screen:
		$HUD.move_child(achievement_toast_container, pause_screen.get_index())
		$HUD.move_child(buff_toast_container, pause_screen.get_index())
	GameState.achievement_unlocked.connect(show_achievement_toast)
	GameState.buff_unlocked.connect(show_buff_toast)
	if GameState.has_signal("new_high_score_achieved"):
		GameState.new_high_score_achieved.connect(show_high_score_toast)
	
	# ───────────────────────────────────────────────

	if weapon_wheel:
		weapon_wheel.weapon_selected.connect(func(w_id):
			weapon_changed.emit(w_id)
			_update_weapon_hud(w_id)
		)

	var is_kr = GameState.language == "KR"
	crosshair.pivot_offset = crosshair.size / 2.0
	
	if water_bar:
		water_bar.material = null
		
	# Duplicate plate StyleBoxes so runtime animations/flashes do not mutate shared scene resources
	if water_plate:
		var w_orig = water_plate.get_theme_stylebox("panel")
		if w_orig: water_plate.add_theme_stylebox_override("panel", w_orig.duplicate())
	if ice_plate:
		var i_orig = ice_plate.get_theme_stylebox("panel")
		if i_orig: ice_plate.add_theme_stylebox_override("panel", i_orig.duplicate())
	if catastrom_plate:
		var c_orig = catastrom_plate.get_theme_stylebox("panel")
		if c_orig: catastrom_plate.add_theme_stylebox_override("panel", c_orig.duplicate())
		
	# Connect to Global signals
	win_screen.pivot_offset = get_viewport().get_visible_rect().size / 2.0
	
	reduce_motion = GameState.reduce_motion
	vibration_enabled = GameState.vibration_enabled
	
	kenney_font = load("res://assets/ui/fonts/Fonts/Kenney Future.ttf")
	galmuri_font = load("res://assets/fonts/Galmuri11.ttf")
	inter_font = load("res://assets/fonts/Inter-Medium.ttf")
	var font = kenney_font
	var body_font: Font = galmuri_font if is_kr else inter_font
	
	if ready_label:
		ready_label.visible = false
		var ready_font = galmuri_font if is_kr else kenney_font
		_style_lbl(ready_label, 14 if is_kr else 13, Color(1.0, 0.85, 0.2, 1.0), 3, Color.BLACK, ready_font)
		ready_label.text = "준비 완료!" if is_kr else "MAX READY!"
	
	var parent = heat_label.get_parent()
	var heat_hbox = HBoxContainer.new()
	heat_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	heat_hbox.add_theme_constant_override("separation", 6)
	heat_hbox.custom_minimum_size = Vector2(0, 26)
	parent.add_child(heat_hbox)
	parent.move_child(heat_hbox, heat_label.get_index())
	
	parent.remove_child(heat_label)
	heat_hbox.add_child(heat_label)
	
	heat_val_label = Label.new()
	heat_val_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	heat_hbox.add_child(heat_val_label)
	
	_style_lbl(heat_label, 22, Color(1.0, 1.0, 1.0, 0.9), 3, Color.BLACK, font)
	_style_lbl(heat_val_label, 22, Color(1.0, 0.95, 0.5, 1.0), 3, Color.BLACK, font)
	_style_lbl(water_label, 22, Color(0.4, 0.9, 1.0, 1.0), 3, Color.BLACK, font)
	_style_lbl(ice_label, 22, Color(0.5, 0.85, 1.0, 1.0), 3, Color.BLACK, font)
	_style_lbl(catastrom_label, 22, Color(0.8, 0.4, 1.0, 1.0), 3, Color.BLACK, font)

	_style_lbl(level_label, 22, Color(1.0, 0.9, 0.3, 1.0), 3, Color.BLACK, font)
	
	# Top right buttons (now in pause menu, styled separately below)

	# New elements
	_style_lbl(timer_label, 22, Color(1.0, 0.8, 0.2, 1.0), 2, Color.BLACK, font)
	
	var callout_font = galmuri_font if GameState.language == "KR" else kenney_font
	_style_lbl(callout_label, 36, Color(0.4, 0.9, 1.0, 1.0), 3, Color.BLACK, callout_font)
	
	if score_label:
		_style_lbl(score_label, 22, Color(1.0, 0.9, 0.3, 1.0), 3, Color.BLACK, font)
	_style_lbl(phase2_label, 48, Color(1.0, 0.4, 0.1, 1.0), 3, Color.BLACK, font)
	
	_style_lbl(lose_title_lbl, 64, Color(1.0, 0.4, 0.1, 1.0), 3, Color.BLACK, font)
	_style_lbl(lose_subtitle_lbl, 22, Color(1.0, 0.4, 0.1, 0.65), 2, Color.BLACK, font)
	_style_lbl(lose_level_lbl, 16, Color(1.0, 0.8, 0.2, 0.5), 2, Color.BLACK, font)

	var cfg = GameState.LEVEL_CONFIG[GameState.level]
	var can_show_ice = (cfg.ice_charges > 0) and not (GameState.is_survival_mode and GameState.current_wave < 2 and GameState.ice_charges_remaining <= 0)
	if can_show_ice:
		ice_row.visible = true
		if GameState.level == 3:
			ice_row.modulate.a = 0.0
			var tw = create_tween()
			tw.tween_interval(1.0)
			tw.tween_property(ice_row, "modulate:a", 1.0, 0.4)
	else:
		ice_row.visible = false

	var title_color = Color(1.0, 0.75, 0.15, 1.0)
	var subtitle_size = 20 if is_kr else 18
	var prompt_size = 16 if is_kr else 14
	
	# Common title style (matches Title Screen)
	for lbl in [win_title_lbl, lose_title_lbl, lose_title2_lbl]:
		if lbl:
			_style_lbl(lbl, 72, title_color, 8, Color(0, 0, 0, 1.0), font)
			lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
			lbl.add_theme_constant_override("shadow_offset_x", 0)
			lbl.add_theme_constant_override("shadow_offset_y", 4)
			lbl.add_theme_constant_override("shadow_outline_size", 0)
			
	# Subtitles and Level Labels
	for lbl in [win_level_lbl, lose_subtitle_lbl, lose_level_lbl, lose_wave_time_lbl]:
		if lbl:
			_style_lbl(lbl, subtitle_size, title_color, 5, Color(0, 0, 0, 1.0), font)
			
	# Prompts & small text
	if win_loading_lbl:
		_style_lbl(win_loading_lbl, prompt_size, Color.WHITE, 5, Color(0, 0, 0, 1.0), font)

	# Pulse animations for prompts
	if not reduce_motion:
		if win_loading_lbl:
			var pulse_tw = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			pulse_tw.tween_property(win_loading_lbl, "modulate:a", 0.7, 1.2)
			pulse_tw.tween_property(win_loading_lbl, "modulate:a", 1.0, 1.2)
	else:
		if win_loading_lbl:
			win_loading_lbl.modulate.a = 1.0

	_apply_end_screen_styles(is_kr)
	_style_lbl(settings_title, 32, Color(1.0, 0.88, 0.3, 1.0), 3, Color.BLACK, font)
	if filters_title: _style_lbl(filters_title, 32, Color(1.0, 0.88, 0.3, 1.0), 3, Color.BLACK, font)
	_style_lbl(credits_title, 32, Color(1.0, 0.88, 0.3, 1.0), 3, Color.BLACK, font)
	
	# Close Prompts — Settings, Filters, and Credits (WCAG 10.7:1 PASS)
	for p_lbl in [settings_prompt, filters_prompt, credits_prompt]:
		if p_lbl:
			_style_lbl(p_lbl, 14, Color(1.0, 0.88, 0.3, 0.85), 1, Color.BLACK, font)
			if not reduce_motion:
				var sp_tw = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				sp_tw.tween_property(p_lbl, "modulate:a", 0.7, 1.2)
				sp_tw.tween_property(p_lbl, "modulate:a", 1.0, 1.2)
			else:
				p_lbl.modulate.a = 1.0
 
	# Row Labels styling (13.4:1 contrast PASS - even number system: 16px body font)
	for row_name in ["RowBGM", "RowSFX", "RowSens", "RowMotion", "RowVibration", "RowFullscreen", "RowGoldSkin"]:
		var r_node = settings_screen.find_child(row_name, true, false)
		if r_node:
			var r_lbl = r_node.get_node_or_null("Label")
			if r_lbl:
				_style_lbl(r_lbl, 16, Color(0.92, 0.92, 0.92, 0.95), 2, Color.BLACK, body_font)
				r_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	for row_name in ["RowColorDepth", "RowDithering", "RowPS1", "RowHeatwave"]:
		var filter_r_node = $HUD/FiltersScreen/CenterContainer/VBoxContainer.get_node_or_null(row_name)
		if filter_r_node:
			var r_lbl = filter_r_node.get_node_or_null("Label")
			if r_lbl:
				_style_lbl(r_lbl, 16, Color(0.92, 0.92, 0.92, 0.95), 2, Color.BLACK, body_font)
				r_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			var r_btn = filter_r_node.get_node_or_null("Check")
			if r_btn:
				if body_font: r_btn.add_theme_font_override("font", body_font)
				r_btn.add_theme_font_size_override("font_size", 14)

	# Build categorized section badges for Settings Screen and Pause Menu (Tactile Retro Badges)
	_build_settings_category_headers(font)
	# Build language row programmatically (below RowFullscreen)
	_build_lang_row(body_font)
	# Initialize abandon run confirmation modal in pause screen
	_init_abandon_confirm_modal()

	if pause_resume_btn:
		pause_resume_btn.pressed.connect(_on_pause_resume_pressed)
	if settings_btn:
		settings_btn.pressed.connect(_on_settings_pressed)
	if filters_btn:
		filters_btn.pressed.connect(_on_filters_pressed)
	if credits_btn:
		credits_btn.pressed.connect(_on_credits_pressed)
	if pause_menu_btn:
		pause_menu_btn.pressed.connect(_show_abandon_confirm_modal)
		
	if credits_btn:
		achievements_btn = credits_btn.duplicate()
		achievements_btn.name = "AchievementsBtn"
		credits_btn.get_parent().add_child(achievements_btn)
		credits_btn.get_parent().move_child(achievements_btn, credits_btn.get_index() + 1)
		if achievements_btn.pressed.is_connected(_on_credits_pressed):
			achievements_btn.pressed.disconnect(_on_credits_pressed)
		achievements_btn.pressed.connect(show_achievements_screen)
		
		buffs_btn = achievements_btn.duplicate()
		buffs_btn.name = "BuffsBtn"
		achievements_btn.get_parent().add_child(buffs_btn)
		achievements_btn.get_parent().move_child(buffs_btn, achievements_btn.get_index() + 1)
		buffs_btn.pressed.connect(show_buffs_screen)
		
	_build_achievements_screen()
	_build_buffs_screen()

	if font:
		if pause_title: _style_lbl(pause_title, 32, Color(1.0, 0.85, 0.2, 1.0), 3, Color.BLACK, font)

	_setup_wind_indicator()
	_apply_language(GameState.language)
	_setup_weapon_hud()
	
	# Apply unified Z-Depth drop shadows to all HUD panels
	_apply_unified_drop_shadows($HUD)

	if esc_hint_label:
		# Reparent to UnlockPrompts so it stacks above the weapon HUD
		var unlock_prompts = $HUD/UnlockPrompts
		if unlock_prompts:
			esc_hint_label.get_parent().remove_child(esc_hint_label)
			unlock_prompts.add_child(esc_hint_label)
			unlock_prompts.move_child(esc_hint_label, 0) # Put it at the top of the stack

		esc_hint_label.visible = true
		esc_hint_label.modulate.a = 0.6
		var tw = create_tween()
		tw.tween_interval(2.0)
		tw.tween_property(esc_hint_label, "modulate:a", 0.0, 1.0)
		tw.tween_callback(func(): esc_hint_label.visible = false)

	# Empty - removed injected functions
	# Slider texture overrides
	var grab_tex = load("res://assets/ui/icons/slide_hangle.png")
	if grab_tex:
		if bgm_slider:
			bgm_slider.add_theme_icon_override("grabber", grab_tex)
			bgm_slider.add_theme_icon_override("grabber_highlight", grab_tex)
		sfx_slider.add_theme_icon_override("grabber", grab_tex)
		sfx_slider.add_theme_icon_override("grabber_highlight", grab_tex)
		sens_slider.add_theme_icon_override("grabber", grab_tex)
		sens_slider.add_theme_icon_override("grabber_highlight", grab_tex)

	# Style Back buttons (transparent background, amber outline, 13.4:1 contrast, 160x44px, 20px font)
	# Standard Menu & Lose Screen buttons
	var style_menu_btn = StyleBoxFlat.new()
	style_menu_btn.bg_color = Color(0, 0, 0, 0.4)
	style_menu_btn.border_color = Color(1.0, 0.85, 0.2, 0.6)
	style_menu_btn.set_border_width_all(2)
	style_menu_btn.set_corner_radius_all(0)
	style_menu_btn.content_margin_left = 16
	style_menu_btn.content_margin_right = 16
	style_menu_btn.content_margin_top = 8
	style_menu_btn.content_margin_bottom = 8

	var style_menu_btn_hover = style_menu_btn.duplicate()
	style_menu_btn_hover.bg_color = Color(1.0, 0.75, 0.15, 0.2)
	
	var style_menu_btn_pressed = style_menu_btn.duplicate()
	style_menu_btn_pressed.bg_color = Color(1.0, 0.85, 0.2, 0.4)
	style_menu_btn_pressed.border_color = Color(1.0, 0.9, 0.3, 1.0)
	
	var style_menu_btn_disabled = style_menu_btn.duplicate()
	style_menu_btn_disabled.bg_color = Color(0, 0, 0, 0.2)
	style_menu_btn_disabled.border_color = Color(0.5, 0.5, 0.5, 0.5)


	# Keyboard focus ring — amber outline so keyboard users can see where they are
	var style_focus = StyleBoxFlat.new()
	style_focus.bg_color = Color(0, 0, 0, 0)
	style_focus.border_color = Color(1.0, 0.85, 0.2, 1.0)
	style_focus.set_border_width_all(2)
	style_focus.set_corner_radius_all(0)
	style_focus.content_margin_left = 6
	style_focus.content_margin_right = 6
	style_focus.content_margin_top = 4
	style_focus.content_margin_bottom = 4

	for btn in [retry_btn, menu_btn, pause_resume_btn, settings_btn, filters_btn, credits_btn, controller_btn, achievements_btn, buffs_btn, pause_menu_btn, settings_back_btn, filters_back_btn, credits_back_btn, controller_back_btn]:
		if btn:
			if font: btn.add_theme_font_override("font", font)
			btn.add_theme_font_size_override("font_size", 22)
			btn.add_theme_constant_override("letter_spacing", 1)
			btn.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(1.0, 0.85, 0.2, 1.0))
			btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.85, 0.2, 1.0))
			btn.add_theme_color_override("font_focus_color", Color(1.0, 0.85, 0.2, 1.0))
			btn.add_theme_color_override("font_disabled_color", Color(1.0, 0.85, 0.2, 1.0))
			btn.add_theme_constant_override("outline_size", 2)
			btn.add_theme_color_override("font_outline_color", Color.BLACK)
			btn.add_theme_stylebox_override("normal", style_menu_btn)
			btn.add_theme_stylebox_override("hover", style_menu_btn_hover)
			btn.add_theme_stylebox_override("pressed", style_menu_btn_pressed)
			btn.add_theme_stylebox_override("disabled", style_menu_btn_disabled)
			btn.add_theme_stylebox_override("focus", style_focus)
			btn.focus_mode = Control.FOCUS_ALL
			btn.custom_minimum_size = Vector2(280, 44)

			
	if retry_btn:
		retry_btn.pressed.connect(_on_retry_pressed)
	if menu_btn:
		menu_btn.pressed.connect(_on_menu_pressed)
	if end_play_again_btn:
		end_play_again_btn.pressed.connect(_on_end_play_again_pressed)
	if end_menu_btn:
		end_menu_btn.pressed.connect(_on_end_menu_pressed)
	if end_play_again_btn and end_menu_btn:
		end_play_again_btn.focus_neighbor_right = end_play_again_btn.get_path_to(end_menu_btn)
		end_menu_btn.focus_neighbor_left = end_menu_btn.get_path_to(end_play_again_btn)

	# Style Toggle Buttons (OFF / ON - High WCAG Contrast 11.7:1 OFF / 13.6:1 ON)
	var style_btn_off = StyleBoxFlat.new()
	style_btn_off.bg_color = Color(0, 0, 0, 0.4)
	style_btn_off.border_color = Color(1.0, 0.88, 0.3, 0.4)
	style_btn_off.set_border_width_all(1)
	style_btn_off.set_corner_radius_all(4)

	var style_btn_on = StyleBoxFlat.new()
	style_btn_on.bg_color = Color(1.0, 0.88, 0.3, 0.25)
	style_btn_on.border_color = Color(1.0, 0.88, 0.3, 1.0)
	style_btn_on.set_border_width_all(1)
	style_btn_on.set_corner_radius_all(4)

	for btn in [motion_check, vibration_check, fullscreen_check, gold_skin_check]:
		if btn:
			if body_font: btn.add_theme_font_override("font", body_font)
			btn.add_theme_font_size_override("font_size", 14)
			btn.add_theme_constant_override("outline_size", 2)
			btn.add_theme_color_override("font_outline_color", Color.BLACK)
			btn.add_theme_stylebox_override("normal", style_btn_off)
			btn.add_theme_stylebox_override("hover", style_btn_off)
			btn.add_theme_stylebox_override("pressed", style_btn_on)
			btn.add_theme_stylebox_override("focus", style_focus)

	for btn in [color_depth_check, dithering_check, ps1_check, heatwave_check]:
		if btn:
			if body_font: btn.add_theme_font_override("font", body_font)
			btn.add_theme_font_size_override("font_size", 14)
			btn.add_theme_constant_override("outline_size", 2)
			btn.add_theme_color_override("font_outline_color", Color.BLACK)
			btn.add_theme_stylebox_override("normal", style_btn_off)
			btn.add_theme_stylebox_override("hover", style_btn_off)
			btn.add_theme_stylebox_override("pressed", style_btn_on)
			btn.add_theme_stylebox_override("focus", style_focus)

	# Trust GameState.fullscreen which is loaded directly from settings.cfg
	# Do not poll OS mode here as macOS fullscreen transitions are asynchronous.

	# Apply GameState values to controls
	if bgm_slider:
		bgm_slider.value = GameState.bgm_volume
	sfx_slider.value = GameState.sfx_volume
	sens_slider.value = GameState.mouse_sensitivity
	if bgm_val_lbl:
		bgm_val_lbl.text = "%d%%" % int(round(GameState.bgm_volume * 100.0))
		if body_font: bgm_val_lbl.add_theme_font_override("font", body_font)
		bgm_val_lbl.add_theme_font_size_override("font_size", 14)
	if sfx_val_lbl:
		sfx_val_lbl.text = "%d%%" % int(round(GameState.sfx_volume * 100.0))
		if body_font: sfx_val_lbl.add_theme_font_override("font", body_font)
		sfx_val_lbl.add_theme_font_size_override("font_size", 14)
	sens_val_lbl.text = "%.1fx" % GameState.mouse_sensitivity
	if body_font: sens_val_lbl.add_theme_font_override("font", body_font)
	sens_val_lbl.add_theme_font_size_override("font_size", 14)
	motion_check.button_pressed = GameState.reduce_motion
	if vibration_check: vibration_check.button_pressed = GameState.vibration_enabled
	fullscreen_check.button_pressed = GameState.fullscreen
	if gold_skin_check: gold_skin_check.button_pressed = GameState.gold_skin_enabled
	if color_depth_check: color_depth_check.button_pressed = GameState.filter_color_depth
	if dithering_check: dithering_check.button_pressed = GameState.filter_dithering
	if ps1_check: ps1_check.button_pressed = GameState.filter_ps1
	if heatwave_check: heatwave_check.button_pressed = GameState.filter_heatwave

	# Connect control signals
	if bgm_slider:
		bgm_slider.value_changed.connect(_on_bgm_volume_changed)
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	sens_slider.value_changed.connect(_on_sens_changed)
	motion_check.toggled.connect(_on_motion_toggled)
	if vibration_check: vibration_check.toggled.connect(_on_vibration_toggled)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	if gold_skin_check: gold_skin_check.toggled.connect(_on_gold_skin_toggled)
	if color_depth_check: color_depth_check.toggled.connect(_on_color_depth_toggled)
	if dithering_check: dithering_check.toggled.connect(_on_dithering_toggled)
	if ps1_check: ps1_check.toggled.connect(_on_ps1_toggled)
	if heatwave_check: heatwave_check.toggled.connect(_on_heatwave_toggled)
	
	if settings_back_btn:
		settings_back_btn.pressed.connect(_close_settings)
	if filters_back_btn:
		filters_back_btn.pressed.connect(_close_filters)
	if credits_back_btn:
		credits_back_btn.pressed.connect(_close_credits)
	if controller_btn:
		controller_btn.pressed.connect(_on_controller_pressed)

	_build_input_toggle()
	if controller_back_btn:
		controller_back_btn.pressed.connect(_close_controller)

	# Apply initial AudioServer volume (since GameState doesn't manage AudioServer directly)
	_on_sfx_volume_changed(GameState.sfx_volume)
	
	# Emit signals for sensitivity and motion so Player/Camera can catch them, but avoid triggering save_settings
	sensitivity_changed.emit(GameState.mouse_sensitivity)
	reduce_motion_changed.emit(GameState.reduce_motion)
	
	# Apply initial visual button states without triggering full toggle logic
	_update_toggle_btn(motion_check, GameState.reduce_motion)
	if vibration_check: _update_toggle_btn(vibration_check, GameState.vibration_enabled)
	_update_toggle_btn(fullscreen_check, GameState.fullscreen)
	if gold_skin_check: _update_toggle_btn(gold_skin_check, GameState.gold_skin_enabled)
	_update_gold_skin_visibility()
	if color_depth_check: _update_toggle_btn(color_depth_check, GameState.filter_color_depth)
	if dithering_check: _update_toggle_btn(dithering_check, GameState.filter_dithering)
	if ps1_check: _update_toggle_btn(ps1_check, GameState.filter_ps1)
	if heatwave_check: _update_toggle_btn(heatwave_check, GameState.filter_heatwave)
	
	
	# Accessibility Metadata
	heat_bar.set_meta("accessible_name", "Sun heat level")
	water_bar.set_meta("accessible_name", "Water gun level")  
	level_label.set_meta("accessible_name", "Current level")
	crosshair.set_meta("accessible_name", "Crosshair")
	win_screen.set_meta("accessible_name", "Level complete screen")
	settings_screen.set_meta("accessible_name", "Settings screen")
	if filters_screen: filters_screen.set_meta("accessible_name", "Filters screen")
	credits_screen.set_meta("accessible_name", "Credits screen")
	
	_setup_controls_ui()
	_init_boss_telemetry_hud()

# ---------- Settings Categories & Language ---------------------------------

func _build_settings_category_headers(font: Font) -> void:
	var vbox = $HUD/SettingsScreen/CenterContainer/VBoxContainer
	if not vbox: return
	
	var is_kr = GameState.language == "KR"
	
	# Upgrade Settings container to generous two-column arcade plate
	vbox.custom_minimum_size = Vector2(880, 0)
	vbox.add_theme_constant_override("separation", 16)
	
	var make_cat = func(node_name: String, title_en: String, title_kr: String, top_margin: int) -> MarginContainer:
		var wrap = MarginContainer.new()
		wrap.name = node_name
		wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if top_margin > 0:
			wrap.add_theme_constant_override("margin_top", top_margin)
		
		var row = HBoxContainer.new()
		row.name = "HBox"
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 12)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wrap.add_child(row)
		
		# Retro Plate Badge (PanelContainer)
		var plate = PanelContainer.new()
		plate.name = "Plate"
		plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		var p_style = StyleBoxFlat.new()
		p_style.bg_color = Color(1.0, 0.85, 0.2, 0.12)
		p_style.border_color = Color(1.0, 0.85, 0.2, 0.5)
		p_style.set_border_width_all(1)
		p_style.set_corner_radius_all(4)
		p_style.content_margin_left = 10
		p_style.content_margin_right = 10
		p_style.content_margin_top = 2
		p_style.content_margin_bottom = 2
		plate.add_theme_stylebox_override("panel", p_style)
		
		var lbl = Label.new()
		lbl.name = "Label"
		lbl.text = title_kr if is_kr else title_en
		var cur_font = galmuri_font if is_kr else kenney_font
		if cur_font: lbl.add_theme_font_override("font", cur_font)
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
		lbl.add_theme_constant_override("outline_size", 1)
		lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.add_child(lbl)
		row.add_child(plate)
		
		# Trailing Hairline Separator (HSeparator)
		var sep = HSeparator.new()
		sep.name = "Hairline"
		sep.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		var line_style = StyleBoxLine.new()
		line_style.color = Color(1.0, 0.85, 0.2, 0.28)
		line_style.thickness = 1
		line_style.vertical = false
		sep.add_theme_stylebox_override("separator", line_style)
		row.add_child(sep)
		
		return wrap

	# Check or create ColumnsHBox
	var columns_hbox = vbox.get_node_or_null("ColumnsHBox")
	var left_col: VBoxContainer = null
	var right_col: VBoxContainer = null
	if not columns_hbox:
		columns_hbox = HBoxContainer.new()
		columns_hbox.name = "ColumnsHBox"
		columns_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		columns_hbox.add_theme_constant_override("separation", 36)
		
		left_col = VBoxContainer.new()
		left_col.name = "LeftCol"
		left_col.custom_minimum_size = Vector2(410, 0)
		left_col.add_theme_constant_override("separation", 14)
		columns_hbox.add_child(left_col)
		
		var col_sep = VSeparator.new()
		col_sep.name = "ColSep"
		var col_sep_style = StyleBoxLine.new()
		col_sep_style.color = Color(1.0, 0.88, 0.3, 0.22)
		col_sep_style.thickness = 1
		col_sep_style.vertical = true
		col_sep.add_theme_stylebox_override("separator", col_sep_style)
		columns_hbox.add_child(col_sep)
		
		right_col = VBoxContainer.new()
		right_col.name = "RightCol"
		right_col.custom_minimum_size = Vector2(410, 0)
		right_col.add_theme_constant_override("separation", 14)
		columns_hbox.add_child(right_col)
		
		var div2 = vbox.get_node_or_null("Divider2")
		if div2:
			vbox.add_child(columns_hbox)
			vbox.move_child(columns_hbox, div2.get_index())
		else:
			vbox.add_child(columns_hbox)
		
		# Move rows to columns (Symmetrical 4x2 grid)
		var left_rows = ["RowBGM", "RowSFX", "RowSens", "RowVibration"]
		for r_name in left_rows:
			var r = vbox.get_node_or_null(r_name)
			if r:
				vbox.remove_child(r)
				left_col.add_child(r)
		
		var right_rows = ["RowFullscreen", "RowMotion", "RowGoldSkin"]
		for r_name in right_rows:
			var r = vbox.get_node_or_null(r_name)
			if r:
				vbox.remove_child(r)
				right_col.add_child(r)
	else:
		left_col = columns_hbox.get_node_or_null("LeftCol")
		right_col = columns_hbox.get_node_or_null("RightCol")

	# 1. AUDIO category (top of LeftCol)
	var cat_audio = left_col.get_node_or_null("CatHeaderAudio")
	if not cat_audio:
		cat_audio = make_cat.call("CatHeaderAudio", "AUDIO", "오디오", 0)
		left_col.add_child(cat_audio)
		left_col.move_child(cat_audio, 0)
	settings_cat_audio_lbl = cat_audio.get_node_or_null("HBox/Plate/Label")

	# 2. GAMEPLAY & CONTROLS category (before RowSens in LeftCol)
	var cat_gameplay = left_col.get_node_or_null("CatHeaderGameplay")
	if not cat_gameplay:
		cat_gameplay = make_cat.call("CatHeaderGameplay", "GAMEPLAY & CONTROLS", "조작 및 편의", 22)
		var sens_row = left_col.get_node_or_null("RowSens")
		if sens_row:
			left_col.add_child(cat_gameplay)
			left_col.move_child(cat_gameplay, sens_row.get_index())
		else:
			left_col.add_child(cat_gameplay)
	settings_cat_gameplay_lbl = cat_gameplay.get_node_or_null("HBox/Plate/Label")

	# 3. DISPLAY category (top of RightCol)
	var cat_display = right_col.get_node_or_null("CatHeaderDisplay")
	if not cat_display:
		cat_display = make_cat.call("CatHeaderDisplay", "DISPLAY", "화면", 0)
		right_col.add_child(cat_display)
		right_col.move_child(cat_display, 0)
	settings_cat_display_lbl = cat_display.get_node_or_null("HBox/Plate/Label")

	# 4. SYSTEM category (before RowLanguage in RightCol)
	var cat_system = right_col.get_node_or_null("CatHeaderSystem")
	if not cat_system:
		cat_system = make_cat.call("CatHeaderSystem", "SYSTEM", "시스템", 22)
		right_col.add_child(cat_system)
	var lang_row = right_col.get_node_or_null("RowLanguage")
	var gold_row = right_col.get_node_or_null("RowGoldSkin")
	if lang_row:
		right_col.move_child(cat_system, lang_row.get_index())
	elif gold_row:
		right_col.move_child(cat_system, gold_row.get_index())
	settings_cat_system_lbl = cat_system.get_node_or_null("HBox/Plate/Label")

	# Standardize all row heights and alignments to 410x38
	for row_name in ["RowBGM", "RowSFX", "RowSens", "RowVibration", "RowFullscreen", "RowMotion", "RowGoldSkin", "RowLanguage"]:
		var r_node = settings_screen.find_child(row_name, true, false)
		if r_node:
			r_node.custom_minimum_size = Vector2(410, 38)
			if r_node is BoxContainer:
				r_node.alignment = BoxContainer.ALIGNMENT_CENTER
			var r_lbl = r_node.get_node_or_null("Label")
			if r_lbl:
				r_lbl.custom_minimum_size = Vector2(170, 0)
				r_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				r_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				r_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			var slider = r_node.get_node_or_null("Slider")
			if slider:
				slider.custom_minimum_size = Vector2(150, 28)
				slider.size_flags_horizontal = Control.SIZE_SHRINK_END
				slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var val_lbl = r_node.get_node_or_null("ValLabel")
			if val_lbl:
				val_lbl.custom_minimum_size = Vector2(48, 28)
				val_lbl.size_flags_horizontal = Control.SIZE_SHRINK_END
				val_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var check_btn = r_node.get_node_or_null("Check")
			if check_btn:
				check_btn.custom_minimum_size = Vector2(104, 32)
				check_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
				check_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	# Bottom divider breathing room (18px separation)
	var div2 = vbox.get_node_or_null("Divider2")
	if div2:
		div2.add_theme_constant_override("separation", 18)

	# Setup cross-column focus links (4x2 symmetric grid)
	# Row 1: BGM <---> Fullscreen
	if bgm_slider and fullscreen_check:
		bgm_slider.focus_neighbor_right = bgm_slider.get_path_to(fullscreen_check)
		fullscreen_check.focus_neighbor_left = fullscreen_check.get_path_to(bgm_slider)

	# Row 2: SFX <---> Reduce Motion
	if sfx_slider and motion_check:
		sfx_slider.focus_neighbor_right = sfx_slider.get_path_to(motion_check)
		motion_check.focus_neighbor_left = motion_check.get_path_to(sfx_slider)

	# Row 3: Sensitivity <---> Language (ENG / KOR)
	if sens_slider and lang_btn_en:
		sens_slider.focus_neighbor_right = sens_slider.get_path_to(lang_btn_en)
		lang_btn_en.focus_neighbor_left = lang_btn_en.get_path_to(sens_slider)
		if lang_btn_kr:
			lang_btn_kr.focus_neighbor_left = lang_btn_kr.get_path_to(sens_slider)

	# Row 4: Vibration <---> Gold Gun Skin
	if vibration_check and gold_skin_check:
		vibration_check.focus_neighbor_right = vibration_check.get_path_to(gold_skin_check)
		gold_skin_check.focus_neighbor_left = gold_skin_check.get_path_to(vibration_check)

	# Vertical navigation: Left Column
	if bgm_slider and sfx_slider:
		bgm_slider.focus_neighbor_bottom = bgm_slider.get_path_to(sfx_slider)
		sfx_slider.focus_neighbor_top = sfx_slider.get_path_to(bgm_slider)
	if sfx_slider and sens_slider:
		sfx_slider.focus_neighbor_bottom = sens_slider.get_path_to(sens_slider)
		sens_slider.focus_neighbor_top = sens_slider.get_path_to(sfx_slider)
	if sens_slider and vibration_check:
		sens_slider.focus_neighbor_bottom = sens_slider.get_path_to(vibration_check)
		vibration_check.focus_neighbor_top = vibration_check.get_path_to(sens_slider)
	if vibration_check and settings_back_btn:
		vibration_check.focus_neighbor_bottom = vibration_check.get_path_to(settings_back_btn)

	# Vertical navigation: Right Column
	if fullscreen_check and motion_check:
		fullscreen_check.focus_neighbor_bottom = fullscreen_check.get_path_to(motion_check)
		motion_check.focus_neighbor_top = motion_check.get_path_to(fullscreen_check)
	if motion_check and lang_btn_en:
		motion_check.focus_neighbor_bottom = motion_check.get_path_to(lang_btn_en)
		lang_btn_en.focus_neighbor_top = lang_btn_en.get_path_to(motion_check)
		if lang_btn_kr:
			lang_btn_kr.focus_neighbor_top = lang_btn_kr.get_path_to(motion_check)
	if lang_btn_en and lang_btn_kr:
		lang_btn_en.focus_neighbor_right = lang_btn_en.get_path_to(lang_btn_kr)
		lang_btn_kr.focus_neighbor_left = lang_btn_kr.get_path_to(lang_btn_en)
	if lang_btn_en and gold_skin_check:
		lang_btn_en.focus_neighbor_bottom = lang_btn_en.get_path_to(gold_skin_check)
		if lang_btn_kr:
			lang_btn_kr.focus_neighbor_bottom = lang_btn_kr.get_path_to(gold_skin_check)
		gold_skin_check.focus_neighbor_top = gold_skin_check.get_path_to(lang_btn_en)
	if gold_skin_check and settings_back_btn:
		gold_skin_check.focus_neighbor_bottom = gold_skin_check.get_path_to(settings_back_btn)

	# Bottom Back button
	if settings_back_btn and vibration_check:
		settings_back_btn.focus_neighbor_top = settings_back_btn.get_path_to(vibration_check)

func _build_lang_row(in_body_font: Font = null) -> void:
	var vbox = $HUD/SettingsScreen/CenterContainer/VBoxContainer
	if not vbox: return

	var is_kr = GameState.language == "KR"
	var row_font: Font = in_body_font if in_body_font else (galmuri_font if is_kr else inter_font)

	var spacer_prompt = vbox.get_node_or_null("SpacerPrompt")
	if spacer_prompt: spacer_prompt.visible = false

	var row = HBoxContainer.new()
	row.name = "RowLanguage"
	row.custom_minimum_size = Vector2(410, 38)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var lbl = Label.new()
	lbl.name = "Label"
	lbl.text = "언어" if is_kr else "Language"
	lbl.custom_minimum_size = Vector2(170, 0)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_lbl(lbl, 16, Color(0.92, 0.92, 0.92, 0.95), 2, Color.BLACK, row_font)
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(lbl)

	# Matching 104x32 LangPlate to align with ON/OFF buttons
	var lang_plate = PanelContainer.new()
	lang_plate.name = "LangPlate"
	lang_plate.custom_minimum_size = Vector2(104, 32)
	lang_plate.size_flags_horizontal = Control.SIZE_SHRINK_END
	lang_plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var p_style = StyleBoxFlat.new()
	p_style.bg_color = Color(0, 0, 0, 0.4)
	p_style.border_color = Color(1.0, 0.88, 0.3, 0.4)
	p_style.set_border_width_all(1)
	p_style.set_corner_radius_all(4)
	lang_plate.add_theme_stylebox_override("panel", p_style)
	row.add_child(lang_plate)

	var toggle_box = HBoxContainer.new()
	toggle_box.name = "ToggleBox"
	toggle_box.alignment = BoxContainer.ALIGNMENT_CENTER
	toggle_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toggle_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	toggle_box.add_theme_constant_override("separation", 2)
	lang_plate.add_child(toggle_box)

	# ENG button
	var btn_en = Button.new()
	btn_en.name = "LangEN"
	btn_en.text = "ENG"
	if row_font: btn_en.add_theme_font_override("font", row_font)
	btn_en.add_theme_font_size_override("font_size", 13)
	btn_en.add_theme_constant_override("outline_size", 1)
	btn_en.add_theme_color_override("font_outline_color", Color.BLACK)
	var lang_focus = StyleBoxFlat.new()
	lang_focus.bg_color = Color(0, 0, 0, 0)
	lang_focus.border_color = Color(1.0, 0.85, 0.2, 1.0)
	lang_focus.set_border_width_all(2)
	lang_focus.set_corner_radius_all(0)
	
	btn_en.add_theme_stylebox_override("focus", lang_focus)
	btn_en.add_theme_stylebox_override("hover", StyleBoxEmpty.new())

	btn_en.pressed.connect(func(): _on_language_toggle("EN"))
	toggle_box.add_child(btn_en)
	lang_btn_en = btn_en

	# Separator
	var sep = Label.new()
	sep.name = "Sep"
	sep.text = "|"
	if row_font: sep.add_theme_font_override("font", row_font)
	sep.add_theme_font_size_override("font_size", 12)
	sep.add_theme_color_override("font_color", Color(1.0, 0.88, 0.3, 0.35))
	sep.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	toggle_box.add_child(sep)

	# KOR button
	var btn_kr = Button.new()
	btn_kr.name = "LangKR"
	btn_kr.text = "KOR"
	if row_font: btn_kr.add_theme_font_override("font", row_font)
	btn_kr.add_theme_font_size_override("font_size", 13)
	btn_kr.add_theme_constant_override("outline_size", 1)
	btn_kr.add_theme_color_override("font_outline_color", Color.BLACK)
	btn_kr.add_theme_stylebox_override("focus", lang_focus)
	btn_kr.add_theme_stylebox_override("hover", StyleBoxEmpty.new())

	btn_kr.pressed.connect(func(): _on_language_toggle("KR"))
	toggle_box.add_child(btn_kr)
	lang_btn_kr = btn_kr

	# Fixed-size stylebox baked once so runtime toggles never cause layout reflow
	var baked_style := StyleBoxFlat.new()
	baked_style.bg_color = Color(0, 0, 0, 0)
	baked_style.set_border_width_all(0)
	baked_style.content_margin_left = 6
	baked_style.content_margin_right = 6
	baked_style.content_margin_top = 2
	baked_style.content_margin_bottom = 2
	for b in [btn_en, btn_kr]:
		b.add_theme_stylebox_override("normal", baked_style)
		b.add_theme_stylebox_override("hover", baked_style)
		b.add_theme_stylebox_override("pressed", baked_style)

	# Insert into RightCol if two-column layout exists, otherwise right before Divider2
	var right_col = vbox.get_node_or_null("ColumnsHBox/RightCol")
	if right_col:
		var cat_sys = right_col.get_node_or_null("CatHeaderSystem")
		right_col.add_child(row)
		# Place RowLanguage right after CatHeaderSystem so it falls under SYSTEM
		if cat_sys:
			right_col.move_child(row, cat_sys.get_index() + 1)
	else:
		var divider2 = vbox.get_node_or_null("Divider2")
		if divider2:
			vbox.add_child(row)
			vbox.move_child(row, divider2.get_index())
		else:
			var back_btn = vbox.get_node_or_null("BackBtn")
			if back_btn:
				vbox.add_child(row)
				vbox.move_child(row, back_btn.get_index())
			else:
				vbox.add_child(row)

func _update_lang_toggle(is_kr: bool) -> void:
	# Color-only update — styleboxes are baked at build time, no layout reflow
	if lang_btn_en:
		lang_btn_en.add_theme_color_override("font_color",
			Color(1.0, 0.88, 0.3, 1.0) if not is_kr else Color(0.75, 0.75, 0.75, 0.45))
	if lang_btn_kr:
		lang_btn_kr.add_theme_color_override("font_color",
			Color(1.0, 0.88, 0.3, 1.0) if is_kr else Color(0.75, 0.75, 0.75, 0.45))

func _on_language_toggle(lang: String) -> void:
	GameState.language = lang
	GameState.save_settings()
	_apply_language(lang)

func _apply_language(lang: String) -> void:
	GameState.language = lang
	var is_kr := lang == "KR"
	var font: Font = galmuri_font if is_kr else kenney_font
	var body_font: Font = galmuri_font if is_kr else inter_font

	# ── Gameplay HUD (Galmuri11 22px matches Kenney Future 22px at 26px line height) ──
	if heat_label:
		if font: heat_label.add_theme_font_override("font", font)
		heat_label.add_theme_font_size_override("font_size", 22)
		if heat_val_label:
			if font: heat_val_label.add_theme_font_override("font", font)
			heat_val_label.add_theme_font_size_override("font_size", 22)
		_update_heat_display(heat_bar.value if heat_bar else target_heat, true)
	if water_label:
		water_label.text = "물" if is_kr else "WATER"
		if font: water_label.add_theme_font_override("font", font)
		water_label.add_theme_font_size_override("font_size", 26 if is_kr else 22)
	if ice_label:
		ice_label.text = "얼음 폭발" if is_kr else "ICE BURST"
		if font: ice_label.add_theme_font_override("font", font)
		ice_label.add_theme_font_size_override("font_size", 26 if is_kr else 22)
	if ice_count_label:
		if font: ice_count_label.add_theme_font_override("font", font)
		ice_count_label.add_theme_font_size_override("font_size", 13 if is_kr else 12)
	if catastrom_label:
		catastrom_label.text = "카타스트롬" if is_kr else "CATASTROM"
		if font: catastrom_label.add_theme_font_override("font", font)
		catastrom_label.add_theme_font_size_override("font_size", 26 if is_kr else 22)
	if ready_label:
		ready_label.text = "준비 완료!" if is_kr else "MAX READY!"
		if font: ready_label.add_theme_font_override("font", font)
		ready_label.add_theme_font_size_override("font_size", 14 if is_kr else 13)

	if tutorial_aim_label:
		tutorial_aim_label.text = "조준: 마우스 / 우측 스틱" if is_kr else "Aim: Mouse / Right Stick"
		if font: tutorial_aim_label.add_theme_font_override("font", font)
		tutorial_aim_label.add_theme_font_size_override("font_size", 22 if is_kr else 18)
	if tutorial_shoot_label:
		tutorial_shoot_label.text = "발사: 좌클릭 / RT" if is_kr else "Shoot: Left Click / RT"
		if font: tutorial_shoot_label.add_theme_font_override("font", font)
		tutorial_shoot_label.add_theme_font_size_override("font_size", 24 if is_kr else 20)

	if level_label:
		if GameState.is_survival_mode:
			level_label.text = "웨이브 %02d" % GameState.current_wave if is_kr else "WAVE %02d" % GameState.current_wave
		else:
			level_label.text = "레벨 %02d" % GameState.level if is_kr else "LVL %02d" % GameState.level
		if font: level_label.add_theme_font_override("font", font)
		level_label.add_theme_font_size_override("font_size", 22)
	if timer_label:
		if font: timer_label.add_theme_font_override("font", font)
		timer_label.add_theme_font_size_override("font_size", 22)
	if is_instance_valid(flying_timer_label) and flying_timer_label:
		if font: flying_timer_label.add_theme_font_override("font", font)
		flying_timer_label.add_theme_font_size_override("font_size", 22)
	if score_label:
		if font: score_label.add_theme_font_override("font", font)
		score_label.add_theme_font_size_override("font_size", 22)
		_update_score_display(display_score)
		
	if callout_label:
		if font: callout_label.add_theme_font_override("font", font)
		callout_label.add_theme_font_size_override("font_size", 42 if is_kr else 36)

	if wind_label and wind_label.label_settings:
		wind_label.label_settings.font = galmuri_font if is_kr else kenney_font
		wind_label.label_settings.font_size = 15 if is_kr else 16

	if wind_direction_label and wind_direction_label.label_settings:
		wind_direction_label.label_settings.font = inter_font if inter_font else galmuri_font
		wind_direction_label.label_settings.font_size = 14
		
	update_wind_indicator(_current_knots, _current_wind_direction, _current_wind_is_active)

	# ── Top-right labels (in HBoxContainer, sizes scaled to match visually) ──
	# (These buttons were moved to the pause menu, styled in _ready and translated below)

	# ── Settings panel ────────────────────────────────────────────────────────
	var settings_vbox = $HUD/SettingsScreen/CenterContainer/VBoxContainer
	if settings_title:
		settings_title.text = "설정" if is_kr else "SETTINGS"
		if font: settings_title.add_theme_font_override("font", font)
		settings_title.add_theme_font_size_override("font_size", 32)
		settings_title.add_theme_constant_override("outline_size", 3)
		settings_title.add_theme_color_override("font_outline_color", Color.BLACK)

	# Style separators cleanly to match the Credits screen
	var sep_style = StyleBoxLine.new()
	sep_style.color = Color(1.0, 0.88, 0.3, 0.35)
	sep_style.grow_begin = 0
	sep_style.grow_end = 0
	sep_style.thickness = 2
	sep_style.content_margin_top = 0
	sep_style.content_margin_bottom = 0
	if settings_vbox:
		for sep_name in ["Divider", "Divider2"]:
			var sep = settings_vbox.get_node_or_null(sep_name)
			if sep:
				sep.add_theme_stylebox_override("separator", sep_style)

	var controller_vbox = controller_screen.get_node_or_null("CenterContainer/VBoxContainer") if controller_screen else null
	if controller_vbox:
		for sep_name in ["Divider", "Divider2"]:
			var sep = controller_vbox.get_node_or_null(sep_name)
			if sep:
				sep.add_theme_stylebox_override("separator", sep_style)

	var achieves_vbox = achievements_screen.get_node_or_null("CenterContainer/VBoxContainer") if achievements_screen else null
	if achieves_vbox:
		for sep_name in ["Divider", "Divider2"]:
			var sep = achieves_vbox.get_node_or_null(sep_name)
			if sep:
				sep.add_theme_stylebox_override("separator", sep_style)

	var buffs_vbox = buffs_screen.get_node_or_null("CenterContainer/VBoxContainer") if buffs_screen else null
	if buffs_vbox:
		for sep_name in ["Divider", "Divider2"]:
			var sep = buffs_vbox.get_node_or_null(sep_name)
			if sep:
				sep.add_theme_stylebox_override("separator", sep_style)

	var pause_vbox = $HUD/pause_screen/ColorRect/CenterContainer/VBoxContainer
	if pause_vbox:
		var pause_div = pause_vbox.get_node_or_null("Divider")
		if pause_div:
			pause_div.add_theme_stylebox_override("separator", sep_style)

	# ── Restyle Lose Screen (fix HDR bleed and match design system) ──
	if lose_screen:
		var lose_bg = lose_screen.get_node_or_null("ColorRect")
		if lose_bg:
			# Fully opaque to block Supernova HDR bleed-through
			lose_bg.color = Color(0.02, 0.01, 0.05, 1.0)
			
		var lose_border = lose_screen.get_node_or_null("BorderPanel")
		if not lose_border:
			lose_border = lose_screen.get_node_or_null("LoseBorder")
		if not lose_border:
			lose_border = Panel.new()
			lose_border.name = "LoseBorder"
			lose_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lose_border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			lose_border.offset_left = 24
			lose_border.offset_top = 24
			lose_border.offset_right = -24
			lose_border.offset_bottom = -24
			lose_screen.add_child(lose_border)
			
		var b_style = StyleBoxFlat.new()
		b_style.bg_color = Color(0, 0, 0, 0)
		b_style.border_width_left = 2
		b_style.border_width_top = 2
		b_style.border_width_right = 2
		b_style.border_width_bottom = 2
		b_style.border_color = Color(1.0, 0.85, 0.2, 0.4)
		b_style.corner_radius_top_left = 8
		b_style.corner_radius_top_right = 8
		b_style.corner_radius_bottom_left = 8
		b_style.corner_radius_bottom_right = 8
		lose_border.add_theme_stylebox_override("panel", b_style)
		
		var lose_vbox = lose_screen.get_node_or_null("VBoxContainer")
		if not lose_vbox:
			lose_vbox = lose_screen.get_node_or_null("ColorRect/VBoxContainer")
		if lose_vbox:
			lose_vbox.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
			lose_vbox.add_theme_constant_override("separation", 24)
			lose_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
			
			for child in lose_vbox.get_children():
				if child is Label:
					child.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				elif child is BoxContainer:
					child.alignment = BoxContainer.ALIGNMENT_CENTER
			
			var hbox = lose_vbox.get_node_or_null("HBoxContainer")
			if hbox:
				var btns = hbox.get_children()
				for b in btns:
					hbox.remove_child(b)
					lose_vbox.add_child(b)
				hbox.name = "HBoxContainer_deleted"
				hbox.queue_free()
			
			for s in ["SpacerDivider", "Spacer2", "CenterContainer"]:
				var n = lose_vbox.get_node_or_null(s)
				if n:
					n.name = s + "_deleted" # Rename to avoid matching again if queried
					n.queue_free()
			
			if not lose_vbox.has_node("LoseDivider"):
				var hsep = HSeparator.new()
				hsep.name = "LoseDivider"
				hsep.add_theme_stylebox_override("separator", sep_style)
				lose_vbox.add_child(hsep)
				# Move it after the titles
				lose_vbox.move_child(hsep, 2)

	# ── Restyle Win Screen (match design system) ──
	if win_screen:
		var win_bg = win_screen.get_node_or_null("ColorRect")
		if win_bg:
			win_bg.color = Color(0.02, 0.01, 0.05, 1.0)
			
		var win_border = win_screen.get_node_or_null("BorderPanel")
		if not win_border:
			win_border = win_screen.get_node_or_null("WinBorder")
		if not win_border:
			win_border = Panel.new()
			win_border.name = "WinBorder"
			win_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
			win_border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			win_border.offset_left = 24
			win_border.offset_top = 24
			win_border.offset_right = -24
			win_border.offset_bottom = -24
			win_screen.add_child(win_border)
			
		var b_style = StyleBoxFlat.new()
		b_style.bg_color = Color(0, 0, 0, 0)
		b_style.border_width_left = 2
		b_style.border_width_top = 2
		b_style.border_width_right = 2
		b_style.border_width_bottom = 2
		b_style.border_color = Color(1.0, 0.85, 0.2, 0.4)
		b_style.corner_radius_top_left = 8
		b_style.corner_radius_top_right = 8
		b_style.corner_radius_bottom_left = 8
		b_style.corner_radius_bottom_right = 8
		win_border.add_theme_stylebox_override("panel", b_style)
		
		var win_vbox = win_screen.get_node_or_null("VBoxContainer")
		if not win_vbox:
			win_vbox = win_screen.get_node_or_null("ColorRect/VBoxContainer")
		if win_vbox:
			win_vbox.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
			win_vbox.add_theme_constant_override("separation", 24)
			win_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
			
			for child in win_vbox.get_children():
				if child is Label:
					child.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				elif child is BoxContainer:
					child.alignment = BoxContainer.ALIGNMENT_CENTER
			
			if not win_vbox.has_node("WinDivider"):
				var hsep = HSeparator.new()
				hsep.name = "WinDivider"
				hsep.add_theme_stylebox_override("separator", sep_style)
				win_vbox.add_child(hsep)
				# Move it after the title
				win_vbox.move_child(hsep, 1)

	# Style TitleIcon panels across all menus
	var icon_style = StyleBoxFlat.new()
	icon_style.bg_color = Color(0, 0, 0, 0)
	icon_style.border_color = Color(1.0, 0.85, 0.2, 0.4)
	icon_style.set_border_width_all(2)
	for icon_path in [
		"HUD/pause_screen/ColorRect/CenterContainer/VBoxContainer/TitleRow/TitleIcon",
		"HUD/SettingsScreen/CenterContainer/VBoxContainer/TitleRow/TitleIcon",
		"HUD/FiltersScreen/CenterContainer/VBoxContainer/TitleRow/TitleIcon",
		"HUD/CreditsScreen/CenterContainer/VBoxContainer/TitleRow/TitleIcon"
	]:
		var icon_panel = get_node_or_null(icon_path)
		if icon_panel:
			icon_panel.add_theme_stylebox_override("panel", icon_style)

	var row_texts_en := ["Music Volume", "Sound Effects", "Sensitivity", "Reduce Motion", "Vibration", "Fullscreen", "Gold Gun Skin", "Language"]
	var row_texts_kr := ["배경음악 볼륨", "효과음 볼륨", "마우스 감도", "화면 흔들림 감소", "진동", "전체 화면", "황금 무기 스킨", "언어"]
	var row_names    := ["RowBGM", "RowSFX", "RowSens", "RowMotion", "RowVibration", "RowFullscreen", "RowGoldSkin", "RowLanguage"]
	if settings_screen:
		for i in range(row_names.size()):
			var r = settings_screen.find_child(row_names[i], true, false)
			if r:
				var r_lbl = r.get_node_or_null("Label")
				if r_lbl:
					r_lbl.text = row_texts_kr[i] if is_kr else row_texts_en[i]
					if body_font: r_lbl.add_theme_font_override("font", body_font)
					r_lbl.add_theme_font_size_override("font_size", 16)
					r_lbl.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92, 0.95))
					r_lbl.add_theme_color_override("font_hover_color", Color(0.92, 0.92, 0.92, 0.95))
					r_lbl.add_theme_color_override("font_pressed_color", Color(0.92, 0.92, 0.92, 0.95))
					r_lbl.add_theme_color_override("font_focus_color", Color(0.92, 0.92, 0.92, 0.95))
					r_lbl.add_theme_color_override("font_disabled_color", Color(0.92, 0.92, 0.92, 0.95))
					r_lbl.add_theme_constant_override("outline_size", 2)
					r_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
					r_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

		# Toggle buttons & options under categories: body_font, 14px (even number system)
		for btn in [motion_check, vibration_check, fullscreen_check, gold_skin_check]:
			if btn:
				if body_font: btn.add_theme_font_override("font", body_font)
				btn.add_theme_font_size_override("font_size", 14)

		if lang_btn_en and body_font:
			lang_btn_en.add_theme_font_override("font", body_font)
			lang_btn_en.add_theme_font_size_override("font_size", 14)
		if lang_btn_kr and body_font:
			lang_btn_kr.add_theme_font_override("font", body_font)
			lang_btn_kr.add_theme_font_size_override("font_size", 14)
		var lang_row = settings_screen.find_child("RowLanguage", true, false)
		if lang_row:
			var sep = lang_row.get_node_or_null("ToggleBox/Sep")
			if sep and body_font:
				sep.add_theme_font_override("font", body_font)
				sep.add_theme_font_size_override("font_size", 14)

		# Categorized Section Badges (14px even number system)
		var cur_font = galmuri_font if is_kr else kenney_font
		if settings_cat_audio_lbl:
			settings_cat_audio_lbl.text = "오디오" if is_kr else "AUDIO"
			if cur_font: settings_cat_audio_lbl.add_theme_font_override("font", cur_font)
			settings_cat_audio_lbl.add_theme_font_size_override("font_size", 14)
		if settings_cat_gameplay_lbl:
			settings_cat_gameplay_lbl.text = "조작 및 편의" if is_kr else "GAMEPLAY & CONTROLS"
			if cur_font: settings_cat_gameplay_lbl.add_theme_font_override("font", cur_font)
			settings_cat_gameplay_lbl.add_theme_font_size_override("font_size", 14)
		if settings_cat_display_lbl:
			settings_cat_display_lbl.text = "화면" if is_kr else "DISPLAY"
			if cur_font: settings_cat_display_lbl.add_theme_font_override("font", cur_font)
			settings_cat_display_lbl.add_theme_font_size_override("font_size", 14)
		if settings_cat_system_lbl:
			settings_cat_system_lbl.text = "시스템" if is_kr else "SYSTEM"
			if cur_font: settings_cat_system_lbl.add_theme_font_override("font", cur_font)
			settings_cat_system_lbl.add_theme_font_size_override("font_size", 14)

		for val_lbl in [bgm_val_lbl, sfx_val_lbl, sens_val_lbl]:
			if val_lbl and body_font:
				val_lbl.add_theme_font_override("font", body_font)
				val_lbl.add_theme_font_size_override("font_size", 14)

	for btn in [settings_back_btn]:
		if btn:
			btn.text = "뒤로" if is_kr else "BACK"
			if font: btn.add_theme_font_override("font", font)

	if settings_prompt:
		settings_prompt.text = "닫으려면 ESC를 누르세요" if is_kr else "PRESS ESC TO CLOSE"
		if font: settings_prompt.add_theme_font_override("font", font)

	# ── Filters panel ─────────────────────────────────────────────────────────
	if filters_title:
		filters_title.text = "필터" if is_kr else "FILTERS"
		if font: filters_title.add_theme_font_override("font", font)
		filters_title.add_theme_font_size_override("font_size", 32)
		filters_title.add_theme_constant_override("outline_size", 4)
		filters_title.add_theme_color_override("font_outline_color", Color.BLACK)
	if filters_prompt:
		filters_prompt.text = "닫으려면 ESC를 누르세요" if is_kr else "PRESS ESC TO CLOSE"
		if font: filters_prompt.add_theme_font_override("font", font)
	if filters_back_btn:
		filters_back_btn.text = "뒤로" if is_kr else "BACK"
		if font: filters_back_btn.add_theme_font_override("font", font)

	var filter_vbox = filters_screen.get_node_or_null("CenterContainer/VBoxContainer") if filters_screen else null
	if filter_vbox:
		var filter_labels = {
			"RowColorDepth": "레트로 색상" if is_kr else "Retro Colors",
			"RowDithering": "디더링" if is_kr else "Dithering",
			"RowPS1": "PS1 셰이딩" if is_kr else "PS1 Shading",
			"RowHeatwave": "폭염 1984" if is_kr else "Heatwave 1984"
		}
		for r_name in filter_labels:
			var r = filter_vbox.get_node_or_null(r_name)
			if r:
				var r_lbl = r.get_node_or_null("Label")
				if r_lbl:
					r_lbl.text = filter_labels[r_name]
					if body_font: r_lbl.add_theme_font_override("font", body_font)
					r_lbl.add_theme_font_size_override("font_size", 16)
					r_lbl.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92, 0.95))
					r_lbl.add_theme_color_override("font_hover_color", Color(0.92, 0.92, 0.92, 0.95))
					r_lbl.add_theme_color_override("font_pressed_color", Color(0.92, 0.92, 0.92, 0.95))
					r_lbl.add_theme_color_override("font_focus_color", Color(0.92, 0.92, 0.92, 0.95))
					r_lbl.add_theme_color_override("font_disabled_color", Color(0.92, 0.92, 0.92, 0.95))
					r_lbl.add_theme_constant_override("outline_size", 2)
					r_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
					r_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				var r_btn = r.get_node_or_null("Check")
				if r_btn:
					if body_font: r_btn.add_theme_font_override("font", body_font)
					r_btn.add_theme_font_size_override("font_size", 14)

		for sep_name in ["Divider", "Divider2"]:
			var sep = filter_vbox.get_node_or_null(sep_name)
			if sep:
				sep.add_theme_stylebox_override("separator", sep_style)

	# ── Credits panel ─────────────────────────────────────────────────────────
	if credits_title:
		credits_title.text = "크레딧" if is_kr else "CREDITS"
		if font: credits_title.add_theme_font_override("font", font)
		credits_title.add_theme_font_size_override("font_size", 32)
		credits_title.add_theme_constant_override("outline_size", 4)
		credits_title.add_theme_color_override("font_outline_color", Color.BLACK)

	# Style separators cleanly
	sep_style = StyleBoxLine.new()
	sep_style.color = Color(1.0, 0.88, 0.3, 0.35)
	sep_style.grow_begin = 0
	sep_style.grow_end = 0
	sep_style.thickness = 2
	sep_style.content_margin_top = 0
	sep_style.content_margin_bottom = 0
	for sep_name in ["Divider", "Divider2"]:
		var sep = credits_vbox.get_node_or_null(sep_name)
		if sep:
			sep.add_theme_stylebox_override("separator", sep_style)

	# Style the credits content dynamically with clear text hierarchy and sizing
	var scroll_area = credits_vbox.get_node_or_null("ScrollArea")
	if scroll_area:
		var credits_list = scroll_area.get_node_or_null("CreditsList")
		if credits_list:
			# Translate headers and specific roles
			var hdr_core = credits_list.get_node_or_null("HdrCore")
			if hdr_core: hdr_core.text = "주요 팀원" if is_kr else "CORE TEAM"
			var hdr_3d = credits_list.get_node_or_null("Hdr3D")
			if hdr_3d: hdr_3d.text = "3D 모델" if is_kr else "3D MODELS"
			var hdr_tex = credits_list.get_node_or_null("HdrTextures")
			if hdr_tex: hdr_tex.text = "텍스처" if is_kr else "TEXTURES"
			var hdr_audio = credits_list.get_node_or_null("HdrAudio")
			if hdr_audio: hdr_audio.text = "오디오" if is_kr else "AUDIO"
			var hdr_engine = credits_list.get_node_or_null("HdrEngine")
			if hdr_engine: hdr_engine.text = "엔진" if is_kr else "ENGINE"
			var hdr_ui = credits_list.get_node_or_null("HdrUI")
			if hdr_ui: hdr_ui.text = "UI 및 폰트" if is_kr else "UI & FONTS"
			var hdr_env = credits_list.get_node_or_null("HdrEnv")
			if hdr_env: hdr_env.text = "환경" if is_kr else "ENVIRONMENT"
			var hdr_special = credits_list.get_node_or_null("HdrSpecial")
			if hdr_special: hdr_special.text = "특별한 감사" if is_kr else "SPECIAL THANKS"

			var itm_core1 = credits_list.get_node_or_null("ItmCore1")
			if itm_core1: itm_core1.text = "Ash J  ·  게임 기획 및 디렉션" if is_kr else "Ash J  ·  Product Design & Direction"
			var itm_core2 = credits_list.get_node_or_null("ItmCore2")
			if itm_core2: itm_core2.text = "Ivy  ·  UI 및 시각 디자인" if is_kr else "Ivy  ·  UI & Visual Designer"
			var itm_special1 = credits_list.get_node_or_null("ItmSpecial1")
			if itm_special1: itm_special1.text = "Yodi (요디님) & 카카오톡 디자인 클럽  ·  초기 콘셉트 영감 제공" if is_kr else "Yodi (요디님) & Kakao based Design Club  ·  Original Concept Inspiration"

			var itm_3d1 = credits_list.get_node_or_null("Itm3D1")
			if itm_3d1: itm_3d1.text = "3D 총기 모델 (3D Blaster)  ·  Kenney  ·  CC0" if is_kr else "3D Blaster (Gun Model)  ·  Kenney  ·  CC0"
			var itm_3d2 = credits_list.get_node_or_null("Itm3D2")
			if itm_3d2: itm_3d2.text = "3D 태양 모델 (PS1 Style Low Poly Sun)  ·  albert_buscio (Sketchfab)  ·  CC0" if is_kr else "PS1 Style Low Poly Sun  ·  albert_buscio (Sketchfab)  ·  CC0"
			var itm_3d3 = credits_list.get_node_or_null("Itm3D3")
			if itm_3d3: itm_3d3.text = "3D 무기 모델 (구미호 버스터 IX - 포격 & 검 모드)  ·  절차적 파이썬 glTF  ·  오픈소스" if is_kr else "3D Weapon Model (Kitsune Buster IX - Cannon & Blade)  ·  Procedural Python glTF  ·  Open Source"
			var itm_3d4 = credits_list.get_node_or_null("Itm3D4")
			if itm_3d4: itm_3d4.text = "3D 모델 - 태양 궤도 아이 드론 (\"헬리오스 드론\")  ·  절차적 파이썬 glTF 합성  ·  오픈소스" if is_kr else "3D Model - Solar Eye Drone (\"Helios Drone\")  ·  Procedural Python glTF Synthesis  ·  Open Source"

			var itm_tex1 = credits_list.get_node_or_null("ItmTextures1")
			if itm_tex1: itm_tex1.text = "모래 텍스처 (Coast Sand 01)  ·  Poly Haven  ·  CC0" if is_kr else "Coast Sand 01  ·  Poly Haven  ·  CC0"

			var itm_audio1 = credits_list.get_node_or_null("ItmAudio1")
			if itm_audio1: itm_audio1.text = "SFX - 물총 발사음  ·  belanhud (Freesound)  ·  CC0" if is_kr else "SFX - Water Gun Shot  ·  belanhud (Freesound)  ·  CC0"
			var itm_audio2 = credits_list.get_node_or_null("ItmAudio2")
			if itm_audio2: itm_audio2.text = "SFX - 40가지 CC0 물/물결 효과음  ·  OpenGameArt  ·  CC0" if is_kr else "SFX - 40 CC0 Water SFX  ·  OpenGameArt  ·  CC0"
			var itm_audio3 = credits_list.get_node_or_null("ItmAudio3")
			if itm_audio3: itm_audio3.text = "SFX - UI 오디오 팩  ·  Kenney  ·  CC0" if is_kr else "SFX - UI Audio Pack  ·  Kenney  ·  CC0"
			var itm_audio4 = credits_list.get_node_or_null("ItmAudio4")
			if itm_audio4: itm_audio4.text = "SFX - 갈매기 앰비언스  ·  Half-Life  ·  모드 에셋" if is_kr else "SFX - Seagull Ambiance  ·  Half-Life  ·  Mod Asset"
			var itm_audio5 = credits_list.get_node_or_null("ItmAudio5")
			if itm_audio5: itm_audio5.text = "SFX - 카타스트롬 덩크  ·  Dual Mare Capsem Sound  ·  공정 이용 (팬 프로젝트)" if is_kr else "SFX - Catastrom Dunk  ·  Dual Mare Capsem Sound  ·  Fair Use (Fan Project)"
			var itm_audio6 = credits_list.get_node_or_null("ItmAudio6")
			if itm_audio6: itm_audio6.text = "SFX - PS1 스타일 신스 부팅 오디오  ·  nihilanth217 (SampleFocus)  ·  표준 라이선스" if is_kr else "SFX - PS1 Style Synth Boot Audio  ·  nihilanth217 (SampleFocus)  ·  Standard License"
			var itm_audio7 = credits_list.get_node_or_null("ItmAudio7")
			if itm_audio7: itm_audio7.text = "SFX - 초신성 충돌 오디오 (안전 배포용)  ·  Uzbazur (Freesound)  ·  CC0" if is_kr else "SFX - Supernova Impact Audio (Safe Export)  ·  Uzbazur (Freesound)  ·  CC0"
			var itm_audio8 = credits_list.get_node_or_null("ItmAudio8")
			if itm_audio8: itm_audio8.text = "SFX - 심장 박동음 (죽음의 문턱)  ·  Wikimedia Commons  ·  퍼블릭 도메인" if is_kr else "SFX - Heartbeat (Death's Door)  ·  Wikimedia Commons  ·  Public Domain"
			var itm_audio9 = credits_list.get_node_or_null("ItmAudio9")
			if itm_audio9: itm_audio9.text = "SFX - 빈 탱크 클릭음  ·  절차적 파이썬 스크립트 합성  ·  오픈소스" if is_kr else "SFX - Empty Tank Click  ·  Procedural Python Script Synthesis  ·  Open Source"
			var itm_audio10 = credits_list.get_node_or_null("ItmAudio10")
			if itm_audio10: itm_audio10.text = "SFX - 얼음 발사음  ·  urupin (Freesound)  ·  CC0" if is_kr else "SFX - Ice Shoot  ·  urupin (Freesound)  ·  CC0"
			var itm_audio11 = credits_list.get_node_or_null("ItmAudio11")
			if itm_audio11: itm_audio11.text = "SFX - 얼음 피격음  ·  antonsoederberg (Freesound)  ·  CC0" if is_kr else "SFX - Ice Hit  ·  antonsoederberg (Freesound)  ·  CC0"
			var itm_audio12 = credits_list.get_node_or_null("ItmAudio12")
			if itm_audio12: itm_audio12.text = "SFX - 바다 파도 앰비언스  ·  CC0" if is_kr else "SFX - Ocean Waves Ambient  ·  CC0"
			var itm_audio13 = credits_list.get_node_or_null("ItmAudio13")
			if itm_audio13: itm_audio13.text = "SFX - 실드 파괴음  ·  IgnasD (OpenGameArt)  ·  CC0" if is_kr else "SFX - Shield Shatter  ·  IgnasD (OpenGameArt)  ·  CC0"
			var itm_audio14 = credits_list.get_node_or_null("ItmAudio14")
			if itm_audio14: itm_audio14.text = "SFX - 실드 생성음  ·  bart (OpenGameArt)  ·  CC0" if is_kr else "SFX - Shield Materialize  ·  bart (OpenGameArt)  ·  CC0"
			var itm_audio15 = credits_list.get_node_or_null("ItmAudio15")
			if itm_audio15: itm_audio15.text = "SFX - 실드 튕김음  ·  OpenGameArt  ·  CC0" if is_kr else "SFX - Shield Deflection  ·  OpenGameArt  ·  CC0"
			var itm_audio16 = credits_list.get_node_or_null("ItmAudio16")
			if itm_audio16: itm_audio16.text = "SFX - 신성의 각성 활성화음  ·  TheLittleCrow (Freesound)  ·  CC0" if is_kr else "SFX - Celestial Awakening Activation  ·  TheLittleCrow (Freesound)  ·  CC0"
			var itm_audio17 = credits_list.get_node_or_null("ItmAudio17")
			if itm_audio17: itm_audio17.text = "SFX - 신성의 각성 비활성화음  ·  bevibeldesign (Freesound)  ·  CC0" if is_kr else "SFX - Celestial Awakening Deactivation  ·  bevibeldesign (Freesound)  ·  CC0"
			var itm_audio18 = credits_list.get_node_or_null("ItmAudio18")
			if itm_audio18: itm_audio18.text = "SFX - 신성의 참격 효과음  ·  Nomagician (Freesound)  ·  CC0" if is_kr else "SFX - Celestial Blade Slash  ·  Nomagician (Freesound)  ·  CC0"
			var itm_audio19 = credits_list.get_node_or_null("ItmAudio19")
			if itm_audio19: itm_audio19.text = "SFX - 전술 모드 전환 효과음  ·  Kenney  ·  CC0" if is_kr else "SFX - Tactical Mode Switch  ·  Kenney  ·  CC0"
			var itm_audio20 = credits_list.get_node_or_null("ItmAudio20")
			if itm_audio20: itm_audio20.text = "SFX - 드론 금속성 타격음 4종  ·  rubberduck (OpenGameArt)  ·  CC0" if is_kr else "SFX - Drone Metallic Impacts (4 variations)  ·  rubberduck (OpenGameArt)  ·  CC0"
			var itm_audio21 = credits_list.get_node_or_null("ItmAudio21")
			if itm_audio21: itm_audio21.text = "SFX - 드론 기계 파열 및 유리 분쇄음  ·  rubberduck (OpenGameArt)  ·  CC0" if is_kr else "SFX - Drone Mechanical Shatter & Glass Fragmentation  ·  rubberduck (OpenGameArt)  ·  CC0"
			var itm_audio22 = credits_list.get_node_or_null("ItmAudio22")
			if itm_audio22: itm_audio22.text = "SFX - 구미호 검 발도 및 참격음  ·  artisticdude (OpenGameArt)  ·  CC0" if is_kr else "SFX - Kitsune Blade Draw & Melee Clashes  ·  artisticdude (OpenGameArt)  ·  CC0"
			var itm_audio23 = credits_list.get_node_or_null("ItmAudio23")
			if itm_audio23: itm_audio23.text = "SFX - 드라이버 버클 체결 및 캐논 잠금음  ·  OpenGameArt  ·  CC0" if is_kr else "SFX - Tokusatsu Driver Lock & Cannon Lock  ·  OpenGameArt  ·  CC0"
			var itm_audio24 = credits_list.get_node_or_null("ItmAudio24")
			if itm_audio24: itm_audio24.text = "SFX - 오버드라이브 경보 및 황금 방어막 앰비언스  ·  Kenney  ·  CC0" if is_kr else "SFX - Overdrive Alarm & Golden Forcefield Hum  ·  Kenney  ·  CC0"
			var itm_audio25 = credits_list.get_node_or_null("ItmAudio25")
			if itm_audio25: itm_audio25.text = "SFX - 퍽 카드 드래프트, 호버 및 선택 효과음  ·  Kenney  ·  CC0" if is_kr else "SFX - Rogue-lite Perk Draft, Hover & Select  ·  Kenney  ·  CC0"

			var itm_engine_logo = credits_list.get_node_or_null("ItmEngineLogo")
			if itm_engine_logo: itm_engine_logo.text = "고도 엔진 로고 및 브랜딩  ·  Andrea Calabró (Godot Foundation)  ·  CC BY 4.0" if is_kr else "Godot Engine Logo & Branding  ·  Andrea Calabró (Godot Foundation)  ·  CC BY 4.0"

			var itm_ui1 = credits_list.get_node_or_null("ItmUI1")
			if itm_ui1: itm_ui1.text = "UI Pack Adventure  ·  Kenney  ·  CC0" if is_kr else "Kenney UI Pack Adventure  ·  kenney.nl  ·  CC0"
			var itm_ui1b = credits_list.get_node_or_null("ItmUI1b")
			if itm_ui1b: itm_ui1b.text = "메뉴 및 업적 아이콘  ·  Game-icons.net  ·  CC BY 3.0" if is_kr else "Menu & Achievement Icons  ·  Game-icons.net  ·  CC BY 3.0"
			var itm_ui1e = credits_list.get_node_or_null("ItmUI1e")
			if itm_ui1e: itm_ui1e.text = "UI 및 퍽 벡터 아이콘  ·  Game-icons.net (Lorc, Delapouite)  ·  CC BY 3.0" if is_kr else "UI & Perk Vector Icons  ·  Game-icons.net (Lorc, Delapouite)  ·  CC BY 3.0"
			var itm_ui1c = credits_list.get_node_or_null("ItmUI1c")
			if itm_ui1c: itm_ui1c.text = "컨트롤러 SVGs  ·  Oscar Nilsson  ·  CC0" if is_kr else "Controller SVGs  ·  Oscar Nilsson  ·  CC0"
			var itm_ui1d = credits_list.get_node_or_null("ItmUI1d")
			if itm_ui1d: itm_ui1d.text = "HUD 미터 아이콘  ·  Yudhi Restu Pebriyanto, Jaya99, balyanbinmalkan (Noun Project)  ·  CC BY 3.0" if is_kr else "HUD Meter Icons  ·  Yudhi Restu Pebriyanto, Jaya99, balyanbinmalkan (Noun Project)  ·  CC BY 3.0"
			var itm_ui2 = credits_list.get_node_or_null("ItmUI2")
			if itm_ui2: itm_ui2.text = "폰트 - Kenney Future  ·  Kenney  ·  CC0" if is_kr else "Kenney Future Font  ·  kenney.nl  ·  CC0"
			var itm_ui3 = credits_list.get_node_or_null("ItmUI3")
			if itm_ui3: itm_ui3.text = "한국어 폰트 - Galmuri11  ·  quiple  ·  SIL OFL" if is_kr else "Galmuri11 (Korean Font)  ·  quiple  ·  SIL OFL"
			var itm_ui3b = credits_list.get_node_or_null("ItmUI3b")
			if itm_ui3b: itm_ui3b.text = "영어 본문 폰트 - Inter  ·  Rasmus Andersson  ·  SIL OFL" if is_kr else "Inter Font (Body Text)  ·  Rasmus Andersson  ·  SIL OFL"
			var itm_ui4 = credits_list.get_node_or_null("ItmUI4")
			if itm_ui4: itm_ui4.text = "무기 선택 휠 UI  ·  절차적 GDScript Draw API" if is_kr else "Weapon Wheel UI  ·  Procedural GDScript Draw API"
			var itm_ui5 = credits_list.get_node_or_null("ItmUI5")
			if itm_ui5: itm_ui5.text = "동적 무기 조준선  ·  절차적 GDScript Draw API" if is_kr else "Dynamic Weapon Crosshairs  ·  Procedural GDScript Draw API"
			var itm_ui6 = credits_list.get_node_or_null("ItmUI6")
			if itm_ui6: itm_ui6.text = "UI - 신성의 성광 미터 아이콘  ·  수작업 SVG 벡터 아이콘  ·  CC0" if is_kr else "UI - Celestial Starburst Meter Icon  ·  Hand-crafted SVG Vector Icon  ·  CC0"

			var itm_env = credits_list.get_node_or_null("ItmEnv")
			if itm_env: itm_env.text = "식물 및 바위 (Ultimate Stylized Nature)  ·  Quaternius  ·  CC0" if is_kr else "Ultimate Stylized Nature  ·  Quaternius  ·  CC0"
			var itm_sky_shader = credits_list.get_node_or_null("ItmSkyShader")
			if itm_sky_shader: itm_sky_shader.text = "양식화된 하늘 셰이더  ·  MinionsArt  ·  CC0" if is_kr else "Stylized Sky Shader  ·  MinionsArt  ·  CC0"
			var itm_clouds = credits_list.get_node_or_null("ItmClouds")
			if itm_clouds: itm_clouds.text = "절차적 3D 구름  ·  수작업 GDScript 드리프트 하늘 레이어" if is_kr else "Procedural 3D Low-Poly Clouds  ·  Drifting Sky Layer"
			var itm_seagulls = credits_list.get_node_or_null("ItmSeagulls")
			if itm_seagulls: itm_seagulls.text = "절차적 3D 갈매기  ·  수작업 GDScript 수평선 비행 레이어" if is_kr else "Procedural 3D Low-Poly Seagulls  ·  Horizon Aviary Layer"
			var itm_water_shader = credits_list.get_node_or_null("ItmWaterShader")
			if itm_water_shader: itm_water_shader.text = "양식화된 물 셰이더  ·  Jtfinlay  ·  MIT" if is_kr else "Stylized Water Shader  ·  Jtfinlay  ·  MIT"
			var itm_catastrom_icon = credits_list.get_node_or_null("ItmCatastromIcon")
			if itm_catastrom_icon: itm_catastrom_icon.text = "UI 아이콘 - 카타스트롬  ·  pandora0226 (DeviantArt)  ·  CC BY-NC-ND 3.0" if is_kr else "UI Icon - Catastrom Powerup  ·  pandora0226 (DeviantArt)  ·  CC BY-NC-ND 3.0"
			var itm_haze_shader = credits_list.get_node_or_null("ItmHazeShader")
			if itm_haze_shader: itm_haze_shader.text = "열기 왜곡 화면 효과  ·  MinionsArt  ·  CC0" if is_kr else "Heat Haze Screen Distortion  ·  MinionsArt  ·  CC0"
			var itm_mirage = credits_list.get_node_or_null("ItmMirage")
			if itm_mirage: itm_mirage.text = "열기 신기루 연출  ·  절차적 반투명 재질 및 Tween" if is_kr else "Heat Mirage Mechanic  ·  Procedural Translucent Materials & Tweens"
			var itm_fireflies = credits_list.get_node_or_null("ItmFireflies")
			if itm_fireflies: itm_fireflies.text = "반딧불이 및 벌레  ·  절차적 GDScript ArrayMesh" if is_kr else "Fireflies & Bugs  ·  Procedural GDScript ArrayMesh"

			var itm_ice_vfx = credits_list.get_node_or_null("ItmIceVFX")
			if itm_ice_vfx: itm_ice_vfx.text = "VFX - 얼음 폭발 발사체 및 입자 효과  ·  절차적 Godot 기본 도형" if is_kr else "VFX - Ice Blast Projectile & Particles  ·  Procedural Godot Primitives"
			var itm_magma = credits_list.get_node_or_null("ItmMagmaDebris")
			if itm_magma: itm_magma.text = "VFX - 물리적 마그마 파편  ·  Quaternius Rock Models 및 Godot RigidBody3D" if is_kr else "VFX - Physical Magma Debris  ·  Quaternius Rock Models & RigidBody3D"
			var itm_solar_wind = credits_list.get_node_or_null("ItmSolarWind")
			if itm_solar_wind: itm_solar_wind.text = "VFX 및 오디오 - 태양풍  ·  절차적 파티클 및 AudioStreamGenerator" if is_kr else "VFX & Audio - Solar Wind Hazard  ·  Procedural Particles & Synth"
			var itm_stream_combo = credits_list.get_node_or_null("ItmStreamCombo")
			if itm_stream_combo: itm_stream_combo.text = "물줄기 콤보 UI 및 태양 표정  ·  절차적 GDScript 및 Godot Image API" if is_kr else "Stream Combo UI & Sun Expressions  ·  Procedural GDScript & Image API"
			var itm_shield_vfx = credits_list.get_node_or_null("ItmShieldVFX")
			if itm_shield_vfx: itm_shield_vfx.text = "VFX - 태양 플레어 실드 및 튕김 연출  ·  절차적 프레넬 셰이더 및 외곽 튕김 파티클" if is_kr else "VFX - Solar Flare Shield & Deflection Ripple  ·  Procedural Fresnel Shader & Outward Splash Particles"
			var itm_boot_splash = credits_list.get_node_or_null("ItmBootSplash")
			if itm_boot_splash: itm_boot_splash.text = "부트 스플래시 프레임 및 커튼 연출  ·  절차적 CanvasItem 드로잉 및 벡터 애니메이션" if is_kr else "Boot Splash Frame & Curtain Reveal  ·  Procedural CanvasItem Drawing & Vector Animation"
			var itm_coronal_halo = credits_list.get_node_or_null("ItmCoronalHalo")
			if itm_coronal_halo: itm_coronal_halo.text = "VFX - 대기 코로나 헤일로 및 동심원 열파  ·  절차적 무음영 가산 셰이더" if is_kr else "VFX - Coronal Halo & Heat Ripples  ·  Procedural Additive Shader"
			var itm_ember_burst = credits_list.get_node_or_null("ItmEmberBurst")
			if itm_ember_burst: itm_ember_burst.text = "VFX - 태양 플레어 요격 골든 엠버 팝  ·  절차적 골든 파티클 및 블룸" if is_kr else "VFX - Flare Interception Ember Burst  ·  Procedural Golden Particles & Bloom"
			var itm_stats_plates = credits_list.get_node_or_null("ItmStatsPlates")
			if itm_stats_plates: itm_stats_plates.text = "UI - 기록 및 업적 아이콘 플레이트  ·  절차적 레트로 플랫 플레이트 및 변조 아이콘" if is_kr else "UI - Stats & Achievement Icon Plates  ·  Procedural Retro Plates & Modulated Icons"
			var itm_celestial_tails = credits_list.get_node_or_null("ItmCelestialTails")
			if itm_celestial_tails: itm_celestial_tails.text = "VFX - 신성의 각성 9미 수류 리본  ·  절차적 3D 지오메트리 및 다중 옥타브 파동" if is_kr else "VFX - Celestial Awakening 9-Tail Hydro-Ribbons  ·  Procedural 3D Geometry & Waves"
			var itm_celestial_cannon = credits_list.get_node_or_null("ItmCelestialCannon")
			if itm_celestial_cannon: itm_celestial_cannon.text = "VFX - 9갈래 집중 수류포 & 창조 오라  ·  절차적 나선 볼텍스 및 플레어 왜곡" if is_kr else "VFX - 9-Stream Converging Cannon & Creation Aura  ·  Procedural Helical Vortex & Flare Deflection"
			var itm_celestial_blade = credits_list.get_node_or_null("ItmCelestialBlade")
			if itm_celestial_blade: itm_celestial_blade.text = "VFX - 신성의 수류검 및 검신 리본  ·  절차적 메시 수류 칼집 및 나선 궤도" if is_kr else "VFX - Celestial Hydro-Blade & Water Cutting  ·  Procedural Mesh Sheath & Orbiting Spirals"
			var itm_celestial_ethereal = credits_list.get_node_or_null("ItmCelestialEthereal")
			if itm_celestial_ethereal: itm_celestial_ethereal.text = "VFX - 영역 분할 3D 후처리 셰이더  ·  스플릿 토닝, 변신 충격파 및 아나모픽 플레어" if is_kr else "VFX - Ethereal Domain 3D Post-Process Shader  ·  Split-Toning, Henshin Shockwave & Anamorphic Flares"
			var itm_celestial_vignette = credits_list.get_node_or_null("ItmCelestialVignette")
			if itm_celestial_vignette: itm_celestial_vignette.text = "VFX - 신성의 방사형 에너지 비네트 셰이더  ·  절차적 에너지 펄스 및 스타더스트 입자" if is_kr else "VFX - Celestial Radial Energy Vignette Shader  ·  Procedural Energy Pulsing & Stardust Motes"
			var itm_foxfire_wave = credits_list.get_node_or_null("ItmFoxfireWave")
			if itm_foxfire_wave: itm_foxfire_wave.text = "VFX - 신성의 여우불 참격 검기  ·  ImmediateMesh 초승달 화염 및 스파크 궤적" if is_kr else "VFX - Celestial Foxfire Slash Wave  ·  ImmediateMesh Flame Crescent & Trailing Spark Embers"
			var itm_solar_drone_vfx = credits_list.get_node_or_null("ItmSolarDroneVFX")
			if itm_solar_drone_vfx: itm_solar_drone_vfx.text = "VFX - 태양 궤도 아이 드론 군체 및 3단계 과열 전이  ·  절차적 타원 궤도 역학 및 셰이더" if is_kr else "VFX - Solar Eye Drone Swarm & 3-Tier Overheat  ·  Procedural Orbital Dynamics & Shaders"

			var itm_disclaimer = credits_list.get_node_or_null("ItmDisclaimer")
			if itm_disclaimer:
				itm_disclaimer.text = "*면책 조항: 가면라이더 및 관련 캐릭터(가면라이더 제츠 및 가면라이더 기츠 포함)는 토에이 주식회사 및 이시모리 프로덕션의 자산입니다. 본 게임은 비영리 팬 제작물이며 토에이의 공식 인가를 받지 않았습니다." if is_kr else "*Disclaimer: Kamen Rider and related characters (including Kamen Rider Zeztz & Kamen Rider Geats) are the property of Toei Company, Ltd. and Ishimori Productions. This game is a non-profit, unofficial fan work and is not affiliated with or endorsed by Toei Company."

			for child in credits_list.get_children():
					if child is Label:
						var is_header = child.name.begins_with("Hdr")
						var is_disclaimer = child.name == "ItmDisclaimer"
						if is_header:
							if font: child.add_theme_font_override("font", font)
						else:
							if body_font: child.add_theme_font_override("font", body_font)
						child.add_theme_font_size_override("font_size", 20 if is_header else (12 if is_disclaimer else 15))
						# Outline and colors
						child.add_theme_constant_override("outline_size", 3 if is_header else (1 if is_disclaimer else 2))
						child.add_theme_color_override("font_outline_color", Color.BLACK)
						if is_header:
							child.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
							child.add_theme_color_override("font_hover_color", Color(1.0, 0.85, 0.2, 1.0))
							child.add_theme_color_override("font_pressed_color", Color(1.0, 0.85, 0.2, 1.0))
							child.add_theme_color_override("font_focus_color", Color(1.0, 0.85, 0.2, 1.0))
							child.add_theme_color_override("font_disabled_color", Color(1.0, 0.85, 0.2, 1.0))
						elif is_disclaimer:
							child.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75, 0.7))
						else:
							child.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92, 0.9))

	for btn in [credits_back_btn]:
		if btn:
			btn.text = "뒤로" if is_kr else "BACK"
			if font: btn.add_theme_font_override("font", font)

	if credits_prompt:
		credits_prompt.text = "닫으려면 ESC를 누르세요" if is_kr else "PRESS ESC TO CLOSE"
		if font: credits_prompt.add_theme_font_override("font", font)

	# ── Win screen ────────────────────────────────────────────────────────────
	if win_title_lbl:
		win_title_lbl.text = "냉각 완료!" if is_kr else "COOLED DOWN!"
		if font: win_title_lbl.add_theme_font_override("font", font)
		win_title_lbl.add_theme_font_size_override("font_size", 56)
		win_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
		win_title_lbl.add_theme_constant_override("outline_size", 4)
		win_title_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	if win_level_lbl:
		# Note: The level text itself is usually updated at runtime, but we set font styles here.
		if font: win_level_lbl.add_theme_font_override("font", font)
		win_level_lbl.add_theme_font_size_override("font_size", 20 if is_kr else 18)
		win_level_lbl.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92, 0.95))
		win_level_lbl.add_theme_constant_override("outline_size", 2)
		win_level_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	if win_loading_lbl:
		win_loading_lbl.text = "다음 단계 로딩 중..." if is_kr else "NEXT LEVEL LOADING..."
		if font: win_loading_lbl.add_theme_font_override("font", font)
		win_loading_lbl.add_theme_font_size_override("font_size", 16 if is_kr else 14)
		win_loading_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.95))
		win_loading_lbl.add_theme_constant_override("outline_size", 2)
		win_loading_lbl.add_theme_color_override("font_outline_color", Color.BLACK)

	# ── Lose screen & Phase 2 ─────────────────────────────────────────────────
	if lose_title_lbl:
		lose_title_lbl.text = "태양이 이겼습니다" if is_kr else "THE SUN WON"
		if font: lose_title_lbl.add_theme_font_override("font", font)
		lose_title_lbl.add_theme_font_size_override("font_size", 56)
		lose_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
		lose_title_lbl.add_theme_constant_override("outline_size", 4)
		lose_title_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	if lose_title2_lbl:
		lose_title2_lbl.hide()
	if lose_subtitle_lbl:
		lose_subtitle_lbl.text = "너무 뜨겁습니다" if is_kr else "TOO HOT TO HANDLE"
		if font: lose_subtitle_lbl.add_theme_font_override("font", font)
		lose_subtitle_lbl.add_theme_font_size_override("font_size", 20 if is_kr else 18)
		lose_subtitle_lbl.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92, 0.95))
		lose_subtitle_lbl.add_theme_constant_override("outline_size", 2)
		lose_subtitle_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	if lose_level_lbl:
		lose_level_lbl.hide()
	if lose_wave_time_lbl:
		lose_wave_time_lbl.hide()
	if retry_btn:
		retry_btn.text = "다시 시도" if is_kr else "RETRY"
		if font: retry_btn.add_theme_font_override("font", font)
	if menu_btn:
		menu_btn.text = "메인 메뉴" if is_kr else "MAIN MENU"
		if font: menu_btn.add_theme_font_override("font", font)
	if phase2_label:
		phase2_label.text = "2단계" if is_kr else "PHASE 2"
		if font: phase2_label.add_theme_font_override("font", font)
	if boss_telemetry_plate:
		_update_boss_shield_label(boss_active_drones, boss_total_drones, boss_active_drones == 0)
		if boss_has_harmonic:
			_update_harmonic_matrix_label(boss_active_tethers)
	if settings_back_btn:
		settings_back_btn.text = "뒤로" if is_kr else "BACK"
		if font: settings_back_btn.add_theme_font_override("font", font)
		
	if hud_weapon_crosshair:
		_update_weapon_hud(GameState.current_weapon_id)

	# ── Pause screen ──────────────────────────────────────────────────────────
	if pause_title:
		pause_title.text = "일시정지" if is_kr else "PAUSED"
		if font: pause_title.add_theme_font_override("font", font)
	if pause_resume_btn:
		pause_resume_btn.text = "계속하기" if is_kr else "RESUME"
		if font: pause_resume_btn.add_theme_font_override("font", font)
	if settings_btn:
		settings_btn.text = "설정" if is_kr else "SETTINGS"
		if font: settings_btn.add_theme_font_override("font", font)
	if filters_btn:
		filters_btn.text = "필터" if is_kr else "FILTERS"
		if font: filters_btn.add_theme_font_override("font", font)
	if controller_btn:
		controller_btn.text = "조작법" if is_kr else "CONTROLS"
		if font: controller_btn.add_theme_font_override("font", font)
	if controller_title:
		controller_title.text = "조작법" if is_kr else "CONTROLS"
	for row_name in ["KeyboardRow", "XboxRow"]:
		var prefix = "ESC" if row_name == "KeyboardRow" else "MENU"
		var leg_pause = controller_screen.get_node_or_null("CenterContainer/VBoxContainer/" + row_name + "/LegendColumn/LegPause/Label")
		if leg_pause:
			leg_pause.text = prefix + " - 일시정지" if is_kr else "MENU - PAUSE" if row_name == "XboxRow" else prefix + " - PAUSE"
			if font: leg_pause.add_theme_font_override("font", font)

		var prefix_weap = "TAB" if row_name == "KeyboardRow" else "LB"
		var leg_weapons = controller_screen.get_node_or_null("CenterContainer/VBoxContainer/" + row_name + "/LegendColumn/LegWeapons/Label")
		if leg_weapons:
			leg_weapons.text = prefix_weap + " - 무기 변경" if is_kr else "LB - WEAPONS" if row_name == "XboxRow" else prefix_weap + " - WEAPONS"
			if font: leg_weapons.add_theme_font_override("font", font)

		var prefix_ice = "R" if row_name == "KeyboardRow" else "LT"
		var leg_ice = controller_screen.get_node_or_null("CenterContainer/VBoxContainer/" + row_name + "/LegendColumn/LegIceBlast/Label")
		if leg_ice:
			leg_ice.text = prefix_ice + " - 얼음 폭발" if is_kr else prefix_ice + " - ICE BLAST"
			if font: leg_ice.add_theme_font_override("font", font)

		var prefix_cat = "F" if row_name == "KeyboardRow" else "RB"
		var leg_catastrom = controller_screen.get_node_or_null("CenterContainer/VBoxContainer/" + row_name + "/LegendColumn/LegCatastrom/Label")
		if leg_catastrom:
			leg_catastrom.text = prefix_cat + " - 파워 업" if is_kr else prefix_cat + " - POWER UP"
			if font: leg_catastrom.add_theme_font_override("font", font)

		var prefix_mode = "X" if row_name == "KeyboardRow" else "Y"
		var leg_mode = controller_screen.get_node_or_null("CenterContainer/VBoxContainer/" + row_name + "/LegendColumn/LegModeChange/Label")
		if leg_mode:
			leg_mode.text = prefix_mode + " - 모드 변경" if is_kr else prefix_mode + " - MODE CHANGE"
			if font: leg_mode.add_theme_font_override("font", font)

		var prefix_mouse = "MOUSE - 조준/발사" if is_kr else "MOUSE - AIM/SHOOT"
		if row_name == "XboxRow": prefix_mouse = "LS/RS - 조준 / RT - 발사" if is_kr else "LS/RS - AIM / RT - FIRE"
		var leg_mouse = controller_screen.get_node_or_null("CenterContainer/VBoxContainer/" + row_name + "/LegendColumn/LegMouse/Label")
		if leg_mouse:
			leg_mouse.text = prefix_mouse
			if font: leg_mouse.add_theme_font_override("font", font)
			
		var row = controller_screen.get_node_or_null("CenterContainer/VBoxContainer/" + row_name)
		if row and row.has_meta("group_labels"):
			var grp_labels = row.get_meta("group_labels")
			for i in range(grp_labels.size()):
				var lbl = grp_labels[i]
				if i == 0: lbl.text = "시스템" if is_kr else "SYSTEM"
				elif i == 1: lbl.text = "전투" if is_kr else "COMBAT"
				elif i == 2: lbl.text = "능력" if is_kr else "ABILITIES"
				if font: lbl.add_theme_font_override("font", font)

		if font: controller_title.add_theme_font_override("font", font)
		controller_title.add_theme_font_size_override("font_size", 32)
		controller_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.3, 1.0))
		controller_title.add_theme_constant_override("outline_size", 4)
		controller_title.add_theme_color_override("font_outline_color", Color.BLACK)
	if controller_prompt:
		controller_prompt.text = "닫으려면 ESC를 누르세요" if is_kr else "PRESS ESC TO CLOSE"
		if font: controller_prompt.add_theme_font_override("font", font)
	if controller_back_btn:
		controller_back_btn.text = "뒤로" if is_kr else "BACK"
		if font: controller_back_btn.add_theme_font_override("font", font)
	if filters_btn:
		filters_btn.text = "필터" if is_kr else "FILTERS"
		if font: filters_btn.add_theme_font_override("font", font)
	if credits_btn:
		credits_btn.text = "크레딧" if is_kr else "CREDITS"
		if font: credits_btn.add_theme_font_override("font", font)
	if achievements_btn:
		achievements_btn.text = "업적" if is_kr else "ACHIEVEMENTS"
		if font: achievements_btn.add_theme_font_override("font", font)
	if buffs_btn:
		buffs_btn.text = "활성화된 버프" if is_kr else "ACTIVE BUFFS"
		if font: buffs_btn.add_theme_font_override("font", font)
	if achievements_prompt:
		achievements_prompt.text = "닫으려면 ESC를 누르세요" if is_kr else "PRESS ESC TO CLOSE"
		if font: achievements_prompt.add_theme_font_override("font", font)
	if buffs_prompt:
		buffs_prompt.text = "닫으려면 ESC를 누르세요" if is_kr else "PRESS ESC TO CLOSE"
		if font: buffs_prompt.add_theme_font_override("font", font)
	if pause_menu_btn:
		pause_menu_btn.text = "메인 메뉴" if is_kr else "MAIN MENU"
		if font: pause_menu_btn.add_theme_font_override("font", font)
	if abandon_message_lbl:
		abandon_message_lbl.text = "이번 런을 종료하시겠습니까?" if is_kr else "DO YOU WANT TO END THIS RUN?"
		if font: abandon_message_lbl.add_theme_font_override("font", font)
		abandon_message_lbl.add_theme_font_size_override("font_size", 22 if is_kr else 18)
	if abandon_yes_btn:
		abandon_yes_btn.text = "예" if is_kr else "YES"
		if font: abandon_yes_btn.add_theme_font_override("font", font)
		abandon_yes_btn.add_theme_font_size_override("font_size", 18 if is_kr else 16)
	if abandon_no_btn:
		abandon_no_btn.text = "아니오" if is_kr else "NO"
		if font: abandon_no_btn.add_theme_font_override("font", font)
		abandon_no_btn.add_theme_font_size_override("font_size", 18 if is_kr else 16)
	if esc_hint_label:
		esc_hint_label.text = "ESC · 일시정지" if is_kr else "ESC · PAUSE"
		esc_hint_label.add_theme_font_override("font", kenney_font)

	# ── End screen ────────────────────────────────────────────────────────────
	_apply_end_screen_styles(is_kr)

	# ── Toggle highlight (color-only, no layout impact) ───────────────────────
	_update_lang_toggle(is_kr)
	
	if input_lbl_kb:
		_update_input_toggle_visuals(true)


func _format_number(val: int) -> String:
	var s = str(val)
	var formatted = ""
	var count = 0
	for i in range(s.length() - 1, -1, -1):
		formatted = s[i] + formatted
		count += 1
		if count % 3 == 0 and i != 0:
			formatted = "," + formatted
	return formatted


func _apply_end_screen_styles(is_kr: bool) -> void:
	if not end_screen:
		return
	var t_font = galmuri_font if is_kr else kenney_font
	var b_font = galmuri_font if is_kr else inter_font

	# 1. Hero Title (56px EN / 50px KR, Cyber Gold, gold shadow glow)
	if end_title_lbl:
		end_title_lbl.text = "여름은 끝났다" if is_kr else "SUMMER'S OVER"
		if t_font: end_title_lbl.add_theme_font_override("font", t_font)
		end_title_lbl.add_theme_font_size_override("font_size", 50 if is_kr else 56)
		end_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.75, 0.15, 1.0))
		end_title_lbl.add_theme_constant_override("outline_size", 6)
		end_title_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		end_title_lbl.add_theme_constant_override("letter_spacing", 1 if is_kr else 2)
		end_title_lbl.add_theme_color_override("font_shadow_color", Color(1.0, 0.75, 0.15, 0.25))
		end_title_lbl.add_theme_constant_override("shadow_offset_x", 0)
		end_title_lbl.add_theme_constant_override("shadow_offset_y", 3)
		end_title_lbl.add_theme_constant_override("shadow_outline_size", 10)

	# 2. Lore Subtitle (14px EN / 15px KR, off-white)
	if end_subtitle_lbl:
		end_subtitle_lbl.text = "태양이 길들여졌다" if is_kr else "THE SUN HAS BEEN TAMED"
		if b_font: end_subtitle_lbl.add_theme_font_override("font", b_font)
		end_subtitle_lbl.add_theme_font_size_override("font_size", 15 if is_kr else 14)
		end_subtitle_lbl.add_theme_color_override("font_color", Color(0.85, 0.88, 0.92, 0.90))
		end_subtitle_lbl.add_theme_constant_override("outline_size", 2)
		end_subtitle_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		end_subtitle_lbl.add_theme_constant_override("letter_spacing", 1)
		end_subtitle_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
		end_subtitle_lbl.add_theme_constant_override("shadow_offset_x", 0)
		end_subtitle_lbl.add_theme_constant_override("shadow_offset_y", 2)
		end_subtitle_lbl.add_theme_constant_override("shadow_outline_size", 0)

	# 3. Arcade Diamond (◇)
	if end_diamond_lbl:
		end_diamond_lbl.text = "◇"
		if b_font: end_diamond_lbl.add_theme_font_override("font", b_font)
		end_diamond_lbl.add_theme_font_size_override("font_size", 11)
		end_diamond_lbl.add_theme_color_override("font_color", Color(1.0, 0.75, 0.15, 0.70))
		end_diamond_lbl.add_theme_constant_override("outline_size", 0)
		end_diamond_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))

	# 4. Milestone Unlock Tag (12px EN / 13px KR, Neon Cyan)
	if end_unlock_lbl:
		end_unlock_lbl.text = "✦  무한 모드가 해제되었습니다  ✦" if is_kr else "✦  ENDLESS MODE UNLOCKED  ✦"
		if t_font: end_unlock_lbl.add_theme_font_override("font", t_font)
		end_unlock_lbl.add_theme_font_size_override("font_size", 13 if is_kr else 12)
		end_unlock_lbl.add_theme_color_override("font_color", Color(0.25, 0.85, 1.0, 0.95))
		end_unlock_lbl.add_theme_constant_override("outline_size", 2)
		end_unlock_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		end_unlock_lbl.add_theme_constant_override("letter_spacing", 1)
		end_unlock_lbl.add_theme_color_override("font_shadow_color", Color(0.2, 0.8, 1.0, 0.35))
		end_unlock_lbl.add_theme_constant_override("shadow_offset_x", 0)
		end_unlock_lbl.add_theme_constant_override("shadow_offset_y", 1)
		end_unlock_lbl.add_theme_constant_override("shadow_outline_size", 4)

	# 5. Telemetry Stats Rows (344px Frameless Grid)
	if end_level_name_lbl:
		end_level_name_lbl.text = "클리어 레벨" if is_kr else "LEVELS CLEARED"
		if b_font: end_level_name_lbl.add_theme_font_override("font", b_font)
		end_level_name_lbl.add_theme_font_size_override("font_size", 14 if is_kr else 13)
		end_level_name_lbl.add_theme_color_override("font_color", Color(0.85, 0.88, 0.92, 0.85))
		end_level_name_lbl.add_theme_constant_override("outline_size", 2)
		end_level_name_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		end_level_name_lbl.add_theme_constant_override("letter_spacing", 1)
	if end_level_val_lbl:
		if t_font: end_level_val_lbl.add_theme_font_override("font", t_font)
		end_level_val_lbl.add_theme_font_size_override("font_size", 16 if is_kr else 17)
		end_level_val_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.20, 1.0))
		end_level_val_lbl.add_theme_constant_override("outline_size", 2)
		end_level_val_lbl.add_theme_color_override("font_outline_color", Color.BLACK)

	if end_time_name_lbl:
		end_time_name_lbl.text = "클리어 시간" if is_kr else "CLEAR TIME"
		if b_font: end_time_name_lbl.add_theme_font_override("font", b_font)
		end_time_name_lbl.add_theme_font_size_override("font_size", 14 if is_kr else 13)
		end_time_name_lbl.add_theme_color_override("font_color", Color(0.85, 0.88, 0.92, 0.85))
		end_time_name_lbl.add_theme_constant_override("outline_size", 2)
		end_time_name_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		end_time_name_lbl.add_theme_constant_override("letter_spacing", 1)
	if end_time_val_lbl:
		if t_font: end_time_val_lbl.add_theme_font_override("font", t_font)
		end_time_val_lbl.add_theme_font_size_override("font_size", 16 if is_kr else 17)
		end_time_val_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.20, 1.0))
		end_time_val_lbl.add_theme_constant_override("outline_size", 2)
		end_time_val_lbl.add_theme_color_override("font_outline_color", Color.BLACK)

	if end_score_name_lbl:
		end_score_name_lbl.text = "최종 점수" if is_kr else "FINAL SCORE"
		if b_font: end_score_name_lbl.add_theme_font_override("font", b_font)
		end_score_name_lbl.add_theme_font_size_override("font_size", 14 if is_kr else 13)
		end_score_name_lbl.add_theme_color_override("font_color", Color(0.92, 0.94, 0.97, 0.95))
		end_score_name_lbl.add_theme_constant_override("outline_size", 2)
		end_score_name_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		end_score_name_lbl.add_theme_constant_override("letter_spacing", 1)
	if end_score_val_lbl:
		if t_font: end_score_val_lbl.add_theme_font_override("font", t_font)
		end_score_val_lbl.add_theme_font_size_override("font_size", 19 if is_kr else 22)
		end_score_val_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.28, 1.0))
		end_score_val_lbl.add_theme_constant_override("outline_size", 2)
		end_score_val_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		end_score_val_lbl.add_theme_color_override("font_shadow_color", Color(1.0, 0.80, 0.15, 0.35))
		end_score_val_lbl.add_theme_constant_override("shadow_offset_x", 0)
		end_score_val_lbl.add_theme_constant_override("shadow_offset_y", 1)
		end_score_val_lbl.add_theme_constant_override("shadow_outline_size", 6)

	# 6. Interactive Buttons (160x44, Cyber Gold borders)
	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color(0, 0, 0, 0.45)
	normal_style.border_color = Color(1.0, 0.85, 0.2, 0.5)
	normal_style.set_border_width_all(2)
	normal_style.set_corner_radius_all(0)
	normal_style.content_margin_left = 16
	normal_style.content_margin_right = 16
	normal_style.content_margin_top = 8
	normal_style.content_margin_bottom = 8

	var hover_style = normal_style.duplicate()
	hover_style.bg_color = Color(1.0, 0.75, 0.15, 0.25)
	hover_style.border_color = Color(1.0, 0.95, 0.4, 1.0)

	var focus_style = normal_style.duplicate()
	focus_style.bg_color = Color(1.0, 0.75, 0.15, 0.15)
	focus_style.border_color = Color(1.0, 0.9, 0.3, 1.0)

	var pressed_style = normal_style.duplicate()
	pressed_style.bg_color = Color(1.0, 0.85, 0.2, 0.4)
	pressed_style.border_color = Color(1.0, 0.9, 0.3, 1.0)

	for btn in [end_play_again_btn, end_menu_btn]:
		if btn:
			if t_font: btn.add_theme_font_override("font", t_font)
			btn.add_theme_font_size_override("font_size", 16 if is_kr else 17)
			btn.add_theme_constant_override("letter_spacing", 1)
			btn.add_theme_constant_override("outline_size", 2)
			btn.add_theme_color_override("font_outline_color", Color.BLACK)
			btn.add_theme_color_override("font_color", Color(1.0, 0.88, 0.25, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.4, 1.0))
			btn.add_theme_color_override("font_focus_color", Color(1.0, 0.95, 0.4, 1.0))
			btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.95, 0.4, 1.0))
			btn.add_theme_stylebox_override("normal", normal_style)
			btn.add_theme_stylebox_override("hover", hover_style)
			btn.add_theme_stylebox_override("focus", focus_style)
			btn.add_theme_stylebox_override("pressed", pressed_style)
			btn.focus_mode = Control.FOCUS_ALL
			btn.custom_minimum_size = Vector2(160, 44)

	if end_play_again_btn:
		end_play_again_btn.text = "다시 하기" if is_kr else "PLAY AGAIN"
	if end_menu_btn:
		end_menu_btn.text = "메인 메뉴" if is_kr else "MAIN MENU"


# ---------- Toggle button ---------------------------------------------------

func _update_toggle_btn(btn: Button, enabled: bool) -> void:
	if not btn: return
	btn.button_pressed = enabled
	if enabled:
		btn.text = "ON"
		btn.add_theme_color_override("font_color", Color(1.0, 0.88, 0.3, 1.0))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.6, 1.0))
	else:
		btn.text = "OFF"
		btn.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9, 0.85))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))

func _on_bgm_volume_changed(val: float) -> void:
	GameState.bgm_volume = val
	GameState.save_settings()
	if bgm_val_lbl:
		bgm_val_lbl.text = "%d%%" % int(round(val * 100.0))
	var db_val = linear_to_db(val)
	var idx = AudioServer.get_bus_index("BGM")
	if idx != -1: AudioServer.set_bus_volume_db(idx, db_val)

func _on_sfx_volume_changed(val: float) -> void:
	GameState.sfx_volume = val
	GameState.save_settings()
	if sfx_val_lbl:
		sfx_val_lbl.text = "%d%%" % int(round(val * 100.0))
	var db_val = linear_to_db(val)
	var idx1 = AudioServer.get_bus_index("SFX_WEAPON")
	if idx1 != -1: AudioServer.set_bus_volume_db(idx1, db_val)
	var idx2 = AudioServer.get_bus_index("SFX_UI")
	if idx2 != -1: AudioServer.set_bus_volume_db(idx2, db_val)

func _on_sens_changed(val: float) -> void:
	GameState.mouse_sensitivity = val
	GameState.save_settings()
	if sens_val_lbl:
		sens_val_lbl.text = "%.1fx" % val
	sensitivity_changed.emit(val)

func _on_motion_toggled(enabled: bool) -> void:
	GameState.reduce_motion = enabled
	GameState.save_settings()
	reduce_motion = enabled
	reduce_motion_changed.emit(enabled)
	_update_toggle_btn(motion_check, enabled)
	if timer_label:
		if enabled:
			if is_instance_valid(timer_pulse_tween):
				timer_pulse_tween.kill()
				timer_pulse_tween = null
			timer_label.modulate.a = 1.0
			timer_label.scale = Vector2.ONE
		elif timer_pulse_active:
			if is_instance_valid(timer_pulse_tween):
				timer_pulse_tween.kill()
			timer_pulse_tween = create_tween().set_loops()
			timer_pulse_tween.tween_property(timer_label, "modulate:a", 0.4, 0.35).set_trans(Tween.TRANS_SINE)
			timer_pulse_tween.tween_property(timer_label, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE)

func _on_vibration_toggled(enabled: bool) -> void:
	GameState.vibration_enabled = enabled
	GameState.save_settings()
	vibration_enabled = enabled
	if vibration_check: _update_toggle_btn(vibration_check, enabled)

func _on_color_depth_toggled(enabled: bool) -> void:
	GameState.filter_color_depth = enabled
	if enabled:
		if GameState.filter_dithering:
			GameState.filter_dithering = false
			if dithering_check:
				dithering_check.set_pressed_no_signal(false)
				_update_toggle_btn(dithering_check, false)
			filter_dithering_changed.emit(false)
		if GameState.filter_ps1:
			GameState.filter_ps1 = false
			if ps1_check:
				ps1_check.set_pressed_no_signal(false)
				_update_toggle_btn(ps1_check, false)
			filter_ps1_changed.emit(false)
		if GameState.filter_heatwave:
			GameState.filter_heatwave = false
			if heatwave_check:
				heatwave_check.set_pressed_no_signal(false)
				_update_toggle_btn(heatwave_check, false)
			filter_heatwave_changed.emit(false)
	GameState.save_settings()
	filter_color_depth_changed.emit(enabled)
	if color_depth_check: _update_toggle_btn(color_depth_check, enabled)

func _on_dithering_toggled(enabled: bool) -> void:
	GameState.filter_dithering = enabled
	if enabled:
		if GameState.filter_color_depth:
			GameState.filter_color_depth = false
			if color_depth_check:
				color_depth_check.set_pressed_no_signal(false)
				_update_toggle_btn(color_depth_check, false)
			filter_color_depth_changed.emit(false)
		if GameState.filter_ps1:
			GameState.filter_ps1 = false
			if ps1_check:
				ps1_check.set_pressed_no_signal(false)
				_update_toggle_btn(ps1_check, false)
			filter_ps1_changed.emit(false)
		if GameState.filter_heatwave:
			GameState.filter_heatwave = false
			if heatwave_check:
				heatwave_check.set_pressed_no_signal(false)
				_update_toggle_btn(heatwave_check, false)
			filter_heatwave_changed.emit(false)
	GameState.save_settings()
	filter_dithering_changed.emit(enabled)
	if dithering_check: _update_toggle_btn(dithering_check, enabled)

func _on_ps1_toggled(enabled: bool) -> void:
	GameState.filter_ps1 = enabled
	if enabled:
		if GameState.filter_color_depth:
			GameState.filter_color_depth = false
			if color_depth_check:
				color_depth_check.set_pressed_no_signal(false)
				_update_toggle_btn(color_depth_check, false)
			filter_color_depth_changed.emit(false)
		if GameState.filter_dithering:
			GameState.filter_dithering = false
			if dithering_check:
				dithering_check.set_pressed_no_signal(false)
				_update_toggle_btn(dithering_check, false)
			filter_dithering_changed.emit(false)
		if GameState.filter_heatwave:
			GameState.filter_heatwave = false
			if heatwave_check:
				heatwave_check.set_pressed_no_signal(false)
				_update_toggle_btn(heatwave_check, false)
			filter_heatwave_changed.emit(false)
	GameState.save_settings()
	filter_ps1_changed.emit(enabled)
	if ps1_check: _update_toggle_btn(ps1_check, enabled)

func _on_heatwave_toggled(enabled: bool) -> void:
	GameState.filter_heatwave = enabled
	if enabled:
		if GameState.filter_color_depth:
			GameState.filter_color_depth = false
			if color_depth_check:
				color_depth_check.set_pressed_no_signal(false)
				_update_toggle_btn(color_depth_check, false)
			filter_color_depth_changed.emit(false)
		if GameState.filter_dithering:
			GameState.filter_dithering = false
			if dithering_check:
				dithering_check.set_pressed_no_signal(false)
				_update_toggle_btn(dithering_check, false)
			filter_dithering_changed.emit(false)
		if GameState.filter_ps1:
			GameState.filter_ps1 = false
			if ps1_check:
				ps1_check.set_pressed_no_signal(false)
				_update_toggle_btn(ps1_check, false)
			filter_ps1_changed.emit(false)
	GameState.save_settings()
	filter_heatwave_changed.emit(enabled)
	if heatwave_check: _update_toggle_btn(heatwave_check, enabled)

func _on_fullscreen_toggled(toggled: bool) -> void:
	GameState.fullscreen = toggled
	GameState.save_settings()
	_update_toggle_btn(fullscreen_check, toggled)
	
	var current_mode = DisplayServer.window_get_mode()
	var is_currently_fullscreen = (current_mode == DisplayServer.WINDOW_MODE_FULLSCREEN or current_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	
	if toggled and not is_currently_fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif not toggled and is_currently_fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(Vector2i(1280, 720))
		var screen = DisplayServer.window_get_current_screen()
		var screen_size = DisplayServer.screen_get_size(screen)
		DisplayServer.window_set_position(screen_size / 2 - Vector2i(1280, 720) / 2)

func _on_gold_skin_toggled(toggled: bool) -> void:
	GameState.gold_skin_enabled = toggled
	GameState.save_settings()
	if gold_skin_check:
		_update_toggle_btn(gold_skin_check, toggled)
	gold_skin_toggled.emit(toggled)
	if weapon_wheel and weapon_wheel.has_method("refresh_weapon_skins"):
		weapon_wheel.refresh_weapon_skins()

func _update_gold_skin_visibility() -> void:
	if row_gold_skin:
		row_gold_skin.visible = GameState.is_gold_skin_unlocked()

func _make_ui_tick_player() -> AudioStreamPlayer:
	# Synthesise a short 10ms 1kHz sine tick — no audio file needed
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	gen.buffer_length = 0.05
	var player = AudioStreamPlayer.new()
	player.stream = gen
	player.bus = "SFX_UI"
	player.volume_db = -18.0
	add_child(player)
	return player

func _on_github_btn_pressed() -> void:
	OS.shell_open("https://github.com/Ashutos1997/SummerNights-Godot")
	ui_tick_player.play()


func _play_ui_tick() -> void:
	if not ui_tick_player: return
	if not ui_tick_player.playing:
		ui_tick_player.play()
	var pb = ui_tick_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if not pb: return
	var frames = 512
	var freq = 1800.0
	for i in range(frames):
		var t = float(i) / 22050.0
		var envelope = 1.0 - (float(i) / float(frames))
		pb.push_frame(Vector2.ONE * sin(TAU * freq * t) * 0.25 * envelope)

func _style_lbl(lbl: Label, size: int, color: Color, out_size: int, out_color: Color, font: Font = null, letter_space: int = 0) -> void:
	if not lbl: return
	if font:
		lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	if out_size > 0:
		lbl.add_theme_constant_override("outline_size", out_size)
		lbl.add_theme_color_override("font_outline_color", out_color)
	if letter_space > 0:
		lbl.add_theme_constant_override("letter_spacing", letter_space)
		
	# Unified Drop Shadow for all stylized HUD text
	lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	lbl.add_theme_constant_override("shadow_outline_size", 2)
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 4)
	
func _apply_unified_drop_shadows(node: Node) -> void:
	if not node: return
	
	# Skip overlay menus so they don't get messy shadows
	var skip_names = [
		"SettingsScreen", "FiltersScreen", "PauseScreen", "pause_screen",
		"GameOverScreen", "LoseScreen", "LevelClearScreen", "WinScreen",
		"EndScreen", "CreditsScreen", "AchievementsScreen", "BuffsScreen",
		"ControllerScreen", "DraftingScreen",
		"WeatherWell", "DirectionBox", "Pip1", "Pip2", "Pip3", "AeroDivider"
	]
	if node.name in skip_names:
		return
		
	# Apply to panels
	if node is PanelContainer or node is Panel:
		var style = null
		if node.has_theme_stylebox_override("panel"):
			style = node.get_theme_stylebox("panel")
		elif node.get_theme_stylebox("panel") is StyleBoxFlat:
			style = node.get_theme_stylebox("panel").duplicate()
			node.add_theme_stylebox_override("panel", style)
				
		if style is StyleBoxFlat:
			style.shadow_color = Color(0, 0, 0, 0.45)
			style.shadow_size = 4
			style.shadow_offset = Vector2(0, 4)
			
	for child in node.get_children():
		_apply_unified_drop_shadows(child)

func _on_heat_changed(value: float, max_value: float) -> void:
	heat_bar.max_value = max_value
	if value >= max_value and heat_bar.value < max_value * 0.5:
		heat_bar.value = value
	target_heat = value
	if reduce_motion or (value >= max_value and heat_bar.value >= max_value):
		_update_heat_display(value)
	
	var ratio = value / max_value
	if ratio > 0.85:
		heat_bar.tint_progress = Color(1.0, 0.0, 0.0) # critical red
		if reduce_motion:
			heat_bar.modulate.a = 1.0
		else:
			if not is_instance_valid(heat_tween) or not heat_tween.is_running():
				heat_tween = create_tween()
				heat_tween.set_loops()
				heat_tween.tween_property(heat_bar, "modulate:a", 0.7, 0.6).set_trans(Tween.TRANS_SINE)
				heat_tween.tween_property(heat_bar, "modulate:a", 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	else:
		if is_instance_valid(heat_tween):
			heat_tween.kill()
		heat_bar.modulate.a = 1.0
		if ratio > 0.66:
			heat_bar.tint_progress = Color(1.0, 0.3, 0.1) # hot red-orange
		elif ratio > 0.33:
			heat_bar.tint_progress = Color(1.0, 0.65, 0.1) # amber
		else:
			heat_bar.tint_progress = Color(0.4, 0.9, 0.4) # cool green

func _update_heat_display(val: float, force: bool = false) -> void:
	if not heat_label:
		return
	var max_t: float = heat_bar.max_value if heat_bar else 100.0
	var rounded_val: int = clampi(roundi(val), 0, roundi(max_t))
	if not force and rounded_val == _last_displayed_temp:
		return
	_last_displayed_temp = rounded_val
	var is_kr := GameState.language == "KR"
	var prefix := "열기 |" if is_kr else "HEAT |"
	heat_label.text = prefix
	if heat_val_label:
		heat_val_label.text = "%d°C" % rounded_val

func update_mirage_hp(current: float, max_val: float) -> void:
	if mirage_bar:
		if current <= 0.0 or max_val <= 0.0:
			mirage_bar.visible = false
		else:
			if not mirage_bar.visible:
				mirage_bar.value = 0.0 # Force visual fill-up over time
			mirage_bar.visible = true
			mirage_bar.max_value = max_val
			target_mirage_hp = current

func _on_water_changed(current: float, max_val: float) -> void:
	if water_bar:
		# When capacity changes (weapon switch), snap the bar immediately
		# to prevent it visually flashing to full for a split second.
		if water_bar.max_value != max_val:
			water_bar.max_value = max_val
			water_bar.value = current
		else:
			water_bar.max_value = max_val
		target_water = current
			
		if current < max_val * 0.2:
			if is_instance_valid(water_plate):
				var w_sb = water_plate.get_theme_stylebox("panel") as StyleBoxFlat
				if w_sb:
					w_sb.border_color = Color(1.0, 0.3, 0.3, 0.9)
			if is_instance_valid(water_icon):
				water_icon.modulate = Color(1.0, 0.4, 0.4, 1.0)
			if reduce_motion:
				water_bar.tint_progress = Color(1.0, 0.3, 0.3)
				water_bar.modulate.a = 1.0
			else:
				water_bar.tint_progress = Color(1.0, 0.3, 0.3)
				if not is_instance_valid(water_tween) or not water_tween.is_running():
					water_tween = create_tween()
					water_tween.set_loops()
					water_tween.tween_property(water_bar, "modulate:a", 0.4, 0.4)
					water_tween.tween_property(water_bar, "modulate:a", 1.0, 0.4)
		else:
			if is_instance_valid(water_plate):
				var w_sb = water_plate.get_theme_stylebox("panel") as StyleBoxFlat
				if w_sb:
					w_sb.border_color = Color(0.2, 0.8, 1.0, 0.6)
			if is_instance_valid(water_icon):
				water_icon.modulate = Color(0.4, 0.9, 1.0, 1.0)
			water_bar.tint_progress = Color(0.3, 0.75, 1.0)
			if is_instance_valid(water_tween):
				water_tween.kill()
			water_bar.modulate.a = 1.0
			
	if crosshair and crosshair.has_method("update_water"):
		crosshair.update_water(current, max_val)

func notify_weapon_style(weapon_id: String) -> void:
	if crosshair and crosshair.has_method("set_weapon_style"):
		crosshair.set_weapon_style(weapon_id)

func notify_firing(is_firing: bool) -> void:
	if crosshair and crosshair.has_method("set_firing"):
		crosshair.set_firing(is_firing)

func _on_crosshair_moved(screen_pos: Vector2, is_behind: bool) -> void:
	crosshair.visible = not is_behind
	var viewport_size = get_viewport().get_visible_rect().size
	var target_pos = screen_pos - crosshair.size * 0.5
	target_pos.x = clamp(target_pos.x, 0, viewport_size.x - crosshair.size.x)
	target_pos.y = clamp(target_pos.y, 0, viewport_size.y - crosshair.size.y)
	crosshair.set_deferred("position", target_pos)
	
	# Align virtual cursor exactly to the center of the visual crosshair
	cursor_screen_pos = target_pos + crosshair.size * 0.5

func _on_projectile_hit() -> void:
	if reduce_motion:
		if is_instance_valid(hit_tween): hit_tween.kill()
		hit_tween = create_tween()
		crosshair.modulate.a = 1.0
		hit_tween.tween_property(crosshair, "modulate:a", 0.5, 0.1)
		return

	if is_instance_valid(hit_tween):
		hit_tween.kill()
	hit_tween = create_tween()
	hit_tween.tween_property(crosshair, "scale", Vector2(1.4, 1.4), 0.08)
	hit_tween.tween_property(crosshair, "scale", Vector2(1.0, 1.0), 0.12)

func _on_critical_hit() -> void:
	if reduce_motion:
		if is_instance_valid(hit_tween): hit_tween.kill()
		hit_tween = create_tween()
		crosshair.modulate = Color(1.0, 0.95, 0.4, 1.0)
		hit_tween.tween_property(crosshair, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.15)
		return

	if is_instance_valid(hit_tween):
		hit_tween.kill()
	hit_tween = create_tween()
	crosshair.modulate = Color(1.0, 0.95, 0.4, 1.0)
	hit_tween.tween_property(crosshair, "scale", Vector2(1.8, 1.8), 0.08)
	hit_tween.tween_property(crosshair, "scale", Vector2(1.0, 1.0), 0.12)
	hit_tween.tween_property(crosshair, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.12)


func _on_sun_defeated(level: int) -> void:
	_finish_timer_intro_immediately()
	hide_boss_drone_telemetry(false)
	if weapon_wheel and weapon_wheel.has_method("close_immediate"):
		weapon_wheel.close_immediate()
	elif weapon_wheel and weapon_wheel.active:
		weapon_wheel.close()
		
	if GameState.is_survival_mode:
		level_label.text = "웨이브 %02d" % GameState.current_wave if (GameState.language == "KR") else "WAVE %02d" % GameState.current_wave
	else:
		level_label.text = "레벨 %02d" % level if (GameState.language == "KR") else "LVL %02d" % level
	if win_level_lbl:
		var is_kr = GameState.language == "KR"
		if is_kr:
			win_level_lbl.text = "레벨 %02d 완료" % level
		else:
			win_level_lbl.text = "LEVEL %02d COMPLETE" % level
	
	win_screen.modulate = Color(1.0, 1.0, 1.0, 1.0)
	win_screen.visible = true
	win_screen.scale = Vector2(1.0, 1.0)
	
	# Auto-hide logic is now handled explicitly by Main.gd via fade_to_black
	
func fade_to_black(duration: float = 1.0) -> Signal:
	var tw = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(transition_overlay, "color:a", 1.0, duration)
	return tw.finished

func fade_from_black(duration: float = 1.0, hide_win: bool = true) -> Signal:
	if win_screen and hide_win:
		win_screen.visible = false
	var tw = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(transition_overlay, "color:a", 0.0, duration)
	return tw.finished

func show_end_screen() -> void:
	_finish_timer_intro_immediately()
	if weapon_wheel and weapon_wheel.has_method("close_immediate"):
		weapon_wheel.close_immediate()
	elif weapon_wheel and weapon_wheel.active:
		weapon_wheel.close()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if win_screen: win_screen.visible = false
	if credits_screen: credits_screen.visible = false
	if settings_screen: settings_screen.visible = false
	if filters_screen: filters_screen.visible = false
	if controller_screen: controller_screen.visible = false
	if lose_screen: lose_screen.visible = false
	if combo_label: combo_label.visible = false
	if callout_label: callout_label.visible = false
	
	var is_kr = (GameState.language == "KR")

	# Populate stats telemetry
	if end_level_val_lbl:
		end_level_val_lbl.text = "6 / 6"

	if end_time_val_lbl:
		var total_secs = int(GameState.total_run_time)
		var mins = total_secs / 60
		var secs = total_secs % 60
		end_time_val_lbl.text = "%02d:%02d" % [mins, secs]

	if end_score_val_lbl:
		end_score_val_lbl.text = _format_number(GameState.current_score)

	if end_unlock_lbl:
		end_unlock_lbl.visible = (GameState.newly_unlocked_endless or ("dawn_breaks" in GameState.unlocked_achievements))

	_apply_end_screen_styles(is_kr)

	end_screen.visible = true
	end_screen.modulate.a = 0.0
	var tw = create_tween()
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(end_screen, "modulate:a", 1.0, 0.4)

	# Rive-authored Victory Recap diamond glint (reuses toast_burst_sheet.png)
	if not reduce_motion and is_instance_valid(end_diamond_lbl):
		if _toast_burst_tex == null and ResourceLoader.exists("res://assets/ui/vfx/toast_burst_sheet.png"):
			_toast_burst_tex = load("res://assets/ui/vfx/toast_burst_sheet.png")
		if _toast_burst_tex != null:
			var old_g = end_diamond_lbl.get_node_or_null("VictoryDiamondGlint")
			if is_instance_valid(old_g):
				old_g.queue_free()
			var d_sp = Sprite2D.new()
			d_sp.name = "VictoryDiamondGlint"
			d_sp.texture = TOAST_BURST_TEX
			d_sp.hframes = 8
			d_sp.vframes = 6
			d_sp.frame = 0
			d_sp.position = end_diamond_lbl.size * 0.5
			d_sp.scale = Vector2(0.85, 0.85)
			d_sp.show_behind_parent = true
			d_sp.material = _get_shared_add_mat()
			d_sp.modulate = Color(1.6, 1.35, 0.35, 1.0)
			end_diamond_lbl.add_child(d_sp)
			var d_tw = create_tween().set_loops().bind_node(d_sp).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			d_tw.tween_interval(0.35)
			d_tw.tween_method(func(f_idx: int):
				if is_instance_valid(d_sp):
					d_sp.frame = f_idx
			, 0, 47, 0.90)
			d_tw.tween_callback(func():
				if is_instance_valid(d_sp):
					d_sp.frame = 0
			)
			d_tw.tween_interval(2.40)
	
	if end_play_again_btn:
		end_play_again_btn.grab_focus()

func _input(event: InputEvent) -> void:
	if not visible:
		return
		
	if event.is_action("ui_weapons") and not event.is_echo():
		if event.pressed:
			if not weapon_wheel.active and not pause_screen.visible and not win_screen.visible and not end_screen.visible and not lose_screen.visible:
				_finish_timer_intro_immediately()
				weapon_wheel.open()
				get_viewport().set_input_as_handled()
		else:
			if weapon_wheel.active:
				weapon_wheel.close()
				get_viewport().set_input_as_handled()

	var is_cancel = event.is_action_pressed("ui_cancel")
	var is_pause = event.is_action_pressed("ui_pause")
	
	if (is_cancel or is_pause) and not event.is_echo():
		if abandon_modal and abandon_modal.visible:
			_hide_abandon_confirm_modal()
			get_viewport().set_input_as_handled()
			return

		if weapon_wheel.active:
			weapon_wheel.close()
			get_viewport().set_input_as_handled()
			return
			
		if settings_screen and settings_screen.visible:
			_close_settings()
			get_viewport().set_input_as_handled()
			return
		elif filters_screen and filters_screen.visible:
			_close_filters()
			get_viewport().set_input_as_handled()
			return
		elif credits_screen and credits_screen.visible:
			_close_credits()
			get_viewport().set_input_as_handled()
			return
		elif controller_screen and controller_screen.visible:
			_close_controller()
			get_viewport().set_input_as_handled()
			return
		elif achievements_screen and achievements_screen.visible:
			hide_achievements_screen()
			get_viewport().set_input_as_handled()
			return
		elif buffs_screen and buffs_screen.visible:
			hide_buffs_screen()
			get_viewport().set_input_as_handled()
			return
		elif drafting_screen and drafting_screen.visible:
			get_viewport().set_input_as_handled()
			return
		
		# Guard against pausing during game over, victory celebration, or level complete
		if (lose_screen and lose_screen.visible) or (win_screen and win_screen.visible) or (end_screen and end_screen.visible):
			get_viewport().set_input_as_handled()
			return
		
		if pause_screen.visible:
			_resume_game()
			get_viewport().set_input_as_handled()
			return
		elif is_pause:
			_finish_timer_intro_immediately()
			_pause_game()
			get_viewport().set_input_as_handled()
			return


func _pause_game() -> void:
	_finish_timer_intro_immediately()
	if weapon_wheel and weapon_wheel.has_method("close_immediate"):
		weapon_wheel.close_immediate()
	elif weapon_wheel and weapon_wheel.active:
		weapon_wheel.close()
	pause_screen.visible = true
	pause_screen.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var tw = create_tween()
	tw.tween_property(pause_screen, "modulate:a", 1.0, 0.25)
	get_tree().paused = true
	emit_signal("game_paused")
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	# Set up Tab/arrow key order for pause menu buttons
	if pause_resume_btn and settings_btn and filters_btn and credits_btn and controller_btn and pause_menu_btn:
		pause_resume_btn.focus_neighbor_bottom = pause_resume_btn.get_path_to(settings_btn)
		settings_btn.focus_neighbor_top = settings_btn.get_path_to(pause_resume_btn)
		settings_btn.focus_neighbor_bottom = settings_btn.get_path_to(filters_btn)
		filters_btn.focus_neighbor_top = filters_btn.get_path_to(settings_btn)
		filters_btn.focus_neighbor_bottom = filters_btn.get_path_to(credits_btn)
		credits_btn.focus_neighbor_top = credits_btn.get_path_to(filters_btn)
		if achievements_btn and buffs_btn:
			credits_btn.focus_neighbor_bottom = credits_btn.get_path_to(achievements_btn)
			achievements_btn.focus_neighbor_top = achievements_btn.get_path_to(credits_btn)
			
			achievements_btn.focus_neighbor_bottom = achievements_btn.get_path_to(buffs_btn)
			buffs_btn.focus_neighbor_top = buffs_btn.get_path_to(achievements_btn)
			
			buffs_btn.focus_neighbor_bottom = buffs_btn.get_path_to(controller_btn)
			controller_btn.focus_neighbor_top = controller_btn.get_path_to(buffs_btn)
			controller_btn.focus_neighbor_bottom = controller_btn.get_path_to(pause_menu_btn)
			pause_menu_btn.focus_neighbor_top = pause_menu_btn.get_path_to(controller_btn)
		else:
			credits_btn.focus_neighbor_bottom = credits_btn.get_path_to(controller_btn)
			controller_btn.focus_neighbor_top = controller_btn.get_path_to(credits_btn)
			controller_btn.focus_neighbor_bottom = controller_btn.get_path_to(pause_menu_btn)
			pause_menu_btn.focus_neighbor_top = pause_menu_btn.get_path_to(controller_btn)
	await get_tree().process_frame
	if pause_resume_btn: pause_resume_btn.grab_focus()

var _is_resuming: bool = false

func _resume_game() -> void:
	if _is_resuming: return
	_is_resuming = true
	if abandon_modal:
		abandon_modal.visible = false
	var tw = create_tween()
	tw.tween_property(pause_screen, "modulate:a", 0.0, 0.2)
	await tw.finished
	pause_screen.visible = false
	get_tree().paused = false
	Engine.time_scale = 1.0
	emit_signal("game_resumed")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	_is_resuming = false

func _on_pause_resume_pressed() -> void:
	_resume_game()

func _on_settings_pressed() -> void:
	opened_from_pause = pause_screen.visible
	_open_settings()

func _on_filters_pressed() -> void:
	opened_from_pause = pause_screen.visible
	_open_filters()

func _on_credits_pressed() -> void:
	opened_from_pause = pause_screen.visible
	_open_credits()

func _on_controller_pressed() -> void:
	_finish_timer_intro_immediately()
	if ui_tick_player: ui_tick_player.play()
	if filters_screen: filters_screen.visible = false
	controller_screen.visible = true
	controller_screen.modulate.a = 0.0
	var tw = create_tween()
	tw.tween_property(controller_screen, "modulate:a", 1.0, 0.3)
	await get_tree().process_frame
	if controller_back_btn: controller_back_btn.grab_focus()

func _close_controller() -> void:
	if ui_tick_player: ui_tick_player.play()
	var tw = create_tween()
	tw.tween_property(controller_screen, "modulate:a", 0.0, 0.2)
	tw.tween_callback(func():
		controller_screen.visible = false
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		if controller_btn: controller_btn.grab_focus()
	)


func _open_settings() -> void:
	_finish_timer_intro_immediately()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if filters_screen: filters_screen.visible = false
	if credits_screen: credits_screen.visible = false
	_apply_language(GameState.language)
	_update_gold_skin_visibility()
	settings_screen.visible = true
	settings_screen.modulate.a = 0.0
	var tw = create_tween()
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(settings_screen, "modulate:a", 1.0, 0.3)
	await get_tree().process_frame
	if bgm_slider:
		bgm_slider.grab_focus()
	elif sfx_slider:
		sfx_slider.grab_focus()

func _close_settings() -> void:
	var tw = create_tween()
	tw.tween_property(settings_screen, "modulate:a", 0.0, 0.2)
	tw.tween_callback(func():
		settings_screen.visible = false
		if opened_from_pause:
			pause_screen.visible = true
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			if settings_btn: settings_btn.grab_focus()
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	)


func _open_filters() -> void:
	_finish_timer_intro_immediately()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if settings_screen: settings_screen.visible = false
	if credits_screen: credits_screen.visible = false
	if controller_screen: controller_screen.visible = false
	filters_screen.visible = true
	filters_screen.modulate.a = 0.0
	if color_depth_check and dithering_check and ps1_check and heatwave_check and filters_back_btn:
		color_depth_check.focus_neighbor_top = color_depth_check.get_path_to(filters_back_btn)
		color_depth_check.focus_neighbor_bottom = color_depth_check.get_path_to(dithering_check)
		dithering_check.focus_neighbor_top = dithering_check.get_path_to(color_depth_check)
		dithering_check.focus_neighbor_bottom = dithering_check.get_path_to(ps1_check)
		ps1_check.focus_neighbor_top = ps1_check.get_path_to(dithering_check)
		ps1_check.focus_neighbor_bottom = ps1_check.get_path_to(heatwave_check)
		heatwave_check.focus_neighbor_top = heatwave_check.get_path_to(ps1_check)
		heatwave_check.focus_neighbor_bottom = heatwave_check.get_path_to(filters_back_btn)
		filters_back_btn.focus_neighbor_top = filters_back_btn.get_path_to(heatwave_check)
		filters_back_btn.focus_neighbor_bottom = filters_back_btn.get_path_to(color_depth_check)
	var tw = create_tween()
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(filters_screen, "modulate:a", 1.0, 0.3)
	await get_tree().process_frame
	if GameState.filter_color_depth and color_depth_check:
		color_depth_check.grab_focus()
	elif GameState.filter_dithering and dithering_check:
		dithering_check.grab_focus()
	elif GameState.filter_ps1 and ps1_check:
		ps1_check.grab_focus()
	elif GameState.filter_heatwave and heatwave_check:
		heatwave_check.grab_focus()
	elif filters_back_btn:
		filters_back_btn.grab_focus()

func _close_filters() -> void:
	var tw = create_tween()
	tw.tween_property(filters_screen, "modulate:a", 0.0, 0.2)
	tw.tween_callback(func():
		filters_screen.visible = false
		if opened_from_pause:
			pause_screen.visible = true
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			if filters_btn: filters_btn.grab_focus()
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	)


func _open_credits() -> void:
	_finish_timer_intro_immediately()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if settings_screen: settings_screen.visible = false
	if filters_screen: filters_screen.visible = false
	if controller_screen: controller_screen.visible = false
	credits_screen.visible = true
	credits_screen.modulate.a = 0.0
	
	var scroll_area = credits_vbox.get_node_or_null("ScrollArea") if credits_vbox else null
	if scroll_area:
		scroll_area.scroll_vertical = 0
		credits_scroll_acc = 0.0
		
	var tw = create_tween()
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(credits_screen, "modulate:a", 1.0, 0.25)
	await get_tree().process_frame
	if credits_back_btn: credits_back_btn.grab_focus()

func _close_credits() -> void:
	var tw = create_tween()
	tw.tween_property(credits_screen, "modulate:a", 0.0, 0.2)
	tw.tween_callback(func():
		credits_screen.visible = false
		if opened_from_pause:
			pause_screen.visible = true
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			if credits_btn: credits_btn.grab_focus()
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	)



var _toast_burst_tex: Texture2D = null

func _show_toast(kicker_kr: String, kicker_en: String, title_kr: String, title_en: String, desc_kr: String, desc_en: String, icon_path: String, color: Color, default_target_y: float, container: Control, sfx_path: String = "res://assets/audio/sfx/perk_hover.wav") -> void:
	if not container: return
	
	var is_kr = GameState.language == "KR"
	var body_font = galmuri_font if is_kr else inter_font
	var title_font = galmuri_font if is_kr else kenney_font
	
	var kicker_text = kicker_kr if is_kr else kicker_en
	var title_text = title_kr if is_kr else title_en
	var desc_text = desc_kr if is_kr else desc_en
	
	var custom_w = 500.0
	var available_text_w = custom_w - 86.0 # 16 left + 40 icon + 14 separation + 16 right
	var text_w = body_font.get_string_size(desc_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x if body_font else 0.0
	var is_multiline = text_w > available_text_w
	var plate_h = 88.0 if is_multiline else 72.0
	
	# Root Toast Plate
	var toast = Control.new()
	toast.name = "ToastPlate"
	toast.custom_minimum_size = Vector2(custom_w, plate_h)
	toast.size = Vector2(custom_w, plate_h)
	toast.process_mode = Node.PROCESS_MODE_PAUSABLE
	
	# Main Panel (Cyberpunk Arcade Plate)
	var panel = PanelContainer.new()
	panel.name = "Panel"
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.02, 0.06, 0.82)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(color.r, color.g, color.b, 0.45)
	style.set_corner_radius_all(4) # Strict 4px plate rule
	style.shadow_color = Color(0, 0, 0, 0.35) # Softened shadow
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 2)
	panel.add_theme_stylebox_override("panel", style)
	toast.add_child(panel)
	
	# Content Margin Container (Symmetrical 16px horizontal; 10px top, 12px bottom)
	var margin = MarginContainer.new()
	margin.name = "ContentMargin"
	margin.z_index = 2
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 12 if is_multiline else 10)
	panel.add_child(margin)
	
	# Content Row
	var content_row = HBoxContainer.new()
	content_row.name = "ContentRow"
	content_row.add_theme_constant_override("separation", 14)
	content_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	margin.add_child(content_row)
	
	# Recessed Icon Plate (40x40, 4px corner radius, 1px border)
	var icon_plate = PanelContainer.new()
	icon_plate.name = "IconPlate"
	icon_plate.custom_minimum_size = Vector2(40, 40)
	icon_plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon_plate.pivot_offset = Vector2(20, 20)
	
	var plate_style = StyleBoxFlat.new()
	plate_style.bg_color = Color(0.015, 0.01, 0.03, 0.88)
	plate_style.border_width_left = 1
	plate_style.border_width_top = 1
	plate_style.border_width_right = 1
	plate_style.border_width_bottom = 1
	plate_style.border_color = Color(color.r, color.g, color.b, 0.45)
	plate_style.set_corner_radius_all(4)
	icon_plate.add_theme_stylebox_override("panel", plate_style)
	
	var icon_tex = TextureRect.new()
	if icon_path != "" and ResourceLoader.exists(icon_path):
		icon_tex.texture = load(icon_path)
	icon_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_tex.custom_minimum_size = Vector2(26, 26)
	icon_tex.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon_tex.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon_tex.modulate = Color.WHITE
	icon_plate.add_child(icon_tex)
	content_row.add_child(icon_plate)
	
	# Text Column
	var text_col = VBoxContainer.new()
	text_col.name = "TextCol"
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.alignment = BoxContainer.ALIGNMENT_CENTER
	text_col.add_theme_constant_override("separation", 2)
	content_row.add_child(text_col)
	
	# 1. Kicker Label (10px, Body Typeface, Accent Color, 1px Letter Spacing)
	var kicker_lbl = Label.new()
	kicker_lbl.name = "KickerLabel"
	kicker_lbl.text = kicker_text
	if body_font: kicker_lbl.add_theme_font_override("font", body_font)
	kicker_lbl.add_theme_font_size_override("font_size", 10)
	kicker_lbl.add_theme_color_override("font_color", color)
	kicker_lbl.add_theme_constant_override("letter_spacing", 1)
	text_col.add_child(kicker_lbl)
	
	# 2. Main Title Label (14px, Title Typeface, Crisp White with 3px Black Outline)
	var title_lbl = Label.new()
	title_lbl.name = "TitleLabel"
	title_lbl.text = title_text
	if title_font: title_lbl.add_theme_font_override("font", title_font)
	title_lbl.add_theme_font_size_override("font_size", 14)
	title_lbl.add_theme_color_override("font_color", Color.WHITE)
	title_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	title_lbl.add_theme_constant_override("outline_size", 3)
	text_col.add_child(title_lbl)
	
	# 3. Description Label (12px, Body Typeface, Off-White with 2px Black Outline)
	var desc_lbl = Label.new()
	desc_lbl.name = "DescLabel"
	desc_lbl.text = desc_text
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if body_font: desc_lbl.add_theme_font_override("font", body_font)
	desc_lbl.add_theme_font_size_override("font_size", 12)
	desc_lbl.add_theme_color_override("font_color", Color(0.85, 0.88, 0.92))
	desc_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	desc_lbl.add_theme_constant_override("outline_size", 2)
	text_col.add_child(desc_lbl)
	
	# 4. Auto-Dismiss Depletion Bar (1.5px Hairline nested within 4px corner curves)
	var depletion_bar = ColorRect.new()
	depletion_bar.name = "DepletionBar"
	depletion_bar.z_index = 3
	depletion_bar.color = color
	depletion_bar.layout_mode = 1
	depletion_bar.anchors_preset = Control.PRESET_BOTTOM_WIDE
	depletion_bar.offset_left = 4.0
	depletion_bar.offset_top = -2.0
	depletion_bar.offset_right = -4.0
	depletion_bar.offset_bottom = 0.0
	depletion_bar.pivot_offset = Vector2.ZERO
	toast.add_child(depletion_bar)
	
	# Dynamic target Y positioning: Stacks cleanly below any existing active toasts
	var target_y = default_target_y
	if container.get_child_count() > 0:
		var last_child = container.get_child(container.get_child_count() - 1) as Control
		if is_instance_valid(last_child):
			target_y = max(target_y, last_child.position.y + last_child.size.y + 12.0)
	elif container == buff_toast_container and achievement_toast_container and achievement_toast_container.get_child_count() > 0:
		var ach_child = achievement_toast_container.get_child(achievement_toast_container.get_child_count() - 1) as Control
		if is_instance_valid(ach_child):
			target_y = max(target_y, ach_child.position.y + ach_child.size.y + 12.0)
	elif container == buff_toast_container and achievement_toast_container and achievement_toast_container.get_child_count() == 0:
		target_y = 24.0
		
	# Center horizontally relative to center-top container
	toast.position = Vector2(-custom_w / 2.0, -100.0)
	panel.modulate.a = 0.0
	icon_plate.scale = Vector2(0.6, 0.6)
	container.add_child(toast)
	
	# SFX
	var sfx = AudioStreamPlayer.new()
	if sfx_path != "" and ResourceLoader.exists(sfx_path):
		sfx.stream = load(sfx_path)
	else:
		sfx.stream = load("res://assets/audio/sfx/perk_hover.wav")
	sfx.volume_db = linear_to_db(GameState.sfx_volume) - 2.0
	sfx.bus = "SFX_UI"
	toast.add_child(sfx)
	sfx.play()
	
	# Rive-authored Toast Burst VFX (clipped inside toast plate, behind IconPlate & TextCol)
	if not reduce_motion:
		if _toast_burst_tex == null and ResourceLoader.exists("res://assets/ui/vfx/toast_burst_sheet.png"):
			_toast_burst_tex = load("res://assets/ui/vfx/toast_burst_sheet.png")
		if _toast_burst_tex != null:
			var burst_clip = Control.new()
			burst_clip.name = "ToastBurstClip"
			burst_clip.clip_contents = true
			burst_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			burst_clip.z_index = 1
			burst_clip.position = Vector2(1.0, 1.0)
			burst_clip.size = Vector2(custom_w - 2.0, plate_h - 2.0)
			toast.add_child(burst_clip)

			var burst_atlas = AtlasTexture.new()
			burst_atlas.atlas = TOAST_BURST_TEX
			burst_atlas.region = Rect2(0, 0, 128, 128)

			var burst_rect = TextureRect.new()
			burst_rect.name = "ToastBurstVFX"
			burst_rect.texture = burst_atlas
			burst_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			burst_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			burst_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			burst_rect.material = _get_shared_add_mat()
			burst_rect.modulate = Color(color.r * 2.0, color.g * 2.0, color.b * 2.0, 1.0)
			# Centered on IconPlate (16px left + 20px half-icon = 36px, vertical center = plate_h / 2)
			var burst_size = 120.0
			burst_rect.size = Vector2(burst_size, burst_size)
			burst_rect.position = Vector2(36.0 - burst_size * 0.5 - 1.0, plate_h * 0.5 - burst_size * 0.5 - 1.0)
			burst_clip.add_child(burst_rect)

			var tw_burst = create_tween().bind_node(toast).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			# Primary celebration burst on landing
			tw_burst.tween_method(func(f_idx: int):
				if is_instance_valid(burst_atlas):
					var col_i = f_idx % 8
					var row_i = f_idx / 8
					burst_atlas.region = Rect2(col_i * 128, row_i * 128, 128, 128)
			, 0, 47, 0.85).set_delay(0.24)
			# Calm rest, then one softer echo pulse (0.65x brightness)
			tw_burst.tween_interval(1.10)
			tw_burst.tween_callback(func():
				if is_instance_valid(burst_rect):
					burst_rect.modulate = Color(color.r * 1.3, color.g * 1.3, color.b * 1.3, 1.0)
			)
			tw_burst.tween_method(func(f_idx: int):
				if is_instance_valid(burst_atlas):
					var col_i = f_idx % 8
					var row_i = f_idx / 8
					burst_atlas.region = Rect2(col_i * 128, row_i * 128, 128, 128)
			, 0, 47, 0.85)
			tw_burst.tween_callback(burst_clip.queue_free)

	# Entrance Animation
	var tw = create_tween().set_parallel(true).bind_node(toast)
	tw.tween_property(toast, "position:y", target_y, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(icon_plate, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.08)
	
	# Depletion Countdown Bar (4.0s duration)
	var lifespan = 4.0
	var tw_bar = create_tween().bind_node(toast)
	tw_bar.tween_property(depletion_bar, "scale:x", 0.0, lifespan).set_trans(Tween.TRANS_LINEAR)
	
	await get_tree().create_timer(lifespan).timeout
	if not is_instance_valid(toast): return
	
	# Exit Animation: Float upward and fade out smoothly
	var tw_out = create_tween().set_parallel(true).bind_node(toast)
	tw_out.tween_property(toast, "position:y", target_y - 24.0, 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw_out.tween_property(panel, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	await tw_out.finished
	if is_instance_valid(toast):
		toast.queue_free()

func show_high_score_toast(new_score: int) -> void:
	var s = str(new_score)
	var formatted = ""
	var count = 0
	for i in range(s.length() - 1, -1, -1):
		formatted = s[i] + formatted
		count += 1
		if count % 3 == 0 and i != 0:
			formatted = "," + formatted
			
	var title_en = "%s PTS" % formatted
	var title_kr = "%s 점" % formatted
	var desc_en = "All-time record surpassed! Keep pushing the limits!"
	var desc_kr = "역대 최고 기록을 돌파했습니다! 한계를 뛰어넘으세요!"
	
	_show_toast(
		"[ 최고 기록 경신! ]", "[ NEW HIGH SCORE! ]",
		title_kr, title_en,
		desc_kr, desc_en,
		"res://assets/ui/achievements/trophy.png",
		Color(1.0, 0.85, 0.2, 1.0),
		24.0,
		achievement_toast_container,
		"res://assets/audio/sfx/perk_select.mp3"
	)
	
	# Celebratory gold bounce and pulse on score label
	if score_label and not reduce_motion:
		var tw = create_tween().set_parallel(true)
		score_label.pivot_offset = Vector2(score_label.size.x, score_label.size.y / 2.0)
		score_label.scale = Vector2(1.35, 1.35)
		tw.tween_property(score_label, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(score_label, "modulate", Color(2.2, 1.9, 0.6, 1.0), 0.15)
		tw.chain().tween_property(score_label, "modulate", Color.WHITE, 0.35)

func show_achievement_toast(id: String) -> void:
	if not GameState.ACHIEVEMENTS.has(id): return
	var ach = GameState.ACHIEVEMENTS[id]
	_show_toast(
		"[ 업적 달성 ]", "[ ACHIEVEMENT UNLOCKED ]",
		ach.get("title_kr", ""), ach.get("title_en", ""),
		ach.get("desc_kr", ""), ach.get("desc_en", ""),
		ach.get("icon", ""),
		Color(1.0, 0.85, 0.2, 1.0),
		24.0,
		achievement_toast_container
	)

func show_buff_toast(id: String) -> void:
	if not GameState.BUFFS.has(id): return
	var buff = GameState.BUFFS[id]
	_show_toast(
		"[ 버프 활성화 ]", "[ BUFF UNLOCKED ]",
		buff.get("title_kr", ""), buff.get("title_en", ""),
		buff.get("desc_kr", ""), buff.get("desc_en", ""),
		buff.get("icon", ""),
		Color(0.2, 0.8, 1.0, 1.0),
		106.0,
		buff_toast_container
	)

func hide_win_screen() -> void:
	end_overtime()
	if win_screen:
		win_screen.visible = false
		win_screen.modulate.a = 0.0

var timer_pulse_active: bool = false
var timer_pulse_tween: Tween = null
var _last_urgency_sec: int = -1
var flying_timer_label: Label = null
var timer_intro_active: bool = false
var timer_intro_tween: Tween = null

func start_overtime() -> void:
	is_overtime = true
	_stop_timer_pulse()
	if timer_label:
		var ot_text = "[ 연장전 ]" if GameState.language == "KR" else "[ OVERTIME ]"
		timer_label.text = ot_text
		timer_label.add_theme_color_override("font_color", Color(1.0, 0.22, 0.22, 1.0))
		if not reduce_motion:
			if is_instance_valid(overtime_tween):
				overtime_tween.kill()
			overtime_tween = create_tween().set_loops()
			overtime_tween.tween_property(timer_label, "modulate", Color(1.4, 0.3, 0.3, 1.0), 0.3).set_trans(Tween.TRANS_SINE)
			overtime_tween.tween_property(timer_label, "modulate", Color(1.0, 0.8, 0.8, 0.7), 0.3).set_trans(Tween.TRANS_SINE)
	if score_label:
		score_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3, 1.0))

func end_overtime() -> void:
	is_overtime = false
	if is_instance_valid(overtime_tween):
		overtime_tween.kill()
		overtime_tween = null
	if timer_label:
		timer_label.modulate = Color.WHITE
		timer_label.scale = Vector2.ONE
		timer_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2, 1.0))
		var prefix = "시간: " if GameState.language == "KR" else "TIME: "
		timer_label.text = prefix + "0:00"
	if score_label:
		score_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3, 1.0))

func update_overtime_score_burn(current_score: int, _burn_amount: int) -> void:
	_update_score_display(current_score)
	if score_label:
		score_label.add_theme_color_override("font_color", Color(1.0, 0.25, 0.25, 1.0))
		if not reduce_motion and score_label.scale == Vector2.ONE:
			var tw = create_tween()
			score_label.scale = Vector2(1.08, 1.08)
			tw.tween_property(score_label, "scale", Vector2.ONE, 0.15)

func _finish_timer_intro_immediately() -> void:
	if is_instance_valid(timer_intro_tween):
		timer_intro_tween.kill()
		timer_intro_tween = null
	if is_instance_valid(flying_timer_label):
		flying_timer_label.queue_free()
		flying_timer_label = null
	timer_intro_active = false
	if is_instance_valid(timer_label):
		timer_label.modulate.a = 1.0
		timer_label.scale = Vector2.ONE

func _is_any_menu_open() -> bool:
	if get_tree().paused: return true
	if pause_screen and pause_screen.visible: return true
	if settings_screen and settings_screen.visible: return true
	if filters_screen and filters_screen.visible: return true
	if controller_screen and controller_screen.visible: return true
	if credits_screen and credits_screen.visible: return true
	if achievements_screen and achievements_screen.visible: return true
	if buffs_screen and buffs_screen.visible: return true
	if drafting_screen and drafting_screen.visible: return true
	if weapon_wheel and weapon_wheel.active: return true
	if win_screen and win_screen.visible: return true
	if end_screen and end_screen.visible: return true
	if lose_screen and lose_screen.visible: return true
	return false

func present_wave_timer(initial_seconds: float) -> void:
	if not timer_label or initial_seconds <= 0.0: return
	
	_finish_timer_intro_immediately()
	
	var is_kr = (GameState.language == "KR")
	var font_path = "res://assets/fonts/Galmuri11.ttf" if is_kr else "res://assets/ui/fonts/Fonts/Kenney Future.ttf"
	var font = load(font_path)
	var font_sz = 22
	
	var mins = int(initial_seconds) / 60
	var secs = int(initial_seconds) % 60
	var time_formatted = "%d:%02d" % [mins, secs]
	var prefix = "시간: " if is_kr else "TIME: "
	var full_text = prefix + time_formatted
	
	# Update stationary top-right timer text immediately
	timer_label.text = full_text

	# If any menu is open or game is paused, keep stationary timer visible and skip the center intro
	if _is_any_menu_open():
		timer_label.modulate.a = 1.0
		timer_label.scale = Vector2.ONE
		timer_intro_active = false
		return
	
	# Keep stationary top-right timer hidden during the intro presentation
	timer_label.modulate.a = 0.0
	
	# Determine virtual canvas 2D dimensions
	var canvas_size = Vector2(1280, 720)
	if is_instance_valid($HUD) and $HUD.size.x > 0 and $HUD.size.y > 0:
		canvas_size = $HUD.size
	
	var text_sz = font.get_string_size(full_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_sz)
	var label_width = text_sz.x + 8.0
	var label_height = text_sz.y + 8.0
	
	# Strict center coordinates within canvas space
	var center_start = Vector2(
		(canvas_size.x * 0.5) - (label_width * 0.5),
		(canvas_size.y * 0.5) - (label_height * 0.5) - 20.0
	)
	var target_pos = Vector2(
		canvas_size.x - 24.0 - label_width,
		24.0
	)
	if is_instance_valid(timer_label) and timer_label.global_position.y > 0:
		target_pos.y = timer_label.global_position.y
	
	flying_timer_label = Label.new()
	flying_timer_label.name = "FlyingWaveTimer"
	flying_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	flying_timer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	flying_timer_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flying_timer_label.z_index = 0
	$HUD.add_child(flying_timer_label)
	if pause_screen:
		$HUD.move_child(flying_timer_label, pause_screen.get_index())
	
	_style_lbl(flying_timer_label, font_sz, Color(1.0, 0.8, 0.2, 1.0), 3, Color.BLACK, font)
	flying_timer_label.text = full_text
	flying_timer_label.custom_minimum_size = Vector2(label_width, label_height)
	flying_timer_label.size = Vector2(label_width, label_height)
	flying_timer_label.pivot_offset = Vector2(label_width * 0.5, label_height * 0.5)
	
	# Place strictly at center before appearing
	flying_timer_label.position = center_start
	flying_timer_label.scale = Vector2(1.6, 1.6)
	flying_timer_label.modulate = Color(1.0, 0.85, 0.2, 0.0)
	flying_timer_label.visible = true
	timer_intro_active = true
	
	if reduce_motion:
		timer_intro_tween = create_tween()
		timer_intro_tween.tween_property(flying_timer_label, "modulate:a", 1.0, 0.25)
		timer_intro_tween.tween_interval(2.5)
		timer_intro_tween.tween_property(flying_timer_label, "modulate:a", 0.0, 0.2)
		timer_intro_tween.tween_callback(func():
			if is_instance_valid(flying_timer_label):
				flying_timer_label.queue_free()
				flying_timer_label = null
			if is_instance_valid(timer_label):
				timer_label.modulate.a = 1.0
			timer_intro_active = false
		)
		return
	
	_play_ui_tick()
	
	# Clean sequential tween: 
	# 1. Fade in quickly at center (0.25s)
	# 2. Stay strictly at center for 2.5s (live countdown readable by player)
	# 3. Smooth glide to top-right corner (0.85s)
	# 4. Settle seamlessly onto stationary timer_label
	timer_intro_tween = create_tween()
	
	timer_intro_tween.tween_property(flying_timer_label, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	timer_intro_tween.tween_interval(2.5)
	timer_intro_tween.tween_property(flying_timer_label, "position", target_pos, 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	timer_intro_tween.parallel().tween_property(flying_timer_label, "scale", Vector2.ONE, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	timer_intro_tween.tween_callback(func():
		if is_instance_valid(flying_timer_label):
			flying_timer_label.queue_free()
			flying_timer_label = null
		if is_instance_valid(timer_label):
			timer_label.modulate.a = 1.0
			timer_label.scale = Vector2.ONE
		timer_intro_active = false
	)

func _stop_timer_pulse() -> void:
	timer_pulse_active = false
	_last_urgency_sec = -1
	if is_instance_valid(timer_pulse_tween):
		timer_pulse_tween.kill()
		timer_pulse_tween = null
	_finish_timer_intro_immediately()
	if timer_label:
		timer_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2, 1.0))

func _on_timer_tick(seconds: float) -> void:
	if not timer_label: return
	if is_overtime:
		var ot_text = "[ 연장전 ]" if GameState.language == "KR" else "[ OVERTIME ]"
		timer_label.text = ot_text
		timer_label.add_theme_color_override("font_color", Color(1.0, 0.22, 0.22, 1.0))
		if timer_intro_active and is_instance_valid(flying_timer_label) and flying_timer_label.visible:
			flying_timer_label.text = ot_text
		return
	var total_secs = max(0, int(ceil(seconds))) if seconds > 0.0 else 0
	var mins = total_secs / 60
	var secs = total_secs % 60
	
	var prefix = "시간: " if GameState.language == "KR" else "TIME: "
	timer_label.text = prefix + ("%d:%02d" % [mins, secs])
	if timer_intro_active and is_instance_valid(flying_timer_label) and flying_timer_label.visible:
		flying_timer_label.text = timer_label.text

	if seconds <= 10.0 and seconds > 0.0:
		timer_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.2, 1.0))
		if reduce_motion:
			# Reduced motion: suppress all animated pulses and bounces
			if is_instance_valid(timer_pulse_tween):
				timer_pulse_tween.kill()
				timer_pulse_tween = null
			timer_label.modulate.a = 1.0
			timer_label.scale = Vector2.ONE
		else:
			if not timer_pulse_active or not is_instance_valid(timer_pulse_tween):
				timer_pulse_active = true
				if is_instance_valid(timer_pulse_tween):
					timer_pulse_tween.kill()
				timer_pulse_tween = create_tween().set_loops()
				timer_pulse_tween.tween_property(timer_label, "modulate:a", 0.4, 0.35).set_trans(Tween.TRANS_SINE)
				timer_pulse_tween.tween_property(timer_label, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE)
			
			if total_secs != _last_urgency_sec:
				_last_urgency_sec = total_secs
				timer_label.pivot_offset = Vector2(timer_label.size.x, timer_label.size.y / 2.0)
				var bounce_tw = create_tween()
				timer_label.scale = Vector2(1.12, 1.12)
				bounce_tw.tween_property(timer_label, "scale", Vector2.ONE, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	else:
		if timer_pulse_active or seconds <= 0.0:
			_stop_timer_pulse()

func show_combo(active: bool) -> void:
	if not combo_label: return
	
	if active:
		combo_label.visible = true
		combo_label.modulate = Color(1, 1, 1, 0)
		combo_label.scale = Vector2.ONE
		var tw = create_tween()
		tw.set_parallel(true)
		tw.tween_property(combo_label, "modulate:a", 1.0, 0.2)
		tw.tween_property(combo_label, "scale", Vector2(1.0, 1.0), 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	else:
		last_callout_tier = 0
		if callout_label: callout_label.visible = false
		if combo_label.visible:
			var tw = create_tween()
			tw.tween_property(combo_label, "modulate:a", 0.0, 0.2)
			tw.tween_callback(func(): combo_label.visible = false)

func update_combo_text(mult: float) -> void:
	if not combo_label: return
	combo_label.text = "%.2fx COMBO!" % mult
	
	if callout_label:
		var tier = 0
		var callout_text = ""
		if mult >= 3.0:
			tier = 4
			callout_text = "절대영도!" if GameState.language == "KR" else "SUB-ZERO!"
		elif mult >= 2.5:
			tier = 3
			callout_text = "빙점!" if GameState.language == "KR" else "ICE COLD!"
		elif mult >= 2.0:
			tier = 2
			callout_text = "짜릿해!" if GameState.language == "KR" else "FROSTY!"
		elif mult >= 1.5:
			tier = 1
			callout_text = "시원해!" if GameState.language == "KR" else "CHILL!"
			
		if tier > last_callout_tier:
			last_callout_tier = tier
			callout_label.text = callout_text
			callout_label.visible = true
			callout_label.modulate = Color(1, 1, 1, 1)
			callout_label.scale = Vector2.ONE * 0.5
			callout_label.rotation = randf_range(-0.1, 0.1)
			
			var c_tw = create_tween()
			c_tw.set_parallel(true)
			c_tw.tween_property(callout_label, "scale", Vector2(1.2, 1.2), 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
			c_tw.chain().tween_property(callout_label, "scale", Vector2(1.0, 1.0), 0.2).set_ease(Tween.EASE_IN_OUT)
			c_tw.parallel().tween_property(callout_label, "modulate:a", 0.0, 1.5).set_delay(1.0)
			c_tw.chain().tween_callback(func(): callout_label.visible = false)

func _on_supernova_triggered() -> void:
	var flash = ColorRect.new()
	flash.color = Color(1.0, 1.0, 1.0, 0.0) # Start transparent
	flash.anchor_right = 1.0
	flash.anchor_bottom = 1.0
	flash.z_index = 200
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash)
	
	var tw = create_tween()
	# Sync with the sun expansion in Main.gd (1.2 seconds), but fade in smoothly to give an evaporating effect
	tw.tween_property(flash, "color:a", 1.0, 1.2).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	# Hold for 0.5s impact
	tw.tween_interval(0.5)
	# Reveal game over UI (it takes 0.4s to fade in)
	tw.tween_callback(show_lose_screen)
	# Wait for LoseScreen to fully fade in before removing the solid white flash!
	tw.tween_interval(0.5)
	# Fade whiteout away
	tw.tween_property(flash, "color:a", 0.0, 1.0)
	tw.tween_callback(flash.queue_free)

func _on_timer_expired() -> void:
	show_lose_screen()

func _build_recap_stat_row(icon_path: String, label_text: String, value_text: String, is_new_best: bool = false, badge_text: String = "", is_kr: bool = false) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.custom_minimum_size = Vector2(380, 32)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	row.add_theme_constant_override("separation", 10)
	
	# Retro Icon Plate (32x32)
	var plate = PanelContainer.new()
	plate.custom_minimum_size = Vector2(32, 32)
	plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var plate_style = StyleBoxFlat.new()
	plate_style.bg_color = Color(0.08, 0.05, 0.12, 0.75)
	plate_style.border_color = Color(1.0, 0.85, 0.2, 0.5)
	plate_style.set_border_width_all(1)
	plate_style.set_corner_radius_all(4)
	plate.add_theme_stylebox_override("panel", plate_style)
	
	var icon_rect = TextureRect.new()
	icon_rect.texture = load(icon_path)
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.custom_minimum_size = Vector2(20, 20)
	icon_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_rect.modulate = Color(1.0, 0.85, 0.2, 1.0)
	plate.add_child(icon_rect)
	row.add_child(plate)
	
	# Stat Label
	var name_lbl = Label.new()
	name_lbl.text = label_text
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var body_font = galmuri_font if is_kr else inter_font
	_style_lbl(name_lbl, 16 if is_kr else 15, Color(1.0, 1.0, 1.0, 0.85), 2, Color.BLACK, body_font)
	row.add_child(name_lbl)
	
	# Expanding Spacer
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	
	# Value Label
	var val_lbl = Label.new()
	val_lbl.text = value_text
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var val_font = galmuri_font if is_kr else kenney_font
	_style_lbl(val_lbl, 16 if is_kr else 18, Color(1.0, 0.85, 0.2, 1.0), 2, Color.BLACK, val_font)
	row.add_child(val_lbl)
	
	# Milestone Badge (if new best)
	if is_new_best and badge_text != "":
		var badge = PanelContainer.new()
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var b_style = StyleBoxFlat.new()
		b_style.bg_color = Color(1.0, 0.85, 0.2, 0.15)
		b_style.border_color = Color(1.0, 0.85, 0.2, 0.8)
		b_style.set_border_width_all(1)
		b_style.set_corner_radius_all(4)
		b_style.content_margin_left = 6
		b_style.content_margin_right = 6
		b_style.content_margin_top = 2
		b_style.content_margin_bottom = 2
		badge.add_theme_stylebox_override("panel", b_style)
		
		var badge_lbl = Label.new()
		badge_lbl.text = badge_text
		var b_font = galmuri_font if is_kr else kenney_font
		_style_lbl(badge_lbl, 11 if is_kr else 10, Color(1.0, 0.85, 0.2, 1.0), 1, Color.BLACK, b_font)
		badge.add_child(badge_lbl)
		row.add_child(badge)
		
	return row

func show_lose_screen() -> void:
	if not lose_screen: return
	_finish_timer_intro_immediately()
	end_overtime()
	if weapon_wheel and weapon_wheel.has_method("close_immediate"):
		weapon_wheel.close_immediate()
	elif weapon_wheel and weapon_wheel.active:
		weapon_wheel.close()
	Engine.time_scale = 1.0
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	# Hide legacy bare labels
	if lose_level_lbl:
		lose_level_lbl.hide()
	if lose_wave_time_lbl:
		lose_wave_time_lbl.hide()
		
	var is_kr = GameState.language == "KR"
	
	if was_bankruptcy_defeat:
		was_bankruptcy_defeat = false
		if lose_title2_lbl:
			var title_font: Font = galmuri_font if is_kr else kenney_font
			lose_title2_lbl.text = "파산: 점수를 모두 소진했습니다" if is_kr else "BANKRUPT: ALL SCORE DEPLETED"
			lose_title2_lbl.show()
			_style_lbl(lose_title2_lbl, 24, Color(1.0, 0.35, 0.35, 1.0), 3, Color.BLACK, title_font)
	elif lose_title2_lbl:
		lose_title2_lbl.hide()
	
	var format_int = func(num: int) -> String:
		var num_str = str(num)
		var res = ""
		for i in range(num_str.length()):
			if i > 0 and i % 3 == 0:
				res = "," + res
			res = num_str[num_str.length() - 1 - i] + res
		return res
		
	var lose_vbox = lose_screen.get_node_or_null("VBoxContainer")
	if not lose_vbox:
		lose_vbox = lose_screen.get_node_or_null("ColorRect/VBoxContainer")
	if lose_vbox:
		var stats_container = lose_vbox.get_node_or_null("LoseStatsContainer")
		if not stats_container:
			stats_container = VBoxContainer.new()
			stats_container.name = "LoseStatsContainer"
			stats_container.custom_minimum_size = Vector2(380, 0)
			stats_container.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			stats_container.alignment = BoxContainer.ALIGNMENT_CENTER
			stats_container.add_theme_constant_override("separation", 10)
			lose_vbox.add_child(stats_container)
			if retry_btn:
				lose_vbox.move_child(stats_container, retry_btn.get_index())
		else:
			for child in stats_container.get_children():
				child.queue_free()
				
		if GameState.is_survival_mode:
			var m = int(GameState.survival_time) / 60
			var s = int(GameState.survival_time) % 60
			var is_new_best_wave = GameState.current_wave > GameState.best_wave
			var is_new_best_time = GameState.survival_time > GameState.best_survival_time
			var is_new_best_score = GameState.current_score >= GameState.high_score and GameState.current_score > 0
			
			var wave_val = ("%d웨이브" % GameState.current_wave) if is_kr else ("WAVE %d" % GameState.current_wave)
			var wave_row = _build_recap_stat_row(
				"res://assets/ui/achievements/sunset.png",
				"도달 웨이브" if is_kr else "WAVE REACHED",
				wave_val,
				is_new_best_wave,
				"최고 기록!" if is_kr else "NEW BEST!",
				is_kr
			)
			stats_container.add_child(wave_row)
			
			var time_val = "%02d:%02d" % [m, s]
			var time_row = _build_recap_stat_row(
				"res://assets/ui/menu_icons/pause.png",
				"생존 시간" if is_kr else "SURVIVAL TIME",
				time_val,
				is_new_best_time,
				"최고 기록!" if is_kr else "NEW BEST!",
				is_kr
			)
			stats_container.add_child(time_row)
			
			var score_val = format_int.call(GameState.current_score)
			var score_row = _build_recap_stat_row(
				"res://assets/ui/achievements/trophy.png",
				"최종 점수" if is_kr else "FINAL SCORE",
				score_val,
				is_new_best_score,
				"최고 기록!" if is_kr else "HIGH SCORE!",
				is_kr
			)
			stats_container.add_child(score_row)
			
			if is_new_best_time:
				GameState.best_survival_time = GameState.survival_time
			if is_new_best_wave:
				GameState.best_wave = GameState.current_wave
			if is_new_best_time or is_new_best_wave:
				GameState.save_settings()
		else:
			var is_new_best_score = GameState.current_score >= GameState.high_score and GameState.current_score > 0
			var level_val = ("레벨 %02d" % GameState.level) if is_kr else ("LEVEL %02d" % GameState.level)
			var level_row = _build_recap_stat_row(
				"res://assets/ui/achievements/sunset.png",
				"도전한 레벨" if is_kr else "LEVEL ATTEMPTED",
				level_val,
				false,
				"",
				is_kr
			)
			stats_container.add_child(level_row)
			
			var score_val = format_int.call(GameState.current_score)
			var score_row = _build_recap_stat_row(
				"res://assets/ui/achievements/trophy.png",
				"최종 점수" if is_kr else "FINAL SCORE",
				score_val,
				is_new_best_score,
				"최고 기록!" if is_kr else "HIGH SCORE!",
				is_kr
			)
			stats_container.add_child(score_row)
			
	lose_screen.modulate = Color(1.0, 1.0, 1.0, 0.0)
	lose_screen.visible = true
	var tw = create_tween()
	tw.tween_property(lose_screen, "modulate:a", 1.0, 0.4)
	tw.set_ease(Tween.EASE_OUT)
	await get_tree().process_frame
	if retry_btn: retry_btn.grab_focus()

func _on_phase2_started() -> void:
	var flash = ColorRect.new()
	flash.color = Color(1.0, 0.5, 0.0, 0.4)
	flash.anchor_right = 1.0
	flash.anchor_bottom = 1.0
	flash.z_index = 150
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash)
	var tw = create_tween()
	tw.tween_property(flash, "modulate:a", 0.0, 0.5)
	tw.tween_callback(flash.queue_free)
	
	if phase2_label:
		phase2_label.modulate.a = 0.0
		phase2_label.visible = true
		
	var p_tw = create_tween()
	p_tw.tween_property(phase2_label, "modulate:a", 1.0, 0.4)
	p_tw.tween_interval(2.0)
	p_tw.tween_property(phase2_label, "modulate:a", 0.0, 0.5)
	p_tw.tween_callback(func(): phase2_label.visible = false)

func _on_retry_pressed() -> void:
	Engine.time_scale = 1.0
	var was_survival = GameState.is_survival_mode
	GameState.reset()
	GameState.is_survival_mode = was_survival
	GameState.is_retrying = true
	get_tree().paused = false
	get_tree().call_deferred("reload_current_scene")

func _init_abandon_confirm_modal() -> void:
	if abandon_modal:
		return
	
	abandon_modal = Control.new()
	abandon_modal.name = "AbandonConfirmModal"
	abandon_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	abandon_modal.visible = false
	abandon_modal.z_index = 60
	
	var overlay = ColorRect.new()
	overlay.name = "Overlay"
	overlay.color = Color(0, 0, 0, 0.90)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	abandon_modal.add_child(overlay)
	
	var center = CenterContainer.new()
	center.name = "CenterContainer"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	abandon_modal.add_child(center)
	
	var panel = Panel.new()
	panel.name = "Panel"
	panel.custom_minimum_size = Vector2(440, 180)
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0, 0, 0, 0.96)
	panel_style.border_width_left = 2
	panel_style.border_width_top = 2
	panel_style.border_width_right = 2
	panel_style.border_width_bottom = 2
	panel_style.border_color = Color(1.0, 0.85, 0.2, 0.8)
	panel_style.corner_radius_top_left = 8
	panel_style.corner_radius_top_right = 8
	panel_style.corner_radius_bottom_left = 8
	panel_style.corner_radius_bottom_right = 8
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)
	
	var margin = MarginContainer.new()
	margin.name = "MarginContainer"
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", 32)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.name = "VBoxContainer"
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 32)
	margin.add_child(vbox)
	
	abandon_message_lbl = Label.new()
	abandon_message_lbl.name = "Message"
	abandon_message_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(abandon_message_lbl)
	
	var hbox = HBoxContainer.new()
	hbox.name = "HBoxContainer"
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 24)
	vbox.add_child(hbox)
	
	abandon_yes_btn = Button.new()
	abandon_yes_btn.name = "YesBtn"
	abandon_yes_btn.custom_minimum_size = Vector2(140, 48)
	hbox.add_child(abandon_yes_btn)
	
	abandon_no_btn = Button.new()
	abandon_no_btn.name = "NoBtn"
	abandon_no_btn.custom_minimum_size = Vector2(140, 48)
	hbox.add_child(abandon_no_btn)
	
	abandon_yes_btn.pressed.connect(func():
		_hide_abandon_confirm_modal()
		_on_menu_pressed()
	)
	abandon_no_btn.pressed.connect(_hide_abandon_confirm_modal)
	
	abandon_yes_btn.focus_neighbor_right = abandon_yes_btn.get_path_to(abandon_no_btn)
	abandon_no_btn.focus_neighbor_left = abandon_no_btn.get_path_to(abandon_yes_btn)
	
	if pause_screen:
		pause_screen.add_child(abandon_modal)

func _show_abandon_confirm_modal() -> void:
	if not abandon_modal:
		_init_abandon_confirm_modal()
	
	var is_kr = (GameState.language == "KR" or GameState.language == "kr")
	var font = galmuri_font if is_kr else kenney_font
	
	if abandon_message_lbl:
		abandon_message_lbl.text = "이번 런을 종료하시겠습니까?" if is_kr else "DO YOU WANT TO END THIS RUN?"
		if font: abandon_message_lbl.add_theme_font_override("font", font)
		abandon_message_lbl.add_theme_font_size_override("font_size", 22 if is_kr else 18)
		abandon_message_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
		abandon_message_lbl.add_theme_constant_override("outline_size", 2)
		abandon_message_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	
	if abandon_yes_btn and abandon_no_btn:
		abandon_yes_btn.text = "예" if is_kr else "YES"
		abandon_no_btn.text = "아니오" if is_kr else "NO"
		
		# Apply standard button styles (Primary - NO)
		var style_menu_btn = StyleBoxFlat.new()
		style_menu_btn.bg_color = Color(0, 0, 0, 0.4)
		style_menu_btn.border_color = Color(1.0, 0.85, 0.2, 0.6)
		style_menu_btn.set_border_width_all(2)
		style_menu_btn.set_corner_radius_all(0)
		
		var style_hover = style_menu_btn.duplicate()
		style_hover.bg_color = Color(1.0, 0.75, 0.15, 0.2)
		
		var style_pressed = style_menu_btn.duplicate()
		style_pressed.bg_color = Color(1.0, 0.85, 0.2, 0.4)
		style_pressed.border_color = Color(1.0, 0.9, 0.3, 1.0)
		
		var style_focus = StyleBoxFlat.new()
		style_focus.bg_color = Color(0, 0, 0, 0)
		style_focus.border_color = Color(1.0, 0.85, 0.2, 1.0)
		style_focus.set_border_width_all(2)
		style_focus.set_corner_radius_all(0)
		
		# Apply secondary button styles (Secondary - YES)
		var style_sec_btn = StyleBoxFlat.new()
		style_sec_btn.bg_color = Color(0, 0, 0, 0.3)
		style_sec_btn.border_color = Color(0.6, 0.6, 0.6, 0.4)
		style_sec_btn.set_border_width_all(2)
		style_sec_btn.set_corner_radius_all(0)
		
		var style_sec_hover = style_sec_btn.duplicate()
		style_sec_hover.bg_color = Color(0.4, 0.4, 0.4, 0.2)
		style_sec_hover.border_color = Color(0.8, 0.8, 0.8, 0.6)
		
		var style_sec_pressed = style_sec_btn.duplicate()
		style_sec_pressed.bg_color = Color(0.2, 0.2, 0.2, 0.4)
		style_sec_pressed.border_color = Color(0.5, 0.5, 0.5, 0.8)
		
		var style_sec_focus = StyleBoxFlat.new()
		style_sec_focus.bg_color = Color(0, 0, 0, 0)
		style_sec_focus.border_color = Color(0.6, 0.6, 0.6, 1.0)
		style_sec_focus.set_border_width_all(2)
		style_sec_focus.set_corner_radius_all(0)
		
		for btn in [abandon_yes_btn, abandon_no_btn]:
			var is_primary = (btn == abandon_no_btn)
			
			if font: btn.add_theme_font_override("font", font)
			btn.add_theme_font_size_override("font_size", 18 if is_kr else 16)
			
			var txt_color = Color(1.0, 0.85, 0.2, 1.0) if is_primary else Color(0.7, 0.7, 0.7, 1.0)
			var txt_hover = Color(1.0, 0.85, 0.2, 1.0) if is_primary else Color(0.9, 0.9, 0.9, 1.0)
			
			btn.add_theme_color_override("font_color", txt_color)
			btn.add_theme_color_override("font_hover_color", txt_hover)
			btn.add_theme_color_override("font_pressed_color", txt_color)
			btn.add_theme_color_override("font_focus_color", txt_color)
			btn.add_theme_constant_override("outline_size", 2)
			btn.add_theme_color_override("font_outline_color", Color.BLACK)
			
			btn.add_theme_stylebox_override("normal", style_menu_btn if is_primary else style_sec_btn)
			btn.add_theme_stylebox_override("hover", style_hover if is_primary else style_sec_hover)
			btn.add_theme_stylebox_override("pressed", style_pressed if is_primary else style_sec_pressed)
			btn.add_theme_stylebox_override("focus", style_focus if is_primary else style_sec_focus)
	
	var audio = AudioStreamPlayer.new()
	if ResourceLoader.exists("res://assets/audio/sfx/perk_hover.wav"):
		audio.stream = load("res://assets/audio/sfx/perk_hover.wav")
	audio.bus = "SFX_UI"
	add_child(audio)
	if audio.stream:
		audio.play()
		audio.finished.connect(audio.queue_free)
	else:
		audio.queue_free()
	
	abandon_modal.visible = true
	abandon_modal.modulate.a = 0.0
	abandon_modal.set_meta("is_hiding", false)
	
	var tw = create_tween()
	tw.tween_property(abandon_modal, "modulate:a", 1.0, 0.2)
	
	if abandon_no_btn:
		abandon_no_btn.grab_focus()

func _hide_abandon_confirm_modal() -> void:
	if not abandon_modal or not abandon_modal.visible: return
	if abandon_modal.get_meta("is_hiding", false): return
	abandon_modal.set_meta("is_hiding", true)
	
	var audio = AudioStreamPlayer.new()
	if ResourceLoader.exists("res://assets/audio/sfx/perk_hover.wav"):
		audio.stream = load("res://assets/audio/sfx/perk_hover.wav")
	audio.bus = "SFX_UI"
	add_child(audio)
	if audio.stream:
		audio.play()
		audio.finished.connect(audio.queue_free)
	else:
		audio.queue_free()
	
	var tw = create_tween()
	tw.tween_property(abandon_modal, "modulate:a", 0.0, 0.15)
	tw.tween_callback(func():
		abandon_modal.visible = false
		abandon_modal.set_meta("is_hiding", false)
		if pause_menu_btn:
			pause_menu_btn.grab_focus()
	)

func _on_menu_pressed() -> void:
	Engine.time_scale = 1.0
	GameState.reset()
	GameState.is_survival_mode = false
	GameState.is_retrying = false
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().call_deferred("change_scene_to_file", "res://scenes/Main.tscn")

func _on_end_play_again_pressed() -> void:
	Engine.time_scale = 1.0
	GameState.reset()
	GameState.is_survival_mode = false
	GameState.is_retrying = true
	get_tree().paused = false
	get_tree().call_deferred("change_scene_to_file", "res://scenes/Main.tscn")

func _on_end_menu_pressed() -> void:
	Engine.time_scale = 1.0
	GameState.reset()
	GameState.is_survival_mode = false
	GameState.is_retrying = false
	get_tree().paused = false
	get_tree().call_deferred("change_scene_to_file", "res://scenes/Main.tscn")

var _current_max_ice_charges: int = 1
var _ice_tween: Tween = null

func _draw_ice_notches() -> void:
	if not is_instance_valid(ice_notch_overlay) or _current_max_ice_charges <= 1:
		return
	if _current_max_ice_charges > 16:
		return
	var w = ice_notch_overlay.size.x
	var h = ice_notch_overlay.size.y
	if w <= 0: w = 200.0
	if h <= 0: h = 24.0
	var col = Color(0.02, 0.01, 0.05, 0.6)
	for i in range(1, _current_max_ice_charges):
		var x = round((w / float(_current_max_ice_charges)) * float(i))
		ice_notch_overlay.draw_line(Vector2(x, 2), Vector2(x, h - 2), col, 1.5)

func _get_shared_add_mat() -> CanvasItemMaterial:
	if _shared_add_mat == null:
		_shared_add_mat = CanvasItemMaterial.new()
		_shared_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _shared_add_mat

func _ensure_meter_ready_aura(plate: Control) -> Sprite2D:
	if not is_instance_valid(plate):
		return null
	var sp = Sprite2D.new()
	sp.name = "ReadyAuraVFX"
	sp.texture = METER_READY_AURA_TEX
	sp.hframes = 10
	sp.vframes = 6
	sp.frame = 0
	sp.position = Vector2(19, 19)
	sp.show_behind_parent = true
	sp.material = _get_shared_add_mat()
	sp.visible = false
	plate.add_child(sp)
	return sp

func _set_meter_aura_state(catastrom_active: bool, catastrom_color: Color, delta: float) -> void:
	var any_active = (catastrom_active or _ice_is_full) and not reduce_motion
	if any_active:
		_meter_aura_time += delta
	var f_idx = int(fmod(_meter_aura_time * 60.0, 60.0))

	if is_instance_valid(catastrom_plate):
		if not is_instance_valid(_catastrom_ready_aura):
			_catastrom_ready_aura = _ensure_meter_ready_aura(catastrom_plate)
		if is_instance_valid(_catastrom_ready_aura):
			_catastrom_ready_aura.visible = catastrom_active and not reduce_motion
			if _catastrom_ready_aura.visible:
				_catastrom_ready_aura.modulate = catastrom_color
				_catastrom_ready_aura.frame = f_idx

	if is_instance_valid(ice_plate):
		if not is_instance_valid(_ice_ready_aura):
			_ice_ready_aura = _ensure_meter_ready_aura(ice_plate)
		if is_instance_valid(_ice_ready_aura):
			_ice_ready_aura.visible = _ice_is_full and ice_row.visible and not reduce_motion
			if _ice_ready_aura.visible:
				_ice_ready_aura.modulate = Color(0.55, 0.92, 1.0, 1.0)
				_ice_ready_aura.frame = (f_idx + 15) % 60

func _play_gust_ripple(color: Color, flip_horizontal: bool = false) -> void:
	if reduce_motion or not is_instance_valid(weather_icon_container):
		return
	if not is_instance_valid(_gust_ripple_sprite):
		_gust_ripple_sprite = Sprite2D.new()
		_gust_ripple_sprite.name = "GustRippleVFX"
		_gust_ripple_sprite.texture = GUST_RIPPLE_TEX
		_gust_ripple_sprite.hframes = 4
		_gust_ripple_sprite.vframes = 12
		_gust_ripple_sprite.frame = 0
		_gust_ripple_sprite.position = Vector2(86.0, 22.0)
		_gust_ripple_sprite.scale = Vector2(170.0 / 172.0, 42.0 / 44.0)
		_gust_ripple_sprite.visible = false
		_gust_ripple_sprite.z_index = 0
		weather_icon_container.add_child(_gust_ripple_sprite)

	if is_instance_valid(_gust_ripple_tween):
		_gust_ripple_tween.kill()
	_gust_ripple_sprite.flip_h = flip_horizontal
	_gust_ripple_sprite.material = _get_shared_add_mat()
	_gust_ripple_sprite.modulate = Color(color.r * 1.4, color.g * 1.4, color.b * 1.4, 1.0)
	_gust_ripple_sprite.frame = 0
	_gust_ripple_sprite.visible = true
	_gust_ripple_tween = create_tween()
	_gust_ripple_tween.tween_method(func(f_idx: int):
		if is_instance_valid(_gust_ripple_sprite):
			_gust_ripple_sprite.frame = f_idx
	, 0, 47, 0.80)
	_gust_ripple_tween.tween_callback(func():
		if is_instance_valid(_gust_ripple_sprite):
			_gust_ripple_sprite.visible = false
	)

func play_hit_burst(color: Color = Color(1.0, 0.85, 0.2, 1.0)) -> void:
	if reduce_motion or not is_instance_valid(crosshair):
		return
	if not is_instance_valid(_hit_burst_sprite):
		_hit_burst_sprite = Sprite2D.new()
		_hit_burst_sprite.name = "HitBurstVFX"
		_hit_burst_sprite.texture = HIT_BURST_TEX
		_hit_burst_sprite.hframes = 6
		_hit_burst_sprite.vframes = 3
		_hit_burst_sprite.frame = 0
		_hit_burst_sprite.visible = false
		_hit_burst_sprite.z_index = 5
		if crosshair is Control:
			_hit_burst_sprite.position = crosshair.size * 0.5
		crosshair.add_child(_hit_burst_sprite)
	elif crosshair is Control:
		_hit_burst_sprite.position = crosshair.size * 0.5

	if is_instance_valid(_hit_burst_tween):
		_hit_burst_tween.kill()
	_hit_burst_sprite.modulate = color
	_hit_burst_sprite.frame = 0
	_hit_burst_sprite.visible = true
	_hit_burst_tween = create_tween()
	_hit_burst_tween.tween_method(func(f_idx: int):
		if is_instance_valid(_hit_burst_sprite):
			_hit_burst_sprite.frame = f_idx
	, 0, 17, 0.30)
	_hit_burst_tween.tween_callback(func():
		if is_instance_valid(_hit_burst_sprite):
			_hit_burst_sprite.visible = false
	)

func update_ice_charges(charges: int, max_charges: int) -> void:
	if max_charges <= 0 or (GameState.is_survival_mode and GameState.current_wave < 2 and charges <= 0):
		ice_row.visible = false
		_ice_is_full = false
		return

	ice_row.visible = true
	_current_max_ice_charges = max_charges
	_ice_is_full = (max_charges > 0 and charges >= max_charges)

	# Dim plate and container when completely empty
	var is_depleted = (charges == 0)
	if is_instance_valid(ice_plate):
		ice_plate.modulate.a = 0.45 if is_depleted else 1.0
		var i_sb = ice_plate.get_theme_stylebox("panel") as StyleBoxFlat
		if i_sb:
			i_sb.border_color = Color(0.55, 0.9, 1.0, 0.25 if is_depleted else 0.6)
	if is_instance_valid(ice_bar_container):
		ice_bar_container.modulate.a = 0.45 if is_depleted else 1.0

	if is_instance_valid(ice_bar):
		var target_val = (float(charges) / float(max_charges)) * 100.0 if max_charges > 0 else 0.0
		if reduce_motion:
			ice_bar.value = target_val
		else:
			if is_instance_valid(_ice_tween):
				_ice_tween.kill()
			_ice_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			_ice_tween.tween_property(ice_bar, "value", target_val, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	if is_instance_valid(ice_count_label):
		ice_count_label.text = "%d / %d" % [charges, max_charges]
		var is_kr = GameState.language == "KR"
		var font = galmuri_font if is_kr else kenney_font
		if font:
			ice_count_label.add_theme_font_override("font", font)
		ice_count_label.add_theme_font_size_override("font_size", 13 if is_kr else 12)
		ice_count_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7, 0.6) if is_depleted else Color.WHITE)

	if is_instance_valid(ice_notch_overlay):
		ice_notch_overlay.queue_redraw()

func show_toast(title: String, description: String, icon_input = "", color: Color = Color.WHITE, icon_modulate: Variant = null, kicker: String = "") -> void:
	if not toast_container: return
	
	var is_kr = GameState.language == "KR"
	var title_font: Font = galmuri_font if is_kr else kenney_font
	var body_font: Font = galmuri_font if is_kr else inter_font
	
	# Determine context-aware micro-category kicker tag if not supplied
	if kicker == "":
		var t_upper = title.to_upper()
		var icon_str = str(icon_input).to_lower()
		if "UNLOCK" in t_upper or "해금" in title or "padlock" in icon_str:
			kicker = "[ UNLOCK ]" if not is_kr else "[ 무기 해금 ]"
		elif "CELESTIAL" in t_upper or "각성" in title or "celestial" in icon_str:
			kicker = "[ TRANSCEND ]" if not is_kr else "[ 각성 준비 ]"
		elif "CATASTROM" in t_upper or "카타스트롬" in title or "DUNK" in t_upper or "덩크" in title or "catastrom" in icon_str:
			kicker = "[ DUNK READY ]" if not is_kr else "[ 덩크 준비 ]"
		elif "WEATHER" in t_upper or "기상" in title or "RAIN" in t_upper or "폭우" in title or "ECLIPSE" in t_upper or "일식" in title:
			kicker = "[ WEATHER EVENT ]" if not is_kr else "[ 기상 이변 ]"
		elif "DRONE" in t_upper or "드론" in title or "CACHE" in t_upper or "보급" in title or "drone" in icon_str:
			kicker = "[ SUPPLY DROP ]" if not is_kr else "[ 보급 전달 ]"
		elif "SHIELD" in t_upper or "실드" in title:
			kicker = "[ TACTICAL ALERT ]" if not is_kr else "[ 전술 경고 ]"
		elif "CONVERGENCE" in t_upper or "수렴" in title or "DRIVER" in t_upper or "드라이버" in title or "LATTICE" in t_upper or "격자" in title:
			kicker = "[ SOLAR CONVERGENCE ]" if not is_kr else "[ 태양 수렴 ]"
		else:
			kicker = "[ NOTICE ]" if not is_kr else "[ 알림 ]"
			
	var toast = Control.new()
	toast.custom_minimum_size = Vector2(380, 72)
	toast.size_flags_horizontal = Control.SIZE_SHRINK_END
	
	# Root Panel Container
	var panel = PanelContainer.new()
	panel.name = "Panel"
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.02, 0.06, 0.82)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(color.r, color.g, color.b, 0.35)
	style.set_corner_radius_all(4)
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 2)
	panel.add_theme_stylebox_override("panel", style)
	toast.add_child(panel)
	
	# Content Margin Container (Symmetrical 16px horizontal margins)
	var margin = MarginContainer.new()
	margin.name = "ContentMargin"
	margin.z_index = 2
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)
	
	# Content Row
	var content_row = HBoxContainer.new()
	content_row.name = "ContentRow"
	content_row.add_theme_constant_override("separation", 14)
	content_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	margin.add_child(content_row)
	
	# Recessed Icon Plate (40x40 even number dimensions, 4px corner radius)
	var icon_plate = PanelContainer.new()
	icon_plate.name = "IconPlate"
	icon_plate.custom_minimum_size = Vector2(40, 40)
	icon_plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon_plate.pivot_offset = Vector2(20, 20)
	
	var plate_style = StyleBoxFlat.new()
	plate_style.bg_color = Color(0.015, 0.01, 0.03, 0.88)
	plate_style.border_width_left = 1
	plate_style.border_width_top = 1
	plate_style.border_width_right = 1
	plate_style.border_width_bottom = 1
	plate_style.border_color = Color(color.r, color.g, color.b, 0.45)
	plate_style.set_corner_radius_all(4)
	icon_plate.add_theme_stylebox_override("panel", plate_style)
	
	# Resolve icon texture
	var tex: Texture2D = null
	var is_face_icon: bool = false
	if icon_input is Texture2D:
		tex = icon_input
	elif icon_input is String and icon_input != "":
		tex = load(icon_input)
		if "driver_" in icon_input or "face_" in icon_input:
			is_face_icon = true
			
	var icon_tex = TextureRect.new()
	if tex != null:
		icon_tex.texture = tex
	icon_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_tex.custom_minimum_size = Vector2(26, 26)
	icon_tex.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon_tex.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if icon_modulate != null:
		icon_tex.modulate = icon_modulate
	else:
		icon_tex.modulate = Color.WHITE if is_face_icon else color
	icon_plate.add_child(icon_tex)
	content_row.add_child(icon_plate)
	
	# Text Column
	var text_col = VBoxContainer.new()
	text_col.name = "TextCol"
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.alignment = BoxContainer.ALIGNMENT_CENTER
	text_col.add_theme_constant_override("separation", 2)
	content_row.add_child(text_col)
	
	# 1. Kicker Label (Micro-category tag) -> Uses BODY typeface
	var kicker_lbl = Label.new()
	kicker_lbl.name = "KickerLabel"
	kicker_lbl.text = kicker
	kicker_lbl.add_theme_font_override("font", body_font)
	kicker_lbl.add_theme_font_size_override("font_size", 10)
	kicker_lbl.add_theme_color_override("font_color", color)
	kicker_lbl.add_theme_constant_override("letter_spacing", 1)
	text_col.add_child(kicker_lbl)
	
	# 2. Main Title Label -> Uses TITLE typeface
	var title_lbl = Label.new()
	title_lbl.name = "TitleLabel"
	title_lbl.text = title
	title_lbl.add_theme_font_override("font", title_font)
	title_lbl.add_theme_font_size_override("font_size", 14)
	title_lbl.add_theme_color_override("font_color", Color.WHITE)
	title_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	title_lbl.add_theme_constant_override("outline_size", 3)
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text_col.add_child(title_lbl)
	
	# 3. Description Callout -> Uses BODY typeface
	var desc_lbl = Label.new()
	desc_lbl.name = "DescLabel"
	desc_lbl.text = description
	desc_lbl.add_theme_font_override("font", body_font)
	desc_lbl.add_theme_font_size_override("font_size", 12)
	desc_lbl.add_theme_color_override("font_color", Color(0.85, 0.88, 0.92))
	desc_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	desc_lbl.add_theme_constant_override("outline_size", 2)
	desc_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text_col.add_child(desc_lbl)
	
	# 4. Auto-Dismiss Depletion Bar (1.5px Hairline nested within 4px corner curves)
	var depletion_bar = ColorRect.new()
	depletion_bar.name = "DepletionBar"
	depletion_bar.z_index = 3
	depletion_bar.color = color
	depletion_bar.layout_mode = 1
	depletion_bar.anchors_preset = Control.PRESET_BOTTOM_WIDE
	depletion_bar.offset_left = 4.0
	depletion_bar.offset_top = -2.0
	depletion_bar.offset_right = -4.0
	depletion_bar.offset_bottom = 0.0
	depletion_bar.pivot_offset = Vector2.ZERO
	toast.add_child(depletion_bar)
	
	toast_container.add_child(toast)
	
	# Audio feedback
	var audio = AudioStreamPlayer.new()
	audio.stream = SFX_PERK_HOVER
	audio.volume_db = -8.0
	audio.bus = "SFX_UI"
	add_child(audio)
	audio.play()
	audio.finished.connect(audio.queue_free)
	
	# Initial entrance state
	panel.position.x = 400.0
	panel.modulate.a = 0.0
	icon_plate.scale = Vector2(0.6, 0.6)
	
	# Rive-authored Alert Sweep VFX (follows panel slide-in, behind ContentMargin)
	if not reduce_motion:
		var sweep_sp = Sprite2D.new()
		sweep_sp.name = "AlertSweepVFX"
		sweep_sp.texture = ALERT_SWEEP_TEX
		sweep_sp.hframes = 4
		sweep_sp.vframes = 9
		sweep_sp.frame = 0
		sweep_sp.position = Vector2(190.0, 36.0)
		sweep_sp.scale = Vector2(378.0 / 190.0, 70.0 / 36.0)
		sweep_sp.material = _get_shared_add_mat()
		sweep_sp.modulate = Color(color.r * 2.2, color.g * 2.2, color.b * 2.2, 1.0)
		sweep_sp.z_index = 1
		panel.add_child(sweep_sp)

		var tw_sweep = create_tween().bind_node(toast).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw_sweep.tween_method(func(f_idx: int):
			if is_instance_valid(sweep_sp):
				sweep_sp.frame = f_idx
		, 0, 35, 0.65).set_delay(0.24)
		tw_sweep.tween_callback(sweep_sp.queue_free)

	# Entrance Animation
	var tw = create_tween().set_parallel(true)
	tw.tween_property(panel, "position:x", 0.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(icon_plate, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.08)
	
	# Stagger dismissal so multiple toasts dismiss one by one without merging
	var current_time = Time.get_ticks_msec() / 1000.0
	var base_duration = 3.5
	var min_exit_time = current_time + base_duration
	if last_toast_exit_time > current_time:
		min_exit_time = max(min_exit_time, last_toast_exit_time + 1.2)
	last_toast_exit_time = min_exit_time
	var toast_duration = min_exit_time - current_time
	
	# Auto-dismiss Depletion Bar synced to this toast's specific lifespan
	var tw_bar = create_tween()
	tw_bar.tween_property(depletion_bar, "scale:x", 0.0, toast_duration).set_trans(Tween.TRANS_LINEAR)
	
	# Wait for display duration
	await get_tree().create_timer(toast_duration).timeout
	
	if not is_instance_valid(toast): return
	
	# Step 1: Slowly and smoothly fade to the right (keeping height intact so no overlap occurs)
	var tw_out = create_tween().set_parallel(true)
	if is_instance_valid(panel):
		tw_out.tween_property(panel, "position:x", 380.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw_out.tween_property(panel, "modulate:a", 0.0, 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	await tw_out.finished
	if not is_instance_valid(toast): return
	
	# Step 2: Now that this toast is completely invisible, collapse its slot so the next toast gently slides up
	var tw_collapse = create_tween()
	tw_collapse.tween_property(toast, "custom_minimum_size:y", 0.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	await tw_collapse.finished
	if is_instance_valid(toast):
		toast.queue_free()
	if is_instance_valid(audio):
		audio.queue_free()

func show_ice_unlock() -> void:
	var is_kr = GameState.language == "KR"
	var title = "아이스 버스트 해금" if is_kr else "ICE BURST UNLOCKED"
	var desc = "태양을 얼려 급속 냉각 [우클릭 / R]" if is_kr else "Freeze the Sun [RMB / R]"
	var kicker = "[ SKILL UNLOCK ]" if not is_kr else "[ 스킬 해금 ]"
	show_toast(title, desc, "res://assets/ui/hud_elements/meter_ice.svg", Color(0.5, 0.85, 1.0, 1.0), null, kicker)

func show_weapon_unlock() -> void:
	var is_kr = GameState.language == "KR"
	var title = "무기 해금됨" if is_kr else "WEAPON UNLOCKED"
	var desc = "[TAB]을 길게 눌러 장착" if is_kr else "Hold [TAB] to equip"
	var kicker = "[ WEAPON UNLOCK ]" if not is_kr else "[ 무기 해금 ]"
	show_toast(title, desc, "res://assets/ui/icons/padlock-open.svg", Color(1.0, 0.85, 0.20, 1.0), null, kicker)

func show_catastrom_unlock() -> void:
	var is_kr = GameState.language == "KR"
	var title = "카타스트롬 해금됨" if is_kr else "CATASTROM UNLOCKED"
	var desc = "태양을 바다로 덩크하라 [F]" if is_kr else "Dunk the Sun into the ocean [F]"
	var icon_path = "res://assets/ui/achievements/ball-glow.png" if OS.has_feature("safe_audio") else "res://assets/ui/Catastrom.png"
	var kicker = "[ DUNK READY ]" if not is_kr else "[ 덩크 준비 ]"
	show_toast(title, desc, icon_path, Color(0.8, 0.4, 1.0, 1.0), null, kicker)

func show_shield_shatter_hint() -> void:
	var is_kr = GameState.language == "KR"
	var title = "실드 파괴 필요!" if is_kr else "SHATTER THE SHIELD!"
	var desc = "얼음 폭발로 방어막을 파괴하세요 [우클릭 / R]" if is_kr else "Shatter shield with Ice Blast [RMB / R]"
	var kicker = "[ TACTICAL ALERT ]" if not is_kr else "[ 전술 경고 ]"
	show_toast(title, desc, "res://assets/ui/hud_elements/meter_ice.svg", Color(0.4, 0.9, 1.0, 1.0), null, kicker)
	flash_ice_hint()

func show_drones_shield_hint() -> void:
	var is_kr = GameState.language == "KR"
	var title = "드론 방어막 활성!" if is_kr else "DRONE SHIELD ACTIVE!"
	var desc = "먼저 궤도 드론을 파괴하세요!" if is_kr else "Shoot the orbiting drones first!"
	var kicker = "[ TACTICAL ALERT ]" if not is_kr else "[ 전술 경고 ]"
	show_toast(title, desc, "res://assets/ui/icons/icon_shield_drone.svg", Color(1.0, 0.85, 0.20, 1.0), null, kicker)
	if boss_telemetry_plate and boss_telemetry_plate.visible and not GameState.reduce_motion:
		var b_tw = create_tween()
		b_tw.tween_property(boss_telemetry_plate, "scale", Vector2(1.06, 1.06), 0.1)
		b_tw.tween_property(boss_telemetry_plate, "scale", Vector2(1.0, 1.0), 0.15)

# ── Boss Encounter Drone & Shield Telemetry HUD (Wave 30+) ───────────────────
func _init_boss_telemetry_hud() -> void:
	boss_telemetry_plate = PanelContainer.new()
	boss_telemetry_plate.name = "BossEncounterHUD"
	boss_telemetry_plate.anchor_left = 0.5
	boss_telemetry_plate.anchor_right = 0.5
	boss_telemetry_plate.anchor_top = 0.0
	boss_telemetry_plate.anchor_bottom = 0.0
	boss_telemetry_plate.offset_top = 88.0
	boss_telemetry_plate.grow_horizontal = Control.GROW_DIRECTION_BOTH
	boss_telemetry_plate.grow_vertical = Control.GROW_DIRECTION_END
	boss_telemetry_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_telemetry_plate.visible = false
	boss_telemetry_plate.modulate.a = 0.0
	boss_telemetry_plate.resized.connect(func():
		boss_telemetry_plate.pivot_offset = boss_telemetry_plate.size / 2.0
	)

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.02, 0.06, 0.82)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(1.0, 0.82, 0.18, 0.45)
	style.set_corner_radius_all(4)
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 4)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 7.0
	style.content_margin_bottom = 7.0
	boss_telemetry_plate.add_theme_stylebox_override("panel", style)

	var main_hbox = HBoxContainer.new()
	main_hbox.name = "MainHBox"
	main_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	main_hbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	main_hbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	main_hbox.add_theme_constant_override("separation", 12)
	boss_telemetry_plate.add_child(main_hbox)

	# 1. Recessed Shield Micro-Plate & Two-Tier Label
	var shield_box = HBoxContainer.new()
	shield_box.name = "ShieldBox"
	shield_box.alignment = BoxContainer.ALIGNMENT_CENTER
	shield_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	shield_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	shield_box.add_theme_constant_override("separation", 8)
	main_hbox.add_child(shield_box)

	boss_shield_plate = PanelContainer.new()
	boss_shield_plate.name = "ShieldPlate"
	boss_shield_plate.custom_minimum_size = Vector2(34, 34)
	boss_shield_plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	boss_shield_plate.pivot_offset = Vector2(17, 17)

	var plate_style = StyleBoxFlat.new()
	plate_style.bg_color = Color(0.015, 0.01, 0.03, 0.88)
	plate_style.border_width_left = 1
	plate_style.border_width_top = 1
	plate_style.border_width_right = 1
	plate_style.border_width_bottom = 1
	plate_style.border_color = Color(1.0, 0.82, 0.18, 0.45)
	plate_style.set_corner_radius_all(4)
	boss_shield_plate.add_theme_stylebox_override("panel", plate_style)

	boss_shield_icon = TextureRect.new()
	boss_shield_icon.name = "ShieldIcon"
	boss_shield_icon.texture = BOSS_SHIELD_ICON_TEX
	boss_shield_icon.custom_minimum_size = Vector2(20, 20)
	boss_shield_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	boss_shield_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	boss_shield_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	boss_shield_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	boss_shield_icon.pivot_offset = Vector2(10, 10)
	boss_shield_icon.self_modulate = Color(1.0, 0.82, 0.18)
	boss_shield_plate.add_child(boss_shield_icon)
	shield_box.add_child(boss_shield_plate)

	var shield_text_col = VBoxContainer.new()
	shield_text_col.name = "ShieldTextCol"
	shield_text_col.alignment = BoxContainer.ALIGNMENT_CENTER
	shield_text_col.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	shield_text_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	shield_text_col.add_theme_constant_override("separation", 1)
	shield_box.add_child(shield_text_col)

	var is_kr = GameState.language == "KR"
	var title_f: Font = galmuri_font if is_kr else kenney_font
	var body_f: Font = galmuri_font if is_kr else inter_font

	boss_shield_kicker = Label.new()
	boss_shield_kicker.name = "ShieldKicker"
	boss_shield_kicker.text = "[ 활성 드론 ]" if is_kr else "[ ACTIVE DRONES ]"
	if body_f: boss_shield_kicker.add_theme_font_override("font", body_f)
	boss_shield_kicker.add_theme_font_size_override("font_size", 9)
	boss_shield_kicker.add_theme_color_override("font_color", Color(1.0, 0.85, 0.20, 0.75))
	boss_shield_kicker.add_theme_constant_override("letter_spacing", 1)
	boss_shield_kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shield_text_col.add_child(boss_shield_kicker)

	boss_shield_label = Label.new()
	boss_shield_label.name = "ShieldLabel"
	boss_shield_label.text = "6/6"
	if title_f: boss_shield_label.add_theme_font_override("font", title_f)
	boss_shield_label.add_theme_font_size_override("font_size", 13)
	boss_shield_label.add_theme_color_override("font_color", Color(1.0, 0.90, 0.35))
	boss_shield_label.add_theme_color_override("font_outline_color", Color.BLACK)
	boss_shield_label.add_theme_constant_override("outline_size", 2)
	boss_shield_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	boss_shield_label.add_theme_constant_override("shadow_outline_size", 2)
	boss_shield_label.add_theme_constant_override("shadow_offset_y", 2)
	boss_shield_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shield_text_col.add_child(boss_shield_label)

	# 2. Separator Divider
	var div = ColorRect.new()
	div.name = "Divider"
	div.custom_minimum_size = Vector2(1, 24)
	div.color = Color(1.0, 0.85, 0.20, 0.25)
	div.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	main_hbox.add_child(div)

	# 3. Drone Pip Micro-Wells Container
	boss_pips_container = HBoxContainer.new()
	boss_pips_container.name = "PipsContainer"
	boss_pips_container.alignment = BoxContainer.ALIGNMENT_CENTER
	boss_pips_container.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	boss_pips_container.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	boss_pips_container.add_theme_constant_override("separation", 6)
	main_hbox.add_child(boss_pips_container)

	# 4. Harmonic Matrix Section (Wave 50+)
	boss_harmonic_box = HBoxContainer.new()
	boss_harmonic_box.name = "HarmonicBox"
	boss_harmonic_box.alignment = BoxContainer.ALIGNMENT_CENTER
	boss_harmonic_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	boss_harmonic_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	boss_harmonic_box.add_theme_constant_override("separation", 8)
	boss_harmonic_box.visible = false
	main_hbox.add_child(boss_harmonic_box)

	var h_div = ColorRect.new()
	h_div.name = "HarmonicDivider"
	h_div.custom_minimum_size = Vector2(1, 24)
	h_div.color = Color(1.0, 0.20, 0.90, 0.35)
	h_div.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	boss_harmonic_box.add_child(h_div)

	boss_harmonic_plate = PanelContainer.new()
	boss_harmonic_plate.name = "HarmonicPlate"
	boss_harmonic_plate.custom_minimum_size = Vector2(32, 32)
	boss_harmonic_plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	boss_harmonic_plate.pivot_offset = Vector2(16, 16)

	var h_style = StyleBoxFlat.new()
	h_style.bg_color = Color(0.015, 0.01, 0.03, 0.88)
	h_style.border_width_left = 1
	h_style.border_width_top = 1
	h_style.border_width_right = 1
	h_style.border_width_bottom = 1
	h_style.border_color = Color(1.0, 0.20, 0.90, 0.45)
	h_style.set_corner_radius_all(4)
	boss_harmonic_plate.add_theme_stylebox_override("panel", h_style)

	boss_harmonic_icon = TextureRect.new()
	boss_harmonic_icon.name = "HarmonicIcon"
	boss_harmonic_icon.texture = BOSS_HARMONIC_ICON_TEX
	boss_harmonic_icon.custom_minimum_size = Vector2(18, 18)
	boss_harmonic_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	boss_harmonic_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	boss_harmonic_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	boss_harmonic_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	boss_harmonic_icon.pivot_offset = Vector2(9, 9)
	boss_harmonic_icon.self_modulate = Color(1.0, 0.20, 0.90)
	boss_harmonic_plate.add_child(boss_harmonic_icon)
	boss_harmonic_box.add_child(boss_harmonic_plate)

	var h_text_col = VBoxContainer.new()
	h_text_col.name = "HarmonicTextCol"
	h_text_col.alignment = BoxContainer.ALIGNMENT_CENTER
	h_text_col.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	h_text_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h_text_col.add_theme_constant_override("separation", 1)
	boss_harmonic_box.add_child(h_text_col)

	boss_harmonic_kicker = Label.new()
	boss_harmonic_kicker.name = "HarmonicKicker"
	boss_harmonic_kicker.text = "[ 공명 매트릭스 ]" if is_kr else "[ HARMONIC MATRIX ]"
	if body_f: boss_harmonic_kicker.add_theme_font_override("font", body_f)
	boss_harmonic_kicker.add_theme_font_size_override("font_size", 9)
	boss_harmonic_kicker.add_theme_color_override("font_color", Color(1.0, 0.35, 0.95, 0.75))
	boss_harmonic_kicker.add_theme_constant_override("letter_spacing", 1)
	boss_harmonic_kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h_text_col.add_child(boss_harmonic_kicker)

	boss_harmonic_label = Label.new()
	boss_harmonic_label.name = "HarmonicLabel"
	boss_harmonic_label.text = "2/2 TETHERS"
	if title_f: boss_harmonic_label.add_theme_font_override("font", title_f)
	boss_harmonic_label.add_theme_font_size_override("font_size", 12)
	boss_harmonic_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.95))
	boss_harmonic_label.add_theme_color_override("font_outline_color", Color.BLACK)
	boss_harmonic_label.add_theme_constant_override("outline_size", 2)
	boss_harmonic_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h_text_col.add_child(boss_harmonic_label)

	$HUD.add_child(boss_telemetry_plate)

func show_boss_drone_telemetry(total_drones: int, has_harmonic: bool = false, tethers_count: int = 2) -> void:
	if not boss_telemetry_plate:
		return
	boss_total_drones = total_drones
	boss_active_drones = total_drones
	boss_has_harmonic = has_harmonic
	boss_active_tethers = tethers_count

	# Reset visual styles to active golden state
	var base_style = boss_telemetry_plate.get_theme_stylebox("panel") as StyleBoxFlat
	if base_style:
		base_style = base_style.duplicate()
		base_style.border_color = Color(1.0, 0.82, 0.18, 0.45)
		boss_telemetry_plate.add_theme_stylebox_override("panel", base_style)
	if boss_shield_plate:
		var sp_style = boss_shield_plate.get_theme_stylebox("panel") as StyleBoxFlat
		if sp_style:
			sp_style = sp_style.duplicate()
			sp_style.border_color = Color(1.0, 0.82, 0.18, 0.45)
			boss_shield_plate.add_theme_stylebox_override("panel", sp_style)
	boss_telemetry_plate.offset_left = 0.0
	boss_telemetry_plate.offset_right = 0.0
	boss_telemetry_plate.reset_size()
	boss_telemetry_plate.scale = Vector2.ONE

	for w in boss_pip_wells:
		w.queue_free()
	boss_pip_wells.clear()
	boss_pips.clear()

	var pip_tex = BOSS_DRONE_PIP_TEX
	for i in range(total_drones):
		var well = PanelContainer.new()
		well.name = "PipWell_%d" % i
		well.custom_minimum_size = Vector2(24, 24)
		well.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		well.pivot_offset = Vector2(12, 12)

		var w_style = StyleBoxFlat.new()
		w_style.bg_color = Color(0.015, 0.01, 0.03, 0.85)
		w_style.border_width_left = 1
		w_style.border_width_top = 1
		w_style.border_width_right = 1
		w_style.border_width_bottom = 1
		w_style.border_color = Color(1.0, 0.82, 0.18, 0.50)
		w_style.set_corner_radius_all(4)
		well.add_theme_stylebox_override("panel", w_style)

		var pip = TextureRect.new()
		pip.name = "Pip_%d" % i
		pip.texture = pip_tex
		pip.custom_minimum_size = Vector2(14, 14)
		pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pip.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pip.pivot_offset = Vector2(7, 7)
		pip.self_modulate = Color(1.0, 0.82, 0.18)
		well.add_child(pip)

		boss_pips_container.add_child(well)
		boss_pip_wells.append(well)
		boss_pips.append(pip)

	boss_harmonic_box.visible = has_harmonic
	if has_harmonic:
		_update_harmonic_matrix_label(tethers_count)

	_update_boss_shield_label(boss_active_drones, total_drones, false)

	if boss_telemetry_tween and boss_telemetry_tween.is_valid():
		boss_telemetry_tween.kill()

	boss_telemetry_plate.visible = true
	if GameState.reduce_motion:
		boss_telemetry_plate.modulate.a = 1.0
		boss_telemetry_plate.offset_top = 88.0
	else:
		boss_telemetry_plate.modulate.a = 0.0
		boss_telemetry_plate.offset_top = 76.0
		boss_telemetry_tween = create_tween().set_parallel(true)
		boss_telemetry_tween.tween_property(boss_telemetry_plate, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		boss_telemetry_tween.tween_property(boss_telemetry_plate, "offset_top", 88.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func update_boss_drone_telemetry(active_count: int) -> void:
	if not boss_telemetry_plate or not boss_telemetry_plate.visible:
		return

	var prev_active = boss_active_drones
	boss_active_drones = clampi(active_count, 0, boss_total_drones)

	if prev_active > boss_active_drones:
		# Tactile feedback tick
		UIJuice.play_tick()

		for i in range(boss_active_drones, min(prev_active, boss_pips.size())):
			var pip = boss_pips[i]
			var well = boss_pip_wells[i] if i < boss_pip_wells.size() else null

			var dead_style = StyleBoxFlat.new()
			dead_style.bg_color = Color(0.01, 0.01, 0.02, 0.50)
			dead_style.border_width_left = 1
			dead_style.border_width_top = 1
			dead_style.border_width_right = 1
			dead_style.border_width_bottom = 1
			dead_style.border_color = Color(0.25, 0.25, 0.35, 0.25)
			dead_style.set_corner_radius_all(4)

			if not GameState.reduce_motion:
				if well:
					var w_tw = create_tween().set_parallel(true)
					w_tw.tween_property(well, "scale", Vector2(1.22, 1.22), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
					w_tw.chain().tween_property(well, "scale", Vector2(1.0, 1.0), 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
					well.add_theme_stylebox_override("panel", dead_style)
					_play_drone_shatter_vfx(well, Color(0.2, 0.85, 1.0, 1.0))

				var tw = create_tween().set_parallel(true)
				tw.tween_property(pip, "self_modulate", Color(2.4, 2.4, 2.4), 0.08)
				tw.tween_property(pip, "scale", Vector2(1.30, 1.30), 0.08)
				tw.chain().tween_property(pip, "self_modulate", Color(0.35, 0.35, 0.40, 0.22), 0.20)
				tw.parallel().tween_property(pip, "scale", Vector2(1.0, 1.0), 0.20)
			else:
				if well:
					well.add_theme_stylebox_override("panel", dead_style)
				pip.self_modulate = Color(0.35, 0.35, 0.40, 0.22)

	if boss_active_drones == 0:
		on_boss_shield_collapsed()
	else:
		_update_boss_shield_label(boss_active_drones, boss_total_drones, false)

func _play_drone_shatter_vfx(target: Control, color: Color, vfx_scale: float = 1.0) -> void:
	if reduce_motion or GameState.reduce_motion or not is_instance_valid(target):
		return
	var sp = Sprite2D.new()
	sp.name = "DroneShatterVFX"
	sp.texture = DRONE_SHATTER_TEX
	sp.hframes = 6
	sp.vframes = 4
	sp.frame = 0
	sp.position = target.size * 0.5
	sp.scale = Vector2(vfx_scale, vfx_scale)
	sp.modulate = color
	sp.z_index = 4
	target.add_child(sp)
	var tw = create_tween().bind_node(target)
	tw.tween_method(func(f_idx: int):
		if is_instance_valid(sp):
			sp.frame = f_idx
	, 0, 23, 0.40)
	tw.tween_callback(sp.queue_free)

func on_boss_shield_collapsed() -> void:
	if not boss_telemetry_plate or not boss_telemetry_plate.visible:
		return
	_update_boss_shield_label(0, boss_total_drones, true)

	# Shift plate border, shield plate, and accent hairline to Neon Cyan
	var c_style = boss_telemetry_plate.get_theme_stylebox("panel") as StyleBoxFlat
	if c_style:
		c_style = c_style.duplicate()
		c_style.border_color = Color(0.2, 0.85, 1.0, 0.65)
		boss_telemetry_plate.add_theme_stylebox_override("panel", c_style)

	if boss_shield_plate:
		_play_drone_shatter_vfx(boss_shield_plate, Color(1.0, 0.82, 0.18, 1.0), 1.45)
		var sp_style = boss_shield_plate.get_theme_stylebox("panel") as StyleBoxFlat
		if sp_style:
			sp_style = sp_style.duplicate()
			sp_style.border_color = Color(0.2, 0.85, 1.0, 0.65)
			boss_shield_plate.add_theme_stylebox_override("panel", sp_style)

	if boss_shield_icon:
		if not GameState.reduce_motion:
			var tw = create_tween().set_parallel(true)
			tw.tween_property(boss_shield_icon, "self_modulate", Color(0.3, 0.95, 1.0), 0.15)
			tw.tween_property(boss_shield_icon, "scale", Vector2(1.25, 1.25), 0.15)
			tw.chain().tween_property(boss_shield_icon, "scale", Vector2(1.0, 1.0), 0.2)
		else:
			boss_shield_icon.self_modulate = Color(0.3, 0.95, 1.0)

	# Satisfying plate pulse
	if not GameState.reduce_motion:
		var p_tw = create_tween()
		p_tw.tween_property(boss_telemetry_plate, "scale", Vector2(1.05, 1.05), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		p_tw.tween_property(boss_telemetry_plate, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	if boss_telemetry_tween and boss_telemetry_tween.is_valid():
		boss_telemetry_tween.kill()
	boss_telemetry_tween = create_tween()
	boss_telemetry_tween.tween_interval(2.8)
	boss_telemetry_tween.tween_property(boss_telemetry_plate, "modulate:a", 0.0, 0.45)
	boss_telemetry_tween.tween_callback(func(): boss_telemetry_plate.visible = false)

func update_harmonic_matrix_tethers(active_tethers: int) -> void:
	if not boss_harmonic_box or not boss_telemetry_plate.visible:
		return
	var prev_tethers = boss_active_tethers
	boss_active_tethers = max(0, active_tethers)
	_update_harmonic_matrix_label(boss_active_tethers)

	if prev_tethers > boss_active_tethers:
		UIJuice.play_tick()

	if boss_active_tethers == 0:
		if not GameState.reduce_motion:
			var tw = create_tween().set_parallel(true)
			tw.tween_property(boss_harmonic_icon, "self_modulate", Color(2.4, 2.4, 2.4), 0.1)
			tw.chain().tween_property(boss_harmonic_icon, "self_modulate", Color(0.4, 0.4, 0.4, 0.3), 0.25)
			tw.chain().tween_interval(1.5)
			tw.tween_property(boss_harmonic_box, "modulate:a", 0.0, 0.35)
			tw.tween_callback(func(): boss_harmonic_box.visible = false)
		else:
			boss_harmonic_box.visible = false

func hide_boss_drone_telemetry(animated: bool = true) -> void:
	if not boss_telemetry_plate or not boss_telemetry_plate.visible:
		return
	if boss_telemetry_tween and boss_telemetry_tween.is_valid():
		boss_telemetry_tween.kill()
	if animated and not GameState.reduce_motion:
		boss_telemetry_tween = create_tween()
		boss_telemetry_tween.tween_property(boss_telemetry_plate, "modulate:a", 0.0, 0.25)
		boss_telemetry_tween.tween_callback(func(): boss_telemetry_plate.visible = false)
	else:
		boss_telemetry_plate.modulate.a = 0.0
		boss_telemetry_plate.visible = false

func _update_boss_shield_label(active: int, total: int, collapsed: bool) -> void:
	if not boss_shield_label: return
	var is_kr = GameState.language == "KR"
	var title_f: Font = galmuri_font if is_kr else kenney_font
	var body_f: Font = galmuri_font if is_kr else inter_font

	if boss_shield_kicker:
		if body_f: boss_shield_kicker.add_theme_font_override("font", body_f)
		boss_shield_kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if collapsed or active <= 0:
			boss_shield_kicker.text = "[ 방어막 돌파 ]" if is_kr else "[ BREACH SUCCESS ]"
			boss_shield_kicker.add_theme_color_override("font_color", Color(0.2, 0.85, 1.0, 0.85))
		else:
			boss_shield_kicker.text = "[ 활성 드론 ]" if is_kr else "[ ACTIVE DRONES ]"
			boss_shield_kicker.add_theme_color_override("font_color", Color(1.0, 0.85, 0.20, 0.75))

	if title_f: boss_shield_label.add_theme_font_override("font", title_f)
	boss_shield_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if collapsed or active <= 0:
		boss_shield_label.text = "방어막 붕괴!" if is_kr else "SHIELD COLLAPSED!"
		boss_shield_label.add_theme_color_override("font_color", Color(0.3, 0.95, 1.0))
		if boss_shield_icon:
			boss_shield_icon.self_modulate = Color(0.3, 0.95, 1.0)
	else:
		boss_shield_label.text = "%d/%d" % [active, total]
		boss_shield_label.add_theme_color_override("font_color", Color(1.0, 0.90, 0.35))
		if boss_shield_icon:
			boss_shield_icon.self_modulate = Color(1.0, 0.82, 0.18)

func _update_harmonic_matrix_label(active_tethers: int) -> void:
	if not boss_harmonic_label: return
	var is_kr = GameState.language == "KR"
	var title_f: Font = galmuri_font if is_kr else kenney_font
	var body_f: Font = galmuri_font if is_kr else inter_font

	if boss_harmonic_kicker:
		if body_f: boss_harmonic_kicker.add_theme_font_override("font", body_f)
		boss_harmonic_kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if active_tethers <= 0:
			boss_harmonic_kicker.text = "[ 매트릭스 해제 ]" if is_kr else "[ MATRIX CLEARED ]"
			boss_harmonic_kicker.add_theme_color_override("font_color", Color(0.2, 0.85, 1.0, 0.85))
		else:
			boss_harmonic_kicker.text = "[ 공명 매트릭스 ]" if is_kr else "[ HARMONIC MATRIX ]"
			boss_harmonic_kicker.add_theme_color_override("font_color", Color(1.0, 0.35, 0.95, 0.75))

	if title_f: boss_harmonic_label.add_theme_font_override("font", title_f)
	boss_harmonic_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if active_tethers <= 0:
		boss_harmonic_label.text = "연결 해제!" if is_kr else "TETHERS BROKEN!"
		boss_harmonic_label.add_theme_color_override("font_color", Color(0.2, 0.85, 1.0))
		if boss_harmonic_icon:
			boss_harmonic_icon.self_modulate = Color(0.2, 0.85, 1.0)
	else:
		boss_harmonic_label.text = ("%d/2 연결" % active_tethers) if is_kr else ("%d/2 TETHERS" % active_tethers)
		boss_harmonic_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.95))
		if boss_harmonic_icon:
			boss_harmonic_icon.self_modulate = Color(1.0, 0.20, 0.90)

func show_thermal_surge_warning() -> void:
	var is_kr = GameState.language == "KR"
	var title = "태양 열기 폭주 경보!" if is_kr else "SOLAR SURGE WARNING!"
	var desc = "얼음 폭발이나 검으로 저지하세요! [우클릭 / R]" if is_kr else "Disrupt with Ice Blast or Blade! [RMB / R]"
	var kicker = "[ CRITICAL HAZARD ]" if not is_kr else "[ 치명적 위협 ]"
	show_toast(title, desc, "res://assets/ui/hud_elements/meter_catastrom.svg", Color(1.0, 0.4, 0.1, 1.0), null, kicker)
	flash_ice_hint()

func show_thermal_surge_disrupted() -> void:
	var is_kr = GameState.language == "KR"
	var title = "열기 폭주 저지 성공!" if is_kr else "SURGE DISRUPTED!"
	var desc = "태양이 3.5초간 열기 동결 상태에 빠집니다 (+1,500점)" if is_kr else "Sun thermally stunned for 3.5s! (+1,500 PTS)"
	var kicker = "[ TACTICAL SUCCESS ]" if not is_kr else "[ 전술 성공 ]"
	show_toast(title, desc, "res://assets/ui/hud_elements/meter_ice.svg", Color(0.2, 0.85, 1.0, 1.0), null, kicker)

func show_thermal_barrier_alert() -> void:
	var is_kr = GameState.language == "KR"
	var title = "열기 방벽 전개!" if is_kr else "THERMAL BARRIER"
	var desc = "얼음 폭발로 파괴하세요! [우클릭 / R]" if is_kr else "Shatter with Ice Blast! [RMB / R]"
	var kicker = "[ 태양 교란 ]" if is_kr else "[ SOLAR DISRUPTION ]"
	show_toast(title, desc, "res://assets/ui/hud_elements/meter_ice.svg", Color(0.2, 0.8, 1.0, 1.0), null, kicker)
	flash_ice_hint()

func show_thermal_barrier_shattered() -> void:
	var is_kr = GameState.language == "KR"
	var title = "방벽 파괴 성공!" if is_kr else "BARRIER SHATTERED!"
	var desc = "태양 열기 방벽 분쇄! (+1,000 PTS)" if is_kr else "Thermal Barrier shattered! (+1,000 PTS)"
	var kicker = "[ 전술 성공 ]" if is_kr else "[ TACTICAL SUCCESS ]"
	show_toast(title, desc, "res://assets/ui/icons/shatter.svg", Color(0.35, 0.95, 1.0, 1.0), null, kicker)

func show_flare_barrage_alert() -> void:
	var is_kr = GameState.language == "KR"
	var title = "솔라 플레어 연속 폭격!" if is_kr else "SOLAR FLARE BARRAGE!"
	var desc = "고밀도 플레어 급습! 좌우로 회피하라!" if is_kr else "Rapid solar flare volley incoming! Prepare to dodge!"
	var kicker = "[ 태양 교란 ]" if is_kr else "[ SOLAR DISRUPTION ]"
	show_toast(title, desc, "res://assets/ui/icons/eclipse-flare.svg", Color(1.0, 0.45, 0.1, 1.0), null, kicker)

func flash_ice_hint() -> void:
	if not ice_row or not ice_row.visible:
		return
	var tw = create_tween()
	tw.tween_property(ice_row, "modulate", Color(1.8, 1.8, 2.2), 0.12)
	tw.tween_property(ice_row, "modulate", Color.WHITE, 0.25)

func show_convergence_banner() -> void:
	pass

func _setup_weapon_hud() -> void:
	var margin = MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	margin.add_theme_constant_override("margin_left", 0)
	margin.add_theme_constant_override("margin_top", 16)
	
	var panel = PanelContainer.new()
	hud_weapon_panel = panel
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.45)
	style.border_color = Color(0.2, 0.84, 1.0, 0.6)
	style.set_border_width_all(1)
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_right = 4
	style.corner_radius_bottom_left = 4
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	margin.add_child(panel)
	
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	panel.add_child(hbox)
	
	var icon_container = MarginContainer.new()
	icon_container.custom_minimum_size = Vector2(64, 64)
	hbox.add_child(icon_container)
	
	hud_weapon_bg = ColorRect.new()
	hud_weapon_bg.color = Color(0.2, 0.84, 1.0, 0.2)
	icon_container.add_child(hud_weapon_bg)
	
	var crosshair = WeaponCrosshairIcon.new()
	crosshair.custom_minimum_size = Vector2(64, 64)
	icon_container.add_child(crosshair)
	hud_weapon_crosshair = crosshair
	
	hud_weapon_name_label = Label.new()
	hud_weapon_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var ls = LabelSettings.new()
	var is_kr = GameState.language == "KR"
	ls.font = galmuri_font if is_kr else kenney_font
	ls.font_size = 20 if is_kr else 18
	ls.font_color = Color(1.0, 0.95, 0.5, 1.0)
	ls.outline_size = 4
	ls.outline_color = Color.BLACK
	hud_weapon_name_label.label_settings = ls
	
	var lbl_margin = MarginContainer.new()
	lbl_margin.add_theme_constant_override("margin_right", 12)
	lbl_margin.add_child(hud_weapon_name_label)
	hbox.add_child(lbl_margin)
	
	# Add to UnlockPrompts at the bottom
	var rc = $HUD/UnlockPrompts
	if rc:
		rc.add_child(margin)
	
	_update_weapon_hud(GameState.current_weapon_id)

func _update_weapon_hud(w_id: String) -> void:
	if not hud_weapon_crosshair: return
	
	var w_color = Color(0.2, 0.84, 1.0)
		
	hud_weapon_bg.color = Color(w_color.r, w_color.g, w_color.b, 0.2)
	hud_weapon_crosshair.weapon_id = w_id
	hud_weapon_crosshair.icon_color = w_color
	hud_weapon_crosshair.queue_redraw()
		
	if hud_weapon_name_label and GameState.WEAPONS.has(w_id):
		var w_name = GameState.WEAPONS[w_id].name.to_upper().replace(" ", "\n")
		var is_kr = (GameState.language == "KR")
		var is_blade = (GameState.kitsune_mode == "blade")
		if is_kr:
			match w_id:
				"standard": w_name = "표준\n블래스터"
				"heavy": w_name = "헤비\n캐논"
				"precision": w_name = "정밀\n스트림"
				"scatter": w_name = "스캐터\n노즐"
				"tidal": w_name = "타이달\n개틀링"
				"kitsune": w_name = "구미호 버스터\n[검 모드]" if is_blade else "구미호 버스터\n[포격 모드]"
		elif w_id == "kitsune":
			w_name = "KITSUNE IX\n[BLADE]" if is_blade else "KITSUNE IX\n[CANNON]"
		if is_celestial_active and w_id == "kitsune":
			if is_kr:
				w_name = "구미호 버스터\n[신성 · 검]" if is_blade else "구미호 버스터\n[신성 · 포격]"
			else:
				w_name = "KITSUNE IX\n[AWAKENED · BLADE]" if is_blade else "KITSUNE IX\n[AWAKENED · CANNON]"
			w_color = Color(0.17, 0.90, 1.0)
		hud_weapon_name_label.text = w_name
		hud_weapon_name_label.label_settings.font_color = w_color
		
	var hbox = hud_weapon_bg.get_parent().get_parent()
	if hbox:
		var panel = hbox.get_parent() as PanelContainer
		if panel:
			var style = panel.get_theme_stylebox("panel") as StyleBoxFlat
			if style:
				if is_celestial_active and w_id == "kitsune":
					style.border_color = Color(0.17, 0.90, 1.0, 0.85)
					style.set_border_width_all(1)
					style.shadow_color = Color(0.17, 0.90, 1.0, 0.25)
					style.shadow_size = 3
				else:
					style.border_color = Color(w_color, 0.6)
					style.set_border_width_all(1)
					style.shadow_color = Color(0, 0, 0, 0)
					style.shadow_size = 0
			
			if not reduce_motion:
				panel.pivot_offset = panel.size / 2.0
				var pop_tween = create_tween()
				panel.scale = Vector2(1.15, 1.15)
				pop_tween.tween_property(panel, "scale", Vector2.ONE, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

func update_kitsune_mode_display(_mode: String = "") -> void:
	if GameState.current_weapon_id == "kitsune":
		_update_weapon_hud(GameState.current_weapon_id)

func _on_score_updated(new_score: int) -> void:
	if not score_label: return
	if is_overtime:
		_update_score_display(new_score)
		return
	if is_instance_valid(score_tween):
		score_tween.kill()
	
	score_tween = create_tween()
	score_tween.set_parallel(true)
	score_tween.tween_method(_update_score_display, display_score, new_score, 0.2)
	
	if not reduce_motion:
		score_label.pivot_offset = Vector2(score_label.size.x, score_label.size.y / 2.0)
		score_label.scale = Vector2(1.2, 1.2)
		score_tween.tween_property(score_label, "scale", Vector2.ONE, 0.2).set_delay(0.0)

func _update_score_display(val: int) -> void:
	display_score = val
	var prefix = "점수: " if GameState.language == "KR" else "SCORE: "
	
	# Format with commas
	var s = str(val)
	var formatted = ""
	var count = 0
	for i in range(s.length() - 1, -1, -1):
		formatted = s[i] + formatted
		count += 1
		if count % 3 == 0 and i != 0:
			formatted = "," + formatted
			
	if score_label:
		score_label.text = prefix + formatted
func _build_achievements_screen() -> void:
	achievements_screen = Control.new()
	achievements_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	achievements_screen.visible = false
	achievements_screen.process_mode = Node.PROCESS_MODE_ALWAYS
	achievements_screen.z_index = 50 # ensure it draws over everything
	$HUD.add_child(achievements_screen)
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.96)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	achievements_screen.add_child(bg)
	
	var border = Panel.new()
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	border.offset_left = 24
	border.offset_top = 24
	border.offset_right = -24
	border.offset_bottom = -24
	
	var border_style = StyleBoxFlat.new()
	border_style.bg_color = Color(0, 0, 0, 0)
	border_style.border_width_left = 2
	border_style.border_width_top = 2
	border_style.border_width_right = 2
	border_style.border_width_bottom = 2
	border_style.border_color = Color(1.0, 0.85, 0.2, 0.4)
	border_style.corner_radius_top_left = 8
	border_style.corner_radius_top_right = 8
	border_style.corner_radius_bottom_left = 8
	border_style.corner_radius_bottom_right = 8
	border.add_theme_stylebox_override("panel", border_style)
	achievements_screen.add_child(border)
	
	var center = CenterContainer.new()
	center.name = "CenterContainer"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	achievements_screen.add_child(center)
	
	var vbox = VBoxContainer.new()
	vbox.name = "VBoxContainer"
	vbox.add_theme_constant_override("separation", 16)
	center.add_child(vbox)
	
	var title_row = HBoxContainer.new()
	title_row.name = "TitleRow"
	title_row.add_theme_constant_override("separation", 12)
	title_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(title_row)
	
	var title_icon = TextureRect.new()
	title_icon.name = "TitleIcon"
	title_icon.custom_minimum_size = Vector2(40, 40)
	title_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_icon.texture = load("res://assets/ui/menu_icons/achievements.png")
	title_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title_icon.modulate = Color(1.0, 0.85, 0.2, 1.0)
	title_row.add_child(title_icon)
	
	var title = Label.new()
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_row.add_child(title)
	
	var divider = HSeparator.new()
	divider.name = "Divider"
	var div_style = StyleBoxLine.new()
	div_style.color = Color(1.0, 0.88, 0.3, 0.35)
	div_style.grow_begin = 0
	div_style.grow_end = 0
	div_style.thickness = 2
	div_style.content_margin_top = 0
	div_style.content_margin_bottom = 0
	divider.add_theme_stylebox_override("separator", div_style)
	vbox.add_child(divider)
	
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(700, 380)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vbox.add_child(scroll)
	
	var list_margin = MarginContainer.new()
	list_margin.add_theme_constant_override("margin_right", 16)
	scroll.add_child(list_margin)
	
	achievement_list = VBoxContainer.new()
	achievement_list.add_theme_constant_override("separation", 16)
	list_margin.add_child(achievement_list)
	
	var divider2 = HSeparator.new()
	divider2.name = "Divider2"
	# It will be styled by _apply_language
	vbox.add_child(divider2)
	
	var back_btn = Button.new()
	back_btn.name = "BackBtn"
	back_btn.text = "BACK"
	back_btn.custom_minimum_size = Vector2(280, 44)

	
	var btn_center = CenterContainer.new()
	btn_center.name = "CenterContainer"
	btn_center.add_child(back_btn)
	vbox.add_child(btn_center)
	
	achievements_prompt = Label.new()
	achievements_prompt.name = "ClosePrompt"
	achievements_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	achievements_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	achievements_prompt.text = "PRESS ESC TO CLOSE"
	_style_lbl(achievements_prompt, 14, Color(1.0, 0.88, 0.3, 0.85), 1, Color.BLACK, null)
	if not GameState.reduce_motion:
		var sp_tw = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		sp_tw.tween_property(achievements_prompt, "modulate:a", 0.7, 1.2)
		sp_tw.tween_property(achievements_prompt, "modulate:a", 1.0, 1.2)
	vbox.add_child(achievements_prompt)
	
	back_btn.pressed.connect(hide_achievements_screen)

func show_achievements_screen() -> void:
	if not achievements_screen: return
	_finish_timer_intro_immediately()
	
	for child in achievement_list.get_children():
		child.queue_free()
		
	var is_kr = GameState.language == "KR"
	var font_path = "res://assets/fonts/Galmuri11.ttf" if is_kr else "res://assets/ui/fonts/Fonts/Kenney Future.ttf"
	var body_font_path = "res://assets/fonts/Galmuri11.ttf" if is_kr else "res://assets/fonts/Inter-Medium.ttf"
	var font = load(font_path)
	var body_font = load(body_font_path)
	
	var title = achievements_screen.get_node("CenterContainer/VBoxContainer/TitleRow/Title")
	title.text = "업적" if is_kr else "ACHIEVEMENTS"
	_style_lbl(title, 32, Color(1.0, 0.85, 0.2, 1.0), 4, Color.BLACK, font)
	
	var title_icon = achievements_screen.get_node_or_null("CenterContainer/VBoxContainer/TitleRow/TitleIcon")
	if title_icon:
		var icon_style = StyleBoxFlat.new()
		icon_style.bg_color = Color(0, 0, 0, 0)
		icon_style.border_color = Color(1.0, 0.85, 0.2, 0.4)
		icon_style.set_border_width_all(2)
		title_icon.add_theme_stylebox_override("panel", icon_style)
	
	var back_btn = achievements_screen.get_node("CenterContainer/VBoxContainer/CenterContainer/BackBtn")
	back_btn.text = "돌아가기" if is_kr else "BACK"
	if font: back_btn.add_theme_font_override("font", font)
	if achievements_prompt:
		achievements_prompt.text = "닫으려면 ESC를 누르세요" if is_kr else "PRESS ESC TO CLOSE"
		if font: achievements_prompt.add_theme_font_override("font", font)
	back_btn.add_theme_font_size_override("font_size", 22)
	back_btn.add_theme_constant_override("letter_spacing", 1)
	back_btn.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
	back_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.85, 0.2, 1.0))
	back_btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.85, 0.2, 1.0))
	back_btn.add_theme_color_override("font_focus_color", Color(1.0, 0.85, 0.2, 1.0))
	back_btn.add_theme_color_override("font_disabled_color", Color(1.0, 0.85, 0.2, 1.0))
	back_btn.add_theme_constant_override("outline_size", 2)
	back_btn.add_theme_color_override("font_outline_color", Color.BLACK)
	
	var style_menu_btn = StyleBoxFlat.new()
	style_menu_btn.bg_color = Color(0, 0, 0, 0.4)
	style_menu_btn.border_color = Color(1.0, 0.85, 0.2, 0.6)
	style_menu_btn.set_border_width_all(2)
	style_menu_btn.set_corner_radius_all(0)
	style_menu_btn.content_margin_left = 16
	style_menu_btn.content_margin_right = 16
	style_menu_btn.content_margin_top = 8
	style_menu_btn.content_margin_bottom = 8

	var style_menu_btn_hover = style_menu_btn.duplicate()
	style_menu_btn_hover.bg_color = Color(1.0, 0.75, 0.15, 0.2)
	
	var style_menu_btn_pressed = style_menu_btn.duplicate()
	style_menu_btn_pressed.bg_color = Color(1.0, 0.85, 0.2, 0.4)
	style_menu_btn_pressed.border_color = Color(1.0, 0.9, 0.3, 1.0)
	
	var style_menu_btn_disabled = style_menu_btn.duplicate()
	style_menu_btn_disabled.bg_color = Color(0, 0, 0, 0.2)
	style_menu_btn_disabled.border_color = Color(0.5, 0.5, 0.5, 0.5)
	
	var style_focus = StyleBoxFlat.new()
	style_focus.bg_color = Color(0, 0, 0, 0)
	style_focus.border_color = Color(1.0, 0.85, 0.2, 1.0)
	style_focus.set_border_width_all(2)
	style_focus.set_corner_radius_all(0)
	style_focus.content_margin_left = 6
	style_focus.content_margin_right = 6
	style_focus.content_margin_top = 4
	style_focus.content_margin_bottom = 4
	
	back_btn.add_theme_stylebox_override("normal", style_menu_btn)
	back_btn.add_theme_stylebox_override("hover", style_menu_btn_hover)
	back_btn.add_theme_stylebox_override("pressed", style_menu_btn_pressed)
	back_btn.add_theme_stylebox_override("disabled", style_menu_btn_disabled)
	back_btn.add_theme_stylebox_override("focus", style_focus)
	
	for ach_id in GameState.ACHIEVEMENTS.keys():
		var ach = GameState.ACHIEVEMENTS[ach_id]
		var unlocked = ach_id in GameState.unlocked_achievements
		
		var panel = Panel.new()
		panel.custom_minimum_size = Vector2(700, 100)
		panel.mouse_filter = Control.MOUSE_FILTER_PASS
		
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.1, 0.1, 0.15, 0.8) if unlocked else Color(0.05, 0.05, 0.08, 0.8)
		style.border_width_left = 1
		style.border_width_right = 1
		style.border_width_top = 1
		style.border_width_bottom = 1
		style.border_color = Color(1.0, 0.85, 0.2, 0.5) if unlocked else Color(0.3, 0.3, 0.3, 0.5)
		style.set_corner_radius_all(4)
		panel.add_theme_stylebox_override("panel", style)
		
		var margin = MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.z_index = 2
		margin.add_theme_constant_override("margin_left", 16)
		margin.add_theme_constant_override("margin_right", 16)
		panel.add_child(margin)

		if unlocked and not reduce_motion:
			panel.clip_contents = true
			var ach_glint = Sprite2D.new()
			ach_glint.name = "AchGlintVFX"
			ach_glint.texture = CARD_GLINT_TEX
			ach_glint.hframes = 4
			ach_glint.vframes = 12
			ach_glint.frame = 0
			ach_glint.position = Vector2(350.0, 50.0)
			ach_glint.scale = Vector2(698.0 / 350.0, 98.0 / 50.0)
			var ag_mat = CanvasItemMaterial.new()
			ag_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			ach_glint.material = ag_mat
			ach_glint.modulate = Color(1.3, 1.1, 0.35, 1.0)
			ach_glint.z_index = 1
			panel.add_child(ach_glint)
			var ag_tw = create_tween().set_loops().bind_node(panel).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			ag_tw.tween_interval(randf_range(0.3, 2.2))
			ag_tw.tween_method(func(f_idx: int):
				if is_instance_valid(ach_glint):
					ach_glint.frame = f_idx
			, 0, 47, 0.85)
			ag_tw.tween_callback(func():
				if is_instance_valid(ach_glint):
					ach_glint.frame = 0
			)
			ag_tw.tween_interval(4.20)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 16)
		margin.add_child(hbox)
		
		# Retro Flat Plate (Option A: 64x64 plate with 4px radii, gold border unlocked, steel border locked)
		var plate = PanelContainer.new()
		plate.custom_minimum_size = Vector2(64, 64)
		plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		var plate_style = StyleBoxFlat.new()
		plate_style.bg_color = Color(0.08, 0.05, 0.12, 0.85) if unlocked else Color(0.04, 0.03, 0.06, 0.8)
		plate_style.border_color = Color(1.0, 0.85, 0.2, 0.6) if unlocked else Color(0.3, 0.3, 0.35, 0.4)
		plate_style.set_border_width_all(1)
		plate_style.set_corner_radius_all(4)
		plate.add_theme_stylebox_override("panel", plate_style)
		
		var icon_rect = TextureRect.new()
		icon_rect.texture = load(ach["icon"])
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.custom_minimum_size = Vector2(44, 44)
		icon_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_rect.modulate = Color(1.0, 0.85, 0.2, 1.0) if unlocked else Color(0.35, 0.35, 0.4, 0.45)
		plate.add_child(icon_rect)
		hbox.add_child(plate)
		
		var vbox = VBoxContainer.new()
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.add_theme_constant_override("separation", 2)
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(vbox)
		
		var ach_title = Label.new()
		ach_title.text = (ach["title_kr"] if is_kr else ach["title_en"])
		_style_lbl(ach_title, 24, Color(1.0, 0.85, 0.2, 1.0) if unlocked else Color(0.6, 0.6, 0.6, 1.0), 2, Color.BLACK, font)
		vbox.add_child(ach_title)
		
		var ach_desc = Label.new()
		ach_desc.text = (ach["desc_kr"] if is_kr else ach["desc_en"])
		ach_desc.custom_minimum_size = Vector2(360, 0)
		ach_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
		_style_lbl(ach_desc, 15, Color(1.0, 1.0, 1.0, 0.85) if unlocked else Color(0.45, 0.45, 0.45, 0.8), 1, Color.BLACK, body_font)
		vbox.add_child(ach_desc)
		
		var pdata = GameState.get_achievement_progress_data(ach_id)
		var status_col = VBoxContainer.new()
		status_col.custom_minimum_size = Vector2(150, 0)
		status_col.alignment = BoxContainer.ALIGNMENT_CENTER
		status_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		status_col.add_theme_constant_override("separation", 6)
		hbox.add_child(status_col)
		
		if unlocked:
			var badge = Label.new()
			badge.text = "[ ✔ 완료 ]" if is_kr else "[ ✔ DONE ]"
			_style_lbl(badge, 13, Color(1.0, 0.85, 0.2, 1.0), 2, Color.BLACK, font)
			badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			status_col.add_child(badge)
		else:
			var count_lbl = Label.new()
			count_lbl.text = pdata.text
			_style_lbl(count_lbl, 13, Color(0.85, 0.85, 0.9, 0.8), 2, Color.BLACK, font)
			count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			status_col.add_child(count_lbl)
			
			var pbar = ProgressBar.new()
			pbar.custom_minimum_size = Vector2(140, 8)
			pbar.show_percentage = false
			pbar.min_value = 0.0
			pbar.max_value = 100.0
			pbar.step = 0.1
			pbar.value = pdata.ratio * 100.0
			
			var pbar_bg = StyleBoxFlat.new()
			pbar_bg.bg_color = Color(0.04, 0.03, 0.07, 0.9)
			pbar_bg.border_width_left = 1
			pbar_bg.border_width_right = 1
			pbar_bg.border_width_top = 1
			pbar_bg.border_width_bottom = 1
			pbar_bg.border_color = Color(0.3, 0.3, 0.35, 0.5)
			pbar_bg.set_corner_radius_all(4)
			
			var pbar_fill = StyleBoxFlat.new()
			pbar_fill.bg_color = Color(1.0, 0.85, 0.2, 0.9)
			pbar_fill.set_corner_radius_all(4)
			
			pbar.add_theme_stylebox_override("background", pbar_bg)
			pbar.add_theme_stylebox_override("fill", pbar_fill)
			status_col.add_child(pbar)
		
		achievement_list.add_child(panel)

	achievements_screen.visible = true
	achievements_screen.modulate.a = 0.0
	achievements_screen.set_meta("is_hiding", false)
	var tw = create_tween()
	tw.tween_property(achievements_screen, "modulate:a", 1.0, 0.25)
	
	_play_ui_tick()
	if back_btn: back_btn.grab_focus()

func hide_achievements_screen() -> void:
	if not achievements_screen or not achievements_screen.visible: return
	if achievements_screen.get_meta("is_hiding", false): return
	achievements_screen.set_meta("is_hiding", true)
	
	_play_ui_tick()
	
	var tw = create_tween()
	tw.tween_property(achievements_screen, "modulate:a", 0.0, 0.2)
	tw.tween_callback(func(): 
		achievements_screen.visible = false 
		achievements_screen.set_meta("is_hiding", false)
		pause_screen.visible = true
		if achievements_btn: achievements_btn.grab_focus()
	)

func _build_buffs_screen() -> void:
	buffs_screen = Control.new()
	buffs_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	buffs_screen.visible = false
	buffs_screen.process_mode = Node.PROCESS_MODE_ALWAYS
	buffs_screen.z_index = 50 # ensure it draws over everything
	$HUD.add_child(buffs_screen)
	
	var bg = ColorRect.new()
	bg.color = Color(0.02, 0.01, 0.05, 0.96)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	buffs_screen.add_child(bg)
	
	var border = Panel.new()
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	border.offset_left = 24
	border.offset_top = 24
	border.offset_right = -24
	border.offset_bottom = -24
	
	var border_style = StyleBoxFlat.new()
	border_style.bg_color = Color(0, 0, 0, 0)
	border_style.border_width_left = 2
	border_style.border_width_top = 2
	border_style.border_width_right = 2
	border_style.border_width_bottom = 2
	border_style.border_color = Color(1.0, 0.85, 0.2, 0.4)
	border_style.corner_radius_top_left = 8
	border_style.corner_radius_top_right = 8
	border_style.corner_radius_bottom_left = 8
	border_style.corner_radius_bottom_right = 8
	border.add_theme_stylebox_override("panel", border_style)
	buffs_screen.add_child(border)
	
	var center = CenterContainer.new()
	center.name = "CenterContainer"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	buffs_screen.add_child(center)
	
	var vbox = VBoxContainer.new()
	vbox.name = "VBoxContainer"
	vbox.add_theme_constant_override("separation", 16)
	center.add_child(vbox)
	
	var title_row = HBoxContainer.new()
	title_row.name = "TitleRow"
	title_row.add_theme_constant_override("separation", 12)
	title_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(title_row)
	
	var title_icon = TextureRect.new()
	title_icon.name = "TitleIcon"
	title_icon.custom_minimum_size = Vector2(40, 40)
	title_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_icon.texture = load("res://assets/ui/menu_icons/buffs.png")
	title_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title_icon.modulate = Color(1.0, 0.85, 0.2, 1.0)
	title_row.add_child(title_icon)
	
	var title = Label.new()
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_row.add_child(title)
	
	var divider = HSeparator.new()
	divider.name = "Divider"
	var div_style = StyleBoxLine.new()
	div_style.color = Color(1.0, 0.88, 0.3, 0.35)
	div_style.grow_begin = 0
	div_style.grow_end = 0
	div_style.thickness = 2
	div_style.content_margin_top = 0
	div_style.content_margin_bottom = 0
	divider.add_theme_stylebox_override("separator", div_style)
	vbox.add_child(divider)
	
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(700, 380)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vbox.add_child(scroll)
	
	var list_margin = MarginContainer.new()
	list_margin.add_theme_constant_override("margin_right", 16)
	scroll.add_child(list_margin)
	
	buffs_list = VBoxContainer.new()
	buffs_list.add_theme_constant_override("separation", 16)
	list_margin.add_child(buffs_list)
	
	var divider2 = HSeparator.new()
	divider2.name = "Divider2"
	# It will be styled by _apply_language
	vbox.add_child(divider2)
	
	var back_btn = Button.new()
	back_btn.name = "BackBtn"
	back_btn.text = "BACK"
	back_btn.custom_minimum_size = Vector2(280, 44)

	
	var btn_center = CenterContainer.new()
	btn_center.name = "CenterContainer"
	btn_center.add_child(back_btn)
	vbox.add_child(btn_center)
	
	buffs_prompt = Label.new()
	buffs_prompt.name = "ClosePrompt"
	buffs_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	buffs_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	buffs_prompt.text = "PRESS ESC TO CLOSE"
	_style_lbl(buffs_prompt, 14, Color(1.0, 0.88, 0.3, 0.85), 1, Color.BLACK, null)
	if not GameState.reduce_motion:
		var sp_tw = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		sp_tw.tween_property(buffs_prompt, "modulate:a", 0.7, 1.2)
		sp_tw.tween_property(buffs_prompt, "modulate:a", 1.0, 1.2)
	vbox.add_child(buffs_prompt)
	
	back_btn.pressed.connect(hide_buffs_screen)

func show_buffs_screen() -> void:
	if not buffs_screen: return
	_finish_timer_intro_immediately()
	_play_ui_tick()
	
	for child in buffs_list.get_children():
		child.queue_free()
		
	var is_kr = (GameState.language == "KR")
	var font_path = "res://assets/fonts/Galmuri11.ttf" if is_kr else "res://assets/ui/fonts/Fonts/Kenney Future.ttf"
	var body_font_path = "res://assets/fonts/Galmuri11.ttf" if is_kr else "res://assets/fonts/Inter-Medium.ttf"
	var font = load(font_path)
	var body_font = load(body_font_path)
	
	var title = buffs_screen.get_node("CenterContainer/VBoxContainer/TitleRow/Title")
	title.text = "활성화된 버프" if is_kr else "ACTIVE BUFFS"
	_style_lbl(title, 32, Color(1.0, 0.85, 0.2, 1.0), 4, Color.BLACK, font)
	
	var title_icon = buffs_screen.get_node_or_null("CenterContainer/VBoxContainer/TitleRow/TitleIcon")
	if title_icon:
		var icon_style = StyleBoxFlat.new()
		icon_style.bg_color = Color(0, 0, 0, 0)
		icon_style.border_color = Color(1.0, 0.85, 0.2, 0.4)
		icon_style.set_border_width_all(2)
		title_icon.add_theme_stylebox_override("panel", icon_style)
	
	var back_btn = buffs_screen.get_node("CenterContainer/VBoxContainer/CenterContainer/BackBtn")
	back_btn.text = "돌아가기" if is_kr else "BACK"
	if font: back_btn.add_theme_font_override("font", font)
	if buffs_prompt:
		buffs_prompt.text = "닫으려면 ESC를 누르세요" if is_kr else "PRESS ESC TO CLOSE"
		if font: buffs_prompt.add_theme_font_override("font", font)
	back_btn.add_theme_font_size_override("font_size", 22)
	back_btn.add_theme_constant_override("letter_spacing", 1)
	back_btn.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
	back_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.85, 0.2, 1.0))
	back_btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.85, 0.2, 1.0))
	back_btn.add_theme_color_override("font_focus_color", Color(1.0, 0.85, 0.2, 1.0))
	back_btn.add_theme_color_override("font_disabled_color", Color(1.0, 0.85, 0.2, 1.0))
	back_btn.add_theme_constant_override("outline_size", 2)
	back_btn.add_theme_color_override("font_outline_color", Color.BLACK)
	
	var style_menu_btn = StyleBoxFlat.new()
	style_menu_btn.bg_color = Color(0, 0, 0, 0.4)
	style_menu_btn.border_color = Color(1.0, 0.85, 0.2, 0.6)
	style_menu_btn.set_border_width_all(2)
	style_menu_btn.set_corner_radius_all(0)
	style_menu_btn.content_margin_left = 16
	style_menu_btn.content_margin_right = 16
	style_menu_btn.content_margin_top = 8
	style_menu_btn.content_margin_bottom = 8

	var style_menu_btn_hover = style_menu_btn.duplicate()
	style_menu_btn_hover.bg_color = Color(1.0, 0.75, 0.15, 0.2)
	
	var style_menu_btn_pressed = style_menu_btn.duplicate()
	style_menu_btn_pressed.bg_color = Color(1.0, 0.85, 0.2, 0.4)
	style_menu_btn_pressed.border_color = Color(1.0, 0.9, 0.3, 1.0)
	
	var style_menu_btn_disabled = style_menu_btn.duplicate()
	style_menu_btn_disabled.bg_color = Color(0, 0, 0, 0.2)
	style_menu_btn_disabled.border_color = Color(0.5, 0.5, 0.5, 0.5)
	
	var style_focus = StyleBoxFlat.new()
	style_focus.bg_color = Color(0, 0, 0, 0)
	style_focus.border_color = Color(1.0, 0.85, 0.2, 1.0)
	style_focus.set_border_width_all(2)
	style_focus.set_corner_radius_all(0)
	style_focus.content_margin_left = 6
	style_focus.content_margin_right = 6
	style_focus.content_margin_top = 4
	style_focus.content_margin_bottom = 4
	
	back_btn.add_theme_stylebox_override("normal", style_menu_btn)
	back_btn.add_theme_stylebox_override("hover", style_menu_btn_hover)
	back_btn.add_theme_stylebox_override("pressed", style_menu_btn_pressed)
	back_btn.add_theme_stylebox_override("disabled", style_menu_btn_disabled)
	back_btn.add_theme_stylebox_override("focus", style_focus)
	
	var active_buffs = []
	for buff_id in GameState.BUFFS:
		var buff = GameState.BUFFS[buff_id].duplicate()
		var unlocked = false
		match buff_id:
			"tank_upgrade": unlocked = GameState.high_score >= 5000
			"cooling_upgrade": unlocked = GameState.high_score >= 15000
			"ice_upgrade": unlocked = GameState.high_score >= 20000
			"gold_weapon": unlocked = GameState.is_gold_skin_unlocked()
			"catastrom_buff": unlocked = "slam_dunk" in GameState.unlocked_achievements
			"combo_grace": unlocked = "untouchable" in GameState.unlocked_achievements
			"flare_boost": unlocked = "flare_catcher" in GameState.unlocked_achievements
			"heat_resist": unlocked = "rock_solid" in GameState.unlocked_achievements
			"featherweight": unlocked = "bird_watcher" in GameState.unlocked_achievements
			"eclipse_timer": unlocked = "shadow_walker" in GameState.unlocked_achievements
		buff["condition"] = unlocked
		active_buffs.append(buff)
	
	for buff in active_buffs:
		var unlocked = buff["condition"]
		
		var panel = Panel.new()
		panel.custom_minimum_size = Vector2(660, 100)
		panel.mouse_filter = Control.MOUSE_FILTER_PASS
		
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.1, 0.1, 0.15, 0.8) if unlocked else Color(0.05, 0.05, 0.08, 0.8)
		style.border_width_left = 1
		style.border_width_right = 1
		style.border_width_top = 1
		style.border_width_bottom = 1
		style.border_color = Color(1.0, 0.85, 0.2, 0.5) if unlocked else Color(0.3, 0.3, 0.3, 0.5)
		style.set_corner_radius_all(4)
		panel.add_theme_stylebox_override("panel", style)
		
		var margin = MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.z_index = 2
		margin.add_theme_constant_override("margin_left", 16)
		margin.add_theme_constant_override("margin_right", 16)
		panel.add_child(margin)

		if unlocked and not reduce_motion:
			panel.clip_contents = true
			var ach_glint = Sprite2D.new()
			ach_glint.name = "AchGlintVFX"
			ach_glint.texture = CARD_GLINT_TEX
			ach_glint.hframes = 4
			ach_glint.vframes = 12
			ach_glint.frame = 0
			ach_glint.position = Vector2(350.0, 50.0)
			ach_glint.scale = Vector2(698.0 / 350.0, 98.0 / 50.0)
			var ag_mat = CanvasItemMaterial.new()
			ag_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			ach_glint.material = ag_mat
			ach_glint.modulate = Color(1.3, 1.1, 0.35, 1.0)
			ach_glint.z_index = 1
			panel.add_child(ach_glint)
			var ag_tw = create_tween().set_loops().bind_node(panel).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			ag_tw.tween_interval(randf_range(0.3, 2.2))
			ag_tw.tween_method(func(f_idx: int):
				if is_instance_valid(ach_glint):
					ach_glint.frame = f_idx
			, 0, 47, 0.85)
			ag_tw.tween_callback(func():
				if is_instance_valid(ach_glint):
					ach_glint.frame = 0
			)
			ag_tw.tween_interval(4.20)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 20)
		margin.add_child(hbox)
		
		# Retro Flat Plate (Option A: 64x64 plate with 4px radii, gold border unlocked, steel border locked)
		var plate = PanelContainer.new()
		plate.custom_minimum_size = Vector2(64, 64)
		plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		var plate_style = StyleBoxFlat.new()
		plate_style.bg_color = Color(0.08, 0.05, 0.12, 0.85) if unlocked else Color(0.04, 0.03, 0.06, 0.8)
		plate_style.border_color = Color(1.0, 0.85, 0.2, 0.6) if unlocked else Color(0.3, 0.3, 0.35, 0.4)
		plate_style.set_border_width_all(1)
		plate_style.set_corner_radius_all(4)
		plate.add_theme_stylebox_override("panel", plate_style)
		
		var icon_rect = TextureRect.new()
		icon_rect.texture = load(buff["icon"])
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.custom_minimum_size = Vector2(44, 44)
		icon_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_rect.modulate = Color(1.0, 0.85, 0.2, 1.0) if unlocked else Color(0.35, 0.35, 0.4, 0.45)
		plate.add_child(icon_rect)
		hbox.add_child(plate)
		
		var vbox_item = VBoxContainer.new()
		vbox_item.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox_item.add_theme_constant_override("separation", 2)
		hbox.add_child(vbox_item)
		
		var title_lbl = Label.new()
		title_lbl.text = (buff["title_kr"] if is_kr else buff["title_en"])
		_style_lbl(title_lbl, 24, Color(1.0, 0.85, 0.2, 1.0) if unlocked else Color(0.5, 0.5, 0.5, 1.0), 2, Color.BLACK, font)
		vbox_item.add_child(title_lbl)
		
		var desc_lbl = Label.new()
		desc_lbl.text = (buff["desc_kr"] if is_kr else buff["desc_en"])
		desc_lbl.custom_minimum_size = Vector2(550, 0)
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		_style_lbl(desc_lbl, 15, Color(1.0, 1.0, 1.0, 0.8) if unlocked else Color(0.4, 0.4, 0.4, 0.8), 1, Color.BLACK, body_font)
		vbox_item.add_child(desc_lbl)
		
		buffs_list.add_child(panel)

	buffs_screen.visible = true
	buffs_screen.modulate.a = 0.0
	buffs_screen.set_meta("is_hiding", false)
	var tw = create_tween()
	tw.tween_property(buffs_screen, "modulate:a", 1.0, 0.25)
	
	if back_btn: back_btn.grab_focus()

func hide_buffs_screen() -> void:
	if not buffs_screen or not buffs_screen.visible: return
	if buffs_screen.get_meta("is_hiding", false): return
	buffs_screen.set_meta("is_hiding", true)
	
	_play_ui_tick()
	
	var tw = create_tween()
	tw.tween_property(buffs_screen, "modulate:a", 0.0, 0.2)
	tw.tween_callback(func(): 
		buffs_screen.visible = false 
		buffs_screen.set_meta("is_hiding", false)
		pause_screen.visible = true
		if buffs_btn: buffs_btn.grab_focus()
	)


func _on_input_select_changed(index: int) -> void:
	if index == 0:
		keyboard_row.visible = true
		xbox_row.visible = false
	else:
		keyboard_row.visible = false
		xbox_row.visible = true

# ---------- Input Toggle Pill ------------------------------------------------
var input_toggle_state: int = 0
var input_highlight: ColorRect
var input_lbl_kb: Label
var input_lbl_xb: Label
var input_toggle_tween: Tween

func _build_input_toggle() -> void:
	var row = $HUD/ControllerScreen/CenterContainer/VBoxContainer/InputSelectRow
	if not row: return
	
	var container = Control.new()
	container.custom_minimum_size = Vector2(880, 50)
	row.add_child(container)
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.4)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	container.add_child(bg)
	
	var border = ReferenceRect.new()
	border.border_color = Color(1.0, 0.85, 0.2, 0.6)
	border.border_width = 2.0
	border.editor_only = false
	border.set_anchors_preset(Control.PRESET_FULL_RECT)
	container.add_child(border)
	
	input_highlight = ColorRect.new()
	input_highlight.color = Color(1.0, 0.85, 0.2, 1.0)
	input_highlight.size = Vector2(440, 50)
	input_highlight.position = Vector2(0, 0)
	container.add_child(input_highlight)
	
	var hbox = HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 0)
	container.add_child(hbox)
	
	input_lbl_kb = Label.new()
	input_lbl_kb.text = "KEYBOARD"
	input_lbl_kb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	input_lbl_kb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	input_lbl_kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(input_lbl_kb)
	
	input_lbl_xb = Label.new()
	input_lbl_xb.text = "XBOX"
	input_lbl_xb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	input_lbl_xb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	input_lbl_xb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(input_lbl_xb)
	
	var btn = Button.new()
	btn.flat = true
	btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	btn.pressed.connect(_on_input_toggle_pressed)

	container.add_child(btn)
	
	_update_input_toggle_visuals(true)

func _on_input_toggle_pressed() -> void:
	input_toggle_state = 1 if input_toggle_state == 0 else 0
	_update_input_toggle_visuals(false)
	_on_input_select_changed(input_toggle_state)

func _update_input_toggle_visuals(instant: bool = false) -> void:
	var target_x = 0.0 if input_toggle_state == 0 else 440.0
	
	var font = load("res://assets/fonts/Galmuri11.ttf") if GameState.language == "KR" else load("res://assets/ui/fonts/Fonts/Kenney Future.ttf")
	if input_lbl_kb:
		input_lbl_kb.add_theme_font_override("font", font)
		input_lbl_kb.add_theme_font_size_override("font_size", 20)
		input_lbl_kb.text = "키보드" if GameState.language == "KR" else "KEYBOARD"
	if input_lbl_xb:
		input_lbl_xb.add_theme_font_override("font", font)
		input_lbl_xb.add_theme_font_size_override("font_size", 20)
		
	if instant:
		input_highlight.position.x = target_x
		input_lbl_kb.add_theme_color_override("font_color", Color(0,0,0,1) if input_toggle_state == 0 else Color(1,0.85,0.2,1))
		input_lbl_xb.add_theme_color_override("font_color", Color(0,0,0,1) if input_toggle_state == 1 else Color(1,0.85,0.2,1))
	else:
		if input_toggle_tween and input_toggle_tween.is_valid():
			input_toggle_tween.kill()
		input_toggle_tween = create_tween().set_parallel(true)
		input_toggle_tween.tween_property(input_highlight, "position:x", target_x, 0.25).set_trans(Tween.TRANS_SINE)
		# Text colors
		if input_toggle_state == 0:
			input_toggle_tween.tween_method(func(c): input_lbl_kb.add_theme_color_override("font_color", c), input_lbl_kb.get_theme_color("font_color"), Color(0,0,0,1), 0.15)
			input_toggle_tween.tween_method(func(c): input_lbl_xb.add_theme_color_override("font_color", c), input_lbl_xb.get_theme_color("font_color"), Color(1,0.85,0.2,1), 0.15)
		else:
			input_toggle_tween.tween_method(func(c): input_lbl_kb.add_theme_color_override("font_color", c), input_lbl_kb.get_theme_color("font_color"), Color(1,0.85,0.2,1), 0.15)
			input_toggle_tween.tween_method(func(c): input_lbl_xb.add_theme_color_override("font_color", c), input_lbl_xb.get_theme_color("font_color"), Color(0,0,0,1), 0.15)


# ---------- Dynamic Controls UI Setup ----------------------------------------
func _setup_controls_ui() -> void:
	var font = load("res://assets/ui/fonts/Fonts/Kenney Future.ttf")
	var font_kr = load("res://assets/fonts/Galmuri11.ttf")
	var shader = load("res://assets/shaders/isolate_color_pulse.gdshader")
	
	var groups = [
		{"name_en": "SYSTEM", "name_kr": "시스템", "nodes": ["LegPause"]},
		{"name_en": "COMBAT", "name_kr": "전투", "nodes": ["LegMouse", "LegWeapons"]},
		{"name_en": "ABILITIES", "name_kr": "능력", "nodes": ["LegIceBlast", "LegCatastrom", "LegModeChange"]}
	]
	
	for row_name in ["KeyboardRow", "XboxRow"]:
		var row = $HUD/ControllerScreen/CenterContainer/VBoxContainer.get_node_or_null(row_name)
		if not row: continue
		
		var tex_rect = row.get_node_or_null("KeyboardLayout/TextureRect")
		if not tex_rect: tex_rect = row.get_node_or_null("XboxLayout/TextureRect")
		
		if tex_rect and shader:
			var mat = ShaderMaterial.new()
			mat.shader = shader
			tex_rect.material = mat
			
		var legend = row.get_node_or_null("LegendColumn")
		if not legend: continue
		legend.add_theme_constant_override("separation", 8)
		
		var is_kr = GameState.language == "KR"
		var group_labels = []
		
		# Move and group
		for group in groups:
			var hdr = Label.new()
			hdr.text = group["name_kr"] if is_kr else group["name_en"]
			hdr.add_theme_font_override("font", font_kr if is_kr else font)
			hdr.add_theme_font_size_override("font_size", 14)
			hdr.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 0.6))
			hdr.add_theme_constant_override("outline_size", 2)
			hdr.add_theme_color_override("font_outline_color", Color.BLACK)
			
			var m = MarginContainer.new()
			if group_labels.size() > 0:
				m.add_theme_constant_override("margin_top", 16)
			m.add_child(hdr)
			legend.add_child(m)
			group_labels.append(hdr)
			row.set_meta("group_labels", group_labels)
			
			for node_name in group["nodes"]:
				var n = legend.get_node_or_null(node_name)
				if n:
					legend.move_child(n, -1)
					n.focus_mode = Control.FOCUS_ALL
					
					var target_color = Color.WHITE
					var swatch = n.get_node_or_null("Swatch")
					if swatch and swatch.get("theme_override_styles/panel"):
						target_color = swatch.get("theme_override_styles/panel").bg_color
						target_color.a = 1.0
						
					var hover_cb = func():
						if n.has_meta("pulse_tween"):
							var tw = n.get_meta("pulse_tween")
							if is_instance_valid(tw): tw.kill()
						if n.has_meta("dim_tween"):
							var tw = n.get_meta("dim_tween")
							if is_instance_valid(tw): tw.kill()
						
						var lbl = n.get_node_or_null("Label")
						if lbl: lbl.add_theme_color_override("font_color", Color.WHITE)
						
						if tex_rect and tex_rect.material:
							tex_rect.material.set_shader_parameter("target_color", target_color)
							var tw = create_tween().set_loops()
							tw.tween_method(func(v): tex_rect.material.set_shader_parameter("pulse_multiplier", v), 1.5, 4.0, 0.6).set_trans(Tween.TRANS_SINE)
							tw.tween_method(func(v): tex_rect.material.set_shader_parameter("pulse_multiplier", v), 4.0, 1.5, 0.6).set_trans(Tween.TRANS_SINE)
							n.set_meta("pulse_tween", tw)
							
							var dim_tw = create_tween()
							var curr_dim = tex_rect.material.get_shader_parameter("dim_multiplier")
							if curr_dim == null: curr_dim = 1.0
							dim_tw.tween_method(func(v): tex_rect.material.set_shader_parameter("dim_multiplier", v), curr_dim, 0.3, 0.2)
							n.set_meta("dim_tween", dim_tw)
							
					var exit_cb = func():
						if n.has_meta("pulse_tween"):
							var tw = n.get_meta("pulse_tween")
							if is_instance_valid(tw): tw.kill()
							n.remove_meta("pulse_tween")
						if n.has_meta("dim_tween"):
							var tw = n.get_meta("dim_tween")
							if is_instance_valid(tw): tw.kill()
							n.remove_meta("dim_tween")
							
						var lbl = n.get_node_or_null("Label")
						if lbl: lbl.remove_theme_color_override("font_color")
						
						if tex_rect and tex_rect.material:
							var dim_tw = create_tween()
							var curr_dim = tex_rect.material.get_shader_parameter("dim_multiplier")
							if curr_dim == null: curr_dim = 1.0
							dim_tw.tween_method(func(v): tex_rect.material.set_shader_parameter("dim_multiplier", v), curr_dim, 1.0, 0.2)
							dim_tw.tween_callback(func(): tex_rect.material.set_shader_parameter("pulse_multiplier", 1.0))
							n.set_meta("dim_tween", dim_tw)
					
					if not n.mouse_entered.is_connected(hover_cb):
						n.mouse_entered.connect(hover_cb)
						n.focus_entered.connect(hover_cb)
						n.mouse_exited.connect(exit_cb)
						n.focus_exited.connect(exit_cb)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if not visible:
			return
		if Time.get_ticks_msec() < _ignore_focus_out_until:
			return
		if not pause_screen:
			return
		if not pause_screen.visible and not (end_screen and end_screen.visible) and not (win_screen and win_screen.visible) and not (drafting_screen and drafting_screen.visible) and not (lose_screen and lose_screen.visible):
			if weapon_wheel and weapon_wheel.active:
				weapon_wheel.close()
			_pause_game()

# =========================================================================
# CELESTIAL AWAKENING (FOX NINE) ENERGY AURA HUD
# =========================================================================

func _set_vignette_param(param: String, value) -> void:
	if celestial_vignette and celestial_vignette.material:
		(celestial_vignette.material as ShaderMaterial).set_shader_parameter(param, value)

func start_celestial_awakening(duration: float = 15.0) -> void:
	is_celestial_active = true
	celestial_time_left = duration
	celestial_max_time = duration
	
	# 1. Brief incandescent screen flash
	var flash = ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.color = Color(0.85, 0.95, 1.0, 0.3)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$HUD.add_child(flash)
	var f_tw = create_tween()
	f_tw.tween_property(flash, "modulate:a", 0.0, 0.3)
	f_tw.tween_callback(flash.queue_free)
	
	# 2. Fade in energy vignette overlay
	_set_vignette_param("energy_color", Color(0.17, 0.90, 1.0, 1.0))
	_set_vignette_param("pulse_speed", 3.0)
	_set_vignette_param("pulse_depth", 0.08)
	if celestial_vignette_tween and celestial_vignette_tween.is_valid():
		celestial_vignette_tween.kill()
	celestial_vignette_tween = create_tween()
	celestial_vignette_tween.tween_method(_set_vignette_alpha, 0.0, 0.28, 0.35).set_trans(Tween.TRANS_SINE)
	
	# 4. Crosshair full 360° timer ring
	if crosshair and crosshair.has_method("set_celestial_timer"):
		crosshair.set_celestial_timer(duration, duration)
		
	# 5. Inline weapon badge update & breathing glow
	_update_weapon_hud(GameState.current_weapon_id)
	if hud_weapon_panel:
		var style = hud_weapon_panel.get_theme_stylebox("panel") as StyleBoxFlat
		if style:
			if celestial_weapon_plate_tween and celestial_weapon_plate_tween.is_valid():
				celestial_weapon_plate_tween.kill()
			style.set_border_width_all(1)
			celestial_weapon_plate_tween = create_tween().set_loops()
			# Step 1: Subtle flare up with gentle 5px cyan halo
			celestial_weapon_plate_tween.tween_property(style, "border_color", Color(0.45, 0.95, 1.0, 0.95), 0.85).set_trans(Tween.TRANS_SINE)
			celestial_weapon_plate_tween.parallel().tween_property(style, "shadow_color", Color(0.17, 0.90, 1.0, 0.35), 0.85).set_trans(Tween.TRANS_SINE)
			celestial_weapon_plate_tween.parallel().tween_property(style, "shadow_size", 5, 0.85).set_trans(Tween.TRANS_SINE)
			# Step 2: Breathe down to calm 2px halo
			celestial_weapon_plate_tween.chain().tween_property(style, "border_color", Color(0.17, 0.90, 1.0, 0.55), 0.85).set_trans(Tween.TRANS_SINE)
			celestial_weapon_plate_tween.parallel().tween_property(style, "shadow_color", Color(0.17, 0.90, 1.0, 0.12), 0.85).set_trans(Tween.TRANS_SINE)
			celestial_weapon_plate_tween.parallel().tween_property(style, "shadow_size", 2, 0.85).set_trans(Tween.TRANS_SINE)
			
	# 6. Subtle holographic cyan text shadow for LVL, TIME, SCORE
	for lbl in [level_label, timer_label, score_label]:
		if lbl and is_instance_valid(lbl):
			lbl.add_theme_color_override("font_shadow_color", Color(0.17, 0.90, 1.0, 0.3))
			lbl.add_theme_constant_override("shadow_outline_size", 1)
			lbl.add_theme_constant_override("shadow_offset_x", 0)
			lbl.add_theme_constant_override("shadow_offset_y", 3)

func _set_vignette_alpha(val: float) -> void:
	_set_vignette_param("energy_alpha", val)

func update_celestial_awakening(time_left: float, max_time: float) -> void:
	celestial_time_left = time_left
	celestial_max_time = max_time
	if crosshair and crosshair.has_method("set_celestial_timer"):
		crosshair.set_celestial_timer(time_left, max_time)
		
	# Low-time warning: shift vignette to amber and increase pulse speed
	if time_left <= 3.0 and time_left > 0.0:
		_set_vignette_param("energy_color", Color(1.0, 0.55, 0.25, 1.0))
		_set_vignette_param("pulse_speed", 10.0)
		_set_vignette_param("pulse_depth", 0.15)
	elif time_left > 3.0:
		_set_vignette_param("energy_color", Color(0.17, 0.90, 1.0, 1.0))
		_set_vignette_param("pulse_speed", 3.0)
		_set_vignette_param("pulse_depth", 0.08)

func end_celestial_awakening() -> void:
	is_celestial_active = false
	celestial_time_left = 0.0
	
	# 1. Fade out energy vignette
	if celestial_vignette_tween and celestial_vignette_tween.is_valid():
		celestial_vignette_tween.kill()
	celestial_vignette_tween = create_tween()
	celestial_vignette_tween.tween_method(_set_vignette_alpha, 0.28, 0.0, 0.4).set_trans(Tween.TRANS_SINE)
	# Reset vignette color back to cyan for next activation
	celestial_vignette_tween.tween_callback(func():
		_set_vignette_param("energy_color", Color(0.17, 0.90, 1.0, 1.0))
		_set_vignette_param("pulse_speed", 3.0)
		_set_vignette_param("pulse_depth", 0.08)
	)
	
	# 2. Clear crosshair timer ring
	if crosshair and crosshair.has_method("set_celestial_timer"):
		crosshair.set_celestial_timer(0.0)
		
	# 3. Clean up title label if still alive
	# Celestial toast auto-dismisses — no manual cleanup needed
		
	# 4. Stop weapon plate breathing glow and restore weapon badge
	if celestial_weapon_plate_tween and celestial_weapon_plate_tween.is_valid():
		celestial_weapon_plate_tween.kill()
		celestial_weapon_plate_tween = null
	if hud_weapon_panel:
		var style = hud_weapon_panel.get_theme_stylebox("panel") as StyleBoxFlat
		if style:
			style.set_border_width_all(1)
			style.shadow_size = 0
			style.shadow_color = Color(0, 0, 0, 0)
	_update_weapon_hud(GameState.current_weapon_id)
	
	# 5. Restore standard drop shadows for LVL, TIME, SCORE
	for lbl in [level_label, timer_label, score_label]:
		if lbl and is_instance_valid(lbl):
			lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
			lbl.add_theme_constant_override("shadow_outline_size", 2)
			lbl.add_theme_constant_override("shadow_offset_x", 0)
			lbl.add_theme_constant_override("shadow_offset_y", 4)

class WeaponCrosshairIcon extends Control:
	var weapon_id: String = "standard"
	var icon_color: Color = Color.WHITE
	
	func _draw() -> void:
		var center = size / 2.0
		match weapon_id:
			"standard":
				var radius = min(size.x, size.y) * 0.25
				draw_arc(center, radius, 0, TAU, 32, icon_color, 3.0, true)
			"precision":
				var gap = 4.0
				var arm = 12.0
				var thick = 2.0
				draw_line(center + Vector2(-arm - gap, 0), center + Vector2(-gap, 0), icon_color, thick, true)
				draw_line(center + Vector2(gap, 0), center + Vector2(arm + gap, 0), icon_color, thick, true)
				draw_line(center + Vector2(0, -arm - gap), center + Vector2(0, -gap), icon_color, thick, true)
				draw_line(center + Vector2(0, gap), center + Vector2(0, arm + gap), icon_color, thick, true)
				draw_circle(center, 2.0, icon_color)
			"heavy":
				var r = 12.0
				var arm = 8.0
				var thick = 3.5
				draw_line(center + Vector2(-r - arm, -r), center + Vector2(-r, -r), icon_color, thick, true)
				draw_line(center + Vector2(-r, -r), center + Vector2(-r, -r + arm), icon_color, thick, true)
				draw_line(center + Vector2(r, -r), center + Vector2(r + arm, -r), icon_color, thick, true)
				draw_line(center + Vector2(r, -r), center + Vector2(r, -r + arm), icon_color, thick, true)
				draw_line(center + Vector2(-r - arm, r), center + Vector2(-r, r), icon_color, thick, true)
				draw_line(center + Vector2(-r, r), center + Vector2(-r, r - arm), icon_color, thick, true)
				draw_line(center + Vector2(r, r), center + Vector2(r + arm, r), icon_color, thick, true)
				draw_line(center + Vector2(r, r), center + Vector2(r, r - arm), icon_color, thick, true)
			"scatter":
				var thick = 3.0
				var scatter_center = center + Vector2(0, 10)
				for ang_deg in [-35.0, 0.0, 35.0]:
					var ang = deg_to_rad(ang_deg - 90.0)
					var s = scatter_center + Vector2(cos(ang), sin(ang)) * 6.0
					var e = scatter_center + Vector2(cos(ang), sin(ang)) * 20.0
					draw_line(s, e, icon_color, thick, true)
				draw_line(scatter_center + Vector2(-5, 0), scatter_center + Vector2(5, 0), icon_color, thick, true)
			"tidal":
				var radius = 16.0
				var num_dashes = 8
				var dash_arc = deg_to_rad(22.0)
				var gap_arc  = (TAU / num_dashes) - dash_arc
				var offset   = 0.0
				for i in range(num_dashes):
					var start_a = offset + i * (dash_arc + gap_arc)
					draw_arc(center, radius, start_a, start_a + dash_arc, 8, icon_color, 3.0, true)
				var c_arm = 4.0
				draw_line(center + Vector2(-c_arm, 0), center + Vector2(c_arm, 0), icon_color, 2.0, true)
				draw_line(center + Vector2(0, -c_arm), center + Vector2(0, c_arm), icon_color, 2.0, true)
			"kitsune":
				var d = 5.0
				draw_line(center + Vector2(0, -d), center + Vector2(d, 0), icon_color, 2.0, true)
				draw_line(center + Vector2(d, 0), center + Vector2(0, d), icon_color, 2.0, true)
				draw_line(center + Vector2(0, d), center + Vector2(-d, 0), icon_color, 2.0, true)
				draw_line(center + Vector2(-d, 0), center + Vector2(0, -d), icon_color, 2.0, true)
				draw_circle(center, 1.5, Color(0.25, 0.9, 1.0))
				draw_arc(center, 16.0, 0, TAU, 16, icon_color, 2.0, true)
