extends Node
## Tests des images de fond : taille, douceur, obstacles et accès aux objets.
##   godot --headless --path . res://tests/test_fonds.tscn

## Scènes qui ont déjà leur fond.
const LIEUX := ["res://scenes/lieu_1_village.tscn", "res://scenes/lieu_2_foret.tscn",
		"res://scenes/lieu_3_sanctuaire.tscn", "res://scenes/carte.tscn"]
const DEFIS := ["souvenirs", "melodie", "verite"]

var _echecs := 0


func _ready() -> void:
	for chemin in LIEUX:
		GameState.reinitialiser()
		for nom in ["village", "foret", "sanctuaire", "carte"]:
			GameState.poser_drapeau("vu_" + nom)
		var lieu: Node = load(chemin).instantiate()
		add_child(lieu)
		await get_tree().physics_frame
		await get_tree().physics_frame
		var sprite: Sprite2D = lieu.get_node_or_null("Fond")
		verifier(sprite != null, "fond affiché")
		if sprite == null:
			continue
		verifier(sprite.texture.get_size() * sprite.scale == Vector2(1280, 720), "couvre l'écran")
		verifier(sprite.z_index < 0, "derrière les personnages")
		verifier(lieu._cristaux[0].modulate.a < 0.5, "cristal éteint avant le fragment")
		GameState.poser_drapeau("fragment_1")
		verifier(lieu._cristaux[0].modulate.a == 1.0, "cristal allumé après")
		_tester_chemins(lieu)
		lieu.free()
	for nom in DEFIS:
		await _tester_defi(nom)
	for porte in [1, 2]:  # énigmes plus longues, symboles plus nombreux
		await _tester_defi("verite", porte)
	GameState.reinitialiser()
	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	get_tree().quit(1 if _echecs else 0)


## Parcourt le lieu pas à pas depuis le départ, comme un joueur : tout ce qui est
## interactif doit rester accessible, et les maisons infranchissables.
func _tester_chemins(lieu: Node) -> void:
	var espace: PhysicsDirectSpaceState2D = lieu.get_world_2d().direct_space_state
	var cercle := CircleShape2D.new()
	cercle.radius = 16.0
	var requete := PhysicsShapeQueryParameters2D.new()
	requete.shape = cercle
	requete.exclude = [lieu.get_node("Joueur").get_rid()]
	var depart := Vector2i(lieu.get_node("Depart").position / 20.0)
	var vus := {depart: true}
	var file := [depart]
	while not file.is_empty():
		var c: Vector2i = file.pop_back()
		for pas in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = c + pas
			if vus.has(n) or n.x < 0 or n.y < 0 or n.x > 64 or n.y > 36:
				continue
			requete.transform = Transform2D(0.0, Vector2(n) * 20.0)
			if espace.intersect_shape(requete, 1).is_empty():
				vus[n] = true
				file.append(n)
	for enfant in lieu.get_children():
		if enfant is Interactif or enfant is Sortie:
			var proche := false
			for c in vus:
				proche = proche or (Vector2(c) * 20.0).distance_to(enfant.position) < 45.0
			verifier(proche, "accès à " + enfant.name)
	for c in vus:
		if not lieu.obstacles.is_empty() and c.y * 20 < 140:
			verifier(false, "le joueur marche sur les maisons en %s" % (c * 20))
			break


## Dans un défi, les cadres de texte ne doivent ni couvrir ni bloquer les boutons.
func _tester_defi(nom: String, porte := 0) -> void:
	var jeu: Node = load("res://scenes/minijeux/minijeu_%s.tscn" % nom).instantiate()
	add_child(jeu)
	if porte > 0:
		jeu._porte = porte
		jeu._preparer_porte()
	await get_tree().process_frame
	await get_tree().process_frame
	verifier(jeu.get_node_or_null("Fond") is Fond, nom + " : fond affiché")
	var dessins: Array[Rect2] = []
	for bouton in jeu.find_children("*", "Button", true, false):
		var centre: Vector2 = bouton.global_position + Vector2(bouton.size.x / 2.0, 68)
		dessins.append(Rect2(centre - Vector2(48, 48), Vector2(96, 96)))
	verifier(dessins.size() >= 3, nom + " : boutons")
	for panneau in jeu.find_children("*", "PanelContainer", true, false):
		var zone: Rect2 = panneau.get_global_rect()
		verifier(panneau.mouse_filter == Control.MOUSE_FILTER_IGNORE, nom + " : cadre bloquant")
		verifier(Rect2(0, 0, 1280, 720).encloses(zone), "%s : cadre hors écran %s" % [nom, zone])
		for dessin in dessins:
			verifier(not zone.intersects(dessin), "%s : cadre %s sur un dessin %s" % [nom, zone, dessin])
	jeu.free()


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
