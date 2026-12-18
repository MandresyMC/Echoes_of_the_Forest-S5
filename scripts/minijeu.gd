class_name Minijeu
extends Node2D
## Classe de base de tous les minijeux.
##
## Contrat : un minijeu est une scène autonome qui hérite de cette classe et
## appelle terminer(reussi, score) quand la partie est finie.
## Le reste (enregistrement du résultat, écran de fin, retour au lieu) est géré ici.
##
## Pour tester un minijeu seul : ouvrez sa scène et lancez-la avec F6.

signal fini(reussi: bool, score: int)

## Nom utilisé si aucun lieu n'a fixé GameState.minijeu_en_cours (test seul).
@export var nom_minijeu := "minijeu"

## Texte de l'écran de résultat en cas de réussite.
var message_reussite := "Défi réussi !"

var _termine := false


func _ready() -> void:
	var quitter := Button.new()
	quitter.text = "Quitter"
	quitter.position = Vector2(16, 12)
	quitter.custom_minimum_size = Vector2(180, 54)
	quitter.add_theme_font_size_override("font_size", 24)
	quitter.pressed.connect(quitter_minijeu)
	add_child(quitter)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var touche := event as InputEventKey
	if not touche.pressed or touche.echo or touche.keycode != KEY_P:
		return
	if not touche.ctrl_pressed and not touche.meta_pressed:
		return
	get_viewport().set_input_as_handled()
	terminer(true, 3)


func quitter_minijeu() -> void:
	if _termine:
		return
	_termine = true
	retour()


func terminer(reussi: bool, score: int) -> void:
	if _termine:
		return
	_termine = true
	var nom := GameState.minijeu_en_cours
	if nom == "":
		nom = nom_minijeu
	GameState.enregistrer_minijeu(nom, reussi, score)
	fini.emit(reussi, score)
	if reussi:
		Musique.fanfare()
	_afficher_resultat(reussi, score)
	await get_tree().create_timer(2.2).timeout
	retour()


func retour() -> void:
	GameState.minijeu_en_cours = ""
	if GameState.lieu_retour != "":
		Transition.aller_vers(GameState.lieu_retour)
	else:
		get_tree().reload_current_scene()


func _afficher_resultat(reussi: bool, score: int) -> void:
	var couche := CanvasLayer.new()
	couche.layer = 20
	add_child(couche)
	var fond := ColorRect.new()
	if reussi:
		fond.color = Color(0.13, 0.18, 0.46, 0.88)
	else:
		fond.color = Color(0.45, 0.12, 0.12, 0.88)
	couche.add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Le message dans un cadre pixel art, au centre de l'écran.
	var centre := CenterContainer.new()
	couche.add_child(centre)
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panneau := PanelContainer.new()
	panneau.add_theme_stylebox_override("panel", Style.cadre(Color.WHITE, 40))
	centre.add_child(panneau)

	var texte := Label.new()
	if reussi:
		texte.text = message_reussite
	else:
		texte.text = "Défi raté…"
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.add_theme_font_size_override("font_size", 48)
	texte.add_theme_color_override("font_color", Color.WHITE)
	panneau.add_child(texte)


## Outils communs : image de fond, cadre de texte, et vérification que le joueur
## peut cliquer.
func poser_fond(image: Texture2D, lucioles := PackedVector2Array(), torches := PackedVector2Array()) -> void:
	add_child(Fond.new(image, lucioles, torches))


## Un cadre centré à la hauteur y, qui s'adapte à son texte. On le remplit avec
## creer_texte(). « largeur » fixe la largeur, pour un texte sur plusieurs lignes.
func creer_bandeau(y: float, marge := 16, largeur := 0.0) -> VBoxContainer:
	var centre := CenterContainer.new()
	centre.position = Vector2(0, y)
	centre.size = Vector2(1280, 0)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centre)
	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 2)
	boite.custom_minimum_size.x = largeur
	boite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Style.creer_panneau(centre, marge).add_child(boite)
	return boite


func creer_texte(bandeau: VBoxContainer, taille_police: int, texte := "", couleur := Style.CREME) -> Label:
	var label := Label.new()
	label.text = texte
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if bandeau.custom_minimum_size.x > 0.0:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", Style.nette(taille_police))
	label.add_theme_color_override("font_color", couleur)
	bandeau.add_child(label)
	return label


func peut_jouer() -> bool:
	return not _termine and not Transition.occupe
