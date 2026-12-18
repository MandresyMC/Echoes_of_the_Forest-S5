extends RefCounted
## Les dessins de l'interface : trophée du défi, cristaux de fragments,
## lanterne du narrateur, touche E et cadre des boîtes (dialogues, écrans).

const TROPHEE := {
	"palette": {
		"K": Color("6A4A10"), # contour
		"O": Color("F5C430"), # or
		"o": Color("C8961E"), # or dans l'ombre
		"L": Color("FFF0A0"), # reflet
		"B": Color("7A4A22"), # socle en bois
	},
	"animations": {"repos": [[
		".KKKKKKKKKK.",
		"KKOLLOOOOoKK",
		"K.KOLOOOoK.K",
		"K.KOLOOOoK.K",
		".KKOOOOOoKK.",
		"...KOOOoK...",
		"....KOoK....",
		"....KOoK....",
		"...KKOoKK...",
		"..KOOOOOoK..",
		"..KBBBBBBK..",
		"..KKKKKKKK..",
	]]},
}

## Un fragment de mémoire : un éclat de lumière, comme la lanterne d'Elior.
const CRISTAL := {
	"palette": {
		"o": Color("C88A00"), # contour
		"W": Color("FFFBE0"), # cœur de lumière
		"Y": Color("FFE36A"), # lumière
		"y": Color("F5B700"), # lumière dans l'ombre
	},
	"animations": {"repos": [[
		"....oo....",
		"...oWYo...",
		"..oWYYyo..",
		"..oWYYyo..",
		".oWYYYyyo.",
		".oWYYYyyo.",
		".oYYYYyyo.",
		"..oYYyyo..",
		"..oYYyyo..",
		"...oYyo...",
		"....oo....",
		"..........",
	]]},
}

## Le même éclat, éteint : fragment pas encore trouvé.
const CRISTAL_VIDE := {
	"palette": {
		"g": Color("9A9488"), # contour gris
		"d": Color("E6E0D2"), # intérieur terne
	},
	"animations": {"repos": [[
		"....gg....",
		"...gddg...",
		"..gddddg..",
		"..gddddg..",
		".gddddddg.",
		".gddddddg.",
		".gddddddg.",
		"..gddddg..",
		"..gddddg..",
		"...gddg...",
		"....gg....",
		"..........",
	]]},
}

## Portrait du narrateur dans les dialogues.
const LANTERNE := {
	"palette": {
		"K": Color("2B1D16"), # métal sombre
		"B": Color("7A4A22"), # bois
		"W": Color("FFFBE0"), # flamme
		"Y": Color("FFE36A"), # lumière
		"y": Color("F5B700"), # lumière dans l'ombre
	},
	"animations": {"repos": [[
		".....KK.....",
		"....K..K....",
		"...KKKKKK...",
		"..KBBBBBBK..",
		"..KYWWYYYK..",
		"..KYWYYYyK..",
		"..KYYYYYyK..",
		"..KYYYYyyK..",
		"..KyYYYyyK..",
		"..KBBBBBBK..",
		"...KKKKKK...",
		"............",
	]]},
}

## La touche E qui flotte au-dessus de ce avec quoi on peut interagir.
const TOUCHE_E := {
	"palette": {
		"K": Color("222E76"), # contour et lettre
		"F": Color("F3EFE6"), # dessus de la touche
		"s": Color("B8B2A6"), # côté de la touche
	},
	"animations": {"repos": [[
		".KKKKKKKKKK.",
		"KFFFFFFFFFFK",
		"KFFFKKKKFFFK",
		"KFFFKFFFFFFK",
		"KFFFKKKFFFFK",
		"KFFFKFFFFFFK",
		"KFFFKKKKFFFK",
		"KFFFFFFFFFFK",
		"KssssssssssK",
		".KKKKKKKKKK.",
	]]},
}

## Cadre des boîtes : bordure crème en escalier, liseré clair, fond bleu nuit.
## Découpé en 9 morceaux par Style.cadre() : les coins (4 pixels) restent
## intacts, le centre s'étire à la taille de la boîte.
const CADRE := {
	"palette": {
		"K": Color("10163A"), # contour extérieur
		"B": Color("EFE3C8"), # bordure crème
		"L": Color("4A5AB0"), # liseré clair
		"F": Color("222E76"), # fond
	},
	"animations": {"repos": [[
		"..KKKKKKKK..",
		".KBBBBBBBBK.",
		"KBLLLLLLLLBK",
		"KBLFFFFFFLBK",
		"KBLFFFFFFLBK",
		"KBLFFFFFFLBK",
		"KBLFFFFFFLBK",
		"KBLFFFFFFLBK",
		"KBLFFFFFFLBK",
		"KBLLLLLLLLBK",
		".KBBBBBBBBK.",
		"..KKKKKKKK..",
	]]},
}

## Petite flèche qui clignote quand la réplique est finie (« appuie pour continuer »).
const FLECHE := {
	"palette": {"B": Color("EFE3C8")},
	"animations": {"repos": [[
		"BBBBBBB",
		".BBBBB.",
		"..BBB..",
		"...B...",
	]]},
}

## Une vie du minijeu du sanctuaire : la flamme de la lanterne d'Elior.
const FLAMME := {
	"palette": {
		"R": Color("C0461E"), # contour rouge
		"O": Color("F28C28"), # orange
		"Y": Color("FFE36A"), # jaune
		"W": Color("FFFBE0"), # cœur blanc
	},
	"animations": {"repos": [[
		"....R.....",
		"...RO.....",
		"...ROR....",
		"..ROOR....",
		"..ROYOR...",
		".ROYYOR...",
		".ROYWYOR..",
		"ROYWWYOR..",
		"ROYWWYOR..",
		".ROYYOR...",
		"..RRRR....",
		"..........",
	]]},
}

## La même flamme, éteinte : une vie perdue.
const FLAMME_ETEINTE := {
	"palette": {"g": Color("9A9488"), "d": Color("D6D0C2")},
	"animations": {"repos": [[
		"....g.....",
		"...gd.....",
		"...gdg....",
		"..gddg....",
		"..gdddg...",
		".gddddg...",
		".gdddddg..",
		"gddddddg..",
		"gddddddg..",
		".gddddg...",
		"..gggg....",
		"..........",
	]]},
}

const INTERFACE := {
	"flamme": FLAMME,
	"flamme_eteinte": FLAMME_ETEINTE,
	"fleche": FLECHE,
	"trophee": TROPHEE,
	"cristal": CRISTAL,
	"cristal_vide": CRISTAL_VIDE,
	"lanterne": LANTERNE,
	"touche_e": TOUCHE_E,
	"cadre": CADRE,
}
