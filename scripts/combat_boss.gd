extends Node2D
## Combat final contre Bens dans la forêt assombrie.

const FOND := preload("res://assets/fonds/foret.png")
const ELIOR := preload("res://assets/image/elior.png")
const ELIOR_FRAPPE := preload("res://assets/image/elior-frappe.png")
const BOSS := preload("res://assets/image/boss.png")
const DUREE_COMBAT := 60.0
const VIES_MAX := 6 # unités d'un demi-cœur

## Taille d'un pixel des dessins, la même que celle du fond.
const PIXEL := 4.0
## Des pieds d'Elior au centre de son image.
const PIEDS := Vector2(0, 52)
## Zone rouge au sol, en pixels du dessin : largeur et hauteur de l'ellipse.
const ZONE_SOL := Vector2i(44, 20)
const NOMBRE_EPINES := 12
const VITESSE_EPINES := 340.0
const VITESSE_FLAMME := 430.0
const ECRAN := Rect2(-60, -60, 1400, 840)

## Les tests coupent les attaques au hasard pour lancer les leurs.
var attaques_auto := true

var _elior: Sprite2D
var _boss: Sprite2D
var _barre_vies: Array[TextureProgressBar] = []
var _barre_boss: ProgressBar
var _label_temps: Label
var _label_message: Label
var _temps := DUREE_COMBAT
var _vies := VIES_MAX
var _pv_boss := 100
var _invulnerable := false
var _attaque_prete := true
var _combat_actif := true


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("11162B"))
	add_child(Fond.new(FOND, PackedVector2Array([
		Vector2(40, 50), Vector2(84, 78), Vector2(142, 52), Vector2(206, 72), Vector2(274, 48),
	])))
	_creer_assombrissement()
	_creer_personnages()
	_creer_interface()
	if attaques_auto:
		_planifier_attaques()


func _process(delta: float) -> void:
	if not _combat_actif:
		return
	_temps = maxf(0.0, _temps - delta)
	_label_temps.text = "Temps : %02d" % ceili(_temps)
	if _temps <= 0.0:
		_echec("Le temps est écoulé. Bens reprend ses forces.")


func _physics_process(delta: float) -> void:
	if not _combat_actif:
		return
	var direction := Input.get_vector("gauche", "droite", "haut", "bas")
	_elior.position += direction * 300.0 * delta
	if direction.x != 0.0:
		_elior.flip_h = direction.x < 0.0
	_elior.position.x = clampf(_elior.position.x, 96.0, 690.0)
	_elior.position.y = clampf(_elior.position.y, 260.0, 620.0)


func _unhandled_input(event: InputEvent) -> void:
	if _combat_actif and event.is_action_pressed("attaque"):
		get_viewport().set_input_as_handled()
		_attaquer()


func _creer_assombrissement() -> void:
	var voile := ColorRect.new()
	voile.position = Vector2.ZERO
	voile.size = Vector2(1280, 720)
	voile.color = Color(0.025, 0.035, 0.12, 0.76)
	voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	voile.z_index = -5
	add_child(voile)


func _creer_personnages() -> void:
	_elior = Sprite2D.new()
	_elior.texture = ELIOR
	_elior.position = Vector2(430, 470)
	_elior.scale = Vector2.ONE * (150.0 / ELIOR.get_height())
	_elior.z_index = 3
	add_child(_elior)
	_boss = Sprite2D.new()
	_boss.texture = BOSS
	_boss.position = Vector2(960, 390)
	_boss.scale = Vector2.ONE * (390.0 / BOSS.get_height())
	_boss.z_index = 2
	add_child(_boss)


