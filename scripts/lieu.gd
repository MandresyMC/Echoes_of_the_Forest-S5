class_name Lieu
extends Node2D
## Scène de base d'un lieu : un écran fixe de 1280 x 720.
## Chaque lieu du jeu est une scène qui utilise ce script.
##
## Le script gère :
##   - les murs autour de l'écran ;
##   - le placement du joueur sur le bon repère à l'arrivée ;
##   - le dialogue d'arrivée et celui qui suit la réussite du minijeu ;
##   - le lancement du minijeu par la borne ;
##   - l'interface : nom du lieu, fragments, objectif, aide d'interaction ;
##   - le passage à la conclusion quand les trois fragments sont réunis.
##
## Repères attendus dans la scène (noeuds nommés) :
##   Joueur  : instance de joueur.tscn
##   Depart  : Marker2D, position par défaut du joueur
##   Borne   : (facultatif) Interactif qui lance le minijeu

const CONCLUSION := "res://scenes/conclusion.tscn"

@export var nom_lieu := "lieu"
@export var titre := "Lieu"
@export var couleur_fond := Color("F3EFE6")
## Image de fond de 320 x 180 pixels, affichée x4 (voir outils/dessiner_fonds.gd).
## Vide : la couleur unie ci-dessus.
@export var fond: Texture2D
## Zones du décor que le joueur ne peut pas traverser (maisons, puits…), en pixels écran.
@export var obstacles: Array[Rect2] = []
## Lumières animées du fond, en pixels de l'image (voir fond.gd).
@export var lucioles: PackedVector2Array = []
@export var torches: PackedVector2Array = []
@export var dialogue_arrivee := ""
@export_file("*.tscn") var minijeu_scene := ""
@export var minijeu_nom := ""
## Dialogue joué une fois après la réussite du minijeu.
@export var dialogue_reussite := ""
## Drapeaux des éléments à examiner avant de pouvoir utiliser la borne.
@export var drapeaux_exploration: PackedStringArray = []
## Lieu plongé dans le noir : il faut la lanterne (touche L) pour y voir,
## jusqu'à la réussite du minijeu.
@export var sombre := false
@export var taille_ecran := Vector2(1280, 720)

var _label_hud: Label
## Les trois cristaux en haut à droite : un par fragment de mémoire.
var _cristaux: Array[TextureRect] = []
var _label_objectif: Label
var _label_aide: Label
var _panneau_aide: PanelContainer
var _obscurite: Obscurite
var _gardien: Sprite2D


func _ready() -> void:
	RenderingServer.set_default_clear_color(couleur_fond)
	_creer_fond()
	_creer_murs()
	_creer_hud()
	_placer_joueur()
	_creer_obscurite()
	if has_node("Borne"):
		get_node("Borne").active.connect(lancer_minijeu)
	GameState.drapeau_pose.connect(_on_drapeau_pose)
	_sequence_arrivee()


func _sequence_arrivee() -> void:
	# Attend la fin du fondu d'ouverture avant de commencer.
	await get_tree().process_frame
	while Transition.occupe:
		await get_tree().process_frame
	if dialogue_arrivee != "" and not GameState.a_drapeau("vu_" + nom_lieu):
		GameState.poser_drapeau("vu_" + nom_lieu)
		await Dialogue.jouer(dialogue_arrivee)
	if dialogue_reussite != "" and GameState.minijeu_reussi(minijeu_nom) \
			and not GameState.a_drapeau("fete_" + nom_lieu):
		if _obscurite:
			# Le défi vient d'être réussi : la lumière revient dans le lieu.
			await _obscurite.dissiper()
		await Dialogue.jouer(dialogue_reussite)
		GameState.poser_drapeau("fete_" + nom_lieu)
	if GameState.nombre_fragments() == 3 and not GameState.game_finished:
		Transition.aller_vers(CONCLUSION, 0.8)


