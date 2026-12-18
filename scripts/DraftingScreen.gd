extends ColorRect

class_name DraftingScreen

const CARD_GLINT_TEX = preload("res://assets/ui/vfx/card_glint_sheet.png")

signal perk_selected(perk_id: String)

var blur_mat: ShaderMaterial
var card_container: VBoxContainer
var title_lbl: Label
var sfx_deal: AudioStreamPlayer
var sfx_hover: AudioStreamPlayer
var sfx_select: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 50
	
	sfx_deal = AudioStreamPlayer.new()
	sfx_deal.stream = load("res://assets/audio/sfx/perk_deal.wav")
	sfx_deal.bus = "Master"
	sfx_deal.volume_db = -1.0
	add_child(sfx_deal)

	sfx_hover = AudioStreamPlayer.new()
	sfx_hover.stream = load("res://assets/audio/sfx/perk_hover.wav")
	sfx_hover.bus = "Master"
	sfx_hover.volume_db = 0.0
	add_child(sfx_hover)

	sfx_select = AudioStreamPlayer.new()
	sfx_select.stream = load("res://assets/audio/sfx/perk_select.mp3")
	sfx_select.bus = "Master"
	sfx_select.volume_db = 2.0
	add_child(sfx_select)
	
	# Fullscreen background (Matches Pause Menu)
	color = Color(0.02, 0.01, 0.05, 0.96)
	anchor_right = 1.0
	anchor_bottom = 1.0
	
	# Global Golden Border
	var border = Panel.new()
	border.set_anchors_preset(PRESET_FULL_RECT)
	border.offset_left = 24
	border.offset_top = 24
	border.offset_right = -24
	border.offset_bottom = -24
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var border_style = StyleBoxFlat.new()
	border_style.bg_color = Color(0,0,0,0)
	border_style.border_width_left = 2
	border_style.border_width_right = 2
	border_style.border_width_top = 2
	border_style.border_width_bottom = 2
	border_style.border_color = Color(1.0, 0.85, 0.2, 0.4)
	border_style.corner_radius_top_left = 8
	border_style.corner_radius_top_right = 8
	border_style.corner_radius_bottom_left = 8
	border_style.corner_radius_bottom_right = 8
	border.add_theme_stylebox_override("panel", border_style)
	add_child(border)
	
	var is_kr = GameState.language == "KR"
	var title_font = load("res://assets/fonts/Galmuri11.ttf") if is_kr else load("res://assets/ui/fonts/Fonts/Kenney Future.ttf")
	var body_font = load("res://assets/fonts/Galmuri11.ttf") if is_kr else load("res://assets/fonts/Inter-Medium.ttf")
	
	# Create internal layout matching Achievements/Buffs Menu (Centered block)
	var center = CenterContainer.new()
	center.set_anchors_preset(PRESET_FULL_RECT)
	add_child(center)
	
	var main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 24)
	center.add_child(main_vbox)
	
	# Title Row
	var title_row = HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 12)
	title_row.alignment = BoxContainer.ALIGNMENT_CENTER
	main_vbox.add_child(title_row)
	
	var title_icon = TextureRect.new()
	title_icon.custom_minimum_size = Vector2(40, 40)
	title_icon.texture = load("res://assets/ui/menu_icons/dice.png")
	title_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title_icon.modulate = Color(1.0, 0.85, 0.2, 1.0)
	title_row.add_child(title_icon)
	
	title_lbl = Label.new()
	title_lbl.text = "특성 선택" if is_kr else "CHOOSE A PERK"
	title_lbl.add_theme_font_override("font", title_font)
	title_lbl.add_theme_font_size_override("font_size", 32)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
	title_lbl.add_theme_constant_override("outline_size", 4)
	title_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_row.add_child(title_lbl)
	
	# Divider
	var divider = HSeparator.new()
	var div_style = StyleBoxLine.new()
	div_style.color = Color(1.0, 0.88, 0.3, 0.35)
	div_style.thickness = 2
	divider.add_theme_stylebox_override("separator", div_style)
	main_vbox.add_child(divider)
	
	# Perk List Container
	card_container = VBoxContainer.new()
	card_container.add_theme_constant_override("separation", 16)
	main_vbox.add_child(card_container)
	
	hide()

