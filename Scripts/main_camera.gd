extends Camera2D

@export var player : CharacterBody2D
@export var max_tilt_deg := 3.0
@export var tilt_speed := 6.0

@export var max_shake : float =  82.0
@export var shake_decay : float = 1.5
@export var shake_speed : float = 1.05

var trauma := 0.0
var _noise := FastNoiseLite.new()
var _t := 0.0

func _ready() -> void:
	_noise.seed = randi()
	_noise.frequency = 1.0
	ignore_rotation = false

func _physics_process(delta: float) -> void:
	var amount = clamp(player.velocity.x, -1.0, 1.0)
	var target = deg_to_rad(max_tilt_deg) * amount * -1
	rotation = lerp_angle(rotation, target, 1.0 - exp(-tilt_speed * delta))
	
	if trauma <= 0.0:
		offset = Vector2.ZERO
		return
	_t += delta * shake_speed
	trauma = max(trauma - shake_decay * delta, 0.0)
	var shake := trauma * trauma
	offset = Vector2(
		_noise.get_noise_2d(_t, 0.0),
		_noise.get_noise_2d(0.0, _t)
	) * max_shake * shake

func add_trauma(amount: float) -> void:
	trauma = clamp(trauma + amount, 0.0, 1.0)
