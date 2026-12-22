#!/bin/bash
# Rekindle: Cutefish auf dem Mac für die installierte Debian-Fassung neu bauen (z. B. Debian Testing von
# Debian Bananas). Die Cutefish-Nightly ist für Debian 13 gebaut und verlangt dessen Qt 6.8.2/libicu76 usw.;
# hier wird aus denselben Quellen (deb-src der Nightly) gegen die installierten Bibliotheken gebaut.
#   sudo tools/asahi-cutefish-build.sh        (ruft normalerweise tools/asahi-setup.sh auf)
# Ergebnis: lokale Paketquelle file:/var/lib/rekindle-asahi/cf-repo (Priorität 990), Fassungen +asahi1.
# Sie bleibt dauerhaft (apt braucht sie); tools/build-asahi-image.sh übernimmt sie ins Abbild.
# Gebaut wird nur, was sich aus der Nightly nicht installieren lässt; cutefish-webkit nur mit WEBKIT=1.
set -uo pipefail
REPO=$(cd "$(dirname "$0")/.." && pwd)
W=${W:-/var/tmp/rekindle-asahi}/cf
LREPO=${LREPO:-/var/lib/rekindle-asahi/cf-repo}
OLD=/var/tmp/rekindle-asahi/cf-repo   # bis 22.12.2026; /var/tmp wird im Abbild geleert
if [ -d "$OLD" ] && [ ! -d "$LREPO" ]; then mkdir -p "$(dirname "$LREPO")" && mv "$OLD" "$LREPO"; fi
[ "$(id -u)" -eq 0 ] || { echo "Bitte mit sudo starten." >&2; exit 1; }
NPROC=$(nproc)
export DEBIAN_FRONTEND=noninteractive DEB_BUILD_OPTIONS="nocheck parallel=$NPROC"
export DEBEMAIL="Rekindle OS <190751654+halvar20000@users.noreply.github.com>"
mkdir -p "$W" "$LREPO"

refresh_local() {
    (cd "$LREPO" && dpkg-scanpackages --multiversion . /dev/null 2>/dev/null > Packages)
    apt-get update -q -o Dir::Etc::sourcelist=/etc/apt/sources.list.d/rekindle-cf-local.sources \
        -o Dir::Etc::sourceparts=- -o APT::Get::List-Cleanup=0 >/dev/null 2>&1 || true
}
cat > /etc/apt/sources.list.d/rekindle-cf-local.sources <<EOT
# Rekindle (tools/asahi-cutefish-build.sh): Cutefish, auf diesem Mac für $(. /etc/os-release; echo "$VERSION_CODENAME") gebaut
Types: deb
URIs: file:$LREPO
Suites: ./
Trusted: yes
EOT
cat > /etc/apt/preferences.d/zz-rekindle-cf-local.pref <<EOT
Package: *
Pin: origin ""
Pin-Priority: 990
EOT
refresh_local

# Quellpakete: aus allen Cutefish-Binärpaketen (FREEZE.txt + von Rekindle gebaute)
BINS="$(grep -v '^#' "$REPO/packages/cutefish-freeze/FREEZE.txt" | awk '{print $1}') cutefish-settings cutefish-terminal"
SRCS=""
for b in $BINS; do
    s=$(apt-cache showsrc "$b" 2>/dev/null | awk '/^Package:/{print $2; exit}')
    [ -n "$s" ] || { echo "  keine Quelle für $b"; continue; }
    case " $SRCS " in *" $s "*) ;; *) SRCS="$SRCS $s" ;; esac
done
[ "${WEBKIT:-0}" = 1 ] || SRCS=$(echo "$SRCS" | tr ' ' '\n' | grep -vx 'cutefish-webkit' | tr '\n' ' ')
echo "Cutefish-Quellpakete:$SRCS"

needs_build() {   # 0 = mindestens ein Binärpaket der Quelle lässt sich nicht installieren
    local s=$1 b
    for b in $(apt-cache showsrc "$s" | awk -F': ' '/^Binary:/{gsub(/,/,""); print $2; exit}'); do
        case "$b" in *-dbgsym) continue ;; esac
        apt-cache show "$b" >/dev/null 2>&1 || continue
        apt-get install -s -q "$b" >/dev/null 2>&1 || return 0
    done
    return 1
}

build_src() {   # build_src <quelle>: 0 = gebaut, 2 = Bauabhängigkeiten (noch) nicht erfüllbar, 1 = Fehler
    local s=$1; local d="$W/$s"
    rm -rf "$d"; mkdir -p "$d"
    (cd "$d" && apt-get source -q "$s" >/dev/null 2>&1) || { echo "    keine Quelle"; return 1; }
    local dir; dir=$(find "$d" -mindepth 1 -maxdepth 1 -type d | head -1)
    apt-get build-dep -s -q "$dir" >/dev/null 2>&1 || return 2
    apt-get build-dep -y -q "$dir" >"$d/build-dep.log" 2>&1 || return 2
    local v; v=$(cd "$dir" && dpkg-parsechangelog -S Version)
    { printf '%s (%s+asahi1) unstable; urgency=medium\n\n  * Rekindle: für %s neu gebaut (Apple Silicon).\n\n -- %s  %s\n\n' \
        "$s" "$v" "$(. /etc/os-release; echo "$VERSION_CODENAME")" "$DEBEMAIL" "$(date -R)"; cat "$dir/debian/changelog"; } > "$d/cl" \
        && mv "$d/cl" "$dir/debian/changelog"
    if (cd "$dir" && dpkg-buildpackage -us -uc -b) >"$d/build.log" 2>&1; then
        find "$d" -maxdepth 1 -name '*.deb' ! -name '*-dbgsym_*' -exec mv {} "$LREPO/" \;
        refresh_local
        return 0
    fi
    tail -20 "$d/build.log"; return 1
}

PENDING=""
for s in $SRCS; do needs_build "$s" && PENDING="$PENDING $s"; done
echo "Neu zu bauen:${PENDING:- nichts}"
FAILED=""; pass=0
while [ -n "${PENDING// /}" ]; do
    pass=$((pass + 1)); NEXT=""; progress=0
    for s in $PENDING; do
        echo "  [$pass] $s …"
        build_src "$s"; rc=$?
        case $rc in
            0) echo "    ok"; progress=1 ;;
            2) echo "    wartet auf Bauabhängigkeiten"; NEXT="$NEXT $s" ;;
            *) echo "    FEHLER (Log: $W/$s/build.log)"; FAILED="$FAILED $s" ;;
        esac
    done
    PENDING=$NEXT
    if [ "$progress" = 0 ] && [ -n "${PENDING// /}" ]; then
        for s in $PENDING; do
            echo "  Bauabhängigkeiten fehlen für $s:"
            d=$(find "$W/$s" -mindepth 1 -maxdepth 1 -type d | head -1)
            apt-get build-dep -s -q "$d" 2>&1 | grep -E "Depends|E:|not" | head -6 | sed 's/^/      /'
        done
        FAILED="$FAILED $PENDING"; break
    fi
done
apt-get update -q >/dev/null 2>&1 || true
echo "Lokal gebaut: $(find "$LREPO" -name '*.deb' | wc -l) Pakete in $LREPO"
[ -z "$FAILED" ] || { echo "NICHT gebaut:$FAILED"; exit 1; }
