extends Minijeu
## THE FOREST'S MELODY : reproduire trois séquences de symboles (3, 4 puis 5).

## [forme, couleur, nom, sprite_id]. Couleur blanche : le sprite garde ses
## couleurs ; _teinte() l'assombrit au repos et l'éclaire quand il s'allume.
const SYMBOLES := [
	["croissant", Color.WHITE, "Lune", "lune"],
	["triangle", Color.WHITE, "Feuille", "feuille"],
	["carre", Color.WHITE, "Pierre", "pierre"],
]
const LONGUEURS := [3, 4, 5]

var _boutons: Array[BoutonForme] = []
var _sequence: Array[int] = []
var _manche := 0
var _position := 0
var _ecoute := false
var _message: Label


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("E3EEDC"))
	message_reussite = "La forêt chante à nouveau !\nFragment de mémoire 2/3"
	creer_texte(40, 34, "THE FOREST'S MELODY")
	creer_texte(100, 20, "Observe les symboles qui s'illuminent, puis clique dans le même ordre.")
	_message = creer_texte(200, 28)
	for i in SYMBOLES.size():
		var bouton := BoutonForme.new(SYMBOLES[i][0], _teinte(i, false), SYMBOLES[i][2])
		bouton.sprite_id = SYMBOLES[i][3]
		bouton.position = Vector2(315 + i * 250, 330)
		bouton.name = "Symbole%d" % i
		bouton.pressed.connect(_choisir.bind(i))
		add_child(bouton)
		_boutons.append(bouton)
	_nouvelle_sequence()


func _nouvelle_sequence() -> void:
	_sequence.clear()
	for i in LONGUEURS[_manche]:
		_sequence.append(randi() % SYMBOLES.size())
	_montrer()


func _montrer(annonce := "Observe…") -> void:
	_ecoute = false
	_message.text = "Séquence %d/3 : %s" % [_manche + 1, annonce]
	await _attendre(1.2)
	for indice in _sequence:
		_allumer(indice, true)
		await _attendre(0.6)
		_allumer(indice, false)
		await _attendre(0.25)
	_position = 0
	_ecoute = true
	_message.text = "Séquence %d/3 : à toi !  (0/%d)" % [_manche + 1, _sequence.size()]


func _choisir(indice: int) -> void:
	if not _ecoute or not peut_jouer():
		return
	if indice != _sequence[_position]:
		_montrer("Erreur, la séquence recommence.")
		return
	_allumer(indice, true)
	get_tree().create_timer(0.2).timeout.connect(_allumer.bind(indice, false))
	_position += 1
	_message.text = "Séquence %d/3 : à toi !  (%d/%d)" % [_manche + 1, _position, _sequence.size()]
	if _position < _sequence.size():
		return
	_ecoute = false
	_manche += 1
	if _manche == LONGUEURS.size():
		terminer(true, _manche)
	else:
		_nouvelle_sequence()


func _teinte(indice: int, allume: bool) -> Color:
	var base: Color = SYMBOLES[indice][1]
	return base.lightened(0.35) if allume else base.darkened(0.25)


func _allumer(indice: int, allume: bool) -> void:
	_boutons[indice].allume = allume
	_boutons[indice].couleur = _teinte(indice, allume)
	_boutons[indice].queue_redraw()


func _attendre(duree: float) -> void:
	await get_tree().create_timer(duree).timeout