func _creer_interface() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 10
	add_child(couche)
	var hud := HBoxContainer.new()
	hud.position = Vector2(24, 16)
	hud.add_theme_constant_override("separation", 20)
	couche.add_child(hud)
	var cadre_vies := Style.creer_panneau(hud, 12)
	var rangee_vies := HBoxContainer.new()
	rangee_vies.add_theme_constant_override("separation", 4)
	cadre_vies.add_child(rangee_vies)
	var cristal := Sprites.texture("cristal")
	for i in 3:
		var vie := TextureProgressBar.new()
		vie.texture_under = cristal
		vie.texture_progress = cristal
		vie.tint_under = Color("542638")
		vie.tint_progress = Color("F04452")
		vie.min_value = 0
		vie.max_value = 100
		vie.value = 100
		vie.fill_mode = TextureProgressBar.FILL_LEFT_TO_RIGHT
		vie.nine_patch_stretch = true  # le cristal remplit tout son cadre
		vie.custom_minimum_size = Vector2(40, 48)  # 10 x 12 pixels, x4
		vie.size = vie.custom_minimum_size
		rangee_vies.add_child(vie)
		_barre_vies.append(vie)
	var infos := VBoxContainer.new()
	infos.add_theme_constant_override("separation", 6)
	hud.add_child(infos)
	_label_temps = _label(infos, "Temps : 60", 28)
	_label_message = _label(infos, "Déplace-toi avec les flèches ou ZQSD. J : frapper", 20)
	var cadre_boss := Style.creer_panneau(couche, 14)
	cadre_boss.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	# Accroché au coin en haut à droite, il s'agrandit vers la gauche.
	cadre_boss.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	cadre_boss.offset_right = -24
	cadre_boss.offset_top = 16
	var boite_boss := VBoxContainer.new()
	cadre_boss.add_child(boite_boss)
	_label(boite_boss, "BENS", 24)
	_barre_boss = ProgressBar.new()
	_barre_boss.custom_minimum_size = Vector2(300, 28)
	_barre_boss.max_value = 100
	_barre_boss.value = 100
	_barre_boss.show_percentage = false
	var fond_barre := StyleBoxFlat.new()
	fond_barre.bg_color = Color("2B1C30")
	fond_barre.border_color = Color("EFE3C8")
	fond_barre.set_border_width_all(3)
	_barre_boss.add_theme_stylebox_override("background", fond_barre)
	var remplissage := StyleBoxFlat.new()
	remplissage.bg_color = Color("C83A48")
	_barre_boss.add_theme_stylebox_override("fill", remplissage)
	boite_boss.add_child(_barre_boss)


func _label(parent: Node, texte: String, taille: int) -> Label:
	var label := Label.new()
	label.text = texte
	label.add_theme_font_size_override("font_size", Style.nette(taille))
	label.add_theme_color_override("font_color", Color.WHITE)
	parent.add_child(label)
	return label


func _attaquer() -> void:
	if not _attaque_prete:
		return
	if _elior.position.distance_to(_boss.position) > 340.0:
		_label_message.text = "Approche-toi de Bens pour l'atteindre !"
		return
	_attaque_prete = false
	_elior.flip_h = false  # il frappe toujours vers Bens
	_elior.texture = ELIOR_FRAPPE
	_elior.scale = Vector2.ONE * (172.0 / ELIOR_FRAPPE.get_height())
	_pv_boss = maxi(0, _pv_boss - 5)
	_barre_boss.value = _pv_boss
	_label_message.text = "Elior frappe Bens !  (-5 PV)"
	if _pv_boss == 0:
		_victoire()
		return
	await get_tree().create_timer(0.22).timeout
	if is_instance_valid(_elior):
		_elior.texture = ELIOR
		_elior.scale = Vector2.ONE * (150.0 / ELIOR.get_height())
	await get_tree().create_timer(0.20).timeout
	_attaque_prete = true


func _planifier_attaques() -> void:
	while _combat_actif:
		await get_tree().create_timer(randf_range(2.1, 3.7)).timeout
		if not _combat_actif:
			return
		match randi_range(0, 2):
			0:
				await _attaque_epines_sol()
			1:
				await _attaque_epines_circulaires()
			2:
				await _attaque_flamme()


## 1. Épines du sol : une zone rouge prévient, puis les épines en sortent.
func _attaque_epines_sol() -> void:
	_label_message.text = "Le sol rougit sous tes pieds ! Écarte-toi !"
	var cible := _elior.position + PIEDS
	var zone := Sprite2D.new()
	zone.texture = _texture_zone()
	zone.scale = Vector2.ONE * PIXEL
	zone.position = cible
	zone.z_index = 1  # sous les pieds d'Elior
	add_child(zone)
	var clignote := zone.create_tween().set_loops()
	clignote.tween_property(zone, "modulate:a", 0.45, 0.13)
	clignote.tween_property(zone, "modulate:a", 1.0, 0.13)
	await get_tree().create_timer(1.05).timeout
	if not _combat_actif:
		zone.queue_free()
		return
	for decalage: Vector2 in [Vector2(-36, -16), Vector2(0, -22), Vector2(36, -16),
			Vector2(-60, 4), Vector2(-20, 10), Vector2(22, 10), Vector2(62, 4)]:
		_faire_sortir_epine(zone, decalage)
	if _dans_la_zone(cible):
		_subir_degats(1, "Les épines te blessent. (-½ cœur)")
	await get_tree().create_timer(0.6).timeout
	zone.queue_free()


