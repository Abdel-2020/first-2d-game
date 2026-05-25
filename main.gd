extends Node
# Exposes a field in our GUI to drag our Mob.tscn into. But we won't be using that.
@export var mob_scene: PackedScene

# Load a saved scene. Use preload() if the path isn't known at compile time.
#var mob_scene = preload('res://mob.tscn')
var score: int


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Setting timer values and the start position object.
	# This can be done here but I think it's advised to go via the Inspector
	# $MobTimer.wait_time     = 0.5
	# $ScoreTimer.wait_time   = 1.0
	# $StartTimer.wait_time   = 2.0
	# $StartTimer.one_shot    = true
	# $StartPosition.position = Vector2(240, 450)

	# Connect the timeout signal(s) from the timer(s)

	# $ScoreTimer.timeout.connect(_on_score_timer_timeout)
	# $StartTimer.timeout.connect(_on_start_timer_timeout)
	# $MobTimer.timeout.connect(_on_mob_timer_timeout)

	# Connect the hit signal from the player class.
	# If the signal is emitted it'll call game_over
	$Player.hit.connect(game_over)

	# Connect the HUD's start game signal to the new_game function.
	$HUD.start_game.connect(new_game)


# Write a game_over function for the Player node's hit signal.
func game_over() -> void:
	$Music.stop()
	$DeathSound.play()
	$ScoreTimer.stop()
	$MobTimer.stop()
	print("Game Over. Your Score: ", score)
	$HUD.show_game_over()

# Start a new game
func new_game() -> void:
	$Music.play()
	get_tree().call_group("mobs", "queue_free")
	score = 0
	$HUD.update_score(score)
	$Player.start($StartPosition.position)
	$HUD.show_message("Get Ready")
	$StartTimer.start()

# Timers
func _on_score_timer_timeout() -> void:
	score += 1
	print("Score: ", score)
	$HUD.update_score(score)

func _on_start_timer_timeout() -> void:
	print("Starting new game")
	$MobTimer.start()
	$ScoreTimer.start()

func _on_mob_timer_timeout() -> void:
	print("mob timer tick")

	# Create a new instance of the Mob Scene
	var mob: Node2D = mob_scene.instantiate()
	print("Mob instantiated: ", mob)

	# Choose a random location on Path2D.
	var mob_spawn_location: PathFollow2D = $MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()

	# Set the mob's position to the random location
	mob.position = mob_spawn_location.position

	# Set the mob's direction perpendicular to the path direction
	var direction: float = mob_spawn_location.rotation + PI / 2

	# Add some randomness to the direction
	direction += randf_range(-PI / 4, PI / 4) # Radian?
	mob.rotation = direction

	# Choose the velocity for the mob
	var velocity: Vector2 = Vector2(randf_range(150.0, 250.0), 0.0)
	mob.linear_velocity = velocity.rotated(direction)

	add_child(mob)
	print("Spawning mob at: ", mob.position)
