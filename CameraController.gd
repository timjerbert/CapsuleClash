extends Node3D

@export_category("Configurables")
@export var cam_v_max : float = 110.0
@export var cam_v_min : float = -75.0
@export var h_sensitivity : float = 0.1
@export var v_sensitivity : float = 0.1
@export var h_acceleration : float = 15.0
@export var v_acceleration : float = 15.0
@export var follow_speed : float = 6.0

var camrot_h : float = 0.0
var camrot_v : float = 0.0

@onready var player = $".."
@onready var h_rotation = $HRotation
@onready var v_rotation = $HRotation/VRotation

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	var target_pos: Vector3 = player.get_node("Marble").global_position
	var t: float = clamp(delta * follow_speed, 0.0, 1.0)
	global_position = global_position.lerp(target_pos, t)
	camrot_v = clamp(camrot_v, cam_v_min, cam_v_max)
	h_rotation.rotation_degrees.y = lerp(h_rotation.rotation_degrees.y,camrot_h,delta*h_acceleration)
	v_rotation.rotation_degrees.x = lerp(v_rotation.rotation_degrees.x,camrot_v,delta*v_acceleration)
	rotation_degrees.z = 0

func _input(event):
	if event is InputEventMouseMotion:
		camrot_h+=-event.relative.x*h_sensitivity
		camrot_v+=-event.relative.y*v_sensitivity
