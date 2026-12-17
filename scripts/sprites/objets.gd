extends RefCounted
## Les objets à examiner et les symboles, chacun en 12 x 12 pixels.
## Contrairement aux personnages, ils sont tous dans ce seul fichier :
## OBJETS associe un identifiant à sa palette et à son dessin.

# --- Village -----------------------------------------------------------------

const CLOCHE := {
	"palette": {
		"K": Color("3A3F4A"), # contour
		"A": Color("C8CDD4"), # argent
		"a": Color("8E949E"), # argent dans l'ombre
		"L": Color("EEF1F4"), # reflet
	},
	"animations": {"repos": [[
		".....KK.....",
		"....KAAK....",
		"....KAAK....",
		"...KALAAK...",
		"..KALAAAAK..",
		"..KALAAAAK..",
		"..KALAAAaK..",
		".KAAAAAAAaK.",
		".KAAAAAAaaK.",
		"KKKKKKKKKKKK",
		".....KK.....",
		"............",
	]]},
}

const MEDAILLON := {
	"palette": {
		"C": Color("7A1A22"), # cordon
		"K": Color("4A0E12"), # contour
		"R": Color("E0262E"), # pierre rouge
		"r": Color("9E1A22"), # rouge sombre
		"L": Color("FF8A8A"), # reflet
	},
	"animations": {"repos": [[
		"..CCCCCCCC..",
		".C........C.",
		".C........C.",
		"..C......C..",
		"...C....C...",
		"....CKKC....",
		"...KRRRRK...",
		"..KRLLRRRK..",
		"..KRLRRRrK..",
		"..KRRRRRrK..",
		"...KrrrrK...",
		"....KKKK....",
	]]},
}

const CLE := {
	"palette": {
		"b": Color("3A2416"), # contour
		"B": Color("5A3A22"), # métal brun
	},
	"animations": {"repos": [[
		"............",
		"............",
		".bbb........",
		"bBBBb.......",
		"bB.Bbbbbbbbb",
		"bB.BBBBBBBBb",
		"bBBBbbbbBbBb",
		".bbb....b.b.",
		"............",
		"............",
		"............",
		"............",
	]]},
}

# --- Forêt -------------------------------------------------------------------

const FEUILLE := {
	"palette": {
		"K": Color("3E4A18"), # contour et tige
		"G": Color("8A9A3A"), # vert olive
		"g": Color("6A7A2A"), # vert sombre
		"L": Color("B0BE5A"), # nervure
	},
	"animations": {"repos": [[
		"........KK..",
		"......KKGK..",
		".....KGGGK..",
		"....KGGLGK..",
		"...KGGLGGK..",
		"..KGGLGGgK..",
		"..KGLGGggK..",
		"..KLGGggK...",
		"..KKGgggK...",
		"...KKKKK....",
		"...K........",
		"..K.........",
	]]},
}

const LUNE := {
	"palette": {
		"K": Color("4A428A"), # contour
		"V": Color("8A82E0"), # lavande
		"v": Color("6A62C0"), # lavande sombre
		"L": Color("C8C2F4"), # reflet
	},
	"animations": {"repos": [[
		"......KKKK..",
		"....KKLVVK..",
		"...KLVVK....",
		"...KLVK.....",
		"..KLVK......",
		"..KLVK......",
		"..KLVvK.....",
		"..KVVvK.....",
		"...KVvvK....",
		"...KVvvvKK..",
		"....KKvvvvKK",
		"......KKKK..",
	]]},
}

const PIERRE := {
	"palette": {
		"b": Color("3A2416"), # contour
		"B": Color("5A3A22"), # brun
		"W": Color("D8C8A8"), # mouchetures claires
	},
	"animations": {"repos": [[
		"............",
		"............",
		"......bbbb..",
		"....bbBBBBb.",
		"...bBBWBBBBb",
		"..bBBBBBWBBb",
		".bBWBBBBBBBb",
		".bBBBBWBBBb.",
		"bBBBBBBBWBb.",
		"bBWBBBBBBb..",
		".bbBBBBbb...",
		"...bbbb.....",
	]]},
}

# --- Sanctuaire --------------------------------------------------------------

const SOLEIL := {
	"palette": {
		"R": Color("F08A1C"), # rayons
		"O": Color("F5A623"), # orange
		"o": Color("E07B10"), # orange sombre
		"Y": Color("FFD35A"), # reflet
	},
	"animations": {"repos": [[
		".....R......",
		".R...R...R..",
		"..R.OOO.R...",
		"...OYYOOo...",
		"...OYOOOo...",
		"RR.OOOOOo.RR",
		"...OOOOoo...",
		"...oOOooo...",
		"..R.ooo.R...",
		".R...R...R..",
		".....R......",
		"............",
	]]},
}

const LARME := {
	"palette": {
		"K": Color("144A66"), # contour
		"B": Color("2E9AC8"), # bleu
		"b": Color("1E6E96"), # bleu sombre
		"L": Color("BFF0F0"), # reflet
	},
	"animations": {"repos": [[
		"......K.....",
		".....KBK....",
		".....KBK....",
		"....KBBBK...",
		"...KBBBBBK..",
		"...KBLBBBK..",
		"..KBLLBBBbK.",
		"..KBLBBBBbK.",
		"..KBBBBBbbK.",
		"...KBBBbbK..",
		"....KKKKK...",
		"............",
	]]},
}

const OBJETS := {
	"cloche": CLOCHE,
	"medaillon": MEDAILLON,
	"cle": CLE,
	"feuille": FEUILLE,
	"lune": LUNE,
	"pierre": PIERRE,
	"soleil": SOLEIL,
	"larme": LARME,
}
