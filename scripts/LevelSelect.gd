extends Control

@onready var grid: GridContainer = $CenterScroll/LevelGrid

var _tex_unlocked: Texture2D = preload("res://asset/sprites/tile_orange.png")
var _tex_locked: Texture2D = preload("res://asset/sprites/tile_locked.png")
var _tex_star_on: Texture2D = preload("res://asset/sprites/star_active.png")
var _tex_star_off: Texture2D = preload("res://asset/sprites/star_empty.png")

func _ready() -> void:
	_populate_levels()

func _populate_levels() -> void:
	for c in grid.get_children():
		c.queue_free()

	for i in range(GameData.levels.size()):
		var lvl: Dictionary = GameData.levels[i]
		var lvl_id: int = int(lvl["id"])
		var is_unlocked: bool = lvl_id <= GameData.unlocked_level
		var stars: int = GameData.get_stars(lvl_id)

		var box := VBoxContainer.new()
		box.custom_minimum_size = Vector2(130, 165)
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_theme_constant_override("separation", 6)

		var btn := TextureButton.new()
		btn.custom_minimum_size = Vector2(120, 128)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		btn.ignore_texture_size = true
		btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		btn.texture_normal = _tex_unlocked if is_unlocked else _tex_locked
		btn.disabled = not is_unlocked

		if is_unlocked:
			var num_lbl := Label.new()
			num_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
			num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			num_lbl.text = str(lvl_id)
			num_lbl.add_theme_font_size_override("font_size", 42)
			num_lbl.add_theme_color_override("font_color", Color.WHITE)
			num_lbl.add_theme_color_override("font_outline_color", Color(0.45, 0.24, 0.05, 1))
			num_lbl.add_theme_constant_override("outline_size", 5)
			btn.add_child(num_lbl)
			btn.pressed.connect(_on_level_selected.bind(i))

		box.add_child(btn)

		var star_row := HBoxContainer.new()
		star_row.alignment = BoxContainer.ALIGNMENT_CENTER
		star_row.add_theme_constant_override("separation", 4)
		for s in range(3):
			var st := TextureRect.new()
			st.custom_minimum_size = Vector2(26, 26)
			st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			st.texture = _tex_star_on if s < stars else _tex_star_off
			if not is_unlocked:
				st.modulate.a = 0.35
			star_row.add_child(st)
		box.add_child(star_row)

		grid.add_child(box)

func _on_level_selected(idx: int) -> void:
	AudioManager.play_click()
	GameData.current_level_index = idx
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_back_pressed() -> void:
	AudioManager.play_click()
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
