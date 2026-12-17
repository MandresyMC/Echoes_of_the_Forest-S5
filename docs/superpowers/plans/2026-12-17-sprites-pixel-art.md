# Sprites pixel art générés par code — plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal :** Remplacer les dessins `_draw()` du joueur, des PNJ et des objets par des sprites pixel art définis comme grilles de caractères, avec la marche d'Elior animée.

**Architecture :** `PixelArt` (fonctions statiques) convertit grille + palette en `ImageTexture` et assemble des `SpriteFrames`. Chaque personnage a un script de données dans `scripts/sprites/` ; `Sprites` (registre) associe un `sprite_id` à ses données. Joueur → `AnimatedSprite2D` ; PNJ et objets → `Sprite2D` créé dans `_ready()`.

**Tech Stack :** Godot 4.8, GDScript. Tests headless : `godot --headless --path . --script tests/<fichier>.gd` (script `extends SceneTree`, quitte avec code 1 si échec).

**Spec :** `docs/superpowers/specs/2026-12-17-sprites-pixel-art-design.md`

## Global Constraints
- Godot : `C:/Users/Rtony/Downloads/Godot_v4.8-stable_win64.exe` (noté `GODOT` ci-dessous). Avant le premier test : `GODOT --headless --path . --import` pour remplir le cache des `class_name`.
- `.` = pixel transparent dans toutes les grilles ; toutes les lignes d'une grille ont la même longueur.
- Personnages ≈ 16×24 px, objets ≈ 12×12 px, `scale = Vector2(3, 3)`.
- Filtre : `rendering/textures/canvas_textures/default_texture_filter=0` (Nearest) dans `project.godot`.
- Identifiants (`sprite_id`) : `elior`, `mira`, `orven`, `nox`, `cloche`, `medaillon`, `cle`, `feuille`, `lune`, `pierre`, `soleil`, `larme`.
- Commentaires en français, style des scripts existants (`##` pour la doc).
- Ne jamais committer `project.godot` sans la ligne 4.8 déjà présente (elle fait partie de la tâche 1).

## Review Focus
- `sprite_id` vide ou inconnu → l'objet garde l'ancien dessin `_draw()` (la borne « Défi » en dépend), avec un `push_warning` si inconnu. Test en tâche 1 (`Sprites.donnees("inconnu") == null`) et vérif F5 en tâche 4.
- Lettre de grille absente de la palette → pixel transparent + `push_warning`, pas de crash. Test en tâche 1.
- Elior en diagonale ou vertical pur : `flip_h` ne change que si `velocity.x != 0` (il garde sa dernière orientation). Test en tâche 2.
- Sprite plus haut que l'ancien cercle : nom et invite « E » ne doivent pas recouvrir le sprite → remonter le texte au-dessus (≈ -45 px personnages). Vérif F5 tâches 2–4.
- Cercle « examiné » (rayon 32) doit rester visible autour d'un objet 36×36 px. Vérif F5 tâche 4.

---

### Task 1 : Convertisseur PixelArt + filtre Nearest

**Files :**
- Create : `scripts/pixel_art.gd`, `scripts/sprites.gd`, `tests/test_pixel_art.gd`
- Modify : `project.godot` (section `[rendering]`)

**Interfaces :**
- Produces :
  - `class_name PixelArt` — `static func vers_image(grille: PackedStringArray, palette: Dictionary) -> Image` ; `static func vers_texture(grille, palette) -> ImageTexture` ; `static func vers_frames(animations: Dictionary, palette: Dictionary, fps := 6.0) -> SpriteFrames` où `animations` = `{ "repos": [grille, ...], "marche": [...] }`.
  - `class_name Sprites` — `static func donnees(id: String) -> Dictionary` (vide `{}` si inconnu) renvoyant `{ "palette": Dictionary, "animations": Dictionary }` ; `static func texture(id: String) -> ImageTexture` (null si inconnu) = première image de la première animation ; `static func frames(id: String) -> SpriteFrames`. Le registre est un `const` Dictionary id → script préchargé ; il est vide à cette tâche et rempli par les tâches 2–4.
  - Convention des scripts de données : chacun déclare `const PALETTE := {...}` et `const ANIMATIONS := {...}`.

- [ ] **Step 1 : Écrire le test** `tests/test_pixel_art.gd` (`extends SceneTree`, `_init()` lance les cas puis `quit(code)`) :
  - grille `["R.", ".B"]`, palette `{"R": Color.RED, "B": Color.BLUE}` → image 2×2 ; `get_pixel(0,0) == Color.RED`, `get_pixel(1,0).a == 0`, `get_pixel(1,1) == Color.BLUE`.
  - lettre inconnue `["X"]` → `get_pixel(0,0).a == 0`.
  - `vers_frames({"repos": [g], "marche": [g, g, g]}, p)` → `has_animation("marche")`, `get_frame_count("marche") == 3`.
  - `Sprites.donnees("inconnu").is_empty()` et `Sprites.texture("inconnu") == null`.
