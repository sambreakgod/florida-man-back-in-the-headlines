extends CharacterBody3D

var game
var skin
var capsule
var yaw = 0.0
var pitch = -0.22
var stamina = 100.0
var health = 100
var grace = 0.0
var jumped = false
var buffer = 0.0
var dodging = 0.0
var stagger = 0.0
var crouched = false
var exhausted = false
var carried
var vehicle
var facing = Vector3.FORWARD
var guide = preload("res://throw_guide.gd").new()
var target
var attack = ""
var windup = 0.0
var cooldown = 0.0
@onready var pivot = $Pivot
@onready var arm = $Pivot/Arm


func _ready():
	add_child(guide)
	collision_layer = 2
	collision_mask = 15
	floor_snap_length = 0.32
	floor_max_angle = 0.85
	capsule = Art.capsule(self)
	skin = preload("res://jimmy_visual.gd").new()
	add_child(skin)
	skin.idle.gesture.connect(game.on_gesture)
	arm.spring_length = 3.8
	arm.shape = SphereShape3D.new()
	arm.shape.radius = 0.16
	pivot.position.y = 1.55


func _unhandled_input(event):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		orbit(event.relative * 0.0025)


func orbit(delta):
	if game.press and game.press.active:
		delta *= game.press.lens.fov / 56.0
	yaw -= delta.x * Controls.sensitivity
	pitch = clamp(pitch - delta.y * Controls.sensitivity, -1.15, 0.65)


func camera(dt):
	var stick = Vector2(
		Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	)
	if stick.length() > 0.18:
		orbit(stick * dt * 2.6)
	var smooth = 1 - exp(-19 * dt)
	arm.position.x = lerpf(arm.position.x, .55 if carried else 0.0, smooth)
	pivot.rotation.y = lerp_angle(pivot.rotation.y, yaw, smooth)
	arm.rotation.x = lerp(arm.rotation.x, pitch, smooth)
	pivot.position.y = lerp(
		pivot.position.y, 2.35 if vehicle else (1.12 if crouched else 1.58), smooth
	)
	arm.spring_length = lerp(arm.spring_length, 6.5 if vehicle else 3.7, smooth)