## Lance le minijeu du lieu (appelée par la borne).
func lancer_minijeu() -> void:
	if minijeu_scene == "" or Dialogue.actif or Transition.occupe:
		return
	if GameState.minijeu_reussi(minijeu_nom):
		Dialogue.dire("", "Ce défi est déjà réussi.")
		return
	GameState.minijeu_en_cours = minijeu_nom
	GameState.lieu_retour = scene_file_path
	Transition.aller_vers(minijeu_scene)


func _placer_joueur() -> void:
	var joueur := get_node_or_null("Joueur")
	if joueur == null:
		push_warning("Aucun noeud « Joueur » dans ce lieu.")
		return
	var repere := GameState.point_arrivee
	if repere != "" and has_node(repere):
		joueur.position = get_node(repere).position
	elif has_node("Depart"):
		joueur.position = get_node("Depart").position
	GameState.point_arrivee = ""


func _creer_fond() -> void:
	if fond:
		add_child(Fond.new(fond, lucioles, torches))


func _afficher_gardien_verrouille() -> void:
	if nom_lieu != "carte":
		return
	if _gardien != null:
		_gardien.queue_free()
	var texture := Sprites.texture("gardien")
	if texture == null:
		return
	_gardien = Sprite2D.new()
	_gardien.texture = texture
	var joueur := get_node_or_null("Joueur")
	if joueur == null:
		return
	var echelle := Vector2(54.0 / texture.get_width(), 81.0 / texture.get_height())
	_gardien.scale = echelle
	_gardien.position = joueur.position + Vector2(0, -110)
	_gardien.z_index = 20
	add_child(_gardien)
	await Dialogue.dire("Gardien", "Tsy mahazo miditra ry zandry ah")
	if _gardien != null:
		_gardien.queue_free()
		_gardien = null


## Le voile noir d'un lieu sombre. Il est encore là au retour du minijeu réussi,
## pour se dissiper sous les yeux du joueur ; ensuite le lieu reste clair.
func _creer_obscurite() -> void:
	var reussi := GameState.minijeu_reussi(minijeu_nom)
	if not sombre:
		GameState.lanterne_allumee = false
	elif has_node("Joueur") and not (reussi and GameState.a_drapeau("fete_" + nom_lieu)):
		_obscurite = Obscurite.new(get_node("Joueur"), GameState.lanterne_allumee or reussi)
		add_child(_obscurite)
	GameState.trop_sombre = sombre and not reussi and not GameState.lanterne_allumee


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("lanterne") and not Dialogue.actif and not Transition.occupe:
		basculer_lanterne()


## Allume ou éteint la lanterne (sans effet dans un lieu clair).
func basculer_lanterne() -> void:
	if not sombre or GameState.minijeu_reussi(minijeu_nom):
		return
	GameState.lanterne_allumee = not GameState.lanterne_allumee
	GameState.trop_sombre = not GameState.lanterne_allumee
	_obscurite.eclairer(GameState.lanterne_allumee)


func _creer_murs() -> void:
	var murs := StaticBody2D.new()
	murs.name = "Murs"
	add_child(murs)
	var e := 60.0
	var l := taille_ecran.x
	var h := taille_ecran.y
	var definitions := [
		[Vector2(l / 2.0, -e / 2.0), Vector2(l, e)],
		[Vector2(l / 2.0, h + e / 2.0), Vector2(l, e)],
		[Vector2(-e / 2.0, h / 2.0), Vector2(e, h)],
		[Vector2(l + e / 2.0, h / 2.0), Vector2(e, h)],
	]
	for zone in obstacles:
		definitions.append([zone.get_center(), zone.size])
	for d in definitions:
		var forme := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = d[1]
		forme.shape = rectangle
		forme.position = d[0]
		murs.add_child(forme)


