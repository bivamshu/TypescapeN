extends CharacterBody2D
## The runner. Typing the "run" word keeps them going; typing the "jump" word jumps.
## The run ends when they hit a wall or the time is gone.

const GRAVITY := 500.0
const JUMP_VELOCITY := -175.0
const SPEED := 100.0
const TIME_PER_WORD := 1.5
const START_TIME := 5.0

@onready var sprite = $AnimatedSprite2D
@onready var wall_detector = $WallDetector
@onready var run_label = $RunLabel
@onready var jump_label = $JumpLabel
@onready var startup_timer = $Timer
@onready var countdown_label = $CountdownLabel
@onready var jump_particles = $"Jump Particles"
@onready var timer_label = $TimerLabel
@onready var wpm_label = $WPMLabel
@onready var typed_label = $CommandInputField

var word_manager := WordManager.new()
var countdown := 3
var playing := false
var running := false
var jumping := false
var finished := false
var time_left := START_TIME
var typed := ""
var words_typed := 0
var time_typing := 0.0


func _ready() -> void:
	add_child(word_manager)
	word_manager.load_words()
	run_label.text = word_manager.pick_random_word()
	jump_label.text = word_manager.pick_random_word([run_label.text])
	typed_label.editable = false
	wall_detector.enabled = true
	countdown_label.text = str(countdown)
	countdown_label.visible = true
	startup_timer.start(1.0)


func _on_timer_timeout() -> void:
	$CountdownSound.play()
	countdown -= 1
	if countdown > 0:
		countdown_label.text = str(countdown)
		return
	startup_timer.stop()
	countdown_label.text = "GO!"
	playing = true
	await get_tree().create_timer(0.5).timeout
	countdown_label.visible = false


func _physics_process(delta: float) -> void:
	if not playing or finished:
		return
	time_typing += delta
	wpm_label.text = "WPM: %d" % wpm()
	if running:
		time_left -= delta
		timer_label.text = "Time: %.1f" % maxf(time_left, 0.0)
		var ahead: Object = wall_detector.get_collider()
		if ahead is Area2D:
			# The finish is an area, and the sensor reaches it just before the runner does.
			complete_level()
			return
		if time_left <= 0.0 or ahead != null:
			_lose()
			return
	velocity.y += 0.0 if is_on_floor() else GRAVITY * delta
	velocity.x = SPEED if running else 0.0
	move_and_slide()
	if jumping and is_on_floor():
		jumping = false
		jump_particles.emitting = true
	_animate()


func wpm() -> int:
	return ceili(words_typed / time_typing * 60.0) if time_typing > 0.0 else 0


func _input(event: InputEvent) -> void:
	if not playing or finished or not event is InputEventKey or not event.pressed:
		return
	if event.keycode == KEY_BACKSPACE:
		typed = typed.left(-1)
	elif event.unicode > 32:
		typed += char(event.unicode).to_lower()
	if typed == run_label.text:
		_word_done()
		running = true
		run_label.text = word_manager.pick_random_word([run_label.text, jump_label.text])
	elif typed == jump_label.text:
		_word_done()
		jump_label.text = word_manager.pick_random_word([run_label.text, jump_label.text])
		_jump()
	typed_label.text = typed


func _word_done() -> void:
	words_typed += 1
	time_left += TIME_PER_WORD
	typed = ""


func _jump() -> void:
	if is_on_floor():
		velocity.y = JUMP_VELOCITY
		jumping = true
		jump_particles.emitting = true
		$JumpSound.play()


func _animate() -> void:
	if not is_on_floor():
		sprite.play("jump")
	elif running:
		sprite.play("run")
	else:
		sprite.play("idle")


func _lose() -> void:
	finished = true
	sprite.play("idle")
	await get_tree().create_timer(1.0).timeout
	_show_result("res://scenes/game_over.tscn")


func complete_level() -> void:
	if finished:
		return
	finished = true
	_show_result.call_deferred("res://scenes/level_complete_scene.tscn")


## Opens a result screen as the current scene, so its buttons can leave it again.
func _show_result(path: String) -> void:
	var tree := get_tree()
	var level := tree.current_scene
	var screen: Node = load(path).instantiate()
	screen.set_level_data(level.scene_file_path, wpm())
	tree.root.add_child(screen)
	tree.current_scene = screen
	level.queue_free()
