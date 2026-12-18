extends Node
## Tests de la lanterne (lieux sombres).
##   godot --headless --path . res://tests/test_lanterne.tscn

var _echecs := 0


func _ready() -> void:
	for lieu in [["res://scenes/lieu_2_foret.tscn", "foret", "melodie"],
			["res://scenes/lieu_3_sanctuaire.tscn", "sanctuaire", "verite"]]:
		await _tester_lieu_sombre(lieu[0], lieu[1], lieu[2])

	# Un lieu clair éteint la lanterne et n'a pas de voile.
	GameState.reinitialiser()
	GameState.poser_drapeau("vu_village")
	GameState.lanterne_allumee = true
	var village := await _ouvrir("res://scenes/lieu_1_village.tscn")
	verifier(not village.has_node("Obscurite"), "village clair")
	verifier(not GameState.lanterne_allumee, "lanterne éteinte au village")
	await _touche_l()
	verifier(not GameState.lanterne_allumee, "L sans effet au village")
	village.free()

	GameState.reinitialiser()
	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	get_tree().quit(1 if _echecs else 0)


func _tester_lieu_sombre(chemin: String, nom: String, minijeu: String) -> void:
	GameState.reinitialiser()
	GameState.poser_drapeau("vu_" + nom)
	var lieu := await _ouvrir(chemin)
	verifier(lieu.has_node("Obscurite"), nom + " : il fait noir")
	verifier(GameState.trop_sombre, nom + " : lanterne éteinte à l'arrivée")
	verifier(lieu._label_aide.text.begins_with("L :"), nom + " : aide de la touche L")

	# Dans le noir : ni examen, ni conversation, ni défi.
	for enfant in lieu.get_children():
		if enfant is Interactif:
			var avant := GameState.drapeaux.duplicate()
			enfant.interagir()
			verifier(Dialogue.actif, "%s : %s répond dans le noir" % [nom, enfant.name])
			await _passer_dialogue()
			verifier(GameState.drapeaux == avant, "%s : %s inutilisable" % [nom, enfant.name])

	await _touche_l()
	verifier(GameState.lanterne_allumee and not GameState.trop_sombre, nom + " : L allume")
	lieu.get_node("Element1").interagir()
	await _passer_dialogue()
	verifier(GameState.a_drapeau(lieu.get_node("Element1").drapeau_examine), nom + " : examen éclairé")
	await _touche_l()
	verifier(GameState.trop_sombre, nom + " : L éteint")
	await _touche_l()
	lieu.free()

	# Défi raté : on revient avec la lanterne encore allumée.
	GameState.enregistrer_minijeu(minijeu, false, 0)
	lieu = await _ouvrir(chemin)
	verifier(lieu.has_node("Obscurite") and not GameState.trop_sombre, nom + " : retour après un échec")
	lieu.free()

	# Défi réussi : le voile se dissipe, et le lieu reste clair ensuite.
	GameState.enregistrer_minijeu(minijeu, true, 1)
	Engine.time_scale = 5.0
	lieu = await _ouvrir(chemin)
	verifier(not GameState.trop_sombre, nom + " : on voit après la réussite")
	for i in 600:
		if Dialogue.actif:
			break
		await get_tree().process_frame
	verifier(Dialogue.actif, nom + " : dialogue de réussite")
	await _passer_dialogue()
	Engine.time_scale = 1.0
	verifier(not lieu.has_node("Obscurite"), nom + " : voile dissipé")
	lieu.free()
	lieu = await _ouvrir(chemin)
	verifier(not lieu.has_node("Obscurite") and not GameState.trop_sombre, nom + " : reste clair")
	lieu.free()


func _ouvrir(chemin: String) -> Node:
	var lieu: Node = load(chemin).instantiate()
	add_child(lieu)
	for i in 3:
		await get_tree().process_frame
	return lieu


func _touche_l() -> void:
	await _appuyer(KEY_L)


func _appuyer(code: Key) -> void:
	for appui in [true, false]:
		var touche := InputEventKey.new()
		touche.physical_keycode = code
		touche.pressed = appui
		Input.parse_input_event(touche)
		await get_tree().process_frame
	await get_tree().process_frame


func _passer_dialogue() -> void:
	for i in 200:
		if not Dialogue.actif:
			return
		await _appuyer(KEY_E)
	verifier(false, "dialogue qui ne se ferme pas")


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
