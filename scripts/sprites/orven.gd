extends RefCounted
## Orven, l'esprit de la forêt : cheveux et barbe noirs, grand manteau violet.
## Grille de 16 x 24 pixels.

const PALETTE := {
	"K": Color("1E1414"), # cheveux et barbe
	"P": Color("E8B890"), # peau
	"E": Color("1E1E1E"), # yeux
	"V": Color("8E3A86"), # manteau violet
	"v": Color("6A2A66"), # plis du manteau
	"M": Color("3A2350"), # pantalon violet sombre
	"S": Color("4A2A1A"), # chaussures
}

const ANIMATIONS := {
	"repos": [[
		"....KKKKKKK.....",
		"...KKKKKKKKK....",
		"..KKKKKKKKKKK...",
		"..KKPPPPPPPKK...",
		"..KPPPPPPPPPK...",
		"..KPEPPPPPEPK...",
		"..KPPPPPPPPPK...",
		"..KKPKKKKKPKK...",
		"...KKKPPPKKK....",
		"...KKKKKKKKK....",
		"..VVVKKKKKVVV...",
		".VVVVVKKKVVVVV..",
		".VVVVVVKVVVVVV..",
		".VvVVVVvVVVVvV..",
		".VvVVVVvVVVVvV..",
		".VPVVVVvVVVVPV..",
		".VVVVVVvVVVVVV..",
		"..VVVVVvVVVVV...",
		"..vVVVVMVVVVv...",
		"..vvVVMMMVVvv...",
		"....MMM.MMM.....",
		"....MMM.MMM.....",
		"...SSSS.SSSS....",
		"................",
	]],
}
