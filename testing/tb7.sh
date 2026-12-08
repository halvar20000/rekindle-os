#!/bin/bash
# T1 Touch Bar als Display unter Kernel >= 6.15 (MacBookPro13,2).
# Basis: github.com/Seborider/mbp-t1-touchbar (GPL-2.0/MIT), angepasst für Debian/Cutefish.
# Installiert und testet live, aktiviert aber NICHTS beim Systemstart.
# Aufruf: sudo bash tb7.sh
LOG=/mnt/server/Projects/os/testing/tb7-13-2.txt
exec > >(tee "$LOG") 2>&1
[ "$(id -u)" = 0 ] || { echo "bitte mit sudo"; exit 1; }
REAL_USER=${SUDO_USER:?bitte mit sudo aus dem normalen Benutzer starten}
REAL_HOME=$(getent passwd "$REAL_USER" | cut -d: -f6)
uname -r

echo "== 1. Pakete"
apt-get install -y git patch dkms python3 zstd pkg-config \
  libcairo2-dev libfreetype-dev librsvg2-dev libinput-dev libudev-dev libfontconfig-dev \
  linux-headers-$(uname -r) 2>&1 | tail -2
# tiny-dfr braucht ein neueres Rust als Debian 13 (1.85): rustup statt cargo/rustc aus Debian
apt-get install -y rustup 2>&1 | tail -1
sudo -u "$REAL_USER" rustup default stable 2>&1 | tail -2
sudo -u "$REAL_USER" rustc --version

echo "== 2. Quellen"
W=/root/tb7; rm -rf $W; mkdir -p $W
git clone -q https://github.com/Seborider/mbp-t1-touchbar $W/seb && git -C $W/seb log -1 --format='seb %h %ci'
# Debian komprimiert Kernelmodule mit xz: Klassen-Ermittlung im Setup-Skript entsprechend erweitern
python3 - $W/seb/system/touchbar-t1-setup <<'PY'
import sys; p=sys.argv[1]; s=open(p).read()
old="if p.endswith('.zst') else open(p,'rb').read())"
new="if p.endswith('.zst') else (__import__('lzma').open(p).read() if p.endswith('.xz') else open(p,'rb').read()))"
assert old in s; open(p,'w').write(s.replace(old,new))
PY

# Kernel 7.3 hat die DRM-Atomic-Schnittstelle umbenannt: T1-Patch auf die 7.3-Quelle angewendet verwenden
cp /mnt/server/Projects/os/testing/tb7/appletbdrm-7.3.c $W/seb/kernel/appletbdrm.c
dkms remove appletbdrm-t1/1.0 --all >/dev/null 2>&1

echo "== 3. X11: Touch Bar nicht als zweiten Monitor verwenden"
mkdir -p /etc/X11/xorg.conf.d
cat > /etc/X11/xorg.conf.d/20-rekindle-touchbar.conf <<'X'
# Rekindle: Die Touch Bar (appletbdrm) ist ein eigenes DRM-Gerät und darf nicht
# als zusätzlicher Monitor in den Desktop aufgenommen werden.
Section "ServerFlags"
    Option "AutoAddGPU" "false"
EndSection
X

echo "== 4. Installation (Treiber, tiny-dfr, Seat-Regeln) + Live-Test"
cd $W/seb && bash scripts/install.sh

echo; echo "== 5. Zustand"
lsmod | grep -E "appletb|hid_multitouch|apple_ib"
cat /sys/bus/usb/devices/1-3/bConfigurationValue
ls /sys/class/drm/
systemctl status touchbar-t1.service tiny-dfr.service --no-pager 2>&1 | tail -30
journalctl -b -k --no-pager | grep -i -E "appletb|8600|multitouch|1-3" | tail -30
echo "ENDE"
