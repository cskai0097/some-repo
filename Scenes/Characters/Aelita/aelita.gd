extends "res://Scenes/BaseFighter/BaseFighter.gd"

@onready var animated_sprite = $AnimatedSprite2D
@onready var hitbox = $Hitbox/CollisionShape2D
@onready var pushbox = $PushboxArea/Pushbox
@onready var pushbox_crouch = $Pushbox__Crouch_Area/Pushbox_Crouch
var printed = false
func _ready() -> void:
	
	super._ready() # call base class _ready to set up timers, etc
	$AnimatedSprite2D.play("akiha_idle") # start with animation on load
	hitbox.disabled = true
	pushbox.position = Vector2(0,-90)
	pushbox.scale = Vector2(5.4,10)
	# crouch pushbox = 
	pushbox_crouch.disabled = true
	pushbox_crouch.position = Vector2(0,-40)
	pushbox_crouch.scale = Vector2(5.4,5)
	pushbox.debug_color = Color.hex(0x3a82ff6b)
	pushbox_crouch.debug_color = Color.hex(0x3a82ff6b)
	# Ensure animation_finished signal is connected
	if not $AnimatedSprite2D.is_connected("animation_finished", Callable(self,"_on_animation_finished")):
		$AnimatedSprite2D.connect("animation_finished", Callable(self, "_on_animation_finished"))
		
	# connect pushbox signals
	pushbox.connect("area_entered", Callable(self,"on_pushbox_area_entered"))
	pushbox_crouch.connect("area_entered", Callable(self,"_on_pushbox_area_entered"))
	
	
func _physics_process(delta: float) -> void:
	#Update animation based on current state
	match current_state:
		State.IDLE:
			pushbox.visible = true
			pushbox_crouch.visible = false
			pushbox.disabled = false
			pushbox_crouch.disabled = true
			printed = false
			if not $AnimatedSprite2D.is_playing() or $AnimatedSprite2D.animation != "akiha_idle":
				$AnimatedSprite2D.play("akiha_idle")
		State.WALKING:
			if printed == false and current_state == State.WALKING:
				printed = true 
				print(name," [STATE]: walk")
			if $AnimatedSprite2D.animation != "akiha_walk":
				$AnimatedSprite2D.play("akiha_walk")
		State.JUMPING:
			if printed == false and current_state == State.JUMPING:
				printed = true
				print(name," [STATE]: jump")
			if $AnimatedSprite2D.animation != "akiha_jump":
				$AnimatedSprite2D.play("akiha_jump")
		State.DASHING:
			if printed == false and current_state == State.WALKING:
				printed = true 
				print(name," [STATE]: dash")
			if $AnimatedSprite2D.animation != "akiha_idle":
				$AnimatedSprite2D.play("akiha_idle")
		State.CROUCHING:
			if printed == false and current_state == State.CROUCHING:
				printed = true 
				print(name," [STATE]: crouch")
			pushbox.visible = false
			pushbox.disabled = true
			pushbox_crouch.visible = true
			pushbox_crouch.disabled = false
			if $AnimatedSprite2D.animation != "akiha_crouch":
				$AnimatedSprite2D.play("akiha_crouch")
		State.ATTACKING:
			if printed == false and current_state == State.ATTACKING:
				printed = true 
				print(name,"[STATE]: attack")
			if $AnimatedSprite2D.animation != "akiha_light_1":
				$AnimatedSprite2D.play("akiha_light_1")
		State.HITSTUN, State.BLOCKING:
			if $AnimatedSprite2D.animation != "akiha_idle":
				$AnimatedSprite2D.play("akiha_idle")
	
	super._physics_process(delta)
func _on_animation_finished():
	if current_state == State.ATTACKING:
		current_state = State.IDLE if is_on_floor() else State.JUMPING
		hitbox.disabled = true # Disable hitbox after animation
		$AnimatedSprite2D.stop() #Stop animation to prevent looping
		print(name, ": Attacking animation finished, state:", current_state)
		
func handle_attack():
	if is_on_floor():
		velocity.x = move_toward(velocity.x,0,SPEED) # Stop movement during attack
	if $AnimatedSprite2D.animation == "akiha_light_1" and $AnimatedSprite2D.frame == 4:
		hitbox.disabled = false
		$Hitbox.position = Vector2(175,192)
		$Hitbox.scale = Vector2(3.881,3.435)
		#print(name,": Hitbox active at frame 4")
	elif $AnimatedSprite2D.frame == 0 and not hitbox.disabled:
		hitbox.disabled = true
		print(name, ": Hitbox disabled at frame start")
		
func _on_pushbox_area_entered(area):
	if area.is_in_group("pushbox") and current_state == State.JUMPING:
		var other_player = area.get_parent()
		if other_player != self:  # Avoid self-collision
			var push_distance = 50  # Adjust this value for how far to push
			var direction = sign(position.x - other_player.position.x)
			if direction == 0:
				direction = 1  # Default push right if aligned
			position.x += direction * push_distance  # Reposition jumping player
			print(name, ": Pushed off ", other_player.name)
		
		
		
		
		
		
		
		
		
		
		
		
