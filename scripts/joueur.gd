class_name Joueur
extends CharacterBody2D
## Personnage contrôlé par le joueur (vue de dessus).
## Déplacement : flèches ou ZQSD. Interaction : E, Espace ou Entrée.
## Remplacez le dessin (_draw) par un AnimatedSprite2D pour habiller le personnage.

@export var vitesse := 240.0
@export var couleur := Color("76B729")


func _ready() -> void:
	add_to_group("joueur")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var zone: Area2D = $ZoneInteraction
	zone.area_entered.connect(_on_zone_area_entered)
	zone.area_exited.connect(_on_zone_area_exited)


func _physics_process(_delta: float) -> void:
	if Dialogue.actif or Transition.occupe:
		velocity = Vector2.ZERO
	else:
		velocity = Input.get_vector("gauche", "droite", "haut", "bas") * vitesse
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if Dialogue.actif or Transition.occupe:
		return
	if event.is_action_pressed("interagir"):
		var cible := cible_proche()
		if cible:
			get_viewport().set_input_as_handled()
			cible.interagir()


## L'élément interactif le plus proche à portée, ou null.
func cible_proche() -> Interactif:
	var meilleure: Interactif = null
	for zone in $ZoneInteraction.get_overlapping_areas():
		if zone is Interactif and (meilleure == null or global_position.distance_squared_to(zone.global_position)
				< global_position.distance_squared_to(meilleure.global_position)):
			meilleure = zone
	return meilleure


func _on_zone_area_entered(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(true)


func _on_zone_area_exited(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(false)


func _draw() -> void:
	draw_circle(Vector2.ZERO, 18, couleur)
	draw_arc(Vector2.ZERO, 18, 0, TAU, 32, Color("222E76"), 3.0)
	draw_circle(Vector2(-6, -4), 3, Color("222E76"))
	draw_circle(Vector2(6, -4), 3, Color("222E76"))
	# La lanterne magique d'Elior.
	draw_circle(Vector2(24, 8), 12, Color(1.0, 0.85, 0.3, 0.35))
	draw_rect(Rect2(20, 3, 8, 11), Color("F5B700"))
	draw_string(ThemeDB.fallback_font, Vector2(-40, 38), "Elior", HORIZONTAL_ALIGNMENT_CENTER, 80, 16, Color("222E76"))
