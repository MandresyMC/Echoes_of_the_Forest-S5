extends Minijeu
## THE LIGHT OF TRUTH : trois portes à ouvrir, chacune avec une énigme de Nox.
##
## À chaque porte il y a plus de symboles (3, puis 4, puis 5), et ils sont
## mélangés à chaque partie. La lanterne a 3 flammes : chaque erreur en éteint
## une. Plus de flamme : le défi est raté (on peut réessayer depuis la borne).

## Les portes, dans l'ordre : l'énigme, la bonne réponse, puis les autres symboles.
## Les noms sont ceux des dessins (scripts/sprites/objets.gd).
const PORTES := [
	{
		"enigme": "« Ni l'éclat du jour, ni le calme de la nuit. Cherche ce que la forêt a versé, puis voulu oublier. »",
		"reponse": "larme",
		"leurres": ["soleil", "lune"],
	},
	{
		"enigme": "« Je n'ouvre aucune porte, et pourtant tout le village accourait à mon chant d'argent. »",
		"reponse": "cloche",
		"leurres": ["cle", "pierre", "lune"],
	},
	{
		"enigme": "« Rouge comme ce qu'on aime, je gardais un visage contre un cœur. On m'a caché pour ne plus pleurer. »",
		"reponse": "medaillon",
		"leurres": ["larme", "cle", "feuille", "soleil"],
	},
]
const NOMS := {
	"larme": "Larme", "soleil": "Soleil", "lune": "Lune", "cloche": "Cloche",
	"cle": "Clé", "pierre": "Pierre", "medaillon": "Médaillon", "feuille": "Feuille",
}
const FLAMMES := 3

var _porte := 0
var _flammes := FLAMMES
var _symboles: Array = []     # noms des dessins affichés, dans l'ordre
var _occupe := false          # vrai pendant l'ouverture d'une porte
var _boutons: Array[BoutonForme] = []
var _icones_flammes: Array[TextureRect] = []
var _message: Label
var _enigme: Label
var _titre_porte: Label
var _battant: ColorRect


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("E9E2F2"))
	message_reussite = "La porte de la vérité s'ouvre.\nFragment de mémoire 3/3"
	poser_fond(preload("res://assets/fonds/verite.png"), PackedVector2Array(),
			PackedVector2Array([Vector2(108, 52), Vector2(212, 52)]))
	var bandeau := creer_bandeau(2, 12, 820)
	creer_texte(bandeau, 32, "THE LIGHT OF TRUTH", Color.WHITE)
	_titre_porte = creer_texte(bandeau, 16)
	_enigme = creer_texte(bandeau, 24)

	# La porte : un cadre sombre, une lumière derrière, un battant qui s'ouvre.
	_rectangle(Rect2(580, 170, 120, 180), Color("222E76"))
	_rectangle(Rect2(590, 180, 100, 160), Color("FFF3B0"))
	_battant = _rectangle(Rect2(590, 180, 100, 160), Color("6B5A7E"))

	_message = creer_texte(creer_bandeau(392, 12), 24, "", Color.WHITE)
	_creer_flammes()
	_preparer_porte()


## Quelle porte (0, 1 ou 2) et combien de flammes restent.
func porte_actuelle() -> int:
	return _porte


func flammes() -> int:
	return _flammes


## Les symboles de la porte, dans l'ordre où ils sont affichés.
func symboles_affiches() -> Array:
	return _symboles.duplicate()


func indice_bonne_reponse() -> int:
	return _symboles.find(PORTES[_porte]["reponse"])


func _preparer_porte() -> void:
	var porte: Dictionary = PORTES[_porte]
	_titre_porte.text = "Porte %d / %d" % [_porte + 1, PORTES.size()]
	_enigme.text = "Nox : " + porte["enigme"]
	_message.text = "Quel symbole ouvre la porte ?"
	_battant.size.x = 100.0
	_symboles = [porte["reponse"]] + porte["leurres"]
	_symboles.shuffle()

	for bouton in _boutons:
		bouton.queue_free()
	_boutons.clear()
	# Les symboles sont centrés, espacés de 200 px.
	var depart := 640.0 - (_symboles.size() - 1) * 100.0 - 60.0
	for i in _symboles.size():
		var bouton := BoutonForme.new("cercle", Color.WHITE, NOMS[_symboles[i]])
		bouton.sprite_id = _symboles[i]
		bouton.position = Vector2(depart + i * 200.0, 450)
		bouton.name = "Symbole%d" % i
		bouton.pressed.connect(_choisir.bind(i))
		add_child(bouton)
		_boutons.append(bouton)


func _choisir(indice: int) -> void:
	if _occupe or not peut_jouer():
		return
	if indice != indice_bonne_reponse():
		_perdre_flamme()
		return
	_occupe = true
	_message.text = "La porte s'ouvre…"
	var ouverture := create_tween()
	ouverture.tween_property(_battant, "size:x", 0.0, 0.8)
	await ouverture.finished
	_porte += 1
	if _porte >= PORTES.size():
		terminer(true, _flammes)
		return
	await get_tree().create_timer(0.5).timeout
	_preparer_porte()
	_occupe = false


func _perdre_flamme() -> void:
	_flammes -= 1
	_icones_flammes[_flammes].texture = Sprites.texture("flamme_eteinte")
	_icones_flammes[_flammes].modulate.a = 0.4
	if _flammes <= 0:
		_message.text = "Ta lanterne s'éteint…"
		terminer(false, 0)
	else:
		_message.text = "Ce n'est pas ça. Une flamme s'éteint… Relis l'énigme."


## Les trois flammes de la lanterne, en haut à droite (10 x 12 pixels, x4).
func _creer_flammes() -> void:
	var panneau := Style.creer_panneau(self)
	panneau.position = Vector2(1280 - 12 - FLAMMES * 40 - (FLAMMES - 1) * 8 - 2 * 22, 8)
	var rangee := HBoxContainer.new()
	rangee.add_theme_constant_override("separation", 8)
	panneau.add_child(rangee)
	for i in FLAMMES:
		var icone := TextureRect.new()
		icone.texture = Sprites.texture("flamme")
		icone.custom_minimum_size = Vector2(40, 48)
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rangee.add_child(icone)
		_icones_flammes.append(icone)


func _rectangle(zone: Rect2, couleur: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.position = zone.position
	rect.size = zone.size
	rect.color = couleur
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	return rect
