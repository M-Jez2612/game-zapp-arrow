extends Control

const MAX_LIVES := 3

@onready var level_label: Label = $TopBar/LevelLabel
@onready var hearts_box: HBoxContainer = $TopBar/HeartsBox
@onready var board_frame: Panel = $BoardArea/BoardFrame
@onready var board_container: Node2D = $BoardArea/BoardFrame/BoardContainer

@onready var win_overlay: ColorRect = $WinOverlay
@onready var win_stars_box: HBoxContainer = $WinOverlay/Panel/StarsRow
@onready var next_level_btn: TextureButton = $WinOverlay/Panel/ButtonsRow/NextBtn

@onready var game_over_overlay: ColorRect = $GameOverOverlay

var _tex_heart_on: Texture2D = preload("res://asset/sprites/heart_active.png")
var _tex_heart_off: Texture2D = preload("res://asset/sprites/heart_empty.png")
var _tex_star_on: Texture2D = preload("res://asset/sprites/star_active.png")
var _tex_star_off: Texture2D = preload("res://asset/sprites/star_empty.png")

var _grid_size: Vector2i = Vector2i(4, 4)
var _cell_size: float = 72.0
var _lives: int = MAX_LIVES
var _arrows: Array[ArrowEntity] = []
var _cell_map: Dictionary = {} # Vector2i -> ArrowEntity
var _game_ended: bool = false

func _ready() -> void:
	_load_current_level()

func _load_current_level() -> void:
	_game_ended = false
	_lives = MAX_LIVES
	win_overlay.visible = false
	game_over_overlay.visible = false

	for c in board_container.get_children():
		c.queue_free()
	_arrows.clear()
	_cell_map.clear()

	var lvl := GameData.get_current_level()
	_grid_size = lvl["grid_size"]
	level_label.text = "LEVEL %d" % int(lvl["id"])

	var max_board_px := 430.0
	_cell_size = floor(max_board_px / float(maxi(_grid_size.x, _grid_size.y)))
	var board_w := _cell_size * float(_grid_size.x)
	var board_h := _cell_size * float(_grid_size.y)

	board_frame.custom_minimum_size = Vector2(board_w + 24.0, board_h + 24.0)
	board_frame.size = board_frame.custom_minimum_size
	board_container.position = Vector2(12.0, 12.0)

	_draw_grid_tiles()
	_spawn_arrows(lvl["arrows"])
	_update_hearts_ui()

func _draw_grid_tiles() -> void:
	for y in range(_grid_size.y):
		for x in range(_grid_size.x):
			var tile := ColorRect.new()
			tile.size = Vector2(_cell_size - 4.0, _cell_size - 4.0)
			tile.position = Vector2(float(x) * _cell_size + 2.0, float(y) * _cell_size + 2.0)
			var is_even := (x + y) % 2 == 0
			tile.color = Color(0.92, 0.87, 0.76, 1.0) if is_even else Color(0.87, 0.81, 0.69, 1.0)
			tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
			board_container.add_child(tile)

func _spawn_arrows(arrow_defs: Array) -> void:
	for i in range(arrow_defs.size()):
		var def: Dictionary = arrow_defs[i]
		var entity := ArrowEntity.new()
		var typed_cells: Array[Vector2i] = []
		for c in def["cells"]:
			typed_cells.append(c)
		entity.setup(i, typed_cells, def["dir"], def["color"], _cell_size)
		entity.exit_finished.connect(_on_arrow_exit_finished)
		board_container.add_child(entity)
		_arrows.append(entity)
		for c in typed_cells:
			_cell_map[c] = entity

