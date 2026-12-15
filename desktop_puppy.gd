extends Node2D
@onready var puppy = $AnimatedSprite2D
var walking_speed = 150
var running_speed = 300
var current_speed = 150
var direction = 1

var paused = false
var dragging = false
var mouse_pressed_on_puppy = false
var drag_offset = Vector2.ZERO
var mouse_start_position = Vector2.ZERO

var doing_action = false


func _ready():
	puppy.play("walk")
	puppy.animation_finished.connect(_on_animation_finished)


func _process(delta):
	if paused or dragging or doing_action:
		return

	puppy.position.x += direction * current_speed * delta

	if puppy.position.x >= 1000:
		direction = -1
		puppy.flip_h = true

	elif puppy.position.x <= 150:
		direction = 1
		puppy.flip_h = false


func _input(event):

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:

			if event.pressed:
				if is_mouse_over_puppy():
					mouse_pressed_on_puppy = true
					mouse_start_position = get_global_mouse_position()
					drag_offset = puppy.position - mouse_start_position

			else:
				if mouse_pressed_on_puppy:
					if not dragging:
						paused = not paused

						if paused:
							doing_action = false
							puppy.play("idle")
						else:
							current_speed = walking_speed
							puppy.play("walk")

					dragging = false
					mouse_pressed_on_puppy = false


	if event is InputEventMouseMotion and mouse_pressed_on_puppy:

		if not dragging:
			if get_global_mouse_position().distance_to(mouse_start_position) > 8:
				dragging = true
				paused = true
				doing_action = false
				puppy.play("idle")

		if dragging:
			puppy.position = get_global_mouse_position() + drag_offset


	if event is InputEventKey and event.pressed and not event.echo:

		if event.keycode == KEY_B:
			play_action("bark")

		elif event.keycode == KEY_L:
			play_action("licking1")

		elif event.keycode == KEY_I:
			play_action("itching")

		elif event.keycode == KEY_G:
			play_action("stretching")

		elif event.keycode == KEY_R:
			start_moving("run", running_speed)

		elif event.keycode == KEY_W:
			start_moving("walk", walking_speed)

		elif event.keycode == KEY_S:
			paused = true
			doing_action = false
			puppy.play("sleeping")

		elif event.keycode == KEY_SPACE:
			paused = true
			doing_action = false
			puppy.play("sitting")


func is_mouse_over_puppy():
	var texture = puppy.sprite_frames.get_frame_texture(puppy.animation, puppy.frame)

	if texture == null:
		return false

	var mouse_position = puppy.to_local(get_global_mouse_position())
	var puppy_area = Rect2(-texture.get_size() / 2, texture.get_size())

	return puppy_area.has_point(mouse_position)


func start_moving(animation_name, new_speed):
	paused = false
	doing_action = false
	current_speed = new_speed
	puppy.play(animation_name)


func play_action(animation_name):
	if dragging:
		return

	doing_action = true
	puppy.play(animation_name)


func _on_animation_finished():
	if doing_action:
		doing_action = false

		if paused:
			puppy.play("idle")
		else:
			current_speed = walking_speed
			puppy.play("walk")
