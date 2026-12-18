extends SceneTree
## Dessine les images de fond du jeu et les enregistre dans assets/fonds/.
##   godot --headless --path . --script outils/dessiner_fonds.gd
##       dessine seulement les images qui n'existent pas encore ;
##   godot --headless --path . --script outils/dessiner_fonds.gd -- foret carte
##       redessine ces images, en remplaçant les PNG (et donc vos retouches).
##
## Une image fait 320 x 180 pixels, affichée x4 (1280 x 720).

const L := 320
const H := 180

var _img: Image
var _hasard := RandomNumberGenerator.new()
var _bruit := FastNoiseLite.new()


func _initialize() -> void:
	var dessins := {
		"village": _village, "carte": _carte, "foret": _foret, "sanctuaire": _sanctuaire,
		"souvenirs": _souvenirs, "melodie": _melodie, "verite": _verite,
	}
	var demandes := OS.get_cmdline_user_args()
	for nom in dessins:
		var chemin := "res://assets/fonds/%s.png" % nom
		if nom in demandes or (demandes.is_empty() and not FileAccess.file_exists(chemin)):
			dessins[nom].call()
			_img.save_png(chemin)
			print("Dessiné : " + chemin)
	quit()


# --- Outils de dessin ---

func _nouvelle(graine: int) -> void:
	_img = Image.create_empty(L, H, false, Image.FORMAT_RGB8)
	_hasard.seed = graine
	_bruit.seed = graine
	_bruit.frequency = 0.06


func _px(x: int, y: int, c: String) -> void:
	if x >= 0 and y >= 0 and x < L and y < H:
		_img.set_pixel(x, y, Color(c))


func _rect(x: int, y: int, l: int, h: int, c: String) -> void:
	_img.fill_rect(Rect2i(x, y, l, h), Color(c))


func _disque(cx: float, cy: float, rx: float, ry: float, c: String) -> void:
	for y in range(int(cy - ry), int(cy + ry) + 1):
		for x in range(int(cx - rx), int(cx + rx) + 1):
			if pow((x - cx) / rx, 2) + pow((y - cy) / ry, 2) <= 1.0:
				_px(x, y, c)


## Mélange une couleur avec ce qui est déjà dessiné (0 = rien, 1 = opaque).
func _teinter(x: int, y: int, c: String, force: float) -> void:
	if x >= 0 and y >= 0 and x < L and y < H:
		_img.set_pixel(x, y, _img.get_pixel(x, y).lerp(Color(c), force))


func _halo(cx: int, cy: int, rayon: int, c: String, force: float) -> void:
	for y in range(cy - rayon, cy + rayon + 1):
		for x in range(cx - rayon, cx + rayon + 1):
			var d := Vector2(x - cx, y - cy).length() / rayon
			if d < 1.0:
				_teinter(x, y, c, force * (1.0 if d < 0.5 else 0.5))


func _ligne(a: Vector2, b: Vector2, c: String, epaisseur := 1) -> void:
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		_rect(int(p.x) - epaisseur / 2, int(p.y) - epaisseur / 2, epaisseur, epaisseur, c)


## Touffe d'herbe : trois brins.
func _touffe(x: int, y: int, c: String) -> void:
	for p in [[0, 0], [0, -1], [-1, -1], [-2, -2], [1, -1], [1, -2], [0, -2], [0, -3]]:
		if p != [0, -2]:
			_px(x + p[0], y + p[1], c)


func _fleur(x: int, y: int, c: String) -> void:
	for p in [[0, -1], [-1, 0], [1, 0], [0, 1]]:
		_px(x + p[0], y + p[1], c)
	_px(x, y, "F2D479")


# --- Village : une place envahie par l'herbe ---

func _village() -> void:
	_nouvelle(7)
	var herbe: Array[Vector2i] = []
	for y in H:
		for x in L:
			var b := _bruit.get_noise_2d(x, y)
			# La place (ellipse) et le chemin vers la sortie, aux bords irréguliers.
			var place := pow((x - 160) / 124.0, 2) + pow((y - 98) / 55.0, 2)
			var chemin := absf(x - 160 + b * 8.0) / 34.0 if y > 98 else 9.0
			var d := minf(place, chemin) + b * 0.45
			if d < 0.9:
				_px(x, y, "DFCBA3" if b > 0.22 else ("EBDCBB" if b < -0.25 else "E6D5B0"))
			elif d < 1.0:
				_px(x, y, "D3C795" if (x + y) % 2 else "E6D5B0")
			else:
				_px(x, y, "A9BE82" if b > 0.2 else ("C1D19B" if b < -0.22 else "B5C78E"))
				herbe.append(Vector2i(x, y))

	# Herbes et fleurs, sur l'herbe seulement ; quelques pousses sur la place.
	for i in 190:
		var p := herbe[_hasard.randi() % herbe.size()]
		_touffe(p.x, p.y, "93AC6E" if i % 3 else "CBDAA6")
	for i in 26:
		var p := herbe[_hasard.randi() % herbe.size()]
		_fleur(p.x, p.y, "F4EDE4" if i % 2 else "E3AEB8")
	for i in 60:
		var x := _hasard.randi_range(50, 270)
		var y := _hasard.randi_range(52, 145)
		if _img.get_pixel(x, y).r > 0.85:
			_rect(x, y, _hasard.randi_range(1, 3), 1, "CFB98F")
			if i % 4 == 0:
				_touffe(x, y, "A9B97C")

	_arbre(14, 34, 17)
	_arbre(52, 22, 14)
	_arbre(306, 36, 16)
	_arbre(280, 20, 13)

	_maison(101, 42, 1)
	_clocher(156, 20)
	_maison(184, 44, 2)
	_ruine(237)

	_cloture(0, 58, 44, [17, 18, 19, 20, 21, 22, 23])
	_cloture(277, 56, 43, [26, 27, 28, 29, 30])
	_puits(17, 112)
	_tonneau(284, 122)
	_tonneau(296, 126)
	_caisse(289, 137)
	_arbre(10, 164, 18)
	_arbre(38, 176, 13)
	_arbre(309, 168, 18)


