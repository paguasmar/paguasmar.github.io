#!/usr/bin/env bash
# Render an SVG file to a crisp 2x retina PNG using headless Google Chrome.
# Usage:
#   render_svg.sh <input.svg> <output.png> [width] [height]
# Example:
#   .cursor/skills/write-case-study/scripts/render_svg.sh /tmp/arch.svg imgs/case-studies/my-study/arch.png 1024 560

set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <input.svg> <output.png> [width] [height]" >&2
  exit 1
fi

INPUT_SVG="$1"
OUTPUT_PNG="$2"
WIDTH="${3:-1024}"
HEIGHT="${4:-560}"

if [[ ! -f "$INPUT_SVG" ]]; then
  echo "Error: input SVG not found: $INPUT_SVG" >&2
  exit 1
fi

CHROME_BIN="${CHROME_BIN:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
if [[ ! -x "$CHROME_BIN" ]]; then
  echo "Error: Chrome binary not found at: $CHROME_BIN (override with CHROME_BIN=...)" >&2
  exit 1
fi

mkdir -p "$(dirname "$OUTPUT_PNG")"

TMP_HTML="$(mktemp /tmp/render_svg_XXXXXX.html)"
trap 'rm -f "$TMP_HTML"' EXIT

cat > "$TMP_HTML" <<EOF
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8" />
<style>
  * { margin: 0; padding: 0; box-sizing: border-box; }
  html, body { width: ${WIDTH}px; height: ${HEIGHT}px; overflow: hidden; background: #ffffff; }
  svg { display: block; width: ${WIDTH}px; height: ${HEIGHT}px; }
</style>
</head>
<body>
$(cat "$INPUT_SVG")
</body>
</html>
EOF

"$CHROME_BIN" \
  --headless=new \
  --disable-gpu \
  --hide-scrollbars \
  --force-device-scale-factor=2 \
  --window-size="${WIDTH},${HEIGHT}" \
  --screenshot="$OUTPUT_PNG" \
  "file://${TMP_HTML}" >/dev/null 2>&1

if [[ ! -f "$OUTPUT_PNG" ]]; then
  echo "Error: failed to produce PNG at $OUTPUT_PNG" >&2
  exit 1
fi

echo "Rendered 2x PNG: $OUTPUT_PNG (${WIDTH}x${HEIGHT} @2x)"
