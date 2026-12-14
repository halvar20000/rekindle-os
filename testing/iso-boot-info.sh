#!/bin/bash
# Rekindle: Boot-Konfiguration eines ISOs untersuchen (nur lesend) -> iso-boot-info.txt
#   bash testing/iso-boot-info.sh <iso> [arbeitsordner von build-iso.sh]
ISO=$1; W=${2:-}
OUT=${OUT:-$HOME/iso-boot-info.txt}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
{
echo "== ISO: $ISO ($(stat -c %s "$ISO") Bytes)"
echo "== Boot-Images (xorriso)"; xorriso -indev "$ISO" -report_el_torito plain 2>/dev/null | grep -v "^$"
echo "== Konfigurationsdateien im ISO"
xorriso -indev "$ISO" -find / -type f \( -name '*.cfg' -o -name '*.conf' -o -name '*.efi' -o -name '*.EFI' -o -name 'efi.img' -o -name '*.img' \) 2>/dev/null
xorriso -osirrox on -indev "$ISO" -extract /boot/grub "$T/grub" -extract /EFI "$T/EFI" >/dev/null 2>&1
for f in $(find "$T" -type f -name '*.cfg' | sort); do echo; echo "=== ${f#$T} ==="; cat "$f"; done
echo; echo "== efi.img (EFI-Partition im ISO)"
EI=$(xorriso -indev "$ISO" -find / -name 'efi.img' 2>/dev/null | head -1 | tr -d "'")
if [ -n "$EI" ]; then
    xorriso -osirrox on -indev "$ISO" -extract "$EI" "$T/efi.img" >/dev/null 2>&1
    command -v mdir >/dev/null || echo "(mtools fehlt: sudo apt install mtools)"
    mdir -/ -i "$T/efi.img" :: 2>&1
    for c in $(mdir -/ -b -i "$T/efi.img" :: 2>/dev/null | grep -i '\.cfg$'); do echo "=== efi.img:$c ==="; mtype -i "$T/efi.img" "$c"; done
    strings "$T/efi.img" | grep -E "configfile|prefix|search " | sort -u | head -20
else
    echo "kein efi.img gefunden; El-Torito-EFI-Bild siehe oben"
fi
if [ -n "$W" ]; then
    echo; echo "== Arbeitsordner $W: Einträge in tree/boot/grub"
    grep -rn -E "menuentry|timeout|vmlinuz|source|configfile" "$W/tree/boot/grub" 2>/dev/null | head -60
    ls -la "$W/tree/live" 2>/dev/null
fi
} > "$OUT" 2>&1
echo "Bericht: $OUT"
