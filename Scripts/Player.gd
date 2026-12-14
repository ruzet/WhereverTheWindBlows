extends CharacterBody2D

@onready var CurrentSpawn: Node2D
@onready var ManaBar: ProgressBar = %ManaBar
@onready var Camera: Camera2D = $"../Camera"

var Hit = false 
var Teleporting = false

var MaxMana = 100.0
var Mana = 100.0
var ManaPerSecond = 20
var TimeUntilRecovery = 0.0
var Recovering = false
var CanRecover = false

var GroundSpeed = 700.0
var GroundAccel = 6000.0
var GroundDecel = 7500.0

var AirSpeed = 600.0
var AirAccel = 2100.0
var AirDecel = 1500.0

var JumpPower = -1500.0
var Gravity = 2000.0
var FallGravityMult = 1.5

var VelocityX = 0.0
var VelocityY = 0.0
var Direction = 0.0

var WindDirection = Vector2.ZERO
var WindBoostAccel = 1000.0
var WindHoverAccel = 900.0
var WindMaxBoost = 8000.0
var WindRiseSpeed = -400.0
var WindFallAccel = 1000.0
var WindTime = 0.0
	
func _SetManaBar(Delta: float):
	ManaBar.max_value = MaxMana
	ManaBar.value = lerp(ManaBar.value, Mana, Delta)
	ManaBar.find_child("Label").text = "Mana: " + str(snappedf(Mana, 0.1)) + "/" + str(MaxMana)
	
func _ApplyWind(LastWindDirection: Vector2, Delta: float):
	if Mana > 0.0 and WindDirection != Vector2.ZERO:
		Mana -= Delta * 20.0
		Mana = max(Mana, 0.0)
		WindTime += Delta
		
		if is_on_floor():
			VelocityX += WindDirection.x * (WindHoverAccel * 0.4) * Delta
			if WindDirection.y < 0.0: VelocityY = WindRiseSpeed
		else:
			if (Direction != 0.0): VelocityX = move_toward(VelocityX, WindMaxBoost * WindDirection.x, WindBoostAccel * Delta)
			else: VelocityX = move_toward(VelocityX, (AirSpeed * 0.8) * WindDirection.x, WindHoverAccel * Delta)
		
			if VelocityY < -100.0 and WindDirection.y < 0.0: VelocityY += WindDirection.y * WindBoostAccel * Delta
			elif WindDirection.y < 0.0: VelocityY = move_toward(VelocityY, WindRiseSpeed * abs(WindDirection.y), WindHoverAccel * 2.0 * Delta)
			elif WindDirection.y > 0.0: VelocityY += WindDirection.y * WindFallAccel * Delta
	else:
		if LastWindDirection != Vector2.ZERO and WindTime > 0.0: TimeUntilRecovery = WindTime / 4.0
		WindTime = 0.0
	
func Transition(TimeBetween: float):
	var OpaqueTween = create_tween()
	OpaqueTween.tween_property(%TransitionCover, "modulate:a", 1.0, 1.0)
	
	await get_tree().create_timer(TimeBetween).timeout
	
	var TransparentTween = create_tween()
	TransparentTween.tween_property(%TransitionCover, "modulate:a", 0.0, 1.0)
	
func GotHit(Body: Object):
	if Body != self || Hit || Teleporting: return
	Hit = true
	z_index = 100
	Transition(1.5)
	var FlyUpTween = create_tween()
	FlyUpTween.set_ease(Tween.EASE_IN)
	FlyUpTween.set_trans(Tween.TRANS_QUINT)
	FlyUpTween.tween_property(self, "global_position:y", global_position.y - 1000.0, 1.0)
	
	var FlyLeftTween = create_tween()
	FlyLeftTween.set_ease(Tween.EASE_OUT)
	FlyLeftTween.set_trans(Tween.TRANS_QUAD)
	FlyLeftTween.tween_property(self, "global_position:x", global_position.x - (300.0 * sign(global_position.x - CurrentSpawn.global_position.x)), 0.9)
	
	await get_tree().create_timer(1.5).timeout
	global_position = Vector2(CurrentSpawn.global_position.x, -1000.0)
	Camera.TPToSpawn()
	
	var FlyDownTween = create_tween()
	FlyDownTween.set_ease(Tween.EASE_OUT)
	FlyDownTween.set_trans(Tween.TRANS_QUINT)
	FlyDownTween.tween_property(self, "global_position", CurrentSpawn.global_position, 2.0)
	
	await FlyDownTween.finished
	VelocityX = 0.0
	VelocityY = 0.0
	z_index = 0
	Hit = false

func _input(Event: InputEvent) -> void:
	if Event.is_action_pressed("Jump") && is_on_floor(): VelocityY = JumpPower
	if Event.is_action_released("Jump") && VelocityY < 0.0: VelocityY *= 0.5

func _physics_process(Delta: float) -> void:
	var OnFloor = is_on_floor()
	var LastWindDirection = WindDirection
	Direction = Input.get_axis("MoveLeft", "MoveRight")
	WindDirection = Input.get_vector("WindLeft", "WindRight", "WindUp", "WindDown")
	
	if Hit || Teleporting: return
	_SetManaBar(Delta * 5.0)
	
	if TimeUntilRecovery > 0.0: TimeUntilRecovery -= Delta
	CanRecover = TimeUntilRecovery <= 0.0
	
	if CanRecover && WindDirection == Vector2.ZERO:
		if Mana + (Delta * ManaPerSecond) > MaxMana: Mana = MaxMana
		else: Mana += (Delta * ManaPerSecond)
	
	if Direction != 0.0:
		if OnFloor:
			if sign(VelocityX) != 0.0 && sign(VelocityX) != sign(Direction):
				VelocityX *= -1.0
				return
			VelocityX = move_toward(VelocityX, (GroundSpeed if OnFloor else AirSpeed) * Direction, Delta * (GroundAccel if OnFloor else AirAccel))
		else: 
			if sign(VelocityX) != sign(Direction) || abs(VelocityX) < AirSpeed: VelocityX = move_toward(VelocityX, (GroundSpeed if OnFloor else AirSpeed) * Direction, Delta * (GroundAccel if OnFloor else AirAccel))
			else: VelocityX = move_toward(VelocityX, AirSpeed * Direction, Delta * (AirDecel * 0.35))
	else: VelocityX = move_toward(VelocityX, 0.0, Delta * (GroundDecel if OnFloor else AirDecel))
	
	if !OnFloor && !(!OnFloor && WindDirection.y < 0.0 && Mana > 0 && VelocityY >= -100.0): VelocityY += (Gravity if (sign(VelocityY) != -1.0) else (Gravity * FallGravityMult)) * Delta
	if Mana > 0.0: skew = move_toward(skew, deg_to_rad(10.0 * sign(WindDirection.x)), Delta / 3.0)
	else: skew = move_toward(skew, 0.0, Delta / 3.0)
	
	_ApplyWind(LastWindDirection, Delta)
	
	velocity = Vector2(VelocityX, VelocityY)
	move_and_slide()

	VelocityX = velocity.x
	VelocityY = velocity.y
