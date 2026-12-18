extends Control
## Écran de bienvenue : le titre en gros sur la forêt, et un bouton PLAY en bas.
## Entrée, Espace ou E lancent aussi la partie.

const SCENE_SUIVANTE := "res://scenes/carte.tscn"
## Le dessin de la forêt (40 x 24 pixels) agrandi x32 couvre tout l'écran.
const ECHELLE_FOND := 32

var _temps := 0.0


func _ready() -> void:
	%Fond.texture = Sprites.texture("foret")
	%Fond.size = Vector2(40, 24) * ECHELLE_FOND
	%Elior.sprite_frames = Sprites.frames("elior")
	var texture_elior := Sprites.texture("elior")
	if texture_elior != null:
		%Elior.scale = Vector2(
			48.0 / texture_elior.get_width(),
			72.0 / texture_elior.get_height()
		)
	%Elior.play("repos")
	%Play.add_theme_stylebox_override("normal", Style.cadre(Color.WHITE, 12))
	%Play.add_theme_stylebox_override("hover", Style.cadre(Color(1.3, 1.3, 1.3), 12))
	%Play.add_theme_stylebox_override("pressed", Style.cadre(Color(0.75, 0.75, 0.75), 12))
	%Play.pressed.connect(jouer)
	# Le titre apparaît en fondu.
	%Titre.modulate.a = 0.0
	create_tween().tween_property(%Titre, "modulate:a", 1.0, 1.2)


## Le titre flotte doucement, comme une lumière dans la forêt.
func _process(delta: float) -> void:
	_temps += delta
	%Titre.position.y = 150 + round(sin(_temps * 1.5) * 4.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interagir"):
		jouer()


func jouer() -> void:
	if Transition.occupe:
		return
	GameState.reinitialiser()
	Transition.aller_vers(SCENE_SUIVANTE)