func _arbre(cx: int, cy: int, r: int) -> void:
	_disque(cx, cy + r * 0.9, r * 0.9, r * 0.3, "94A971")
	_rect(cx - 2, cy + r / 2, 5, r / 2 + 3, "9A7E5F")
	_rect(cx + 1, cy + r / 2, 2, r / 2 + 3, "836A50")
	_disque(cx, cy, r, r * 0.85, "829C66")
	_disque(cx - 1, cy - 2, r - 2, r * 0.7, "93AD74")
	_disque(cx - r * 0.3, cy - r * 0.3, r * 0.5, r * 0.35, "A8C088")
	for i in r * 2:
		var a := _hasard.randf() * TAU
		var d := _hasard.randf() * r * 0.8
		_rect(int(cx + cos(a) * d), int(cy + sin(a) * d * 0.8), 2, 1, "829C66" if i % 2 else "B4CA95")


## Maison abandonnée : toit de chaume troué, porte barrée, lierre.
func _maison(x: int, l: int, modele: int) -> void:
	_rect(x + 1, 38, l + 3, 3, "94A971")
	_rect(x + 3, 20, l - 6, 19, "DBC8A6")
	_rect(x + 3, 20, l - 6, 3, "B9A27F")
	_rect(x + l - 8, 20, 5, 19, "CBB590")
	for px in [x + 3, x + l / 2 - 8, x + l / 2 + 6, x + l - 5]:
		_rect(px, 21, 2, 18, "A08361")
	# Porte barrée et fenêtre sombre.
	var porte := x + l / 2 - 5
	_rect(porte, 26, 10, 13, "7C6250")
	_rect(porte + 1, 27, 8, 12, "94765C")
	_rect(porte + 4, 27, 1, 12, "7C6250")
	for i in 10:
		_px(porte + i, 30 + i / 3, "CDB48D")
		_px(porte + i, 36 - i / 3, "CDB48D")
	var fenetre := x + 7 if modele == 1 else x + l - 14
	_rect(fenetre, 26, 7, 7, "A08361")
	_rect(fenetre + 1, 27, 5, 5, "6B6674")
	_px(fenetre + 2, 28, "8F8A99")
	# Toit : s'élargit vers le bas.
	for y in range(3, 23):
		var retrait := maxi(0, (19 - y) / 2)
		for px in range(x + retrait, x + l - retrait):
			var c := "CDB07A"
			if y % 5 == 2:
				c = "B5965F"
			elif (px * 7 + y * 3) % 11 == 0:
				c = "DCC492"
			if y == 3 or y >= 21 or px == x + retrait or px == x + l - retrait - 1:
				c = "9C7F50"
			_px(px, y, c)
	var trou := x + (27 if modele == 1 else 12)
	_disque(trou, 12, 4.5, 3.2, "7A6552")
	_rect(trou - 1, 9, 1, 7, "A08361")
	# Lierre qui retombe.
	for i in 9:
		var lx := x + l - 4 - i if modele == 1 else x + 2 + i
		_rect(lx, 18, 1, 4 + _hasard.randi_range(0, 11 - i), "93AD74" if i % 2 else "829C66")


## Le clocher vide : la cloche d'argent est tombée sur la place.
func _clocher(x: int, l: int) -> void:
	_rect(x + 1, 38, l + 3, 3, "94A971")
	_rect(x, 12, l, 27, "BDBAB5")
	_rect(x + l - 5, 12, 5, 27, "A9A6A3")
	for y in range(14, 39, 4):
		_rect(x, y, l, 1, "ABA8A4")
		for px in range(x + (2 if y % 8 == 2 else 5), x + l, 7):
			_rect(px, y, 1, mini(4, 39 - y), "ABA8A4")
	_rect(x + 5, 15, l - 10, 10, "68636F")
	_rect(x + 4, 25, l - 8, 2, "CFCCC6")
	_rect(x + l / 2, 15, 1, 5, "C9AE7C")  # la corde coupée
	for y in range(1, 13):
		var demi := mini(y, l / 2 + 2)
		_rect(x + l / 2 - demi, y, demi * 2, 1, "A98F6C" if y % 4 else "8F7758")
	for i in 5:
		_rect(x + i, 30 - i, 1, 9 + i, "93AD74" if i % 2 else "829C66")


