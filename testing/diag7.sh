#!/bin/bash
# Diagnose Kernel 7 auf dem 13,2: WLAN, Hänger, Grafik, iBridge. Ergebnis auf den Server.
OUT=/mnt/server/Projects/os/testing/diag7-13-2.txt
{
echo "== Kernel"; uname -a
echo; echo "== Firmware-Pakete"; dpkg -l | grep -E "firmware-(brcm|misc|linux|intel)" | awk '{print $2, $3}'
echo; echo "== Netz"; ip -br link
echo; echo "== WLAN (brcmfmac)"; journalctl -b -k --no-pager | grep -i -E "brcm|wlp|ieee80211|cfg80211" | tail -60
echo; echo "== Hänger/Timeouts"; journalctl -b -k --no-pager | grep -i -E "timeout|timed out|hung|blocked for|stall|watchdog|i915.*(error|hang|reset)|GPU HANG|xhci.*(error|died)|BUG|Oops|Call Trace" | tail -60
echo; echo "== iBridge"; journalctl -b -k --no-pager | grep -i -E "1-3|8600|ibridge|appletb|multitouch" | tail -40
echo; echo "== Ton"; aplay -l 2>&1 | head -5
echo; echo "== Vollständiges Kernel-Protokoll (letzte 400 Zeilen)"; journalctl -b -k --no-pager | tail -400
} > "$OUT" 2>&1
echo "Gespeichert: $OUT"
