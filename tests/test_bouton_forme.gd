extends Node
## Tests des boutons des minijeux (BoutonForme) avec un sprite.
##   godot --headless --path . res://tests/test_bouton_forme.tscn (scène : les minijeux ont besoin des autoloads)

var _echecs := 0


func _ready() -> void:
	var bouton := BoutonForme.new("carre", Color.WHITE)
	verifier(not bouton.a_sprite(), "sans sprite_id : forme géométrique")
	bouton.sprite_id = "cle"
	verifier(bouton.a_sprite(), "sprite_id connu : sprite")
	bouton.sprite_id = "inconnu"
	verifier(not bouton.a_sprite(), "sprite_id inconnu : forme géométrique")
	bouton.free()

	# Les minijeux utilisent bien les dessins.
	for chemin in ["res://scripts/minijeu_souvenirs.gd", "res://scripts/minijeu_melodie.gd"]:
		var constantes: Dictionary = load(chemin).get_script_constant_map()
		var liste: Array = constantes.get("OBJETS", constantes.get("SYMBOLES"))
		for entree in liste:
			verifier(entree.size() >= 4 and Sprites.texture(entree[3]) != null,
					"%s : %s a un sprite" % [chemin.get_file(), entree])
	# The Light of Truth : chaque symbole des trois portes a un dessin.
	for porte in load("res://scripts/minijeu_verite.gd").PORTES:
		for id in [porte["reponse"]] + porte["leurres"]:
			verifier(Sprites.texture(id) != null, "minijeu_verite : %s a un sprite" % id)

	# Lost Memories : un objet retrouvé doit se distinguer nettement (assombri, estompé).
	var souvenirs: Node = load("res://scenes/minijeux/minijeu_souvenirs.tscn").instantiate()
	add_child(souvenirs)
	var trouve: BoutonForme = souvenirs.get_node("Objet0")
	souvenirs._choisir(trouve, 0)
	verifier(trouve.couleur.v <= 0.5 and trouve.couleur.a < 1.0, "objet retrouvé nettement assombri")
	souvenirs.queue_free()

	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	get_tree().quit(1 if _echecs else 0)


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
