extends CharacterBody2D

var gameover = preload("res://Scenes/gameover.tscn")

@export var camera : Camera2D
@export var animation_player : AnimationPlayer
@export var player_sprite : Sprite2D
@export var nav_agent : NavigationAgent2D
@export var detection_area : Area2D
@export var attack_collision_shape : CollisionShape2D
@export var movement_speed : float = 200
@export var attack_timer : Timer
@export var attack_range : float = 45.0
@export var hearts_ui : Array[Sprite2D]
@export var black_screen : ColorRect

enum State {FIND_ENEMY, FIGHT, HOLDED, RELEASED, GET_HIT, DEATH}
@export var state := State.HOLDED
signal go_to_new_room()
var target
@export var can_attack := true
var attacking := false

func _ready() -> void:
	await get_parent().ready
	go_to_new_room.emit()

func _physics_process(delta: float) -> void:
	match state:
		State.FIND_ENEMY : find_enemy()
		State.FIGHT : fight()
		State.HOLDED : holded()
		State.RELEASED : released()
		State.GET_HIT : take_damage()
	
	if velocity.x > 0:
		player_sprite.flip_h = false
		player_sprite.position.x = -24.0
	elif velocity.x < 0:
		player_sprite.flip_h = true
		player_sprite.position.x = 24.0
	
	if velocity.length() > 0:
		animation_player.play("walk")
	elif state != State.FIGHT and state != State.HOLDED and state != State.RELEASED and state != State.GET_HIT and state != State.DEATH:
		if player_sprite.flip_h:
			player_sprite.position.x = 24
		else:
			player_sprite.position.x = -24
		animation_player.play("idle")

func move_character():
	if nav_agent.is_navigation_finished():
		velocity = Vector2.ZERO
	else:
		var dir = (nav_agent.get_next_path_position() - global_position).normalized()
		velocity = dir * movement_speed
	move_and_slide()
	
func find_enemy():
	if detection_area.get_overlapping_bodies() == null:
		return
	else:
		detect_enemies()
	if target == null:
		return
	nav_agent.target_position = target.global_position
	move_character()
	if global_position.distance_to(target.global_position) <= attack_range:
		state = State.FIGHT

func fight():
	velocity = Vector2.ZERO
	if attacking:
		return
	if not can_attack:
		player_sprite.position.x = 24 if player_sprite.flip_h else -24
		animation_player.play("idle")
		return
	attacking = true
	can_attack = false
	
	var dir = target.global_position - global_position
	var anim := ""
	if abs(dir.x) > abs(dir.y):
		anim = "side_attack"
		player_sprite.flip_h = dir.x < 0
		player_sprite.position.x = -8 if player_sprite.flip_h else 8
	elif dir.y < 0:
		anim = "up_attack"
		player_sprite.position.x = 0
		player_sprite.position.y = -24
	else:
		anim = "down_attack"
		player_sprite.position.x = 0
		player_sprite.position.y = 24

	animation_player.play(anim)
	await animation_player.animation_finished
	player_sprite.position = Vector2(0,0)
	
	attacking = false
	if target == null:
		state = State.FIND_ENEMY
		return
	if global_position.distance_to(target.global_position) > attack_range:
		state = State.FIND_ENEMY

func take_damage():
	if player_sprite.flip_h:
		player_sprite.position.x = 24
	else:
		player_sprite.position.x = -24
	animation_player.play("hurt")
	await animation_player.animation_finished
	update_hearts()
	if Global.player_hearts > 0:
		state = State.FIND_ENEMY
	else:
		if target:
			target.target = null
		animation_player.play("death")
		state = State.DEATH

func update_hearts():
	match Global.player_hearts:
		0: 
			hearts_ui[0].self_modulate = Color()
			hearts_ui[1].self_modulate = Color()
			hearts_ui[2].self_modulate = Color()
		1:
			hearts_ui[0].self_modulate = Color(1.0, 1.0, 1.0, 1.0)
			hearts_ui[1].self_modulate = Color()
			hearts_ui[2].self_modulate = Color()
		2:
			hearts_ui[0].self_modulate = Color(1.0, 1.0, 1.0, 1.0)
			hearts_ui[1].self_modulate = Color(1.0, 1.0, 1.0, 1.0)
			hearts_ui[2].self_modulate = Color()
		3:
			hearts_ui[0].self_modulate = Color(1.0, 1.0, 1.0, 1.0)
			hearts_ui[1].self_modulate = Color(1.0, 1.0, 1.0, 1.0)
			hearts_ui[2].self_modulate = Color(1.0, 1.0, 1.0, 1.0)

func holded():
	player_sprite.position.x = 0
	animation_player.play("holded")

func released():
	player_sprite.position.x = 0
	animation_player.play("falling")

func die():
	print("died at: " + str(Global.level))
	$UI/StatScreen.visible = false
	$UI/Machine.visible = false
	$UI/StatScreenReal.visible = false
	get_tree().call_group("maintheme", "stop")
	$SfxPlayer.stream = preload("res://Sounds/Gambers Jam Right After Death.mp3")
	$SfxPlayer.play()
	var shader = black_screen.material as ShaderMaterial
	var progress_tween = create_tween()
	progress_tween.tween_method(
		func(v): shader.set_shader_parameter("_Progress", v),
		0.0,   # start
		0.10,   # end
		0.90   # duration
	)
	await progress_tween.tween_interval(0.5)
	progress_tween.tween_method(
		func(v): shader.set_shader_parameter("_Progress", v),
		0.10,   # start
		0.30,   # end
		1.10   # duration
	)
	await progress_tween.tween_interval(0.2)
	progress_tween.tween_method(
		func(v): shader.set_shader_parameter("_Progress", v),
		0.30,   # start
		0.64,   # end
		1.0   # duration
	)
	progress_tween.tween_method(
		func(v): shader.set_shader_parameter("_Progress", v),
		0.64,   # start
		1,   # end
		3.0   # duration
	)
	await progress_tween.finished
	Global.reset()
	await get_tree().process_frame
	get_tree().change_scene_to_packed(gameover)

func detect_enemies():
	for body in detection_area.get_overlapping_bodies():
		if body.is_in_group("mob"):
			if target == null:
				target = body
			elif global_position.distance_to(body.global_position) < global_position.distance_to(target.global_position):
				target = body

func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("mob"):
		target = null
		body.remove_from_group("mob")
		body.take_hit(global_position, Global.player_damage)

func _on_attack_timer_timeout() -> void:
	can_attack = true
