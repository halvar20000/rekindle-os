#!/bin/bash
# Rekindle auf Apple Silicon (M1/M2): macht aus einem frisch installierten Debian 13 von Debian Bananas
# (Asahi-Kernel, -Firmware und -Grafik für Debian; Abbild "Konsole") ein Rekindle OS mit Cutefish-Oberfläche.
#
#   sudo tools/asahi-setup.sh                 alles: Cutefish (arm64), Rekindle-Pakete, Rekindle-Fassungen
#                                             von Compositor, Files, Einstellungen und Terminal
#   sudo tools/asahi-setup.sh --ohne-patches  Cutefish unverändert (schneller, falls ein Patch nicht passt)
#   sudo tools/asahi-setup.sh --airplay       zusätzlich OwnTone + rekindle-airplay (HomePod), ~10 min länger
#   sudo tools/asahi-setup.sh --image         im chroot eines Abbilds (tools/build-asahi-image.sh): ohne
#                                             Geräteprüfung und ohne Fragen
#
# Läuft auf dem Mac selbst (arm64, nativ, kein Cross-Build). Kann mehrfach laufen (z. B. nach git pull);
# es baut dann neu und installiert die neuen Fassungen. Protokoll: /var/log/rekindle-asahi-setup.log
set -uo pipefail
REPO=$(cd "$(dirname "$0")/.." && pwd)
W=${W:-/var/tmp/rekindle-asahi}
LOG=/var/log/rekindle-asahi-setup.log
PATCHES=1; AIRPLAY=0; IMAGE=0
for a in "$@"; do
    case "$a" in
        --ohne-patches) PATCHES=0 ;;
        --airplay) AIRPLAY=1 ;;
        --image) IMAGE=1 ;;
        *) echo "Unbekannte Option: $a" >&2; exit 2 ;;
    esac
done
[ "$(id -u)" -eq 0 ] || { echo "Bitte mit sudo starten." >&2; exit 1; }
exec > >(tee -a "$LOG") 2>&1
log() { echo; echo "== $*"; }
die() { echo "FEHLER: $*" >&2; exit 1; }
export DEBIAN_FRONTEND=noninteractive
APT="apt-get -y -q -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold"

log "Rekindle für Apple Silicon $(date -Is) (Repo $(git -C "$REPO" rev-parse --short HEAD 2>/dev/null))"
ARCH=$(dpkg --print-architecture)
[ "$ARCH" = arm64 ] || die "Das ist $ARCH, nicht arm64. Dieses Skript ist für Apple Silicon (M1/M2)."
. /etc/os-release
echo "System: $PRETTY_NAME ($ARCH)"
[ "${VERSION_CODENAME:-}" = trixie ] || echo "WARNUNG: kein Debian 13 (trixie), sondern '${VERSION_CODENAME:-?}'. Cutefish ist für trixie gebaut; es kann trotzdem gehen."
if [ "$IMAGE" = 0 ]; then
    compat=$(tr '\0' ' ' 2>/dev/null < /proc/device-tree/compatible || true)
    model=$(tr -d '\0' 2>/dev/null < /proc/device-tree/model || true)
    case "$compat" in
        *apple,*) echo "Gerät: $model ($compat)" ;;
        *) [ "${FORCE:-0}" = 1 ] || die "Kein Apple-Silicon-Mac erkannt ($compat). Mit FORCE=1 trotzdem." ;;
    esac
    echo "Kernel: $(uname -r), Seitengröße $(getconf PAGESIZE)"
fi
grep -rqs bananas /etc/apt/sources.list.d/ /etc/apt/sources.list \
    && echo "Debian-Bananas-Quellen: vorhanden" \
    || echo "WARNUNG: keine Debian-Bananas-Quellen gefunden. Ohne sie fehlen Asahi-Kernel und -Grafik."

log "1/6 Werkzeuge"
apt-get update -q || die "apt-get update fehlgeschlagen (Netz?)"
$APT install git curl ca-certificates gnupg dpkg-dev debhelper devscripts equivs build-essential fakeroot xz-utils \
    || die "Werkzeuge konnten nicht installiert werden"

log "2/6 Cutefish-Paketquelle (Nightly, arm64) eintragen"
gpg --batch --yes --dearmor -o /usr/share/keyrings/cutefish-archive-keyring.gpg \
    < "$REPO/packages/cutefish-freeze/cutefish-archive-key.asc"
