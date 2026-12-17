class_name BoutonForme
extends Button
## Bouton des minijeux : affiche un dessin pixel art (sprite_id) ou, à défaut,
## une forme géométrique. La fonction statique dessiner() sert aussi aux lieux.

## Taille d'affichage du dessin : 12 pixels x 8 = 96 px.
const TAILLE_SPRITE := 96.0

var forme := "carre"
## Couleur de la forme. Avec un sprite, elle le teinte (blanc = couleurs d'origine,
## gris = assombri) : c'est ce qui permet aux symboles de « s'allumer ».
var couleur := Color.WHITE
var legende := ""
var allume := false
## Dessin à afficher (voir scripts/sprites.gd). Vide : forme géométrique.
var sprite_id := ""


func _init(p_forme: String, p_couleur: Color, p_legende := "") -> void:
	forme = p_forme
	couleur = p_couleur
	legende = p_legende
	flat = true
	focus_mode = Control.FOCUS_NONE
	size = Vector2(150, 160)
	for etat in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(etat, StyleBoxEmpty.new())


func _draw() -> void:
	var centre := Vector2(size.x / 2.0, 68)
	if allume:
		draw_circle(centre, 74, Color.WHITE)
	if a_sprite():
		var zone := Rect2(centre - Vector2.ONE * TAILLE_SPRITE / 2.0, Vector2.ONE * TAILLE_SPRITE)
		draw_texture_rect(Sprites.texture(sprite_id), zone, false, couleur)
	else:
		dessiner(self, forme, centre, 56.0, couleur)
	if legende != "":
		draw_string(ThemeDB.fallback_font, Vector2(-30, 152), legende,
				HORIZONTAL_ALIGNMENT_CENTER, size.x + 60, 20, Color("222E76"))


func a_sprite() -> bool:
	return Sprites.texture(sprite_id) != null


static func dessiner(cible: CanvasItem, nom: String, c: Vector2, r: float, teinte: Color) -> void:
	var points := PackedVector2Array()
	match nom:
		"cercle":
			for i in 32:
				points.append(c + Vector2.from_angle(TAU * i / 32.0) * r)
		"triangle":
			points = PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, r * 0.8), c + Vector2(-r, r * 0.8)])
		"losange":
			points = PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.75, 0), c + Vector2(0, r), c + Vector2(-r * 0.75, 0)])
		"croissant":
			for i in 17:
				points.append(c + Vector2.from_angle(PI / 2.0 + PI * i / 16.0) * r)
			for i in range(15, 0, -1):
				var a := PI / 2.0 + PI * i / 16.0
				points.append(c + Vector2(cos(a) * r * 0.4, sin(a) * r))
		"goutte":
			points.append(c + Vector2(0, -r))
			for i in 21:
				points.append(c + Vector2(0, r * 0.3) + Vector2.from_angle(-0.5 + (PI + 1.0) * i / 20.0) * r * 0.65)
		_:
			points = PackedVector2Array([c + Vector2(-r, -r) * 0.85, c + Vector2(r, -r) * 0.85,
					c + Vector2(r, r) * 0.85, c + Vector2(-r, r) * 0.85])
	cible.draw_colored_polygon(points, teinte)
	points.append(points[0])
	cible.draw_polyline(points, Color("222E76"), 3.0)
