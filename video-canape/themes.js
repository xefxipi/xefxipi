// Vidéos moquette, véhicule et fin de chantier (réutilisent les dessins de scenes.js)
function specks(n, x0, y0, w, h, show = () => true, a = 1) {
  for (let i = 0; i < n; i++) { const x = x0 + rnd(i + 3) * w, y = y0 + rnd(i + 5) * h; if (show(x, i)) dirt(i, x, y, a); }
}
function carpet(x, y, w, h, color = '#9f4f46') {
  box(x, y, w, h, 24, color);
  c.strokeStyle = 'rgba(255,255,255,.22)'; c.lineWidth = 7; c.lineCap = 'round';
  for (let i = 0; i < 420; i++) {
    const px = x + 20 + rnd(i) * (w - 40), py = y + 30 + rnd(i + 50) * (h - 45);
    c.beginPath(); c.moveTo(px, py); c.lineTo(px + rnd(i + 9) * 14 - 7, py - 20); c.stroke();
  }
}
function car(x, y, s) {
  c.save(); c.translate(x, y); c.scale(s, s);
  c.fillStyle = '#38bdf8'; c.beginPath(); c.moveTo(-270, -20); c.lineTo(-150, -190); c.lineTo(150, -190); c.lineTo(300, -20); c.fill();
  box(-440, -40, 880, 190, 80, '#2563eb');
  c.fillStyle = '#dbeafe'; c.beginPath(); c.moveTo(-210, -30); c.lineTo(-125, -155); c.lineTo(-15, -155); c.lineTo(-15, -30); c.fill();
  c.beginPath(); c.moveTo(15, -30); c.lineTo(15, -155); c.lineTo(125, -155); c.lineTo(230, -30); c.fill();
  for (const wx of [-260, 260]) { circle(wx, 150, 90, '#0f172a'); circle(wx, 150, 40, '#94a3b8'); }
  c.restore();
}
function seat(x, y, s) {
  c.save(); c.translate(x, y); c.scale(s, s);
  box(-90, -440, 180, 120, 45, '#475569', '#1e293b', 6);
  box(-200, -310, 400, 500, 90, '#64748b', '#1e293b', 8);
  box(-250, 150, 500, 190, 60, '#64748b', '#1e293b', 8);
  box(-110, -260, 220, 400, 40, '#7c8ba1');
  c.restore();
}
function room(clean, t) {
  box(90, 580, 900, 800, 30, '#e2e8f0');
  box(90, 1140, 900, 240, 30, '#a8a29e');
  c.strokeStyle = '#78716c'; c.lineWidth = 4;
  for (let x = 180; x < 990; x += 150) { c.beginPath(); c.moveTo(x, 1140); c.lineTo(x - 60, 1380); c.stroke(); }
  box(200, 690, 300, 300, 10, '#7dd3fc', '#475569', 14); box(345, 690, 10, 300, 0, '#475569');
  box(640, 760, 230, 380, 10, '#b45309', '#78350f', 10); circle(675, 960, 14, '#fde68a');
  c.save(); c.globalAlpha = 1 - clean;
  specks(70, 110, 1150, 860, 210, () => true, 1 - clean);
  for (let i = 0; i < 9; i++) circle(130 + rnd(i) * 800, 620 + rnd(i + 2) * 480, 14 + rnd(i + 4) * 30, ['#f8fafc', '#94a3b8', '#60a5fa'][i % 3]);
  for (let i = 0; i < 6; i++) box(130 + rnd(i + 20) * 780, 1180 + rnd(i + 30) * 150, 70, 35, 6, '#c2410c');
  c.restore();
  if (clean > .9) for (let i = 0; i < 8; i++) text('✦', 150 + rnd(i) * 780, 660 + rnd(i + 4) * 640, 40 + 40 * Math.abs(Math.sin(t * 9 + i)), '#facc15');
}
function nozzle(x, y, p, step) {                 // aspirateur / injecteur-extracteur
  box(x - 60, y - 340, 120, 340, 35, 'rgba(186,230,253,.3)', '#e0f2fe', 7);
  box(x - 120, y - 30, 240, 100, 28, '#1e3a8a', '#e0f2fe');
  for (let i = 0; i < 14; i++) {
    const k = (p * 14 + rnd(i)) % 1;
    circle(x - 35 + rnd(i + 1) * 70, lerp(y - 40, y - 310, k), 9, step === 2 ? '#8a5a24' : '#9ca3af');
    if (step === 2) drop(x + 60 + rnd(i + 2) * 60, lerp(y + 70, y + 180, k), 9);
  }
}
function dab(p, base) {                          // chiffon qui tamponne
  const k = Math.abs(Math.sin(p * 22));
  base(1 - ease((p - .65) / .35) * .6);
  box(370, 760 + k * 190, 340, 190, 45, '#fff', '#cbd5e1');
}
function end(icon, name, tagline) {
  return p => {
    const k = ease(p * 3);
    icon(p);
    for (let i = 0; i < 9; i++) text('✦', 130 + rnd(i) * 820, 260 + rnd(i + 4) * 540, 40 + 45 * Math.abs(Math.sin(p * 7 + i)), '#fde68a');
    text(name, W / 2, 940, 78, '#fff', 800, k);
    text('DAKAR', W / 2, 1080, 130, '#38bdf8', 900, k);
    text(tagline, W / 2, 1180, 42, '#cbd5e1', 600, k);
    pill('Réservez en ligne  →', W / 2, 1320, p * 4 - .6, '#16a34a', 52);
    text('nettoyagecanapedakar.com', W / 2, 1460, 52, '#fff', 800, p * 4 - 1);
    text('ou au 78 221 53 22', W / 2, 1560, 64, '#fde047', 800, p * 4 - 1.4);
  };
}
const steps = (p, names) => { const s = p < .3 ? 0 : p < .55 ? 1 : 2; pill(names[s], W / 2, 430, 1); return s; };

