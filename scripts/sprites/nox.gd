extends RefCounted
## Nox, le petit esprit renard : assis, yeux fermés, queue à pointe blanche.
## Grille de 16 x 16 pixels (plus petit que les humains).

const PALETTE := {
	"O": Color("F08A1C"), # fourrure orange
	"o": Color("C8661A"), # orange sombre
	"W": Color("FFF4E6"), # blanc (museau, ventre, pointe de la queue)
	"K": Color("2B1D16"), # yeux fermés et truffe
	"B": Color("5A3014"), # pattes
}

const ANIMATIONS := {
	"repos": [[
		"..O......O......",
		"..OO....OO......",
		"..OWO..OWO......",
		"..OOOOOOOO......",
		".OOOOOOOOOO.....",
		".OKKOOOOKKO.....",
		".OWWOOOOWWO.....",
		"..WWWWKWWW......",
		"...WWWWWW.......",
		"...OWWWWO.......",
		"..OOWWWWOO...OO.",
		"..OOWWWWOO..OOOO",
		"..OOOWWOOO.OOOWW",
		"..OOOOOOOOOOOOW.",
		"..BBOOOOBBooo...",
		"..BB....BB......",
	]],
}
