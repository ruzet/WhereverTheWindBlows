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

var VelocityX = 0.0
var VelocityY = 0.0
var Direction = 0.0

var WindDirection = Vector2.ZERO
var WindBoostAccel = 1000.0
var WindHoverAccel = 900.0
var WindMaxBoost = 800.0
var WindRiseSpeed = -400.0
var WindFallAccel = 1000.0

func _input(Event: InputEvent) -> void:
	if Event.is_action_pressed("Jump") && is_on_floor(): VelocityY = JumpPower
	if Event.is_action_released("Jump") && VelocityY < 0.0: VelocityY *= 0.5

func _physics_process(Delta: float) -> void:
	var OnFloor = is_on_floor()
	Direction = Input.get_axis("MoveLeft", "MoveRight")
	WindDirection = Input.get_vector("WindLeft", "WindRight", "WindUp", "WindDown")
	
	if Direction != 0.0:
		if OnFloor:
			if sign(VelocityX) != 0.0 && sign(VelocityX) != sign(Direction):
				VelocityX *= -1.0
				return
			VelocityX = move_toward(VelocityX, (GroundSpeed if OnFloor else AirSpeed) * Direction, Delta * (GroundAccel if OnFloor else AirAccel))
		else: 
			if sign(VelocityX) != sign(Direction) || abs(VelocityX) < AirSpeed: VelocityX = move_toward(VelocityX, (GroundSpeed if OnFloor else AirSpeed) * Direction, Delta * (GroundAccel if OnFloor else AirAccel))
			else: VelocityX = move_toward(VelocityX, AirSpeed * Direction, Delta * (AirDecel * 0.35))
	else: VelocityX = move_toward(VelocityX, 0.0, Delta * (GroundDecel if OnFloor else AirAccel))
	
	if !OnFloor && !(!OnFloor and WindDirection.y < 0.0 and VelocityY >= -100.0): VelocityY += (Gravity if (sign(VelocityY) != -1.0) else (Gravity * FallGravityMult)) * Delta
	if WindDirection != Vector2.ZERO:
		if OnFloor:
			VelocityX += WindDirection.x * (WindHoverAccel * 0.4) * Delta
			if WindDirection.y < 0.0: VelocityY = WindRiseSpeed
		else:
			if (Direction != 0.0): VelocityX = move_toward(VelocityX, WindMaxBoost * WindDirection.x, WindBoostAccel * Delta)
			else: VelocityX = move_toward(VelocityX, (AirSpeed * 0.4) * WindDirection.x, WindHoverAccel * Delta)
			
			if VelocityY < -100.0 and WindDirection.y < 0.0: VelocityY += WindDirection.y * WindBoostAccel * Delta
			elif WindDirection.y < 0.0: VelocityY = move_toward(VelocityY, WindRiseSpeed * abs(WindDirection.y), WindHoverAccel * 2.0 * Delta)
			elif WindDirection.y > 0.0: VelocityY += WindDirection.y * WindFallAccel * Delta
	
	velocity = Vector2(VelocityX, VelocityY)
	move_and_slide()

	VelocityX = velocity.x
	VelocityY = velocity.y
