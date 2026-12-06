# PolyOS – eigene ujust-Befehle (zusätzlich zu allen Bazzite-Befehlen)
# Anzeigen mit:  ujust --choose   oder   ujust polyos

# Übersicht aller PolyOS-Befehle
[group("polyos")]
polyos:
    @echo "PolyOS – Kompatibilitäts-Ebenen"
    @echo ""
    @echo "  Linux-Apps    : nativ + Flatpak (Discover) + Distrobox (BoxBuddy)"
    @echo "  Windows-Apps  : Bottles / Lutris / Heroic  (.exe doppelklicken)"
    @echo "  Steam-Spiele  : Steam + Proton (vorinstalliert)"
    @echo "  Android-Apps  : ujust setup-android   (Waydroid, einmalig)"
    @echo "  macOS-Apps    : ujust setup-macos     (Darling, experimentell)"
    @echo "  Emulatoren    : im Startmenü unter 'Spiele'"
    @echo ""
    @echo "  Status        : ujust polyos-status"

# Android-Unterstützung einrichten (Waydroid, lädt ca. 1 GB Android-Image)
[group("polyos")]
setup-android:
    #!/usr/bin/bash
    set -euo pipefail
    echo "Starte die Waydroid-Einrichtung von Bazzite (Android ohne Google-Dienste)."
    ujust setup-waydroid init
    waydroid prop set persist.waydroid.multi_windows true || true
    echo ""
    echo "Fertig. Starte 'Waydroid' einmal aus dem Startmenü."
    echo "APK-Dateien lassen sich danach per Doppelklick installieren."
    echo "Google Play / ARM-Übersetzung nachrüsten:  ujust setup-waydroid configure"

# macOS-Kompatibilität (Darling) in einer Distrobox einrichten – EXPERIMENTELL
[group("polyos")]
setup-macos:
    #!/usr/bin/bash
    set -euo pipefail
    BOX=darling
    echo "ACHTUNG: Darling ist experimentell. Kommandozeilen-Programme laufen meist,"
    echo "grafische macOS-Apps nur in Einzelfällen. Es gibt aktuell keine Software,"
    echo "die beliebige macOS-Apps unter Linux zuverlässig ausführt."
    echo ""
    read -rp "Trotzdem einrichten? [j/N] " ok
    [[ "${ok,,}" == "j" ]] || exit 0

    if ! distrobox list | grep -qw "$BOX"; then
      distrobox create --yes --name "$BOX" --image docker.io/library/ubuntu:24.04
    fi

    TAG=$(curl -fsSL https://api.github.com/repos/darlinghq/darling/releases/latest | jq -r .tag_name)
    URL=$(curl -fsSL https://api.github.com/repos/darlinghq/darling/releases/latest \
          | jq -r '.assets[] | select(.name|test("^debs_.*\\.zip$")) | .browser_download_url')
    echo "Lade Darling ${TAG} …"
    TMP=$(mktemp -d)
    curl -fL --progress-bar -o "$TMP/debs.zip" "$URL"

    distrobox enter "$BOX" -- bash -c "
      set -e
      sudo apt-get update
      sudo apt-get install -y unzip
      cd '$TMP' && unzip -o debs.zip -d debs
      sudo apt-get install -y \$(find '$TMP/debs' -name '*.deb' ! -name '*-dbgsym*')
    "
    rm -rf "$TMP"

    distrobox-export --bin /usr/bin/darling --export-path "$HOME/.local/bin" --container "$BOX" || true
    echo ""
    echo "Fertig. Starten mit:  darling shell"
    echo "macOS-Programm:      darling /pfad/zu/App.app/Contents/MacOS/<Programm>"

# Zeigt den Zustand aller Kompatibilitäts-Ebenen
[group("polyos")]
polyos-status:
    #!/usr/bin/bash
    ok()   { printf "  \e[32m✔\e[0m %s\n" "$1"; }
    miss() { printf "  \e[33m✘\e[0m %s  → %s\n" "$1" "$2"; }
    echo "PolyOS Status:"
    command -v steam >/dev/null && ok "Steam + Proton" || miss "Steam" "Image defekt?"
    flatpak info com.usebottles.bottles >/dev/null 2>&1 && ok "Windows-Apps (Bottles)" \
      || miss "Bottles" "Flatpaks werden beim ersten Start installiert (Internet nötig)"
    if [[ -d /var/lib/waydroid/images ]] || [[ -f /var/lib/waydroid/waydroid.cfg ]]; then
      ok "Android (Waydroid)"
    else
      miss "Android" "ujust setup-android"
    fi
    distrobox list 2>/dev/null | grep -qw darling && ok "macOS (Darling, experimentell)" \
      || miss "macOS" "ujust setup-macos"
    n=$(rpm -qa | grep -cE '^(art|photo|light|vector|design|film|effect|pdf)craft-' || true)
    ok "ArtCraft-Apps: ${n}/8 installiert"
    e=$(flatpak list --app --columns=application 2>/dev/null | grep -cE 'RetroArch|dolphin-emu|PCSX2|RPCS3|PPSSPP|Cemu|xemu|melonDS|Azahar|Flycast|mGBA|Ryujinx|DuckStation|RMG' || true)
    ok "Emulatoren: ${e} installiert"
