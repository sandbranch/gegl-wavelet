# gegl-wavelet

Marco Rossini's wavelet filters as GEGL operations, so they run in GIMP 3 as
non-destructive filters: they show up under Filters > Enhance, preview on the
canvas with split view, and stay editable in the layer's filter list (Fx)
until merged.

| Operation         | Status  | Based on |
|-------------------|---------|----------|
| `wavelet:sharpen` | working | [gimp-wavelet-sharpen](https://github.com/sandbranch/gimp-wavelet-sharpen) |
| `wavelet:denoise` | working | [gimp-wavelet-denoise](https://github.com/sandbranch/gimp-wavelet-denoise) |

The same algorithms are also available as classic GIMP 3 plug-ins, which have
their own dialogs and can be called from scripts. The plug-ins apply their
result directly to the layer.

## Wavelet Sharpen

Settings: amount (0 to 10), radius (0 to 2) and whether to sharpen the
luminance only. The results equal those of the plug-in: identical on 8-bit
images and within one step on 16-bit images in our tests. The image is
processed as float in its own colour space, so any precision is kept. The alpha
channel is never sharpened.

## Wavelet Denoise

Settings: the color model (YCbCr, CIELAB or RGB) and a threshold and softness
for each channel. The slider labels follow the color model, e.g. "Luminance
(Y) threshold" and "Blue chroma (Cb) threshold" in YCbCr, or "Lightness (L*)"
and "Green-red (a*)" in CIELAB. YCbCr and CIELAB separate brightness from
color, so color noise can be removed strongly while detail in the brightness
channel is left alone. The alpha channel is denoised only when "Denoise alpha"
is checked, which also shows its sliders. For grayscale images only the first
channel's sliders have an effect.

Negative values of floating point images keep their sign in the CIELAB
model, where the plug-in's code computes NaN from them.

The noise is measured over the whole layer, so the filter always processes all
of it; the results equal those of the plug-in on the whole image (identical in
our tests on 8-bit and 16-bit, color and grayscale images, except rounding in
single pixels). Grayscale layers, such as microscopy images, are processed as
grayscale at their full precision.

The plug-in's single channel preview and "Hold to compare" are not part of the
filter; GIMP's split view compares the result with the original instead.

## Download

[Release 0.1.0](https://github.com/sandbranch/gegl-wavelet/releases/tag/v0.1.0) has a build for Linux
x86_64, [`gegl-wavelet-0.1.0-linux-x86_64.tar.gz`](https://github.com/sandbranch/gegl-wavelet/releases/download/v0.1.0/gegl-wavelet-0.1.0-linux-x86_64.tar.gz).
Extract it into your home folder and restart GIMP:

    tar -xzf gegl-wavelet-0.1.0-linux-x86_64.tar.gz -C ~

It was built on Ubuntu 26.04.1 LTS (x86_64) against GIMP 3.2.8 and GEGL
0.4.72, for the native GIMP (not the Flatpak or Snap), and checked only
there. On other systems, or to build it yourself, build from source as below.

## Building and installing

For the native GIMP 3. Needs meson, ninja, a C compiler and the GEGL
development files (0.4.62 or newer); on Debian and Ubuntu:

    sudo apt install gimp libgimp-3.0-dev meson ninja-build

GIMP loads user operations of GEGL from `~/.local/share/gegl-0.4/plug-ins`:

    meson setup build -Dmoduledir=$HOME/.local/share/gegl-0.4/plug-ins
    ninja -C build install

Restart GIMP after installing.

## Tests

    tests/run.sh

builds the operations into `tests/output` (with `gimp-build.sh` of
[gimp-devtools](https://github.com/sandbranch/gimp-devtools)
next to this repository) and runs them with the native GEGL that GIMP uses,
without a window and without touching installed operations. It prints PASS
or FAIL per check and exits with 1 if any failed:

- the command line `gegl` on a test image (the gegl package; without it
  `tests/gegl-cli.py` does the same with GEGL's Python bindings): denoise removes noise and keeps
  edges, sharpen steepens edges and keeps flat areas;
- `tests/check.py`: the results against a numpy version of the plug-ins'
  algorithms, on RGB, grayscale, with and without alpha, in all colour
  models, on images from 1 x 1 pixel to below and above the largest wavelet
  scale; rendering in tiles, with 1 or more threads, with small GEGL tiles
  and at another image origin must give the same result bit for bit;
  amount 0 and zero thresholds return the input; values outside [0,1], NaN
  and infinity, inputs without bounds and too little memory;
- `tests/check.py` again, on a build with AddressSanitizer and
  UndefinedBehaviorSanitizer.

It needs python3 with numpy, PIL and GEGL's GObject introspection
(gir1.2-gegl-0.4 on Debian and Ubuntu).

## License

Each operation keeps the license of its plug-in: `wavelet:sharpen` is GPL
version 2 or later, `wavelet:denoise` is GPL version 2 only. See COPYING.