## Une épine monte du sol : on découvre son dessin ligne par ligne, par le haut.
func _faire_sortir_epine(zone: Sprite2D, decalage: Vector2) -> void:
	var epine := _creer_epine()
	var taille := epine.texture.get_size()
	epine.centered = false
	epine.region_enabled = true
	epine.position = zone.position + decalage
	# Les épines du fond passent derrière Elior, celles de devant le recouvrent.
	epine.z_index = 2 if decalage.y < 0.0 else 4
	add_child(epine)
	var montrer := func(hauteur: float) -> void:
		var h := roundf(hauteur)
		epine.region_rect = Rect2(0, 0, taille.x, h)
		epine.offset = Vector2(-taille.x / 2.0, -h)
	montrer.call(0.0)
	var mouvement := epine.create_tween()
	mouvement.tween_method(montrer, 0.0, taille.y, 0.1)
	mouvement.tween_interval(0.3)
	mouvement.tween_method(montrer, taille.y, 0.0, 0.18)
	mouvement.tween_callback(epine.queue_free)


## Vrai si les pieds d'Elior sont dans l'ellipse rouge : ce qu'on voit est ce qui blesse.
func _dans_la_zone(centre: Vector2) -> bool:
	var ecart := (_elior.position + PIEDS - centre) / (Vector2(ZONE_SOL) * PIXEL / 2.0)
	return ecart.length() < 1.0


## Ellipse rouge : intérieur transparent, bord plein.
func _texture_zone() -> ImageTexture:
	var image := Image.create(ZONE_SOL.x, ZONE_SOL.y, false, Image.FORMAT_RGBA8)
	var demi := Vector2(ZONE_SOL) / 2.0
	for y in ZONE_SOL.y:
		for x in ZONE_SOL.x:
			var point := Vector2(x + 0.5, y + 0.5) - demi
			if (point / demi).length() > 1.0:
				continue
			var bord := (point / (demi - Vector2(1.5, 1.5))).length() > 1.0
			image.set_pixel(x, y, Color("FF3B4A") if bord else Color(0.91, 0.13, 0.21, 0.5))
	return ImageTexture.create_from_image(image)


## 2. Expulsion d'épines : elles se dressent autour de Bens, puis partent
## dans toutes les directions. Il faut se glisser entre deux épines.
func _attaque_epines_circulaires() -> void:
	_label_message.text = "Bens va expulser ses épines ! Glisse-toi entre elles !"
	var depart := randf() * TAU / NOMBRE_EPINES
	var epines: Array[Sprite2D] = []
	for i in NOMBRE_EPINES:
		var angle := depart + TAU * i / NOMBRE_EPINES
		var direction := Vector2.from_angle(angle)
		var epine := _creer_epine()
		epine.rotation = angle + PI / 2.0  # la pointe vers l'extérieur
		epine.position = _boss.position + direction * 90.0
		epine.modulate.a = 0.0
		epine.z_index = 4
		add_child(epine)
		var pousse := epine.create_tween().set_parallel()
		pousse.tween_property(epine, "position", _boss.position + direction * 165.0, 0.8)
		pousse.tween_property(epine, "modulate:a", 1.0, 0.4)
		epines.append(epine)
	await get_tree().create_timer(0.95).timeout
	while _combat_actif and not epines.is_empty():
		var delta := get_process_delta_time()
		for epine: Sprite2D in epines.duplicate():
			epine.position += Vector2.from_angle(epine.rotation - PI / 2.0) * VITESSE_EPINES * delta
			if epine.position.distance_to(_elior.position) < 38.0:
				_subir_degats(1, "Une épine te transperce. (-½ cœur)")
			elif ECRAN.has_point(epine.position):
				continue
			epines.erase(epine)
			epine.queue_free()
		await get_tree().process_frame
	for epine in epines:
		epine.queue_free()


func _creer_epine() -> Sprite2D:
	var epine := Sprite2D.new()
	epine.texture = Sprites.texture("epine")
	epine.scale = Vector2.ONE * PIXEL
	return epine


