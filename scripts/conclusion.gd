extends Node2D
## Séquence finale : le récit (dialogue « conclusion »), puis l'écran de fin.

var _couche: CanvasLayer


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("4A4A5A"))
	GameState.poser_drapeau("game_finished")
	_couche = CanvasLayer.new()
	add_child(_couche)
	while Transition.occupe:
		await get_tree().process_frame
	# La forêt retrouve ses couleurs pendant le récit.
	create_tween().tween_method(RenderingServer.set_default_clear_color,
			Color("4A4A5A"), Color("CFE8B8"), 8.0)
	await Dialogue.jouer("conclusion")
	_afficher_fin()


func _draw() -> void:
	for i in 3:
		BoutonForme.dessiner(self, "losange", Vector2(520 + i * 120, 190), 40, Color("F5B700"))


func _afficher_fin() -> void:
	var fond := ColorRect.new()
	fond.color = Color("222E76")
	_couche.add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 24)
	boite.alignment = BoxContainer.ALIGNMENT_CENTER
	_couche.add_child(boite)
	boite.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_texte(boite, "ECHOES OF THE FOREST", 56)
	_texte(boite, "Les trois fragments sont réunis (3/3).\nLes souvenirs avaient été effacés pour protéger les habitants d'une grande douleur.\nAujourd'hui la forêt se souvient, et elle n'est plus seule pour porter sa peine.", 24)
	_texte(boite, "FIN", 40)

	var bouton := Button.new()
	bouton.name = "Rejouer"
	bouton.text = "Rejouer"
	bouton.focus_mode = Control.FOCUS_NONE
	bouton.custom_minimum_size = Vector2(240, 60)
	bouton.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bouton.add_theme_font_size_override("font_size", 24)
	bouton.pressed.connect(_rejouer)
	boite.add_child(bouton)


func _texte(parent: Node, texte: String, taille_police: int) -> void:
	var label := Label.new()
	label.text = texte
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", taille_police)
	label.add_theme_color_override("font_color", Color.WHITE)
	parent.add_child(label)


func _rejouer() -> void:
	if Transition.occupe:
		return
	GameState.reinitialiser()
	Transition.aller_vers("res://scenes/carte.tscn")
