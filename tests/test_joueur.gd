extends Node
## Tests de l'animation d'Elior.
## Lancé comme une scène (et non avec --script) pour que les autoloads existent :
##   godot --headless --path . res://tests/test_joueur.tscn

var _echecs := 0


func _ready() -> void:
	var joueur = load("res://scenes/joueur.tscn").instantiate()
	add_child(joueur)
	var sprite: AnimatedSprite2D = joueur.get_node("Sprite")

	verifier(sprite.sprite_frames != null, "Elior a ses animations")
	verifier(sprite.sprite_frames.has_animation("marche"), "animation marche présente")

	joueur.maj_animation(Vector2(100, 0))
	verifier(sprite.animation == "marche", "marche quand il avance")
	verifier(sprite.flip_h == false, "regarde à droite")

	joueur.maj_animation(Vector2(-100, 0))
	verifier(sprite.flip_h == true, "retourné vers la gauche")

	# Vers le bas : il garde sa dernière orientation.
	joueur.maj_animation(Vector2(0, 100))
	verifier(sprite.flip_h == true, "garde l'orientation en vertical")
	verifier(sprite.animation == "marche", "marche aussi en vertical")

	joueur.maj_animation(Vector2.ZERO)
	verifier(sprite.animation == "repos", "repos à l'arrêt")

	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	get_tree().quit(1 if _echecs else 0)


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