const themes = {
  moquette: [
    p => { title(p < .5 ? 'Elle a l’air propre…' : 'Vraiment ?', p < .5 ? p : p - .5, p < .5 ? '#7dd3fc' : '#fbbf24');
      carpet(90, 700, 900, 640);
      const x = lerp(250, 830, ease((p - .25) / .6));
      specks(90, 130, 740, 820, 560, px => px < x && p > .25);
      circle(x, 1000, 170, 'rgba(255,255,255,.12)', '#e2e8f0', 22); c.save(); c.translate(x + 120, 1120); c.rotate(.75); box(0, -25, 220, 50, 25, '#e2e8f0'); c.restore(); },
    p => { title('Entre les fibres', p); carpet(90, 800, 900, 460);
      specks(80, 130, 850, 820, 370, (x, i) => p > .1 + rnd(i) * .55);
      pill('Poussière', 320, 520, (p - .2) * 6, '#4b5563'); pill('Sable', 780, 620, (p - .4) * 6, '#a16207');
      pill('Miettes', 300, 1390, (p - .55) * 6, '#7c3f12'); pill('Taches anciennes', 740, 1390, (p - .75) * 6, '#9f1239'); },
    p => { title('En surface seulement', p); carpet(90, 800, 900, 520);
      const x = lerp(160, 920, ease(p / .6));
      specks(40, 130, 850, 820, 90, px => px > x); specks(60, 130, 1100, 820, 180);
      nozzle(x, 800, p, 0);
      pill('Au fond : saleté et odeurs', W / 2, 1430, (p - .55) * 7, '#b45309');
      if (p > .6) for (let i = 0; i < 5; i++) text('〰', 220 + i * 160, 1060 - ((p * 500 + i * 60) % 140), 70, '#bef264', 800, .85); },
    p => { const bad = p < .5; title(bad ? '✗  Ne frottez pas' : '✓  Tamponnez', bad ? p : p - .5, bad ? '#f87171' : '#4ade80');
      carpet(90, 640, 900, 730, '#c9a27e');
      if (bad) { stain(540, 1020, lerp(150, 330, ease(p / .45)), .8, 0); box(390 + Math.sin(p * 60) * 220, 870, 300, 170, 35, '#facc15', '#a16207');
        pill('La tache s’enfonce', W / 2, 1440, (p - .2) * 7, '#b91c1c'); }
      else { dab(p, k => stain(540, 1100, 180 * k, .8, 0)); pill('Chiffon propre et sec', W / 2, 1440, (p - .65) * 7, '#15803d'); } },
    p => { title('Nettoyage en profondeur', p, '#7dd3fc'); const s = steps(p, ['1. Aspiration à sec', '2. Brossage des fibres', '3. Injection-extraction']);
      carpet(90, 900, 900, 500);
      const x = s === 2 ? lerp(220, 860, ease((p - .58) / .4)) : 540 + Math.sin(p * 30) * 260;
      specks(70, 130, 950, 820, 400, px => s < 2 || px > x);
      if (s === 1) { box(x - 160, 830, 320, 90, 40, '#f59e0b'); for (let i = 0; i < 12; i++) box(x - 140 + i * 25, 910, 10, 55, 5, '#fef3c7'); }
      else nozzle(x, 910, p, s); },
    end(() => { carpet(230, 330, 620, 430); }, 'Nettoyage Moquette', 'Des fibres fraîches et propres'),
  ],
  vehicule: [
    p => { title(p < .55 ? 'Votre voiture…' : 'Et vos sièges ?', p < .55 ? p : p - .55, p < .55 ? '#7dd3fc' : '#fbbf24');
      if (p < .55) car(lerp(-500, 540, ease(p / .35)), 950, 1);
      else { seat(540, 1000, 1.05); specks(60, 370, 720, 340, 640, (x, i) => p > .6 + rnd(i) * .3); } },
    p => { title('Tout s’infiltre', p); seat(540, 1000, 1);
      specks(70, 370, 740, 340, 600, (x, i) => p > .1 + rnd(i) * .6);
      pill('Transpiration', 270, 520, (p - .1) * 6, '#0369a1'); pill('Poussière', 830, 620, (p - .3) * 6, '#4b5563');
      pill('Café', 190, 1300, (p - .5) * 6, '#7c3f12'); pill('Miettes', 880, 1380, (p - .65) * 6, '#a16207'); },
    p => { title('Les odeurs s’installent', p, '#bef264'); car(540, 1050, 1);
      circle(900, 540, 80, '#facc15');
      for (let i = 0; i < 8; i++) text('〰', 250 + i * 80, 830 - ((p * 700 + i * 90) % 300), 90, '#bef264', 800, .85);
      pill('Chaleur', 250, 540, (p - .1) * 6, '#c2410c'); pill('Le parfum masque seulement', W / 2, 1420, (p - .6) * 7, '#b45309'); },
    p => { title('✗  Ne détrempez pas', p, '#f87171'); seat(540, 1000, 1);
      for (let i = 0; i < 26; i++) drop(380 + rnd(i) * 320, 560 + ((p * 1600 + rnd(i + 6) * 800) % 800), 20);
      c.save(); c.globalAlpha = .5 * ease(p / .7); box(380, 720, 320, 620, 60, '#0ea5e9'); c.restore();
      pill('Mousse humide = mauvaises odeurs', W / 2, 1430, (p - .45) * 7, '#b91c1c'); },
    p => { title('Intérieur remis à neuf', p, '#7dd3fc'); const s = steps(p, ['1. Aspiration de l’habitacle', '2. Traitement des taches', '3. Injection-extraction']);
      seat(540, 1000, 1);
      const y = s === 2 ? lerp(800, 1350, ease((p - .58) / .4)) : 1000 + Math.sin(p * 30) * 180;
      specks(70, 370, 740, 340, 600, (x, i) => s < 2 || 740 + rnd(i + 5) * 600 > y);
      if (s === 1) { stain(540, 1100, 120, .9, 0); for (let i = 0; i < 14; i++) drop(460 + rnd(i) * 160, 880 + ((p * 1500 + i * 40) % 200), 12, '#a78bfa'); }
      else nozzle(540, y, p, s);
      pill('Sièges et tapis', W / 2, 1440, (p - .75) * 7, '#15803d'); },
    end(() => car(540, 560, .85), 'Nettoyage Véhicule', 'Sièges, tapis et intérieur comme neufs'),
  ],
  chantier: [
    p => { title(p < .5 ? 'Travaux terminés !' : 'Prêt à emménager ?', p < .5 ? p : p - .5, p < .5 ? '#4ade80' : '#fbbf24'); room(0, p); },
    p => { title('Des saletés partout', p); room(0, p);
      pill('Poussière de ciment', 330, 480, (p - .1) * 6, '#4b5563'); pill('Traces de peinture', 750, 1450, (p - .4) * 6, '#0369a1');
      pill('Résidus de colle', 330, 1450, (p - .65) * 6, '#7c3f12'); },
    p => { title('Balayer ne suffit pas', p, '#f87171'); room(0, p);
      const x = 540 + Math.sin(p * 22) * 300;
      c.save(); c.translate(x, 1230); c.rotate(.35); box(-14, -500, 28, 500, 12, '#92400e'); box(-90, -20, 180, 90, 20, '#facc15'); c.restore();
      for (let i = 0; i < 60; i++) circle(150 + rnd(i) * 780, 1250 - ((p * 900 + rnd(i + 2) * 500) % 500), 8 + rnd(i + 4) * 16, 'rgba(120,113,108,.55)');
      pill('La poussière retombe', W / 2, 1450, (p - .5) * 7, '#b45309'); },
    p => { title('Attention aux surfaces', p, '#fbbf24');
      box(110, 660, 860, 680, 20, '#cbd5e1', '#64748b', 10); box(535, 660, 10, 680, 0, '#64748b'); box(110, 995, 860, 10, 0, '#64748b');
      c.strokeStyle = '#475569'; c.lineWidth = 7;
      for (let i = 0; i < 7; i++) if (p > .15 + i * .09) { const x = 200 + rnd(i) * 650, y = 730 + rnd(i + 3) * 520; c.beginPath(); c.moveTo(x, y); c.lineTo(x + 130, y + 60); c.stroke(); }
      const x = 540 + Math.sin(p * 30) * 260; box(x - 110, 940, 220, 70, 10, '#94a3b8', '#334155'); box(x - 25, 1010, 50, 220, 20, '#dc2626');
      pill('Grattoirs et produits trop forts', W / 2, 1440, (p - .4) * 7, '#b91c1c'); },
    p => { title('Nettoyage fin de chantier', p, '#7dd3fc'); steps(p, ['1. Évacuer les petits déchets', '2. Aspirer la poussière', '3. Vitres, sanitaires et sols']);
      room(ease((p - .15) / .75), p); },
    end(() => { c.save(); c.translate(540, 550); c.scale(.55, .55); c.translate(-540, -980); room(1, 0); c.restore(); }, 'Nettoyage Chantier', 'Emménagez dans un espace propre'),
  ],
};
window.useTheme = name => {
  scenes.splice(0, scenes.length, ...themes[name]);
};
