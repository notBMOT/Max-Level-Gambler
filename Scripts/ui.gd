extends CanvasLayer

var coin = preload("res://Scenes/coin.tscn")

@export var ui_machine : Node2D
@export var gamble_machine : Sprite2D
@export var gamble_animator : AnimationPlayer
@export var blur : ColorRect
@export var click_texts : Node2D
@export var stat_texts : RichTextLabel
@export var stat_screen : Area2D
@export var stat_menu : Node2D
@export var gold_text : RichTextLabel
@export var machine_sound_player : AudioStreamPlayer

var results := ["LOSE","WIN","BIGWIN"]
var result := ""
var can_gamble := false
var is_gambling := false
var is_mouse_inside_machine := false
var is_inside_stat := false

func _input(event: InputEvent) -> void:
	if is_inside_stat and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		stat_menu.visible = true
	
	if can_gamble and is_mouse_inside_machine and not is_gambling:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			if not Global.player_coins >= Global.gamble_ammount:
				machine_sound_player.stream = preload("res://Sounds/error.mp3")
				machine_sound_player.play()
				await machine_sound_player.finished
				return
			is_gambling = true
			can_gamble = false
			click_texts.modulate = Color(1.0, 1.0, 1.0, 0.0)
			Global.player_coins -= Global.gamble_ammount
			gamble_animator.play("gamble")
			await gamble_animator.animation_finished
			gamble()
			await gamble_animator.animation_finished
			
			click_texts.modulate = Color(1.0, 1.0, 1.0, 1.0)
			gamble_animator.play("RESET")
			
			is_gambling = false
			if is_mouse_inside_machine:
				can_gamble = true
			else:
				hide_machine()

func gamble():
	randomize()
	var chance = randi_range(1,100)
	match chance:
		var c when c > 98:
			result = results[2]
		var c when c > 44:
			result = results[1]
		_:
			result = results[0]
	
	match result:
		"LOSE": gamble_animator.play("lose")
		"WIN" : gamble_animator.play("win")
		"BIGWIN" : gamble_animator.play("big_win")
	result = ""

func win(last_shake : bool):
	var win_ammount := Global.gamble_ammount * 2 # 10
	var left_overs := win_ammount % 4 # 2
	var win_per_shake := (win_ammount - left_overs) / 4 # 2
	randomize()
	if not last_shake:
		for drop in win_per_shake:
			var new_coin = coin.instantiate()
			new_coin.scale = Vector2(3,3)
			gamble_machine.get_parent().add_child(new_coin)
			gamble_machine.get_parent().move_child(new_coin, 1)
			new_coin.launch(gamble_machine.global_position, gamble_machine.global_position + Vector2(randi_range(-400, 400), 0), Vector2(624, 56), randi_range(350,450), 2.5)
	else:
		for drop in win_per_shake + left_overs:
			var new_coin = coin.instantiate()
			new_coin.scale = Vector2(3,3)
			gamble_machine.get_parent().add_child(new_coin)
			gamble_machine.get_parent().move_child(new_coin, 1)
			new_coin.launch(gamble_machine.global_position, gamble_machine.global_position + Vector2(randi_range(-400, 400), 0), Vector2(624, 56), randi_range(300,450), 2.5)

func add_coupon():
	Global.stat_coupon += 1

func _process(delta: float) -> void:
	$StatScreenReal/CouponText.text = "[rainbow freq=1.0 sat=0.8 val=0.8 speed=0.4][wave amp=15.0 freq=5 connected=1]COUPONS : " + str(Global.stat_coupon) + "[/wave]"
	$LevelText.text = "[rainbow freq=1.0 sat=1 val=0.8 speed=0.1]Level: " + str(roundi((Global.level + 50) / 50))
	
	if Global.player_coins < 999:
		gold_text.text = "[wave amp=-25.0 freq=5 connected=1]" + str(Global.player_coins).pad_zeros(3) + "[/wave]"
	else:
		gold_text.text = "[wave amp=-25.0 freq=5 connected=1]" + "999" + "[/wave]"
	
	if ui_machine.global_position == Vector2(0, -210):
		click_texts.visible = true
	else:
		click_texts.visible = false

