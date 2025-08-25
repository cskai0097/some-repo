extends CharacterBody2D

enum State { IDLE, WALKING, JUMPING, DASHING, CROUCHING, ATTACKING, HITSTUN, BLOCKING }
var current_state = State.IDLE


var  SPEED = 300.0
var JUMP_COUNTER = 2

const JUMP_VELOCITY = -400.0
const DASH_SPEED = 600
const DASH_DURATION = 0.2
const DOUBLE_TAP_WINDOW = 0.3

var is_dashing = false
var dash_direction = 0
var dash_timer: Timer
var left_tap_timer: Timer
var right_tap_timer: Timer
var attack_timer: Timer # Kept for fallback, but we'll use animation duration

func _ready() -> void:
	print(name, ": Initialized!")
	left_tap_timer = Timer.new()
	add_child(left_tap_timer)
	left_tap_timer.one_shot = true
	left_tap_timer.wait_time = DOUBLE_TAP_WINDOW
	
	right_tap_timer = Timer.new()
	add_child(right_tap_timer)
	right_tap_timer.one_shot = true
	right_tap_timer.wait_time = DOUBLE_TAP_WINDOW
	
	dash_timer = Timer.new()
	add_child(dash_timer)
	dash_timer.one_shot = true
	dash_timer.wait_time = DASH_DURATION
	dash_timer.timeout.connect(_on_dash_timeout) # calls _on_dash_timeout() when timout
	
	attack_timer = Timer.new()
	add_child(attack_timer)
	attack_timer.one_shot = true
	attack_timer.wait_time = 0.2 # Fallback but not primary control
	attack_timer.timeout.connect(_on_attack_timeout)
	$Hitbox/CollisionShape2D.disabled = true
	return
	
func _on_dash_timeout():
	is_dashing = false
	current_state = State.IDLE if is_on_floor() else State.JUMPING
	#print(name, ": Dash ended, state:", current_state)
	
func _on_attack_timeout():
	current_state = State.IDLE if is_on_floor() else State.JUMPING
	$Hitbox/CollisionShape2D.disabled = true # Fallback disable
	print(name, ": Attack ended, [STATE]: ", current_state)

func _physics_process(delta: float) -> void:
	# Check for crouch input before state machine to set CROUCHING
	if is_on_floor() and Input.is_action_pressed("p2_crouch") and current_state != State.DASHING:
		current_state = State.CROUCHING
		
	# Check for attack input
	if Input.is_action_just_pressed("p2_attack") and current_state != State.DASHING and current_state != State.ATTACKING:
		current_state = State.ATTACKING
		print(name, ": Attacking!")
	match current_state:
		State.IDLE, State.WALKING, State.JUMPING:
			handle_movement(delta)
			handle_jump()
			handle_dash()
		State.DASHING:
			handle_dash_movement()
			if not is_on_floor():
				velocity += get_gravity() * delta # Apply gravity durring air dash
		State.CROUCHING:
			handle_crouch(delta)
		State.ATTACKING:
			handle_attack() # Virtual function, overridden in child scripts
			if not is_on_floor():
				velocity += get_gravity() * delta
		State.HITSTUN, State.BLOCKING:
			handle_hitstun_or_block() # Handle recovery, knockback, etc
	
	move_and_slide()
	
	if is_on_floor():
		JUMP_COUNTER = 2
		SPEED = 300
	# GRAVITY
func handle_movement(delta: float):
	if not is_on_floor():
		velocity += get_gravity() * delta
		SPEED = 200
		
	if not is_dashing and current_state != State.DASHING and current_state != State.CROUCHING:
		var direction := Input.get_axis("p2_move_left", "p2_move_right")
		if direction:
			velocity.x = direction * SPEED
			if is_on_floor() and current_state != State.DASHING and current_state != State.CROUCHING:
				current_state = State.WALKING
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			if is_on_floor() and current_state != State.DASHING and current_state != State.CROUCHING:
				current_state = State.IDLE

func handle_jump():
	if Input.is_action_just_pressed("p2_jump") and is_on_floor() and JUMP_COUNTER > 0:
		JUMP_COUNTER -= 1
		velocity.y = JUMP_VELOCITY
		current_state = State.JUMPING
		#print(JUMP_COUNTER)
	if Input.is_action_just_pressed("p2_jump") and  not is_on_floor() and JUMP_COUNTER > 0:
			JUMP_COUNTER -= 1
			velocity.y = JUMP_VELOCITY
			current_state = State.JUMPING
			#print(JUMP_COUNTER)
			
func handle_dash():
	if not is_dashing and current_state != State.CROUCHING:
		if Input.is_action_just_pressed("p2_move_left"):
			#print(name, ": Left tap") # Debug
			if not left_tap_timer.is_stopped():
				is_dashing = true
				dash_direction = -1
				dash_timer.start()
				current_state = State.DASHING
				left_tap_timer.stop()
				#print(name, ": Dash left")
			else:
				left_tap_timer.start()
				#print(name, ": Left tap timer started")
		if Input.is_action_just_pressed("p2_move_right"):
			#print(name, ": Right tap") # Debug
			if not right_tap_timer.is_stopped():
				is_dashing = true
				dash_direction = 1
				dash_timer.start()
				current_state = State.DASHING
				right_tap_timer.stop()  # Optional: clear the timer.
				#print(name, ": Dash right!")
			else:
				right_tap_timer.start()
				#print(name, ": Right tap timer started")
func handle_dash_movement():
	velocity.x = dash_direction * DASH_SPEED
	#print(name, ": Dashing, velocity.x:", velocity.x)  # Debug dash velocity
	
func handle_crouch(delta: float):
	velocity += get_gravity() * delta # Apply gravity while crouching
	if not is_on_floor():
		current_state = State.JUMPING # Exit crouch if not on floor
	elif not Input.is_action_pressed("p2_crouch"): # Exit crouch when releasing down
		current_state = State.IDLE
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED) # Stop horizontal movement while crouching

func handle_attack():
	# Placeholder: No movement during attack, just maintain state
	velocity.x = move_toward(velocity.x,0,SPEED)
	pass
func handle_hitstun_or_block():
	pass
