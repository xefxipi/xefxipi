# Moteur 3D « Roblox Stories » (Three.js + HyperFrames)

Kit du master prompt §11, recréé à partir du PDF : un moteur Three.js qui rend des avatars R6 en blocs,
des décors fermés façon Roblox Studio, des bulles de chat et des sous-titres, pilotés par une timeline GSAP
et rendus en MP4 1080×1920 par HyperFrames.

```
engine/
  src/index.tpl          template HTML (injecté par tools/build.py -> index.html)
  assets/sb.js           utilitaires, matériaux, visages cartoon, poses, helpers de décor
  assets/char.js         avatar R6 v2 (tête Roblox, cheveux « coque » sculptée, vêtements texturés)
  assets/world.js        meubles Kenney (GLB), pièces fermées, extérieurs, anti-collision des membres
  assets/ep.js           épisode exemple « LIE COLOR » : renderer + GTAO, lumières, miroir, TV, caméras, sous-titres
  tools/                 setup.sh, tx.py, build.py, vo.sh, piano.py, mix.sh, cover_frame.py, preview-chars.html
  cover/34/index.html    miniature 3:4 (la 9:16 s'en déduit, cf. §9 étape 9)
  docs/                  script de l'épisode exemple (référence de ton et de longueur)
```

## Installation (une fois)

```bash
cd engine
bash tools/setup.sh          # three@0.181.0 + gsap -> assets/vendor/, Montserrat -> assets/fonts/
```

Puis, hors dépôt (cf. §3.7) : télécharger le **Kenney Furniture Kit (CC0)** et copier `Models/GLTF format/*.glb`
dans `assets/models/`. Python : `pip install faster-whisper numpy`. Requis : Node 20+, ffmpeg/ffprobe.

## Workflow d'un épisode

Voir §4 du master prompt : script -> voix Fish Audio (un paragraphe = un appel) -> `bash tools/vo.sh 1.00`
-> `python tools/tx.py <lang> vo/vo.wav` -> `python tools/build.py "TITRE"` -> adapter `assets/ep.js`
-> snapshots par lots de 7 -> `python tools/piano.py 80 && bash tools/mix.sh` -> rendu :

```bash
npx --yes hyperframes@0.8.181 validate . --timeout 120000
npx --yes hyperframes@0.8.181 render . -o renders/<slug>.mp4 --fps 30 -w 1 --low-memory-mode
```

## Aperçu rapide des personnages

`tools/preview-chars.html` affiche tous les styles de cheveux et plusieurs expressions
(à servir en HTTP depuis la racine du projet, p. ex. `npx serve .`).

## Notes de reconstruction

Le PDF coupe les lignes de code à 117 colonnes. Les fichiers ont été recollés automatiquement puis vérifiés
(`node --check`, `py_compile`, `bash -n`), mais ils n'ont pas été comparés caractère par caractère au document d'origine :
en cas de comportement bizarre (chaîne, couleur hex, nom d'API), relire la ligne concernée.
