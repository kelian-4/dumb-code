#!/bin/bash
# reconstruit le petit disque de test depuis le chroot, lance la VM, journal dans /opt/vm.log
set -e
cd /opt && rm -rf vmstage-run && mkdir vmstage-run && cp /opt/vmstage/{cmp.py,run-tests.sh,test.lua} vmstage-run/
cp /opt/resolute/src/plugin/build/lickintosh_blur.so /opt/resolute/src/plugin/build/blurdump vmstage-run/
mkdir -p vmstage-run/out; [ -d /opt/vmstage/qml ] && cp -r /opt/vmstage/qml /opt/vmstage/test-shell /opt/vmstage/shell vmstage-run/; chmod +x vmstage-run/*.sh
rm -f vm.img; mke2fs -q -t ext4 -d vmstage-run -L vmdisk vm.img 1200M
# image de base : scripts d'init à jour
debugfs -w -R "rm /root/vm-init.sh" rootfs.img >/dev/null 2>&1 || true
debugfs -w -R "write /opt/resolute/root/vm-init.sh /root/vm-init.sh" rootfs.img >/dev/null
debugfs -w -R "set_inode_field /root/vm-init.sh mode 0100755" rootfs.img >/dev/null
: > vm.log
exec timeout ${VM_TIMEOUT:-1500} qemu-system-x86_64 -machine q35 -cpu max -smp 2 -m 3G \
  -kernel /opt/vmlinuz -initrd /opt/initrd.img \
  -append "root=/dev/vda rw console=ttyS0 init=/root/vm-init.sh panic=-1 loglevel=3" \
  -drive file=rootfs.img,if=virtio,format=raw -drive file=vm.img,if=virtio,format=raw \
  -display none -vga none -device virtio-gpu-pci,xres=1024,yres=640 -serial file:/opt/vm.log -no-reboot
