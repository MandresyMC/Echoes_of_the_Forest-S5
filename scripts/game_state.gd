extends Node
## État global du jeu (autoload « GameState »).
## Il mémorise l'avancement : drapeaux, fragments, résultats des minijeux.
## Il définit aussi les touches du jeu (voir _creer_actions).

signal drapeau_pose(nom: String)

## Fragment accordé par chaque minijeu : nom du minijeu -> [fragment, lieu terminé].
const RECOMPENSES := {
	"souvenirs": ["fragment_1", "village_completed"],
	"melodie": ["fragment_2", "forest_completed"],
	"verite": ["fragment_3", "sanctuary_completed"],
}

## Drapeaux : petites informations vrai/faux. Toute la progression y est stockée.
var drapeaux: Dictionary = {}
## Résultats des minijeux : nom -> { "reussi": bool, "score": int }
var minijeux: Dictionary = {}

# Raccourcis de lecture vers les drapeaux de progression.
var fragment_1: bool:
	get: return a_drapeau("fragment_1")
var fragment_2: bool:
	get: return a_drapeau("fragment_2")
var fragment_3: bool:
	get: return a_drapeau("fragment_3")
var village_completed: bool:
	get: return a_drapeau("village_completed")
var forest_completed: bool:
	get: return a_drapeau("forest_completed")
var sanctuary_completed: bool:
	get: return a_drapeau("sanctuary_completed")
var game_finished: bool:
	get: return a_drapeau("game_finished")

## Repère (Marker2D) où le joueur apparaît dans la prochaine scène.
var point_arrivee := ""
## Scène à rejoindre à la fin d'un minijeu.
var lieu_retour := ""
## Nom du minijeu en cours (fixé par le lieu avant le lancement).
var minijeu_en_cours := ""
## La lanterne d'Elior (touche L). Elle reste allumée pendant un minijeu et
## s'éteint quand on rejoint un lieu clair (voir lieu.gd).
var lanterne_allumee := false
## Vrai quand on ne voit rien : lieu sombre et lanterne éteinte.
var trop_sombre := false


func _ready() -> void:
	_creer_actions()
	# Police pixel pour tous les textes du jeu (GameState est le premier autoload).
	ThemeDB.fallback_font = Style.police()


# --- Drapeaux ---------------------------------------------------------------

func poser_drapeau(nom: String, valeur: bool = true) -> void:
	drapeaux[nom] = valeur
	drapeau_pose.emit(nom)


func a_drapeau(nom: String) -> bool:
	return drapeaux.get(nom, false)


# --- Minijeux ---------------------------------------------------------------

## Appelée par un minijeu à sa fin. Pose aussi le drapeau
## "minijeu_<nom>_reussi" quand le défi est réussi.
func enregistrer_minijeu(nom: String, reussi: bool, score: int) -> void:
	var deja_reussi := minijeu_reussi(nom)
	minijeux[nom] = {"reussi": reussi or deja_reussi, "score": score}
	if reussi:
		poser_drapeau(drapeau_minijeu(nom))
		for drapeau in RECOMPENSES.get(nom, []):
			poser_drapeau(drapeau)


func minijeu_tente(nom: String) -> bool:
	return minijeux.has(nom)


func minijeu_reussi(nom: String) -> bool:
	if not minijeux.has(nom):
		return false
	return minijeux[nom]["reussi"]


func drapeau_minijeu(nom: String) -> String:
	return "minijeu_" + nom + "_reussi"


func nombre_fragments() -> int:
	return int(fragment_1) + int(fragment_2) + int(fragment_3)


# --- Divers -----------------------------------------------------------------

func reinitialiser() -> void:
	drapeaux.clear()
	minijeux.clear()
	point_arrivee = ""
	lieu_retour = ""
	minijeu_en_cours = ""
	lanterne_allumee = false
	trop_sombre = false


## Définit les touches par code : flèches, ZQSD/WASD (position physique des
## touches, donc valable en AZERTY et en QWERTY), E / Espace / Entrée, L, J.
func _creer_actions() -> void:
	var touches := {
		"haut": [KEY_UP, KEY_W],
		"bas": [KEY_DOWN, KEY_S],
		"gauche": [KEY_LEFT, KEY_A],
		"droite": [KEY_RIGHT, KEY_D],
		"interagir": [KEY_E, KEY_SPACE, KEY_ENTER],
		"lanterne": [KEY_L],
		"attaque": [KEY_J],
	}
	for action in touches:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for code in touches[action]:
			var evenement := InputEventKey.new()
			evenement.physical_keycode = code as Key
			InputMap.action_add_event(action, evenement)
