extends RigidBody2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	# Connect the screen_exited() signal of the VisibleOnScreenNotifier2D node
	$VisibleOnScreenNotifier2D.screen_exited.connect(_on_visible_on_screen_notifier_2d_screen_exited)

	# This prevents the mob from falling downwards (As RigidBody2D is physics based)
	gravity_scale = 0.0

	# Prevents enemies from colliding with each other
	# Set collision mask value for layer 1 to false
	set_collision_mask_value(1, false)

	# Here we're able to influence the shape, rotation and other tranformations. Stuff like this is better handled in the GUI Probably better suited to drawing frame by frame in the trad sense. $AnimatedSprite2D.scale            = Vector2(0.75, 0.75)
	# $CollisionShape2D.rotation_degrees = 90.0

	# Defining an Array of the different mob types. Using the different animation names:
	# [Walk, Swim, Fly] to differentiate between the 3.

	# Select one at random
	var rand_mob: String = Array($AnimatedSprite2D.sprite_frames.get_animation_names()).pick_random()
	$AnimatedSprite2D.play(rand_mob)


# If the mob leaves the screen, remove it from the queue
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
