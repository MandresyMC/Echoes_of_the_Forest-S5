extends RefCounted
## Mira, la gardienne des souvenirs : chignon blanc, robe bleue, châle crème
## avec une petite fleur jaune. Grille de 16 x 24 pixels.

const PALETTE := {
	"W": Color("F2EEE6"), # cheveux blancs
	"w": Color("C9C2B4"), # ombre des cheveux
	"D": Color("8A5A3C"), # peau
	"E": Color("1E1E1E"), # yeux
	"K": Color("5A3422"), # bouche
	"C": Color("EDE3C8"), # châle crème
	"Y": Color("F5D33A"), # fleur
	"U": Color("3A86B4"), # robe bleue
	"u": Color("2A6189"), # bleu sombre (bas de la robe)
	"S": Color("5A3A22"), # chaussures
}

const ANIMATIONS := {
	"repos": [[
		"......WWW.......",
		".....WwwwW......",
		"....WWWWWWWW....",
		"...WWWWWWWWWW...",
		"...WWDDDDDDWW...",
		"...WDDDDDDDDW...",
		"...WDEDDDDEDW...",
		"....DDDDDDDD....",
		"....DDDKKDDD....",
		".....DDDDDD.....",
		"....CCCCCCCC....",
		"...CCCCCCCCCC...",
		"...UCCCCCCCCU...",
		"...UUCCYCCCUU...",
		"..UUUUCCCCUUUU..",
		"..UDUUUUUUUUDU..",
		"...UUUUUUUUUU...",
		"...UUUUUUUUUU...",
		"...uUUUUUUUUu...",
		"...uuUUUUUUuu...",
		"...uuuuuuuuuu...",
		"....SSS..SSS....",
		"...SSSS..SSSS...",
		"................",
	]],
}
