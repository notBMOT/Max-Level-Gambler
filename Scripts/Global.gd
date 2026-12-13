extends Node

var level := 1 # 1 default
var knock_force := 250 # 250 default
var gamble_ammount := 5 # 5 default
var player_hearts := 3 # 3 default
var player_damage := 1 # 1 default
var player_coins := 0 # 0 default
var stat_points := 0 # 0 default
var looting := 1 # 1 default
var stat_coupon := 0 # 0 default

func reset():
	level = 1
	knock_force = 250
	gamble_ammount = 5
	player_hearts = 3
	player_damage = 1
	player_coins = 0
	stat_points = 0
	looting = 1
	stat_coupon = 0
