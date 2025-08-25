extends Node2D
@onready var fps_label = $FPSLabel
@onready var player1 = $"Player 1/Aelita"
@onready var player2 = $Player2/Yumi

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player1.scale.x = 1
	player2.scale.x = -1
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if player1.position.x < player2.position.x:
		player1.scale.x = 1  # Aelita faces right
		player2.scale.x = -1  # Yumi faces left
	else:
		player1.scale.x = -1  # Aelita faces left
		player2.scale.x = 1  # Yumi faces right
	
	fps_label.text = "FPS: " + str(Engine.get_frames_per_second())
	pass
