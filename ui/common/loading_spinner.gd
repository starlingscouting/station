class_name StarlingUILoadingSpinner
extends Control

@export_group("Settings")
@export var ring_radius: float = 20.0
@export var ring_thickness: float = 4.0
@export var ring_color: Color = Color("b7b7b7ff")
@export var orb_color: Color = Color("#FFFFFF")
@export var orb_radius: float = 8.0
@export var rotations_per_second: float = 0.5

var current_angle: float = 0.0


func _process(delta: float) -> void:
	current_angle += TAU * rotations_per_second * delta
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size / 2.0
	
	draw_arc(
		center,
		ring_radius,
		0.0,
		TAU,
		64,
		ring_color,
		ring_thickness,
		true
	)
	
	var orb_x: float = center.x + cos(current_angle) * ring_radius
	var orb_y: float = center.y + sin(current_angle) * ring_radius
	var orb_position: Vector2 = Vector2(orb_x, orb_y)
	
	draw_line(
		center,
		orb_position,
		ring_color - Color(0, 0, 0, 0.5),
		ring_thickness / 2.0
	)
	draw_circle(center,
		ring_thickness,
		ring_color - Color(0, 0, 0, 0.4)
	)
	draw_circle(
		orb_position,
		orb_radius,
		orb_color
	)