func show_draft() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	# Clear old options
	for c in card_container.get_children():
		c.queue_free()
		
	# Weighted pool for rarity
	var pool = []
	for perk_id in GameState.WAVE_PERKS.keys():
		var weight = GameState.WAVE_PERKS[perk_id].get("weight", 100)
		for i in range(weight):
			pool.append(perk_id)
			
	var choices = []
	while choices.size() < 3 and pool.size() > 0:
		var pick = pool.pick_random()
		if not pick in choices:
			choices.append(pick)
	
	for perk_id in choices:
		var perk_instance = GameState.roll_perk_instance(perk_id)
		var row = _create_perk_row(perk_instance)
		card_container.add_child(row)
		row.modulate.a = 0.0
		row.scale = Vector2(0.9, 0.9)
		row.pivot_offset = Vector2(350, 50)
		
	modulate.a = 0.0
	show()
	var fade_tw = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_tw.tween_property(self, "modulate:a", 1.0, 0.18)
	
	# Staggered card deal animation with audio feedback
	var deal_tw = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	var children = card_container.get_children()
	for i in range(children.size()):
		var r = children[i]
		deal_tw.tween_interval(0.06 if i == 0 else 0.08)
		deal_tw.tween_callback(func():
			if sfx_deal: sfx_deal.play()
			UIJuice.play_tick()
		)
		var p_tw = deal_tw.parallel()
		p_tw.tween_property(r, "modulate:a", 1.0, 0.2).set_ease(Tween.EASE_OUT)
		p_tw.tween_property(r, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		
	deal_tw.tween_callback(func():
		if card_container.get_child_count() > 0:
			card_container.get_child(0).grab_focus()
	)
	
func _create_perk_row(perk_data: Variant) -> Control:
	var perk_instance: Dictionary
	var perk_id: String
	if perk_data is Dictionary:
		perk_instance = perk_data
		perk_id = perk_instance.get("id", "")
	else:
		perk_id = str(perk_data)
		perk_instance = GameState.roll_perk_instance(perk_id)
		
	var perk = GameState.WAVE_PERKS[perk_id]
	var is_kr = GameState.language == "KR"
	var weight = perk.get("weight", 100)
	var is_max_roll = perk_instance.get("is_max_roll", false) and perk.get("max_val", 0) > perk.get("min_val", 0)
	
	var r_tier = perk.get("rarity", "").to_lower()
	var rarity_name = "COMMON"
	var rarity_color = Color(0.8, 0.85, 0.95, 0.6)
	var border_tint = Color(1.0, 0.85, 0.2, 0.5)
	if r_tier == "rare" or (r_tier == "" and weight <= 20):
		rarity_name = "희귀" if is_kr else "RARE"
		rarity_color = Color(0.2, 0.85, 1.0, 0.9)
		border_tint = Color(0.2, 0.85, 1.0, 0.75)
	elif r_tier == "uncommon" or (r_tier == "" and weight <= 60):
		rarity_name = "고급" if is_kr else "UNCOMMON"
		rarity_color = Color(1.0, 0.85, 0.2, 0.9)
		border_tint = Color(1.0, 0.85, 0.2, 0.75)
	else:
		rarity_name = "일반" if is_kr else "COMMON"
	
	if is_max_roll:
		border_tint = Color(1.0, 0.85, 0.2, 0.95)
	
	var btn = Button.new()
	btn.custom_minimum_size = Vector2(700, 100)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	var style_normal = StyleBoxFlat.new()
	style_normal.bg_color = Color(0.12, 0.11, 0.16, 0.85) if is_max_roll else Color(0.1, 0.1, 0.15, 0.8)
	style_normal.border_width_left = 2 if is_max_roll else 1
	style_normal.border_width_right = 2 if is_max_roll else 1
	style_normal.border_width_top = 2 if is_max_roll else 1
	style_normal.border_width_bottom = 2 if is_max_roll else 1
	style_normal.border_color = border_tint
	style_normal.shadow_size = 10 if is_max_roll else 6
	style_normal.shadow_offset = Vector2(0, 4)
	style_normal.shadow_color = Color(1.0, 0.85, 0.2, 0.25) if is_max_roll else Color(0.0, 0.0, 0.0, 0.45)
	style_normal.corner_radius_top_left = 4
	style_normal.corner_radius_top_right = 4
	style_normal.corner_radius_bottom_left = 4
	style_normal.corner_radius_bottom_right = 4
	
	var style_hover = style_normal.duplicate()
	style_hover.bg_color = Color(0.18, 0.16, 0.22, 0.92) if is_max_roll else Color(0.15, 0.15, 0.2, 0.9)
	style_hover.border_color = Color(1.0, 0.95, 0.4, 1.0) if is_max_roll else Color(1.0, 0.9, 0.3, 1.0)
	style_hover.shadow_size = 12 if is_max_roll else 8
	style_hover.shadow_offset = Vector2(0, 5)
	if is_max_roll:
		style_hover.shadow_color = Color(1.0, 0.85, 0.2, 0.4)
	
	var style_focus = style_hover.duplicate()
	style_focus.border_color = Color(1.0, 0.85, 0.2, 1.0)
	style_focus.border_width_left = 2
	style_focus.border_width_right = 2
	style_focus.border_width_top = 2
	style_focus.border_width_bottom = 2
	
	var style_pressed = style_normal.duplicate()
	style_pressed.bg_color = Color(0.05, 0.05, 0.1, 0.8)
	
	btn.add_theme_stylebox_override("normal", style_normal)
	btn.add_theme_stylebox_override("hover", style_hover)
	btn.add_theme_stylebox_override("focus", style_focus)
	btn.add_theme_stylebox_override("pressed", style_pressed)
	
	var margin = MarginContainer.new()
	margin.set_anchors_preset(PRESET_FULL_RECT)
	margin.z_index = 2
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(margin)

	# Rive-authored Card Glint VFX (clipped inside card, behind text & icon)
	if not GameState.reduce_motion:
		btn.clip_contents = true
		var glint_sp = Sprite2D.new()
		glint_sp.name = "CardGlintVFX"
		glint_sp.texture = CARD_GLINT_TEX
		glint_sp.hframes = 4
		glint_sp.vframes = 12
		glint_sp.frame = 0
		glint_sp.position = Vector2(350.0, 50.0)
		glint_sp.scale = Vector2(698.0 / 350.0, 98.0 / 50.0)
		var glint_mat = CanvasItemMaterial.new()
		glint_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		glint_sp.material = glint_mat
		var g_col = Color(1.0, 0.85, 0.2, 1.0) if is_max_roll else border_tint
		glint_sp.modulate = Color(g_col.r * 1.85, g_col.g * 1.85, g_col.b * 1.85, 1.0)
		glint_sp.z_index = 1
		btn.add_child(glint_sp)

		var tw_glint = create_tween().bind_node(btn).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		if is_max_roll:
			tw_glint.set_loops()
			tw_glint.tween_interval(0.28)
			tw_glint.tween_method(func(f_idx: int):
				if is_instance_valid(glint_sp):
					glint_sp.frame = f_idx
			, 0, 47, 0.80)
			tw_glint.tween_callback(func():
				if is_instance_valid(glint_sp):
					glint_sp.frame = 0
			)
			tw_glint.tween_interval(2.50)
		else:
			tw_glint.tween_interval(0.32)
			tw_glint.tween_method(func(f_idx: int):
				if is_instance_valid(glint_sp):
					glint_sp.frame = f_idx
			, 0, 47, 0.80)
			tw_glint.tween_callback(glint_sp.queue_free)
	
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(hbox)
	
	var icon = TextureRect.new()
	icon.texture = load(perk.icon)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(64, 64)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(icon)
	
	var vbox_item = VBoxContainer.new()
	vbox_item.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox_item.add_theme_constant_override("separation", 2)
	vbox_item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(vbox_item)
	
	var title_row = HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 10)
	title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox_item.add_child(title_row)
	
	var title = Label.new()
	title.text = perk.title_kr if is_kr else perk.title_en
	var title_font = load("res://assets/fonts/Galmuri11.ttf") if is_kr else load("res://assets/ui/fonts/Fonts/Kenney Future.ttf")
	title.add_theme_font_override("font", title_font)
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_constant_override("outline_size", 2)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
	title_row.add_child(title)
	
	var badge = Label.new()
	badge.text = "[ %s ]" % rarity_name
	badge.add_theme_font_override("font", title_font)
	badge.add_theme_font_size_override("font_size", 14)
	badge.add_theme_color_override("font_color", rarity_color)
	badge.add_theme_constant_override("outline_size", 2)
	badge.add_theme_color_override("font_outline_color", Color.BLACK)
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_row.add_child(badge)
	
	if is_max_roll:
		var max_badge = Label.new()
		max_badge.text = "[ 최고 수치! ]" if is_kr else "[ MAX ROLL! ]"
		max_badge.add_theme_font_override("font", title_font)
		max_badge.add_theme_font_size_override("font_size", 14)
		max_badge.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
		max_badge.add_theme_constant_override("outline_size", 2)
		max_badge.add_theme_color_override("font_outline_color", Color.BLACK)
		max_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title_row.add_child(max_badge)
	
	var existing_count: int = GameState.get_perk_stack_count(perk_id)
	if existing_count >= 2:
		var eff: float = GameState.get_stack_efficiency(existing_count)
		var pct: int = int(round(eff * 100.0))
		var stack_badge = Label.new()
		if is_kr:
			stack_badge.text = "[ %d중첩 · 효율 %d%% ]" % [existing_count + 1, pct]
		else:
			var suffix = "3RD" if existing_count == 2 else ("%dTH" % (existing_count + 1))
			stack_badge.text = "[ %s STACK · %d%% ]" % [suffix, pct]
		stack_badge.add_theme_font_override("font", title_font)
		stack_badge.add_theme_font_size_override("font_size", 14)
		stack_badge.add_theme_color_override("font_color", Color(1.0, 0.75, 0.2, 0.95))
		stack_badge.add_theme_constant_override("outline_size", 2)
		stack_badge.add_theme_color_override("font_outline_color", Color.BLACK)
		stack_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title_row.add_child(stack_badge)
	
	var desc = Label.new()
	desc.text = GameState.get_perk_description(perk_instance, is_kr, existing_count)
	var body_font = load("res://assets/fonts/Galmuri11.ttf") if is_kr else load("res://assets/fonts/Inter-Medium.ttf")
	desc.add_theme_font_override("font", body_font)
	desc.add_theme_font_size_override("font_size", 16)
	desc.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.8))
	desc.add_theme_constant_override("outline_size", 1)
	desc.add_theme_color_override("font_outline_color", Color.BLACK)
	desc.custom_minimum_size = Vector2(550, 0)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	vbox_item.add_child(desc)
	
	btn.mouse_entered.connect(func():
		btn.grab_focus()
		if sfx_hover: sfx_hover.play()
	)
	btn.focus_entered.connect(func():
		if sfx_hover: sfx_hover.play()
	)
	
	btn.pressed.connect(func():
		_on_perk_selected(perk_instance)
	)
	
	return btn

func _on_perk_selected(perk_data: Variant) -> void:
	if sfx_select:
		sfx_select.play()
	var perk_id: String = ""
	var perk_inst: Dictionary = {}
	if perk_data is Dictionary:
		perk_inst = perk_data
		perk_id = perk_inst.get("id", "")
	else:
		perk_id = str(perk_data)
		perk_inst = GameState.roll_perk_instance(perk_id)
		
	GameState.active_wave_perk_instances.append(perk_inst)
	GameState.active_wave_perks.append(perk_id)
	GameState._evaluate_milestones() # Recalculate stats
	
	# Apply stats immediately
	var main_scene = get_tree().current_scene
	if main_scene and main_scene.has_method("_recalculate_stats"):
		main_scene._recalculate_stats()
		if main_scene.get("hud") and main_scene.hud.has_method("update_active_perks_hud"):
			main_scene.hud.update_active_perks_hud()
	
	# Emit signal so Main.gd can orchestrate the cinematic resume transition
	perk_selected.emit(perk_id)
