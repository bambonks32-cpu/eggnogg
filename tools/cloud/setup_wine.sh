#!/usr/bin/env bash
# Install what a Linux cloud session needs to run EGGNOGG+ with Yule under Wine
# on a virtual screen: 32-bit Wine, Xvfb, software OpenGL, screenshot and input tools.
# Run as root. Safe to re-run.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
dpkg --add-architecture i386
apt-get update -qq
apt-get install -y --no-install-recommends \
  wine wine64 wine32:i386 xvfb xdotool imagemagick luajit \
  libgl1:i386 libglx-mesa0:i386 libgl1-mesa-dri:i386 libgl1-mesa-dri >/dev/null
# Wine aborts ("free(): invalid pointer") when XDG_RUNTIME_DIR is unset.
mkdir -p /run/user/0 && chmod 700 /run/user/0
# The game crashes at startup without a sound device; give ALSA a silent one.
[ -f "$HOME/.asoundrc" ] || printf 'pcm.!default { type null }\nctl.!default { type null }\n' > "$HOME/.asoundrc"
echo "wine: $(wine --version)"
