# bin/resolute — binaires Ubuntu 26.04 « resolute » (amd64, gcc-15)

Compilés par la procédure de la partie 7 de `../../hyprland-quickshell-sandbox.md`.

- `Hyprland`, `hyprctl`, `start-hyprland` : Hyprland 0.57.0 au commit
  `a8a2c24c5bdcec8fc0f65eb24b2933488d90851e` (config Lua), avec le patch `hyprland-libstdcpp15.patch`.
- `hypr-libs-resolute.tar.gz` : libs Hypr (hyprutils, hyprlang, hyprcursor, hyprgraphics, aquamarine, hyprwire)
  aux révisions du flake.lock ; à extraire dans `/usr/local` (puis `ldconfig`).
- `lickintosh_blur.so` : plugin lickintosh-plugin (dev, commit 27d25d0) ; `blurdump` : client de test.

Ces binaires dépendent des libs système de resolute (libwayland, libdrm, libgbm, Lua 5.5, libinput, …) :
à utiliser dans un chroot/VM resolute, pas sur une autre distribution. Le plugin n'est chargeable que
par ce Hyprland (ABI string identique).

- `quickshell-master` : Quickshell master (0.3.2) compilé avec tous les services (binaire resolute, Qt 6.10) ;
  `qml/Lickintosh/Blur/` : module QML `Lickintosh.Blur` (BlurScene) compilé contre ce Qt.
