class_name Style
## Le style pixel art de l'interface : police pixel et cadre des boîtes.
##
## La police (Pixelify Sans, licence OFL, voir assets/polices/OFL.txt) est
## utilisée partout : GameState la déclare police par défaut au lancement.

const FICHIER_POLICE := "res://assets/polices/PixelifySans.ttf"
## Les pixels du cadre sont agrandis x4 (comme les objets, un peu plus gros).
const ECHELLE_CADRE := 4
## Taille des coins du cadre, en pixels du dessin.
const COINS := 4

const ENCRE := Color("222E76")
const CREME := Color("EFE3C8")
const CONTOUR := Color("FFF8E7")
const VERT := Color("76B729")

static var _police: FontFile
static var _cadres := {}


## La police pixel, réglée pour rester nette : sans lissage ni demi-pixels.
static func police() -> FontFile:
	if _police == null:
		_police = load(FICHIER_POLICE)
		_police.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		_police.hinting = TextServer.HINTING_NONE
		_police.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		# Pas de ligatures : le « fi » de cette police s'affiche mal (« Défi » -> « DéA »).
		var liga := TextServerManager.get_primary_interface().name_to_tag("liga")
		_police.opentype_feature_overrides = {liga: 0}
	return _police


## Taille de texte nette pour la police pixel : un multiple de 8, au moins 16.
## (Entre deux, les pixels des lettres tombent à cheval et se déforment.)
static func nette(taille: int) -> int:
	return maxi(16, roundi(taille / 8.0) * 8)


## Écrit un texte centré dans « largeur », avec un contour clair : il reste
## lisible même par-dessus une image de fond.
static func ecrire(noeud: CanvasItem, position: Vector2, texte: String, largeur: float,
		taille: int, couleur := ENCRE) -> void:
	noeud.draw_string_outline(ThemeDB.fallback_font, position, texte,
			HORIZONTAL_ALIGNMENT_CENTER, largeur, taille, 6, CONTOUR)
	noeud.draw_string(ThemeDB.fallback_font, position, texte,
			HORIZONTAL_ALIGNMENT_CENTER, largeur, taille, couleur)


## Ajoute à « parent » un cadre prêt à recevoir du texte ou des icônes.
## Il laisse passer les clics, pour ne jamais bloquer un bouton du jeu.
static func creer_panneau(parent: Node, marge := 16) -> PanelContainer:
	var panneau := PanelContainer.new()
	var boite: StyleBoxTexture = cadre(Color.WHITE, marge).duplicate()
	boite.content_margin_left = marge + 6  # un peu d'air de chaque côté du texte
	boite.content_margin_right = marge + 6
	panneau.add_theme_stylebox_override("panel", boite)
	panneau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(panneau)
	return panneau


## Boîte en pixel art pour un PanelContainer ou un Button.
## « teinte » éclaircit ou assombrit le cadre (survol d'un bouton…).
static func cadre(teinte := Color.WHITE, marge := 22) -> StyleBoxTexture:
	var cle := "%s_%d" % [teinte.to_html(), marge]
	if _cadres.has(cle):
		return _cadres[cle]
	var d := Sprites.donnees("cadre")
	var image := PixelArt.vers_image(PackedStringArray(d["animations"]["repos"][0]), d["palette"])
	image.resize(image.get_width() * ECHELLE_CADRE, image.get_height() * ECHELLE_CADRE,
			Image.INTERPOLATE_NEAREST)
	var boite := StyleBoxTexture.new()
	boite.texture = ImageTexture.create_from_image(image)
	boite.set_texture_margin_all(COINS * ECHELLE_CADRE)
	boite.set_content_margin_all(marge)
	boite.modulate_color = teinte
	_cadres[cle] = boite
	return boite