## Maison écroulée : il ne reste que des murs.
func _ruine(x: int) -> void:
	_rect(x, 38, 37, 3, "94A971")
	var hauts := [14, 15, 13, 16, 20, 23, 22, 25, 28, 30, 29, 31, 30, 27, 24, 26, 22, 19]
	for i in hauts.size():
		_rect(x + i * 2, hauts[i], 2, 39 - hauts[i], "D5C29F" if i % 3 else "C6B08B")
		_rect(x + i * 2, hauts[i], 2, 1, "A08361")
	_rect(x + 4, 22, 5, 6, "8FA770")
	for i in 14:
		_rect(x + 3 + i, 22 + i, 3, 1, "94795A")  # poutre tombée
	for p in [[10, 37], [17, 39], [24, 38], [31, 40]]:
		_rect(x + p[0], p[1], 4, 2, "BDBAB5")
		_rect(x + p[0], p[1] + 1, 4, 1, "A09D9A")
	_touffe(x + 14, 39, "829C66")
	_touffe(x + 28, 40, "829C66")


func _cloture(x: int, y: int, l: int, manques: Array) -> void:
	for i in l:
		if i in manques:
			continue
		_px(x + i, y + 8, "94A971")
		for dy in [2, 5]:
			_px(x + i, y + dy, "BCA17B")
			_px(x + i, y + dy + 1, "9A7E5F")
	for px in range(x + 3, x + l, 10):
		if (px - x) in manques:
			continue
		_rect(px, y - 1, 3, 10, "B0946E")
		_rect(px + 2, y - 1, 1, 10, "8B7055")
	_touffe(x + l / 2, y + 9, "829C66")


func _puits(x: int, y: int) -> void:
	_disque(x + 12, y + 24, 14, 4, "94A971")
	_rect(x + 2, y + 4, 2, 13, "9A7E5F")
	_rect(x + 20, y + 4, 2, 13, "836A50")
	for i in 6:
		_rect(x + 6 - i, y + i, 12 + i * 2, 1, "B8976A" if i % 2 else "A07F57")
	_disque(x + 12, y + 17, 11, 3.5, "CFCCC6")
	_disque(x + 12, y + 17, 8, 2.2, "5F6670")
	_rect(x + 1, y + 18, 22, 7, "BDBAB5")
	for i in 22:
		_px(x + 1 + i, y + 21, "A09D9A")
		if i % 6 == 2:
			_rect(x + 1 + i, y + 18, 1, 3, "A09D9A")
			_rect(x + 1 + (i + 3) % 22, y + 22, 1, 3, "A09D9A")
	_rect(x + 11, y + 6, 1, 9, "D8C49A")
	_touffe(x + 1, y + 26, "829C66")
	_touffe(x + 22, y + 27, "829C66")


func _tonneau(x: int, y: int) -> void:
	_rect(x, y + 11, 11, 2, "94A971")
	_rect(x + 1, y, 8, 12, "B0916A")
	_rect(x, y + 2, 10, 8, "B0916A")
	_rect(x + 7, y + 1, 2, 10, "967A58")
	_rect(x, y + 3, 10, 1, "8C8883")
	_rect(x, y + 8, 10, 1, "8C8883")
	_rect(x + 2, y, 6, 1, "7C6250")


func _caisse(x: int, y: int) -> void:
	_rect(x + 1, y + 11, 13, 2, "94A971")
	_rect(x, y, 12, 12, "8F7355")
	_rect(x + 1, y + 1, 10, 10, "C2A57C")
	for i in 10:
		_px(x + 1 + i, y + 1 + i, "8F7355")
		_px(x + 10 - i, y + 1 + i, "8F7355")


# --- Carte : un vieux parchemin dessiné à l'encre ---

func _carte() -> void:
	_nouvelle(21)
	_bruit.frequency = 0.03
	for y in H:
		for x in L:
			var b := _bruit.get_noise_2d(x, y)
			_px(x, y, "EADBB8" if b > 0.2 else ("F3E8CD" if b < -0.2 else "EFE2C3"))
			# Bords usés et brunis.
			var bord := mini(mini(x, L - 1 - x), mini(y, H - 1 - y)) + int(b * 7.0)
			if bord < 2:
				_px(x, y, "C4A878")
			elif bord < 5:
				_px(x, y, "D6BF92")
			elif bord < 9 and (x + y) % 2 == 0:
				_px(x, y, "DFCBA2")
	# Plis du papier.
	for y in H:
		for x in [107, 213]:
			_teinter(x, y, "C9B182", 0.45)
			_teinter(x + 1, y, "FFF8E6", 0.4)
	for x in L:
		_teinter(x, 90, "C9B182", 0.45)
		_teinter(x, 91, "FFF8E6", 0.4)

	# Rivière, en bas à gauche.
	for x in range(6, 120):
		var y := int(150 + sin(x * 0.07) * 7.0 - x * 0.06)
		_rect(x, y, 1, 5, "BFD3CF")
		_px(x, y, "93AFAC")
		_px(x, y + 5, "93AFAC")
		if x % 13 < 4:
			_px(x, y + 2, "E3EEEA")

	_disque(124, 144, 14, 7, "93AFAC")
	_disque(124, 144, 13, 6, "BFD3CF")
	_rect(118, 144, 6, 1, "E3EEEA")

	# Chemin en pointillés : départ, puis les trois lieux.
	_pointilles([Vector2(160, 158), Vector2(156, 135), Vector2(160, 112), Vector2(160, 86)])
	_pointilles([Vector2(160, 112), Vector2(125, 118), Vector2(92, 104), Vector2(65, 86)])
	_pointilles([Vector2(160, 112), Vector2(196, 120), Vector2(228, 104), Vector2(255, 86)])
	_ligne(Vector2(157, 163), Vector2(163, 169), "B4553F", 2)
	_ligne(Vector2(163, 163), Vector2(157, 169), "B4553F", 2)

	for p in [[24, 112], [34, 108], [42, 115], [108, 138], [118, 133], [126, 141], [196, 136], [206, 141], [185, 144]]:
		_sapin_encre(p[0], p[1])
	for p in [[214, 160], [228, 154], [242, 161]]:
		_montagne_encre(p[0], p[1])
	for p in [[16, 128], [60, 122], [140, 146], [236, 124], [262, 118], [178, 165]]:
		_touffe(p[0], p[1], "B79C6C")
	_boussole(286, 142)


