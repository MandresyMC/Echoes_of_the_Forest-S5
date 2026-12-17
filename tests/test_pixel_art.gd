extends SceneTree
## Tests du convertisseur pixel art.
## Lancer : godot --headless --path . --script tests/test_pixel_art.gd

var _echecs := 0


func _init() -> void:
	var palette := {"R": Color.RED, "B": Color.BLUE}

	# Une grille 2x2 : chaque lettre devient un pixel, "." est transparent.
	var image := PixelArt.vers_image(PackedStringArray(["R.", ".B"]), palette)
	verifier(image.get_width() == 2 and image.get_height() == 2, "image de 2x2")
	verifier(image.get_pixel(0, 0) == Color.RED, "R donne du rouge")
	verifier(image.get_pixel(1, 0).a == 0.0, ". est transparent")
	verifier(image.get_pixel(1, 1) == Color.BLUE, "B donne du bleu")

	# Une lettre absente de la palette ne fait pas planter : pixel transparent.
	var inconnue := PixelArt.vers_image(PackedStringArray(["X"]), palette)
	verifier(inconnue.get_pixel(0, 0).a == 0.0, "lettre inconnue = transparent")

	verifier(PixelArt.vers_texture(PackedStringArray(["R"]), palette) is ImageTexture, "texture créée")

	# Animations : un SpriteFrames avec une animation par clé.
	var g := PackedStringArray(["R"])
	var frames := PixelArt.vers_frames({"repos": [g], "marche": [g, g, g]}, palette)
	verifier(frames.has_animation("repos"), "animation repos")
	verifier(frames.has_animation("marche"), "animation marche")
	verifier(frames.get_frame_count("marche") == 3, "marche a 3 images")
	verifier(not frames.has_animation("default"), "pas d'animation default inutile")

	# Registre : un identifiant inconnu renvoie du vide, sans crash.
	verifier(Sprites.donnees("inconnu").is_empty(), "donnees inconnues vides")
	verifier(Sprites.texture("inconnu") == null, "texture inconnue = null")
	verifier(Sprites.texture("") == null, "id vide = null")

	# Dessins du jeu : toutes les grilles ont la bonne taille.
	for id in Sprites.ids():
		var d := Sprites.donnees(id)
		for nom in d["animations"]:
			for grille in d["animations"][nom]:
				var largeur: int = grille[0].length()
				var regulier := true
				for ligne in grille:
					regulier = regulier and ligne.length() == largeur
				verifier(regulier, "%s/%s : lignes de même longueur" % [id, nom])
	verifier(Sprites.texture("elior").get_size() == Vector2(16, 24), "Elior fait 16x24")
	for id in ["mira", "orven", "nox"]:
		verifier(Sprites.texture(id) != null, "dessin de " + id)
	for id in ["cloche", "medaillon", "cle", "feuille", "lune", "pierre", "soleil", "larme"]:
		var tex := Sprites.texture(id)
		verifier(tex != null and tex.get_size() == Vector2(12, 12), "objet %s en 12x12" % id)

	# Lieux de la carte : 40x24, avec une version grise pour « verrouillé ».
	for id in ["village", "foret", "sanctuaire"]:
		var tex := Sprites.texture(id)
		verifier(tex != null and tex.get_size() == Vector2(40, 24), "lieu %s en 40x24" % id)
		var grise := Sprites.texture_grise(id)
		verifier(grise != null and grise.get_size() == Vector2(40, 24), "lieu %s en gris" % id)
	verifier(Sprites.texture_grise("inconnu") == null, "gris inconnu = null")

	# en_gris : chaque pixel devient un gris, la transparence est gardée.
	var couleurs := PixelArt.vers_image(PackedStringArray(["RB."]), palette)
	var gris := PixelArt.en_gris(couleurs)
	var p0 := gris.get_pixel(0, 0)
	verifier(is_equal_approx(p0.r, p0.g) and is_equal_approx(p0.g, p0.b), "rouge devenu gris")
	verifier(p0.a == 1.0 and gris.get_pixel(2, 0).a == 0.0, "transparence gardée")
	verifier(couleurs.get_pixel(0, 0) == Color.RED, "l'image d'origine n'est pas modifiée")

	# Filtre Nearest (0) : sans lui, les pixels agrandis deviennent flous.
	verifier(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter") == 0,
			"filtre de texture Nearest")

	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	quit(1 if _echecs else 0)


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
