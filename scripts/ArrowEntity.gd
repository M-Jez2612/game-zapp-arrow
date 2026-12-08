extends Node2D
class_name ArrowEntity

signal exit_finished(arrow: ArrowEntity)
signal recall_finished(arrow: ArrowEntity)

var arrow_id: int = 0
var cells: Array[Vector2i] = [] # Tail -> Head
var dir: Vector2i = Vector2i.RIGHT
var base_color: Color = Color.WHITE
var cell_size: float = 72.0

var is_blocked_red: bool = false
var is_busy: bool = false
var is_removed: bool = false

var _tex_head: Texture2D = preload("res://asset/sprites/arrow_head.png")
var _tex_body: Texture2D = preload("res://asset/sprites/arrow_body.png")
var _tex_corner: Texture2D = preload("res://asset/sprites/arrow_corner.png")
var _tex_tail: Texture2D = preload("res://asset/sprites/arrow_tail.png")

var _segment_sprites: Array[Sprite2D] = []

func setup(p_id: int, p_cells: Array[Vector2i], p_dir: Vector2i, p_color: Color, p_cell_size: float) -> void:
	arrow_id = p_id
	cells = p_cells.duplicate()
	dir = p_dir
	base_color = p_color
	cell_size = p_cell_size
	_rebuild_sprites()
	_apply_color()

func _cell_center(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.5)) * cell_size

func _rebuild_sprites() -> void:
	for s in _segment_sprites:
		s.queue_free()
	_segment_sprites.clear()

	var count := cells.size()
	for i in range(count):
		var sp := Sprite2D.new()
		sp.position = _cell_center(cells[i])
		var target_scale := cell_size / 256.0
		sp.scale = Vector2(target_scale, target_scale)

		if count == 1:
			sp.texture = _tex_head
			sp.rotation = Vector2(dir).angle()
		elif i == count - 1:
			sp.texture = _tex_head
			sp.rotation = Vector2(dir).angle()
		elif i == 0:
			sp.texture = _tex_tail
			var next_dir := cells[1] - cells[0]
			sp.rotation = Vector2(-next_dir).angle()
		else:
			var d_in := cells[i - 1] - cells[i]
			var d_out := cells[i + 1] - cells[i]
			if d_in.x == -d_out.x and d_in.y == -d_out.y:
				sp.texture = _tex_body
				sp.rotation = 0.0 if d_out.x != 0 else PI * 0.5
			else:
				sp.texture = _tex_corner
				sp.rotation = _corner_rotation(d_in, d_out)

		add_child(sp)
		_segment_sprites.append(sp)

func _corner_rotation(a: Vector2i, b: Vector2i) -> float:
	# arrow_corner.png connects LEFT (-1,0) and DOWN (0,1) at rot = 0
	if _has_pair(a, b, Vector2i(-1, 0), Vector2i(0, 1)):
		return 0.0
	if _has_pair(a, b, Vector2i(0, -1), Vector2i(-1, 0)):
		return PI * 0.5
	if _has_pair(a, b, Vector2i(1, 0), Vector2i(0, -1)):
		return PI
	return -PI * 0.5

func _has_pair(a: Vector2i, b: Vector2i, p1: Vector2i, p2: Vector2i) -> bool:
	return (a == p1 and b == p2) or (a == p2 and b == p1)

func set_blocked_red(blocked: bool) -> void:
	is_blocked_red = blocked
	_apply_color()

func _apply_color() -> void:
	if is_blocked_red:
		modulate = Color(1.0, 0.24, 0.24, 1.0)
	else:
		modulate = base_color

func _build_polyline(extra_cells: int) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	for c in cells:
		pts.append(_cell_center(c))
	var head_c := cells[-1]
	for s in range(1, extra_cells + 1):
		pts.append(_cell_center(head_c + dir * s))
	return pts

func _set_travel_distance(pts: Array[Vector2], dist: float) -> void:
	var count := _segment_sprites.size()
	for i in range(count):
		var seg_d := float(i) * cell_size + dist
		var res := _sample_polyline(pts, seg_d)
		_segment_sprites[i].position = res["pos"]
		if count == 1 or i == count - 1:
			_segment_sprites[i].rotation = res["tangent"].angle()
		elif i == 0:
			_segment_sprites[i].rotation = (-res["tangent"]).angle()
		else:
			var k := clampi(int(round(seg_d / cell_size)), 1, pts.size() - 2)
			var near_vertex := absf(seg_d / cell_size - float(k)) < 0.35
			if near_vertex and pts.size() >= 3:
				var d_in := Vector2i((pts[k - 1] - pts[k]).normalized().round())
				var d_out := Vector2i((pts[k + 1] - pts[k]).normalized().round())
				if d_in != -d_out:
					_segment_sprites[i].texture = _tex_corner
					_segment_sprites[i].rotation = _corner_rotation(d_in, d_out)
				else:
					_segment_sprites[i].texture = _tex_body
					_segment_sprites[i].rotation = res["tangent"].angle()
			else:
				_segment_sprites[i].texture = _tex_body
				_segment_sprites[i].rotation = res["tangent"].angle()

func _sample_polyline(pts: Array[Vector2], d: float) -> Dictionary:
	var max_idx := pts.size() - 1
	if d <= 0.0:
		var t0 := (pts[1] - pts[0]).normalized() if pts.size() > 1 else Vector2(dir)
		return { "pos": pts[0], "tangent": t0 }
	var seg_f := d / cell_size
	var idx := int(floor(seg_f))
	if idx >= max_idx:
		var t_end := (pts[max_idx] - pts[max_idx - 1]).normalized() if max_idx > 0 else Vector2(dir)
		var overflow := (seg_f - float(max_idx)) * cell_size
		return { "pos": pts[max_idx] + t_end * overflow, "tangent": t_end }
	var frac := seg_f - float(idx)
	var pos := pts[idx].lerp(pts[idx + 1], frac)
	var tang := (pts[idx + 1] - pts[idx]).normalized()
	return { "pos": pos, "tangent": tang }

func animate_exit(exit_cells: int) -> void:
	is_busy = true
	is_removed = true
	var pts := _build_polyline(exit_cells + cells.size() + 2)
	var total_dist := float(exit_cells + cells.size() + 1) * cell_size
	var dur := clampf(total_dist / 950.0, 0.22, 0.55)

	var tw := create_tween()
	tw.tween_method(func(val: float): _set_travel_distance(pts, val), 0.0, total_dist, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		is_busy = false
		exit_finished.emit(self)
		queue_free()
	)

func animate_bump_and_recall(free_steps: int) -> void:
	is_busy = true
	var bump_dist := (float(free_steps) + 0.28) * cell_size
	var pts := _build_polyline(free_steps + 2)
	var fwd_dur := clampf(bump_dist / 800.0, 0.09, 0.24)
	var back_dur := clampf(bump_dist / 650.0, 0.12, 0.28)

	var tw := create_tween()
	tw.tween_method(func(val: float): _set_travel_distance(pts, val), 0.0, bump_dist, fwd_dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): AudioManager.play_hit())
	tw.tween_method(func(val: float): _set_travel_distance(pts, val), bump_dist, 0.0, back_dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		_rebuild_sprites()
		is_busy = false
		recall_finished.emit(self)
	)
