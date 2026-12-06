#!/usr/bin/env bash
# mac-hw-check – prüft, welche Mac-Hardware unter einem Linux-Live-System funktioniert.
# Aufruf (im Live-System, Terminal):   bash mac-hw-check.sh
# Ergebnis: Bericht als Markdown-Datei im aktuellen Verzeichnis (enthält KEINE Seriennummer).
set -u
BATRAW=""
export LC_ALL=C

SUDO=""
if [[ $EUID -ne 0 ]] && sudo -n true 2>/dev/null; then SUDO="sudo -n"; fi

rd()   { cat "$1" 2>/dev/null | tr -d '\0' | head -n1; }
has()  { command -v "$1" >/dev/null 2>&1; }
dmsg() { $SUDO dmesg 2>/dev/null || journalctl -k -b --no-pager 2>/dev/null; }

MODEL=$(rd /sys/class/dmi/id/product_name)
BIOS=$(rd /sys/class/dmi/id/bios_version)
. /etc/os-release 2>/dev/null
DISTRO="${PRETTY_NAME:-unbekannt}"
DESKTOP="${XDG_CURRENT_DESKTOP:-${DESKTOP_SESSION:-unbekannt}} (${XDG_SESSION_TYPE:-?})"
KERNEL=$(uname -r)
RAM=$(awk '/MemTotal/{printf "%.1f GB", $2/1048576}' /proc/meminfo)
SLUG=$(echo "${MODEL}-${ID:-linux}" | tr -c 'A-Za-z0-9.-' '_' | sed 's/_*$//')
OUT="mac-hw-check-${SLUG}-$(date +%Y%m%d-%H%M).md"
DMESG=$(dmsg)

declare -a ROWS
row() { ROWS+=("| $1 | $2 | $3 |"); }   # Bereich | Status | Details
OK="✅"; WARN="⚠️"; BAD="❌"; NA="–"

# ---------- Grafik ----------
gpus=""
for d in /sys/class/drm/card[0-9]; do
  [[ -e "$d/device/vendor" ]] || continue
  v=$(rd "$d/device/vendor"); p=$(rd "$d/device/device")
  drv=$(basename "$(readlink -f "$d/device/driver" 2>/dev/null)" 2>/dev/null)
  name=""
  has lspci && name=$(lspci -s "$(basename "$(readlink -f "$d/device")")" 2>/dev/null | cut -d' ' -f2- | sed 's/^[^:]*: //')
  gpus+="${name:-$v:$p} → Treiber **${drv:-keiner}**; "
done
if [[ -n "$gpus" ]]; then row "Grafik" "$OK" "${gpus%; }"; else row "Grafik" "$BAD" "keine DRM-Karte gefunden"; fi

sw=$($SUDO cat /sys/kernel/debug/vgaswitcheroo/switch 2>/dev/null | tr '\n' ' ')
if [[ -d /sys/bus/platform/drivers/apple-gmux ]] || grep -q apple_gmux /proc/modules 2>/dev/null; then
  row "Grafik-Umschaltung (gmux)" "$OK" "apple-gmux geladen. ${sw:+vgaswitcheroo: $sw}"
elif [[ "$MODEL" =~ MacBookPro(8,[23]|9,1|10,1|11,[35]) ]]; then
  row "Grafik-Umschaltung (gmux)" "$WARN" "Modell hat 2 GPUs, apple-gmux aber nicht aktiv"
else
  row "Grafik-Umschaltung (gmux)" "$NA" "nicht relevant"
fi

# ---------- Display ----------
disp=""
for c in /sys/class/drm/card*-*; do
  [[ "$(rd "$c/status")" == connected ]] || continue
  disp+="$(basename "$c" | sed 's/^card[0-9]-//'): $(rd "$c/modes"); "
done
if [[ -n "$disp" ]]; then row "Bildschirm" "$OK" "${disp%; }"; else row "Bildschirm" "$WARN" "kein verbundener Ausgang gemeldet"; fi

