class_name Son
## Fabrique des sons par code, sans fichier audio.
##
## Un son est une suite de nombres : la position de la membrane du haut-parleur,
## 22050 fois par seconde. Une note pure est une onde sinusoïdale :
##   valeur(t) = sin(2π × fréquence × t)
## On y ajoute une harmonique (le double de la fréquence, plus faible) pour un son
## de clochette, et une « enveloppe » qui fait monter puis s'éteindre le volume.
##
##   var lecteur := AudioStreamPlayer.new()
##   lecteur.stream = Son.note(784.0)   # un sol aigu
##   lecteur.play()

const FREQUENCE_ECHANTILLONNAGE := 22050
## Volume maximal (1.0 = le plus fort possible, sans saturer).
const VOLUME := 0.6

static var _cache := {}


## Une note de clochette : attaque rapide, puis extinction progressive.
static func note(frequence: float, duree := 0.5) -> AudioStreamWAV:
	var cle := "%.2f_%.3f" % [frequence, duree]
	if _cache.has(cle):
		return _cache[cle]

	var nombre := int(duree * FREQUENCE_ECHANTILLONNAGE)
	var donnees := PackedByteArray()
	donnees.resize(nombre * 2)  # 16 bits = 2 octets par échantillon
	for i in nombre:
		var t := float(i) / FREQUENCE_ECHANTILLONNAGE
		var onde := sin(TAU * frequence * t) + 0.3 * sin(TAU * 2.0 * frequence * t)
		donnees.encode_s16(i * 2, int(onde / 1.3 * _enveloppe(t, duree) * VOLUME * 32767.0))

	var son := AudioStreamWAV.new()
	son.format = AudioStreamWAV.FORMAT_16_BITS
	son.mix_rate = FREQUENCE_ECHANTILLONNAGE
	son.stereo = false
	son.data = donnees
	_cache[cle] = son
	return son


## Un bruitage : un son qui glisse d'une fréquence à une autre, mélangé à du souffle.
## Grave et court = un coup ; très soufflé = une flamme ; montant = une magie.
##   souffle : 0.0 = note pure, 1.0 = uniquement du souffle
static func bruitage(depart: float, arrivee: float, duree: float, souffle: float) -> AudioStreamWAV:
	var cle := "b_%.1f_%.1f_%.2f_%.2f" % [depart, arrivee, duree, souffle]
	if _cache.has(cle):
		return _cache[cle]
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 1  # toujours le même souffle d'une partie à l'autre
	var nombre := int(duree * FREQUENCE_ECHANTILLONNAGE)
	var donnees := PackedByteArray()
	donnees.resize(nombre * 2)
	var phase := 0.0
	var bruit := 0.0
	for i in nombre:
		var avance := float(i) / nombre
		phase += TAU * lerpf(depart, arrivee, avance) / FREQUENCE_ECHANTILLONNAGE
		# Moyenne avec la valeur d'avant : un souffle doux plutôt qu'un grésillement.
		bruit = lerpf(bruit, hasard.randf_range(-1.0, 1.0), 0.3)
		var onde := lerpf(sin(phase), bruit, souffle)
		var volume := minf(avance / 0.05, 1.0) * (1.0 - avance)
		donnees.encode_s16(i * 2, int(onde * volume * VOLUME * 32767.0))
	var son := AudioStreamWAV.new()
	son.format = AudioStreamWAV.FORMAT_16_BITS
	son.mix_rate = FREQUENCE_ECHANTILLONNAGE
	son.stereo = false
	son.data = donnees
	_cache[cle] = son
	return son


## Volume entre 0 et 1 au temps t : monte en 10 ms, décroît, et finit à 0
## (une coupure brusque s'entendrait comme un « clic »).
static func _enveloppe(t: float, duree: float) -> float:
	var attaque := minf(t / 0.01, 1.0)
	var extinction := exp(-t * 6.0)
	var fin := clampf((duree - t) / 0.03, 0.0, 1.0)
	return attaque * extinction * fin