func _on_board_frame_gui_input(event: InputEvent) -> void:
	if _game_ended:
		return
	var clicked := false
	var frame_pos := Vector2.ZERO
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked = true
		frame_pos = event.position
	elif event is InputEventScreenTouch and event.pressed:
		clicked = true
		frame_pos = event.position

	if not clicked:
		return

	var local_pos := frame_pos - board_container.position
	if local_pos.x < 0.0 or local_pos.y < 0.0:
		return
	var gx := int(floor(local_pos.x / _cell_size))
	var gy := int(floor(local_pos.y / _cell_size))
	if gx < 0 or gx >= _grid_size.x or gy < 0 or gy >= _grid_size.y:
		return

	var cell := Vector2i(gx, gy)
	if _cell_map.has(cell):
		var arrow: ArrowEntity = _cell_map[cell]
		if is_instance_valid(arrow) and not arrow.is_busy and not arrow.is_removed:
			_try_launch_arrow(arrow)

func _try_launch_arrow(arrow: ArrowEntity) -> void:
	var head := arrow.cells[-1]
	var step := 1
	var blocked := false
	var free_steps := 0

	while true:
		var probe := head + arrow.dir * step
		if probe.x < 0 or probe.x >= _grid_size.x or probe.y < 0 or probe.y >= _grid_size.y:
			break
		if _cell_map.has(probe):
			blocked = true
			free_steps = step - 1
			break
		step += 1

	if not blocked:
		AudioManager.play_zapp()
		for c in arrow.cells:
			_cell_map.erase(c)
		_arrows.erase(arrow)
		var exit_dist := maxi(_grid_size.x, _grid_size.y)
		arrow.animate_exit(exit_dist)
		if _arrows.is_empty():
			_game_ended = true
	else:
		# Per GDD:
		# - First time tapping a blocked arrow reduces 1 life and turns it red.
		# - Tapping an already-red arrow does NOT reduce life again.
		if not arrow.is_blocked_red:
			_lives = maxi(0, _lives - 1)
			_update_hearts_ui()
			AudioManager.play_lose_life()
			if GameData.vibrate_enabled:
				Input.vibrate_handheld(80)
			arrow.set_blocked_red(true)
			if _lives <= 0:
				_game_ended = true
				arrow.recall_finished.connect(_on_fatal_recall_finished, CONNECT_ONE_SHOT)
		arrow.animate_bump_and_recall(free_steps)

func _on_arrow_exit_finished(_arrow: ArrowEntity) -> void:
	if _arrows.is_empty() and not win_overlay.visible:
		_show_win_popup()

func _on_fatal_recall_finished(_arrow: ArrowEntity) -> void:
	_show_game_over_popup()

func _update_hearts_ui() -> void:
	var children := hearts_box.get_children()
	for i in range(children.size()):
		var rect := children[i] as TextureRect
		if rect:
			rect.texture = _tex_heart_on if i < _lives else _tex_heart_off

func _show_win_popup() -> void:
	var stars := clampi(_lives, 1, 3)
	var lvl := GameData.get_current_level()
	GameData.record_win(int(lvl["id"]), stars)

	next_level_btn.visible = GameData.current_level_index < GameData.levels.size() - 1
	win_overlay.visible = true
	AudioManager.play_win()

	var star_nodes := win_stars_box.get_children()
	for i in range(star_nodes.size()):
		var st := star_nodes[i] as TextureRect
		if st:
			st.texture = _tex_star_on if i < stars else _tex_star_off
			st.scale = Vector2.ONE
			if i < stars:
				st.pivot_offset = st.custom_minimum_size * 0.5
				st.scale = Vector2(0.1, 0.1)
				var tw := create_tween()
				tw.tween_interval(0.15 * float(i))
				tw.tween_callback(func(): AudioManager.play_star_pop(i))
				tw.tween_property(st, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _show_game_over_popup() -> void:
	game_over_overlay.visible = true
	AudioManager.play_game_over()

func _on_restart_pressed() -> void:
	AudioManager.play_click()
	_load_current_level()

func _on_home_pressed() -> void:
	AudioManager.play_click()
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_levels_pressed() -> void:
	AudioManager.play_click()
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")

func _on_next_level_pressed() -> void:
	AudioManager.play_click()
	if GameData.current_level_index < GameData.levels.size() - 1:
		GameData.current_level_index += 1
		_load_current_level()