bl=$(ls /sys/class/backlight 2>/dev/null | tr '\n' ' ')
if [[ -n "$bl" ]]; then row "Helligkeit Bildschirm" "$OK" "$bl"
elif [[ "$MODEL" =~ ^MacPro ]]; then row "Helligkeit Bildschirm" "$NA" "Desktop"
else row "Helligkeit Bildschirm" "$BAD" "kein Backlight-Gerät"; fi

# ---------- WLAN / Bluetooth ----------
wifi=""
for n in /sys/class/net/*; do
  [[ -d "$n/wireless" || -d "$n/phy80211" ]] || continue
  wifi+="$(basename "$n") (Treiber $(basename "$(readlink -f "$n/device/driver")"))"
done
bcm=""; has lspci && bcm=$(lspci -nn 2>/dev/null | grep -i -E 'network controller' | sed 's/^[^:]*: //' | head -1)
if [[ -n "$wifi" ]]; then row "WLAN" "$OK" "$wifi – $bcm"
else
  fw=$(grep -i -E 'brcmf|b43|wl_|firmware' <<<"$DMESG" | grep -i -E 'fail|error|missing' | head -2 | tr '\n' ' ')
  row "WLAN" "$BAD" "keine WLAN-Schnittstelle. Chip: ${bcm:-?}. ${fw}"
fi

if ls /sys/class/bluetooth/hci* >/dev/null 2>&1; then row "Bluetooth" "$OK" "$(ls /sys/class/bluetooth | tr '\n' ' ')"
else row "Bluetooth" "$BAD" "kein hci-Gerät"; fi

# ---------- Ton ----------
cards=$(sed -n 's/^ *[0-9]* \[\([^]]*\)\].*: \(.*\)$/\1: \2/p' /proc/asound/cards 2>/dev/null | tr '\n' ';')
codecs=$(cat /proc/asound/card*/codec#* 2>/dev/null | grep -m3 '^Codec:' | sed 's/Codec: //' | tr '\n' ';')
if grep -qi 'CS8409' <<<"$codecs"; then
  if grep -q snd_hda_codec_cs8409 /proc/modules && grep -qi 'macbookpro\|apple' <<<"$(modinfo snd_hda_codec_cs8409 2>/dev/null)"; then
    row "Ton" "$WARN" "CS8409 erkannt ($codecs) – Ausgabe manuell prüfen"
  else
    row "Ton" "$BAD" "CS8409 (Mac 2016+): ohne Zusatztreiber meist stumm – manuell prüfen. $codecs"
  fi
elif [[ -n "$cards" ]]; then row "Ton" "$OK" "Karten: $cards Codec: $codecs (Lautsprecher manuell prüfen)"
else row "Ton" "$BAD" "keine Soundkarte"; fi

# ---------- Kamera ----------
vid=$(ls /dev/video* 2>/dev/null | tr '\n' ' ')
cam_pci=""; has lspci && cam_pci=$(lspci -nn 2>/dev/null | grep -i '14e4:1570' | head -1)
if [[ "$MODEL" =~ ^MacPro ]]; then row "Kamera" "$NA" "keine eingebaute Kamera"
elif [[ -n "$cam_pci" && -z "$vid" ]]; then row "Kamera" "$BAD" "FaceTime HD (PCIe 14e4:1570) gefunden, Treiber facetimehd fehlt"
elif [[ -n "$vid" ]]; then row "Kamera" "$OK" "$vid $(grep -q facetimehd /proc/modules && echo '(facetimehd)')"
else row "Kamera" "$WARN" "kein /dev/video* gefunden"; fi

# ---------- Eingabe ----------
inputs=$(grep '^N: Name=' /proc/bus/input/devices | sed 's/N: Name=//; s/"//g')
kbd=$(grep -i -E 'apple.*keyboard|applespi|Apple Internal' <<<"$inputs" | head -1)
tp=$(grep -i -E 'bcm5974|trackpad|touchpad|applespi' <<<"$inputs" | head -1)
if [[ "$MODEL" =~ ^MacPro ]]; then
  row "Tastatur/Trackpad" "$NA" "Desktop – externe Geräte: $(grep -i -E 'keyboard|mouse|trackpad' <<<"$inputs" | head -3 | tr '\n' ';')"
