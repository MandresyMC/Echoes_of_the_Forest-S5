class_name Pnj
extends Interactif
## Personnage non joueur. Une pression sur E lance son dialogue.
##
## dialogue_id    : dialogue joué par défaut (identifiant dans dialogues.json)
## dialogue_apres : dialogue joué quand le drapeau « drapeau_apres » est posé
##                  (par exemple après la réussite d'un minijeu)

@export var nom_affiche := "PNJ"
@export var dialogue_apres := ""
@export var drapeau_apres := ""
@export var texture_externe: Texture2D
@export var dialogue_auto := ""
@export var distance_auto := 110.0
@export var dialogue_auto_une_fois := true

# Respiration : le sprite monte d'un pixel d'art (3 px écran) puis redescend.
var _temps := randf() * TAU  # départ au hasard : les PNJ ne respirent pas en même temps
var _base_y := 0.0
var _dialogue_auto_declenche := false


func _ready() -> void:
	super()
	if a_sprite() and texture_externe != null:
		# Elior est rendu sur 48 x 72 px (16 x 24 pixels x 3).
		# Bens est rendu un peu plus grand : 54 x 81 px.
		var echelle := Vector2(
			54.0 / texture_externe.get_width(),
			81.0 / texture_externe.get_height()
		)
		$Sprite.scale = echelle
		var hauteur := texture_externe.get_height() * echelle.y
		$Sprite.position.y = 16.0 - hauteur / 2.0
		haut_dessin = $Sprite.position.y - hauteur / 2.0
	if a_sprite():
		_base_y = $Sprite.position.y


func _process(delta: float) -> void:
	if a_sprite():
		_temps += delta
		$Sprite.position.y = _base_y - (3.0 if sin(_temps * 2.5) > 0.0 else 0.0)
	_verifier_proximite()


func _verifier_proximite() -> void:
	if dialogue_auto == "" or _dialogue_auto_declenche or Dialogue.actif or Transition.occupe:
		return
	var joueur := get_tree().get_first_node_in_group("joueur")
	if joueur != null and global_position.distance_to(joueur.global_position) <= distance_auto:
		if dialogue_auto_une_fois:
			_dialogue_auto_declenche = true
		await Dialogue.dire(nom_affiche, dialogue_auto)


func interagir() -> void:
	if refuse_dans_le_noir():
		return
	var id := dialogue_id
	if dialogue_apres != "" and GameState.a_drapeau(drapeau_apres):
		id = dialogue_apres
	if id != "":
		await Dialogue.jouer(id)


func _draw() -> void:
	if a_sprite():
		_dessiner_texte(nom_affiche, Vector2(0, haut_dessin - 14))
	else:
		# Pas de dessin : l'ancien rond avec deux yeux.
		draw_circle(Vector2.ZERO, 22, couleur)
		draw_arc(Vector2.ZERO, 22, 0, TAU, 32, Color("222E76"), 3.0)
		draw_circle(Vector2(-7, -5), 3, Color("222E76"))
		draw_circle(Vector2(7, -5), 3, Color("222E76"))
		_dessiner_texte(nom_affiche, Vector2(0, -38))
	_dessiner_invite()
