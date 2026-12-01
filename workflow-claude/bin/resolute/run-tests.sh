#!/bin/bash
export XDG_RUNTIME_DIR=/run/user/0 WAYLAND_DISPLAY=wayland-1 LD_LIBRARY_PATH=/usr/local/lib PATH=/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
cd /root/vm; mkdir -p out
res() { echo "RESULT $1 $2 $3"; }
export HYPRLAND_INSTANCE_SIGNATURE=$(ls $XDG_RUNTIME_DIR/hypr | head -1)
for i in $(seq 1 60); do hyprctl version >/dev/null 2>&1 && break; sleep 1; done
hyprctl version >/dev/null 2>&1 && res C0 PASS "hyprctl répond" || { res C0 FAIL "Hyprland ne répond pas"; tail -40 /root/vm/hypr.out; exit 1; }
HPID=$(pgrep -x Hyprland | head -1)
for i in $(seq 1 30); do MON=$(hyprctl monitors -j 2>/dev/null | python3 -c 'import json,sys; print(json.load(sys.stdin)[0]["name"])' 2>/dev/null); [ -n "$MON" ] && break; sleep 1; done
echo "moniteur=$MON pid=$HPID"; hyprctl monitors | head -3

OUT=$(hyprctl plugin load /root/vm/lickintosh_blur.so 2>&1); echo "load: $OUT"
hyprctl plugin list | head -8
hyprctl plugin list | grep -q lickintosh_blur && res C1 PASS "plugin chargé" || { res C1 FAIL "$OUT"; grep -i "lickintosh\|plugin" /root/vm/hypr.out | tail -20; }

# G1 : client non autorisé
cp /root/vm/blurdump /root/vm/otherclient
timeout 20 /root/vm/otherclient --output $MON --level top --frames 1 --timeout-ms 8000; RC=$?
[ $RC -eq 2 ] && res G1 PASS "client non autorisé refusé (code 2)" || res G1 FAIL "code $RC"
pgrep -x Hyprland >/dev/null && res G1b PASS "Hyprland vivant après le refus" || res G1b FAIL "Hyprland mort"

# fenêtre pour que top != bottom
foot -T testwin bash -c 'i=0; while true; do echo "ligne $i $(date +%s.%N) ABCDEFGHIJKLMNOPQRSTUVWXYZ"; i=$((i+1)); sleep 0.1; done' > out/foot.log 2>&1 &
sleep 6
hyprctl clients | grep -E 'class|title|size|at:' | head -6
cat out/foot.log | head -3
for L in bottom top overlay; do
  timeout 90 /root/vm/blurdump --output $MON --level $L --frames 1 --out /root/vm/out/$L --timeout-ms 60000 > out/$L.log 2>&1; RC=$?
  cat out/$L.log | head -12
  [ $RC -eq 0 ] && res D3-$L PASS "image non noire" || res D3-$L FAIL "code $RC"
done

# D4 : comparaison avec grim (aucun layer top/overlay : la scène top == écran final)
grim -t ppm out/grim.ppm 2>&1 | head -2
if [ -f out/grim.ppm ] && [ -f out/top-000.ppm ]; then python3 cmp.py out/top-000.ppm out/grim.ppm; fi
python3 - <<'PY'
import sys
def ppm(p):
    d=open(p,'rb').read(); parts=d.split(b'\n',3); w,h=map(int,parts[1].split()); return w,h,parts[3]
for n in ('bottom','top','overlay'):
    try: w,h,b=ppm('out/%s-000.ppm'%n)
    except Exception as e: print("PPM",n,"absent",e); continue
    print("PPM",n,w,h,"coin haut-gauche",tuple(b[0:3]),"coin bas-gauche",tuple(b[(h-1)*w*3:(h-1)*w*3+3]))
PY

# H2 : déchargement pendant qu'un client lit
( /root/vm/blurdump --output $MON --level bottom --frames 100000 --timeout-ms 120000 > out/h2.log 2>&1; echo "h2 exit=$?" >> out/h2.log ) &
sleep 6
hyprctl plugin unload /root/vm/lickintosh_blur.so 2>&1 | head -2
sleep 4
cat out/h2.log | tail -4
pgrep -x Hyprland >/dev/null && res H2 PASS "Hyprland vivant après unload avec client connecté" || res H2 FAIL "Hyprland mort"
grep -q "exit=3" out/h2.log && res H2b PASS "le client reçoit failed (code 3), sans erreur de protocole" || res H2b FAIL "$(tail -1 out/h2.log)"

