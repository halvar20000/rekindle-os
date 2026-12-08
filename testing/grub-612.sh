#!/bin/bash
# Rekindle: GRUB-Menue pruefen und den NAECHSTEN Start einmalig mit Kernel 6.12.121 machen.
# Danach startet er automatisch wieder mit dem Standard (7.3.4).
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo starten"; exit 1; }
OUT=/mnt/server/Projects/os/testing/grub-13-2.txt
{
  echo "== /etc/default/grub (ohne Kommentare) =="; grep -v '^#' /etc/default/grub | grep -v '^$'
  echo "== /etc/default/grub.d =="; for f in /etc/default/grub.d/*; do [ -f "$f" ] && { echo "-- $f"; grep -v '^#' "$f" | grep -v '^$'; }; done
  echo "== grub.cfg: timeout =="; grep -n -E 'timeout|hidden' /boot/grub/grub.cfg | head -20
  echo "== grub.cfg: Eintraege =="; grep -E "^\s*(menuentry|submenu) " /boot/grub/grub.cfg | cut -d"'" -f2
  echo "== grubenv =="; grub-editenv list
  echo "== EFI-Bootreihenfolge =="; efibootmgr 2>&1 | head -15
  echo "== bootctl =="; bootctl status 2>&1 | head -12
} > "$OUT" 2>&1
echo "Gespeichert: $OUT"

# Eintrag fuer 6.12.121 suchen (Untermenue > Eintrag)
SUB=$(grep -E "^submenu " /boot/grub/grub.cfg | head -1 | sed -E "s/.*\\\$menuentry_id_option '([^']+)'.*/\1/")
ENT=$(grep -E "^\s+menuentry .*6\.12\.121[^']*'" /boot/grub/grub.cfg | grep -v -i "recovery\|Wiederherstellung" | head -1 | sed -E "s/.*\\\$menuentry_id_option '([^']+)'.*/\1/")
if [ -n "$SUB" ] && [ -n "$ENT" ]; then
  sed -i 's/^GRUB_DEFAULT=.*/GRUB_DEFAULT=saved/' /etc/default/grub
  grep -q '^GRUB_DEFAULT=' /etc/default/grub || echo 'GRUB_DEFAULT=saved' >> /etc/default/grub
  update-grub 2>/dev/null
  grub-set-default 0
  grub-reboot "$SUB>$ENT"
  echo "Naechster Start (nur einmal): Kernel 6.12.121"
  grub-editenv list
else
  echo "Eintrag fuer 6.12.121 nicht gefunden - bitte Datei $OUT an Claude melden"
fi
