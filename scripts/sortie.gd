class_name Sortie
extends Area2D
## Passage vers une autre scène. Se déclenche quand le joueur entre dans la zone.
##
## destination      : scène à rejoindre (fichier .tscn)
## point_arrivee    : nom du Marker2D où apparaît le joueur dans cette scène
## drapeau_requis   : drapeau à posséder pour passer (vide = toujours ouvert)
## message_bloque   : réplique affichée quand le passage est fermé
## sprite_id        : dessin du lieu (voir scripts/sprites/lieux.gd), affiché
##                    au-dessus du nom ; en gris tant que le passage est verrouillé

@export_file("*.tscn") var destination := ""
@export var point_arrivee := "Depart"
@export var libelle := "Sortie"
@export var drapeau_requis := ""
@export var message_bloque := "Ce passage est fermé pour le moment."
@export var taille := Vector2(160, 160)
## Si ce drapeau est posé, le lieu est affiché comme terminé.
@export var drapeau_termine := ""
## Dessin du lieu. Vide : rectangle avec le nom, comme avant.
@export var sprite_id := ""

## Taille d'affichage du dessin : 40 x 24 pixels, agrandis x6.
const TAILLE_IMAGE := Vector2(240, 144)


func _ready() -> void:
	var forme: CollisionShape2D = $Forme
	var rectangle := RectangleShape2D.new()
	rectangle.size = taille
	forme.shape = rectangle
	body_entered.connect(_on_body_entered)
	queue_redraw()


func a_sprite() -> bool:
	return Sprites.texture(sprite_id) != null


func est_verrouillee() -> bool:
	return drapeau_requis != "" and not GameState.a_drapeau(drapeau_requis)


## L'image à afficher : grise si verrouillé, en couleurs sinon (null sans dessin).
func texture_affichee() -> Texture2D:
	if not a_sprite():
		return null
	return Sprites.texture_grise(sprite_id) if est_verrouillee() else Sprites.texture(sprite_id)


func _on_body_entered(corps: Node2D) -> void:
	if not corps.is_in_group("joueur"):
		return
	if est_verrouillee():
		var carte := get_parent()
		if carte != null and "nom_lieu" in carte and carte.nom_lieu == "carte" \
				and carte.has_method("_afficher_gardien_verrouille"):
			await carte._afficher_gardien_verrouille()
		else:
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
		elif est_verrouillee():
			fond = Color(0.3, 0.3, 0.3, 0.55)
			etat = "VERROUILLÉ"
		else:
			etat = "OUVERT"
	if a_sprite():
		_dessiner_avec_image(encre, etat)
		return
	draw_rect(rect, fond)
	draw_rect(rect, encre, false, 3.0)
	Style.ecrire(self, Vector2(-taille.x / 2.0, 8), libelle, taille.x, 24, encre)
	if etat != "":
		Style.ecrire(self, Vector2(-taille.x / 2.0, 44), etat, taille.x, 16, encre)


## L'image en haut (cadre bleu, vert quand le lieu est terminé), le nom dessous,
## puis l'état. La zone de passage (collision) ne change pas.
func _dessiner_avec_image(encre: Color, etat: String) -> void:
	var zone := Rect2(Vector2(-TAILLE_IMAGE.x / 2.0, -100), TAILLE_IMAGE)
	draw_texture_rect(texture_affichee(), zone, false)
	var cadre := Color("3E8E1F") if etat == "TERMINÉ" else encre
	draw_rect(zone.grow(2), cadre, false, 4.0)
	var largeur := TAILLE_IMAGE.x + 60
	Style.ecrire(self, Vector2(-largeur / 2.0, zone.end.y + 28), libelle, largeur, 24, encre)
	if etat != "":
		Style.ecrire(self, Vector2(-largeur / 2.0, zone.end.y + 52), etat, largeur, 16, cadre)
