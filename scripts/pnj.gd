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
## Ajoute deux oreilles pointues (Nox le renard).
@export var oreilles := false


func interagir() -> void:
	var id := dialogue_id
	if dialogue_apres != "" and GameState.a_drapeau(drapeau_apres):
		id = dialogue_apres
	if id != "":
		await Dialogue.jouer(id)


func _draw() -> void:
	if oreilles:
		for c in [-1, 1]:
			draw_colored_polygon(PackedVector2Array([Vector2(c * 22, -6), Vector2(c * 19, -34), Vector2(c * 4, -20)]), couleur)
	draw_circle(Vector2.ZERO, 22, couleur)
	draw_arc(Vector2.ZERO, 22, 0, TAU, 32, Color("222E76"), 3.0)
	draw_circle(Vector2(-7, -5), 3, Color("222E76"))
	draw_circle(Vector2(7, -5), 3, Color("222E76"))
	_dessiner_texte(nom_affiche, Vector2(0, -38))
	_dessiner_invite()
