#!/bin/bash
# usage: chr.sh 'commande'   (exécute dans le chroot resolute, montages assurés)
R=/opt/resolute
for m in proc sys dev dev/pts; do mountpoint -q $R/$m || mount --bind /$m $R/$m 2>/dev/null; done
mountpoint -q $R/proc || mount -t proc proc $R/proc
cp -f /etc/resolv.conf $R/etc/resolv.conf 2>/dev/null
for v in HTTP_PROXY HTTPS_PROXY http_proxy https_proxy NO_PROXY no_proxy; do export $v; done
chroot $R /bin/bash -c "export HOME=/root DEBIAN_FRONTEND=noninteractive; $1"
