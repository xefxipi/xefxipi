const c = document.getElementById('c').getContext('2d');
const W = 1080, H = 1920;
const clamp = x => Math.max(0, Math.min(1, x));
const ease = x => { x = clamp(x); return x * x * (3 - 2 * x); };
const lerp = (a, b, k) => a + (b - a) * k;
const rnd = i => { const s = Math.sin(i * 127.1) * 43758.5453; return s - Math.floor(s); };

function box(x, y, w, h, r, fill, stroke, lw = 4) {
  c.beginPath(); c.roundRect(x, y, w, h, r);
  if (fill) { c.fillStyle = fill; c.fill(); }
  if (stroke) { c.strokeStyle = stroke; c.lineWidth = lw; c.stroke(); }
}
function circle(x, y, r, fill, stroke, lw = 4) {
  c.beginPath(); c.arc(x, y, Math.max(0, r), 0, 7);
  if (fill) { c.fillStyle = fill; c.fill(); }
  if (stroke) { c.strokeStyle = stroke; c.lineWidth = lw; c.stroke(); }
}
function text(s, x, y, size = 60, color = '#fff', weight = 800, a = 1) {
  c.save(); c.globalAlpha = clamp(a); c.fillStyle = color; c.textAlign = 'center';
  c.font = `${weight} ${size}px Poppins, Montserrat, Inter, sans-serif`;
  c.fillText(s, x, y); c.restore();
}
function title(s, p, color = '#fff') {
  const k = ease(p * 6);
  text(s, W / 2, 300 + (1 - k) * 50, 76, color, 800, k);
}
function pill(s, x, y, k, bg = '#0ea5e9', size = 42) {
  if (k <= 0) return;
  c.save(); c.globalAlpha = ease(k);
  c.font = `800 ${size}px Poppins, sans-serif`;
  const w = c.measureText(s).width + 70;
  box(x - w / 2, y - 45, w, 90, 45, bg);
  text(s, x, y + size / 3, size, '#fff', 800, ease(k));
  c.restore();
}
function sofa(x, y, s, color = '#c9b79c') {
  c.save(); c.translate(x, y); c.scale(s, s);
  box(-370, -260, 740, 300, 60, color, '#7c6a52', 6);          // dossier
  box(-440, -90, 140, 300, 60, color, '#7c6a52', 6);           // accoudoirs
  box(300, -90, 140, 300, 60, color, '#7c6a52', 6);
  box(-310, 0, 305, 140, 35, color, '#7c6a52', 6);             // coussins
  box(5, 0, 305, 140, 35, color, '#7c6a52', 6);
  box(-320, 135, 640, 75, 20, '#a8957a');
  box(-360, 205, 40, 55, 8, '#4a3b2a'); box(320, 205, 40, 55, 8, '#4a3b2a');
  c.restore();
}
function drop(x, y, r, color = '#38bdf8') {
  c.fillStyle = color; c.beginPath(); c.moveTo(x, y - r * 1.8);
  c.quadraticCurveTo(x + r * 1.3, y, x, y + r); c.quadraticCurveTo(x - r * 1.3, y, x, y - r * 1.8); c.fill();
}
function stain(x, y, r, fill, ring) {
  c.save(); c.translate(x, y); c.scale(1, .42);
  if (fill > 0) { c.globalAlpha = fill; circle(0, 0, r, '#5b6f86'); }
  if (ring > 0) { c.globalAlpha = ring; circle(0, 0, r, null, '#8a5a24', 22); }
  c.restore();
}
function fabric(y, t) {                      // coupe : tissu + mousse
  box(70, y + 70, 940, 420, 30, '#e7c873');
  for (let i = 0; i < 90; i++) circle(100 + rnd(i) * 880, y + 130 + rnd(i + 99) * 330, 8 + rnd(i + 7) * 20, '#d3b057');
  c.strokeStyle = '#c9b79c'; c.lineWidth = 26; c.lineCap = 'round';
  for (let x = 90; x < 1000; x += 46) { c.beginPath(); c.arc(x + 14, y + 70, 30, Math.PI, 0); c.stroke(); }
  text('MOUSSE', 200, y + 455, 36, '#6b5316');
}
function dirt(i, x, y, a = 1) {
  c.save(); c.globalAlpha = a;
  circle(x, y, 10 + rnd(i) * 9, ['#6b7280', '#c2410c', '#7c3f12', '#a16207'][i % 4]); c.restore();
}

