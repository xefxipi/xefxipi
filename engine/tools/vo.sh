# tools/vo.sh — joins the Fish parts, trims long pauses, optional tempo -> vo/vo.wav
# usage: bash tools/vo.sh 1.00     (tempo factor: 1.00 if the raw voice is already 225-265 wpm)
T=${1:-1.00}
ls vo/p*.mp3 | sort -V > /tmp/parts.txt
ARGS=""; N=0; for f in $(cat /tmp/parts.txt); do ARGS="$ARGS -i $f"; N=$((N+1)); done
IN=""; for i in $(seq 0 $((N-1))); do IN="$IN[$i]"; done
ffmpeg -v error -y $ARGS -filter_complex "${IN}concat=n=$N:v=0:a=1,silenceremove=stop_periods=-1:stop_duration=0.35:stop_threshold=-42dB,atempo=$T,aresample=44100" vo/vo.wav
ffprobe -v error -show_entries format=duration -of csv=p=0 vo/vo.wav
