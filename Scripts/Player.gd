extends CharacterBody2D

var MaxMana = 100
var Mana = 100
var ManaPerSecond = 20

var GroundSpeed = 500
var GroundAccel = 100
var GroundDecel = 100

var AirSpeed = 100
var AirAccel = 100
var AirDecel = 100

var JumpPower = -400
var Gravity = 500

func _physics_process(Delta: float) -> void:
	var OnFloor = is_on_floor()
	var Direction = Input.get_axis("MoveLeft", "MoveRight")
	
	if OnFloor:
		velocity.x = move_toward(velocity.x, (GroundSpeed if OnFloor else AirSpeed) * Direction, Delta * (GroundAccel if OnFloor else AirAccel))
	else:
		velocity.x = move_toward(velocity.x, (GroundSpeed if OnFloor else AirSpeed) * Direction, Delta * (GroundAccel if OnFloor else AirAccel))
	
	if OnFloor:
		velocity.y = 0
	else:
		velocity.y += Gravity * Delta
	move_and_slide()
