extends Node

class MinijeuTest:
	extends Minijeu

	func retour() -> void:
		pass


var _echecs := 0


func _ready() -> void:
	GameState.reinitialiser()
	var melodie := _ajouter_minijeu("melodie")
	await _envoyer_touche(KEY_P)
	_verifier(not GameState.minijeu_tente("melodie"), "P seul ne termine pas le minijeu")
	await _envoyer_touche(KEY_Q, true)
	_verifier(not GameState.minijeu_tente("melodie"), "Ctrl+Q ne termine pas le minijeu")
	await _envoyer_touche(KEY_P, true)
	_verifier(GameState.minijeu_reussi("melodie"), "Ctrl+P termine le minijeu")
	_verifier(GameState.minijeux["melodie"]["score"] == 3, "le raccourci donne le score maximal")
	_verifier(GameState.fragment_2, "le raccourci accorde le fragment du minijeu")
	await get_tree().create_timer(2.3).timeout
	melodie.queue_free()
	await get_tree().process_frame

	GameState.reinitialiser()
	var verite := _ajouter_minijeu("verite")
	await _envoyer_touche(KEY_P, false, true)
	_verifier(GameState.minijeu_reussi("verite"), "Cmd+P termine le minijeu")
	await get_tree().create_timer(2.3).timeout
	verite.queue_free()
	await get_tree().process_frame
	while Musique.fanfare_en_cours():
		await get_tree().process_frame
	print("ÉCHECS : %d" % _echecs if _echecs else "OK")
	get_tree().quit(1 if _echecs else 0)


func _ajouter_minijeu(nom: String) -> MinijeuTest:
	GameState.minijeu_en_cours = nom
	var minijeu := MinijeuTest.new()
	add_child(minijeu)
	return minijeu


func _envoyer_touche(code: Key, ctrl := false, meta := false) -> void:
	var evenement := InputEventKey.new()
	evenement.keycode = code
	evenement.pressed = true
	evenement.ctrl_pressed = ctrl
	evenement.meta_pressed = meta
	Input.parse_input_event(evenement)
	await get_tree().process_frame


func _verifier(condition: bool, nom: String) -> void:
	if not condition:
		_echecs += 1
		printerr("ÉCHEC : " + nom)
