extends CharacterBody3D


@onready var camera = $Head/Camera3D
@onready var head = $Head
@onready var melee_anim = $AnimationPlayer
@onready var hitbox = $Head/Camera3D/Hitbox

const MOUSE_SENS = 0.2
const GRAVITY = 10
const JUMP_SPD = 4
const SPD = 5.5
const ACCEL = 8.0

#Speed and whatnot
var currentvel = Vector3.ZERO
var velocity_y = 0
#Combat variables
var melee_damage = 50

#Head Bob stuff
const BOB_FREQ = 1.8
const BOB_AMP = 0.05
var bob_spd = 0.0

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta: float) -> void:
	var dir_x = Input.get_action_strength("right") - Input.get_action_strength("left")
	var dir_z = Input.get_action_strength("back") - Input.get_action_strength("forward")
	var input_dir = Vector2(dir_x, dir_z).normalized()
	
	var target_velocity = (global_transform.basis.x * input_dir.x + global_transform.basis.z * input_dir.y) * SPD
	
	currentvel = currentvel.lerp(target_velocity, ACCEL * delta)
	velocity.x = currentvel.x
	velocity.z = currentvel.z
	
	if is_on_floor():
		if Input.is_action_just_pressed("jump"):
			velocity_y = JUMP_SPD
		else:
			velocity_y = 0
	else:
		velocity_y -= GRAVITY * delta
	
	velocity.y = velocity_y
	move_and_slide()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		head.rotate_x(deg_to_rad(event.relative.y * -MOUSE_SENS))
		head.rotation_degrees.x = clamp(head.rotation_degrees.x, -90, 60)
		self.rotate_y(deg_to_rad(event.relative.x * -MOUSE_SENS))

func melee():
	if Input.is_action_just_pressed("attack"):
		if not melee_anim.is_playing():
			melee_anim.play("Attack")
			melee_anim.queue("Attackn't")
		if melee_anim.current_animation == "Attack":
			for body in hitbox.get_overlapping_bodies():
				if body.is_in_group("Enemy"):
					body.health -= melee_damage
					print_debug("Hit!")

func _process(delta: float) -> void:
	
	melee()
	
	bob_spd += delta * velocity.length() * float(is_on_floor())
	camera.position = headbob(bob_spd)
	
func headbob(spd) -> Vector3:
	var pos = Vector3.ZERO
	pos.y = sin(spd * BOB_FREQ) * BOB_AMP
	pos.x = cos(spd * BOB_FREQ / 2) * BOB_AMP
	return pos
