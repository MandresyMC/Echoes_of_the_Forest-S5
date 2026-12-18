class_name Joueur
extends CharacterBody2D
## Personnage contrôlé par le joueur (vue de dessus).
## Déplacement : flèches ou ZQSD. Interaction : E, Espace ou Entrée.
## Le personnage est affiché par le noeud « Sprite » (AnimatedSprite2D),
## dont les animations viennent du dessin « elior » (scripts/sprites/elior.gd).

@export var vitesse := 240.0

var _lanterne := Sprite2D.new()


func _ready() -> void:
	add_to_group("joueur")
	$Sprite.sprite_frames = Sprites.frames("elior")
	var texture_elior := Sprites.texture("elior")
	if texture_elior != null:
		# Elior fait 48 x 72 px en jeu (16 x 24 pixels, affiches x3).
		$Sprite.scale = Vector2(
			48.0 / texture_elior.get_width(),
			72.0 / texture_elior.get_height()
		)
	$Sprite.play("repos")
	_creer_lanterne()
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var zone: Area2D = $ZoneInteraction
	zone.area_entered.connect(_on_zone_area_entered)
	zone.area_exited.connect(_on_zone_area_exited)


## La lanterne, dans la main libre (le bâton est dans l'autre).
func _creer_lanterne() -> void:
	_lanterne.texture = Sprites.texture("lanterne")
	_lanterne.scale = Vector2(2, 2)
	_lanterne.visible = false
	add_child(_lanterne)


func _physics_process(_delta: float) -> void:
	_lanterne.visible = GameState.lanterne_allumee
	_lanterne.position = Vector2(22 if $Sprite.flip_h else -22, -8)
	if Dialogue.actif or Transition.occupe:
		velocity = Vector2.ZERO
	else:
		velocity = Input.get_vector("gauche", "droite", "haut", "bas") * vitesse
	maj_animation(velocity)
	move_and_slide()


## Choisit l'animation selon la vitesse : « marche » s'il bouge, « repos » sinon.
## Le dessin est tourné vers la droite (bâton à droite) : flip_h le retourne vers la gauche.
## En vertical pur (vitesse.x == 0), il garde sa dernière orientation.
func maj_animation(vitesse_actuelle: Vector2) -> void:
	var sprite: AnimatedSprite2D = $Sprite
	sprite.play("marche" if vitesse_actuelle != Vector2.ZERO else "repos")
	if vitesse_actuelle.x != 0:
		sprite.flip_h = vitesse_actuelle.x < 0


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
	# Le nom, au-dessus de la tête (le sprite va de y = -56 à y = +16).
	Style.ecrire(self, Vector2(-40, -62), "Elior", 80, 16)
