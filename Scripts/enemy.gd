extends CharacterBody2D

var coin = preload("res://Scenes/coin.tscn")

@export var animation_player : AnimationPlayer
@export var sprite : Sprite2D
@export var nav_agent : NavigationAgent2D
@export var movement_speed : float = 100
@export var attack_timer : Timer

var hit_point : int = 1

enum State {FOLLOW, ATTACK, GET_HIT}
@export var state := State.FOLLOW
var target

var knockback := Vector2.ZERO
var old_attacker := Vector2.ZERO
var can_attack := false

var damage_taken_ammount := 0
var bounces := 0
var last_hit := []
var is_dying := false

signal defeated()

func _ready() -> void:
	hit_point = roundi((Global.level + 50) / 50)

func _physics_process(delta: float) -> void:
	if is_dying:
		return
	if target:
		nav_agent.target_position = target.global_position
		match state:
			State.FOLLOW : move()
			State.ATTACK : attack()
			State.GET_HIT : knockback_eff(delta)

func move():
	if global_position.distance_to(target.global_position) > 40:
		var dir = (nav_agent.get_next_path_position() - global_position).normalized()
		velocity = dir * movement_speed
		move_and_slide()
	else:
		state = State.ATTACK

func attack():
	if can_attack:
		can_attack = false
		attack_timer.start(2)
		animation_player.play("attack")
	else:
		return

func take_hit(attacker_position, damage):
	if is_dying:
		return
	damage_taken_ammount += damage
	animation_player.play("taking_damage")
	knockback = attacker_position.direction_to(global_position) * Global.knock_force
	old_attacker = attacker_position
	state = State.GET_HIT

func knockback_eff(delta):
	knockback = knockback.move_toward(Vector2.ZERO, 700 * delta) # knock attrition
	var collision := move_and_collide(knockback * delta)
	if collision:
		var hit := [collision.get_collider(), collision.get_collider_shape_index()]
		if hit != last_hit:
			bounces += 1
			match bounces:
				1: $BounceSfx.stream = preload("res://Sounds/Bounce 1.mp3")
				2: $BounceSfx.stream = preload("res://Sounds/Bounce 2.mp3")
				3: $BounceSfx.stream = preload("res://Sounds/Bounce 3.mp3")
				4: $BounceSfx.stream = preload("res://Sounds/Bounce 4.mp3")
				_: $BounceSfx.stream = preload("res://Sounds/Bounce 5.mp3")
			$BounceSfx.play()
			if bounces >= 100:
				var pos_tween = create_tween()
				var scale_tween = create_tween()
				var rot_tween = create_tween()
				scale_tween.tween_property(self, "scale", Vector2(4,4), 0.1)
				rot_tween.tween_property(self, "rotation", randf_range(360,650), 0.1)
				pos_tween.tween_property(self, "global_position", Vector2(randi_range(104,504), randi_range(0,328)), 0.11)
				await pos_tween.finished
				$BounceSfx.stream = preload("res://Sounds/Thud.mp3")
				$BounceSfx.play()
				die()
				return
			last_hit = hit
			drop_coin()
		knockback = knockback.bounce(collision.get_normal()) * 1.1 # bounce force
		knockback = knockback.clamp(Vector2(-2500, -2500), Vector2(2500, 2500))
		get_tree().call_group("camera", "add_trauma", 0.95)
	if knockback.length() < 1:
		bounces = 0
		last_hit = []
		hit_point -= damage_taken_ammount
		damage_taken_ammount = 0
		if hit_point <= 0:
			die()
		else:
			state = State.FOLLOW
			add_to_group("mob")

func die():
	if is_dying:
		return
	print("killed")
	is_dying = true
	drop_coin()
	defeated.emit()
	Global.level += 1
	animation_player.play("death")
	if Global.level >= 203:
		await get_tree().process_frame
		get_tree().change_scene_to_packed(preload("res://Scenes/end_screen.tscn"))

func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		target = body

func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Global.player_hearts -= 1
		body.state = body.State.GET_HIT

func drop_coin():
	randomize()
	var new_coin = coin.instantiate()
	get_parent().get_parent().add_child(new_coin)
	new_coin.global_position = global_position
	get_parent().get_parent().move_child(new_coin,-1)
	new_coin.launch(global_position, global_position + Vector2(randi_range(-100, 100), 0), Vector2(410, 30))

func _on_attack_timer_timeout() -> void:
	can_attack = true
