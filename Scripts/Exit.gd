extends Area2D

@export_file("*.tscn") var NextRoom: String
@export var LeftSpawn = false
@export var OnEnter = func(): pass

func _ready() -> void:
	body_entered.connect(func(Body: Node2D):
		if Body.name != "Jasmine": return
		if Body.Hit: return
		get_tree().current_scene.LoadRoom.call_deferred(NextRoom, "LeftSpawn" if LeftSpawn else "RightSpawn")
	)
