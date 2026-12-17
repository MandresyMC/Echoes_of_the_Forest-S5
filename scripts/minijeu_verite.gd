extends Minijeu
## THE LIGHT OF TRUTH : choisir le symbole désigné par l'indice de Nox.

## [forme, couleur, nom, sprite_id].
const SYMBOLES := [
	["cercle", Color.WHITE, "Soleil", "soleil"],
	["croissant", Color.WHITE, "Lune", "lune"],
	["goutte", Color.WHITE, "Larme", "larme"],
]
const BONNE_REPONSE := 2

var _message: Label
var _battant: ColorRect


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("E9E2F2"))
	message_reussite = "La porte de la vérité s'ouvre.\nFragment de mémoire 3/3"
	creer_texte(24, 34, "THE LIGHT OF TRUTH")
	creer_texte(84, 22, "Indice de Nox : « Ni l'éclat du jour, ni le calme de la nuit. Cherche ce que la forêt a versé, puis voulu oublier. »")

	# La porte : un cadre sombre, une lumière derrière, un battant qui s'ouvre.
	_rectangle(Rect2(560, 170, 160, 220), Color("222E76"))
	_rectangle(Rect2(570, 180, 140, 200), Color("FFF3B0"))
	_battant = _rectangle(Rect2(570, 180, 140, 200), Color("6B5A7E"))

	_message = creer_texte(410, 26, "Quel symbole ouvre la porte ?")
	for i in SYMBOLES.size():
		var bouton := BoutonForme.new(SYMBOLES[i][0], SYMBOLES[i][1], SYMBOLES[i][2])
		bouton.sprite_id = SYMBOLES[i][3]
		bouton.position = Vector2(315 + i * 250, 480)
		bouton.name = "Symbole%d" % i
		bouton.pressed.connect(_choisir.bind(i))
		add_child(bouton)


func _rectangle(zone: Rect2, couleur: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.position = zone.position
	rect.size = zone.size
	rect.color = couleur
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	return rect


var _resolu := false

func _choisir(indice: int) -> void:
	if _resolu or not peut_jouer():
		return
	if indice != BONNE_REPONSE:
		_message.text = "La porte reste close. Relis l'indice et réessaie."
		return
	_resolu = true
	_message.text = "La larme luit dans ta lanterne…"
	var ouverture := create_tween()
	ouverture.tween_property(_battant, "size:x", 0.0, 1.0)
	await ouverture.finished
	terminer(true, 1)