func _pointilles(points: Array) -> void:
	var courbe := Curve2D.new()
	for i in points.size():
		var avant: Vector2 = points[maxi(i - 1, 0)]
		var apres: Vector2 = points[mini(i + 1, points.size() - 1)]
		var t := (apres - avant) / 6.0
		courbe.add_point(points[i], -t, t)
	var d := 0.0
	while d < courbe.get_baked_length():
		var p := courbe.sample_baked(d)
		_rect(int(p.x), int(p.y), 2, 2, "A5744F")
		d += 6.0


func _sapin_encre(x: int, y: int) -> void:
	for i in 9:
		_rect(x - i / 2, y + i, i / 2 * 2 + 1, 1, "B9C19A")
		_px(x - i / 2, y + i, "84895F")
		_px(x + i / 2, y + i, "84895F")
	_rect(x - 4, y + 8, 9, 1, "84895F")
	_rect(x, y + 9, 1, 3, "937650")


func _montagne_encre(x: int, y: int) -> void:
	for i in 12:
		_rect(x - i, y + i, i * 2 + 1, 1, "DCCBA4")
		_rect(x, y + i, i + 1, 1, "CDB88C")
		_px(x - i, y + i, "94774F")
		_px(x + i, y + i, "94774F")
		if i < 4:
			_rect(x - i + 1, y + i, maxi(i * 2 - 1, 0), 1, "FBF5E6")


func _boussole(cx: int, cy: int) -> void:
	_disque(cx, cy, 15, 15, "A58659")
	_disque(cx, cy, 14, 14, "F5ECD4")
	_disque(cx, cy, 11, 11, "D9C79E")
	_disque(cx, cy, 10, 10, "F5ECD4")
	for i in 12:
		var l := (12 - i) / 4
		_rect(cx - l, cy - i, l * 2 + 1, 1, "B4553F")
		_rect(cx - l, cy + i, l * 2 + 1, 1, "8A6C46")
		_rect(cx - i, cy - l, 1, l * 2 + 1, "B99A6A")
		_rect(cx + i, cy - l, 1, l * 2 + 1, "B99A6A")
	_rect(cx, cy, 1, 1, "F5ECD4")
	for p in [[-2, -21], [-2, -20], [-2, -19], [-2, -18], [-1, -20], [0, -19], [1, -21], [1, -20], [1, -19], [1, -18]]:
		_px(cx + p[0], cy + p[1], "8A6C46")


# --- Forêt : une clairière de mousse ---

func _foret() -> void:
	_nouvelle(12)
	var bords: Array[Vector2i] = []
	for y in H:
		for x in L:
			var b := _bruit.get_noise_2d(x, y)
			var clairiere := pow((x - 160) / 128.0, 2) + pow((y - 98) / 56.0, 2)
			var chemin := absf(x - 160 + b * 10.0) / 34.0 if y > 98 else 9.0
			var d := minf(clairiere, chemin) + b * 0.5
			if d < 0.9:
				_px(x, y, "C9DBB4" if b > 0.2 else ("DCE9CB" if b < -0.22 else "D3E2C0"))
			elif d < 1.02:
				_px(x, y, "B4CBA0" if (x + y) % 2 else "D3E2C0")
			else:
				_px(x, y, "8FB08A" if b > 0.15 else ("A6C29C" if b < -0.2 else "9BB993"))
				bords.append(Vector2i(x, y))
	for i in 170:
		var p := bords[_hasard.randi() % bords.size()]
		_touffe(p.x, p.y, "7C9F7A" if i % 3 else "B9D1AD")
	for i in 45:
		var x := _hasard.randi_range(45, 275)
		var y := _hasard.randi_range(55, 145)
		_touffe(x, y, "B2C99B") if i % 3 else _rect(x, y, 2, 1, "C3AF86")

	# Le mur d'arbres du fond : troncs, puis deux rangs de feuillage.
	_rect(0, 0, L, 30, "6E9277")
	for i in 22:
		var x := 4 + i * 15 + _hasard.randi_range(-3, 3)
		_rect(x, 14, 6, 25, "8E7A66")
		_rect(x + 4, 14, 2, 25, "75644F")
		_rect(x - 1, 37, 8, 2, "8E7A66")
		_rect(x + 1, 22 + i % 5, 1, 5, "A5917B")
	for i in 24:
		_feuillage(i * 14, 17 + _hasard.randi_range(-3, 3), 11)
	for i in 20:
		_feuillage(i * 17, 4 + _hasard.randi_range(-2, 2), 13)

	for p in [[4, 66, 13], [2, 92, 12], [6, 118, 13], [316, 62, 13], [318, 90, 12], [314, 116, 13]]:
		_feuillage(p[0], p[1], p[2])
	_souche(22, 124)
	_tronc_couche(272, 134)
	_feuillage(8, 158, 18)
	_feuillage(34, 174, 14)
	_feuillage(310, 162, 18)
	_feuillage(284, 176, 13)
	for p in [[52, 62], [44, 136], [262, 58], [100, 150], [226, 152], [286, 104], [30, 98]]:
		_champignon(p[0], p[1], p[0] % 4 < 2)


