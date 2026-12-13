extends Camera2D

@onready var Jasmine = $"../Jasmine"

var CameraSpeed = 4

func TweenToSpawn():
	if !Jasmine.CurrentSpawn: return
	
	var FinalPosition = Jasmine.CurrentSpawn.global_position
	var NewTween = create_tween()
	NewTween.set_ease(Tween.EASE_OUT)
	NewTween.set_trans(Tween.TRANS_QUAD)
	
	FinalPosition.x = clamp(FinalPosition.x, limit_left, limit_right)
	FinalPosition.y = clamp(FinalPosition.y, limit_top, limit_bottom)
	
	NewTween.tween_property(self, "global_position", FinalPosition, 2.5)

func _process(Delta: float) -> void:
	if Jasmine.Hit: return
	global_position = global_position.lerp(Jasmine.global_position, Delta * CameraSpeed)
