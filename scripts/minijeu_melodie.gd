extends Minijeu
## ECHOES OF NATURE : écouter et reproduire trois séquences de symboles (3, 4 puis 5).
## Chaque symbole a sa note (fabriquée par code, voir son.gd). Aux manches 1 et 2,
## les symboles sonnent et s'allument ; à la manche 3, on n'entend que les sons.

## Émis à chaque note jouée (démonstration ou clic du joueur).
signal note_jouee(indice: int)

## [forme, couleur, nom, sprite_id, fréquence de la note en Hz].
## Couleur blanche : le sprite garde ses couleurs ; _teinte() l'assombrit au repos
## et l'éclaire quand il s'allume. Notes : sol, mi, do (un accord de do majeur,
## agréable dans n'importe quel ordre) ; plus le symbole est léger, plus c'est aigu.
const SYMBOLES := [
	["croissant", Color.WHITE, "Lune", "lune", 784.0],
	["triangle", Color.WHITE, "Feuille", "feuille", 659.0],
	["carre", Color.WHITE, "Pierre", "pierre", 523.0],
	["triangle", Color.WHITE, "Soleil", "soleil", 440.0],
	["croissant", Color.WHITE, "Larme", "larme", 392.0],
]
## Les lucioles du fond (elles ne donnent aucun indice sur la séquence).
const LUCIOLES := [Vector2(50, 70), Vector2(74, 118), Vector2(128, 136), Vector2(196, 130),
		Vector2(262, 76), Vector2(282, 120), Vector2(40, 140), Vector2(240, 146)]
const LONGUEURS := [4, 6, 5]
## Manches (numérotées à partir de 0) où la démonstration se fait au son seul.
const MANCHES_SON_SEUL := [2]

var _boutons: Array[BoutonForme] = []
## Un lecteur par symbole : deux notes rapprochées ne se coupent pas.
var _lecteurs: Array[AudioStreamPlayer] = []
var _sequence: Array[int] = []
var _manche := 0
var _position := 0
var _ecoute := false
var _message: Label


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("E3EEDC"))
	message_reussite = "La forêt chante à nouveau !\nFragment de mémoire 2/3"
	poser_fond(preload("res://assets/fonds/melodie.png"), LUCIOLES)
	var titre := creer_bandeau(16, 16, 900)
	creer_texte(titre, 32, "ECHOES OF NATURE", Color.WHITE)
	creer_texte(titre, 24, "Écoute les symboles, puis clique dans le même ordre. À la dernière séquence, écoute seulement !")
	_message = creer_texte(creer_bandeau(224), 24, "", Color.WHITE)
	for i in SYMBOLES.size():
		var bouton := BoutonForme.new(SYMBOLES[i][0], _teinte(i, false), SYMBOLES[i][2])
		bouton.sprite_id = SYMBOLES[i][3]
		bouton.position = Vector2(190 + i * 225, 330)
		bouton.name = "Symbole%d" % i
		bouton.pressed.connect(_choisir.bind(i))
		add_child(bouton)
		_boutons.append(bouton)
		var lecteur := AudioStreamPlayer.new()
		lecteur.stream = Son.note(SYMBOLES[i][4])
		add_child(lecteur)
		_lecteurs.append(lecteur)
	_nouvelle_sequence()


func _nouvelle_sequence() -> void:
	_sequence.clear()
	for i in LONGUEURS[_manche]:
		_sequence.append(randi() % SYMBOLES.size())
	_montrer()


func _montrer(annonce := "") -> void:
	_ecoute = false
	var son_seul: bool = _manche in MANCHES_SON_SEUL
	if annonce == "":
		annonce = "Écoute bien…" if son_seul else "Écoute et observe…"
	_message.text = "Séquence %d/%d : %s" % [_manche + 1, LONGUEURS.size(), annonce]
	await _attendre(1.2)
	for indice in _sequence:
		if son_seul:
			_jouer_note(indice)
		else:
			_allumer(indice, true)
		await _attendre(0.6)
		_allumer(indice, false)
		await _attendre(0.25)
	_position = 0
	_ecoute = true
	_message.text = "Séquence %d/%d : à toi !  (0/%d)" % [_manche + 1, LONGUEURS.size(), _sequence.size()]


func _choisir(indice: int) -> void:
	if not _ecoute or not peut_jouer():
		return
	if indice != _sequence[_position]:
		_montrer("Erreur, la séquence recommence.")
		return
	_allumer(indice, true)
	get_tree().create_timer(0.2).timeout.connect(_allumer.bind(indice, false))
	_position += 1
	_message.text = "Séquence %d/%d : à toi !  (%d/%d)" % [_manche + 1, LONGUEURS.size(), _position, _sequence.size()]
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


## Allume (avec sa note) ou éteint un symbole.
func _allumer(indice: int, allume: bool) -> void:
	if allume:
		_jouer_note(indice)
	_boutons[indice].allume = allume
	_boutons[indice].couleur = _teinte(indice, allume)
	_boutons[indice].queue_redraw()


func _jouer_note(indice: int) -> void:
	_lecteurs[indice].play()
	note_jouee.emit(indice)


func _attendre(duree: float) -> void:
	await get_tree().create_timer(duree).timeout
