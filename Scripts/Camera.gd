extends Camera2D

@onready var Jasmine = $"../Jasmine"

var CameraSpeed = 4

func TPToSpawn():
	if !Jasmine.CurrentSpawn: return
	
	var FinalPosition = Jasmine.CurrentSpawn.global_position
	FinalPosition.x = clamp(FinalPosition.x, limit_left, limit_right)
	FinalPosition.y = clamp(FinalPosition.y, limit_top, limit_bottom)
	
	global_position = FinalPosition

func _process(Delta: float) -> void:
	if Jasmine.Hit: return
	global_position = global_position.lerp(Jasmine.global_position, Delta * CameraSpeed)
