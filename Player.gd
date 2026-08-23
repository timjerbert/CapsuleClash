extends Node3D

@onready var Marble: RigidBody3D = get_parent()
@onready var camera_h_rotation: Node3D = get_parent().get_parent().get_node("CameraController/HRotation")
@onready var bump_player: AudioStreamPlayer3D = Marble.get_node("AudioStreamPlayer3D")

@export var playerName : String = "Username"

@export var marble_max_speed : float = 100
@export var marble_accel : float = 0.5
@export var marble_yaw_damping : float = 5.0
@export var bump_impact_threshold : float = 8.0
@export var bump_velocity_delta_threshold : float = 20.0
@export var bump_cooldown_seconds : float = 0.2
@export var bump_pitch_min : float = 0.9
@export var bump_pitch_max : float = 1.8

var marble_vel_last : Vector3 = Vector3.ZERO
var last_bump_time : float = -999.0

func _ready() -> void:
	Marble.contact_monitor = true
	Marble.max_contacts_reported = 10
	marble_vel_last = Marble.linear_velocity
	Marble.body_entered.connect(_on_marble_body_entered)

func _on_marble_body_entered(body: Node) -> void:
	if body == null:
		return
	if Time.get_ticks_msec() * 0.001 - last_bump_time < bump_cooldown_seconds:
		return
	var velocity_delta = (Marble.linear_velocity - marble_vel_last).length()
	if velocity_delta < bump_velocity_delta_threshold:
		return
	var impact_speed = Marble.linear_velocity.length()
	if impact_speed < bump_impact_threshold:
		return
	if bump_player == null or bump_player.stream == null:
		return
	last_bump_time = Time.get_ticks_msec() * 0.001
	var pitch_ratio = clamp((impact_speed - bump_impact_threshold) / max(1.0, bump_impact_threshold * 2.0), 0.0, 1.0)
	bump_player.pitch_scale = lerp(bump_pitch_min, bump_pitch_max, pitch_ratio)
	if bump_player.playing:
		bump_player.stop()
	bump_player.play()

func _physics_process(delta: float) -> void:
	var input_dir = Vector3.ZERO
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("move_backward"):
		input_dir.z += 1
	if Input.is_action_pressed("move_forward"):
		input_dir.z -= 1

	var lv = Marble.linear_velocity
	if input_dir != Vector3.ZERO:
		input_dir = input_dir.normalized()
		# rotate input by camera horizontal angle so movement is relative to camera
		var h_angle = camera_h_rotation.rotation.y
		var world_dir = input_dir.rotated(Vector3.UP, h_angle)
		var target = world_dir * marble_max_speed
		lv.x = lerp(lv.x, target.x, clamp(marble_accel * delta, 0.0, 1.0))
		lv.z = lerp(lv.z, target.z, clamp(marble_accel * delta, 0.0, 1.0))
	else:
		# simple damping when no input
		lv.x = lerp(lv.x, 0.0, clamp((marble_accel * 0.5) * delta, 0.0, 1.0))
		lv.z = lerp(lv.z, 0.0, clamp((marble_accel * 0.5) * delta, 0.0, 1.0))

	Marble.linear_velocity = lv
	# use the last frame velocity as a baseline for impact filtering
	var velocity_delta = (Marble.linear_velocity - marble_vel_last).length()
	marble_vel_last = lv
	# dampen yaw (angular velocity around Y axis)
	var av = Marble.angular_velocity
	av.y = lerp(av.y, 0.0, clamp(marble_yaw_damping * delta, 0.0, 1.0))
	Marble.angular_velocity = av
	# keep the last velocity for next frame impact filtering
	# no audio is triggered here; sound logic lives in _on_marble_body_entered
