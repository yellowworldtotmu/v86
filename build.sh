#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

OUT=public
RAW=https://raw.githubusercontent.com/copy/v86/master
RELEASE=https://github.com/copy/v86/releases/download/latest
XTERM=https://cdn.jsdelivr.net/npm/xterm@5.2.1
BUNDLE=https://v86-emulator-dc7w9o.freebuff.site/build/v86_all.js

rm -rf "$OUT"
mkdir -p "$OUT/build" "$OUT/bios" "$OUT/images"

echo "Downloading page files"
curl -fsSL -o "$OUT/index.html" "$RAW/index.html"
curl -fsSL -o "$OUT/v86.css" "$RAW/v86.css"
curl -fsSL -o "$OUT/manifest.json" "$RAW/manifest.json"
curl -fsSL -o "$OUT/192.png" "https://copy.sh/v86/192.png"

echo "Removing rows for systems without a local image"
awk 'BEGIN { while ((getline line < "profiles.txt") > 0) keep[line] = 1 }
{
    if (match($0, /\?profile=[A-Za-z0-9_\/-]+/)) {
        id = substr($0, RSTART + 9, RLENGTH - 9)
        if (!(id in keep)) next
    }
    print
}' "$OUT/index.html" > "$OUT/index.tmp"
mv "$OUT/index.tmp" "$OUT/index.html"

echo "Downloading browser bundle"
curl -fsSL -o "$OUT/build/v86_all.js" "$BUNDLE"

echo "Downloading wasm"
curl -fsSL -o "$OUT/build/v86.wasm" "$RELEASE/v86.wasm"
curl -fsSL -o "$OUT/build/v86-fallback.wasm" "$RELEASE/v86-fallback.wasm"

echo "Downloading xterm.js"
curl -fsSL -o "$OUT/build/xterm.js" "$XTERM/lib/xterm.min.js"
curl -fsSL -o "$OUT/build/xterm.css" "$XTERM/css/xterm.css"

echo "Downloading BIOS"
curl -fsSL -o "$OUT/bios/seabios.bin" "$RAW/bios/seabios.bin"
curl -fsSL -o "$OUT/bios/vgabios.bin" "$RAW/bios/vgabios.bin"

echo "Downloading disk images"
while IFS= read -r name; do
    [ -z "$name" ] && continue
    curl -fsSL -o "$OUT/images/$name" "https://i.copy.sh/$name"
done < images.txt

echo "Done. Deploy the folder: $OUT"
