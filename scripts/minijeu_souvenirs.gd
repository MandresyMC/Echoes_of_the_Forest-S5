extends Minijeu
## THE LOST MEMORIES : cliquer sur les trois objets recherchés parmi des leurres.

## [forme, couleur, nom]. Les trois premiers sont les bons objets.
const OBJETS := [
	["losange", Color("F5B700"), "Clé ancienne"],
	["triangle", Color("8FA9C9"), "Cloche d'argent"],
	["cercle", Color("C0392B"), "Médaillon rouge"],
	["cercle", Color("F5B700"), ""],
	["carre", Color("C0392B"), ""],
	["losange", Color("8FA9C9"), ""],
	["triangle", Color("76B729"), ""],
	["carre", Color("7A4EAB"), ""],
]
const RECHERCHES := 3

var _trouves := 0
var _message: Label


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("F3EFE6"))
	message_reussite = "Souvenirs retrouvés !\nFragment de mémoire 1/3"
	creer_texte(16, 34, "THE LOST MEMORIES")
	creer_texte(64, 20, "Clique sur les trois objets recherchés :")
	for i in RECHERCHES:
		var modele := BoutonForme.new(OBJETS[i][0], OBJETS[i][1], OBJETS[i][2])
		modele.position = Vector2(340 + i * 225, 100)
		modele.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(modele)
	_message = creer_texte(285, 24, "Trouvés : 0/3")

	var cases := range(OBJETS.size())
	cases.shuffle()
	for i in OBJETS.size():
		var bouton := BoutonForme.new(OBJETS[i][0], OBJETS[i][1])
		var numero: int = cases[i]
		bouton.position = Vector2(215 + (numero % 4) * 235, 350 + (numero / 4) * 175)
		bouton.name = "Objet%d" % i
		bouton.pressed.connect(_choisir.bind(bouton, i))
		add_child(bouton)


func _choisir(bouton: BoutonForme, indice: int) -> void:
	if not peut_jouer():
		return
	if indice >= RECHERCHES:
		_message.text = "Ce n'est pas un souvenir oublié. Essaie encore.   (%d/3)" % _trouves
		return
	bouton.disabled = true
	bouton.couleur = Color(0.7, 0.7, 0.7)
	bouton.legende = "Retrouvé"
	bouton.queue_redraw()
	_trouves += 1
	_message.text = "Trouvés : %d/3" % _trouves
	if _trouves == RECHERCHES:
		terminer(true, _trouves)
