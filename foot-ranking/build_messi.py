#!/usr/bin/env python3
"""Video 9:16 "histoire d'un joueur annee par annee" : voix off par scene + photos + sous-titres mot par mot.
Usage : python3 build_messi.py            (photos dans photos/01.jpg ... 15.jpg ; absentes => carte graphique)
Prerequis : ffmpeg (libass), Pillow. Voix : cle fish.audio injectee (header Authorization)."""
import json, pathlib, re, subprocess, urllib.request, urllib.error, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

W, H, GAP = 1080, 1920, 0.10
VOICE = "d704cf8f1216490cbfbed89955f0e938"
MODEL = os.environ.get("FISH_MODEL", "s2.1-pro-free")   # "s1" si credits API
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
LABELS = ["MESSI","2006","2007","2008","2009","2010","2011","2012","2014","2015","2017","2019","2021","672 BUTS","TON AVIS ?"]
OUT = pathlib.Path("out"); (OUT/"vo").mkdir(parents=True, exist_ok=True); (OUT/"seg").mkdir(exist_ok=True)

def run(cmd): subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
def dur(p): return float(subprocess.check_output(["ffprobe","-v","error","-show_entries","format=duration","-of","csv=p=0",str(p)]))

def tts(text, out):
    if out.exists(): return
    req = urllib.request.Request("https://api.fish.audio/v1/tts", data=json.dumps(
        {"text": text, "reference_id": VOICE, "format": "mp3", "prosody": {"speed": 1.05}}).encode(),
        headers={"Authorization": "Bearer x", "Content-Type": "application/json", "model": MODEL})
    out.write_bytes(urllib.request.urlopen(req).read())

def still(i, label):
    img = None
    for ext in ("jpg","jpeg","png","webp"):
        p = pathlib.Path(f"photos/{i+1:02d}.{ext}")
        if p.exists(): img = Image.open(p).convert("RGB"); break
    canvas = Image.new("RGB", (W, H), "black")
    if img:
        bg = img.copy(); s = max(W/bg.width, H/bg.height)
        bg = bg.resize((int(bg.width*s), int(bg.height*s))).crop((0,0,W,H)) if False else bg.resize((int(bg.width*s)+1, int(bg.height*s)+1))
        l, t = (bg.width-W)//2, (bg.height-H)//2
        canvas = bg.crop((l, t, l+W, t+H)).filter(ImageFilter.GaussianBlur(40)).point(lambda v: int(v*0.45))
        s = min(W/img.width, H/img.height); fg = img.resize((int(img.width*s), int(img.height*s)))
        canvas.paste(fg, ((W-fg.width)//2, (H-fg.height)//2))
    else:
        d = ImageDraw.Draw(canvas)
        for y in range(H):
            c = int(20 + 60*y/H); d.line([(0,y),(W,y)], fill=(10, c//2, 70+c))
        size = 330
        f = ImageFont.truetype(FONT, size)
        while d.textlength(label, font=f) > W - 300: size -= 10; f = ImageFont.truetype(FONT, size)
        d.text((W/2, H*0.38), label, font=f, fill=(255,212,0), anchor="mm", stroke_width=10, stroke_fill="black")
    p = OUT/"seg"/f"{i:02d}.png"; canvas.save(p); return p

def ass_time(t): return f"{int(t//3600)}:{int(t%3600//60):02d}:{t%60:05.2f}"

def main():
    lines = [l.strip() for l in pathlib.Path("voiceover.txt").read_text(encoding="utf8").splitlines() if l.strip()]
    assert len(lines) == len(LABELS), (len(lines), len(LABELS))
    t0, events, wavs, clips = 0.0, [], [], []
    run(["ffmpeg","-y","-f","lavfi","-i","anullsrc=r=44100:cl=mono","-t",str(GAP),str(OUT/"gap.wav")])
    for i, line in enumerate(lines):
        mp3 = OUT/"vo"/f"{i:02d}.mp3"; tts(line, mp3)
        wav = OUT/"vo"/f"{i:02d}.wav"; run(["ffmpeg","-y","-i",str(mp3),"-af","silenceremove=start_periods=1:start_threshold=-45dB:stop_periods=-1:stop_duration=0.18:stop_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse","-ar","44100","-ac","1",str(wav)])
        d = dur(wav); seg = d + GAP; wavs += [wav, OUT/"gap.wav"]
        words = line.replace(":", "").split(); weights = [len(w)+1 for w in words]; tot = sum(weights); a = t0 + 0.05
        for w, wt in zip(words, weights):
            b = a + (d-0.05)*wt/tot; events.append((a, b, w.upper())); a = b
        png = still(i, LABELS[i]); clip = OUT/"seg"/f"{i:02d}.mp4"; frames = int(seg*30)+1
        run(["ffmpeg","-y","-loop","1","-i",str(png),"-vf",f"zoompan=z='min(1+0.0008*on,1.10)':d={frames}:s={W}x{H}:fps=30,format=yuv420p",
             "-t",f"{seg:.3f}","-c:v","libx264","-preset","veryfast",str(clip)])
        clips.append(clip); t0 += seg
    (OUT/"v.txt").write_text("".join(f"file '{c.resolve()}'\n" for c in clips))
    (OUT/"a.txt").write_text("".join(f"file '{w.resolve()}'\n" for w in wavs))
    run(["ffmpeg","-y","-f","concat","-safe","0","-i",str(OUT/"v.txt"),"-c","copy",str(OUT/"video.mp4")])
    run(["ffmpeg","-y","-f","concat","-safe","0","-i",str(OUT/"a.txt"),"-c:a","aac",str(OUT/"voice_full.m4a")])
    ass = ("[Script Info]\nScriptType: v4.00+\nPlayResX: 1080\nPlayResY: 1920\n[V4+ Styles]\n"
           "Format: Name,Fontname,Fontsize,PrimaryColour,OutlineColour,BackColour,Bold,BorderStyle,Outline,Shadow,Alignment,MarginL,MarginR,MarginV\n"
           "Style: W,DejaVu Sans,92,&H00FFFFFF,&H00000000,&H00000000,1,1,8,0,5,40,40,0\n[Events]\n"
           "Format: Layer,Start,End,Style,Text\n" + "".join(f"Dialogue: 0,{ass_time(a)},{ass_time(b)},W,{{\\fs{min(92, int(960/(0.68*len(w))))}}}{w}\n" for a,b,w in events))
    (OUT/"subs.ass").write_text(ass, encoding="utf8")
    run(["ffmpeg","-y","-i",str(OUT/"video.mp4"),"-i",str(OUT/"voice_full.m4a"),"-vf",f"ass={OUT/'subs.ass'}",
         "-map","0:v","-map","1:a","-c:v","libx264","-preset","veryfast","-crf","20","-c:a","aac","-shortest",str(OUT/"final_messi.mp4")])
    print("OK ->", OUT/"final_messi.mp4", f"({t0:.1f}s)")
if __name__ == "__main__": main()
