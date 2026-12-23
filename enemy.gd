
extends CharacterBody2D

var max_health = 50
var health = 50

const ATTACK_DAMAGE = 10
const ATTACK_RANGE = 400.0
const ATTACK_INTERVAL = 1.0

var attack_timer = 0.0
var player: Node2D = null

func _ready():

	player = get_parent().get_node_or_null("Player")

	print("Enemy ready!")

func _process(delta):

	if not is_instance_valid(player):
		return

	# Stop attacking after player dies
	if player.is_dead:
		return

	attack_timer += delta

	var distance = global_position.distance_to(player.global_position)

	if distance <= ATTACK_RANGE and attack_timer >= ATTACK_INTERVAL:

		if player.has_method("take_damage"):
			player.take_damage(ATTACK_DAMAGE)
			print("Enemy attacked Player!")

		attack_timer = 0.0

func take_damage(amount):

	health -= amount
	health = clamp(health, 0, max_health)

	print("Monster HP: ", health)

	if health <= 0:
		print("Monster defeated!")
		queue_free()
