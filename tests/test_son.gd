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

	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	quit(1 if _echecs else 0)


func verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
