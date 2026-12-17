class_name Interactif
extends Area2D
## Objet avec lequel le joueur interagit (touche E, ou clic quand il est à portée).
## Sert aux éléments à examiner et à la borne d'un minijeu.
## Le signal « active » permet de brancher n'importe quelle action.

signal active

@export var libelle := "Borne"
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


func _ready() -> void:
	GameState.drapeau_pose.connect(_on_drapeau_pose)


func interagir() -> void:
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
	queue_redraw()


func _draw() -> void:
	BoutonForme.dessiner(self, forme, Vector2.ZERO, 24.0, couleur)
	if drapeau_examine != "" and GameState.a_drapeau(drapeau_examine):
		draw_arc(Vector2.ZERO, 32, 0, TAU, 32, Color("3E8E1F"), 5.0)
	_dessiner_texte(libelle, Vector2(0, -38))
	_dessiner_invite()


func _dessiner_texte(texte: String, position_texte: Vector2) -> void:
	draw_string(ThemeDB.fallback_font, position_texte - Vector2(90, 0), texte,
			HORIZONTAL_ALIGNMENT_CENTER, 180, 18, Color("222E76"))


func _dessiner_invite() -> void:
	if proche:
		draw_circle(Vector2(0, -70), 14, Color("222E76"))
		draw_string(ThemeDB.fallback_font, Vector2(-14, -64), "E",
				HORIZONTAL_ALIGNMENT_CENTER, 28, 18, Color.WHITE)
