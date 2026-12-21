// Relais TikTok LIVE -> Roblox.
// Roblox (HttpService) interroge GET /events avec l'en-tête x-api-key.
import express from 'express';
import { WebcastPushConnection } from 'tiktok-live-connector';

const USERNAME = process.env.TIKTOK_USERNAME;
const API_KEY = process.env.API_KEY;
const PORT = process.env.PORT || 3000;
if (!USERNAME || !API_KEY) throw new Error('TIKTOK_USERNAME et API_KEY requis');

const MAX_QUEUE = 500;
const queue = [];
const state = { likes: 0, followers: 0, donors: {} }; // donors: pseudo -> diamants

// --- Filtre basique (à compléter) pour éviter les sanctions Roblox ---
const BANNED = ['http', 'www.', '.com', 'discord'];
const clean = (s = '') => {
  s = String(s).replace(/[\u0000-\u001f]/g, '').trim().slice(0, 80);
  return BANNED.some(w => s.toLowerCase().includes(w)) ? '' : s;
};

const push = ev => { queue.push({ ...ev, t: Date.now() }); if (queue.length > MAX_QUEUE) queue.shift(); };

function connect() {
  const live = new WebcastPushConnection(USERNAME);
  live.connect()
    .then(s => console.log('Connecté au live, room', s.roomId))
    .catch(e => { console.error('Connexion échouée:', e.message || e); setTimeout(connect, 10000); });

  live.on('chat', d => {
    const text = clean(d.comment);
    if (text) push({ type: 'chat', user: d.uniqueId, nick: d.nickname, avatar: d.profilePictureUrl, text });
  });

  live.on('gift', d => {
    // Les cadeaux "streakables" envoient plusieurs events : on ne compte qu'à la fin de la série
    if (d.giftType === 1 && !d.repeatEnd) return;
    const diamonds = (d.diamondCount || 0) * (d.repeatCount || 1);
    state.donors[d.uniqueId] = (state.donors[d.uniqueId] || 0) + diamonds;
    push({ type: 'gift', user: d.uniqueId, nick: d.nickname, gift: d.giftName, n: d.repeatCount || 1, diamonds });
    push({ type: 'leaderboard', top: Object.entries(state.donors).sort((a, b) => b[1] - a[1]).slice(0, 3) });
  });

  live.on('like', d => { state.likes = d.totalLikeCount; push({ type: 'like', total: d.totalLikeCount, user: d.uniqueId }); });
  live.on('follow', d => push({ type: 'follow', user: d.uniqueId }));
  live.on('share', d => push({ type: 'share', user: d.uniqueId }));
  live.on('streamEnd', () => { console.log('Live terminé, reconnexion...'); setTimeout(connect, 15000); });
  live.on('disconnected', () => setTimeout(connect, 10000));
}
connect();

const app = express();
app.use((req, res, next) => req.headers['x-api-key'] === API_KEY ? next() : res.sendStatus(401));
app.get('/events', (_, res) => res.json(queue.splice(0)));
app.get('/state', (_, res) => res.json(state));
app.listen(PORT, () => console.log('Relais sur le port', PORT));
