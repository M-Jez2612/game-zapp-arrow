extends Control

@onready var settings_overlay: ColorRect = $SettingsOverlay
@onready var sound_toggle: TextureButton = $SettingsOverlay/Panel/VBox/SoundRow/SoundToggle
@onready var music_toggle: TextureButton = $SettingsOverlay/Panel/VBox/MusicRow/MusicToggle
@onready var vibrate_toggle: TextureButton = $SettingsOverlay/Panel/VBox/VibrateRow/VibrateToggle

var _tex_on: Texture2D = preload("res://asset/sprites/toggle_on.png")
var _tex_off: Texture2D = preload("res://asset/sprites/toggle_off.png")

func _ready() -> void:
	settings_overlay.visible = false
	_refresh_toggles()

func _refresh_toggles() -> void:
	sound_toggle.texture_normal = _tex_on if GameData.sound_enabled else _tex_off
	music_toggle.texture_normal = _tex_on if GameData.music_enabled else _tex_off
	vibrate_toggle.texture_normal = _tex_on if GameData.vibrate_enabled else _tex_off

func _on_play_pressed() -> void:
	AudioManager.play_click()
	GameData.current_level_index = clampi(GameData.unlocked_level - 1, 0, GameData.levels.size() - 1)
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_levels_pressed() -> void:
	AudioManager.play_click()
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")

func _on_settings_pressed() -> void:
	AudioManager.play_click()
	_refresh_toggles()
	settings_overlay.visible = true

func _on_close_settings_pressed() -> void:
	AudioManager.play_click()
	settings_overlay.visible = false

func _on_sound_toggle_pressed() -> void:
	GameData.sound_enabled = not GameData.sound_enabled
	GameData.save_game()
	AudioManager.play_click()
	_refresh_toggles()

func _on_music_toggle_pressed() -> void:
	GameData.music_enabled = not GameData.music_enabled
	GameData.save_game()
	AudioManager.update_music_state()
	AudioManager.play_click()
	_refresh_toggles()

func _on_vibrate_toggle_pressed() -> void:
	GameData.vibrate_enabled = not GameData.vibrate_enabled
	GameData.save_game()
	AudioManager.play_click()
	_refresh_toggles()
