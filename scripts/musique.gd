extends Node
## Musique de fond (autoload « Musique »).
##
## Transition annonce chaque changement de scène avec pour_scene() : si le morceau
## change, l'ancien baisse puis le nouveau monte ; s'il est le même, il continue
## sans recommencer. Pour changer une musique, modifiez la table MORCEAUX.

const DOSSIER := "res://assets/musiques/"
const VILLAGE := DOSSIER + "Main - Carte - Village.ogg"
const FORET := DOSSIER + "Forêt.ogg"
const SANCTUAIRE := DOSSIER + "Sanctuaire.ogg"
const FIN := DOSSIER + "Fin.ogg"
const BOSS := DOSSIER + "combat boss.ogg"
## Petit air joué quand un défi est réussi.
const FANFARE := DOSSIER + "Level complete.ogg"

## Volumes, de 0 (silence) à 1 (volume du fichier).
const NORMAL := 0.5
const DISCRET := 0.2  # pendant un minijeu
const SILENCE := 0.0
const DUREE_FONDU := 0.5

## Scène -> [morceau, volume].
const MORCEAUX := {
	"res://scenes/accueil.tscn": [VILLAGE, NORMAL],
	"res://scenes/carte.tscn": [VILLAGE, NORMAL],
	"res://scenes/lieu_1_village.tscn": [VILLAGE, NORMAL],
	"res://scenes/lieu_2_foret.tscn": [FORET, NORMAL],
	"res://scenes/lieu_3_sanctuaire.tscn": [SANCTUAIRE, NORMAL],
	"res://scenes/conclusion.tscn": [FIN, NORMAL],
	"res://scenes/combat_boss.tscn": [BOSS, NORMAL],
	"res://scenes/minijeux/minijeu_souvenirs.tscn": [VILLAGE, DISCRET],
	# Silence : dans Echoes of Nature, il faut pouvoir écouter les notes.
	"res://scenes/minijeux/minijeu_melodie.tscn": [FORET, SILENCE],
	"res://scenes/minijeux/minijeu_verite.tscn": [SANCTUAIRE, DISCRET],
}

var _lecteur: AudioStreamPlayer
var _lecteur_fanfare: AudioStreamPlayer
var _fondu: Tween
var _morceau := ""          # morceau chargé dans le lecteur
var _morceau_voulu := ""    # morceau demandé par la scène
var _volume_voulu := SILENCE


func _ready() -> void:
	_lecteur = AudioStreamPlayer.new()
	_lecteur.volume_linear = 0.0
	add_child(_lecteur)
	_lecteur_fanfare = AudioStreamPlayer.new()
	_lecteur_fanfare.stream = load(FANFARE)
	_lecteur_fanfare.volume_linear = NORMAL
	_lecteur_fanfare.finished.connect(_appliquer)
	add_child(_lecteur_fanfare)
	# Première scène du jeu (ou scène lancée seule avec F6).
	while get_tree().current_scene == null:
		await get_tree().process_frame
	if _morceau_voulu == "":
		pour_scene(get_tree().current_scene.scene_file_path)


## Met la musique de cette scène. Une scène absente de la table ne change rien.
func pour_scene(chemin: String) -> void:
	if not MORCEAUX.has(chemin):
		return
	_morceau_voulu = MORCEAUX[chemin][0]
	_volume_voulu = MORCEAUX[chemin][1]
	_appliquer()


## Joue l'air de réussite. La musique se tait, puis revient quand il est fini.
func fanfare() -> void:
	_lecteur_fanfare.play()
	_appliquer()


func fanfare_en_cours() -> bool:
	return _lecteur_fanfare.playing


func lecteur() -> AudioStreamPlayer:
	return _lecteur


func morceau() -> String:
	return _morceau


func volume() -> float:
	return _lecteur.volume_linear


## Fond vers le morceau et le volume voulus.
func _appliquer() -> void:
	if _fondu:
		_fondu.kill()
	_fondu = create_tween()
	if fanfare_en_cours():
		_fondu.tween_property(_lecteur, "volume_linear", 0.0, 0.2)
		return
	if _morceau != _morceau_voulu:
		if _lecteur.playing and volume() > 0.0:
			_fondu.tween_property(_lecteur, "volume_linear", 0.0, DUREE_FONDU)
		_fondu.tween_callback(_changer_morceau)
	_fondu.tween_property(_lecteur, "volume_linear", _volume_voulu, DUREE_FONDU)


func _changer_morceau() -> void:
	_morceau = _morceau_voulu
	var flux: AudioStreamOggVorbis = load(_morceau)
	flux.loop = true
	_lecteur.stream = flux
	_lecteur.volume_linear = 0.0
	_lecteur.play()
