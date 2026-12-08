#!/bin/bash
# Rekindle: Diagnose Ruhezustand (Aufwachen klappt nicht)
# Direkt NACH dem Neustart ausfuehren, der auf den haengenden Ruhezustand folgte.
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo starten"; exit 1; }
B=${1:--1}   # 0 = aktueller Start, -1 = vorheriger
OUT=/mnt/server/Projects/os/testing/susp-13-2.txt
{
  echo "== Kernel =="; uname -r; cat /proc/cmdline
  echo "== Schlafmodi (in Klammern = aktiv) =="; cat /sys/power/mem_sleep; cat /sys/power/state
  echo "== logind-Einstellungen =="; grep -rh -v '^#' /etc/systemd/logind.conf /etc/systemd/logind.conf.d/ 2>/dev/null | grep -v '^$\|^\['
  echo "== sleep.conf =="; grep -rh -v '^#' /etc/systemd/sleep.conf /etc/systemd/sleep.conf.d/ 2>/dev/null | grep -v '^$\|^\['
  echo "== Journal persistent? =="; ls -d /var/log/journal 2>&1
  echo "== Letzte Starts =="; journalctl --list-boots --no-pager | tail -5
  echo "== Start $B: Ruhezustand-Meldungen =="
  journalctl -b $B -k --no-pager -o short-monotonic 2>/dev/null | grep -i -E 'PM:|suspend|s2idle|freez|resum|ACPI.*(error|wake)|nvme|brcmf|appletb|t1|ncm|ibridge|usb [0-9-]+:.*(disconnect|reset)|call trace|bug|timeout' | grep -v "Registered nosave\|firmware: failed to load" | tail -250
  echo "== Start $B: letzte 60 Zeilen =="
  journalctl -b $B --no-pager -o short-monotonic 2>/dev/null | tail -120
  echo "== pm_trace (aktueller Start) =="; journalctl -b 0 -k --no-pager | grep -i -E -A4 "magic number|hash matches" | head -20
  echo "== Aufweck-Interrupt (letztes Aufwachen) =="; W=$(cat /sys/power/pm_wakeup_irq 2>&1); echo "$W"; grep -E "^ *$W:" /proc/interrupts 2>/dev/null
  echo "== Aktive Wakeup-Quellen (Ereignisse>0) =="; for w in /sys/class/wakeup/*; do c=$(cat $w/event_count 2>/dev/null); [ "${c:-0}" -gt 0 ] && echo "$(cat $w/name) events=$c dev=$(readlink -f $w/device 2>/dev/null)"; done
  echo "== WLAN jetzt =="; ip -br link | grep -i wl; nmcli -t dev 2>/dev/null | head
  echo "== Wakeup-Quellen =="; cat /proc/acpi/wakeup
  echo "== Module =="; lsmod | grep -E 'apple|appletb|brcm|nvme|snd_hda|hid_multi|uvc'
} > "$OUT" 2>&1
echo "Gespeichert: $OUT"