else
  [[ -n "$kbd" ]] && row "Tastatur (intern)" "$OK" "$kbd" || row "Tastatur (intern)" "$BAD" "nicht gefunden"
  [[ -n "$tp"  ]] && row "Trackpad" "$OK" "$tp"  || row "Trackpad" "$BAD" "nicht gefunden"
fi
fnmode=$(rd /sys/module/hid_apple/parameters/fnmode)
[[ -n "$fnmode" ]] && row "Fn-Tasten-Modus (hid_apple)" "$OK" "fnmode=$fnmode (1=Medientasten zuerst, 2=F-Tasten zuerst)"

kbl=$(ls -d /sys/class/leds/*kbd_backlight* 2>/dev/null | xargs -r -n1 basename | tr '\n' ' ')
if [[ "$MODEL" =~ ^(MacPro|iMac) ]]; then :
elif [[ -n "$kbl" ]]; then row "Tastaturbeleuchtung" "$OK" "$kbl"
else row "Tastaturbeleuchtung" "$BAD" "kein kbd_backlight-LED-Gerät"; fi

# ---------- Touch Bar ----------
if [[ "$MODEL" =~ MacBookPro1[3-6], ]]; then
  ib=""; has lsusb && ib=$(lsusb 2>/dev/null | grep -i -E '05ac:(8302|8102|8600)' | head -1)
  apple_usb=$(has lsusb && lsusb 2>/dev/null | grep -i '05ac:' | sed 's/.*ID //' | tr '\n' ';')
  tbdrv=$(ls /sys/bus/hid/drivers 2>/dev/null | grep -i -E 'appletb|apple-ib|tb' | tr '\n' ' ')
  if [[ -n "$tbdrv" ]]; then row "Touch Bar" "$OK" "HID-Treiber: $tbdrv"
  else row "Touch Bar" "$BAD" "kein Touch-Bar-Treiber aktiv (iBridge: ${ib:-nicht gesehen}) – Esc/F-Tasten fehlen. Apple-USB-Geräte: ${apple_usb:-keine}"; fi
fi

# ---------- SMC / Lüfter / Akku ----------
smc=$(ls -d /sys/devices/platform/applesmc.768 2>/dev/null)
if [[ -n "$smc" ]]; then
  fans=$(find /sys/devices/platform/applesmc.768 -maxdepth 3 -name 'fan*_input' 2>/dev/null | sort | while read -r f; do printf "%s U/min " "$(rd "$f")"; done)
  mbp=$(systemctl is-active mbpfan 2>/dev/null); [[ "$mbp" == active ]] || mbp="nicht aktiv"
  row "SMC / Lüfter" "$OK" "applesmc aktiv. Lüfter: ${fans:-nicht lesbar}. mbpfan: $mbp"
else row "SMC / Lüfter" "$BAD" "applesmc nicht geladen – Lüftersteuerung nur durch Firmware"; fi

temp=$(for z in /sys/class/thermal/thermal_zone*/temp; do rd "$z"; done | sort -n | tail -1)
[[ -n "$temp" ]] && row "Höchste Temperatur" "$OK" "$((temp/1000)) °C"

bat=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -1)
if [[ -n "$bat" ]]; then
  # gleiche Einheit erzwingen: entweder energy_* (µWh) oder charge_* (µAh)
  if [[ -e "$bat/energy_full" && -e "$bat/energy_full_design" ]]; then full=$(rd "$bat/energy_full"); design=$(rd "$bat/energy_full_design"); now=$(rd "$bat/energy_now")
  else full=$(rd "$bat/charge_full"); design=$(rd "$bat/charge_full_design"); now=$(rd "$bat/charge_now"); fi
  health="?"; [[ "$full" =~ ^[0-9]+$ && "$design" =~ ^[0-9]+$ && "$design" -gt 0 ]] && health="$((100*full/design)) %"
  cap=$(rd "$bat/capacity"); [[ "$now" =~ ^[0-9]+$ && "$full" =~ ^[0-9]+$ && "$full" -gt 0 ]] && cap="$cap (berechnet $((100*now/full)))"
  st="$OK"; [[ "$health" =~ ^([0-9]+) && ( ${BASH_REMATCH[1]} -gt 110 || ${BASH_REMATCH[1]} -lt 1 ) ]] && st="$WARN"
  row "Akku" "$st" "Ladung ${cap} %, $(rd "$bat/status"), Zustand $health, Zyklen: $(rd "$bat/cycle_count")"
  BATRAW=$(cat "$bat/uevent" 2>/dev/null | grep -v -i serial)
