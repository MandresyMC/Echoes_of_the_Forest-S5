extends Node
## Tests des lieux dessinés sur la carte (Sortie).
##   godot --headless --path . res://tests/test_sortie.tscn

var _echecs := 0


func _ready() -> void:
	GameState.reinitialiser()
	var scene: PackedScene = load("res://scenes/sortie.tscn")

	# Lieu verrouillé : image grise.
	var foret = scene.instantiate()
	foret.sprite_id = "foret"
	foret.drapeau_requis = "fragment_test"
	add_child(foret)
	verifier(foret.a_sprite(), "la forêt a une image")
	verifier(foret.est_verrouillee(), "forêt verrouillée sans le drapeau")
	verifier(foret.texture_affichee() == Sprites.texture_grise("foret"), "verrouillée = image grise")

	# Le drapeau arrive : l'image retrouve ses couleurs.
	GameState.poser_drapeau("fragment_test")
	verifier(not foret.est_verrouillee(), "forêt ouverte avec le drapeau")
	verifier(foret.texture_affichee() == Sprites.texture("foret"), "ouverte = image en couleurs")

	# Lieu toujours ouvert (pas de drapeau requis) : en couleurs.
	var village = scene.instantiate()
	village.sprite_id = "village"
	add_child(village)
	verifier(village.texture_affichee() == Sprites.texture("village"), "village en couleurs")

	# Sans sprite_id : ancien rectangle, pas d'image.
	var vide = scene.instantiate()
	add_child(vide)
	verifier(not vide.a_sprite(), "sortie sans image")
	verifier(vide.texture_affichee() == null, "pas de texture sans sprite_id")

	GameState.reinitialiser()
	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	get_tree().quit(1 if _echecs else 0)


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
