#!/bin/sh
# Rekindle: Paketarchiv aus allen fertigen Paketen unter testing/pkg neu aufbauen und signieren.
#   tools/apt-publish.sh [Zielordner]   (Standard: ../rekindle-apt neben dem Repo)
# Der private Signierschlüssel liegt in ../os-private/apt-signing (nicht im Repo).
set -e
REPO=$(cd "$(dirname "$0")/.." && pwd)
OUT=${1:-$(dirname "$REPO")/rekindle-apt}
export GNUPGHOME=${GNUPGHOME:-$(dirname "$REPO")/os-private/apt-signing}
[ -d "$GNUPGHOME" ] || { echo "Signierschlüssel fehlt: $GNUPGHOME" >&2; exit 1; }
DB=$(mktemp -d)
trap 'rm -rf "$DB"' EXIT
mkdir -p "$OUT"
RR="reprepro --silent -b $REPO/apt --outdir $OUT --dbdir $DB"
# Frisch aufbauen: alter Stand raus, alle Pakete rein (je Paket gewinnt die höchste Version)
rm -rf "$OUT/dists" "$OUT/pool"
# APT_EXCLUDE=<datei>: Zeilen „paket version“, die NICHT ins Archiv sollen (build-iso.sh: schon im
# Live-System installierte Pakete). Debug-Pakete (*-dbgsym) kommen nie ins Archiv.
EXCL=${APT_EXCLUDE:-/dev/null}
find "$REPO/testing/pkg" -name '*.deb' ! -name '*-dbgsym_*' | sort | while read -r deb; do
    if [ "$EXCL" != /dev/null ] && grep -qxF "$(dpkg-deb -f "$deb" Package) $(dpkg-deb -f "$deb" Version)" "$EXCL"; then
        continue
    fi
    # Fremdpakete ohne Section/Priority (z. B. open-quickshare) bekommen Standardwerte
    extra=""
    [ -n "$(dpkg-deb -f "$deb" Section)" ] || extra="$extra -S utils"
    [ -n "$(dpkg-deb -f "$deb" Priority)" ] || extra="$extra -P optional"
    $RR $extra includedeb trixie "$deb" 2>&1 | grep -v -E "^(Exporting|Created directory)" || true
done
$RR export trixie
gpg --armor --export 1BDC86A065CA78DE9366F3791C9BBEFCBFF6D0A7 > "$OUT/rekindle-archive-keyring.asc"
echo "Archiv: $OUT"
$RR list trixie | sort
