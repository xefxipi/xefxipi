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
2. ServerStorage : un `BindableEvent` nommé `LiveEvents`.
3. ReplicatedStorage : un `RemoteEvent` nommé `LiveUI`.
4. ServerScriptService : `LiveBridge.server.lua` (mets URL + clé) et `CustomsGame.server.lua`.
5. StarterPlayerScripts : `LiveClient.client.lua`, puis construis l'UI et le décor (douane, barrière, PNJ).
6. Publie le jeu et lance un serveur dont tu es le propriétaire : seul le créateur peut décider (touches Y/N).

## 3. Diffusion (voir obs/OBS.md)

## Limites
- `tiktok-live-connector` est non officiel : il peut casser après une mise à jour de TikTok.
- Filtre les pseudos et messages (déjà un filtre minimal dans `relay/server.js`) pour respecter les règles Roblox.
- Le serveur Roblox ne doit pas dépasser les limites HttpService (~500 req/min).
