# Sons du minijeu « Echoes of Nature » — design (court)

## Intention
Le document de projet dit que le joueur doit « écouter une séquence de sons, mémoriser leur ordre, la reproduire ». Le minijeu actuel n'est que visuel : on ajoute une note par symbole.

## Décisions (validées par l'utilisateur)
- Sons **fabriqués par code** : pas de fichier audio.
- Manches 1 et 2 : **son + lumière** ; manche 3 : **son seul** pendant la démonstration.

## Approches considérées
- **A. Sons générés par code (retenue)** : aucun fichier ni licence, même esprit que les sprites ; son simple.
- B. Fichiers gratuits (freesound) : plus réaliste, mais recherche, licence et téléchargement.
- C. Enregistrements de l'équipe : original, mais long.

## Comportement
- Notes : Lune = sol5 (784 Hz, aigüe), Feuille = mi5 (659 Hz), Pierre = do5 (523 Hz, grave) : un accord majeur, agréable dans n'importe quel ordre.
- Timbre « clochette » : sinus + harmonique douce, attaque courte, extinction progressive (~0,5 s).
- Le son est joué dans `_allumer(indice, true)` : démonstration et clics du joueur.
- Manche 3 : pendant la démonstration, aucun symbole ne s'allume, message « Écoute… ». Les clics du joueur s'allument et sonnent toujours (retour immédiat). Après une erreur en manche 3, la séquence est rejouée en son seul.
- Titre affiché : « ECHOES OF NATURE » (au lieu de « THE FOREST'S MELODY »), comme dans le document.

## Code
- `scripts/son.gd` (`class_name Son`) : `static func note(frequence: float, duree := 0.5) -> AudioStreamWAV` (16 bits, mono, 22050 Hz), mis en cache.
- `minijeu_melodie.gd` : 5ᵉ élément des `SYMBOLES` = fréquence ; un `AudioStreamPlayer` par symbole (deux notes rapprochées ne se coupent pas) ; constante `MANCHES_SON_SEUL := [2]`.
- Tests : la note a la bonne durée, n'est pas silencieuse, commence et finit près de zéro (pas de « clic ») ; en manche 3 la démonstration n'allume rien mais joue les sons.

## Non-objectifs
Musique de fond, sons des autres minijeux et des lieux.
