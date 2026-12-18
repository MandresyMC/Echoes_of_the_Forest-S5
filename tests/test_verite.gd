extends Node
## Tests du minijeu du sanctuaire (trois portes, trois flammes) et de l'accueil.
##   godot --headless --path . res://tests/test_verite.tscn

var _echecs := 0
const SCENE := "res://scenes/minijeux/minijeu_verite.tscn"


func _ready() -> void:
	Engine.time_scale = 10.0
	GameState.reinitialiser()

	# --- Écran de bienvenue ---
	verifier(ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/accueil.tscn",
			"le jeu démarre sur l'accueil")
	var accueil: Node = load("res://scenes/accueil.tscn").instantiate()
	add_child(accueil)
	verifier(accueil.get_node("%Titre").text == "ECHOES OF THE FOREST", "titre en gros")
	var play: Button = accueil.get_node("%Play")
	verifier(play.text == "PLAY", "bouton PLAY")
	verifier(play.get_global_rect().position.y > 500, "bouton en bas de l'écran")
	accueil.queue_free()

	# --- Échec : trois erreurs éteignent les trois flammes ---
	var jeu: Node = load(SCENE).instantiate()
	add_child(jeu)
	verifier(jeu.porte_actuelle() == 0 and jeu.flammes() == 3, "porte 1, 3 flammes")
	verifier(jeu.symboles_affiches().size() == 3, "3 symboles à la porte 1")
	var faux: int = (jeu.indice_bonne_reponse() + 1) % 3
	var resultats: Array = []
	jeu.fini.connect(func(reussi, score): resultats.append([reussi, score]))
	jeu._choisir(faux)
	verifier(jeu.flammes() == 2 and jeu.porte_actuelle() == 0, "une erreur éteint une flamme")
	jeu._choisir(faux)
	jeu._choisir(faux)
	verifier(jeu.flammes() == 0, "trois erreurs : plus de flamme")
	verifier(resultats == [[false, 0]], "défi raté après trois erreurs")
	jeu.queue_free()

	# --- Réussite : les trois portes, avec 3, 4 puis 5 symboles ---
	GameState.reinitialiser()
	jeu = load(SCENE).instantiate()
	add_child(jeu)
	resultats = []
	jeu.fini.connect(func(reussi, score): resultats.append([reussi, score]))
	var attendus := [["larme", 3], ["cloche", 4], ["medaillon", 5]]
	for p in 3:
		verifier(jeu.porte_actuelle() == p, "porte %d" % (p + 1))
		var symboles: Array = jeu.symboles_affiches()
		verifier(symboles.size() == attendus[p][1], "%d symboles à la porte %d" % [attendus[p][1], p + 1])
		verifier(symboles[jeu.indice_bonne_reponse()] == attendus[p][0], "bonne réponse porte %d" % (p + 1))
		if p == 1:
			jeu._choisir((jeu.indice_bonne_reponse() + 1) % symboles.size())  # une erreur
		jeu._choisir(jeu.indice_bonne_reponse())
		# Attend la porte suivante (ou la fin), sans dépendre de la vitesse du PC.
		var limite := Time.get_ticks_msec() + 5000
		while (jeu._occupe and resultats.is_empty()) and Time.get_ticks_msec() < limite:
			await get_tree().process_frame
	verifier(resultats == [[true, 2]], "réussi avec 2 flammes restantes")
	verifier(GameState.fragment_3, "fragment 3 obtenu")
	jeu.queue_free()

	# Les symboles changent de place d'une partie à l'autre.
	var ordres := {}
	for i in 12:
		var essai: Node = load(SCENE).instantiate()
		add_child(essai)
		ordres[str(essai.symboles_affiches())] = true
		essai.free()
	verifier(ordres.size() > 1, "symboles mélangés")

	GameState.reinitialiser()
	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	get_tree().quit(1 if _echecs else 0)


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
