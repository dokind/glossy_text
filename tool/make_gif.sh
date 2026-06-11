#!/usr/bin/env zsh
# Assembles screenshots/_frames/*.png (written by
# example/test/screenshots_test.dart) into screenshots/shimmer.gif.
set -euo pipefail
cd "$(dirname "$0")/../screenshots"
ffmpeg -y -framerate 10 -i _frames/frame_%02d.png \
  -vf "scale=560:-1:flags=lanczos,split[s0][s1];[s0]palettegen[p];[s1][p]paletteuse" \
  -loop 0 shimmer.gif
echo "wrote screenshots/shimmer.gif"
