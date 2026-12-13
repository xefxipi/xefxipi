# TikTok LIVE -> Roblox (jeu interactif type "Douane")

```
TikTok LIVE -> relay/ (Node) -> GET /events <- Roblox HttpService (polling) -> jeu -> OBS 9:16 -> TikTok
```

## 1. Relais
```bash
cd relay && cp .env.example .env   # remplis TIKTOK_USERNAME et API_KEY
npm install
set -a; . ./.env; set +a; npm start
```
Le live TikTok doit être en cours. Pour que Roblox l'atteigne, héberge le relais (Render, Railway, Fly.io, VPS)
en HTTPS ; pour tester en local : `cloudflared tunnel --url http://localhost:3000`.
Test : `curl -H "x-api-key: TON_SECRET" https://ton-relais/events`

## 2. Roblox Studio
1. Game Settings > Security > **Allow HTTP Requests** = ON.
2. ServerScriptService : `Setup.server.lua` (crée les objets `LiveEvents` / `LiveUI` / `Decide`
   et construit tout le décor : guérite DOUANE, barrière, rue, bâtiments),
   `LiveBridge.server.lua` (mets URL + clé, **sans commiter la clé**) et `CustomsGame.server.lua`.
3. StarterPlayerScripts : `LiveClient.client.lua` (interface verticale complète,
   construite par code : carte laissez-passer, tampon animé, compteurs, top donateurs).
4. Nom de la ville : constante `NOM_VILLE` en haut de `Setup.server.lua` et de `LiveClient.client.lua`.
5. Publie le jeu et lance un serveur dont tu es le propriétaire : seul le créateur peut décider
   (touches Y/N ou boutons ACCEPTER / REFUSER à l'écran).

Notes :
- L'avatar TikTok ne peut pas s'afficher dans Roblox (images externes interdites) :
  la carte montre un carré avec l'initiale du pseudo.
- Les textes du chat passent par `TextService:FilterStringAsync` avant affichage,
  les liens sont retirés, la file est limitée à 200 visiteurs.

## 3. Diffusion (voir obs/OBS.md)

## Limites
- `tiktok-live-connector` est non officiel : il peut casser après une mise à jour de TikTok.
- Filtre les pseudos et messages (déjà un filtre minimal dans `relay/server.js`) pour respecter les règles Roblox.
- Le serveur Roblox ne doit pas dépasser les limites HttpService (~500 req/min).