- [ ] **Step 2 :** `GODOT --headless --path . --import` puis `GODOT --headless --path . --script tests/test_pixel_art.gd` → échec (PixelArt inconnu).
- [ ] **Step 3 :** Implémenter `pixel_art.gd` (`Image.create(w, h, false, Image.FORMAT_RGBA8)`, boucle `set_pixel`) et `sprites.gd`.
- [ ] **Step 4 :** Ajouter `textures/canvas_textures/default_texture_filter=0` sous `[rendering]` de `project.godot`. Relancer import + test → `OK` et code 0.
- [ ] **Step 5 :** Commit `pixel_art.gd`, `sprites.gd`, `tests/test_pixel_art.gd`, `project.godot` (+ `.uid` générés) : « Ajout du convertisseur pixel art ».

### Task 2 : Elior et sa marche

**Files :**
- Create : `scripts/sprites/elior.gd`, `tests/test_joueur.gd`
- Modify : `scripts/sprites.gd` (registre), `scenes/joueur.tscn` (nœud `Sprite` de type `AnimatedSprite2D`, `scale = Vector2(3,3)`, position décalée pour que les pieds soient vers y≈+20), `scripts/joueur.gd`

**Interfaces :**
- Consumes : `Sprites.frames("elior")`.
- Produces : `Joueur.maj_animation(vitesse_actuelle: Vector2) -> void` — joue `"marche"` si la vitesse n'est pas nulle, sinon `"repos"` ; `flip_h = vitesse.x < 0` seulement si `vitesse.x != 0`.

Dessin : 16×24, d'après l'asset (cheveux bruns foncés, peau claire, tunique verte, bâton marron à la main, bottes brunes). « repos » = 1 grille ; « marche » = 3 grilles où seules les 4–5 lignes des jambes changent. Asset dessiné vers la droite.

- [ ] **Step 1 : Test** `tests/test_joueur.gd` : instancie `joueur.tscn`, ajoute à `root`, puis : `maj_animation(Vector2(100,0))` → `$Sprite.animation == "marche"`, `flip_h == false` ; `maj_animation(Vector2(-100,0))` → `flip_h == true` ; `maj_animation(Vector2(0,100))` → `flip_h` toujours `true` ; `maj_animation(Vector2.ZERO)` → `"repos"`.
- [ ] **Step 2 :** Lancer → échec.
- [ ] **Step 3 :** Écrire `elior.gd`, l'enregistrer dans `Sprites`, ajouter le nœud dans `joueur.tscn`, dans `joueur.gd` : `_ready` assigne `$Sprite.sprite_frames = Sprites.frames("elior")`, `_physics_process` appelle `maj_animation(velocity)` ; `_draw` ne garde que le nom « Elior », remonté au-dessus du sprite. Supprimer l'export `couleur` s'il n'est plus utilisé.
- [ ] **Step 4 :** Relancer les deux tests → OK. F5 : Elior marche, se retourne, pixels nets.
- [ ] **Step 5 :** Commit « Ajout du sprite animé d'Elior ».

### Task 3 : PNJ (Mira, Orven, Nox)

**Files :**
- Create : `scripts/sprites/mira.gd`, `orven.gd`, `nox.gd`
- Modify : `scripts/sprites.gd`, `scripts/pnj.gd`, `scenes/lieu_1_village.tscn`, `lieu_2_foret.tscn`, `lieu_3_sanctuaire.tscn` (renseigner `sprite_id`, retirer `oreilles = true`)
- Test : ajouter à `tests/test_pixel_art.gd` : `Sprites.texture(id) != null` pour `mira`, `orven`, `nox`.

