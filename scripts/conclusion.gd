extends Node2D
## Présentation des fragments, offre de Bens, puis choix entre secret et combat.

var _couche: CanvasLayer
var _choix_en_cours := false
var _fragments_visibles := 0
var _bens: Sprite2D


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("4A4A5A"))
	_couche = CanvasLayer.new()
	add_child(_couche)
	while Transition.occupe:
		await get_tree().process_frame
	if GameState.a_drapeau("boss_vaincu"):
		GameState.poser_drapeau("game_finished")
		_afficher_fin(false)
		return
	_creer_personnage(Sprites.texture("elior"), Vector2(480, 390), 150.0)
	# La forêt retrouve ses couleurs pendant le récit.
	create_tween().tween_method(RenderingServer.set_default_clear_color,
			Color("4A4A5A"), Color("CFE8B8"), 8.0)
	for i in 3:
		_fragments_visibles = i + 1
		queue_redraw()
		await get_tree().create_timer(0.45).timeout
	await get_tree().create_timer(0.7).timeout
	await Dialogue.jouer("conclusion")
	# Bens sort de l'ombre, face à Elior.
	_bens = _creer_personnage(Sprites.texture("bens"), Vector2(800, 372), 186.0)
	_bens.flip_h = true  # il regarde Elior
	_bens.modulate = Color(0, 0, 0, 0)
	var arrivee := create_tween()
	arrivee.tween_property(_bens, "modulate", Color.BLACK, 0.6)
	arrivee.tween_property(_bens, "modulate", Color.WHITE, 0.6)
	await arrivee.finished
	await Dialogue.jouer("bens_offre")
	_afficher_choix()


func _creer_personnage(texture: Texture2D, place: Vector2, hauteur: float) -> Sprite2D:
	var personnage := Sprite2D.new()
	personnage.texture = texture
	personnage.position = place
	personnage.scale = Vector2.ONE * (hauteur / texture.get_height())
	add_child(personnage)
	return personnage


## Les trois fragments réunis : trois cristaux allumés (10 x 12 pixels, x6).
func _draw() -> void:
	for i in _fragments_visibles:
		draw_texture_rect(Sprites.texture("cristal"), Rect2(490 + i * 120, 154, 60, 72), false)


func _afficher_choix() -> void:
	var fond := ColorRect.new()
	fond.color = Color("10163A").lerp(Color.TRANSPARENT, 0.2)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_couche.add_child(fond)
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_couche.add_child(centre)
	var panneau := PanelContainer.new()
	panneau.add_theme_stylebox_override("panel", Style.cadre(Color.WHITE, 32))
	centre.add_child(panneau)
	var choix := VBoxContainer.new()
	choix.add_theme_constant_override("separation", 20)
	panneau.add_child(choix)
	var garder := _bouton_choix("Garder le secret (finir le jeu)")
	garder.pressed.connect(_garder_secret)
	choix.add_child(garder)
	var refuser := _bouton_choix("Refuser l'offre (combattre le boss)")
	refuser.pressed.connect(_refuser_offre)
	choix.add_child(refuser)


func _bouton_choix(texte: String) -> Button:
	var bouton := Button.new()
	bouton.text = texte
	bouton.focus_mode = Control.FOCUS_NONE
	bouton.custom_minimum_size = Vector2(620, 76)
	bouton.add_theme_font_size_override("font_size", 28)
	bouton.add_theme_stylebox_override("normal", Style.cadre(Color.WHITE, 12))
	bouton.add_theme_stylebox_override("hover", Style.cadre(Color(1.3, 1.3, 1.3), 12))
	bouton.add_theme_stylebox_override("pressed", Style.cadre(Color(0.75, 0.75, 0.75), 12))
	return bouton


func _garder_secret() -> void:
	if _choix_en_cours:
		return
	_choix_en_cours = true
	await Dialogue.jouer("bens_secret_fin")
	GameState.poser_drapeau("game_finished")
	_afficher_fin(true)


func _refuser_offre() -> void:
	if _choix_en_cours:
		return
	_choix_en_cours = true
	await Dialogue.jouer("bens_refus")
	Transition.aller_vers("res://scenes/combat_boss.tscn")


