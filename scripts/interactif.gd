class_name Interactif
extends Area2D
## Objet avec lequel le joueur interagit (touche E, ou clic quand il est à portée).
## Sert aux éléments à examiner et à la borne d'un minijeu.
## Le signal « active » permet de brancher n'importe quelle action.

signal active

@export var libelle := "Borne"
## Dessin pixel art à afficher (voir scripts/sprites.gd). Vide : forme géométrique.
@export var sprite_id := ""
## Si renseigné : le dessin reste gris tant que ce drapeau n'est pas posé
## (le trophée du défi devient doré une fois le minijeu réussi).
@export var drapeau_couleur := ""
@export_enum("carre", "cercle", "triangle", "losange", "croissant", "goutte") var forme := "carre"
@export var couleur := Color("F5B700")
## Dialogue joué à l'interaction (facultatif).
@export var dialogue_id := ""
## Drapeau posé par ce dialogue : l'élément est alors marqué comme examiné.
@export var drapeau_examine := ""
## Drapeaux nécessaires pour activer l'élément (vide = toujours actif).
@export var drapeaux_requis: PackedStringArray = []
@export var message_bloque := "Pas encore."

## Vrai quand le joueur est à portée (mis à jour par le joueur).
var proche := false
## Hauteur du haut du dessin (négative), pour placer le nom au-dessus.
var haut_dessin := -24.0


func _ready() -> void:
	GameState.drapeau_pose.connect(_on_drapeau_pose)
	_creer_sprite()


## Crée le noeud « Sprite » si sprite_id désigne un dessin connu.
## Un petit dessin (objet) est centré, comme les anciennes formes et le cercle
## « examiné ». Un grand dessin (personnage) a ses pieds posés à y = +24.
func _creer_sprite() -> void:
	if sprite_id == "":
		return
	var texture := Sprites.texture(sprite_id)
	if texture == null:
		push_warning("%s : sprite_id « %s » inconnu, forme géométrique utilisée." % [name, sprite_id])
		return
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = _texture_selon_drapeau()
	if Sprites.est_externe(sprite_id):
		if Sprites.est_personnage_externe(sprite_id):
			sprite.scale = Vector2(48.0 / texture.get_width(), 72.0 / texture.get_height())
			sprite.position.y = 16.0 - 36.0
			haut_dessin = sprite.position.y - 36.0
		else:
			sprite.scale = Vector2(48.0 / texture.get_width(), 48.0 / texture.get_height())
			sprite.position.y = 0.0
			haut_dessin = -24.0
	else:
		sprite.scale = Vector2(3, 3)
		var hauteur := texture.get_height() * 3.0
		sprite.position.y = minf(0.0, 24.0 - hauteur / 2.0)
		haut_dessin = sprite.position.y - hauteur / 2.0
	add_child(sprite)


func a_sprite() -> bool:
	return has_node("Sprite")


func _texture_selon_drapeau() -> Texture2D:
	if drapeau_couleur != "" and not GameState.a_drapeau(drapeau_couleur):
		return Sprites.texture_grise(sprite_id)
	return Sprites.texture(sprite_id)


## Dans le noir, on ne peut rien examiner : affiche un message et renvoie vrai.
func refuse_dans_le_noir() -> bool:
	if not GameState.trop_sombre:
		return false
	Dialogue.dire("", "Il fait trop sombre… Allume ta lanterne avec la touche L.")
	return true


func interagir() -> void:
	if refuse_dans_le_noir():
		return
	for drapeau in drapeaux_requis:
		if not GameState.a_drapeau(drapeau):
			await Dialogue.dire("", message_bloque)
			return
	if dialogue_id != "":
		await Dialogue.jouer(dialogue_id)
	active.emit()


func set_proche(valeur: bool) -> void:
	proche = valeur
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not proche or Dialogue.actif or Transition.occupe:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if (make_input_local(event) as InputEventMouseButton).position.length() <= 36.0:
			get_viewport().set_input_as_handled()
			interagir()


func _on_drapeau_pose(_nom: String) -> void:
	if a_sprite():
		$Sprite.texture = _texture_selon_drapeau()
	queue_redraw()


func _draw() -> void:
	# Avec un sprite, le noeud « Sprite » s'affiche tout seul : pas de forme.
	if not a_sprite():
		BoutonForme.dessiner(self, forme, Vector2.ZERO, 24.0, couleur)
	if drapeau_examine != "" and GameState.a_drapeau(drapeau_examine):
		draw_arc(Vector2.ZERO, 32, 0, TAU, 32, Color("3E8E1F"), 5.0)
	_dessiner_texte(libelle, Vector2(0, -38))
	_dessiner_invite()


func _dessiner_texte(texte: String, position_texte: Vector2) -> void:
	Style.ecrire(self, position_texte - Vector2(90, 0), texte, 180, 16)


## La touche « E » (pixel art) flotte au-dessus du nom quand le joueur est à portée.
func _dessiner_invite() -> void:
	if proche:
		var y := minf(-70.0, haut_dessin - 46.0)
		# 12 x 10 pixels, agrandis x3, centrés sur (0, y).
		draw_texture_rect(Sprites.texture("touche_e"), Rect2(-18, y - 15, 36, 30), false)
