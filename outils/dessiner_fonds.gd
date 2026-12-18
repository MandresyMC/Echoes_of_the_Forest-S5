extends SceneTree
## Dessine les images de fond du jeu et les enregistre dans assets/fonds/.
##   godot --headless --path . --script outils/dessiner_fonds.gd
##
## Une image fait 320 x 180 pixels, affichée x4 (1280 x 720).
## Attention : relancer cet outil remplace les PNG, donc aussi vos retouches.

const L := 320
const H := 180

var _img: Image
var _hasard := RandomNumberGenerator.new()
var _bruit := FastNoiseLite.new()


func _initialize() -> void:
	_village()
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
	_img.save_png("res://assets/fonds/village.png")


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
