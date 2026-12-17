extends RefCounted
## Les trois lieux de la carte, en 40 x 24 pixels (affichés x6).
## Grilles générées à partir de formes simples (rectangles, toits, cercles),
## puis copiées ici : on peut les retoucher lettre par lettre comme les autres.
## Quand un lieu est verrouillé, Sprites.texture_grise() en donne une version grise.

# --- The Forgotten Village ---------------------------------------

const VILLAGE := {
	"palette": {
		"C": Color("CFE3EA"), # ciel
		"c": Color("E2EEF2"), # ciel clair
		"G": Color("7FAE4E"), # herbe
		"g": Color("6A9A40"), # herbe sombre
		"T": Color("4E7A2E"), # hautes herbes
		"W": Color("D9C3A0"), # murs
		"w": Color("B89E78"), # murs dans l'ombre
		"R": Color("C9A04A"), # chaume
		"r": Color("9E7A30"), # chaume sombre
		"D": Color("4A3226"), # porte, fenêtres
		"S": Color("9EA3AA"), # pierre du clocher
		"s": Color("74787F"), # pierre dans l'ombre
		"A": Color("E8ECF2"), # cloche d'argent
		"P": Color("C8B48A"), # chemin
	},
	"animations": {"repos": [[
		"cccccccccccccccccccccccccccccccccccccccc",
		"cccccccccccccccccccccccccccccccccccccccc",
		"ccccccccccccccccccccccccccccccccrrcccccc",
		"ccccccccrccccccccccccccccccccccrrrrccccc",
		"CCCCCCCrRrCCCCCCCCCCCCCCCCCCCCrrrrrrCCCC",
		"CCCCCCrRRRrCCCCCCCCCCCCCCCCCCrrrrrrrrCCC",
		"CCCCCCRRRRRrCCCCCCCCCCCCCCCCCCsSSSSSCCCC",
		"CCCCrRCRRRRRrCCCCCCCCrCCCCCCCCsSSSSSCCCC",
		"CCCrRRRRRRRRRrCCCCCCrRrCCCCCCCsSAASSCCCC",
		"CCrRRRRRRRRRRRrCCCCrRRRrCCCCCCsSAASSCCCC",
		"CrRRRRRRRRRRRRRrCCrRRRRRrCCCCCsSAASSCCCC",
		"CCCwWWWWWWWWWWCCCrRRRRRRRrCCCCsSSSSSCCCC",
		"CCCwWWWWWWWDDWCCrRRRRRRRRRrCCCsSSSSSCCCC",
		"CCCwWWWDDDWDDWCCCwWWWWWWWWCCCCsSSSSSCCCC",
		"CCTwWWWDDDWWWWTCCwWWDDWWWWTCCTsSSSSSCCTC",
		"CTTwTWWDDDWWWWTCTwWTDDTDDWTCTTsSSSSSCTTC",
		"GTTwTWWDDDWWTWTTTwWTWWTDDWTTTTsSSSSSTTTG",
		"GTTwTWWDDDWWTWTTTwWTWWTDDWTTTTsSSSSSTTTG",
		"GGGGGGGPPPGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG",
		"GGGGGGGPPPGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG",
		"ggggggPPPPPggggggggggggggggggggggggggggg",
		"TgggggTPPPPgTgggggTgggggTgggggTgggggTggg",
		"gggTgPPPPTPPgggTgggggTgggggTgggggTgggggT",
		"gggggPPPPPPPgggggggggggggggggggggggggggg",
	]]},
}

# --- The Whispering Forest ---------------------------------------

