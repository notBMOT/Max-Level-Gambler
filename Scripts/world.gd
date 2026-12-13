extends Node2D

@export var camera : Camera2D
@export var player : CharacterBody2D
@export var room_center_pos : Marker2D
@onready var room = preload("res://Scenes/room.tscn")

func _ready() -> void:
	player.go_to_new_room.connect(_on_new_room)
	
func _on_new_room():
	var new_room = room.instantiate()
	add_child(new_room)
	new_room.player = player
	new_room.room_center = room_center_pos
	move_child(new_room, player.get_index() - 1)
	new_room.global_position = room_center_pos.global_position + Vector2(400,0)
	new_room.scale = Vector2(0.5,0.5)
	var pos_tween := create_tween()
	pos_tween.tween_property(new_room, "global_position", Vector2(296, 168), 0.85)
	await pos_tween.finished
	player.state = player.State.RELEASED
	var scale_tween := create_tween()
	scale_tween.tween_property(new_room, "scale", Vector2(1, 1), 0.5)
