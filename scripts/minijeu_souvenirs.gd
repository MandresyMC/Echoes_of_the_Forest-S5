extends Minijeu
## THE LOST MEMORIES : cliquer sur les trois objets recherchés parmi des leurres.

## [forme, couleur, nom, sprite_id]. Les trois premiers sont les bons objets ;
## les leurres sont les symboles des autres lieux.
## La couleur teinte le sprite : blanc = couleurs d'origine.
const OBJETS := [
	["losange", Color.WHITE, "Clé ancienne", "cle"],
	["triangle", Color.WHITE, "Cloche d'argent", "cloche"],
	["cercle", Color.WHITE, "Médaillon rouge", "medaillon"],
	["triangle", Color.WHITE, "", "feuille"],
	["carre", Color.WHITE, "", "pierre"],
	["cercle", Color.WHITE, "", "soleil"],
	["croissant", Color.WHITE, "", "lune"],
	["goutte", Color.WHITE, "", "larme"],
]
const RECHERCHES := 3
const TENTATIVES := 3

var _trouves := 0
var _erreurs := 0
var _message: Label
var _souvenirs_caches := false


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("F3EFE6"))
	message_reussite = "Souvenirs retrouvés !\nFragment de mémoire 1/3"
	poser_fond(preload("res://assets/fonds/souvenirs.png"))
	var titre := creer_bandeau(4, 12)
	creer_texte(titre, 32, "THE LOST MEMORIES", Color.WHITE)
	creer_texte(titre, 24, "Mémorise ces trois souvenirs : ils vont disparaître !")
	var references: Array[BoutonForme] = []
	for i in RECHERCHES:
		var modele := BoutonForme.new(OBJETS[i][0], OBJETS[i][1], OBJETS[i][2])
		modele.sprite_id = OBJETS[i][3]
		modele.position = Vector2(340 + i * 225, 100)
		modele.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(modele)
		references.append(modele)
	_message = creer_texte(creer_bandeau(272, 12), 24, "Trouvés : 0/3", Color.WHITE)

	var cases := range(OBJETS.size())
	cases.shuffle()
	for i in OBJETS.size():
		var bouton := BoutonForme.new(OBJETS[i][0], OBJETS[i][1])
		bouton.sprite_id = OBJETS[i][3]
		var numero: int = cases[i]
		bouton.position = Vector2(215 + (numero % 4) * 235, 350 + (numero / 4) * 175)
		bouton.name = "Objet%d" % i
		bouton.pressed.connect(_choisir.bind(bouton, i))
		add_child(bouton)
	await get_tree().create_timer(4.0).timeout
	for reference in references:
		reference.hide()
	_souvenirs_caches = true
	_message.text = "Retrouve les souvenirs. Erreurs restantes : %d" % TENTATIVES


func _choisir(bouton: BoutonForme, indice: int) -> void:
	if not peut_jouer() or not _souvenirs_caches:
		return
	if indice >= RECHERCHES:
		_erreurs += 1
		bouton.disabled = true
		var restantes := TENTATIVES - _erreurs
		if restantes == 0:
			_message.text = "Les souvenirs restent introuvables…"
			terminer(false, _trouves)
		else:
			_message.text = "Ce n'est pas un souvenir oublié. Erreurs restantes : %d" % restantes
		return
	bouton.disabled = true
	# Teinte sombre et semi-transparente : le sprite retrouvé s'efface.
	bouton.couleur = Color(0.45, 0.45, 0.45, 0.6)
	bouton.legende = "Retrouvé"
	bouton.queue_redraw()
	_trouves += 1
	_message.text = "Trouvés : %d/3   •   Tentatives restantes : %d" % [_trouves, TENTATIVES - _erreurs]
	if _trouves == RECHERCHES:
		terminer(true, _trouves)
