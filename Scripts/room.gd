extends Sprite2D

@export var room_style : Array[CompressedTexture2D]
@onready var enemies = [preload("res://Scenes/enemy.tscn"), preload("res://Scenes/enemy2.tscn")]
var player : CharacterBody2D
var mob_count : float
var room_center : Marker2D

func _ready() -> void:
	randomize()
	var random_enemy = enemies.pick_random()
	self.texture = room_style.pick_random()
	for e in 1:
		randomize()
		var mob_inst = random_enemy.instantiate()
		mob_inst.defeated.connect(_on_enemy_killed)
		add_child(mob_inst)
		mob_inst.position = Vector2(randi_range(-72,72), randi_range(-56,56))
		mob_count += 1

func _on_enemy_killed():
	mob_count -= 1
	if mob_count <= 0:
		var ap = player.animation_player
		if ap.is_playing() and ap.current_animation.ends_with("attack"):
			await ap.animation_finished
		print("ok check")
		player.attacking = false
		player.target = null
		player.velocity = Vector2.ZERO
		player.state = player.State.HOLDED
		
		var pos_tween := create_tween()
		pos_tween.tween_property(player, "global_position", room_center.global_position, 0.5)
		await pos_tween.finished
		
		var scale_tween := create_tween()
		scale_tween.tween_property(self, "scale", Vector2(0.5, 0.5), 0.5)
		await scale_tween
		
		var clear_tween := create_tween()
		clear_tween.tween_property(self, "global_position", room_center.global_position + Vector2(-400,0), 0.5)
		player.go_to_new_room.emit()
		
		var free_tween := create_tween()
		await free_tween.tween_interval(1).finished
		if Global.level % 50 == 0:
			$AudioStreamPlayer.play()
		await $AudioStreamPlayer.finished
		queue_free()
