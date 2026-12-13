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
				{ "cells": [Vector2i(3, 1), Vector2i(3, 0)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(0, 1), Vector2i(0, 0)], "dir": Vector2i(0, -1), "color": PALETTE[3] },
				{ "cells": [Vector2i(1, 0), Vector2i(2, 0)], "dir": Vector2i(1, 0), "color": PALETTE[2] },
				{ "cells": [Vector2i(2, 1), Vector2i(1, 1), Vector2i(1, 2)], "dir": Vector2i(0, 1), "color": PALETTE[0] },
				{ "cells": [Vector2i(0, 2), Vector2i(0, 3), Vector2i(1, 3)], "dir": Vector2i(1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(3, 3), Vector2i(3, 2), Vector2i(2, 2), Vector2i(2, 3)], "dir": Vector2i(0, 1), "color": PALETTE[5] },
			]
		},
		{
			"id": 2,
			"name": "Belokan",
			"grid_size": Vector2i(5, 5),
			"arrows": [
				{ "cells": [Vector2i(1, 4), Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4)], "dir": Vector2i(1, 0), "color": PALETTE[5] },
				{ "cells": [Vector2i(0, 4), Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3)], "dir": Vector2i(1, 0), "color": PALETTE[1] },
				{ "cells": [Vector2i(0, 2), Vector2i(0, 1), Vector2i(0, 0), Vector2i(1, 0)], "dir": Vector2i(1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(4, 2), Vector2i(3, 2), Vector2i(3, 3), Vector2i(4, 3)], "dir": Vector2i(1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(3, 0), Vector2i(4, 0), Vector2i(4, 1)], "dir": Vector2i(0, 1), "color": PALETTE[1] },
				{ "cells": [Vector2i(2, 0), Vector2i(2, 1), Vector2i(3, 1)], "dir": Vector2i(1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 2)], "dir": Vector2i(1, 0), "color": PALETTE[2] },
			]
		},
		{
			"id": 3,
			"name": "Lingkaran",
			"grid_size": Vector2i(6, 6),
			"arrows": [
				{ "cells": [Vector2i(0, 0), Vector2i(0, 1)], "dir": Vector2i(0, 1), "color": PALETTE[3] },
				{ "cells": [Vector2i(5, 5), Vector2i(4, 5)], "dir": Vector2i(-1, 0), "color": PALETTE[2] },
				{ "cells": [Vector2i(0, 3), Vector2i(0, 2), Vector2i(1, 2), Vector2i(1, 1), Vector2i(1, 0)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(5, 1), Vector2i(5, 0), Vector2i(4, 0), Vector2i(3, 0), Vector2i(2, 0)], "dir": Vector2i(-1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(0, 5), Vector2i(0, 4), Vector2i(1, 4), Vector2i(1, 3)], "dir": Vector2i(0, -1), "color": PALETTE[2] },
				{ "cells": [Vector2i(1, 5), Vector2i(2, 5), Vector2i(3, 5), Vector2i(3, 4), Vector2i(2, 4)], "dir": Vector2i(-1, 0), "color": PALETTE[1] },
				{ "cells": [Vector2i(5, 4), Vector2i(4, 4), Vector2i(4, 3), Vector2i(5, 3)], "dir": Vector2i(1, 0), "color": PALETTE[5] },
				{ "cells": [Vector2i(5, 2), Vector2i(4, 2), Vector2i(4, 1)], "dir": Vector2i(0, -1), "color": PALETTE[3] },
				{ "cells": [Vector2i(2, 1), Vector2i(3, 1)], "dir": Vector2i(1, 0), "color": PALETTE[2] },
				{ "cells": [Vector2i(2, 3), Vector2i(3, 3), Vector2i(3, 2), Vector2i(2, 2)], "dir": Vector2i(-1, 0), "color": PALETTE[0] },
			]
		},
		{
			"id": 4,
			"name": "Simpang",
			"grid_size": Vector2i(7, 7),
			"arrows": [
				{ "cells": [Vector2i(6, 2), Vector2i(6, 3), Vector2i(6, 4), Vector2i(6, 5), Vector2i(6, 6), Vector2i(5, 6)], "dir": Vector2i(-1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(5, 1), Vector2i(6, 1), Vector2i(6, 0)], "dir": Vector2i(0, -1), "color": PALETTE[4] },
				{ "cells": [Vector2i(2, 0), Vector2i(3, 0), Vector2i(3, 1), Vector2i(4, 1), Vector2i(4, 0), Vector2i(5, 0)], "dir": Vector2i(1, 0), "color": PALETTE[5] },
				{ "cells": [Vector2i(3, 6), Vector2i(2, 6), Vector2i(1, 6), Vector2i(0, 6)], "dir": Vector2i(-1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(0, 3), Vector2i(0, 4), Vector2i(0, 5)], "dir": Vector2i(0, 1), "color": PALETTE[4] },
				{ "cells": [Vector2i(2, 4), Vector2i(3, 4), Vector2i(3, 5), Vector2i(2, 5), Vector2i(1, 5)], "dir": Vector2i(-1, 0), "color": PALETTE[1] },
				{ "cells": [Vector2i(2, 3), Vector2i(1, 3), Vector2i(1, 4)], "dir": Vector2i(0, 1), "color": PALETTE[2] },
				{ "cells": [Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2)], "dir": Vector2i(1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(3, 3), Vector2i(4, 3), Vector2i(4, 2), Vector2i(5, 2), Vector2i(5, 3)], "dir": Vector2i(0, 1), "color": PALETTE[0] },
				{ "cells": [Vector2i(0, 1), Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1)], "dir": Vector2i(1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(4, 6), Vector2i(4, 5), Vector2i(5, 5), Vector2i(5, 4), Vector2i(4, 4)], "dir": Vector2i(-1, 0), "color": PALETTE[2] },
			]
		},
		{
			"id": 5,
			"name": "Labirin",
			"grid_size": Vector2i(8, 8),
			"arrows": [
				{ "cells": [Vector2i(0, 7), Vector2i(1, 7), Vector2i(2, 7), Vector2i(3, 7), Vector2i(4, 7)], "dir": Vector2i(1, 0), "color": PALETTE[5] },
				{ "cells": [Vector2i(7, 0), Vector2i(7, 1), Vector2i(7, 2), Vector2i(7, 3), Vector2i(7, 4)], "dir": Vector2i(0, 1), "color": PALETTE[2] },
				{ "cells": [Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7)], "dir": Vector2i(1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(7, 5), Vector2i(7, 6), Vector2i(6, 6)], "dir": Vector2i(-1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(6, 0), Vector2i(6, 1), Vector2i(6, 2), Vector2i(6, 3)], "dir": Vector2i(0, 1), "color": PALETTE[1] },
				{ "cells": [Vector2i(6, 4), Vector2i(6, 5), Vector2i(5, 5), Vector2i(5, 6), Vector2i(4, 6)], "dir": Vector2i(-1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0)], "dir": Vector2i(1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(2, 1), Vector2i(1, 1), Vector2i(0, 1), Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)], "dir": Vector2i(1, 0), "color": PALETTE[2] },
				{ "cells": [Vector2i(0, 2), Vector2i(0, 3), Vector2i(0, 4)], "dir": Vector2i(0, 1), "color": PALETTE[5] },
				{ "cells": [Vector2i(4, 5), Vector2i(3, 5), Vector2i(3, 6), Vector2i(2, 6), Vector2i(1, 6)], "dir": Vector2i(-1, 0), "color": PALETTE[1] },
				{ "cells": [Vector2i(1, 5), Vector2i(0, 5), Vector2i(0, 6)], "dir": Vector2i(0, 1), "color": PALETTE[4] },
				{ "cells": [Vector2i(1, 3), Vector2i(1, 4), Vector2i(2, 4), Vector2i(2, 5)], "dir": Vector2i(0, 1), "color": PALETTE[3] },
				{ "cells": [Vector2i(1, 2), Vector2i(2, 2), Vector2i(2, 3)], "dir": Vector2i(0, 1), "color": PALETTE[0] },
				{ "cells": [Vector2i(3, 3), Vector2i(3, 2), Vector2i(3, 1)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(5, 4), Vector2i(4, 4), Vector2i(3, 4)], "dir": Vector2i(-1, 0), "color": PALETTE[2] },
				{ "cells": [Vector2i(5, 2), Vector2i(5, 1), Vector2i(4, 1)], "dir": Vector2i(-1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(5, 3), Vector2i(4, 3), Vector2i(4, 2)], "dir": Vector2i(0, -1), "color": PALETTE[5] },
			]
		},
		{
			"id": 6,
			"name": "Anyaman",
			"grid_size": Vector2i(9, 9),
			"arrows": [
				{ "cells": [Vector2i(0, 5), Vector2i(0, 4), Vector2i(0, 3), Vector2i(0, 2), Vector2i(0, 1), Vector2i(0, 0)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(8, 8), Vector2i(8, 7), Vector2i(8, 6), Vector2i(8, 5)], "dir": Vector2i(0, -1), "color": PALETTE[2] },
				{ "cells": [Vector2i(4, 0), Vector2i(3, 0), Vector2i(2, 0), Vector2i(1, 0)], "dir": Vector2i(-1, 0), "color": PALETTE[2] },
				{ "cells": [Vector2i(1, 8), Vector2i(0, 8), Vector2i(0, 7), Vector2i(0, 6)], "dir": Vector2i(0, -1), "color": PALETTE[2] },
				{ "cells": [Vector2i(8, 4), Vector2i(8, 3), Vector2i(8, 2), Vector2i(8, 1), Vector2i(8, 0), Vector2i(7, 0)], "dir": Vector2i(-1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(6, 1), Vector2i(6, 0), Vector2i(5, 0)], "dir": Vector2i(-1, 0), "color": PALETTE[5] },
				{ "cells": [Vector2i(6, 2), Vector2i(7, 2), Vector2i(7, 1)], "dir": Vector2i(0, -1), "color": PALETTE[4] },
				{ "cells": [Vector2i(7, 6), Vector2i(7, 5), Vector2i(7, 4), Vector2i(7, 3)], "dir": Vector2i(0, -1), "color": PALETTE[5] },
				{ "cells": [Vector2i(6, 6), Vector2i(6, 7), Vector2i(6, 8), Vector2i(7, 8), Vector2i(7, 7)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(5, 8), Vector2i(4, 8), Vector2i(3, 8), Vector2i(2, 8)], "dir": Vector2i(-1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(6, 5), Vector2i(6, 4), Vector2i(6, 3), Vector2i(5, 3), Vector2i(5, 4), Vector2i(5, 5)], "dir": Vector2i(0, 1), "color": PALETTE[2] },
				{ "cells": [Vector2i(1, 4), Vector2i(1, 3), Vector2i(1, 2), Vector2i(1, 1)], "dir": Vector2i(0, -1), "color": PALETTE[3] },
				{ "cells": [Vector2i(4, 1), Vector2i(5, 1), Vector2i(5, 2)], "dir": Vector2i(0, 1), "color": PALETTE[3] },
				{ "cells": [Vector2i(4, 2), Vector2i(4, 3), Vector2i(4, 4), Vector2i(4, 5), Vector2i(4, 6), Vector2i(5, 6)], "dir": Vector2i(1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(3, 7), Vector2i(4, 7), Vector2i(5, 7)], "dir": Vector2i(1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(1, 7), Vector2i(2, 7), Vector2i(2, 6), Vector2i(3, 6)], "dir": Vector2i(1, 0), "color": PALETTE[5] },
				{ "cells": [Vector2i(1, 6), Vector2i(1, 5), Vector2i(2, 5)], "dir": Vector2i(1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(3, 5), Vector2i(3, 4), Vector2i(2, 4), Vector2i(2, 3)], "dir": Vector2i(0, -1), "color": PALETTE[4] },
				{ "cells": [Vector2i(3, 3), Vector2i(3, 2), Vector2i(2, 2), Vector2i(2, 1), Vector2i(3, 1)], "dir": Vector2i(1, 0), "color": PALETTE[1] },
			]
		},
		{
			"id": 7,
			"name": "Rantai",
			"grid_size": Vector2i(10, 10),
			"arrows": [
				{ "cells": [Vector2i(4, 0), Vector2i(3, 0), Vector2i(2, 0), Vector2i(1, 0), Vector2i(0, 0)], "dir": Vector2i(-1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(9, 0), Vector2i(9, 1), Vector2i(9, 2), Vector2i(9, 3), Vector2i(9, 4)], "dir": Vector2i(0, 1), "color": PALETTE[5] },
				{ "cells": [Vector2i(8, 0), Vector2i(7, 0), Vector2i(6, 0), Vector2i(5, 0)], "dir": Vector2i(-1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(9, 5), Vector2i(9, 6), Vector2i(9, 7), Vector2i(9, 8)], "dir": Vector2i(0, 1), "color": PALETTE[0] },
				{ "cells": [Vector2i(9, 9), Vector2i(8, 9), Vector2i(8, 8), Vector2i(8, 7)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(0, 9), Vector2i(1, 9), Vector2i(2, 9), Vector2i(3, 9), Vector2i(4, 9), Vector2i(5, 9)], "dir": Vector2i(1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(7, 9), Vector2i(6, 9), Vector2i(6, 8), Vector2i(7, 8), Vector2i(7, 7), Vector2i(6, 7)], "dir": Vector2i(-1, 0), "color": PALETTE[2] },
				{ "cells": [Vector2i(8, 6), Vector2i(8, 5), Vector2i(8, 4), Vector2i(8, 3), Vector2i(8, 2), Vector2i(8, 1)], "dir": Vector2i(0, -1), "color": PALETTE[4] },
				{ "cells": [Vector2i(7, 6), Vector2i(6, 6), Vector2i(6, 5), Vector2i(7, 5)], "dir": Vector2i(1, 0), "color": PALETTE[5] },
				{ "cells": [Vector2i(0, 5), Vector2i(0, 4), Vector2i(0, 3), Vector2i(0, 2), Vector2i(0, 1)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(1, 8), Vector2i(2, 8), Vector2i(3, 8), Vector2i(4, 8), Vector2i(5, 8)], "dir": Vector2i(1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(0, 8), Vector2i(0, 7), Vector2i(0, 6), Vector2i(1, 6)], "dir": Vector2i(1, 0), "color": PALETTE[5] },
				{ "cells": [Vector2i(1, 7), Vector2i(2, 7), Vector2i(2, 6), Vector2i(3, 6)], "dir": Vector2i(1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(3, 7), Vector2i(4, 7), Vector2i(5, 7), Vector2i(5, 6), Vector2i(4, 6), Vector2i(4, 5)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(7, 4), Vector2i(6, 4), Vector2i(5, 4), Vector2i(5, 5)], "dir": Vector2i(0, 1), "color": PALETTE[2] },
				{ "cells": [Vector2i(5, 3), Vector2i(4, 3), Vector2i(4, 4), Vector2i(3, 4), Vector2i(3, 5), Vector2i(2, 5), Vector2i(1, 5)], "dir": Vector2i(-1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(2, 4), Vector2i(1, 4), Vector2i(1, 3), Vector2i(2, 3)], "dir": Vector2i(1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(2, 1), Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2), Vector2i(3, 3)], "dir": Vector2i(0, 1), "color": PALETTE[2] },
				{ "cells": [Vector2i(3, 1), Vector2i(4, 1), Vector2i(4, 2), Vector2i(5, 2), Vector2i(5, 1), Vector2i(6, 1)], "dir": Vector2i(1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(6, 2), Vector2i(6, 3), Vector2i(7, 3), Vector2i(7, 2), Vector2i(7, 1)], "dir": Vector2i(0, -1), "color": PALETTE[3] },
			]
		},
		{
			"id": 8,
			"name": "Master",
			"grid_size": Vector2i(11, 11),
			"arrows": [
				{ "cells": [Vector2i(10, 6), Vector2i(10, 7), Vector2i(10, 8), Vector2i(10, 9), Vector2i(10, 10)], "dir": Vector2i(0, 1), "color": PALETTE[4] },
				{ "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0)], "dir": Vector2i(1, 0), "color": PALETTE[5] },
				{ "cells": [Vector2i(0, 10), Vector2i(1, 10), Vector2i(2, 10), Vector2i(3, 10)], "dir": Vector2i(1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(6, 10), Vector2i(7, 10), Vector2i(8, 10), Vector2i(9, 10)], "dir": Vector2i(1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(0, 9), Vector2i(0, 8), Vector2i(0, 7), Vector2i(0, 6), Vector2i(0, 5)], "dir": Vector2i(0, -1), "color": PALETTE[1] },
				{ "cells": [Vector2i(8, 6), Vector2i(9, 6), Vector2i(9, 7), Vector2i(9, 8), Vector2i(9, 9)], "dir": Vector2i(0, 1), "color": PALETTE[1] },
				{ "cells": [Vector2i(5, 0), Vector2i(6, 0), Vector2i(7, 0)], "dir": Vector2i(1, 0), "color": PALETTE[2] },
				{ "cells": [Vector2i(0, 4), Vector2i(0, 3), Vector2i(0, 2), Vector2i(0, 1)], "dir": Vector2i(0, -1), "color": PALETTE[2] },
				{ "cells": [Vector2i(6, 9), Vector2i(7, 9), Vector2i(8, 9), Vector2i(8, 8), Vector2i(8, 7)], "dir": Vector2i(0, -1), "color": PALETTE[4] },
				{ "cells": [Vector2i(4, 10), Vector2i(5, 10), Vector2i(5, 9), Vector2i(4, 9)], "dir": Vector2i(-1, 0), "color": PALETTE[2] },
				{ "cells": [Vector2i(3, 9), Vector2i(2, 9), Vector2i(1, 9), Vector2i(1, 8)], "dir": Vector2i(0, -1), "color": PALETTE[5] },
				{ "cells": [Vector2i(10, 2), Vector2i(10, 3), Vector2i(10, 4), Vector2i(10, 5)], "dir": Vector2i(0, 1), "color": PALETTE[2] },
				{ "cells": [Vector2i(6, 6), Vector2i(7, 6), Vector2i(7, 7), Vector2i(7, 8)], "dir": Vector2i(0, 1), "color": PALETTE[5] },
				{ "cells": [Vector2i(6, 8), Vector2i(6, 7), Vector2i(5, 7)], "dir": Vector2i(-1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(5, 8), Vector2i(4, 8), Vector2i(4, 7), Vector2i(3, 7), Vector2i(3, 8)], "dir": Vector2i(0, 1), "color": PALETTE[1] },
				{ "cells": [Vector2i(2, 8), Vector2i(2, 7), Vector2i(1, 7)], "dir": Vector2i(-1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(9, 1), Vector2i(8, 1), Vector2i(8, 0), Vector2i(9, 0), Vector2i(10, 0), Vector2i(10, 1)], "dir": Vector2i(0, 1), "color": PALETTE[1] },
				{ "cells": [Vector2i(3, 1), Vector2i(2, 1), Vector2i(1, 1)], "dir": Vector2i(-1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(7, 4), Vector2i(6, 4), Vector2i(6, 5), Vector2i(7, 5), Vector2i(8, 5), Vector2i(9, 5)], "dir": Vector2i(1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(8, 4), Vector2i(9, 4), Vector2i(9, 3), Vector2i(9, 2), Vector2i(8, 2)], "dir": Vector2i(-1, 0), "color": PALETTE[5] },
				{ "cells": [Vector2i(6, 3), Vector2i(7, 3), Vector2i(8, 3)], "dir": Vector2i(1, 0), "color": PALETTE[4] },
				{ "cells": [Vector2i(1, 6), Vector2i(2, 6), Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6)], "dir": Vector2i(1, 0), "color": PALETTE[0] },
				{ "cells": [Vector2i(7, 1), Vector2i(7, 2), Vector2i(6, 2), Vector2i(6, 1)], "dir": Vector2i(0, -1), "color": PALETTE[0] },
				{ "cells": [Vector2i(5, 2), Vector2i(5, 1), Vector2i(4, 1)], "dir": Vector2i(-1, 0), "color": PALETTE[1] },
				{ "cells": [Vector2i(5, 5), Vector2i(5, 4), Vector2i(5, 3)], "dir": Vector2i(0, -1), "color": PALETTE[3] },
				{ "cells": [Vector2i(4, 2), Vector2i(3, 2), Vector2i(2, 2), Vector2i(1, 2)], "dir": Vector2i(-1, 0), "color": PALETTE[3] },
				{ "cells": [Vector2i(1, 5), Vector2i(2, 5), Vector2i(3, 5), Vector2i(4, 5), Vector2i(4, 4), Vector2i(4, 3)], "dir": Vector2i(0, -1), "color": PALETTE[2] },
				{ "cells": [Vector2i(3, 4), Vector2i(3, 3), Vector2i(2, 3), Vector2i(2, 4), Vector2i(1, 4), Vector2i(1, 3)], "dir": Vector2i(0, -1), "color": PALETTE[4] },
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
