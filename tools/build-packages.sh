#!/bin/bash
# Rekindle: alle Pakete für ein Release bauen, die in testing/pkg noch fehlen oder dort zu alt sind.
#   tools/build-packages.sh --check     nur zeigen, was fehlt
#   tools/build-packages.sh             bauen und nach testing/pkg/neu-<version> legen
# Als normaler Benutzer aufrufen (fragt nach dem sudo-Passwort). Bricht nichts halb ab: schlägt ein Paket fehl,
# geht es mit dem nächsten weiter, am Ende steht, was fehlt. Einfach erneut starten, Fertiges wird übersprungen.
# Braucht: git, debhelper, devscripts, dpkg-dev, xz-utils, curl und Internet. Danach: tools/apt-publish.sh
set -uo pipefail
CHECK=0; [ "${1:-}" = "--check" ] && CHECK=1
[ "$(id -u)" -ne 0 ] || { echo "Bitte ohne sudo aufrufen." >&2; exit 1; }
REPO=$(cd "$(dirname "$0")/.." && pwd)
VERSION=$(sed -n 's/^VERSION_ID="\(.*\)"/\1/p' "$REPO/packages/rekindle-release/os-release")
PKG="$REPO/testing/pkg"; OUT="$PKG/neu-$VERSION"
W=${W:-$HOME/rekindle-build/release-$VERSION}; LOGS="$W/log"
export DEBEMAIL=190751654+halvar20000@users.noreply.github.com DEBFULLNAME="Rekindle OS"
# rustup in ~/.cargo würde beim Bau von tiny-dfr das cargo von Debian verdecken
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin; export PATH
mkdir -p "$PKG" "$W" "$LOGS"

# Alle vorhandenen Pakete als „name version“
index() { find "$PKG" -name '*.deb' ! -name '*-dbgsym_*' -exec dpkg-deb -W --showformat='${Package} ${Version}\n' {} \; ; }
HAVE=$(index)
have() { grep -qxF "$1 $2" <<< "$HAVE"; }
MISSING=()
# todo <name> <version>: 0 = muss gebaut werden
todo() {
    if have "$1" "$2"; then return 1; fi
    MISSING+=("$1 $2"); echo "  fehlt: $1 $2"; [ "$CHECK" = 0 ]
}
# run <name> <befehl…>: Ausgabe ins Protokoll, bei Fehlern die letzten Zeilen zeigen
run() {
    local n=$1; shift
    echo "  baue $n … (Protokoll: $LOGS/$n.log)"
    if ( "$@" ) > "$LOGS/$n.log" 2>&1; then echo "  ok    $n"; return 0; fi
    echo "  FEHLER bei $n, letzte Zeilen:" >&2; tail -25 "$LOGS/$n.log" >&2; return 1
}
collect() { mkdir -p "$OUT"; find "$1" -maxdepth 1 -name '*.deb' ! -name '*-dbgsym_*' -exec cp {} "$OUT/" \; ; }

echo "== Rekindle OS $VERSION: Pakete in $PKG prüfen"
[ "$CHECK" = 1 ] || sudo -v || exit 1

# 1. Eigene Pakete (packages/*/debian). Gebaut wird in einer Kopie, damit das Repo sauber bleibt.
build_own() {   # <ordner>
    local d="$W/own/$1"
    rm -rf "$d"; mkdir -p "$d" && cp -a "$REPO/packages/$1" "$d/" && cd "$d/$1" || return 1
    sudo apt-get build-dep -y -q ./ && dpkg-buildpackage -us -uc -b
}
for c in "$REPO"/packages/*/debian/changelog; do
    n=$(basename "$(dirname "$(dirname "$c")")")
    [ "$n" = owntone ] && continue   # eigenes build.sh, unverändert seit 0.1
    v=$(dpkg-parsechangelog -l "$c" -S Version)
    need=0
    for b in $(sed -n 's/^Package: *//p' "$(dirname "$c")/control"); do todo "$b" "$v" && need=1; done
    [ "$need" = 1 ] && run "$n" build_own "$n" && collect "$W/own/$n"
done

