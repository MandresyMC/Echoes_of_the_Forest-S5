extends Node
## Tests des images de fond : taille, douceur, obstacles et accès aux objets.
##   godot --headless --path . res://tests/test_fonds.tscn

## Scènes qui ont déjà leur fond.
const LIEUX := ["res://scenes/lieu_1_village.tscn"]

var _echecs := 0


func _ready() -> void:
	for chemin in LIEUX:
		GameState.reinitialiser()
		GameState.poser_drapeau("vu_village")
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
		if c.y * 20 < 140:
			verifier(false, "le joueur marche sur les maisons en %s" % (c * 20))
			break


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
