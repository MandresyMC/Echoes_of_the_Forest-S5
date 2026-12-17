extends Node
## Tests de l'interface pixel art : police, dialogues, HUD, trophée.
##   godot --headless --path . res://tests/test_interface.tscn

var _echecs := 0


func _ready() -> void:
	GameState.reinitialiser()

	# Police pixel partout, sans lissage.
	var police := Style.police()
	verifier(police is FontFile, "la police est un FontFile")
	verifier(police.antialiasing == TextServer.FONT_ANTIALIASING_NONE, "police sans lissage")
	verifier(ThemeDB.fallback_font == police, "police utilisée par défaut")
	verifier(police.has_char("é".unicode_at(0)) and police.has_char("ç".unicode_at(0)), "accents présents")
	verifier(ProjectSettings.get_setting("gui/theme/custom_font") == Style.FICHIER_POLICE, "police des Controls")
	verifier(Style.nette(18) == 16 and Style.nette(22) == 24 and Style.nette(34) == 32, "tailles nettes")
	var liga := TextServerManager.get_primary_interface().name_to_tag("liga")
	verifier(police.opentype_feature_overrides.get(liga, 1) == 0, "ligatures désactivées")

	# Cadre pixel art : texture agrandie x4, coins de 16 px.
	var cadre := Style.cadre()
	verifier(cadre is StyleBoxTexture, "cadre = StyleBoxTexture")
	verifier(cadre.texture.get_size() == Vector2(48, 48), "cadre agrandi x4")
	verifier(cadre.texture_margin_left == 16.0, "coins de 16 px")

	# Nouveaux dessins.
	for id in ["trophee", "cristal", "cristal_vide", "lanterne", "touche_e"]:
		verifier(Sprites.texture(id) != null, "dessin " + id)

	# Dialogue : portrait de celui qui parle.
	Dialogue.dire("Mira", "Bonjour.")
	verifier(Dialogue.portrait_affiche() == Sprites.texture("mira"), "portrait de Mira")
	Dialogue._terminer()
	Dialogue.dire("Narrateur", "Il était une fois.")
	verifier(Dialogue.portrait_affiche() == Sprites.texture("lanterne"), "lanterne du narrateur")
	Dialogue._terminer()
	Dialogue.dire("", "Ce passage est fermé.")
	verifier(Dialogue.portrait_affiche() == null, "pas de portrait sans nom")
	Dialogue._terminer()

	# HUD : trois cristaux, allumés selon les fragments.
	var village = load("res://scenes/lieu_1_village.tscn").instantiate()
	add_child(village)
	verifier(village.cristaux_allumes() == 0, "0 cristal allumé au départ")
	GameState.poser_drapeau("fragment_1")
	verifier(village.cristaux_allumes() == 1, "1 cristal allumé avec fragment_1")

	# Borne Défi : trophée gris, puis doré après la réussite.
	var borne = village.get_node("Borne")
	verifier(borne.a_sprite(), "la borne est un trophée")
	verifier(borne.get_node("Sprite").texture == Sprites.texture_grise("trophee"), "trophée gris avant")
	GameState.poser_drapeau("minijeu_souvenirs_reussi")
	verifier(borne.get_node("Sprite").texture == Sprites.texture("trophee"), "trophée doré après")
	village.queue_free()

	GameState.reinitialiser()
	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	get_tree().quit(1 if _echecs else 0)


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
