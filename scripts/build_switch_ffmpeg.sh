#!/bin/bash
# Build switch-ffmpeg from scripts/switch/ffmpeg (with the nvtegra UAF fix)
# and install it, instead of using the prebuilt switch-ffmpeg-7.1-1 package
# which does not contain the fix.
set -e

cd "$(dirname $0)/switch/ffmpeg"

if [ "$(id -u)" = "0" ] && command -v apt-get >/dev/null 2>&1; then
    # CI docker (devkitpro/devkita64) runs as root, makepkg refuses root.
    apt-get update
    apt-get install -y --no-install-recommends fakeroot zstd sudo
    id builder >/dev/null 2>&1 || useradd -d "$(pwd)" -s /bin/bash builder
    echo 'builder ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/builder
    chown -R builder:builder .
    su - builder -c "cd $(pwd) && dkp-makepkg -siCf --noconfirm"
else
    dkp-makepkg -siCf --noconfirm
fi