func _creer_hud() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 10
	add_child(couche)
	# Nom du lieu et objectif, dans un cadre en haut à gauche.
	var textes := VBoxContainer.new()
	textes.add_theme_constant_override("separation", 0)
	_creer_panneau(couche, Vector2(12, 8)).add_child(textes)
	_label_hud = _creer_label(textes, 24, Color.WHITE)
	_label_objectif = _creer_label(textes, 16, Style.CREME)
	# Les cristaux, dans un cadre en haut à droite.
	var rangee := HBoxContainer.new()
	rangee.add_theme_constant_override("separation", 8)
	_creer_panneau(couche, Vector2(1280 - 12 - 3 * 40 - 2 * 8 - 2 * 22, 8)).add_child(rangee)
	for i in 3:
		var cristal := TextureRect.new()
		cristal.custom_minimum_size = Vector2(40, 48)  # 10 x 12 pixels, agrandis x4
		cristal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rangee.add_child(cristal)
		_cristaux.append(cristal)
	# L'aide (« E : … »), centrée en haut, visible seulement à portée de quelque chose.
	_panneau_aide = _creer_panneau(couche, Vector2(640, 8))
	_panneau_aide.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_label_aide = _creer_label(_panneau_aide, 24, Color.WHITE)
	_panneau_aide.visible = false
	_maj_hud()


func _creer_panneau(parent: Node, coin: Vector2) -> PanelContainer:
	var panneau := Style.creer_panneau(parent)
	panneau.position = coin
	return panneau


func _creer_label(parent: Node, taille_police: int, couleur: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", Style.nette(taille_police))
	label.add_theme_color_override("font_color", couleur)
	parent.add_child(label)
	return label


func _maj_hud() -> void:
	_label_hud.text = titre
	var trouves := GameState.nombre_fragments()
	for i in _cristaux.size():
		_cristaux[i].texture = Sprites.texture("cristal" if i < trouves else "cristal_vide")
		# Un fragment pas encore trouvé reste éteint sur le cadre sombre.
		_cristaux[i].modulate.a = 1.0 if i < trouves else 0.3
	_label_objectif.text = _texte_objectif()


## Nombre de cristaux allumés dans le HUD.
func cristaux_allumes() -> int:
	var n := 0
	for cristal in _cristaux:
		n += int(cristal.texture == Sprites.texture("cristal"))
	return n


func _texte_objectif() -> String:
	if minijeu_nom == "":
		return "Choisis un lieu ouvert."
	if GameState.minijeu_reussi(minijeu_nom):
		return "Lieu terminé. Retourne à la carte."
	var faits := 0
	for drapeau in drapeaux_exploration:
		faits += int(GameState.a_drapeau(drapeau))
	if faits < drapeaux_exploration.size():
		return "Objectif : examiner les trois éléments (%d/%d)" % [faits, drapeaux_exploration.size()]
	return "Objectif : active la borne « Défi »."


## Indique ce que la touche E fera, quand quelque chose est à portée.
func _process(_delta: float) -> void:
	var joueur := get_node_or_null("Joueur") as Joueur
	var cible: Interactif = null
	if joueur and not Dialogue.actif and not Transition.occupe:
		cible = joueur.cible_proche()
	if GameState.trop_sombre and not Dialogue.actif and not Transition.occupe:
		_label_aide.text = "L : allumer la lanterne"
	elif cible == null:
		_label_aide.text = ""
	elif cible is Pnj:
		_label_aide.text = "E : parler à " + cible.nom_affiche
	else:
		_label_aide.text = "E : examiner « " + cible.libelle + " »"
	_panneau_aide.visible = _label_aide.text != ""
	if _panneau_aide.visible:
		# Reprend la largeur du texte, centrée entre les deux autres cadres.
		_panneau_aide.reset_size()
		_panneau_aide.position = Vector2(roundf(760.0 - _panneau_aide.size.x / 2.0), 8)


func _on_drapeau_pose(_nom: String) -> void:
	_maj_hud()
