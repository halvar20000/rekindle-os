#!/bin/bash
# Tonaussetzer aufzeichnen: beobachtet 90 Sekunden lang Ausgänge, Buchse und Tondienste.
# Aufruf während der Wiedergabe, als normaler Benutzer:
#   bash testing/ton-info.sh [Sekunden]     Ergebnis: ~/ton-info.txt
DAUER="${1:-90}"
OUT="$HOME/ton-info.txt"
export LC_ALL=C
[ "$(id -u)" = 0 ] && { echo "Bitte ohne sudo starten."; exit 1; }
command -v pactl >/dev/null || { echo "pactl fehlt: sudo apt install pulseaudio-utils"; exit 1; }
echo "Für das Kernel-Protokoll wird einmal das Passwort gebraucht."
sudo -v

units="pipewire pipewire-pulse wireplumber pulseaudio"
dienste() {
    for u in $units; do
        printf '%s: ' "$u"
        systemctl --user show "$u" -p ActiveState -p MainPID -p NRestarts --value | tr '\n' ' '
        echo
    done
}
karte=$(awk '/AppleT2|Apple T2/ {print $1; exit}' /proc/asound/cards)
# eine Zeile je Zustand; ausgegeben wird sie nur, wenn sie sich ändert
zustand() {
    echo "Standard=$(timeout 2 pactl get-default-sink 2>&1 | head -1)"
    timeout 2 pactl list short sinks 2>&1 | awk '{print "Ausgang=" $2 "(" $NF ")"}'
    timeout 2 pactl list cards 2>/dev/null | grep -E '^[[:space:]]*Active Profile:' | sed 's/^[[:space:]]*//'
    timeout 2 pactl list sinks 2>/dev/null | grep -E '^[[:space:]]*Active Port:' | sed 's/^[[:space:]]*//'
    if [ -n "$karte" ] && command -v amixer >/dev/null; then
        echo "Buchse=$(amixer -c "$karte" cget iface=CARD,name='Codec Output Jack' 2>&1 | sed -n 's/^ *: values=//p')"
    fi
    echo "PIDs=$(pidof pipewire)/$(pidof wireplumber)/$(pidof pipewire-pulse)/$(pidof pulseaudio)"
}

start=$(date '+%Y-%m-%d %H:%M:%S')
{
    echo "== System"
    cat /sys/class/dmi/id/product_name 2>/dev/null; uname -r
    dpkg -l | awk '/^ii/ && $2 ~ /^(pipewire|wireplumber|pulseaudio|libspa-0.2-modules|alsa-ucm-conf|apple-t2-audio-config|t2-dsp|linux-t2|rekindle-airplay|rekindle-mac-t2)/ {print $2, $3}'
    echo "== Soundkarten"; cat /proc/asound/cards
    echo "== Dienste vorher"; dienste
    echo "== Änderungen in $DAUER Sekunden"
} >"$OUT" 2>&1

echo "Aufzeichnung läuft $DAUER Sekunden, bitte das Video weiterlaufen lassen …"
timeout "$DAUER" pactl subscribe 2>&1 | grep --line-buffered -E "on (sink|card|server) " \
    | while read -r z; do echo "$(date +%T.%1N) $z"; done >"$OUT.ereignisse" &
alt=""
ende=$((SECONDS + DAUER))
while [ "$SECONDS" -lt "$ende" ]; do
    neu=$(zustand | tr '\n' ';')
    [ "$neu" != "$alt" ] && echo "$(date +%T.%1N) $neu" >>"$OUT"
    alt="$neu"
    sleep 0.3
done
wait
{
    echo "== Dienste nachher"; dienste
    echo "== PulseAudio-Ereignisse (gezählt)"
    cut -d' ' -f2- "$OUT.ereignisse" | sort | uniq -c | sort -rn | head -20
    echo "== PulseAudio-Ereignisse (erste 40)"; head -40 "$OUT.ereignisse"
    echo "== Protokoll der Tondienste"
    journalctl --user --since "$start" --no-pager -o short-precise -u pipewire -u pipewire-pulse -u wireplumber -u pulseaudio | tail -60
    echo "== Kernel (Aufzeichnung)"
    sudo journalctl -k --since "$start" --no-pager | tail -40
    echo "== Kernel (Ton seit dem Start)"
    sudo journalctl -k -b --no-pager | grep -iE "t2bce|aaudio|snd|audio" | tail -40
} >>"$OUT" 2>&1
rm -f "$OUT.ereignisse"
echo "Fertig: $OUT"