cat > /etc/apt/sources.list.d/cutefish.sources <<EOT
# Rekindle (tools/asahi-setup.sh): Cutefish-Oberfläche, Nightly für arm64
Types: deb deb-src
URIs: https://download.cutefish.org/debian
Suites: trixie-nightly
Components: main
Signed-By: /usr/share/keyrings/cutefish-archive-keyring.gpg
EOT
# Aus dem Cutefish-Archiv nur Cutefish selbst bevorzugen; alles andere (Kernel, Mesa, Bibliotheken) bleibt
# bei Debian/Bananas, solange es dort eine Fassung gibt. "zz-", damit die Pins der Rekindle-Fassungen
# (rekindle-cutefish-*.pref, Priorität 50) vorher gelesen werden und gewinnen.
cat > /etc/apt/preferences.d/zz-rekindle-asahi-cutefish.pref <<EOT
Package: cutefish-* xdg-desktop-portal-cutefish
Pin: origin download.cutefish.org
Pin-Priority: 500

Package: *
Pin: origin download.cutefish.org
Pin-Priority: 100
EOT
# Ersatzquelle Debian 13 aus einem früheren Lauf wieder entfernen (mischt Qt-Fassungen, geht nicht)
rm -f /etc/apt/sources.list.d/rekindle-trixie.sources /etc/apt/preferences.d/zz-rekindle-trixie.pref
apt-get update -q || die "apt-get update mit Cutefish-Quelle fehlgeschlagen"
apt-cache policy cutefish-core | sed -n '1,3p'
apt-cache show cutefish-core >/dev/null 2>&1 \
    || die "Im Cutefish-Archiv gibt es keine arm64-Pakete. Bitte tools/asahi-check.sh laufen lassen und Claude schicken."

if [ "${VERSION_CODENAME:-}" != trixie ]; then
    log "3/6 Cutefish für ${VERSION_CODENAME:-?} neu bauen (die Nightly ist für Debian 13 gebaut; dauert 1–2 Stunden)"
    "$REPO/tools/asahi-cutefish-build.sh" || echo "WARNUNG: nicht alles von Cutefish ließ sich bauen (siehe oben), es geht trotzdem weiter."
fi
log "3/6 Cutefish installieren"
CF=""
for p in $(grep -v '^#' "$REPO/packages/cutefish-freeze/FREEZE.txt" | awk '{print $1}'); do
    case "$p" in *-dev|cutefish-installer) continue ;; esac
    if apt-get install -s -q "$p" >/dev/null 2>&1; then CF="$CF $p"; else echo "  nicht installierbar: $p"; fi
done
echo "Pakete:$CF"
# shellcheck disable=SC2086
$APT install $CF || die "Cutefish-Installation fehlgeschlagen (Ausgabe oben)"

