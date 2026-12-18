extends Node
## Lance une scène du jeu, attend un peu, puis enregistre une capture d'écran.
## godot --path . res://tests/capture.tscn -- <scene.tscn> <fichier.png> [drapeau ...]
## Les drapeaux donnés après le fichier sont posés avant (ex. : fragment_1).


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	for drapeau in args.slice(2):
		GameState.poser_drapeau(drapeau)
	GameState.lanterne_allumee = GameState.a_drapeau("lanterne")
	var scene: PackedScene = load(args[0])
	add_child(scene.instantiate())
	await get_tree().create_timer(1.5).timeout
	get_viewport().get_texture().get_image().save_png(args[1])
	get_tree().quit()
