extends Node2D

@onready var CurrentRoom: Node2D = $"CurrentRoom"
@onready var Jasmine: CharacterBody2D = $"Jasmine"
@onready var Camera: Camera2D = $"Camera"

func LoadRoom(RoomName: String, SpawnName: String = "LeftSpawn"):
	var Room: PackedScene = load("res://Scenes/Rooms/" + RoomName + ".tscn") if !RoomName.begins_with("uid://") else load(RoomName)
	var LoadedRoom: Node2D = Room.instantiate()
	
	for Child in CurrentRoom.get_children(): Child.queue_free()
	CurrentRoom.add_child(LoadedRoom)
	
	Jasmine.Teleporting = false
	Jasmine.CurrentSpawn = LoadedRoom.find_child(SpawnName)
	Jasmine.global_position = Jasmine.CurrentSpawn.global_position
	Camera.global_position = Jasmine.global_position
	
	for Danger: Area2D in get_tree().get_nodes_in_group("Danger"):
		if !Danger.is_connected("body_entered", Jasmine.GotHit): 
			Danger.body_entered.connect(Jasmine.GotHit)
	Camera.limit_left = 0
	Camera.limit_top = 0
	Camera.limit_right = LoadedRoom.get_meta("Size").x
	Camera.limit_bottom = LoadedRoom.get_meta("Size").y
	
func _ready() -> void:
	LoadRoom.call_deferred("Room1")
