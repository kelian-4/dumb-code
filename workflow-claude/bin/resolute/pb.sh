#!/bin/bash
# synchronise le dépôt dans le chroot et compile ; affiche les erreurs
cd /home/claude/lickintosh-plugin && rm -rf /opt/resolute/src/plugin/{src,client,protocol,CMakeLists.txt} && tar cf - --exclude=.git --exclude=build . | tar xf - -C /opt/resolute/src/plugin
/opt/chr.sh "export CC=gcc-15 CXX=g++-15 PKG_CONFIG_PATH=/usr/local/lib/pkgconfig:/usr/local/share/pkgconfig LD_LIBRARY_PATH=/usr/local/lib; cd /src/plugin && cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release >/dev/null && cmake --build build 2>&1 | grep -E 'error|FAILED|warning: unused|undefined' -A2 | grep -v '^--' | cut -c1-260 | head -${1:-50}"