const FORET := {
	"palette": {
		"C": Color("BFD8C8"), # brume
		"F": Color("2F5A2A"), # feuillage du fond
		"L": Color("3E7A34"), # feuillage
		"l": Color("5E9A44"), # reflet
		"B": Color("5A3A22"), # troncs
		"b": Color("3A2416"), # écorce sombre
		"g": Color("4E6E30"), # sol
		"P": Color("A89060"), # sentier
		"Y": Color("FFE36A"), # luciole
		"y": Color("FFF3B0"), # halo de luciole
	},
	"animations": {"repos": [[
		"CCCCCCCCCCCCCFFFCCCCCCCCCCCCCCCCCCCCCCCC",
		"CCCCCCCCCCCFFFFFFFCCCCCCFFFCCCCCCCCCCCCC",
		"CCFFFCCCCCFFFFFFFFFCCCFFFFFFFYCCCCCCFFFC",
		"FFFFFFFCCFFFFFFFYFFLLLFFFFFFFFCCCCFFFFFF",
		"FFFFFFFLLLFFFFFFFLLLLLLLFFFFFFFLLLFFFFFF",
		"FFFFFLLLLLLLFFFFLlllLLLLLFFFFLLLLLLLFFFF",
		"FFFFLlllLLLLLFFLlllllLLLLLFFLlllLLLLLFFF",
		"FFFLlllllLLLLLFLLlllLLLLLLFLlllllLLLLLFF",
		"FFFLLlllLLLLLLLLLLLLLLLLLLLLLlllLLLLLLFF",
		"FFLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLF",
		"FFFLLLLLLLLLLLFLLLLLLLLLLLbLLLLLLLLLLLFF",
		"FFFLLLLLLLLLyLCBLLLLLLLLLFBLLLLLLLLLLLFF",
		"CCFFLLLLLLLLYCCBBLLLLLLLCCyBLLLLLLLLLFFC",
		"CCCCCLLLLLLLCCCBBCCLLLCCCCYBCLLLLLLLBYCC",
		"CCCYCBBLBBCCCCCBBCCCBBCCCCBBCCCLBBCBBCCC",
		"CCCCCBBCBBCCCCCBBCCCBBYCCCBBCCCCBBCBBCCC",
		"CCCCCBBCBBCCCCCBBCCCBBCCCCBBCCCCBBCBBCCC",
		"CCCCCBBCBBCCCCCBBCCCBBCCCCBBCCCCBBCBBCCC",
		"gggggBBgBBgggggBBPPPPPPgggBBggggBBgBBggg",
		"gggggBBgBBgggggBPPPPPPPPggBBggggBBgBBggg",
		"gggggggggggggggPPPPPPPPPPggggggggggggggg",
		"ggggggggggggggPPPPPPPPPPPPgggggggggggggg",
		"gggggggggggggPPPPPPPPPPPPPPggggggggggggg",
		"ggggggggggggPPPPPPPPPPPPPPPPgggggggggggg",
	]]},
}

# --- The Memory Sanctuary ----------------------------------------

const SANCTUAIRE := {
	"palette": {
		"C": Color("5E4E82"), # ciel du soir
		"c": Color("4A3E6A"), # ciel sombre
		"G": Color("5A5470"), # sol
		"S": Color("A8A2B8"), # pierre
		"s": Color("7A7490"), # pierre dans l'ombre
		"B": Color("5A4838"), # tronc
		"b": Color("4A3A30"), # branches nues
		"Y": Color("FFFFFF"), # dernière lueur
		"y": Color("FFF3B0"), # halo
		"w": Color("D8D0F0"), # étoiles
	},
	"animations": {"repos": [[
		"cccccccccccccccccccccccccccccccccccccccc",
		"cccccccccwcccccccccccccccccyycccccccccwc",
		"ccwcccccccccccccbccccccbcccyYycccccccccc",
		"ccccccwccccccccbcbcccccbccccyycccccccccc",
		"cccccccccccbbcccbbccccbccccbccccccwccccc",
		"cccccccccccccbccccbcccbcccbccccccccccccc",
		"CCSSSSSSCCCCCCbCCCbCCbCCCbCCCCCCCCCCCCCC",
		"CCCsSSSCCCCCbbCbCCCbCbCCbCbbCCCCCCCCCCCC",
		"CCCsSSSCCCCCCCCCbCCbbCCbCCCCCCCCCCCCCCCC",
		"CCCsSSSCCCCCCCCCCbBBBBbCCCCCCCCCCCCCCCCC",
		"CCCsSSSCCCCCCCCCCCBBBBCCCCCCCCCCCsSCCCCC",
		"CCCsSSSCCCCCCCCCCCBBBBCCCCCCCCCCCsSSSCCC",
		"CCCsSSSCCCCCCCCCCCBBBBCCCCCCCCCCCsSSSCCC",
		"CCCsSSSCCCCCCCCCCCBBBBCCCCCCCCCCCsSSSCCC",
		"CCCsSSSCCCCCCCCCCCBBBBCCCCCCCCCCCsSSSCCC",
		"CCCsSSSCCCCCCCCCCCBBBBCCCCCCCCCCCsSSSCCC",
		"CCCsSSSCCCCCCCCCCBBBBBBCCCCCCCCCCsSSSCCC",
		"CCCsSSSCCCCCCCCCCBBBBBBCCCCCCCCCCsSSSCCC",
		"CCCsSSSCCCCCSSSSSSSSSSSSSSSSCCCCCsSSSCCC",
		"GGGGGGGGGGssssssssssssssssssssGGGGGGGGGG",
		"GGGGGGGGGGssssssssssssssssssssGGGGGGGGGG",
		"GGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG",
		"GGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG",
		"GGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG",
	]]},
}

const LIEUX := {
	"village": VILLAGE,
	"foret": FORET,
	"sanctuaire": SANCTUAIRE,
}