func _afficher_fin(secret_garde: bool) -> void:
	for enfant in _couche.get_children():
		enfant.queue_free()
	var fond := ColorRect.new()
	fond.color = Color("222E76")
	_couche.add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Garde une bande en bas pour le générique défilant.
	var centre := CenterContainer.new()
	_couche.add_child(centre)
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centre.offset_bottom = -160
	var panneau := PanelContainer.new()
	panneau.add_theme_stylebox_override("panel", Style.cadre(Color.WHITE, 48))
	centre.add_child(panneau)
	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 24)
	boite.alignment = BoxContainer.ALIGNMENT_CENTER
	panneau.add_child(boite)

	var cristaux := HBoxContainer.new()
	cristaux.alignment = BoxContainer.ALIGNMENT_CENTER
	cristaux.add_theme_constant_override("separation", 24)
	boite.add_child(cristaux)
	for i in 3:
		var cristal := TextureRect.new()
		cristal.texture = Sprites.texture("cristal")
		cristal.custom_minimum_size = Vector2(40, 48)
		cristal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cristaux.add_child(cristal)
	_texte(boite, "ECHOES OF THE FOREST", 56)
	var texte_fin := "Elior choisit de garder le secret. Bens s'efface dans la forêt, et le village conserve sa paix." if secret_garde else "Elior refuse le silence. Bens vaincu, la forêt peut enfin partager la vérité avec ses habitants."
	_texte(boite, "Les trois fragments sont réunis (3/3).\n" + texte_fin, 24)
	_texte(boite, "FIN", 40)

	var bouton := Button.new()
	bouton.name = "Rejouer"
	bouton.text = "Rejouer"
	bouton.focus_mode = Control.FOCUS_NONE
	bouton.custom_minimum_size = Vector2(240, 60)
	bouton.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bouton.add_theme_font_size_override("font_size", 24)
	# Bouton pixel art : le cadre s'éclaircit au survol et s'assombrit au clic.
	bouton.add_theme_stylebox_override("normal", Style.cadre(Color.WHITE, 12))
	bouton.add_theme_stylebox_override("hover", Style.cadre(Color(1.3, 1.3, 1.3), 12))
	bouton.add_theme_stylebox_override("pressed", Style.cadre(Color(0.75, 0.75, 0.75), 12))
	bouton.pressed.connect(_rejouer)
	boite.add_child(bouton)

	_afficher_credits()


func _afficher_credits() -> void:
	var zone := Control.new()
	zone.name = "Credits"
	zone.anchor_top = 1.0
	zone.anchor_right = 1.0
	zone.anchor_bottom = 1.0
	zone.offset_top = -160
	zone.clip_contents = true
	_couche.add_child(zone)

	var fond := ColorRect.new()
	fond.color = Color("192356")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	zone.add_child(fond)

	var separateur := ColorRect.new()
	separateur.color = Color("FFFFFF")
	separateur.anchor_right = 1.0
	separateur.offset_bottom = 2
	zone.add_child(separateur)

	var texte := VBoxContainer.new()
	texte.anchor_right = 1.0
	texte.offset_left = 24
	texte.offset_right = -24
	texte.add_theme_constant_override("separation", 10)
	texte.alignment = BoxContainer.ALIGNMENT_CENTER
	zone.add_child(texte)
	_ligne_credit(texte, "CRÉDITS", 28)
	_ligne_credit(texte, "RAKOTONDRAZANAJATOVO Mandresy - ETU004051", 22)
	_ligne_credit(texte, "RAVELOMANANTSOA Tony Mahefa - ETU004054", 22)
	_ligne_credit(texte, "RAKOTOBE Riki Joshua - ETU004155", 22)
	_ligne_credit(texte, "ANDRIANOROAVONIAINA Tendry - ETU004186", 22)
	_ligne_credit(texte, "RESSOURCES", 24)
	# Résumé de CREDITS.txt : à modifier en même temps que ce fichier.
	_ligne_credit(texte, "Musiques : Gong Logic (Jeffrey Dick) - gonglogic.itch.io", 20)
	_ligne_credit(texte, "Packs Free Game Music Sampler et Neon Mile", 20)
	_ligne_credit(texte, "Personnages et objets : pixel art dessiné par Tendry", 20)
	_ligne_credit(texte, "Lieux, interface et fonds : pixel art dessiné par code", 20)
	_ligne_credit(texte, "Notes d'Echoes of Nature et bruitages du combat : fabriqués par code", 20)
	_ligne_credit(texte, "Police : Pixelify Sans (The Pixelify Sans Project Authors, OFL 1.1)", 20)
	_ligne_credit(texte, "Moteur : Godot Engine 4.8 (licence MIT)", 20)
	_ligne_credit(texte, "Projet de départ : « Jeu d'exploration », ITUniversity", 20)
	_ligne_credit(texte, "OUTILS D'IA", 24)
	_ligne_credit(texte, "Claude (Anthropic) : programmation, pixel art, sons par code, tests, documentation", 20)

	await get_tree().process_frame
	var hauteur_texte := texte.get_combined_minimum_size().y
	texte.size = Vector2(zone.size.x, hauteur_texte)
	texte.position.y = zone.size.y
	var duree := (zone.size.y + hauteur_texte) / 24.0
	var defilement := create_tween().set_loops()
	defilement.tween_property(texte, "position:y", -hauteur_texte, duree).from(zone.size.y)
	defilement.tween_callback(func() -> void: texte.position.y = zone.size.y)


func _ligne_credit(parent: VBoxContainer, contenu: String, taille_police: int) -> void:
	var label := Label.new()
	label.text = contenu
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", Style.nette(taille_police))
	label.add_theme_color_override("font_color", Color.WHITE)
	parent.add_child(label)


func _texte(parent: Node, texte: String, taille_police: int) -> void:
	var label := Label.new()
	label.text = texte
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", Style.nette(taille_police))
	label.add_theme_color_override("font_color", Color.WHITE)
	parent.add_child(label)


func _rejouer() -> void:
	if Transition.occupe:
		return
	GameState.reinitialiser()
	Transition.aller_vers("res://scenes/carte.tscn")
