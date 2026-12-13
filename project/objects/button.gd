class_name Button3D
extends Area3D

signal pressed(presser: Node3D)


func press(presser: Node3D) -> void:
	pressed.emit(presser)
