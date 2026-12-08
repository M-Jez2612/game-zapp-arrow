extends Node

const SAVE_PATH := "user://save_data.json"

var current_level_index: int = 0
var unlocked_level: int = 1
var level_stars: Dictionary = {} # { "1": 3, "2": 2, ... }

var sound_enabled: bool = true
var music_enabled: bool = true
var vibrate_enabled: bool = true

# Each level has:
# - id: int (1-based)
# - name: String
# - grid_size: Vector2i
# - arrows: Array of Dictionaries { "cells": Array[Vector2i], "dir": Vector2i, "color": Color }
var levels: Array = []

const PALETTE: Array[Color] = [
	Color(1.0, 1.0, 1.0, 1.0),       # Natural Pink
	Color(0.65, 0.92, 1.0, 1.0),     # Sky Tint
	Color(0.72, 1.0, 0.72, 1.0),     # Mint Tint
	Color(1.0, 0.93, 0.58, 1.0),     # Lemon Tint
	Color(0.84, 0.76, 1.0, 1.0),     # Lavender Tint
	Color(1.0, 0.80, 0.62, 1.0),     # Peach Tint
]

func _ready() -> void:
	_init_levels()
	load_save()

func _init_levels() -> void:
	levels = [
		{
			"id": 1,
			"name": "Pemula",
			"grid_size": Vector2i(4, 4),
			"arrows": [
				{ "cells": [Vector2i(1, 1), Vector2i(2, 1)], "dir": Vector2i(1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(2, 3), Vector2i(2, 2)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(1, 3), Vector2i(1, 2)], "dir": Vector2i(0, -1), "color": PALETTE[2] },
			]
		},
		{
			"id": 2,
			"name": "Belokan",
			"grid_size": Vector2i(4, 4),
			"arrows": [
				{ "cells": [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)], "dir": Vector2i(1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(2, 3), Vector2i(2, 2)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(0, 3), Vector2i(1, 3), Vector2i(1, 2)], "dir": Vector2i(0, -1), "color": PALETTE[3] },
				{ "cells": [Vector2i(3, 0), Vector2i(2, 0)], "dir": Vector2i(-1, 0), "color": PALETTE[2] },
			]
		},
		{
			"id": 3,
			"name": "Lingkaran",
			"grid_size": Vector2i(5, 5),
			"arrows": [
				{ "cells": [Vector2i(0, 0), Vector2i(1, 0)], "dir": Vector2i(1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(0, 4), Vector2i(0, 3), Vector2i(0, 2)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(1, 4), Vector2i(1, 3)], "dir": Vector2i(0, -1), "color": PALETTE[2] },
				{ "cells": [Vector2i(3, 4), Vector2i(2, 4)], "dir": Vector2i(-1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(3, 2), Vector2i(3, 3)], "dir": Vector2i(0, 1), "color": PALETTE[4] },
			]
		},
		{
			"id": 4,
			"name": "Simpang",
			"grid_size": Vector2i(5, 5),
			"arrows": [
				{ "cells": [Vector2i(0, 2), Vector2i(0, 1), Vector2i(0, 0)], "dir": Vector2i(0, -1), "color": PALETTE[0] },
				{ "cells": [Vector2i(4, 0), Vector2i(3, 0)], "dir": Vector2i(-1, 0), "color": PALETTE[1] },
				{ "cells": [Vector2i(4, 1), Vector2i(4, 2), Vector2i(3, 2), Vector2i(3, 1)], "dir": Vector2i(0, -1), "color": PALETTE[2] },
				{ "cells": [Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4), Vector2i(4, 3)], "dir": Vector2i(0, -1), "color": PALETTE[3] },
				{ "cells": [Vector2i(2, 2), Vector2i(2, 3), Vector2i(3, 3)], "dir": Vector2i(1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(1, 4), Vector2i(0, 4), Vector2i(0, 3), Vector2i(1, 3)], "dir": Vector2i(1, 0), "color": PALETTE[5] },
			]
		},
		{
			"id": 5,
			"name": "Labirin",
			"grid_size": Vector2i(5, 5),
			"arrows": [
				{ "cells": [Vector2i(2, 0), Vector2i(1, 0), Vector2i(0, 0)], "dir": Vector2i(-1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(4, 1), Vector2i(4, 0), Vector2i(3, 0)], "dir": Vector2i(-1, 0), "color": PALETTE[1] },
				{ "cells": [Vector2i(2, 2), Vector2i(2, 1), Vector2i(3, 1)], "dir": Vector2i(1, 0), "color": PALETTE[2] },
				{ "cells": [Vector2i(0, 2), Vector2i(0, 1), Vector2i(1, 1)], "dir": Vector2i(1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(0, 3), Vector2i(1, 3), Vector2i(1, 2)], "dir": Vector2i(0, -1), "color": PALETTE[4] },
				{ "cells": [Vector2i(4, 4), Vector2i(4, 3), Vector2i(4, 2), Vector2i(3, 2)], "dir": Vector2i(-1, 0), "color": PALETTE[5] },
				{ "cells": [Vector2i(2, 3), Vector2i(3, 3)], "dir": Vector2i(1, 0), "color": PALETTE[0] },
			]
		},
		{
			"id": 6,
			"name": "Anyaman",
			"grid_size": Vector2i(6, 6),
			"arrows": [
				{ "cells": [Vector2i(2, 4), Vector2i(2, 5)], "dir": Vector2i(0, 1), "color": PALETTE[0] },
				{ "cells": [Vector2i(3, 1), Vector2i(2, 1), Vector2i(2, 0)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(5, 1), Vector2i(5, 0), Vector2i(4, 0), Vector2i(3, 0)], "dir": Vector2i(-1, 0), "color": PALETTE[2] },
				{ "cells": [Vector2i(5, 3), Vector2i(5, 2)], "dir": Vector2i(0, -1), "color": PALETTE[3] },
				{ "cells": [Vector2i(4, 2), Vector2i(3, 2), Vector2i(2, 2), Vector2i(2, 3)], "dir": Vector2i(0, 1), "color": PALETTE[4] },
				{ "cells": [Vector2i(4, 5), Vector2i(3, 5), Vector2i(3, 4), Vector2i(3, 3)], "dir": Vector2i(0, -1), "color": PALETTE[5] },
				{ "cells": [Vector2i(4, 3), Vector2i(4, 4)], "dir": Vector2i(0, 1), "color": PALETTE[0] },
				{ "cells": [Vector2i(1, 2), Vector2i(0, 2), Vector2i(0, 3), Vector2i(1, 3)], "dir": Vector2i(1, 0), "color": PALETTE[1] },
			]
		},
		{
			"id": 7,
			"name": "Rantai",
			"grid_size": Vector2i(6, 6),
			"arrows": [
				{ "cells": [Vector2i(1, 5), Vector2i(0, 5)], "dir": Vector2i(-1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(0, 3), Vector2i(0, 4)], "dir": Vector2i(0, 1), "color": PALETTE[1] },
				{ "cells": [Vector2i(4, 1), Vector2i(5, 1), Vector2i(5, 0)], "dir": Vector2i(0, -1), "color": PALETTE[2] },
				{ "cells": [Vector2i(1, 1), Vector2i(0, 1), Vector2i(0, 2)], "dir": Vector2i(0, 1), "color": PALETTE[3] },
				{ "cells": [Vector2i(2, 3), Vector2i(2, 2), Vector2i(1, 2)], "dir": Vector2i(-1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(4, 0), Vector2i(3, 0), Vector2i(3, 1), Vector2i(2, 1)], "dir": Vector2i(-1, 0), "color": PALETTE[5] },
				{ "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)], "dir": Vector2i(1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(3, 5), Vector2i(2, 5), Vector2i(2, 4)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(4, 2), Vector2i(3, 2), Vector2i(3, 3)], "dir": Vector2i(0, 1), "color": PALETTE[2] },
			]
		},
		{
			"id": 8,
			"name": "Master",
			"grid_size": Vector2i(6, 6),
			"arrows": [
				{ "cells": [Vector2i(4, 3), Vector2i(4, 2), Vector2i(4, 1), Vector2i(5, 1)], "dir": Vector2i(1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0)], "dir": Vector2i(1, 0), "color": PALETTE[1] },
				{ "cells": [Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2), Vector2i(3, 1)], "dir": Vector2i(0, -1), "color": PALETTE[2] },
				{ "cells": [Vector2i(5, 4), Vector2i(5, 3)], "dir": Vector2i(0, -1), "color": PALETTE[3] },
				{ "cells": [Vector2i(2, 4), Vector2i(2, 3), Vector2i(3, 3)], "dir": Vector2i(1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(4, 4), Vector2i(4, 5), Vector2i(3, 5), Vector2i(3, 4)], "dir": Vector2i(0, -1), "color": PALETTE[5] },
				{ "cells": [Vector2i(0, 5), Vector2i(0, 4), Vector2i(1, 4)], "dir": Vector2i(1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(2, 5), Vector2i(1, 5)], "dir": Vector2i(-1, 0), "color": PALETTE[1] },
				{ "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1)], "dir": Vector2i(0, 1), "color": PALETTE[2] },
				{ "cells": [Vector2i(0, 2), Vector2i(0, 1)], "dir": Vector2i(0, -1), "color": PALETTE[3] },
			]
		},
	]

func get_current_level() -> Dictionary:
	var idx := clampi(current_level_index, 0, levels.size() - 1)
	return levels[idx]

func record_win(level_id: int, stars: int) -> void:
	var key := str(level_id)
	var prev: int = int(level_stars.get(key, 0))
	if stars > prev:
		level_stars[key] = stars
	if level_id >= unlocked_level and level_id < levels.size():
		unlocked_level = level_id + 1
	save_game()

func get_stars(level_id: int) -> int:
	return int(level_stars.get(str(level_id), 0))

func save_game() -> void:
	var data := {
		"unlocked_level": unlocked_level,
		"level_stars": level_stars,
		"sound_enabled": sound_enabled,
		"music_enabled": music_enabled,
		"vibrate_enabled": vibrate_enabled,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		unlocked_level = int(parsed.get("unlocked_level", 1))
		var stars_dict = parsed.get("level_stars", {})
		if typeof(stars_dict) == TYPE_DICTIONARY:
			level_stars = stars_dict
		sound_enabled = bool(parsed.get("sound_enabled", true))
		music_enabled = bool(parsed.get("music_enabled", true))
		vibrate_enabled = bool(parsed.get("vibrate_enabled", true))
