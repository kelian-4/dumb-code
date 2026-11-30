set -e
export CC=gcc-15 CXX=g++-15 PKG_CONFIG_PATH=/usr/local/lib/pkgconfig:/usr/local/share/pkgconfig LD_LIBRARY_PATH=/usr/local/lib
cd /src
for p in hyprwayland-scanner hyprutils hyprlang hyprland-protocols hyprcursor hyprgraphics aquamarine hyprwire; do
  if [ -f /src/.done-$p ]; then echo "skip $p"; continue; fi
  echo "=== $p $(date +%T)"
  cd /src/$p
  if [ "$p" = hyprland-protocols ]; then
     meson setup build --prefix=/usr/local >/dev/null && ninja -C build install >/dev/null
  else
     cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_INSTALL_LIBDIR=lib -DBUILD_TESTING=OFF > /src/$p.configure.log 2>&1 || { tail -30 /src/$p.configure.log; exit 1; }
     cmake --build build -j2 > /src/$p.build.log 2>&1 || { tail -40 /src/$p.build.log; exit 1; }
     cmake --install build >/dev/null
  fi
  ldconfig; touch /src/.done-$p; cd /src
done
echo LIBS_DONE