# C3 : cycles load/unload
FD0=$(ls /proc/$HPID/fd | wc -l); OKC=1
for i in $(seq 1 10); do hyprctl plugin load /root/vm/lickintosh_blur.so >/dev/null 2>&1; hyprctl plugin unload /root/vm/lickintosh_blur.so >/dev/null 2>&1; pgrep -x Hyprland >/dev/null || { OKC=0; break; }; done
FD1=$(ls /proc/$HPID/fd | wc -l)
[ $OKC -eq 1 ] && res C3 PASS "10 cycles, fd $FD0 -> $FD1" || res C3 FAIL "Hyprland mort au cycle $i"

# E8 : tuer un client en pleine capture puis recharger
hyprctl plugin load /root/vm/lickintosh_blur.so >/dev/null 2>&1
( /root/vm/blurdump --output $MON --level top --frames 100000 --timeout-ms 120000 > out/e8.log 2>&1 ) & CP=$!
sleep 6; pkill -9 -f 'blurdump --output' ; sleep 3
pgrep -x Hyprland >/dev/null && res E8 PASS "Hyprland vivant après kill -9 du client" || res E8 FAIL "Hyprland mort"
# une nouvelle capture marche encore après le kill
timeout 60 /root/vm/blurdump --output $MON --level top --frames 1 --timeout-ms 40000 > out/e8b.log 2>&1 && res E8b PASS "capture OK après kill" || res E8b FAIL "$(tail -2 out/e8b.log)"
grep -iE "lickintosh|egl|gbm|error|crash" /root/vm/hypr.out | tail -25
cp $XDG_RUNTIME_DIR/hypr/*/hyprland.log out/hyprland.log 2>/dev/null; grep -E "lickintosh_blur" out/hyprland.log | tail -30
# Q : Quickshell + module QML BlurScene
pkill -x foot; sleep 3
hyprctl plugin list | grep -q lickintosh_blur || hyprctl plugin load /root/vm/lickintosh_blur.so
export QML_IMPORT_PATH=/root/vm/qml QSG_RHI_BACKEND=opengl QT_QPA_PLATFORM=wayland LIBGL_ALWAYS_SOFTWARE=1 XDG_SESSION_TYPE=wayland
( timeout 120 quickshell -p /root/vm/test-shell > out/qs.log 2>&1 ) &
sleep 45
grep BLURTEST out/qs.log | head -8
grep -E "ERROR|WARN|error" out/qs.log | head -10 | cut -c1-200
grep -q "BLURTEST available=true" out/qs.log && res Q1 PASS "BlurScene reçoit la scène" || res Q1 FAIL "pas de scène (voir qs.log)"
hyprctl layers | head -20
sleep 10; hyprctl layers > out/layers.txt 2>&1; grim -t ppm out/qs.ppm > out/grim-qs.log 2>&1; cat out/grim-qs.log | head -3; ls -la out/qs.ppm; grep -c BLURTEST out/qs.log
wait
# Q2 : vrai shell Lickintosh
pkill quickshell; sleep 3
mkdir -p /root/.config /root/.local/state /root/Pictures/wallpapers; cp /root/vm/shell/assets/wallpapers/gta-v.jpg /root/Pictures/wallpapers/ 2>/dev/null
export XDG_CONFIG_HOME=/root/.config HOME=/root
( timeout 220 quickshell -p /root/vm/shell > out/shell.log 2>&1 ) &
sleep 80
for c in "movecursor 512 635" "hl.dsp.cursor.move_to(512,635)" "global quickshell:spotlight" "hl.dsp.global(\"quickshell:spotlight\")"; do echo "dispatch $c => $(hyprctl dispatch "$c" 2>&1 | head -2)" >> out/dispatch.log; done
sleep 25
hyprctl layers > out/layers2.txt 2>&1
grim -t ppm out/shell.ppm > out/grim-shell.log 2>&1
cp /run/user/0/hypr/*/hyprland.log out/hl-real.log 2>/dev/null
grep -E "GLASSDBG|Lickintosh|BlurScene|ERROR" out/shell.log | head -20 | cut -c1-220
pgrep -x quickshell >/dev/null && res Q2 PASS "le vrai shell tourne" || res Q2 FAIL "le shell s'est arrete"
echo "ALL_DONE"
