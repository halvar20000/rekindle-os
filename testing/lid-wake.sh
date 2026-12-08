#!/bin/bash
# Rekindle: Test - Aufklappen soll den Mac wecken. Auf Macs meldet der Embedded Controller (EC)
# das Oeffnen des Deckels; als Weckquelle ist er abgeschaltet. Gilt nur bis zum Neustart.
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo starten"; exit 1; }
echo "vorher:"; grep -E '^(EC|LID0)' /proc/acpi/wakeup
grep -q '^EC.*disabled' /proc/acpi/wakeup && echo EC > /proc/acpi/wakeup
L=/sys/devices/platform/PNP0C0D:00/power/wakeup; [ -w $L ] && echo enabled > $L
echo "nachher:"; grep -E '^(EC|LID0)' /proc/acpi/wakeup; echo "Deckel-Geraet: $(cat $L 2>/dev/null)"
