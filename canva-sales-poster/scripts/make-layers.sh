#!/usr/bin/env bash
# Builds the effect layers Canva's API can't make itself (gradient, grain, glow,
# soft shadow, WhatsApp QR). Upload each with create-upload-url, then place it and
# send it back with layer_element. Needs: imagemagick, qrencode.
# Usage: make-layers.sh OUTDIR PHONE_E164_NO_PLUS "prefilled message"
set -euo pipefail
OUT=${1:?outdir}; PHONE=${2:?e.g. 2547XXXXXXXX}; MSG=${3:-"Hi! I saw your poster. I'd like to order."}
W=${W:-2720}; H=${H:-1989}          # gradient panel size (top part of a 2720x3264 poster)
GREEN=${GREEN:-0b3d20}; LIGHT=${LIGHT:-2f8a4d}; DARK=${DARK:-03140a}
GOLD=${GOLD:-d4a72c}; CREAM=${CREAM:-f6f3ea}
mkdir -p "$OUT"; cd "$OUT"

# 1. Radial-lit gradient, darker at the top
convert -size ${W}x${H} xc:"#$GREEN" \
  \( -size 3600x3600 radial-gradient:"#$LIGHT"-"#$GREEN" -crop ${W}x${H}+$((1800-W*72/100))+$((1800-H*85/100)) +repage \) -compose over -composite \
  \( -size ${W}x${H} gradient:"#$DARK"-"#${GREEN}00" \) -compose over -composite bg_top.png
# 2. Fine grain (premium print feel)
convert bg_top.png -attenuate 0.35 +noise Gaussian -quality 92 bg_grain.jpg
# 3. Soft gold glow behind the product (peak alpha ~0.35)
convert -size 1400x900 xc:none -fill "#$GOLD" -draw "ellipse 700,450 520,300 0,360" \
  -blur 0x120 -channel A -evaluate multiply 0.35 +channel glow.png
# 4. Contact shadow under the product. Keep a wide transparent margin, or the
#    blur gets clipped and shows a rectangle edge at full size.
convert -size 1500x460 xc:none -fill black -draw "ellipse 750,230 500,70 0,360" \
  -blur 0x45 -channel A -evaluate multiply 0.55 +channel shadow.png
# 5. QR -> WhatsApp chat with a pre-written message (low EC = fewer modules = scans smaller)
ENC=$(python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$MSG")
qrencode -o qr.png -s 30 -m 2 -l L --foreground=$GREEN --background=$CREAM "https://wa.me/${PHONE}?text=${ENC}"
# Check: shadow/glow edges must be fully transparent
for f in glow.png shadow.png; do convert $f -crop 1x1+0+0 -format "$f corner alpha=%[fx:u.a]\n" info:; done