fi

# ---------- Speicher / Schlaf / Boot ----------
row "Datenträger" "$OK" "$(lsblk -dno NAME,MODEL,SIZE,TRAN 2>/dev/null | grep -v -E '^(loop|sr|zram|md)' | tr -s ' ' | tr '\n' ';')"
row "Ruhezustand-Modi" "$WARN" "mem_sleep: $(rd /sys/power/mem_sleep) – Aufwachen manuell testen"
efi="BIOS/Legacy"; [[ -d /sys/firmware/efi ]] && efi="EFI $(rd /sys/firmware/efi/fw_platform_size)-Bit"
row "Boot-Modus" "$OK" "$efi"
tb=$(ls /sys/bus/thunderbolt/devices 2>/dev/null | wc -l)
row "Thunderbolt" "$([[ $tb -gt 0 ]] && echo "$OK" || echo "$NA")" "$tb Geräte im Bus"

# ---------- Kernel-Meldungen ----------
errs=$(grep -i -E 'error|fail|firmware' <<<"$DMESG" | grep -v -i -E 'acpi.*(AE_NOT_FOUND|could not resolve)|ignoring|deprecated' | tail -25)

# ---------- Bericht ----------
# In den aktuellen Ordner schreiben; falls schreibgeschützt (z. B. SMB-Freigabe) ins Home-Verzeichnis
if ! ( : > "$OUT" ) 2>/dev/null; then OUT="$HOME/$OUT"; fi
{
  echo "# Mac-Hardware-Check: ${MODEL:-unbekannt}"
  echo
  echo "| | |"; echo "|---|---|"
  echo "| Modell | **${MODEL}** (Firmware ${BIOS}) |"
  echo "| System | ${DISTRO} |"
  echo "| Desktop | ${DESKTOP} |"
  echo "| Kernel | ${KERNEL} |"
  echo "| RAM gesamt / belegt | ${RAM} / $(free -m | awk '/Mem:/{printf "%.1f GB", $3/1024}') |"
  echo "| Datum | $(date '+%Y-%m-%d %H:%M') |"
  echo
  echo "## Automatische Prüfung"
  echo
  echo "| Bereich | Status | Details |"; echo "|---|---|---|"
  printf '%s\n' "${ROWS[@]}"
  echo
  echo "## Kernel-Meldungen (Fehler/Firmware, letzte 25)"
  echo; echo '```'; echo "${errs:-keine}"; echo '```'
  echo
  echo "## PCI-Geräte"
  echo; echo '```'; (has lspci && lspci -nnk 2>/dev/null | grep -E -A2 'VGA|3D|Display|Network|Audio|Multimedia|Camera') || echo "lspci fehlt"; echo '```'
  echo
  echo "## Akku (Rohwerte)"
  echo; echo '```'; echo "${BATRAW:-kein Akku}"; echo '```'
  echo
  echo "## USB-Geräte"
  echo; echo '```'; (has lsusb && lsusb 2>/dev/null) || echo "lsusb fehlt"; echo '```'
} > "$OUT"

echo
printf '%s\n' "${ROWS[@]}" | sed 's/^| //; s/ |$//; s/ | /  ·  /g'
echo
if [[ -s "$OUT" ]]; then echo "Bericht gespeichert: $(cd "$(dirname "$OUT")" && pwd)/$(basename "$OUT")"
else echo "FEHLER: Bericht konnte nicht gespeichert werden ($OUT)"; fi
[[ -z "$SUDO" && $EUID -ne 0 ]] && echo "Hinweis: ohne sudo fehlen evtl. Kernel-Meldungen und GPU-Umschaltung."
