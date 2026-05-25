extends Area2D
signal hit

@export var speed: int = 400 # How fast the player will move in px/s. The @export allows us to edit this in the inspector
var screen_size: Vector2 # Size of the game window.

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	print()
	screen_size = get_viewport_rect().size
	body_entered.connect(_on_body_entered)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var velocity: Vector2 = Vector2.ZERO # The player's movement vector.

	if Input.is_action_pressed("move_right"):
		velocity.x += 1
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
	if Input.is_action_pressed("move_down"):
		velocity.y += 1
	if Input.is_action_pressed("move_up"):
		velocity.y -= 1

	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()

	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_size)


	# If there is movement on the x axis then play the walk animation.
	if velocity.x != 0:
		$AnimatedSprite2D.animation = "walk"
		$AnimatedSprite2D.flip_v    = false
		# This assignment also acts as the boolean check
		# Flip the sprite horizontally if velocity in the x direction is less than 0 (Travelling Left).
		$AnimatedSprite2D.flip_h    = velocity.x < 0
	elif velocity.y != 0:
		$AnimatedSprite2D.animation = "up"
		$AnimatedSprite2D.flip_v    = velocity.y > 0


	# Collision Detection
func _on_body_entered(_body: RigidBody2D) -> void:
	print(_body)
	hide() # Player disappears after being hit
	hit.emit() # emit the hit signal
	# Must be deferred as we can't change physics properties on a physics callback.
	# We need to disbale the player's collision so that we don't trigger the hit signal
	# more than once.
	#
	# If we disable the collision shape in the middle of the engine's collision processing
	# we can cause errors. The below command tells the engine to wait until it's safe to
	# disable the shape.
	$CollisionShape2D.set_deferred("disabled", true)

func start(pos: Vector2) -> void:
		position = pos
		show()
		$CollisionShape2D.disabled = false
