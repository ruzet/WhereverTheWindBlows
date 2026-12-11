extends Node2D

@onready var CurrentRoom = $"CurrentRoom"
@onready var Jasmine = $"Jasmine"

func LoadRoom(RoomName: String):
	var Room: PackedScene = load("res://Scenes/Rooms/" + RoomName + ".tscn") if !RoomName.begins_with("uid://") else load(RoomName)
	var LoadedRoom = Room.instantiate()
	
	for Child in CurrentRoom.get_children(): Child.queue_free()
	CurrentRoom.add_child(LoadedRoom)
	
	if !Jasmine.CurrentSpawn: Jasmine.CurrentSpawn = LoadedRoom.find_child("LeftSpawn")
	Jasmine.global_position = Jasmine.CurrentSpawn.global_position

func _ready() -> void:
	LoadRoom.call_deferred("Room1")
