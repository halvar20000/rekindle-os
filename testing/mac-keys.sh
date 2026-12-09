#!/bin/bash
# Rekindle: Mac-Tastenkürzel testen (Cmd+C/V/X/Z/A/S/F/T/W/N/Q ... statt Strg) mit keyd.
#   sudo bash mac-keys.sh an    -> einschalten
#   sudo bash mac-keys.sh aus   -> wieder normale PC-Belegung
# Kopieren/Einfügen laufen über Strg+Einfg / Umschalt+Einfg: funktioniert auch im Terminal,
# dort bleibt Strg+C weiterhin "Abbrechen" wie am Mac.
set -e
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo"; exit 1; }
case "$1" in
an)
  command -v keyd >/dev/null || apt-get install -y -q keyd
  mkdir -p /etc/keyd
  cat > /etc/keyd/rekindle-mac.conf <<'CONF'
# Rekindle: Mac-artige Kürzel mit der Cmd-Taste (Linux: Meta/Super)
[ids]
*

[meta]
c = C-insert
v = S-insert
x = S-delete
a = C-a
z = C-z
s = C-s
f = C-f
g = C-g
t = C-t
w = C-w
n = C-n
o = C-o
p = C-p
r = C-r
l = C-l
q = A-f4
left = home
right = end
up = C-home
down = C-end
backspace = S-home

[meta+shift]
z = C-S-z
t = C-S-t
n = C-S-n
CONF
  systemctl enable --now keyd
  keyd reload 2>/dev/null || systemctl restart keyd
  echo "Mac-Kürzel AN. Test: Text markieren, Cmd+C, Cmd+V (auch im Terminal)."
  ;;
aus)
  rm -f /etc/keyd/rekindle-mac.conf
  systemctl disable --now keyd 2>/dev/null || true
  echo "Mac-Kürzel AUS (normale Strg-Belegung)."
  ;;
*) echo "Aufruf: sudo bash $0 an|aus"; exit 1;;
esac
