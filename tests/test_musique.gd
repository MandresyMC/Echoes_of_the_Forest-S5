extends Node
## Tests de la musique : bon morceau par scène, boucle, silence, fanfare.
##   godot --headless --path . res://tests/test_musique.tscn

const M := "res://assets/musiques/"
const VILLAGE := M + "Main - Carte - Village.ogg"
const DUREES := {
	VILLAGE: 120.0, M + "Forêt.ogg": 114.4, M + "Sanctuaire.ogg": 104.1, M + "Fin.ogg": 110.5,
}

var _echecs := 0


func _ready() -> void:
	# Chaque morceau se charge en entier (conversion WAV -> OGG).
	for chemin in DUREES:
		var flux: AudioStream = load(chemin)
		verifier(flux != null and absf(flux.get_length() - DUREES[chemin]) < 0.5, "durée de " + chemin)
	verifier(load(Musique.FANFARE) != null, "fanfare")

	# Toutes les scènes déclarées existent, et toutes les scènes du jeu sont déclarées.
	for scene in Musique.MORCEAUX:
		verifier(ResourceLoader.exists(scene), "scène " + scene)
	for dossier in ["res://scenes/", "res://scenes/minijeux/"]:
		for fichier in DirAccess.get_files_at(dossier):
			if fichier.trim_suffix(".tscn") in ["borne", "joueur", "pnj", "sortie"]:
				continue
			verifier(Musique.MORCEAUX.has(dossier + fichier), "musique pour " + fichier)

	await aller("res://scenes/accueil.tscn", VILLAGE)
	verifier(Musique.volume() > 0.4, "volume normal")
	verifier(Musique.lecteur().stream.loop, "en boucle")
	var avant: float = Musique.lecteur().get_playback_position()
	await aller("res://scenes/carte.tscn", VILLAGE)
	await aller("res://scenes/lieu_1_village.tscn", VILLAGE)
	verifier(Musique.lecteur().get_playback_position() > avant, "continue sans recommencer")

	await aller("res://scenes/minijeux/minijeu_souvenirs.tscn", VILLAGE)
	verifier(Musique.volume() > 0.0 and Musique.volume() < 0.3, "plus bas pendant un minijeu")

	await aller("res://scenes/combat_boss.tscn", M + "combat boss.ogg")
	verifier(Musique.volume() > 0.4, "volume normal pendant le combat")

	await aller("res://scenes/lieu_2_foret.tscn", M + "Forêt.ogg")
	Musique.pour_scene("res://scenes/minijeux/minijeu_melodie.tscn")
	await attendre(1.5)
	verifier(Musique.volume() == 0.0, "silence pendant Echoes of Nature")
	await aller("res://scenes/lieu_2_foret.tscn", M + "Forêt.ogg")
	verifier(Musique.volume() > 0.4, "la musique revient")

	# Fanfare : la musique se tait, puis revient toute seule.
	Musique.fanfare()
	await attendre(0.6)
	verifier(Musique.fanfare_en_cours() and Musique.volume() == 0.0, "la fanfare joue seule")
	Musique.pour_scene("res://scenes/lieu_3_sanctuaire.tscn")
	await attendre(0.6)
	verifier(Musique.volume() == 0.0, "changer de scène ne couvre pas la fanfare")
	await attendre(4.5)
	verifier(not Musique.fanfare_en_cours() and Musique.volume() > 0.4, "la musique revient après")
	verifier(Musique.morceau() == M + "Sanctuaire.ogg", "avec le bon morceau")

	# Changements rapides : le dernier demandé gagne.
	Musique.pour_scene("res://scenes/carte.tscn")
	Musique.pour_scene("res://scenes/conclusion.tscn")
	await attendre(1.5)
	verifier(Musique.morceau() == M + "Fin.ogg" and Musique.volume() > 0.4, "le dernier demandé gagne")

	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	get_tree().quit(1 if _echecs else 0)


func aller(scene: String, attendu: String) -> void:
	Musique.pour_scene(scene)
	await attendre(1.5)
	verifier(Musique.morceau() == attendu and Musique.lecteur().playing, "%s -> %s" % [scene, attendu])


func attendre(secondes: float) -> void:
	await get_tree().create_timer(secondes).timeout


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
