extends Node
## Tests du combat contre Bens : touche J, dégâts, interface, victoire et défaite.
##   godot --headless --path . res://tests/test_combat_boss.tscn

var _echecs := 0


func _ready() -> void:
	GameState.reinitialiser()
	for id in ["epine", "flamme_noire"]:
		var grille: Array = Sprites.donnees(id)["animations"]["repos"][0]
		for ligne: String in grille:
			verifier(ligne.length() == grille[0].length(), id + " : lignes de même longueur")
	verifier(Sprites.texture("epine").get_size() == Vector2(7, 14), "épine en 7x14")
	verifier(Sprites.texture("flamme_noire").get_size() == Vector2(10, 12), "flamme noire en 10x12")

	# Un identifiant déjà pris ailleurs afficherait un autre dessin.
	for id: String in Sprites.COMBAT:
		for autres: Dictionary in [Sprites.OBJETS, Sprites.LIEUX, Sprites.INTERFACE]:
			verifier(not autres.has(id), id + " : identifiant unique")

	# Première fois : Bens se transforme, et le combat attend.
	var debut: Node2D = load("res://scenes/combat_boss.tscn").instantiate()
	debut.attaques_auto = false
	add_child(debut)
	verifier(debut._boss.texture == debut.BENS, "Bens avant la transformation")
	await _touche_j()
	verifier(not debut._combat_actif and debut._pv_boss == 100, "pas de combat pendant la transformation")
	await attendre(3.2)
	verifier(debut._boss.texture == debut.BOSS and debut._combat_actif, "Bens est devenu le boss")
	verifier(debut._temps > 59.0, "le chrono part après la transformation")
	verifier(debut._eclat.get_shader_parameter("eclat") == 0.0, "plus d'éclat blanc")
	debut.free()
	verifier(GameState.a_drapeau("transformation_vue"), "transformation montrée une seule fois")

	var combat := _ouvrir()
	await get_tree().process_frame
	await get_tree().process_frame
	var ecran := Rect2(0, 0, 1280, 720)
	verifier(ecran.encloses(combat._barre_boss.get_global_rect()), "barre du boss visible")
	verifier(combat._barre_vies[0].size.x >= 40.0, "vies assez grandes")

	# Trop loin : J ne blesse pas. Tout près : -5 PV.
	await _touche_j()
	verifier(combat._pv_boss == 100, "J trop loin")
	combat._elior.position = Vector2(690, 390)
	await _touche_j()
	verifier(combat._pv_boss == 95 and combat._barre_boss.value == 95, "J enlève 5 PV")
	await _touche_j()
	verifier(combat._pv_boss == 95, "pas deux coups à la fois")
	combat.free()

	# Épines du sol : on est blessé en restant, pas en s'écartant.
	combat = _ouvrir()
	await combat._attaque_epines_sol()
	verifier(combat._vies == 5, "épines du sol : -½ cœur")
	combat.free()
	combat = _ouvrir()
	combat._attaque_epines_sol()
	combat._elior.position.x -= 130.0
	await attendre(1.3)
	verifier(combat._vies == 6, "épines du sol évitées")
	combat.free()

	# Expulsion : une épine qui vient droit sur Elior le touche, même au plus près ;
	# entre deux épines, il n'a rien.
	for cas in [[0.0, 5, "touché"], [0.5, 6, "évitée entre deux épines"]]:
		combat = _ouvrir()
		combat._attaque_epines_circulaires()
		# Le premier angle est tiré au hasard : on place Elior par rapport à une épine.
		var epine := _epine_vers_elior(combat)
		var angle: float = epine.rotation - PI / 2.0 + cas[0] * TAU / combat.NOMBRE_EPINES
		combat._elior.position = combat._boss.position + Vector2.from_angle(angle) * 300.0
		combat.set_physics_process(false)
		await attendre(2.2)
		verifier(combat._vies == cas[1], "expulsion : " + cas[2])
		combat.free()

	# Flamme noire : -1 cœur, ou rien si on bouge.
	combat = _ouvrir()
	await combat._attaque_flamme()
	verifier(combat._vies == 4, "flamme : -1 cœur")
	combat.free()
	combat = _ouvrir()
	combat._attaque_flamme()
	await attendre(0.6)
	combat._elior.position.y = 620.0
	await attendre(2.2)
	verifier(combat._vies == 6, "flamme évitée")

	# Défaite : plus de vie, le combat s'arrête.
	combat._subir_degats(6, "")
	verifier(not combat._combat_actif and combat._pv_boss == 100, "défaite")
	combat.free()

	# Victoire : 20 coups, Bens disparaît et le dialogue commence.
	combat = _ouvrir()
	combat._elior.position = Vector2(690, 390)
	for i in 20:
		combat._elior.position = Vector2(690, 390)
		combat._attaque_prete = true
		await _touche_j()
		if i == 4:
			verifier(combat._recul > 0.0 and not combat._en_rage(), "repoussé à 75 PV")
			await attendre(0.6)
			verifier(combat._elior.position.x < 500.0, "Elior recule")
		if i == 9:
			verifier(combat._en_rage(), "rage à 50 PV")
	verifier(combat._pv_boss == 0 and not combat._combat_actif, "20 coups : victoire")
	await attendre(2.2)
	verifier(not is_instance_valid(combat._boss), "Bens a disparu")
	verifier(Dialogue.actif, "dialogue d'Elior")

	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	get_tree().quit(1 if _echecs else 0)


## Un combat dont les attaques au hasard sont coupées : le test lance les siennes.
func _ouvrir() -> Node2D:
	var combat: Node2D = load("res://scenes/combat_boss.tscn").instantiate()
	combat.attaques_auto = false
	add_child(combat)
	return combat


func _epine_vers_elior(combat: Node2D) -> Sprite2D:
	var meilleure: Sprite2D = null
	for enfant in combat.get_children():
		if enfant is Sprite2D and enfant.texture == Sprites.texture("epine"):
			if meilleure == null or enfant.position.x < meilleure.position.x:
				meilleure = enfant
	return meilleure


func _touche_j() -> void:
	for appui in [true, false]:
		var touche := InputEventKey.new()
		touche.physical_keycode = KEY_J
		touche.pressed = appui
		Input.parse_input_event(touche)
		await get_tree().process_frame


func attendre(secondes: float) -> void:
	await get_tree().create_timer(secondes).timeout


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
