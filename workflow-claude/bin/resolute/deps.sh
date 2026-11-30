set -e
cat > /etc/apt/sources.list.d/ubuntu.sources <<'S'
Types: deb
URIs: http://archive.ubuntu.com/ubuntu
Suites: resolute resolute-updates
Components: main universe
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
S
apt-get update -q
apt-get install -y -q --no-install-recommends ca-certificates git cmake ninja-build pkg-config gcc-15 g++-15 make python3 meson \
  libwayland-dev wayland-protocols libxkbcommon-dev libinput-dev libdrm-dev libgbm-dev libegl-dev libgles-dev libgl-dev \
  libpixman-1-dev libcairo2-dev libpango1.0-dev libseat-dev libudev-dev libdisplay-info-dev libxcb1-dev libxcb-composite0-dev \
  libxcb-ewmh-dev libxcb-icccm4-dev libxcb-render-util0-dev libxcb-res0-dev libxcb-xfixes0-dev libxcb-errors-dev libxcb-present-dev \
  libxcb-dri3-dev libxcb-render0-dev libxcb-shm0-dev libxcb-xinput-dev libxcb-util-dev libxcb-image0-dev libxcb-cursor-dev libx11-xcb-dev \
  libtomlplusplus-dev libzip-dev librsvg2-dev libre2-dev libjpeg-dev libwebp-dev libpng-dev libspng-dev libmagic-dev libuuid1 uuid-dev \
  glslang-dev glslang-tools spirv-tools liblua5.5-dev libsdbus-c++-dev libsystemd-dev libpugixml-dev libjxl-dev libgbm1 \
  libvulkan-dev libffi-dev libxml2-dev libxcursor-dev libxfixes-dev xwayland hwdata 2>&1 | tail -40 || true
echo DEPS_DONE