const scenes = [
  (p) => {   // 1. le problème
    title(p < .55 ? "Juste de l'eau…" : 'Une auréole ?!', p < .55 ? p : p - .55, p < .55 ? '#7dd3fc' : '#fbbf24');
    const z = 1 + ease((p - .6) / .4) * .25;
    sofa(W / 2 + (z - 1) * 620, 1000, 1.05 * z);
    const sx = W / 2 - 165 * z + (z - 1) * 620, sy = 1000 + 55 * z;
    const fall = clamp((p - .06) / .14);
    if (fall > 0 && fall < 1) drop(sx, lerp(450, sy, fall * fall), 42);
    stain(sx, sy, 125 * z * ease((p - .2) / .15), p > .2 ? lerp(.6, 0, ease((p - .48) / .2)) : 0, ease((p - .55) / .15));
    pill('APRÈS SÉCHAGE', W / 2, 1420, (p - .55) * 6, '#b45309');
  },
  (p) => {   // 2. sous la surface
    title('Sous la surface', p); fabric(800, p);
    for (let i = 0; i < 46; i++) dirt(i, 120 + rnd(i + 3) * 840, 920 + rnd(i + 5) * 300, ease((p - .15 - rnd(i) * .5) * 6));
    pill('Poussière & sable', 320, 520, (p - .38) * 6, '#4b5563');
    pill('Transpiration', 780, 620, (p - .56) * 6, '#0369a1');
    pill('Bissap', 300, 1430, (p - .70) * 6, '#9f1239');
    pill('Café', 760, 1430, (p - .82) * 6, '#7c3f12');
  },
  (p) => {   // 3. migration
    title(p < .72 ? "L'eau déplace la saleté" : "Voilà l'auréole !", p < .72 ? p : p - .72, p < .72 ? '#fff' : '#fbbf24');
    fabric(800, p);
    const wet = ease(p / .2) * (1 - ease((p - .55) / .2));
    c.save(); c.globalAlpha = wet * .55; box(270, 860, 540, 390, 160, '#38bdf8'); c.restore();
    if (p < .2) for (let i = 0; i < 7; i++) drop(350 + i * 63, lerp(450, 830, clamp(p / .18 - rnd(i) * .3)), 22);
    const m = ease((p - .28) / .4);
    for (let i = 0; i < 36; i++) {
      const x0 = 340 + rnd(i + 3) * 400, side = i % 2 ? 275 : 805;
      dirt(i, lerp(x0, side + rnd(i + 8) * 40 - 20, m), lerp(930 + rnd(i + 5) * 280, 880 + rnd(i + 2) * 60, m));
    }
    if (p > .5 && p < .85) for (let i = 0; i < 5; i++) {
      const y = 830 - ((p * 900 + i * 70) % 300);
      text('↑', 340 + i * 100, y, 90, '#7dd3fc', 800, .8);
    }
    pill('BORD', 280, 720, (p - .68) * 8, '#b45309'); pill('BORD', 800, 720, (p - .68) * 8, '#b45309');
    pill('La saleté reste sur le contour', W / 2, 1430, (p - .76) * 8, '#b45309');
  },
  (p) => {   // 4. l'erreur à éviter
    const bad = p < .55;
    title(bad ? '✗  Ne frottez pas' : '✓  Tamponnez', bad ? p : p - .55, bad ? '#f87171' : '#4ade80');
    box(90, 620, 900, 750, 50, '#c9b79c');
    if (bad) {
      const r = lerp(130, 330, ease(p / .5));
      stain(540, 1000, r, .3, .9);
      const x = 540 + Math.sin(p * 55) * 230;
      box(x - 150, 850, 300, 170, 35, '#facc15', '#a16207'); box(x - 150, 850, 300, 55, 25, '#16a34a');
      pill('La tache s’agrandit', W / 2, 1470, (p - .2) * 7, '#b91c1c');
    } else {
      const k = Math.abs(Math.sin((p - .55) * 22));
      stain(540, 1100, 170 * (1 - ease((p - .65) / .35) * .6), .7, 0);
      box(370, 760 + k * 190, 340, 190, 45, '#fff', '#cbd5e1');
      pill('Chiffon propre et sec', W / 2, 1470, (p - .65) * 7, '#15803d');
    }
  },
  (p) => {   // 5. injection-extraction
    title('Injection-extraction', p, '#7dd3fc');
    const step = p < .25 ? 0 : p < .42 ? 1 : 2;
    pill(['1. Aspiration à sec', '2. Traitement de la tache', '3. Injecter + aspirer'][step], W / 2, 420, 1);
    fabric(1000, p);
    const x = step === 2 ? lerp(200, 880, ease((p - .48) / .48)) : 540 + Math.sin(p * 30) * 260;
    for (let i = 0; i < 44; i++) {
      const dx = 120 + rnd(i + 3) * 840;
      if (step < 2 || dx > x) dirt(i, dx, 1130 + rnd(i + 5) * 280);
    }
    if (step === 1) { c.save(); c.globalAlpha = .7; stain(540, 1075, 200, .9, 0); c.restore(); }
    box(x - 75, 560, 150, 400, 40, 'rgba(186,230,253,.25)', '#e0f2fe', 7);
    box(x - 140, 940, 280, 110, 30, '#1e3a8a', '#e0f2fe');
    for (let i = 0; i < 16; i++) {
      const k = (p * 14 + rnd(i)) % 1;
      if (step === 2) {
        circle(x - 45 + rnd(i + 1) * 40, lerp(930, 580, k), 11, '#8a5a24');    // eau sale qui monte
        drop(x + 90 + rnd(i + 2) * 60, lerp(1050, 1300, k), 9);                // produit injecté
      } else if (step === 0) circle(x - 50 + rnd(i + 1) * 100, lerp(930, 580, k), 8, '#9ca3af');
      else drop(x - 60 + rnd(i + 1) * 120, lerp(1055, 1110, k), 11, '#a78bfa');
    }
    if (step === 2) pill('Eau et résidus aspirés', W / 2, 1480, (p - .6) * 7, '#8a5a24');
  },
  (p) => {   // 6. appel à l'action
    const k = ease(p * 3);
    sofa(W / 2, 580, .95 * k + .05, '#e8ddc9');
    for (let i = 0; i < 9; i++) text('✦', 130 + rnd(i) * 820, 260 + rnd(i + 4) * 540, 40 + 45 * Math.abs(Math.sin(p * 7 + i)), '#fde68a');
    text('Nettoyage Canapé', W / 2, 960, 92, '#fff', 800, k);
    text('DAKAR', W / 2, 1090, 130, '#38bdf8', 900, k);
    text('Votre canapé comme neuf, à domicile', W / 2, 1185, 42, '#cbd5e1', 600, k);
    pill('Réservez en ligne  →', W / 2, 1320, p * 4 - .6, '#16a34a', 52);
    text('nettoyagecanapedakar.com', W / 2, 1460, 52, '#fff', 800, p * 4 - 1);
    text('ou au 78 221 53 22', W / 2, 1560, 64, '#fde047', 800, p * 4 - 1.4);
  },
];