## 3. Flamme noire : elle fonce vers l'endroit où se trouve Elior.
func _attaque_flamme() -> void:
	_label_message.text = "Une flamme noire fonce vers toi ! Bouge !"
	var flamme := Sprite2D.new()
	flamme.texture = Sprites.texture("flamme_noire")
	flamme.position = _boss.position + Vector2(-145, -35)
	flamme.scale = Vector2.ZERO
	flamme.z_index = 5
	add_child(flamme)
	# Elle grossit devant Bens avant de partir.
	flamme.create_tween().tween_property(flamme, "scale", Vector2.ONE * PIXEL * 1.5, 0.45)
	await get_tree().create_timer(0.45).timeout
	if not _combat_actif:
		flamme.queue_free()
		return
	# Le dessin se retourne sans arrêt : la flamme danse.
	var danse := flamme.create_tween().set_loops()
	danse.tween_callback(func() -> void: flamme.flip_h = not flamme.flip_h).set_delay(0.09)
	var direction := (_elior.position - flamme.position).normalized()
	var touche := false
	while _combat_actif and ECRAN.has_point(flamme.position):
		flamme.position += direction * VITESSE_FLAMME * get_process_delta_time()
		if flamme.position.distance_to(_elior.position) < 42.0:
			touche = true
			break
		await get_tree().process_frame
	flamme.queue_free()
	if touche and _combat_actif:
		_subir_degats(2, "La flamme noire t'atteint. (-1 cœur)")


func _subir_degats(montant: int, message: String) -> void:
	if _invulnerable or not _combat_actif:
		return
	_vies = maxi(0, _vies - montant)
	_maj_vies()
	_label_message.text = message
	if _vies <= 0:
		_echec("Elior s'effondre. La forêt lui offre une nouvelle chance.")
		return
	_invulnerable = true
	_elior.modulate = Color(1.0, 0.55, 0.55, 0.55)
	await get_tree().create_timer(0.9).timeout
	if is_instance_valid(_elior):
		_elior.modulate = Color.WHITE
	_invulnerable = false


func _maj_vies() -> void:
	for i in _barre_vies.size():
		_barre_vies[i].value = clampf((_vies - i * 2) * 50.0, 0.0, 100.0)


func _echec(message: String) -> void:
	if not _combat_actif:
		return
	_combat_actif = false
	_afficher_fin_combat(message, "Réessayer le combat")


func _victoire() -> void:
	if not _combat_actif:
		return
	_combat_actif = false
	_elior.texture = ELIOR
	_elior.scale = Vector2.ONE * (150.0 / ELIOR.get_height())
	_boss.queue_free()
	await get_tree().create_timer(0.6).timeout
	await Dialogue.jouer("boss_vaincu")
	GameState.poser_drapeau("boss_vaincu")
	GameState.poser_drapeau("game_finished")
	Transition.aller_vers("res://scenes/conclusion.tscn", 0.8)


func _afficher_fin_combat(message: String, texte_bouton: String) -> void:
	var couche := CanvasLayer.new()
	couche.layer = 20
	add_child(couche)
	var fond := ColorRect.new()
	fond.color = Color("10163A").lerp(Color("4A101B"), 0.55)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	couche.add_child(fond)
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	couche.add_child(centre)
	var panneau := PanelContainer.new()
	panneau.add_theme_stylebox_override("panel", Style.cadre(Color.WHITE, 40))
	centre.add_child(panneau)
	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 20)
	panneau.add_child(boite)
	var texte := Label.new()
	texte.text = message
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.add_theme_font_size_override("font_size", 32)
	texte.add_theme_color_override("font_color", Color.WHITE)
	boite.add_child(texte)
	var bouton := Button.new()
	bouton.text = texte_bouton
	bouton.focus_mode = Control.FOCUS_NONE
	bouton.custom_minimum_size = Vector2(360, 68)
	bouton.add_theme_font_size_override("font_size", 28)
	bouton.add_theme_stylebox_override("normal", Style.cadre(Color.WHITE, 12))
	bouton.add_theme_stylebox_override("hover", Style.cadre(Color(1.3, 1.3, 1.3), 12))
	bouton.pressed.connect(_reessayer)
	boite.add_child(bouton)


func _reessayer() -> void:
	Transition.aller_vers("res://scenes/combat_boss.tscn")
