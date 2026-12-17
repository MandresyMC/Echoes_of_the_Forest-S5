extends Node
## Tests des sons du minijeu Echoes of Nature.
##   godot --headless --path . res://tests/test_melodie.tscn

var _echecs := 0
var _notes: Array[int] = []
var _lumiere_vue := false


func _ready() -> void:
	Engine.time_scale = 10.0  # le minijeu attend avec des minuteurs : on accélère
	var jeu = load("res://scenes/minijeux/minijeu_melodie.tscn").instantiate()
	add_child(jeu)
	jeu.note_jouee.connect(func(i): _notes.append(i))

	# Manche 1 : son + lumière, une note par symbole de la séquence.
	await _observer_demo(jeu)
	verifier(_notes == jeu._sequence, "manche 1 : une note par symbole, dans l'ordre")
	verifier(_lumiere_vue, "manche 1 : les symboles s'allument")

	# Manche 3 : son seul.
	jeu._manche = 2
	jeu._sequence.assign([0, 1, 2, 1, 0])
	_notes.clear()
	_lumiere_vue = false
	jeu._montrer()
	await _observer_demo(jeu)
	verifier(_notes == [0, 1, 2, 1, 0], "manche 3 : les notes sont jouées")
	verifier(not _lumiere_vue, "manche 3 : rien ne s'allume pendant la démonstration")
	verifier("Écoute" in jeu._message.text or "à toi" in jeu._message.text, "manche 3 : message")

	# Le clic du joueur sonne et s'allume, même en manche 3.
	_notes.clear()
	jeu._choisir(0)
	verifier(_notes == [0], "le clic du joueur joue sa note")
	verifier(jeu._boutons[0].allume, "le clic du joueur allume le symbole")

	Engine.time_scale = 1.0
	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	get_tree().quit(1 if _echecs else 0)


## Attend la fin de la démonstration en regardant, à chaque image, si un symbole brille.
func _observer_demo(jeu) -> void:
	await get_tree().process_frame
	while not jeu._ecoute:
		for bouton in jeu._boutons:
			_lumiere_vue = _lumiere_vue or bouton.allume
		await get_tree().process_frame


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
