extends Node2D

var main = preload("res://Scenes/world.tscn")

func _on_play_pressed() -> void:
	await get_tree().process_frame
	get_tree().change_scene_to_packed(main)
