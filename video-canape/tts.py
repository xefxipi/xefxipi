# Voix off Fish Audio (modèle gratuit s2.1-pro-free), un WAV par scène. Usage: python3 tts.py
# Hors environnement avec proxy, définir FISH_API_KEY.
import json, os, urllib.request
import sys
args = sys.argv[1:]   # ex. "python3 tts.py moquette 6" : vidéo et scène, toutes deux facultatives
name = args.pop(0) if args and not args[0].isdigit() else ""
only = [int(x) for x in args]
suffix, out = (f"-{name}", f"audio/{name}") if name else ("", "audio")
os.makedirs(out, exist_ok=True)
for i, text in enumerate(json.load(open(f"script{suffix}.json"))):
    if only and i + 1 not in only: continue
    req = urllib.request.Request("https://api.fish.audio/v1/tts",
        data=json.dumps({"text": text, "reference_id": "588134063cd047ffafc43114f3f26746", "format": "wav"}).encode(),
        headers={"Authorization": "Bearer " + os.environ.get("FISH_API_KEY", "dummy"),
                 "Content-Type": "application/json", "model": "s2.1-pro-free"})
    open(f"{out}/s{i+1}.wav", "wb").write(urllib.request.urlopen(req).read())
