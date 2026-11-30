set -e
export CC=gcc-15 CXX=g++-15 PKG_CONFIG_PATH=/usr/local/lib/pkgconfig:/usr/local/share/pkgconfig LD_LIBRARY_PATH=/usr/local/lib
cd /src/hyprland
if [ ! -f build/build.ninja ]; then
  cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local -DBUILD_TESTING=OFF -DNO_HYPRPM=ON -DNO_SYSTEMD=ON -DNO_UWSM=ON -DNO_XWAYLAND=OFF -DFETCHCONTENT_SOURCE_DIR_GLAZE=/src/glaze-src -DFETCHCONTENT_FULLY_DISCONNECTED=ON > /src/hl.configure.log 2>&1 || { tail -40 /src/hl.configure.log; exit 1; }
fi
cmake --build build -j2 > /src/hl.build.log 2>&1 || { tail -60 /src/hl.build.log; exit 1; }
cmake --install build > /src/hl.install.log 2>&1
ldconfig
echo HL_DONE
