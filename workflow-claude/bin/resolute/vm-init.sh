#!/bin/bash
export PATH=/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin LD_LIBRARY_PATH=/usr/local/lib
mount -t proc proc /proc; mount -t sysfs sys /sys; mount -t devtmpfs dev /dev 2>/dev/null; mkdir -p /dev/pts /run /tmp; mount -t devpts devpts /dev/pts; mkdir -p /dev/shm; mount -t tmpfs shm /dev/shm; mount -t tmpfs tmpfs /run; mount -t tmpfs tmpfs /tmp
exec > /dev/ttyS0 2>&1
echo "=== VM démarrée $(uname -r)"
modprobe virtio_gpu 2>&1
mkdir -p /run/udev; /lib/systemd/systemd-udevd --daemon 2>&1; udevadm trigger; udevadm settle --timeout=10
ls -la /dev/dri; lspci | head
mkdir -p /run/user/0 /run/seatd; chmod 700 /run/user/0
export XDG_RUNTIME_DIR=/run/user/0 LIBSEAT_BACKEND=builtin AQ_DRM_DEVICES=/dev/dri/card0 LICKINTOSH_BLUR_ALLOW=blurdump,quickshell LIBGL_ALWAYS_SOFTWARE=1 HOME=/root
mkdir -p /root/vm; mount /dev/vdb /root/vm; mkdir -p /root/vm/out
Hyprland --i-am-really-stupid -c /root/vm/test.lua > /root/vm/hypr.out 2>&1 &
sleep 8
bash /root/vm/run-tests.sh
echo "=== hypr.out (fin)"; tail -30 /root/vm/hypr.out
poweroff -f
