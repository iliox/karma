extends Node2D

@onready var player: Player = $Player
@onready var spawn: Marker2D = $Level01/PlayerSpawn


func _ready() -> void:
	player.global_position = spawn.global_position
