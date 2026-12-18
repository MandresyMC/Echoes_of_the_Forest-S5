extends SceneTree
## Tests du générateur de notes.
##   godot --headless --path . --script tests/test_son.gd

var _echecs := 0


func _init() -> void:
	var note := Son.note(784.0)
	verifier(note is AudioStreamWAV, "une note est un AudioStreamWAV")
	verifier(absf(note.get_length() - 0.5) < 0.01, "dure une demi-seconde")
	verifier(note.mix_rate == Son.FREQUENCE_ECHANTILLONNAGE, "22050 échantillons par seconde")

	var donnees := note.data
	var nombre := donnees.size() / 2
	var maximum := 0
	for i in nombre:
		maximum = maxi(maximum, absi(donnees.decode_s16(i * 2)))
	verifier(maximum > 8000, "la note n'est pas muette (max %d)" % maximum)
	verifier(maximum < 32767, "pas de saturation")
	verifier(absi(donnees.decode_s16(0)) < 500, "démarre près de zéro (pas de clic)")
	verifier(absi(donnees.decode_s16((nombre - 1) * 2)) < 500, "finit près de zéro (pas de clic)")

	verifier(Son.note(784.0) == note, "même note = même son (cache)")
	verifier(Son.note(523.0) != note, "autre fréquence = autre son")

	# Bruitages du combat : audibles, sans saturation ni clic.
	for reglage in [[220.0, 60.0, 0.18, 0.35], [300.0, 90.0, 0.5, 0.85], [80.0, 900.0, 1.2, 0.15]]:
		var bruit := Son.bruitage(reglage[0], reglage[1], reglage[2], reglage[3])
		verifier(absf(bruit.get_length() - reglage[2]) < 0.01, "durée du bruitage")
		var fort := 0
		for i in bruit.data.size() / 2:
			fort = maxi(fort, absi(bruit.data.decode_s16(i * 2)))
		verifier(fort > 4000 and fort < 32767, "volume du bruitage (max %d)" % fort)
		verifier(absi(bruit.data.decode_s16(0)) < 500, "bruitage : démarre sans clic")
		verifier(absi(bruit.data.decode_s16(bruit.data.size() - 2)) < 500, "bruitage : finit sans clic")
	verifier(Son.bruitage(220.0, 60.0, 0.18, 0.35) == Son.bruitage(220.0, 60.0, 0.18, 0.35), "cache")

	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	quit(1 if _echecs else 0)


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
