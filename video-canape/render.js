// Rend la vidéo 1080x1920. Usage: node render.js  (après tts.py)
const { chromium } = require('playwright');
const { spawn, execFileSync } = require('child_process');
const fs = require('fs');
const FPS = 30, PAD = 0.35;
const name = process.argv[2] || '';   // moquette, vehicule, chantier ; vide = canapé
const script = require(`./script${name ? '-' + name : ''}.json`);
const audio = name ? `audio/${name}` : 'audio';
const durs = script.map((_, i) => +execFileSync('ffprobe', ['-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', `${audio}/s${i + 1}.wav`]) + PAD + (i === script.length - 1 ? 2 : 0));
const total = durs.reduce((a, b) => a + b);
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  await page.setContent('<canvas id="c" width="1080" height="1920"></canvas>');
  await page.addScriptTag({ path: 'scenes.js' });
  if (name) {
    await page.addScriptTag({ path: 'themes.js' });
    await page.evaluate(n => window.useTheme(n), name);
  }
  const args = ['-y', '-v', 'error', '-f', 'image2pipe', '-framerate', String(FPS), '-i', '-'];
  durs.forEach((_, i) => args.push('-i', `${audio}/s${i + 1}.wav`));
  const a = durs.map((d, i) => `[${i + 1}:a]apad=whole_dur=${d.toFixed(3)}[a${i}]`).join(';') +
    ';' + durs.map((_, i) => `[a${i}]`).join('') + `concat=n=${durs.length}:v=0:a=1,loudnorm=I=-14:TP=-1.5[a]`;
  args.push('-filter_complex', a, '-map', '0:v', '-map', '[a]', '-c:v', 'libx264', '-crf', '21', '-pix_fmt', 'yuv420p',
    '-c:a', 'aac', '-ar', '48000', '-b:a', '160k', '-movflags', '+faststart', `nettoyage-${name || 'canape'}-dakar.mp4`);
  const ff = spawn('ffmpeg', args, { stdio: ['pipe', 'inherit', 'inherit'] });
  let start = 0;
  for (let i = 0; i < durs.length; i++) {
    const end = start + durs[i];
    for (let f = Math.round(start * FPS); f < Math.round(end * FPS); f++) {
      const p = Math.min(1, (f / FPS - start) / durs[i]);
      const url = await page.evaluate(([i, p, s, g]) => window.draw(i, p, s, g), [i, p, script[i], f / FPS / total]);
      if (!ff.stdin.write(Buffer.from(url.split(',')[1], 'base64'))) await new Promise(r => ff.stdin.once('drain', r));
    }
    start = end;
  }
  ff.stdin.end();
  await new Promise(r => ff.on('close', r));
  await browser.close();
  console.log('OK', total.toFixed(1), 's');
})();
