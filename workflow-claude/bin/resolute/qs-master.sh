set -e
export CC=gcc-15 CXX=g++-15
cd /src/quickshell-master
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local -DCRASH_HANDLER=OFF -DX11=OFF -DI3=OFF -DSERVICE_PIPEWIRE=ON -DSERVICE_MPRIS=ON -DSERVICE_PAM=ON -DSERVICE_UPOWER=ON -DSERVICE_NOTIFICATIONS=ON -DBLUETOOTH=ON -DNETWORK=ON > /src/qs2.configure.log 2>&1 || { tail -30 /src/qs2.configure.log; exit 1; }
grep -iE "pipewire|upower|bluetooth|notif|pam|mpris|tray" /src/qs2.configure.log | head
cmake --build build > /src/qs2.build.log 2>&1 || { tail -30 /src/qs2.build.log; exit 1; }
cmake --install build >/dev/null
echo QS2_DONE
