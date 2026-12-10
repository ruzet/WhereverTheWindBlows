extends CharacterBody2D

var MaxMana = 100
var Mana = 100
var ManaPerSecond = 20

var GroundSpeed = 700.0
var GroundAccel = 6000.0
var GroundDecel = 7500.0

var AirSpeed = 600.0
var AirAccel = 2100.0
var AirDecel = 1750.0

var JumpPower = -1500.0
var Gravity = 2000.0
var FallGravityMult = 1.5

var Direction = 0.0
var AirDirection = Vector2.ZERO

func _input(Event: InputEvent) -> void:
	if Event.is_action_pressed("Jump") && is_on_floor():
		velocity.y = JumpPower
		
	if Event.is_action_released("Jump") && velocity.y < 0:
		velocity *= 0.5

func _physics_process(Delta: float) -> void:
	var OnFloor = is_on_floor()
	Direction = Input.get_axis("MoveLeft", "MoveRight")
	AirDirection = Input.get_vector("WindLeft", "WindRight", "WindDown", "WindUp")
	
	if Direction != 0:
		if OnFloor:
			if sign(velocity.x) != 0 && sign(velocity.x) != sign(Direction):
				velocity.x *= -1
				return
			velocity.x = move_toward(velocity.x, (GroundSpeed if OnFloor else AirSpeed) * Direction, Delta * (GroundAccel if OnFloor else AirAccel))
		else:
			velocity.x = move_toward(velocity.x, (GroundSpeed if OnFloor else AirSpeed) * Direction, Delta * (GroundAccel if OnFloor else AirAccel))
	else:
		velocity.x = move_toward(velocity.x, 0, Delta * (GroundDecel if OnFloor else AirAccel))
		
	if !OnFloor:
		velocity.y += (Gravity if (sign(velocity.y) != -1.0) else (Gravity * FallGravityMult)) * Delta
	move_and_slide()
