#!/bin/bash
# Rekindle: Einrichtung MacBookPro11,5 nach der Cutefish-Installation.
#   sudo bash /mnt/server/Projects/os/testing/setup-11-5.sh
# Log: /mnt/server/Projects/os/testing/setup-11-5.txt
set -u
D=/mnt/server/Projects/os/testing
LOG=$D/setup-11-5.txt
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo starten"; exit 1; }
M=$(cat /sys/class/dmi/id/product_name 2>/dev/null)
[ "$M" = "MacBookPro11,5" ] || { echo "Dieses Skript ist für den MacBookPro11,5 (gefunden: $M)"; exit 1; }
exec > >(tee "$LOG") 2>&1
echo "== $(date) $M"
step() { echo; echo "== $*"; }

step "Paketlisten"
apt-get update -q || exit 1

step "Ton-Werkzeuge, App Store (Discover + Flatpak), Netzwerkfreigaben"
DEBIAN_FRONTEND=noninteractive apt-get install -y -q alsa-utils cifs-utils flatpak appstream \
    plasma-discover plasma-discover-backend-flatpak || echo "!! Paketinstallation fehlgeschlagen"
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo && echo "Flathub eingerichtet"

step "Rekindle-Pakete: Systemname, Logo/Startbildschirm, GRUB-Name"
DEBIAN_FRONTEND=noninteractive apt-get install -y -q $D/pkg/rekindle-release_0.1_all.deb $D/pkg/rekindle-branding_0.6_all.deb \
    || echo "!! Rekindle-Pakete fehlgeschlagen"

step "GRUB-Menü sichtbar (5 s)"
cat > /etc/default/grub.d/zz-rekindle-menu.cfg <<'CFG'
# Rekindle: Startmenü zeigen (Cutefish versteckt es in cutefish-installer.cfg)
GRUB_TIMEOUT_STYLE=menu
GRUB_TIMEOUT=5
CFG
update-grub 2>&1 | tail -3

step "Prüfung"
grep PRETTY_NAME /etc/os-release
grep -h -E "^GRUB_(DISTRIBUTOR|TIMEOUT)" /etc/default/grub.d/*.cfg
flatpak remotes
cat /sys/power/mem_sleep
aplay -l 2>&1 | grep -E "^card"
echo; echo "Fertig. Bitte neu starten."
