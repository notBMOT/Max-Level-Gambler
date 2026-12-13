extends Node2D

var end_pos : Vector2

func launch(from: Vector2, to: Vector2, end_pos: Vector2, arc_height := 75.0, duration := 0.85) -> void:
	global_position = from
	var tween := create_tween()
	tween.tween_method(
		func(t: float):
			var pos := from.lerp(to, t)
			pos.y -= 4.0 * arc_height * t * (1.0 - t)
			global_position = pos,
		0.0, 1.0, duration
	)
	tween.tween_callback(_on_land.bind(end_pos))

func _on_land(position:Vector2) -> void:
	$AnimationPlayer.play("RESET")
	var pos_tween = create_tween()
	pos_tween.tween_property(self, "global_position", position, 0.8)
	await pos_tween.finished
	Global.player_coins += Global.looting
	queue_free()
