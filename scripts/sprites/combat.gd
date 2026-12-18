extends RefCounted
## Dessins du combat contre Bens : l'épine (7 x 14) et la flamme noire (10 x 12).

const EPINE := {
	"palette": {"R": Color("E82235"), "V": Color("7A4A8C"), "N": Color("2E1838")},
	"animations": {"repos": [[
		"...R...",
		"...R...",
		"..RR...",
		"..RV...",
		"..VVN..",
		"..VVN..",
		".RVVN..",
		".VVVN..",
		".VVNNR.",
		".VVNN..",
		"VVVNN..",
		"VVVNNN.",
		"VVVNNN.",
		"VVVNNNN",
	]]},
}

## Le contour violet garde la flamme visible dans la forêt sombre.
const FLAMME := {
	"palette": {"B": Color("A65CFF"), "N": Color("17101F"), "M": Color("4A2170")},
	"animations": {"repos": [[
		"....B.....",
		"...BB..B..",
		"...BNB.B..",
		"..BNNBBB..",
		".BBNNNNB..",
		".BNNNNNBB.",
		"BBNNMNNNB.",
		"BNNMMMNNB.",
		"BNNMMMNNB.",
		"BBNNMNNBB.",
		".BBNNNBB..",
		"..BBBBB...",
	]]},
}

const COMBAT := {"epine": EPINE, "flamme_noire": FLAMME}
