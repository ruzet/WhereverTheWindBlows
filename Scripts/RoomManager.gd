extends Node2D

@onready var CurrentRoom = $"CurrentRoom"

func _LoadRoom(RoomName: String):
	var Room: PackedScene = load("res://Scenes/Rooms/" + RoomName + ".tscn")
	var LoadedRoom = Room.instantiate()
	
	for Child in CurrentRoom.get_children(): Child.queue_free()
	CurrentRoom.add_child(LoadedRoom)

func _ready() -> void:
	_LoadRoom.call_deferred("Room1")
