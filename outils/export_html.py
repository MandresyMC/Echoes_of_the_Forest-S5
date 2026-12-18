"""Rend l'export HTML de Godot utilisable par un simple double-clic.

Un navigateur refuse qu'une page ouverte depuis le disque lise d'autres fichiers
avec fetch(). On range donc le moteur (.wasm) et le jeu (.pck) dans un fichier
JavaScript, que la page a le droit de charger, puis fetch() les lit en mémoire.

  1. Godot : Projet > Exporter > Web  (crée export/web)
  2. python outils/export_html.py     (crée export/html)
"""
import base64
import json
import pathlib
import shutil

SOURCE = pathlib.Path("export/web")
CIBLE = pathlib.Path("export/html")
EMBARQUES = {
    "index.wasm": "application/wasm",
    "index.pck": "application/octet-stream",
    "index.audio.worklet.js": "text/javascript",
    "index.audio.position.worklet.js": "text/javascript",
}

CHARGEUR = """<script src="donnees.js"></script>
		<script>
(function () {
	const nom = (url) => String(url.url || url).split('?')[0].split('/').pop();
	const octets = (f) => Uint8Array.from(atob(f.base64), (c) => c.charCodeAt(0));
	const fetchOrigine = window.fetch.bind(window);
	window.fetch = function (url, options) {
		const f = JEU[nom(url)];
		if (!f) return fetchOrigine(url, options);
		return Promise.resolve(new Response(octets(f), { headers: { 'Content-Type': f.type } }));
	};
	if (window.AudioWorklet) {
		const origine = AudioWorklet.prototype.addModule;
		AudioWorklet.prototype.addModule = function (url, options) {
			const f = JEU[nom(url)];
			const adresse = f ? 'data:' + f.type + ';base64,' + f.base64 : url;
			return origine.call(this, adresse, options);
		};
	}
}());
		</script>
		<script src="index.js"></script>"""

page = (SOURCE / "index.html").read_text(encoding="utf-8")
balise = '<script src="index.js"></script>'
assert page.count(balise) == 1, "page d'export inattendue"

CIBLE.mkdir(parents=True, exist_ok=True)
donnees = {nom: {"type": genre, "base64": base64.b64encode((SOURCE / nom).read_bytes()).decode()}
           for nom, genre in EMBARQUES.items()}
(CIBLE / "donnees.js").write_text("const JEU = " + json.dumps(donnees) + ";", encoding="utf-8")
(CIBLE / "index.html").write_text(page.replace(balise, CHARGEUR), encoding="utf-8")
for nom in ["index.js", "index.png", "index.icon.png", "index.apple-touch-icon.png"]:
    shutil.copy(SOURCE / nom, CIBLE / nom)
print("OK :", CIBLE / "index.html")
