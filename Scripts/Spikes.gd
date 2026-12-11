@tool
extends Sprite2D

@export var Spikes = 1.0
@export var SpikeSize = 16.0

@onready var Hitbox = $"Area2D/Hitbox"

func _process(_Delta: float) -> void:
	region_rect = Rect2(0.0, 0.0, Spikes * 16.0, 16.0)
	scale = Vector2(SpikeSize / 16.0, SpikeSize / 16.0)
	Hitbox.shape.size = Vector2(16 * Spikes - 9, 5)