func _feuillage(cx: int, cy: int, r: int) -> void:
	_disque(cx, cy + 2, r, r * 0.8, "6E9277")
	_disque(cx, cy, r, r * 0.8, "7FA383")
	_disque(cx - 1, cy - 2, r * 0.8, r * 0.6, "90B391")
	_disque(cx - r * 0.3, cy - r * 0.3, r * 0.4, r * 0.28, "A9C8A4")
	for i in r * 2:
		var a := _hasard.randf() * TAU
		var d := _hasard.randf() * r * 0.85
		_rect(int(cx + cos(a) * d), int(cy + sin(a) * d * 0.75), 2, 1, "7FA383" if i % 2 else "B5D1AE")


func _champignon(x: int, y: int, rouge: bool) -> void:
	_rect(x, y, 2, 3, "EDE6D6")
	_rect(x - 2, y - 2, 6, 2, "CE8176" if rouge else "BFA27C")
	_rect(x - 1, y - 3, 4, 1, "CE8176" if rouge else "BFA27C")
	_px(x - 1, y - 2, "F7EEE4")
	_px(x + 2, y - 3, "F7EEE4")


func _souche(x: int, y: int) -> void:
	_disque(x + 9, y + 13, 13, 3, "8FB08A")
	_rect(x, y + 4, 18, 9, "9C856C")
	_rect(x + 13, y + 4, 5, 9, "84705A")
	_rect(x - 2, y + 11, 4, 2, "9C856C")
	_rect(x + 16, y + 11, 5, 2, "84705A")
	_disque(x + 8.5, y + 4, 9, 3.5, "84705A")
	_disque(x + 8.5, y + 3.5, 8, 2.8, "D8C3A0")
	_disque(x + 8.5, y + 3.5, 4, 1.4, "BFA680")
	_disque(x + 8.5, y + 3.5, 2, 0.8, "D8C3A0")


func _tronc_couche(x: int, y: int) -> void:
	_rect(x + 1, y + 10, 34, 2, "8FB08A")
	_rect(x + 4, y, 30, 10, "9C856C")
	_rect(x + 4, y + 7, 30, 3, "84705A")
	for i in 5:
		_rect(x + 9 + i * 5, y + 2 + i % 3 * 2, 4, 1, "84705A")
	_disque(x + 4, y + 4.5, 3.5, 5, "84705A")
	_disque(x + 4, y + 4.5, 2.5, 4, "D8C3A0")
	for i in 12:
		_rect(x + 14 + i, y - 1, 1, 2 + _hasard.randi_range(0, 3), "90B391")


# --- Sanctuaire : des dalles autour du grand arbre sans lumière ---

func _sanctuaire() -> void:
	_nouvelle(33)
	for y in H:
		for x in L:
			var b := _bruit.get_noise_2d(x, y)
			var salle := pow((x - 160) / 134.0, 4) + pow((y - 98) / 62.0, 4)
			var chemin := absf(x - 160) / 36.0 if y > 98 else 9.0
			if minf(salle, chemin) + b * 0.25 < 1.0:
				# Dalles de 20 x 12, décalées une rangée sur deux.
				var rang := y / 12
				var dx := (x + rang % 2 * 10) % 20
				var num := (x + rang % 2 * 10) / 20 * 7 + rang * 13
				var c: String = ["DCD3E6", "E2DAEB", "D6CCE2", "DFD6E8"][num % 4]
				if dx == 0 or y % 12 == 0:
					c = "C1B5D1"
				elif dx == 1 or y % 12 == 1:
					c = "ECE6F3"
				_px(x, y, c)
			else:
				_px(x, y, "A99DBC" if b > 0.18 else ("BBB0CB" if b < -0.2 else "B2A6C4"))
	# Fissures.
	for depart in [[96, 72], [214, 88], [120, 128], [196, 136], [66, 100], [250, 108]]:
		var p := Vector2(depart[0], depart[1])
		for i in 9:
			var q := p + Vector2(_hasard.randf_range(-2, 5), _hasard.randf_range(-2, 3))
			_ligne(p, q, "A99CBD")
			p = q
	for i in 70:
		var x := _hasard.randi_range(0, L - 1)
		var y := _hasard.randi_range(44, H - 1)
		if _img.get_pixel(x, y).r < 0.74:
			_touffe(x, y, "9788AE" if i % 3 else "CBC1D9")

	# Le fond : la nuit du sanctuaire et le grand arbre.
	for y in 40:
		for x in L:
			_px(x, y, "8F84A8" if y < 14 + _bruit.get_noise_2d(x, 0) * 8.0 else "9E93B5")
	for i in 40:
		_px(_hasard.randi_range(0, L - 1), _hasard.randi_range(0, 30), "C9C0DA")
	_rect(0, 37, L, 1, "83779B")
	_rect(0, 38, L, 4, "C8BED6")
	_rect(0, 42, L, 1, "A99CBD")
	for x in range(0, L, 16):
		_rect(x, 38, 1, 4, "B2A6C4")
	_halo(160, 18, 46, "CFC3E2", 0.35)
	_grand_arbre()

	_colonne(16, 104, 26, true)
	_colonne(284, 100, 32, true)
	_colonne(40, 8, 33, false)
	_colonne(266, 8, 33, false)
	_bassin(290, 70)
	_bassin(30, 72)
	for p in [[40, 140], [46, 134], [276, 142], [282, 146], [58, 150]]:
		_rect(p[0], p[1], 5, 3, "CFC6DB")
		_rect(p[0], p[1] + 2, 5, 1, "9788AE")


