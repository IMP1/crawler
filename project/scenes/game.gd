extends Node3D

@export_category("References")
@export var menu: Control
@export var crawler: Crawler3D
@export var player: Player3D


func _ready() -> void:
	menu.hide()
	crawler._player = player
	crawler.player_entered.connect(player.reparent.bind(crawler))
	crawler.player_exited.connect(player.reparent.bind(self))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"open_menu") and not menu.visible:
		menu.show()
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_tree().paused = true
