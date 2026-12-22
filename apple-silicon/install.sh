#!/bin/sh
# Rekindle OS auf einem Apple-Silicon-Mac (M1/M2) neben macOS installieren – aus macOS heraus.
# Stufe 2 (Beta, noch ungetestet). Im Terminal von macOS:
#   curl -fsSL https://raw.githubusercontent.com/halvar20000/rekindle-os/main/apple-silicon/install.sh | sh
#
# Ablauf: lädt das Rekindle-Abbild (GitHub-Release, in Teilen < 2 GB) vollständig herunter und prüft es, lädt
# dann den Asahi-Linux-Installer (cdn.asahilinux.org) und startet ihn mit dem Rekindle-Abbild. Der Asahi-Installer
# verkleinert auf Wunsch macOS, legt die Partitionen an und richtet den Startvorgang ein. macOS bleibt erhalten.
#   REKINDLE_BASE=…  Ordner-URL mit installer_data.json und parts.txt (Standard: Release apple-silicon-beta)
#   REKINDLE_TMP=…   Ablage für den Download (Standard: /tmp/rekindle-asahi; braucht ca. 4 GB frei)

# Klammer: sh liest so das ganze Skript, bevor es losläuft (curl | sh)
if true; then
    set -e
    BASE=${REKINDLE_BASE:-https://github.com/halvar20000/rekindle-os/releases/download/apple-silicon-beta}
    TMP=${REKINDLE_TMP:-/tmp/rekindle-asahi}
    export LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 PATH="/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

    echo
    echo "Rekindle OS für Apple Silicon (M1/M2) – Beta"
    echo "============================================"
    if [ ! -e /System ]; then echo "Bitte unter macOS starten (Terminal)."; exit 1; fi
    if ! arch -arm64 true 2>/dev/null; then echo "Das ist ein Intel-Mac. Dafür gibt es das normale Rekindle-ISO."; exit 1; fi
    chip=$(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo "?")
    echo "Mac:   $(sysctl -n hw.model 2>/dev/null), $chip, macOS $(sw_vers -productVersion)"
    case "$chip" in
        *M1*|*M2*) ;;
        *) echo "Rekindle unterstützt nur M1 und M2 (dieser Mac: $chip)."; exit 1 ;;
    esac
    case "$(sw_vers -productVersion)" in
        1[0-2].*|13.[0-4]|13.[0-4].*) echo "Bitte zuerst macOS aktualisieren (mindestens 13.5)."; exit 1 ;;
    esac
    free=$(df -g / | awk 'NR==2{print $4}')
    echo "Frei: ${free} GB in macOS (Rekindle braucht mindestens 40 GB, die der Installer von macOS abzweigt)"

    if [ -e "$TMP" ] && [ ! -d "$TMP/os" ]; then mv "$TMP" "$TMP-$(date +%Y%m%d-%H%M%S)"; fi
    mkdir -p "$TMP/os"; cd "$TMP"

    echo; echo "1/3 Rekindle-Abbild laden ($BASE)"
    curl -fsSL "$BASE/installer_data.json" -o installer_data.json.rekindle
    curl -fsSL "$BASE/parts.txt" -o parts.txt
    zip=$(sed -n 's/^# .*zusammengesetzt: \([^ ]*\) \([0-9a-f]*\))$/\1/p' parts.txt)
    sum=$(sed -n 's/^# .*zusammengesetzt: \([^ ]*\) \([0-9a-f]*\))$/\2/p' parts.txt)
    [ -n "$zip" ] && [ -n "$sum" ] || { echo "parts.txt unvollständig"; exit 1; }
    if [ -f "os/$zip" ] && [ "$(shasum -a 256 "os/$zip" | awk '{print $1}')" = "$sum" ]; then
        echo "  schon vorhanden und geprüft: $zip"
    else
        grep -v '^#' parts.txt | while read -r f s; do
            if [ -f "$f" ] && [ "$(shasum -a 256 "$f" | awk '{print $1}')" = "$s" ]; then echo "  $f: schon da"; continue; fi
            echo "  $f"
            curl -fL -# -C - --retry 10 --retry-delay 5 -o "$f" "$BASE/$f" || curl -fL -# --retry 10 -o "$f" "$BASE/$f"
            [ "$(shasum -a 256 "$f" | awk '{print $1}')" = "$s" ] || { echo "Prüfsumme falsch: $f – bitte Skript erneut starten."; rm -f "$f"; exit 1; }
        done
        echo "  zusammensetzen …"
        # shellcheck disable=SC2046
        cat $(grep -v '^#' parts.txt | awk '{print $1}') > "os/$zip"
        [ "$(shasum -a 256 "os/$zip" | awk '{print $1}')" = "$sum" ] || { echo "Prüfsumme des Abbilds falsch."; rm -f "os/$zip"; exit 1; }
        # shellcheck disable=SC2046
        rm -f $(grep -v '^#' parts.txt | awk '{print $1}')
        echo "  ok: os/$zip"
    fi

    echo; echo "2/3 Asahi-Linux-Installer laden (cdn.asahilinux.org)"
    INSTALLER_BASE=https://cdn.asahilinux.org/installer
    ver=$(curl -fsSL "$INSTALLER_BASE/latest")
    echo "  Version $ver"
    rm -rf inst; mkdir inst; cd inst
    curl -fsSL -o "installer-$ver.tar.gz" "$INSTALLER_BASE/installer-$ver.tar.gz"
    tar xf "installer-$ver.tar.gz"
    cp ../installer_data.json.rekindle installer_data.json

    echo; echo "3/3 Installer starten"
    echo "  Wichtig im Installer:"
    echo "  - 'r' = macOS verkleinern (Platz für Rekindle schaffen), dann 'f' = freien Platz für Rekindle nutzen."
    echo "  - Nur den freien Platz verwenden, den der Installer anlegt. Nichts an macOS selbst ändern."
    echo "  - Am Ende: Mac ausschalten, 15 s warten, Einschaltknopf GEDRÜCKT HALTEN, 'Rekindle OS' wählen"
    echo "    und den Anweisungen folgen (Passwort von macOS, 'Reduzierte Sicherheit' bestätigen)."
    echo
    export INSTALLER_BASE INSTALLER_DATA="$BASE/installer_data.json" REPO_BASE="$TMP"
    if [ "$USER" != root ]; then
        echo "Der Installer braucht Administratorrechte (Passwort von macOS):"
        exec caffeinate -dis sudo -E ./install.sh
    else
        exec caffeinate -dis ./install.sh
    fi
fi
