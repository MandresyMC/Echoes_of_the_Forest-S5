extends Node
## Tests des PNJ dessinés en pixel art.
##   godot --headless --path . res://tests/test_pnj.tscn

var _echecs := 0


func _ready() -> void:
	var scene: PackedScene = load("res://scenes/pnj.tscn")

	# Avec un sprite_id connu : un Sprite2D est créé, agrandi x3.
	var mira = scene.instantiate()
	mira.sprite_id = "mira"
	add_child(mira)
	verifier(mira.a_sprite(), "Mira a un sprite")
	verifier(mira.has_node("Sprite"), "noeud Sprite créé")
	if mira.has_node("Sprite"):
		var sprite: Sprite2D = mira.get_node("Sprite")
		verifier(sprite.scale == Vector2(3, 3), "sprite agrandi x3")
		# Respiration : le sprite ne bouge que de 0 ou 1 pixel d'art (3 px écran).
		var base: float = sprite.position.y
		var hauteurs := {}
		for i in 40:
			mira._process(0.05)
			hauteurs[sprite.position.y - base] = true
		verifier(hauteurs.size() == 2, "deux hauteurs de respiration")
		for h in hauteurs:
			verifier(h == 0.0 or h == -3.0, "respiration de 1 pixel (%s)" % h)

	# Sans sprite_id : l'ancien dessin reste, aucun Sprite créé.
	var vide = scene.instantiate()
	add_child(vide)
	verifier(not vide.a_sprite(), "PNJ sans sprite_id")
	verifier(not vide.has_node("Sprite"), "pas de noeud Sprite")
	vide._process(0.1)  # ne doit pas planter

	# Identifiant mal écrit : pas de crash, ancien dessin.
	var faux = scene.instantiate()
	faux.sprite_id = "mirra"
	add_child(faux)
	verifier(not faux.a_sprite(), "sprite_id inconnu ignoré")

	# Objets (borne.tscn) : même mécanisme que les PNJ.
	var bornes: PackedScene = load("res://scenes/borne.tscn")
	var cloche = bornes.instantiate()
	cloche.sprite_id = "cloche"
	add_child(cloche)
	verifier(cloche.a_sprite(), "la cloche a un sprite")
	if cloche.a_sprite():
		verifier(cloche.get_node("Sprite").position == Vector2.ZERO, "objet centré (cercle examiné autour)")
	if mira.a_sprite():
		var bas: float = mira.get_node("Sprite").position.y + 36.0
		verifier(absf(bas - 24.0) <= 3.0, "pieds de Mira posés à y = +24")
	var defi = bornes.instantiate()
	add_child(defi)
	verifier(not defi.a_sprite(), "la borne Défi garde sa forme")

	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	get_tree().quit(1 if _echecs else 0)


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
