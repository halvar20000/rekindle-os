#!/bin/sh
# Rekindle: prüft, ob alles da ist, was Rekindle auf Apple Silicon (M1/M2) braucht. Ändert nichts.
#   sh tools/asahi-check.sh            (läuft unter macOS und Linux; braucht nur curl)
# Prüft: Debian-Bananas-Installer und -Archiv (Asahi-Pakete für Debian), Cutefish-Nightly für arm64
# und ob die in packages/cutefish-freeze/FREEZE.txt eingefrorenen Fassungen auch für arm64 vorliegen.
# Die Ausgabe bitte komplett an Claude schicken (landet auch in ~/rekindle-asahi-check.txt).
REPO=$(cd "$(dirname "$0")/.." 2>/dev/null && pwd)
OUT="$HOME/rekindle-asahi-check.txt"
T=$(mktemp -d 2>/dev/null || mktemp -d -t rekindle)
trap 'rm -rf "$T"' EXIT
get() { curl -fsSL --max-time 60 "$1" -o "$2" 2>/dev/null; }
FREEZE="$REPO/packages/cutefish-freeze/FREEZE.txt"
if [ ! -f "$FREEZE" ]; then   # ohne Repo (z. B. per curl unter macOS gestartet)
    FREEZE="$T/FREEZE.txt"
    get https://raw.githubusercontent.com/halvar20000/rekindle-os/${BRANCH:-main}/packages/cutefish-freeze/FREEZE.txt "$FREEZE" || : > "$FREEZE"
fi
pkglist() { awk '/^Package:/{p=$2}/^Version:/{print p, $2}' "$1" | sort -u; }

{
echo "== Rekindle Apple-Silicon-Check $(date -u +%Y-%m-%dT%H:%MZ) auf $(uname -sm)"
if [ "$(uname -s)" = Darwin ]; then
    echo "macOS $(sw_vers -productVersion 2>/dev/null), Modell $(sysctl -n hw.model 2>/dev/null), Chip $(sysctl -n machdep.cpu.brand_string 2>/dev/null)"
    echo "-- Freier Platz / APFS:"; diskutil apfs list 2>/dev/null | grep -E "Container Reference|Capacity (In Use|Not Allocated)|Size \(Capacity Ceiling\)|FileVault" | head -12
fi

echo; echo "== 1. Debian-Bananas-Installer (https://bananas-archive.debian.net/install)"
if get https://bananas-archive.debian.net/install "$T/install"; then
    if gzip -t "$T/install" 2>/dev/null; then gunzip -c "$T/install" > "$T/install.sh"; else cp "$T/install" "$T/install.sh"; fi
    grep -nE "export |https?://|INSTALLER|REPO_BASE" "$T/install.sh" | head -30
    DATA=$(sed -n 's/^ *export INSTALLER_DATA=\(.*\)$/\1/p' "$T/install.sh" | head -1 | tr -d '"'"'")
    if [ -n "$DATA" ] && get "$DATA" "$T/data.json"; then
        echo "-- Systeme im Installer ($DATA):"
        tr '{},' '\n\n\n' < "$T/data.json" | grep -E '"(name|package|size|image|source|boot_object|next_object|supported_fw)"' | head -60
    else
        echo "Installer-Daten nicht gefunden (INSTALLER_DATA=$DATA)"
    fi
else
    echo "NICHT erreichbar"
fi

echo; echo "== 2. Debian-Bananas-Archiv (Kernel, m1n1, U-Boot, Mesa für Apple Silicon)"
found=""
for base in https://bananas-archive.debian.net https://bananas-archive.debian.net/debian http://bananas.debian.net/bananas-archive; do
    for suite in trixie-bananas forky-bananas unstable-bananas; do
        if get "$base/dists/$suite/Release" "$T/Release"; then
            echo "-- $base $suite:"; grep -E "^(Origin|Label|Suite|Codename|Date|Architectures):" "$T/Release"
            if get "$base/dists/$suite/main/binary-arm64/Packages.gz" "$T/P.gz" && gunzip -f "$T/P.gz"; then
                pkglist "$T/P" | tr '\n' ';'; echo
            fi
            found=1
        fi
    done
    [ -n "$found" ] && break
done
[ -n "$found" ] || echo "Kein Bananas-Archiv gefunden (Adressen geändert?)"

echo; echo "== 3. Cutefish-Nightly für arm64 (https://download.cutefish.org/debian trixie-nightly)"
C=https://download.cutefish.org/debian
if get "$C/dists/trixie-nightly/Release" "$T/CRelease"; then
    grep -E "^(Date|Architectures|Components):" "$T/CRelease"
    if get "$C/dists/trixie-nightly/main/binary-arm64/Packages.gz" "$T/C.gz" && gunzip -f "$T/C.gz"; then
        pkglist "$T/C" > "$T/carm"
        echo "arm64-Pakete: $(wc -l < "$T/carm" | tr -d ' ')"
        echo "-- Vergleich mit FREEZE.txt (eingefroren für amd64):"
        grep -v '^#' "$FREEZE" | while read -r p v; do
            a=$(awk -v p="$p" '$1==p{print $2}' "$T/carm" | tail -1)
            if [ -z "$a" ]; then echo "  FEHLT   $p"
            elif [ "$a" = "$v" ]; then echo "  gleich  $p $v"
            else echo "  anders  $p arm64=$a freeze=$v"; fi
        done
        echo "-- Nur arm64:"; awk '{print $1}' "$T/carm" | while read -r p; do grep -q "^$p " "$FREEZE" || echo "  $p"; done
    else
        echo "KEIN binary-arm64 im Cutefish-Archiv"
    fi
    get "$C/dists/trixie-nightly/main/source/Sources.gz" "$T/S.gz" && echo "Quellpakete (deb-src): ja" || echo "Quellpakete (deb-src): nein"
else
    echo "Cutefish-Archiv NICHT erreichbar"
fi
get https://download.cutefish.org/iso/nightly/LATEST-arm64 "$T/la" && echo "Cutefish-ISO arm64: $(cat "$T/la")" || echo "Cutefish-ISO arm64: keins (LATEST-arm64 fehlt)"
} 2>&1 | tee "$OUT"
echo; echo "Gespeichert in $OUT"
