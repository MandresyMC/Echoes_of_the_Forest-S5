class_name Sprites
## Registre des dessins du jeu : un identifiant (sprite_id) -> son dessin.
##
## Chaque dessin vit dans un script de scripts/sprites/ qui déclare :
##   const PALETTE := { lettre: Color }
##   const ANIMATIONS := { "repos": [grille, ...], ... }
## Pour ajouter un dessin : créer le script, puis l'ajouter à DESSINS ci-dessous.
## Les petits objets sont regroupés dans scripts/sprites/objets.gd (dictionnaire OBJETS),
## les lieux de la carte dans scripts/sprites/lieux.gd (dictionnaire LIEUX),
## l'interface dans scripts/sprites/interface.gd (dictionnaire INTERFACE),
## les attaques du boss dans scripts/sprites/combat.gd (dictionnaire COMBAT).

const DESSINS := {
	"elior": preload("res://scripts/sprites/elior.gd"),
	"mira": preload("res://scripts/sprites/mira.gd"),
	"orven": preload("res://scripts/sprites/orven.gd"),
	"nox": preload("res://scripts/sprites/nox.gd"),
}

const TEXTURES_EXTERNES := {
	"bens": preload("res://assets/image/bens.png"),
	"gardien": preload("res://assets/image/gardien.png"),
	"elior": preload("res://assets/image/elior.png"),
	"mira": preload("res://assets/image/mira.png"),
	"orven": preload("res://assets/image/oven.png"),
	"nox": preload("res://assets/image/nox.png"),
	"cle": preload("res://assets/image/clef ancien.png"),
	"cloche": preload("res://assets/image/cloche.png"),
	"medaillon": preload("res://assets/image/medaillon rouge.png"),
	"pierre": preload("res://assets/image/pierre.png"),
	"feuille": preload("res://assets/image/symbole feuille.png"),
	"lune": preload("res://assets/image/symbole lune.png"),
	"soleil": preload("res://assets/image/symbole soleil.png"),
	"larme": preload("res://assets/image/symbole goutte.png"),
}


static func est_externe(id: String) -> bool:
	return TEXTURES_EXTERNES.has(id)


static func est_personnage_externe(id: String) -> bool:
	return id in ["elior", "mira", "orven", "nox", "bens", "gardien"]

const OBJETS := preload("res://scripts/sprites/objets.gd").OBJETS
const LIEUX := preload("res://scripts/sprites/lieux.gd").LIEUX
const INTERFACE := preload("res://scripts/sprites/interface.gd").INTERFACE
const COMBAT := preload("res://scripts/sprites/combat.gd").COMBAT

# Les textures sont fabriquées une seule fois, puis gardées ici.
static var _cache_textures := {}
static var _cache_frames := {}
static var _cache_gris := {}


## { "palette": ..., "animations": ... } ou {} si l'identifiant est inconnu.
static func donnees(id: String) -> Dictionary:
	if DESSINS.has(id):
		var script: GDScript = DESSINS[id]
		var constantes := script.get_script_constant_map()
		return {"palette": constantes["PALETTE"], "animations": constantes["ANIMATIONS"]}
	if OBJETS.has(id):
		return OBJETS[id]
	if LIEUX.has(id):
		return LIEUX[id]
	if INTERFACE.has(id):
		return INTERFACE[id]
	if COMBAT.has(id):
		return COMBAT[id]
	return {}


## Tous les identifiants connus (personnages puis objets).
static func ids() -> Array:
	return DESSINS.keys() + TEXTURES_EXTERNES.keys() + OBJETS.keys() + LIEUX.keys() + INTERFACE.keys() + COMBAT.keys()


## Première image de la première animation, ou null si inconnu.
static func texture(id: String) -> Texture2D:
	if _cache_textures.has(id):
		return _cache_textures[id]
	if TEXTURES_EXTERNES.has(id):
		var texture_externe: Texture2D = TEXTURES_EXTERNES[id]
		_cache_textures[id] = texture_externe
		return texture_externe
	var d := donnees(id)
	if d.is_empty():
		return null
	var premiere: Array = d["animations"].values()[0]
	var tex := PixelArt.vers_texture(PackedStringArray(premiere[0]), d["palette"])
	_cache_textures[id] = tex
	return tex


## La même image que texture(id), en niveaux de gris, ou null si inconnu.
static func texture_grise(id: String) -> Texture2D:
	if _cache_gris.has(id):
		return _cache_gris[id]
	var couleur := texture(id)
	if couleur == null:
		return null
	if TEXTURES_EXTERNES.has(id):
		var tex_externe := ImageTexture.create_from_image(PixelArt.en_gris(couleur.get_image()))
		_cache_gris[id] = tex_externe
		return tex_externe
	var tex_generee := ImageTexture.create_from_image(PixelArt.en_gris(couleur.get_image()))
	_cache_gris[id] = tex_generee
	return tex_generee


## Toutes les animations du dessin, ou null si inconnu.
static func frames(id: String) -> SpriteFrames:
	if _cache_frames.has(id):
		return _cache_frames[id]
	if TEXTURES_EXTERNES.has(id):
		var dessin_statique := SpriteFrames.new()
		dessin_statique.add_animation("repos")
		dessin_statique.set_animation_loop("repos", false)
		dessin_statique.add_frame("repos", TEXTURES_EXTERNES[id])
		dessin_statique.add_animation("marche")
		dessin_statique.set_animation_loop("marche", true)
		dessin_statique.set_animation_speed("marche", 8.0)
		dessin_statique.add_frame("marche", TEXTURES_EXTERNES[id])
		_cache_frames[id] = dessin_statique
		return dessin_statique
	var d := donnees(id)
	if d.is_empty():
		return null
	var f := PixelArt.vers_frames(d["animations"], d["palette"])
	_cache_frames[id] = f
	return f