# 2. Cutefish-Pakete mit Rekindle-Patches, Quelltext aus Git
SETTINGS_VER=1.0~git20261206163027.faf9f87-1+ci20261208060012   # steht nicht in FREEZE.txt
build_cutefish() {   # <paket> <eingefrorene version>
    VER=$2 "$REPO/tools/cutefish-source-from-git.sh" "$1" "$W/src-$1" &&
    sudo bash "$REPO/packages/$1/build.sh" "$W/src-$1" "$W/work-$1"
}
for n in cutefish-compositor cutefish-filemanager cutefish-settings; do
    v=$(awk -v p="$n" '$1==p{print $2}' "$REPO/packages/cutefish-freeze/FREEZE.txt")
    [ "$n" = cutefish-settings ] && v=$SETTINGS_VER
    rev=$(sed -n 's/^REV=\([0-9]*\).*/\1/p' "$REPO/packages/$n/build.sh")
    todo "$n" "$v+rekindle$rev" && run "$n" build_cutefish "$n" "$v" && collect "$W/work-$n"
done

# 3. tiny-dfr (Touch Bar) mit Rekindle-Patches, Quelltext aus Debian
TDFR=0.3.5-2; TDFR_REV=4
build_tinydfr() {
    if ! apt-cache showsrc rust-tiny-dfr 2>/dev/null | grep -qx "Version: $TDFR"; then
        printf 'Types: deb-src\nURIs: http://deb.debian.org/debian\nSuites: trixie\nComponents: main\nSigned-By: /usr/share/keyrings/debian-archive-keyring.gpg\n' \
            | sudo tee /etc/apt/sources.list.d/rekindle-deb-src.sources >/dev/null
        sudo apt-get update -q
    fi
    rm -rf "$W/tiny-dfr"; mkdir -p "$W/tiny-dfr" && cd "$W/tiny-dfr" || return 1
    apt-get source -q "rust-tiny-dfr=$TDFR" && cd rust-tiny-dfr-*/ || return 1
    local p
    for p in rekindle-t1-ibridge rekindle-keyd-fn rekindle-keyd-fn-evdev rekindle-touchid-hint; do
        cp "$REPO/packages/tiny-dfr/$p.diff" debian/patches/ && echo "$p.diff" >> debian/patches/series || return 1
    done
    dch -v "$TDFR+rekindle$TDFR_REV" -D trixie "Rekindle OS: T1-Touch-Bar, Fn über keyd, Touch-ID-Hinweis." &&
    sudo apt-get build-dep -y -q . && sudo apt-get install -y -q cargo rustc && dpkg-buildpackage -us -uc -b
}
todo tiny-dfr "$TDFR+rekindle$TDFR_REV" && run tiny-dfr build_tinydfr && collect "$W/tiny-dfr"

# 4. rclone (für rekindle-icloud) als fertiges Paket
todo rclone "$(sed -n 's/^VER=//p' "$REPO/packages/rclone/fetch.sh")" && mkdir -p "$OUT" \
    && run rclone sh "$REPO/packages/rclone/fetch.sh" "$OUT"

# 5. Ergebnis
HAVE=$(index); STILL=()
for m in "${MISSING[@]}"; do have "${m% *}" "${m##* }" || STILL+=("$m"); done
# Diese Pakete werden hier nicht gebaut, rekindle-hwsetup und das ISO brauchen sie aber (Stand 0.1 genügt)
for n in cutefish-installer cutefish-terminal open-quickshare artcraft-launcher rekindle-t1-touchid owntone \
         fprintd libpam-fprintd libfprint-2-2; do
    grep -q "^$n " <<< "$HAVE" || STILL+=("$n (altes Paket aus testing/pkg von 0.1)")
done
echo
if [ ${#STILL[@]} -eq 0 ]; then
    echo "== Alle Pakete für Rekindle OS $VERSION sind da. Weiter mit: tools/apt-publish.sh"
else
    echo "== Es fehlen noch:"; printf '   %s\n' "${STILL[@]}"
    [ "$CHECK" = 1 ] && echo "   Bauen mit: tools/build-packages.sh"
    exit 1
fi
