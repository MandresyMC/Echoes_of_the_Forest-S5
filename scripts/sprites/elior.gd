extends RefCounted
## Elior, le jeune gardien : cheveux bruns, tunique verte, bâton de marche.
## Grille de 16 x 24 pixels, affichée x3 en jeu.
## Le haut du corps (HAUT) est commun à toutes les images :
## seules les jambes changent pendant la marche.

const PALETTE := {
	"K": Color("2B1D16"), # contour et cheveux sombres
	"H": Color("4A3226"), # cheveux
	"P": Color("F2C9A0"), # peau
	"p": Color("D9A27A"), # peau dans l'ombre (bouche)
	"E": Color("1E1E1E"), # yeux
	"G": Color("6AA84F"), # tunique verte
	"g": Color("4E7F38"), # vert sombre (col, ceinture)
	"B": Color("7A4A22"), # bâton
	"S": Color("4A2A1A"), # bottes
}

# Lignes 0 à 16 : tête, buste, bâton tenu à droite.
const HAUT := [
	"................",
	".....KKKKKK.....",
	"....KHHHHHHK....",
	"...KHHHHHHHHK...",
	"...KHHHHHHHHK...",
	"...KHPPPPPPHK...",
	"...KPPEPPEPPK...",
	"...KPPPPPPPPK...",
	"....KPPppPPK.B..",
	".....KPPPPK..B..",
	"....KgggggggKB..",
	"...KGGGGGGGGKB..",
	"...KGGGGGGGGKB..",
	"...KGGGGGGGGKB..",
	"...KPGGGGGGGPB..",
	"...KgggggggggB..",
	"....KGGGGGGK.B..",
]

# Lignes 17 à 23 : les jambes, une version par image.
const JAMBES_DEBOUT := [
	"....KGGKKGGK.B..",
	"....KGGK.KGGKB..",
	"....KGGK.KGGKB..",
	"....KSSK.KSSKB..",
	"...KSSSK.KSSSK..",
	"...KKKKK.KKKKK..",
	"................",
]

# Jambe gauche levée : sa botte remonte d'un pixel.
const JAMBES_GAUCHE_LEVEE := [
	"....KGGKKGGK.B..",
	"....KGGK.KGGKB..",
	"....KSSK.KGGKB..",
	"...KSSSK.KSSKB..",
	"...KKKKK.KSSSK..",
	".........KKKKK..",
	"................",
]

# Jambe droite levée.
const JAMBES_DROITE_LEVEE := [
	"....KGGKKGGK.B..",
	"....KGGK.KGGKB..",
	"....KGGK.KSSKB..",
	"....KSSK.KSSSKB.",
	"...KSSSK.KKKKK..",
	"...KKKKK........",
	"................",
]

const DEBOUT := HAUT + JAMBES_DEBOUT
const PAS_GAUCHE := HAUT + JAMBES_GAUCHE_LEVEE
const PAS_DROIT := HAUT + JAMBES_DROITE_LEVEE

## « marche » : gauche, debout, droite, debout… puis ça recommence.
const ANIMATIONS := {
	"repos": [DEBOUT],
	"marche": [PAS_GAUCHE, DEBOUT, PAS_DROIT, DEBOUT],
}
