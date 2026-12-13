extends Node2D

func _input(event: InputEvent) -> void:
	if Input.is_key_pressed(KEY_F5):
		JavaScriptBridge.eval("window.location.reload()")

func _on_timer_timeout() -> void:
	$ColorRect/Refresh.visible = true
