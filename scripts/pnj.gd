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

# Respiration : le sprite monte d'un pixel d'art (3 px écran) puis redescend.
var _temps := randf() * TAU  # départ au hasard : les PNJ ne respirent pas en même temps
var _base_y := 0.0


func _ready() -> void:
	super()
	if a_sprite():
		_base_y = $Sprite.position.y


func _process(delta: float) -> void:
	if not a_sprite():
		return
	_temps += delta
	$Sprite.position.y = _base_y - (3.0 if sin(_temps * 2.5) > 0.0 else 0.0)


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