func _physics_process(dt):
	if Input.is_action_just_pressed("photo"):
		if game.press.active:
			game.press.close()
		elif is_on_floor():
			game.press.open()
	camera(dt)
	if game.press.active:
		skin.idle.reset()
		game.press.advance(dt)
		return
	guide.predict(self, carried, throw_direction())
	if vehicle:
		skin.idle.reset()
		position = vehicle.position
		if Input.is_action_just_pressed("use"):
			vehicle.exit()
		return
	var cfg = game.balance
	if position.distance_to(Vector3(0, 0, 0)) < 5 and position.z < 2.5 and position.z > -2.5:
		arm.spring_length = min(arm.spring_length, 2.4)
	var move = Input.get_vector("left", "right", "forward", "back")
	var dir = pivot.basis * Vector3(move.x, 0, move.y)
	cooldown = max(0, cooldown - dt)
	dodging = max(0, dodging - dt)
	stagger = max(0, stagger - dt)
	var free = stagger <= 0 and dodging <= 0 and windup <= 0
	grace = 0.12 if is_on_floor() else grace - dt
	buffer = 0.14 if Input.is_action_just_pressed("jump") else buffer - dt
	if free:
		var ceiling = PhysicsRayQueryParameters3D.create(
			position + Vector3.UP, position + Vector3.UP * 1.9, 1
		)
		crouched = (
			Input.is_action_pressed("duck")
			or (
				crouched and not get_world_3d().direct_space_state.intersect_ray(ceiling).is_empty()
			)
		)
		capsule.shape.height = 1.18 if crouched else 1.8
		capsule.position.y = capsule.shape.height / 2
		if buffer > 0 and grace > 0 and not crouched:
			jumped = true
			velocity.y = cfg.jump
			buffer = 0
			grace = 0
		if Input.is_action_just_pressed("dodge") and stamina >= 22 and is_on_floor():
			dodging = 0.26
			stamina -= 22
			var burst = (dir.normalized() if move.length() > 0 else -facing) * 8
			skin.dodge_side = burst.normalized().dot(skin.basis.x)
			skin.play("dodge", dodging)
			velocity.x = burst.x
			velocity.z = burst.z
		handle_actions()
	if stamina <= 2:
		exhausted = true
	if stamina >= 25:
		exhausted = false
	var running = (
		not exhausted
		and Input.is_action_pressed("run")
		and stamina > 2
		and not crouched
		and move.length() > 0
		and not carried
	)
	stamina = clamp(stamina + (-21 if running else 13) * dt, 0, 100)
	var speed = cfg.sprint if running else cfg.jog
	var walking_with_arrows = (
		Input.is_key_pressed(KEY_UP)
		or Input.is_key_pressed(KEY_DOWN)
		or Input.is_key_pressed(KEY_LEFT)
		or Input.is_key_pressed(KEY_RIGHT)
	)
	if crouched or Input.is_action_pressed("slow") or (walking_with_arrows and not running):
		speed = cfg.walk
	if carried:
		speed *= clamp(1 - carried.mass / 50, 0.48, 1)
	if dodging <= 0 and stagger <= 0:
		var desired = dir * speed * (0.26 if cooldown > 0 else 1.0)
		var rate = cfg.acceleration * dt * (1 if is_on_floor() else 0.38)
		velocity.x = move_toward(velocity.x, desired.x, rate)
		velocity.z = move_toward(velocity.z, desired.z, rate)
		if move.length() > 0.1 and cooldown <= 0:
			facing = dir.normalized()
	velocity.y -= 17 * dt
	var before_move = global_position
	move_and_slide()
	if is_on_floor():
		jumped = false
	if position.y < -5:
		game.respawn()
	if carried:
		facing = -pivot.basis.z
	var before_turn = skin.rotation.y
	skin.rotation.y = lerp_angle(skin.rotation.y, atan2(-facing.x, -facing.z), 1 - exp(-18 * dt))
	skin.sample_ground(
		global_position - before_move,
		angle_difference(before_turn, skin.rotation.y) / dt,
		get_world_3d().direct_space_state,
		global_position.y
	)
	skin.idle.advance(
		dt,
		(
			free
			and is_on_floor()
			and move.is_zero_approx()
			and velocity.length() < .1
			and not crouched
			and not carried
			and not vehicle
			and dodging <= 0
			and cooldown <= 0
			and skin.remaining <= 0
			and game.stars == 0
			and game.crazy.burn <= 0
			and not Input.is_action_just_pressed("use")
		)
	)
	skin.one_hand = carried != null and carried.kind == "bottle"
	skin.burden = minf(carried.mass / 16., 1.) if carried else 0.
	skin.animate(
		dt, Vector2(velocity.x, velocity.z).length(), not is_on_floor(), crouched, carried != null
	)
	if carried:
		var target_point = position + Vector3.UP * (.91 if crouched else 1.2) + facing * 1.05
		if skin.one_hand:
			target_point = skin.bottle_socket()
		carried.follow(target_point, dt)
	if skin.footfall and not vehicle:
		game.audio.cue("step")
	if windup > 0:
		windup -= dt
		if windup <= 0:
			game.strike(attack, facing)


func handle_actions():
	if game.news.bin_action():
		return
	target = game.nearest()
	if carried:
		if Input.is_action_just_pressed("use"):
			release(false)
		elif Input.is_action_just_pressed("toss") or Input.is_action_just_pressed("punch"):
			release(true)
	elif Input.is_action_just_pressed("use") and target:
		target.interact(self)
	elif (
		cooldown <= 0
		and (Input.is_action_just_pressed("punch") or Input.is_action_just_pressed("kick"))
	):
		attack = "kick" if Input.is_action_just_pressed("kick") else "punch"
		windup = 0.23 if attack == "kick" else 0.13
		cooldown = windup + 0.34
		facing = -pivot.basis.z
		skin.play(attack, cooldown)


func throw_direction():
	return (-arm.global_basis.z + Vector3.UP * .34).normalized()


func release(toss):
	if not carried:
		return
	carried.release(throw_direction() if toss else Vector3.ZERO)
	guide.hide()
	if toss:
		skin.play("throw", 0.42)
		game.thrown(carried)
	carried = null


func hurt(amount, force):
	if dodging > 0 or stagger > 0 or vehicle:
		return
	health -= amount
	velocity = force
	windup = 0
	stagger = 1.85 if force.length() > 7 else 0.45
	skin.play("fall" if stagger > 1 else "hit", stagger)
	release(false)
	if health <= 0:
		game.respawn()
