set -e
export CC=gcc-15 CXX=g++-15
cd /src
[ -d quickshell ] || git clone -q --depth 1 --branch v0.2.1 https://github.com/quickshell-mirror/quickshell.git
cd quickshell
git log --oneline -1
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local -DCRASH_REPORTER=OFF -DSERVICE_PIPEWIRE=OFF -DSERVICE_MPRIS=OFF -DSERVICE_PAM=OFF -DSERVICE_POLKIT=OFF -DSERVICE_UPOWER=OFF -DSERVICE_NOTIFICATIONS=OFF -DBLUETOOTH=OFF -DNETWORK=OFF -DX11=OFF -DI3=OFF -DGREETD=OFF -DSERVICE_GREETD=OFF > /src/qs.configure.log 2>&1 || { tail -30 /src/qs.configure.log; exit 1; }
cmake --build build > /src/qs.build.log 2>&1 || { tail -40 /src/qs.build.log; exit 1; }
cmake --install build > /dev/null
echo QS_DONE
