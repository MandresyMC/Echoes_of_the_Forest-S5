class_name Sprites
## Registre des dessins du jeu : un identifiant (sprite_id) -> son dessin.
##
## Chaque dessin vit dans un script de scripts/sprites/ qui déclare :
##   const PALETTE := { lettre: Color }
##   const ANIMATIONS := { "repos": [grille, ...], ... }
## Pour ajouter un dessin : créer le script, puis l'ajouter à DESSINS ci-dessous.
## Les petits objets sont regroupés dans scripts/sprites/objets.gd (dictionnaire OBJETS).

const DESSINS := {
	"elior": preload("res://scripts/sprites/elior.gd"),
	"mira": preload("res://scripts/sprites/mira.gd"),
	"orven": preload("res://scripts/sprites/orven.gd"),
	"nox": preload("res://scripts/sprites/nox.gd"),
}

const OBJETS := preload("res://scripts/sprites/objets.gd").OBJETS

# Les textures sont fabriquées une seule fois, puis gardées ici.
static var _cache_textures := {}
static var _cache_frames := {}


## { "palette": ..., "animations": ... } ou {} si l'identifiant est inconnu.
static func donnees(id: String) -> Dictionary:
	if DESSINS.has(id):
		var script: GDScript = DESSINS[id]
		var constantes := script.get_script_constant_map()
		return {"palette": constantes["PALETTE"], "animations": constantes["ANIMATIONS"]}
	if OBJETS.has(id):
		return OBJETS[id]
	return {}


## Tous les identifiants connus (personnages puis objets).
static func ids() -> Array:
	return DESSINS.keys() + OBJETS.keys()


## Première image de la première animation, ou null si inconnu.
static func texture(id: String) -> ImageTexture:
	if _cache_textures.has(id):
		return _cache_textures[id]
	var d := donnees(id)
	if d.is_empty():
		return null
	var premiere: Array = d["animations"].values()[0]
	var tex := PixelArt.vers_texture(PackedStringArray(premiere[0]), d["palette"])
	_cache_textures[id] = tex
	return tex


## Toutes les animations du dessin, ou null si inconnu.
static func frames(id: String) -> SpriteFrames:
	if _cache_frames.has(id):
		return _cache_frames[id]
	var d := donnees(id)
	if d.is_empty():
		return null
	var f := PixelArt.vers_frames(d["animations"], d["palette"])
	_cache_frames[id] = f
	return f
