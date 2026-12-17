extends SceneTree
## Exporte chaque dessin en PNG agrandi x8, pour vérifier le rendu
## (ou pour le retoucher plus tard dans Piskel).
## Lancer : godot --headless --path . --script tests/apercu_sprites.gd -- <dossier>


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var dossier := args[0] if args.size() > 0 else "user://apercu"
	DirAccess.make_dir_recursive_absolute(dossier)
	for id in Sprites.DESSINS:
		var d := Sprites.donnees(id)
		for nom in d["animations"]:
			var images: Array = d["animations"][nom]
			for i in images.size():
				var image := PixelArt.vers_image(PackedStringArray(images[i]), d["palette"])
				image.resize(image.get_width() * 8, image.get_height() * 8, Image.INTERPOLATE_NEAREST)
				image.save_png("%s/%s_%s_%d.png" % [dossier, id, nom, i])
	print("Aperçus enregistrés dans ", dossier)
	quit()
