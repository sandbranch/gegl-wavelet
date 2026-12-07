#!/bin/sh
# Makes the before/after examples on the wavelet pages with the installed
# GEGL operations (wavelet:denoise, wavelet:sharpen), the gegl command line
# and Python's PIL. The operations give the same results as the plug-ins.
#   tools/make-examples.sh <folder for downloads>
# Photos, Wikimedia Commons, both CC0:
#   Airport night ISO 1600.jpg (Downtowngal, Canon PowerShot G10)
#   Kirkgate Market 02.jpg (Immanuel Giel)
set -e
dl=${1:?folder for downloads}
img=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)/img
mkdir -p "$dl" "$img"
get () { [ -f "$dl/$1" ] || curl -sL -o "$dl/$1" "https://commons.wikimedia.org/wiki/Special:FilePath/$2"; }
get airport.jpg Airport_night_ISO_1600.jpg
get kirkgate.jpg Kirkgate_Market_02.jpg
# denoise: a 100 % crop around the aircraft
gegl "$dl/airport.jpg" -o "$dl/a.png" -- gegl:crop x=1250 y=560 width=800 height=480
gegl "$dl/a.png" -o "$dl/a-dn.png" -- \
  wavelet:denoise color-model=ycbcr threshold-1=3 threshold-2=5 threshold-3=5
# sharpen: a 100 % crop of the dome, shown at 200 %
gegl "$dl/kirkgate.jpg" -o "$dl/k.png" -- gegl:crop x=1330 y=300 width=800 height=480
gegl "$dl/k.png" -o "$dl/k-sh.png" -- wavelet:sharpen amount=1 radius=0.5
python3 -I - "$dl" "$img" <<'PY'
import sys
from PIL import Image
dl, img = sys.argv[1], sys.argv[2]
def save(src, dst, box=None):
    im = Image.open(f"{dl}/{src}").convert("RGB")
    if box:
        im = im.crop(box).resize((800, 480), Image.NEAREST)
    im.save(f"{img}/{dst}", quality=92)
save("a.png", "denoise-before.jpg"); save("a-dn.png", "denoise-after.jpg")
box = (180, 150, 580, 390)
save("k.png", "sharpen-before.jpg", box); save("k-sh.png", "sharpen-after.jpg", box)
PY