func _grand_arbre() -> void:
	for i in 13:
		var demi := 13 - i / 2 if i < 9 else 9
		_rect(160 - demi, 41 - i, demi * 2, 1, "6F6179")
	_rect(151, 4, 18, 26, "6F6179")
	_rect(152, 4, 4, 36, "87798F")
	_rect(164, 6, 4, 34, "5C5068")
	for x in [158, 161]:
		_rect(x, 10, 1, 24, "5C5068")
	for b in [
		[[154, 14], [136, 8], [118, 11], [104, 5]], [[136, 8], [128, 1]], [[118, 11], [108, 17]],
		[[166, 14], [184, 7], [202, 11], [218, 4]], [[184, 7], [192, 0]], [[202, 11], [212, 17]],
		[[154, 20], [140, 20], [130, 25]], [[166, 20], [180, 21], [191, 26]],
		[[156, 6], [150, 0]], [[164, 6], [171, 0]],
	]:
		for i in b.size() - 1:
			_ligne(Vector2(b[i][0], b[i][1]), Vector2(b[i + 1][0], b[i + 1][1]), "6F6179", 3 if i == 0 else 2)
	_disque(160, 23, 4, 5, "5C5068")
	_disque(160, 23, 2, 3, "F3DF9C")
	# Les dernières feuilles de lumière.
	for p in [[104, 5], [130, 25], [218, 4], [191, 26], [140, 19], [109, 17], [213, 17]]:
		_halo(p[0], p[1], 4, "F8E7A6", 0.5)
		_rect(p[0], p[1], 2, 2, "FBF0BE")


func _colonne(x: int, y: int, h: int, brisee: bool) -> void:
	_rect(x - 1, y + h + 2, 20, 2, "9788AE")
	_rect(x, y, 14, h, "D8D0E2")
	_rect(x + 10, y, 4, h, "BDB2CC")
	for i in [3, 7]:
		_rect(x + i, y, 1, h, "C4BAD2")
	_rect(x - 2, y + h - 3, 18, 5, "CFC6DB")
	_rect(x - 2, y + h + 1, 18, 1, "A99CBD")
	if brisee:
		for i in 14:
			var creux: int = [4, 2, 1, 0, 2, 3, 5, 6, 4, 3, 5, 7, 8, 6][i]
			for dy in creux:
				_px(x + i, y + dy, "B2A6C4")
			_px(x + i, y + creux, "EEE9F4")
	else:
		_rect(x - 2, y - 3, 18, 4, "CFC6DB")
		_rect(x - 2, y, 18, 1, "A99CBD")


func _bassin(cx: int, cy: int) -> void:
	_disque(cx, cy, 14, 7, "A99CBD")
	_disque(cx, cy - 1, 14, 7, "D8D0E2")
	_disque(cx, cy - 1, 11, 5, "A58FD0")
	_disque(cx - 2, cy - 2, 7, 2.5, "BBA8E0")
	_rect(cx - 6, cy - 3, 4, 1, "E6DCF7")
	_rect(cx + 2, cy, 3, 1, "E6DCF7")


# --- Défi 1 : une vieille maison, les objets sur les étagères ---

