extends CharacterBody2D

const ACCEL: float = 2000.0
const FRICTION: float = 2000.0
const SPEED = 500.0
var is_sprinting = false

func _physics_process(delta: float) -> void:

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction = Input.get_vector("left","right","up","down")
	var current_speed = SPEED
	
	#if Input.is_action_pressed("sprint"):
		#is_sprinting = true
	#else: 
		#is_sprinting = false
	
	#if is_sprinting:
		#current_speed *= 2
	
	if direction:
		velocity.x = move_toward(velocity.x, direction.x * current_speed, ACCEL * delta)
		velocity.y = move_toward(velocity.y, direction.y * current_speed, ACCEL * delta)
	else: 
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)
		velocity.y = move_toward(velocity.y, 0, FRICTION * delta)
	#else:
		#velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
