extends CanvasLayer
## Boîte de dialogue globale (autoload « Dialogue »).
##
## Usage :
##   await Dialogue.jouer("id_du_dialogue")        # lit res://dialogues/dialogues.json
##   await Dialogue.dire("Nom", "Une réplique")    # réplique rapide, sans fichier
##
## Les répliques se modifient dans dialogues/dialogues.json, sans toucher au code.

signal dialogue_fini

const FICHIER := "res://dialogues/dialogues.json"
## Portrait affiché à gauche de la boîte : nom de celui qui parle -> dessin.
## Un nom absent de la liste n'a pas de portrait.
const PORTRAITS := {
	"Narrateur": "lanterne",
	"Elior": "elior",
	"Mira": "mira",
	"Orven": "orven",
	"Nox": "nox",
	"Bens": "bens",
	"Clé ancienne": "cle",
	"Cloche d'argent": "cloche",
	"Médaillon rouge": "medaillon",
	"Symbole Lune": "lune",
	"Symbole Feuille": "feuille",
	"Symbole Pierre": "pierre",
	"Symbole Soleil": "soleil",
	"Symbole Larme": "larme",
}

## Vrai pendant qu'un dialogue est affiché : le joueur ne peut pas bouger.
var actif := false

var _donnees: Dictionary = {}
var _lignes: Array = []
var _index := 0
var _effets: Dictionary = {}
var _panneau: PanelContainer
var _label_nom: Label
var _label_texte: Label
var _portrait: TextureRect
var _fleche: TextureRect
var _tween: Tween


func _ready() -> void:
	layer = 50
	_charger()
	_construire()
	_panneau.visible = false


func jouer(id: String) -> void:
	if not _donnees.has(id):
		push_warning("Dialogue introuvable : " + id)
		return
	var d: Dictionary = _donnees[id]
	await _jouer_donnees(d.get("nom", ""), d.get("lignes", []), d)


func dire(nom: String, texte: String) -> void:
	await _jouer_donnees(nom, [texte], {})


func _jouer_donnees(nom: String, lignes: Array, effets: Dictionary) -> void:
	if actif or lignes.is_empty():
		return
	actif = true
	_lignes = lignes
	_effets = effets
	_index = 0
	_label_nom.text = nom
	_label_nom.visible = nom != ""
	var dessin: String = PORTRAITS.get(nom, "")
	_portrait.texture = Sprites.texture(dessin) if dessin != "" else null
	_portrait.get_parent().visible = _portrait.texture != null
	_panneau.visible = true
	_afficher_ligne()
	await dialogue_fini


## Le dessin affiché en portrait (null s'il n'y en a pas).
func portrait_affiche() -> Texture2D:
	return _portrait.texture if _portrait.get_parent().visible else null


func _afficher_ligne() -> void:
	var texte := str(_lignes[_index])
	_label_texte.text = texte
	_label_texte.visible_ratio = 0.0
	_fleche.visible = false
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_label_texte, "visible_ratio", 1.0, maxf(0.2, texte.length() * 0.02))
	_tween.tween_callback(_montrer_fleche)


## La réplique est entièrement écrite : la flèche clignote.
func _montrer_fleche() -> void:
	_fleche.visible = true


func _input(event: InputEvent) -> void:
	if not actif:
		return
	if event.is_action_pressed("interagir"):
		get_viewport().set_input_as_handled()
		if _label_texte.visible_ratio < 1.0:
			_tween.kill()
			_label_texte.visible_ratio = 1.0
			_montrer_fleche()
		else:
			_index += 1
			if _index >= _lignes.size():
				_terminer()
			else:
				_afficher_ligne()


func _terminer() -> void:
	_panneau.visible = false
	actif = false
	# Effets facultatifs décrits dans le fichier JSON.
	if _effets.has("pose_drapeau"):
		GameState.poser_drapeau(str(_effets["pose_drapeau"]))
	dialogue_fini.emit()


func _charger() -> void:
	if not FileAccess.file_exists(FICHIER):
		push_warning("Fichier de dialogues introuvable : " + FICHIER)
		return
	var fichier := FileAccess.open(FICHIER, FileAccess.READ)
	var resultat = JSON.parse_string(fichier.get_as_text())
	if resultat is Dictionary:
		_donnees = resultat
	else:
		push_error("dialogues.json est invalide : vérifiez les virgules et les guillemets.")


## Boîte en bas de l'écran : cadre pixel art, portrait à gauche, nom et texte
## à droite, flèche qui clignote en bas à droite.
func _construire() -> void:
	_panneau = PanelContainer.new()
	_panneau.add_theme_stylebox_override("panel", Style.cadre())
	add_child(_panneau)
	_panneau.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_panneau.offset_left = 40
	_panneau.offset_right = -40
	_panneau.offset_top = -200
	_panneau.offset_bottom = -24
	_panneau.grow_vertical = Control.GROW_DIRECTION_BEGIN

	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 20)
	_panneau.add_child(ligne)

	# Portrait dans un petit cadre à lui.
	var cadre_portrait := PanelContainer.new()
	cadre_portrait.add_theme_stylebox_override("panel", Style.cadre(Color(1.25, 1.25, 1.25), 8))
	cadre_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ligne.add_child(cadre_portrait)
	_portrait = TextureRect.new()
	_portrait.custom_minimum_size = Vector2(96, 96)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cadre_portrait.add_child(_portrait)

	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 4)
	boite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ligne.add_child(boite)

	_label_nom = Label.new()
	_label_nom.add_theme_font_size_override("font_size", 24)
	_label_nom.add_theme_color_override("font_color", Style.VERT)
	boite.add_child(_label_nom)

	_label_texte = Label.new()
	_label_texte.add_theme_font_size_override("font_size", 24)
	_label_texte.add_theme_color_override("font_color", Color.WHITE)
	_label_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label_texte.custom_minimum_size = Vector2(0, 70)
	_label_texte.size_flags_vertical = Control.SIZE_EXPAND_FILL
	boite.add_child(_label_texte)

	# Flèche « appuie pour continuer » : clignote en boucle.
	_fleche = TextureRect.new()
	_fleche.texture = Sprites.texture("fleche")
	_fleche.custom_minimum_size = Vector2(28, 16)
	_fleche.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fleche.size_flags_horizontal = Control.SIZE_SHRINK_END
	_fleche.visible = false
	boite.add_child(_fleche)
	var clignote := create_tween().set_loops()
	clignote.tween_property(_fleche, "modulate:a", 0.2, 0.4)
	clignote.tween_property(_fleche, "modulate:a", 1.0, 0.4)