func _souvenirs() -> void:
	_nouvelle(5)
	for y in H:
		for x in L:
			var c := "E9DCC4" if (x / 16) % 2 else "E4D6BC"
			if x % 16 == 0:
				c = "D6C5A6"
			if _bruit.get_noise_2d(x, y) > 0.28:
				c = "DDCDB0"
			_px(x, y, c)
	_rect(0, 168, L, 12, "C6A883")
	_rect(0, 168, L, 1, "A88A66")
	for x in range(0, L, 34):
		_rect(x, 169, 1, 11, "B0926D")
	_rect(0, 174, L, 1, "B89A74")

	# Fenêtre et rayon de lumière.
	for i in 70:
		for dx in 24:
			_teinter(12 + dx + i / 2, 66 + i, "FFF6D8", 0.45)
	_rect(7, 30, 32, 38, "9A7B5A")
	_rect(10, 33, 26, 32, "CFE2E3")
	_disque(30, 60, 9, 7, "A9C3A0")
	_disque(16, 63, 8, 6, "B8CFAD")
	_rect(10, 65, 26, 3, "9A7B5A")
	_rect(22, 33, 2, 32, "9A7B5A")
	_rect(10, 48, 26, 2, "9A7B5A")
	_ligne(Vector2(26, 35), Vector2(33, 45), "F4FAFA")
	_rect(4, 68, 38, 3, "B3926C")
	for i in 9:
		_rect(6 + i, 28, 1, 34 - i * 3, "D3A5A0" if i % 3 else "BE8C88")
		_rect(39 - i, 28, 1, 34 - i * 3, "D3A5A0" if i % 3 else "BE8C88")
	_rect(3, 26, 40, 2, "8A6C4E")

	# Portrait effacé, à droite.
	_rect(284, 34, 26, 32, "A8834F")
	_rect(286, 36, 22, 28, "D9BE84")
	_rect(288, 38, 18, 24, "EFE6D2")
	_disque(297, 47, 4.5, 5, "D9CDB5")
	_disque(297, 61, 8, 7, "D9CDB5")
	_rect(286, 62, 22, 2, "D9BE84")
	_rect(284, 64, 26, 2, "A8834F")

	# La grande étagère : les objets du jeu sont posés dessus.
	_rect(40, 88, 240, 80, "D9C19A")
	for x in range(44, 276, 12):
		_rect(x, 91, 1, 74, "CDB48B")
	for x in [40, 276]:
		_rect(x, 86, 4, 84, "9A7B5A")
		_rect(x + 3, 86, 1, 84, "836647")
	_rect(38, 85, 244, 4, "AB8A64")
	_rect(38, 88, 244, 1, "836647")
	for y in [117, 161]:
		_rect(40, y, 240, 4, "AB8A64")
		_rect(40, y, 240, 1, "C6A67E")
		_rect(40, y + 4, 240, 1, "836647")
		_rect(44, y + 5, 232, 2, "C4AA81")
	# Des livres et un pot entre les objets.
	for p in [[98, 117], [218, 117], [158, 161]]:
		for i in 5:
			var h: int = [14, 11, 15, 12, 10][i]
			_rect(p[0] - 2 + i * 3, p[1] - h, 3, h, ["C49A92", "A9B99A", "B9A7C4", "D2B982", "9FB4BC"][i])
			_rect(p[0] + i * 3, p[1] - h, 1, h, "A58C74")
			_rect(p[0] - 2 + i * 3, p[1] - h + 3, 2, 1, "EFE3C8")
	for p in [[102, 161], [222, 161], [161, 117]]:
		_disque(p[0], p[1] - 5, 5, 5, "B98D74")
		_rect(p[0] - 3, p[1] - 12, 6, 3, "B98D74")
		_rect(p[0] - 4, p[1] - 13, 8, 1, "9C735C")
		_rect(p[0] - 3, p[1] - 8, 2, 4, "D3AC95")
	# Toile d'araignée et lierre.
	for i in [0, 8, 16, 24]:
		_ligne(Vector2(0, 0), Vector2(26, i), "F7F2E8")
	for x in [9, 17, 24]:
		_ligne(Vector2(x, 0), Vector2(x - 2, x - 2), "F7F2E8")
	for i in 14:
		_rect(319 - i, 0, 1, 26 - i + _hasard.randi_range(-5, 5), "A9C08F" if i % 2 else "93AD74")
	_tonneau(14, 157)
	_caisse(293, 157)


# --- Défi 2 : la forêt au crépuscule ---

func _melodie() -> void:
	_nouvelle(9)
	var ciel := ["E6C7C4", "EDCFC3", "F3DAC5", "F6E3CB", "F4E8D3", "E9E8D2"]
	for y in H:
		for x in L:
			# Bandes de couleur tramées.
			var v := clampf(y / 22.0, 0.0, 4.99)
			var bande := int(v)
			if v - bande > 0.6 and (x + y) % 2 == 0:
				bande += 1
			_px(x, y, ciel[bande])
	# Le soleil est à l'écart des trois symboles : derrière l'un d'eux, on croirait
	# que ce symbole est allumé.
	_disque(268, 98, 22, 22, "FAEBC9")
	_disque(268, 98, 17, 17, "FDF3D8")
	# Trois rangées d'arbres, de plus en plus proches.
	for i in 18:
		_tronc_debout(6 + i * 18 + _hasard.randi_range(-4, 4), 4, 124, "D9C3BC", "D0B8B2")
	for i in 14:
		_disque(i * 25, 6, 18, 11 + i % 3 * 2, "C9C0AC")
	for i in [0, 1, 2, 3, 8, 9, 10, 11]:
		_tronc_debout(8 + i * 27 + _hasard.randi_range(-3, 3), 7, 130, "BCA69D", "AD968D")
	for i in 13:
		_disque(i * 28 - 6, 1, 20, 12 + i % 2 * 3, "AFB89A")
	# Le sol.
	for x in L:
		var haut := int(128 + sin(x * 0.035) * 4.0 + _bruit.get_noise_1d(x) * 5.0)
		for y in range(haut, H):
			var b := _bruit.get_noise_2d(x, y)
			_px(x, y, "AFC09A" if b > 0.2 else ("C4D0AC" if b < -0.2 else "B9C8A2"))
		_px(x, haut, "CFD8B5")
	for y in range(130, H):
		var demi := 8 + (y - 130) * 0.7
		for x in range(int(160 - demi), int(160 + demi)):
			if absf(x - 160) < demi - 2 or (x + y) % 2:
				_px(x, y, "DCCFAE" if _bruit.get_noise_2d(x, y) > 0.1 else "E4D9BC")
	# Rayons de lumière obliques.
	for rayon in [[60, 16], [128, 22], [196, 14], [252, 20]]:
		for y in range(0, 150):
			for dx in rayon[1]:
				_teinter(rayon[0] + dx - y / 3, y, "FFF4D6", 0.28 * (1.0 - y / 170.0))
	# Premier plan.
	for x in [2, 296]:
		_tronc_debout(x, 22, 158, "937F78", "7F6C66")
		_rect(x - 4, 154, 30, 5, "937F78")
	for p in [[6, 2, 30], [40, -4, 22], [312, 2, 30], [278, -4, 22]]:
		_feuillage(p[0], p[1], p[2])
	for p in [[10, 172, 17], [40, 180, 13], [312, 172, 17], [280, 180, 13]]:
		_feuillage(p[0], p[1], p[2])
	for i in 60:
		_touffe(_hasard.randi_range(0, L), _hasard.randi_range(138, H), "98AD84" if i % 3 else "D3DDBB")
	for p in [[62, 150], [70, 154], [250, 150], [114, 168], [212, 166]]:
		_champignon(p[0], p[1], p[0] % 4 < 2)