mkdir -p "$W/debs"; rm -f "$W"/debs/*.deb
FAILED=""
build_dir() {   # build_dir <paketordner>: Rekindle-Paket mit debian/ bauen, .deb nach $W/debs
    local name; name=$(basename "$1")
    rm -rf "${W:?}/src/$name"; mkdir -p "$W/src"; cp -a "$1" "$W/src/$name"
    ( cd "$W/src/$name" && apt-get build-dep -y -q ./ >/dev/null && dpkg-buildpackage -us -uc -b >"$W/src/$name.log" 2>&1 ) \
        || { echo "  FEHLER beim Bau von $name (Log: $W/src/$name.log)"; tail -15 "$W/src/$name.log" 2>/dev/null; FAILED="$FAILED $name"; return 1; }
    find "$W/src" -maxdepth 1 -name '*.deb' ! -name '*-dbgsym_*' -exec mv {} "$W/debs/" \;
    echo "  ok: $name"
}

log "4/6 Rekindle-Pakete bauen"
RK="rekindle-archive-keyring rekindle-release rekindle-branding rekindle-desktop rekindle-mac-keys rekindle-hwsetup
    rekindle-welcome rekindle-backup rekindle-connect"
[ "$IMAGE" = 1 ] && RK="$RK rekindle-firstboot"   # Ersteinrichtung beim ersten Start (nur im Abbild aktiv)
for p in $RK; do build_dir "$REPO/packages/$p"; done
if [ "$AIRPLAY" = 1 ]; then
    if bash "$REPO/packages/owntone/build.sh" "$W/owntone" >"$W/owntone.log" 2>&1; then
        mv "$W"/owntone/owntone_*.deb "$W/debs/" && echo "  ok: owntone"
        build_dir "$REPO/packages/rekindle-airplay"
    else
        echo "  FEHLER beim Bau von OwnTone (Log: $W/owntone.log)"; FAILED="$FAILED owntone"
    fi
fi

if [ "$PATCHES" = 1 ]; then
    log "5/6 Rekindle-Fassungen von Cutefish bauen (Compositor, Files, Einstellungen, Terminal)"
    for p in cutefish-compositor cutefish-filemanager cutefish-settings cutefish-terminal; do
        dpkg-query -W -f '${Status}' "$p" 2>/dev/null | grep -q "ok installed" || { echo "  übersprungen (nicht installiert): $p"; continue; }
        V=$(dpkg-query -W -f '${Version}' "$p"); V=${V%%+rekindle*}; V=${V%%+asahi*}
        echo "  $p $V"
        S="$W/src-$p"; B="$W/build-$p"; rm -rf "$S" "$B"; mkdir -p "$S"
        # Quelle passend zur installierten Fassung: aus dem Cutefish-Archiv (deb-src), sonst aus Git
        ( cd "$S" && apt-get source -q --download-only "$p=$V" >/dev/null 2>&1 ) \
            || VER="$V" "$REPO/tools/cutefish-source-from-git.sh" "$p" "$S" >"$W/$p-src.log" 2>&1 \
            || { echo "  FEHLER: keine Quelle für $p $V (Log: $W/$p-src.log)"; FAILED="$FAILED $p"; continue; }
        if [ "$p" = cutefish-terminal ]; then args=("$B"); else args=("$S" "$B"); fi
        if bash "$REPO/packages/$p/build.sh" "${args[@]}" >"$W/$p.log" 2>&1; then
            find "$B" -maxdepth 1 -name "${p}_*.deb" -exec mv {} "$W/debs/" \;
            echo "  ok: $p (Rekindle-Fassung)"
        else
            echo "  FEHLER: $p mit Rekindle-Patches (Log: $W/$p.log), bleibt bei der Cutefish-Fassung"
            grep -E "^(Hunk|patching|dpkg-source: error|error:|.*error:)" "$W/$p.log" | head -8
            FAILED="$FAILED $p"
        fi
    done
else
    log "5/6 Rekindle-Fassungen von Cutefish: übersprungen (--ohne-patches)"
fi

log "6/6 Installieren"
echo 'rekindle-mac-keys rekindle-mac-keys/mode select mac' | debconf-set-selections
ls -1 "$W"/debs/
$APT install --allow-downgrades "$W"/debs/*.deb || die "Installation der Rekindle-Pakete fehlgeschlagen (Ausgabe oben)"

# Anmeldebildschirm von Cutefish als Standard, grafischer Start
DMSVC=$(dpkg -L cutefish-dm 2>/dev/null | grep -m1 -E '/systemd/system/[^/]+\.service$' | xargs -r basename)
DMBIN=$(dpkg -L cutefish-dm 2>/dev/null | grep -m1 -E '/s?bin/' || true)
if [ -n "$DMSVC" ]; then
    [ -n "$DMBIN" ] && echo "$DMBIN" > /etc/X11/default-display-manager 2>/dev/null || true
    systemctl enable --force "$DMSVC" && echo "Anmeldebildschirm: $DMSVC"
else
    echo "WARNUNG: cutefish-dm bringt keinen systemd-Dienst mit; Anmeldebildschirm bitte prüfen."
fi
systemctl set-default graphical.target

log "Ergebnis"
dpkg-query -W -f '${Package} ${Version}\n' 'rekindle-*' 'cutefish-compositor' 'cutefish-filemanager' 'cutefish-settings' \
    'cutefish-terminal' 'cutefish-core' 'owntone' 2>/dev/null | sed 's/^/  /'
[ -z "$FAILED" ] && echo "Alles gebaut." || echo "NICHT gebaut:$FAILED (Logs unter $W)"
if [ "$IMAGE" = 1 ]; then
    # Beim ersten Start fragt die Ersteinrichtung nach Sprache, Tastatur, Zeitzone, WLAN und Konto
    if dpkg-query -W -f '${Status}' rekindle-firstboot 2>/dev/null | grep -q "ok installed"; then
        mkdir -p /var/lib/rekindle && touch /var/lib/rekindle/firstboot-pending
        systemctl enable rekindle-firstboot.service && echo "Ersteinrichtung beim ersten Start: aktiv"
    else
        die "rekindle-firstboot fehlt – das Abbild hätte keinen Benutzer."
    fi
fi
if [ "$IMAGE" = 0 ]; then
    echo "Grafik: $(ls /dev/dri/ 2>/dev/null | tr '\n' ' ')"
    getent passwd | awk -F: '$3>=1000 && $3<60000 {print $1}' | grep -q . \
        || echo "HINWEIS: Es gibt noch keinen normalen Benutzer. Vor dem Neustart anlegen: sudo adduser <name> && sudo usermod -aG sudo <name>"
    echo "Fertig. Jetzt neu starten:  sudo reboot"
fi
