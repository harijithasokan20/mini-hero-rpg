
extends CharacterBody2D

const SPEED = 200.0
const ATTACK_DAMAGE = 25

var max_health = 100
var health = 100
var enemy_in_range: Node = null
var is_dead = false

@onready var anim = get_node_or_null("AnimatedSprite2D")
@onready var health_bar = get_node_or_null("../CanvasLayer/ProgressBar")
@onready var health_label = get_node_or_null("../CanvasLayer/ProgressBar/Label")
@onready var game_over_label = get_node_or_null("../CanvasLayer/GameOverLabel")
@onready var restart_button = get_node_or_null("../CanvasLayer/RestartButton")

func _ready():
	update_health()

	if game_over_label != null:
		game_over_label.hide()

	if restart_button != null:
		restart_button.hide()
		restart_button.pressed.connect(_on_restart_pressed)

	print("Player ready!")

func _physics_process(_delta):

	if is_dead:
		return

	var direction = Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
        "ui_down"
	)

	velocity = direction * SPEED

	if anim != null:
		if direction != Vector2.ZERO:

			if abs(direction.x) > abs(direction.y):
				if direction.x > 0:
					anim.play("walk_right")
				else:
					anim.play("walk_left")
			else:
				if direction.y > 0:
					anim.play("walk_down")
				else:
					anim.play("walk_up")

		else:
			anim.stop()
			anim.frame = 0

	move_and_slide()

	global_position.x = clamp(global_position.x, 30.0, 960.0)
	global_position.y = clamp(global_position.y, 30.0, 527.0)

	if Input.is_action_just_pressed("attack"):

		print("Space pressed!")

		if is_instance_valid(enemy_in_range) and enemy_in_range.has_method("take_damage"):
			print("Attacking enemy!")
			enemy_in_range.call("take_damage", ATTACK_DAMAGE)
		else:
			print("No enemy in range!")

func take_damage(amount):

	if is_dead:
		return

	health -= amount
	health = clamp(health, 0, max_health)

	update_health()

	print("Player HP: ", health)

	if health <= 0:
		game_over()

func update_health():

	if health_bar != null:
		health_bar.max_value = max_health
		health_bar.value = health

	if health_label != null:
		health_label.text = "HP: " + str(health) + "/" + str(max_health)

func game_over():

	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO

	if anim != null:
		anim.stop()

	if game_over_label != null:
		game_over_label.show()

	if restart_button != null:
		restart_button.show()

	print("GAME OVER!")

func _on_restart_pressed():

	get_tree().reload_current_scene()

func _on_attack_area_body_entered(body: Node2D) -> void:

	if body.has_method("take_damage"):
		enemy_in_range = body
		print("Enemy ready to attack!")

func _on_attack_area_body_exited(body: Node2D) -> void:

	if body == enemy_in_range:
		enemy_in_range = null