func _tronc_debout(x: int, l: int, bas: int, c: String, ombre: String) -> void:
	_rect(x, 0, l, bas, c)
	_rect(x + l - maxi(l / 3, 1), 0, maxi(l / 3, 1), bas, ombre)
	for i in bas / 14:
		_rect(x + 1 + _hasard.randi_range(0, maxi(l - 4, 0)), i * 14 + _hasard.randi_range(0, 9), 1, 4, ombre)


# --- Défi 3 : la salle de la porte ---

func _verite() -> void:
	_nouvelle(3)
	# Mur de pierres.
	for y in H:
		for x in L:
			var rang := y / 10
			var dx := (x + rang % 2 * 11) % 22
			var num := (x + rang % 2 * 11) / 22 * 5 + rang * 11
			var c: String = ["D3C8DF", "CDC1DA", "D8CEE3", "D0C5DD"][num % 4]
			if dx == 0 or y % 10 == 0:
				c = "B9ACCB"
			elif dx == 1 or y % 10 == 1:
				c = "E0D8E9"
			_px(x, y, c)
	# Sol : des dalles en perspective vers la porte.
	for y in range(96, H):
		for x in L:
			_px(x, y, "E2DAEB" if _bruit.get_noise_2d(x, y) < 0.15 else "DBD1E6")
	for y in [96, 102, 111, 124, 142, 166]:
		_rect(0, y, L, 1, "C1B5D1")
	for i in range(-12, 13):
		_ligne(Vector2(160 + i * 14, 97), Vector2(160 + i * 42, 179), "C9BED8")
	_rect(0, 94, L, 2, "A394B8")
	_rect(0, 93, L, 1, "C6BAD5")

	# L'arche de la porte (la porte elle-même est dessinée par le minijeu).
	_halo(160, 64, 44, "F6EBD8", 0.35)
	_rect(134, 38, 52, 56, "B4A7C7")
	_rect(136, 40, 48, 54, "C9BED9")
	for y in range(40, 92, 9):
		_rect(134, y, 11, 1, "9C8DB4")
		_rect(175, y, 11, 1, "9C8DB4")
	_rect(130, 34, 60, 6, "BDB1CE")
	_rect(130, 34, 60, 1, "E6DFEE")
	_rect(130, 39, 60, 1, "9C8DB4")
	_rect(130, 90, 60, 4, "CFC5DC")
	_rect(124, 94, 72, 4, "D9D0E4")
	_rect(124, 97, 72, 1, "A394B8")

	# Torches (les flammes sont animées par le jeu).
	for x in [108, 212]:
		_halo(x, 48, 26, "FFE9BC", 0.4)
		_rect(x - 1, 54, 3, 13, "8E7660")
		_rect(x + 1, 54, 1, 13, "735E4B")
		_rect(x - 3, 52, 7, 3, "7C7486")
		_rect(x - 2, 62, 5, 2, "7C7486")

	for x in [10, 60, 246, 296]:
		_rect(x, 0, 14, 92, "DAD1E5")
		_rect(x + 10, 0, 4, 92, "BEB2CF")
		for i in [3, 7]:
			_rect(x + i, 0, 1, 92, "C8BDD7")
		_rect(x - 2, 88, 18, 8, "D3C9DF")
		_rect(x - 2, 95, 18, 1, "A394B8")
		_rect(x - 2, 88, 18, 1, "EBE5F1")
	for i in 24:
		_rect(10 + i % 14, 0, 1, _hasard.randi_range(10, 46), "A9BFA0" if i % 2 else "93AD8C")
		_rect(296 + i % 14, 20, 1, _hasard.randi_range(6, 40), "A9BFA0" if i % 2 else "93AD8C")
	for p in [[14, 166], [30, 172], [292, 168], [304, 174], [280, 175]]:
		_rect(p[0], p[1], 7, 4, "CFC6DB")
		_rect(p[0], p[1] + 3, 7, 1, "A394B8")
