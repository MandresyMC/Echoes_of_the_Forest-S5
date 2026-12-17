class_name PixelArt
## Transforme un dessin écrit en texte en image utilisable par Godot.
##
## Un dessin est une grille : une liste de lignes de même longueur.
## Chaque lettre est un pixel, et la palette dit quelle couleur elle représente.
## Le point « . » est un pixel transparent.
##
##   const PALETTE := {"V": Color("3E8E1F"), "N": Color("222E76")}
##   const GRILLE := [
##       ".VV.",
##       "VNNV",
##   ]
##   var texture := PixelArt.vers_texture(GRILLE, PALETTE)


## Grille + palette -> Image (pixels bruts, en mémoire).
static func vers_image(grille: PackedStringArray, palette: Dictionary) -> Image:
	var hauteur := grille.size()
	var largeur := grille[0].length() if hauteur > 0 else 0
	var image := Image.create(maxi(largeur, 1), maxi(hauteur, 1), false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	for y in hauteur:
		var ligne := grille[y]
		if ligne.length() != largeur:
			push_warning("PixelArt : la ligne %d n'a pas la même longueur que la première." % y)
		for x in mini(ligne.length(), largeur):
			var lettre := ligne[x]
			if lettre == ".":
				continue
			if not palette.has(lettre):
				push_warning("PixelArt : lettre « %s » absente de la palette." % lettre)
				continue
			image.set_pixel(x, y, palette[lettre])
	return image


## Copie de l'image en niveaux de gris (même transparence).
## Sert aux lieux verrouillés de la carte : la forêt « a perdu ses couleurs ».
static func en_gris(image: Image) -> Image:
	var copie := image.duplicate() as Image
	for y in copie.get_height():
		for x in copie.get_width():
			var c := copie.get_pixel(x, y)
			# Luminance : l'œil voit le vert plus clair que le rouge, et le bleu plus sombre.
			var l := c.r * 0.299 + c.g * 0.587 + c.b * 0.114
			copie.set_pixel(x, y, Color(l, l, l, c.a))
	return copie


## Grille + palette -> ImageTexture (ce qu'un Sprite2D sait afficher).
static func vers_texture(grille: PackedStringArray, palette: Dictionary) -> ImageTexture:
	return ImageTexture.create_from_image(vers_image(grille, palette))


## Plusieurs animations -> SpriteFrames (ce qu'un AnimatedSprite2D sait jouer).
## animations = { "repos": [grille], "marche": [grille1, grille2, grille3] }
static func vers_frames(animations: Dictionary, palette: Dictionary, fps := 6.0) -> SpriteFrames:
	var frames := SpriteFrames.new()
	# Un SpriteFrames neuf contient une animation « default » vide : on la retire.
	frames.remove_animation("default")
	for nom in animations:
		frames.add_animation(nom)
		frames.set_animation_speed(nom, fps)
		frames.set_animation_loop(nom, true)
		for grille in animations[nom]:
			frames.add_frame(nom, vers_texture(PackedStringArray(grille), palette))
	return frames
