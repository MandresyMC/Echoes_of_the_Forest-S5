class_name Obscurite
extends CanvasLayer
## L'obscurité d'un lieu : un voile bleu nuit sur tout l'écran, percé d'un cercle
## clair autour du joueur. Le cercle est petit et sombre quand la lanterne est
## éteinte, large et lumineux quand elle est allumée.
## La couche est sous l'interface (10) et les dialogues (50), qui restent lisibles.

const RAYON_ETEINT := 44.0
const RAYON_ALLUME := 60.0
const RAYON_ALLUME_FORET := 92.0

## Le voile est calculé par gros carrés de 4 pixels, comme les images de fond.
const SHADER := """
shader_type canvas_item;
uniform vec2 centre;
uniform float rayon;
uniform float lumiere;  // 0 : lanterne éteinte, 1 : allumée
uniform float voile;    // 1 : il fait nuit, 0 : le lieu est redevenu clair

void fragment() {
	vec2 p = (floor(UV * vec2(320.0, 180.0)) + 0.5) * 4.0;
	// La flamme tremble : le rayon change 6 fois par seconde.
	float t = floor(TIME * 6.0);
	float r = rayon + lumiere * 5.0 * sin(t * 1.9) * sin(t * 0.7);
	float d = distance(p, centre) / r;
	// Trois anneaux de plus en plus sombres, puis la nuit.
	float nuit = 0.97;
	float coeur = mix(0.62, 0.0, lumiere);
	float a = nuit;
	if (d < 0.72) { a = coeur; }
	else if (d < 0.86) { a = mix(coeur, nuit, 0.35); }
	else if (d < 1.0) { a = mix(coeur, nuit, 0.7); }
	vec3 couleur = vec3(0.04, 0.05, 0.13);
	// Au centre, la flamme donne une légère teinte dorée.
	if (d < 0.72 && lumiere > 0.5) { couleur = vec3(1.0, 0.72, 0.25); a = 0.14; }
	COLOR = vec4(couleur, a * voile);
}
"""

var _joueur: Node2D
var _materiau := ShaderMaterial.new()


func _init(joueur: Node2D, allumee: bool) -> void:
	name = "Obscurite"
	layer = 5
	_joueur = joueur
	var rayon_initial := RAYON_ALLUME if allumee else RAYON_ETEINT
	if joueur != null and joueur.get_parent() != null and joueur.get_parent().get("nom_lieu") == "foret":
		rayon_initial = RAYON_ALLUME_FORET if allumee else RAYON_ETEINT
	var shader := Shader.new()
	shader.code = SHADER
	_materiau.shader = shader
	_materiau.set_shader_parameter("voile", 1.0)
	_materiau.set_shader_parameter("rayon", rayon_initial)
	_materiau.set_shader_parameter("lumiere", 1.0 if allumee else 0.0)
	var rideau := ColorRect.new()
	rideau.size = Vector2(1280, 720)
	rideau.material = _materiau
	rideau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rideau)


func _process(_delta: float) -> void:
	# Le milieu du corps : le dessin d'Elior va de y = -56 à y = +16.
	_materiau.set_shader_parameter("centre", _joueur.global_position + Vector2(0, -20))


## Ouvre ou referme le cercle de lumière.
func eclairer(allumee: bool) -> void:
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_BACK if allumee else Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	var rayon := RAYON_ALLUME if allumee else RAYON_ETEINT
	if _joueur != null and _joueur.get_parent() != null and _joueur.get_parent().get("nom_lieu") == "foret":
		rayon = RAYON_ALLUME_FORET if allumee else RAYON_ETEINT
	tween.tween_property(_materiau, "shader_parameter/rayon", rayon, 0.35)
	tween.tween_property(_materiau, "shader_parameter/lumiere", 1.0 if allumee else 0.0, 0.2) \
			.set_trans(Tween.TRANS_LINEAR)


## La mémoire revient : le voile disparaît, puis le noeud se supprime.
func dissiper() -> void:
	var tween := create_tween()
	tween.tween_property(_materiau, "shader_parameter/voile", 0.0, 1.5)
	await tween.finished
	queue_free()
