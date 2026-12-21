#!/usr/bin/env bash
# tools/setup.sh — one-time install of the vendored libs (Three.js r181 + GSAP), per §3 of the master prompt.
# usage (from the project root):  bash tools/setup.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
( cd "$TMP" && npm init -y >/dev/null && npm i three@0.181.0 gsap >/dev/null )
NM="$TMP/node_modules"
V="$ROOT/assets/vendor"
mkdir -p "$V/three/build" "$V/three/addons" "$ROOT/assets/fonts" "$ROOT/cover/34/assets" "$ROOT/cover/916/assets" "$ROOT/assets/models" "$ROOT/assets/audio" "$ROOT/vo" "$ROOT/renders"
cp "$NM/three/build/three.module.js" "$NM/three/build/three.core.js" "$V/three/build/"
J="$NM/three/examples/jsm"
for f in environments/RoomEnvironment.js loaders/GLTFLoader.js utils/BufferGeometryUtils.js \
  postprocessing/EffectComposer.js postprocessing/RenderPass.js postprocessing/GTAOPass.js postprocessing/OutputPass.js \
  postprocessing/Pass.js postprocessing/ShaderPass.js postprocessing/MaskPass.js \
  shaders/CopyShader.js shaders/GTAOShader.js shaders/PoissonDenoiseShader.js shaders/OutputShader.js math/SimplexNoise.js; do
  mkdir -p "$V/three/addons/$(dirname "$f")"; cp "$J/$f" "$V/three/addons/$f"
done
# RoundedBoxGeometry must sit at the ROOT of addons/ (the engine imports it from there)
cp "$J/geometries/RoundedBoxGeometry.js" "$V/three/addons/RoundedBoxGeometry.js"
cp "$NM/gsap/dist/gsap.min.js" "$V/gsap.min.js"
cp "$NM/gsap/dist/gsap.min.js" "$ROOT/cover/34/assets/gsap.min.js"
cp "$NM/gsap/dist/gsap.min.js" "$ROOT/cover/916/assets/gsap.min.js"
# Montserrat variable (OFL)
if [ ! -s "$ROOT/assets/fonts/Montserrat.ttf" ]; then
  curl -fsSL -o "$ROOT/assets/fonts/Montserrat.ttf" "https://github.com/google/fonts/raw/main/ofl/montserrat/Montserrat%5Bwght%5D.ttf" \
    || echo "WARN: Montserrat download failed — put Montserrat.ttf in assets/fonts/ by hand"
fi
cp "$ROOT/assets/fonts/Montserrat.ttf" "$ROOT/cover/34/assets/" 2>/dev/null || true
cp "$ROOT/assets/fonts/Montserrat.ttf" "$ROOT/cover/916/assets/" 2>/dev/null || true
echo "vendor ready in $V"
