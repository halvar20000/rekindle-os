#!/bin/bash
# Rekindle: GRUB-Menue 5 s anzeigen. Cutefish versteckt es in /etc/default/grub.d/cutefish-installer.cfg;
# unsere Datei "zz-rekindle.cfg" wird danach gelesen und gewinnt.
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo starten"; exit 1; }
cat > /etc/default/grub.d/zz-rekindle.cfg <<'EOT'
GRUB_TIMEOUT_STYLE=menu
GRUB_TIMEOUT=5
EOT
update-grub 2>/dev/null
grep -n -E '^\s*set timeout' /boot/grub/grub.cfg | head -5
echo "Fertig: Menue erscheint beim naechsten Start 5 Sekunden."
