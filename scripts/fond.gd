class_name Fond
extends Sprite2D
## Image de fond d'un écran (320 x 180 pixels, affichée x4), avec ses lumières
## animées : des lucioles qui clignotent et des flammes de torche.
## Les positions sont en pixels de l'image (0 à 320, 0 à 180).

const ECHELLE := 4
## Les lumières changent 8 fois par seconde : un mouvement saccadé, rétro.
const IMAGES_PAR_SECONDE := 8.0

var lucioles: PackedVector2Array
var torches: PackedVector2Array
var _temps := 0.0
var _etape := 0


func _init(image: Texture2D, p_lucioles := PackedVector2Array(), p_torches := PackedVector2Array()) -> void:
	name = "Fond"
	texture = image
	centered = false
	scale = Vector2.ONE * ECHELLE
	z_index = -10  # derrière tout le reste
	lucioles = p_lucioles
	torches = p_torches


func _process(delta: float) -> void:
	_temps += delta
	var etape := int(_temps * IMAGES_PAR_SECONDE)
	if etape != _etape and not (lucioles.is_empty() and torches.is_empty()):
		_etape = etape
		queue_redraw()


func _draw() -> void:
	var t := _etape / IMAGES_PAR_SECONDE
	for i in lucioles.size():
		# Chaque luciole a son propre rythme, et dérive autour de sa place.
		var eclat := sin(t * (1.1 + i % 3 * 0.35) + i * 2.4)
		if eclat < -0.2:
			continue
		var p := (lucioles[i] + Vector2(sin(t * 0.5 + i) * 5.0, cos(t * 0.7 + i * 1.7) * 3.0)).round()
		draw_rect(Rect2(p - Vector2(2, 2), Vector2(5, 5)), Color(1.0, 0.95, 0.6, 0.3 * (eclat + 0.2)))
		draw_rect(Rect2(p, Vector2.ONE), Color("FFF9D0") if eclat > 0.4 else Color("F3D978"))
	for i in torches.size():
		_flamme(torches[i], (_etape + i) % 4)


## Une flamme de 7 pixels de large, qui penche à gauche puis à droite.
func _flamme(pied: Vector2, pose: int) -> void:
	var penche: int = [0, 1, 0, -1][pose]
	var haut := 9 + pose % 2
	for couche in [[3, haut, "E58A45"], [2, haut - 3, "F8C75C"], [1, haut - 5, "FFF6D0"]]:
		for dy in couche[1]:
			var demi: int = mini(couche[0], (couche[1] - dy) / 2)
			var decalage := penche if dy > haut / 2 else 0
			draw_rect(Rect2(pied + Vector2(decalage - demi, -dy - 1), Vector2(demi * 2 + 1, 1)), Color(couche[2]))
