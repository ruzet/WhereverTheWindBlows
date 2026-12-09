@tool
extends StaticBody2D

@onready var Sprite: NinePatchRect = $NinePatchRect
@onready var Collider: CollisionShape2D = $CollisionShape2D

func _process(_delta: float) -> void:
	if Engine.is_editor_hint() && Sprite && Collider && Collider.shape is RectangleShape2D:
		Collider.shape.size = Sprite.size
		Collider.position = Sprite.position + (Sprite.size / 2.0)
