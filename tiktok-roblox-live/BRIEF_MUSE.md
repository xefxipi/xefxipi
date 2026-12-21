# Brief : jeu Roblox interactif TikTok LIVE ("La Douane")

## Objectif
Un jeu Roblox diffusé en TikTok LIVE (vertical 9:16) où l'audience joue via le chat, les cadeaux, les likes et les follows.
Concept : une douane de ville. Chaque spectateur qui écrit dans le chat devient un **visiteur** qui se présente à la barrière avec sa « raison de la visite ». Le streamer **accepte** ou **refuse**.

## Déjà fait (dans ce dossier)
- `relay/` : serveur Node qui lit le live TikTok (`tiktok-live-connector`) et expose `GET /events` (en-tête `x-api-key`). Il renvoie puis vide la file d'événements.
- `roblox/LiveBridge.server.lua` : interroge le relais toutes les 1,5 s et déclenche le BindableEvent `ServerStorage.LiveEvents`.
- `roblox/CustomsGame.server.lua` : file d'attente, 1 visiteur par pseudo, compteurs, gros cadeau (>= 100 diamants) = accepté d'office, décision du créateur via RemoteEvent `ReplicatedStorage.Decide` (Y = accepter, N = refuser).
- `roblox/LiveClient.client.lua` : reçoit les messages du serveur mais **n'affiche que des `print`** (TODO).
- `obs/OBS.md` : réglages de diffusion 1080x1920.

## Format des événements (JSON renvoyé par `/events`)
```json
{"type":"chat","user":"pseudo","nick":"Nom affiché","avatar":"https://...","text":"Allo","t":1700000000000}
{"type":"gift","user":"pseudo","nick":"...","gift":"Capybara","n":1,"diamonds":5}
{"type":"like","total":171593,"user":"pseudo"}
{"type":"follow","user":"pseudo"}
{"type":"share","user":"pseudo"}
{"type":"leaderboard","top":[["pseudo",2060],["pseudo2",1396],["pseudo3",1248]]}
```

## Messages serveur -> client (RemoteEvent `ReplicatedStorage.LiveUI`)
`visitor {user,text,avatar,job}` · `stamp {accepted,user}` · `stats {habitants,refuses,likes,objectif}` · `queue <nombre>` · `gift <event>` · `leaderboard <top3>` · `toast <texte>`

## À faire (priorité décroissante)
1. **Créer les objets Roblox** attendus : `BindableEvent` `LiveEvents` (ServerStorage), `RemoteEvent` `LiveUI` et `Decide` (ReplicatedStorage). Vérifier que `CustomsGame` crée bien `Decide` avant que le client l'attende (sinon le créer à la main).
2. **Décor** : poste de douane avec barrière, guérite « DOUANE », rue, quelques bâtiments. Style Roblox low-poly, couleurs vives.
3. **Interface client (ScreenGui) en vertical** :
   - bandeau rouge « EN DIRECT · LA DOUANE DE <NOM VILLE> » en haut ;
   - carte « LAISSEZ-PASSER » : photo/avatar, `@pseudo`, « Raison de la visite : "<text>" », « Métier demandé : <job> » ;
   - tampon animé **ACCEPTÉ** (vert) / **REFUSÉ** (rouge) avec `TweenService` ;
   - compteurs « X HABITANTS » et « Y REFUSÉS » ;
   - barre d'objectif de likes (`likes / objectif`) ;
   - bandeau jaune « ÉCRIS TA RAISON DANS LE CHAT » ;
   - classement « Top donateurs » (3 lignes) ;
   - toasts « X a suivi le créateur ».
4. **Personnage visiteur** : cloner un modèle R6, `BillboardGui` avec le pseudo, il marche jusqu'à la barrière, puis part (accepté) ou fait demi-tour (refusé). Avatar : si `avatar` ne charge pas, afficher un carré gris.
5. **Cadeaux** : mapper `gift` vers un effet (ex. « Capybara » -> modèle de capybara + texte « x1 »). Prévoir un effet par défaut pour les autres.
6. **Robustesse** : limiter la file à 200, ignorer les messages vides, ne jamais planter si le relais est injoignable (déjà un `pcall`).
7. **Modération** : ne pas afficher de liens ni d'insultes. Passer le texte par `TextService:FilterStringAsync` avant l'affichage (obligatoire pour la politique Roblox).

## Contraintes
- Allow HTTP Requests activé dans Game Settings > Security.
- Max ~500 requêtes HTTP/min par serveur Roblox (polling à 1,5 s = ok).
- Remplacer `URL` et `API_KEY` dans `LiveBridge.server.lua` par les vraies valeurs (ne pas commiter la clé).
- Le relais est non officiel (`tiktok-live-connector`) : prévoir qu'il puisse se déconnecter.

## Critères de réussite
- Quand quelqu'un écrit dans le chat du live, un visiteur apparaît à la barrière en moins de 3 secondes.
- Y/N fait apparaître le tampon et met à jour les compteurs.
- Un cadeau déclenche un effet visible à l'écran.
- L'écran est lisible en 1080x1920.