// sous-titres : le texte de la voix, découpé en petits groupes
function caption(s, p) {
  const words = s.replace(/ ([!?:])/g, '\u00a0$1').split(' '), groups = [];
  for (let i = 0; i < words.length; i += 4) groups.push(words.slice(i, i + 4).join(' '));
  let total = s.length, acc = 0, g = groups[groups.length - 1];
  for (const x of groups) { acc += x.length + 1; if (p * total < acc) { g = x; break; } }
  c.font = '800 46px Poppins, sans-serif';
  const w = c.measureText(g).width + 60;
  box(W / 2 - w / 2, 1540, w, 90, 24, 'rgba(0,0,0,.65)');
  text(g, W / 2, 1602, 46, '#fde047');
}

window.draw = (i, p, spoken, progress) => {
  const bg = c.createRadialGradient(540, 900, 100, 540, 900, 1300);
  bg.addColorStop(0, '#12305c'); bg.addColorStop(1, '#050b18');
  c.fillStyle = bg; c.fillRect(0, 0, W, H);
  text('NETTOYAGE CANAPÉ DAKAR', W / 2, 130, 36, '#7dd3fc');
  scenes[i](p);
  if (i < 5) caption(spoken, p);
  box(0, 0, W * progress, 12, 0, '#38bdf8');
  return document.getElementById('c').toDataURL('image/jpeg', .92);
};