func _on_gambling_area_mouse_entered() -> void:
	if is_gambling:
		return
	is_mouse_inside_machine = true
	var pos_tween = create_tween()
	pos_tween.tween_property(ui_machine, "global_position", Vector2(0, -210), 0.4)
	var blur_tween = create_tween()
	blur_tween.tween_property(blur, "color", Color(0.0, 0.0, 0.0, 0.65), 0.4)
	await pos_tween.finished
	if ui_machine.global_position == Vector2(0, -210):
		can_gamble = true
	else: return

func _on_gambling_area_mouse_exited() -> void:
	is_mouse_inside_machine = false
	if is_gambling:
		return
	hide_machine()

func hide_machine():
	can_gamble = false
	var pos_tween = create_tween()
	pos_tween.tween_property(ui_machine, "global_position", Vector2(0, 0), 0.4)
	var blur_tween = create_tween()
	blur_tween.tween_property(blur, "color", Color(0.0, 0.0, 0.0, 0.0), 0.4)

func _on_stat_screen_mouse_entered() -> void:
	is_inside_stat = true
	stat_texts.visible = true

func _on_stat_screen_mouse_exited() -> void:
	is_inside_stat = false
	stat_texts.visible = false

func _on_close_menu_pressed() -> void:
	stat_menu.visible = false

func _on_upgrade_button_1_pressed() -> void:
	if Global.player_coins >= 100 or Global.stat_coupon > 0:
		$UISfx.stream = preload("res://Sounds/stat up.mp3")
		$UISfx.play()
		if Global.stat_coupon > 0:
			Global.stat_coupon -= 1
		else:
			Global.player_coins -= 100
		Global.player_damage += 1
		Global.knock_force += 50
		var point = $StatScreenReal/Stat1/Bar.get_child(-1)
		var new_point = point.duplicate()
		$StatScreenReal/Stat1/Bar.add_child(new_point)
		if new_point.get_index() == 6:
			new_point.position += Vector2(14,0)
		elif new_point.get_index() > 2:
			new_point.position += Vector2(16,0)
		else:
			new_point.position += Vector2(15,0)
		new_point.visible = true

func _on_upgrade_button_2_pressed() -> void:
	if Global.player_coins >= 100 or Global.stat_coupon > 0:
		$UISfx.stream = preload("res://Sounds/stat up.mp3")
		$UISfx.play()
		if Global.stat_coupon > 0:
			Global.stat_coupon -= 1
		else:
			Global.player_coins -= 100
		Global.looting += 1
		var point = $StatScreenReal/Stat2/Bar.get_child(-1)
		var new_point = point.duplicate()
		$StatScreenReal/Stat2/Bar.add_child(new_point)
		if new_point.get_index() == 6:
			new_point.position += Vector2(14,0)
		elif new_point.get_index() > 2:
			new_point.position += Vector2(16,0)
		else:
			new_point.position += Vector2(15,0)
		new_point.visible = true

func _on_upgrade_button_3_pressed() -> void:
	if Global.player_coins >= 100 or Global.stat_coupon > 0:
		$UISfx.stream = preload("res://Sounds/stat up.mp3")
		$UISfx.play()
		if Global.stat_coupon > 0:
			Global.stat_coupon -= 1
		else:
			Global.player_coins -= 100
		Global.gamble_ammount += 5
		var point = $StatScreenReal/Stat3/Bar.get_child(-1)
		var new_point = point.duplicate()
		$StatScreenReal/Stat3/Bar.add_child(new_point)
		if new_point.get_index() == 6:
			new_point.position += Vector2(14,0)
		elif new_point.get_index() > 2:
			new_point.position += Vector2(16,0)
		else:
			new_point.position += Vector2(15,0)
		new_point.visible = true
