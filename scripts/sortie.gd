class_name Sortie
extends Area2D
## Passage vers une autre scène. Se déclenche quand le joueur entre dans la zone.
##
## destination      : scène à rejoindre (fichier .tscn)
## point_arrivee    : nom du Marker2D où apparaît le joueur dans cette scène
## drapeau_requis   : drapeau à posséder pour passer (vide = toujours ouvert)
## message_bloque   : réplique affichée quand le passage est fermé

@export_file("*.tscn") var destination := ""
@export var point_arrivee := "Depart"
@export var libelle := "Sortie"
@export var drapeau_requis := ""
@export var message_bloque := "Ce passage est fermé pour le moment."
@export var taille := Vector2(160, 160)
## Si ce drapeau est posé, le lieu est affiché comme terminé.
@export var drapeau_termine := ""


func _ready() -> void:
	var forme: CollisionShape2D = $Forme
	var rectangle := RectangleShape2D.new()
	rectangle.size = taille
	forme.shape = rectangle
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _on_body_entered(corps: Node2D) -> void:
	if not corps.is_in_group("joueur"):
		return
	if drapeau_requis != "" and not GameState.a_drapeau(drapeau_requis):
		Dialogue.dire("", message_bloque)
		return
	if destination == "":
		Dialogue.dire("", "Ce lieu reste à construire.")
		return
	GameState.point_arrivee = point_arrivee
	Transition.aller_vers(destination)


func _draw() -> void:
	var rect := Rect2(-taille / 2.0, taille)
	var encre := Color("222E76")
	var fond := Color(0.13, 0.18, 0.46, 0.18)
	var etat := ""
	if drapeau_termine != "":
		if GameState.a_drapeau(drapeau_termine):
			fond = Color(0.46, 0.72, 0.16, 0.55)
			etat = "TERMINÉ"
		elif drapeau_requis != "" and not GameState.a_drapeau(drapeau_requis):
			fond = Color(0.3, 0.3, 0.3, 0.55)
			etat = "VERROUILLÉ"
		else:
			etat = "OUVERT"
	draw_rect(rect, fond)
	draw_rect(rect, encre, false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(-taille.x / 2.0, 8), libelle,
			HORIZONTAL_ALIGNMENT_CENTER, taille.x, 22, encre)
	if etat != "":
		draw_string(ThemeDB.fallback_font, Vector2(-taille.x / 2.0, 44), etat,
				HORIZONTAL_ALIGNMENT_CENTER, taille.x, 18, encre)
