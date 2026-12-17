# Sprites pixel art générés par code — design

## Intention
Remplacer les dessins géométriques (`_draw()`) du joueur, des PNJ et des objets par les assets pixel art de l'équipe (Elior, Mira, Orven, Nox + 10 objets), recréés dans Godot. Les fichiers source n'existent pas : on redessine les assets sous forme de grilles de caractères, ce qui permet aussi d'animer les personnages. Travail fait étape par étape, chaque étape expliquée.

## Objectifs
- Les 4 personnages et les 10 objets affichés en pixel art net (×3, filtre Nearest).
- Elior animé : « repos » (1 image) et « marche » (3 images), miroir gauche/droite via `flip_h`.
- PNJ qui « respirent » (léger mouvement vertical par code).
- Choix du dessin depuis l'Inspecteur (`sprite_id`).

## Non-objectifs (pour l'instant)
- Marche 4 directions, animations de repos détaillées (options 2 et 3, faisables plus tard en ajoutant des grilles).
- Décors / fonds des lieux.
- Sons du minijeu « Echoes of Nature » et choix final « décider du destin de la forêt » (écarts avec le document de projet, étapes ultérieures).

## Anti-objectifs
- Pixels flous (filtrage linéaire).
- Casser la logique existante : dialogues, drapeaux, zones d'interaction, cercle « examiné », invite « E ».

## Approches considérées
- A. Découper la capture d'écran : rapide mais contours sales (damier, flou de capture).
- **B. Grilles de pixels en code (retenue)** : pédagogique, net, modifiable, animable ; reproduction à l'œil.
- C. Redessiner dans Piskel : méthode « pro » mais tout le dessin à la charge de l'utilisateur.
B retenue par l'utilisateur, pour comprendre la recréation et pouvoir animer.

## Décisions
- `scripts/pixel_art.gd` (`class_name PixelArt`) : grille (Array de String) + palette (lettre → Color) → `ImageTexture`, généré au lancement ; `.` = transparent. Aide pour construire un `SpriteFrames`.
- Dessins dans `scripts/sprites/` : `elior.gd`, `mira.gd`, `orven.gd`, `nox.gd`, `objets.gd` (un fichier = un propriétaire).
- Personnages ≈ 16×24 px, objets ≈ 12×12 px, échelle ×3.
- Réglage projet `rendering/textures/canvas_textures/default_texture_filter = Nearest`.
- Joueur : `AnimatedSprite2D` ; PNJ et objets : `sprite_id` exporté ; borne « Défi » garde sa forme.
- Option `oreilles` de `pnj.gd` supprimée (le sprite de Nox les inclut).

## Étapes (chacune testable F5 + commit)
1. Convertisseur + filtre Nearest
2. Elior + marche
3. PNJ
4. Objets
5. Sprites dans les minijeux (`BoutonForme` accepte un `sprite_id`) — ajouté après lecture du document de projet

## Laissé au constructeur
Dessin exact des grilles et palettes (fidèle à l'œil aux assets), position du nom au-dessus des sprites.