**Interfaces :**
- Consumes : `Sprites.texture(id)`.
- Produces : `@export var sprite_id := ""` dans `Interactif` (déclaré ici, dans `interactif.gd`, pour être partagé par la tâche 4) ; `Interactif._creer_sprite() -> void` qui, si `Sprites.texture(sprite_id)` existe, ajoute un enfant `Sprite2D` nommé `Sprite` (`scale` ×3) ; `func a_sprite() -> bool`.
- Respiration (PNJ uniquement) : dans `pnj.gd`, `_process` fait `$Sprite.position.y = round(sin(temps * 2.0)) * 3` (1 pixel d'art = 3 px écran).

Dessins 16×24 d'après l'asset : Mira (cheveux blancs en chignon, peau brune, robe bleue, châle crème) ; Orven (cheveux et barbe noirs, grand manteau violet, pantalon violet foncé) ; Nox (renard orange, ventre/queue blancs, pattes brunes, assis — ≈16×16 suffit).

- [ ] **Step 1 :** Ajouter les assertions au test → échec.
- [ ] **Step 2 :** Écrire les 3 fichiers, les enregistrer ; `sprite_id` + `_creer_sprite()` dans `interactif.gd` (appelé depuis `_ready`) ; dans `pnj.gd`, `_draw` ne dessine plus le cercle quand `a_sprite()`, garde nom (remonté) et invite ; supprimer l'export `oreilles`.
- [ ] **Step 3 :** Renseigner `sprite_id` des trois PNJ dans les scènes. Test → OK. F5 dans les 3 lieux.
- [ ] **Step 4 :** Commit « Ajout des sprites de Mira, Orven et Nox ».

### Task 4 : Objets à examiner

**Files :**
- Create : `scripts/sprites/objets.gd` (un seul script : `const OBJETS := { id: { "palette":…, "animations": {"repos": [grille]} } }`)
- Modify : `scripts/sprites.gd` (`donnees` consulte aussi `OBJETS`), `scripts/interactif.gd` (`_draw` saute `BoutonForme` si `a_sprite()`), les 3 scènes de lieu (`sprite_id` sur chaque élément, pas sur `Borne`)
- Test : `tests/test_pixel_art.gd` : `Sprites.texture(id) != null` pour les 8 ids d'objets.

Dessins 12×12 d'après l'asset : cloche gris argent ; médaillon rouge avec cordon bordeaux ; clé brun foncé ; feuille vert olive à nervure ; lune croissant lavande ; pierre brun foncé tachetée ; soleil orange à rayons ; larme bleue avec reflet clair. La lune sert en forêt et au sanctuaire.

- [ ] **Step 1 :** Assertions → échec.
- [ ] **Step 2 :** Écrire `objets.gd`, brancher dans `Sprites`, adapter `_draw`.
- [ ] **Step 3 :** Renseigner les `sprite_id` (Village : cle, cloche, medaillon ; Forêt : lune, feuille, pierre ; Sanctuaire : soleil, lune, larme). Tests → OK. F5 : borne « Défi » inchangée, cercle vert visible après examen.
- [ ] **Step 4 :** Commit « Ajout des sprites des objets ».

### Task 5 : Sprites dans les minijeux

Ajoutée après lecture du document de projet : les objets des assets sont surtout ceux que l'on manipule dans les minijeux.

**Files :**
- Modify : `scripts/bouton_forme.gd`, `scripts/minijeu_souvenirs.gd`, `scripts/minijeu_melodie.gd`, `scripts/minijeu_verite.gd`
- Test : `tests/test_bouton_forme.gd`

**Interfaces :**
- Consumes : `Sprites.texture(id)` (tâches 1 et 4).
- Produces : `BoutonForme.sprite_id: String` (défaut `""`), à renseigner après `BoutonForme.new(...)` ; `BoutonForme.a_sprite() -> bool`. Signature de `_init` inchangée (pas de casse des appels existants).
- Rendu : si `a_sprite()`, `_draw` dessine la texture centrée sur l'ancien centre de la forme, en 96×96 (12 px × 8) via `draw_texture_rect`, avec `modulate` = `couleur` (la mélodie s'allume/s'éteint en changeant `couleur`, donc l'effet est conservé), puis la légende comme avant ; le halo blanc `allume` reste dessiné dessous. Sans sprite : forme géométrique comme aujourd'hui.

Correspondance des ids :
- Souvenirs : recherchés `cle`, `cloche`, `medaillon` ; leurres = autres objets déjà dessinés (`feuille`, `pierre`, `soleil`, `lune`, `larme`) au lieu des formes colorées.
- Mélodie : `lune`, `feuille`, `pierre`. Couleurs de base des `SYMBOLES` remplacées par `Color.WHITE` pour que `_teinte` assombrisse/éclaircisse le sprite sans le recolorer.
- Vérité : `soleil`, `lune`, `larme` (`BONNE_REPONSE` inchangée = larme).

- [ ] **Step 1 : Test** `tests/test_bouton_forme.gd` : `BoutonForme.new("carre", Color.WHITE)` → `a_sprite() == false` ; même bouton avec `sprite_id = "cle"` → `a_sprite() == true` ; `sprite_id = "inconnu"` → `false`.
- [ ] **Step 2 :** Lancer → échec.
- [ ] **Step 3 :** Implémenter dans `bouton_forme.gd`, puis renseigner `sprite_id` dans les 3 minijeux (ajouter l'id comme 4ᵉ élément de chaque entrée de `OBJETS`/`SYMBOLES`).
- [ ] **Step 4 :** Tous les tests → OK. F6 sur chaque scène de minijeu : sprites nets, mélodie qui s'illumine, bon objet = bonne réponse.
- [ ] **Step 5 :** Commit « Sprites dans les minijeux ».
