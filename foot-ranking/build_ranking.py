#!/usr/bin/env python3
"""Assemble un classement foot vertical 1080x1920 (format "Top 5 + voix off").
Usage: python3 build_ranking.py --voice out/voiceover.mp3 [--music music.mp3]
Place un clip par rang dans clips/ : rank5.mp4 ... rank1.mp4 (clips dont tu as les droits).
Durées par défaut calées sur voiceover.txt (~49 s) ; ajuste SEGMENTS après mesure de la voix."""
import argparse, subprocess, pathlib

# (rang, nom, durée en s) : intro 6s, 5 segments, outro 7s => ~79s
SEGMENTS = [(5, "ANDRES INIESTA", 7), (4, "XAVI", 7), (3, "RONALDINHO", 8), (2, "JOHAN CRUYFF", 8), (1, "LIONEL MESSI", 9)]
INTRO, OUTRO = 5, 5
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
W, H = 1080, 1920

def seg_cmd(src, rank, name, dur, out):
    vf = (f"scale=-2:{H}:force_original_aspect_ratio=increase,crop={W}:{H},fps=30,"
          f"drawbox=x=0:y=0:w={W}:h=260:color=black@0.55:t=fill,"
          f"drawtext=fontfile={FONT}:text='#{rank}':fontsize=170:fontcolor=#FFD400:x=60:y=50:borderw=6:bordercolor=black,"
          f"drawtext=fontfile={FONT}:text='{name}':fontsize=64:fontcolor=white:x=330:y=105:borderw=5:bordercolor=black")
    return ["ffmpeg","-y","-i",str(src),"-t",str(dur),"-an","-vf",vf,"-c:v","libx264","-preset","veryfast","-crf","20","-pix_fmt","yuv420p",str(out)]

STATS = {5: "LE MAGICIEN", 4: "767 MATCHS", 3: "BALLON DOR 2005", 2: "LA REVOLUTION", 1: "672 BUTS"}
COLORS = {5: "#0b2a6f", 4: "#7a0f2e", 3: "#0b2a6f", 2: "#7a0f2e", 1: "#a8851a"}

def fallback_seg(rank, name, dur, out):
    """Segment 100% graphique (aucun clip fourni) : fond anime + rang + nom + stat cle."""
    big = f"drawtext=fontfile={FONT}:text='#{rank}':fontsize=520:fontcolor=white@0.18:x=(w-text_w)/2:y=300+20*sin(t*2)"
    nm = f"drawtext=fontfile={FONT}:text='{name}':fontsize=96:fontcolor=white:x=(w-text_w)/2:y=860:borderw=6:bordercolor=black"
    st = f"drawtext=fontfile={FONT}:text='{STATS[rank]}':fontsize=70:fontcolor=#FFD400:x=(w-text_w)/2:y=1010:borderw=5:bordercolor=black:alpha='min(1,t*2)'"
    bar = f"drawbox=x=0:y=1800:w='{W}*t/{dur}':h=24:color=#FFD400:t=fill"
    vf = ",".join([big, nm, st, bar])
    return ["ffmpeg","-y","-f","lavfi","-i",f"color=c={COLORS[rank]}:s={W}x{H}:d={dur}:r=30","-vf",vf,"-c:v","libx264","-preset","veryfast","-pix_fmt","yuv420p",str(out)]

def card(text, dur, out):
    vf = f"drawtext=fontfile={FONT}:text='{text}':fontsize=90:fontcolor=white:x=(w-text_w)/2:y=(h-text_h)/2:borderw=6:bordercolor=black"
    return ["ffmpeg","-y","-f","lavfi","-i",f"color=c=#0a1a4a:s={W}x{H}:d={dur}:r=30","-vf",vf,"-c:v","libx264","-pix_fmt","yuv420p",str(out)]

def main():
    ap = argparse.ArgumentParser(); ap.add_argument("--voice", required=True); ap.add_argument("--music")
    a = ap.parse_args(); tmp = pathlib.Path("out/tmp"); tmp.mkdir(parents=True, exist_ok=True)
    parts = []
    subprocess.run(card("TOP 5 BARCA", INTRO, tmp/"intro.mp4"), check=True); parts.append(tmp/"intro.mp4")
    for rank, name, dur in SEGMENTS:
        o = tmp/f"s{rank}.mp4"; src = pathlib.Path(f"clips/rank{rank}.mp4")
        subprocess.run(seg_cmd(src, rank, name, dur, o) if src.exists() else fallback_seg(rank, name, dur, o), check=True); parts.append(o)
    subprocess.run(card("TON NUMERO 1 ?", OUTRO, tmp/"outro.mp4"), check=True); parts.append(tmp/"outro.mp4")
    lst = tmp/"list.txt"; lst.write_text("".join(f"file '{p.resolve()}'\n" for p in parts))
    subprocess.run(["ffmpeg","-y","-f","concat","-safe","0","-i",str(lst),"-c","copy",str(tmp/"video.mp4")], check=True)
    cmd = ["ffmpeg","-y","-i",str(tmp/"video.mp4"),"-i",a.voice]
    if a.music:
        cmd += ["-i",a.music,"-filter_complex","[2:a]volume=0.12[m];[1:a][m]amix=inputs=2:duration=first[a]","-map","0:v","-map","[a]"]
    else:
        cmd += ["-map","0:v","-map","1:a"]
    cmd += ["-c:v","copy","-c:a","aac","-shortest","out/final.mp4"]
    subprocess.run(cmd, check=True); print("OK -> out/final.mp4")

if __name__ == "__main__": main()
