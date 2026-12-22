#!/bin/bash
# Rekindle: fertiges ISO als Release veröffentlichen (GitHub-Entwurf + optional SourceForge).
#   tools/release.sh --check <rekindle.iso>                 nur prüfen, nichts hochladen
#   tools/release.sh <rekindle.iso>                         GitHub-Release als ENTWURF anlegen
#   SF_USER=<name> tools/release.sh <rekindle.iso>          zusätzlich auf SourceForge spiegeln
#
# Das ISO entsteht vorher mit tools/apt-publish.sh und tools/build-iso.sh.
# Der GitHub-Release bleibt ein Entwurf: erst nach dem Klick auf "Publish release" auf GitHub
# sehen ihn Besucher, und erst dann zeigt rekindleos.org/download.html den Download an.
# Braucht: gh (angemeldet), xorriso; für SourceForge rsync + SSH-Schlüssel bei SourceForge.
set -euo pipefail

CHECK_ONLY=0
if [ "${1:-}" = "--check" ]; then CHECK_ONLY=1; shift; fi
SRC=$(realpath "${1:?Aufruf: tools/release.sh [--check] <rekindle.iso>}")
REPO=$(cd "$(dirname "$0")/.." && pwd)
GH_REPO=${GH_REPO:-halvar20000/rekindle-os}
SF_PROJECT=${SF_PROJECT:-rekindle-os}
VERSION=$(sed -n 's/^VERSION_ID="\(.*\)"/\1/p' "$REPO/packages/rekindle-release/os-release")
TAG="v$VERSION"
NAME="rekindle-os-$VERSION-amd64.iso"
NOTES="$REPO/docs/release-notes/$VERSION.md"
DIST=${DIST:-$(dirname "$SRC")/release-$VERSION}
GH_LIMIT=$((2 * 1024 * 1024 * 1024))   # GitHub: jede Datei muss kleiner als 2 GiB sein

ok()   { echo "  ok    $*"; }
fail() { echo "  FEHLER $*" >&2; FAILED=1; }
FAILED=0

echo "== Prüfen: Rekindle OS $VERSION ($TAG)"
[ -n "$VERSION" ] && ok "Version $VERSION aus packages/rekindle-release/os-release" || fail "VERSION_ID nicht gefunden"
[ -f "$SRC" ] && ok "ISO gefunden: $SRC" || fail "ISO fehlt: $SRC"
SIZE=$(stat -c %s "$SRC")
echo "        Größe: $((SIZE / 1024 / 1024)) MB"
if [ "$SIZE" -lt "$GH_LIMIT" ]; then ok "kleiner als 2 GiB (GitHub-Grenze)"
else fail "größer als 2 GiB: GitHub nimmt die Datei nicht an. Nur SourceForge möglich (SF_USER setzen und Download-Seite anpassen)"; fi
VOLID=$(xorriso -indev "$SRC" -pvd_info 2>/dev/null | sed -n 's/^Volume Id *: *//p' | tr -d "'")
case "$VOLID" in
    REKINDLE_${VERSION//./_}) ok "Datenträgername $VOLID" ;;
    *) fail "Datenträgername ist '$VOLID', erwartet REKINDLE_${VERSION//./_} (altes ISO oder falsche Version?)" ;;
esac
for f in /live/filesystem.squashfs /.disk/info; do
    if xorriso -indev "$SRC" -find "$f" 2>/dev/null | grep -q .; then ok "enthält $f"; else fail "$f fehlt im ISO"; fi
done
TMPINFO=$(mktemp -u)
if xorriso -osirrox on -indev "$SRC" -extract /.disk/info "$TMPINFO" >/dev/null 2>&1; then
    echo "        $(cat "$TMPINFO")"; rm -f "$TMPINFO"
fi
AGE=$(( ($(date +%s) - $(stat -c %Y "$SRC")) / 86400 ))
echo "        gebaut: $(date -r "$SRC" '+%d.%m.%Y %H:%M')"
if [ "$AGE" -ge 1 ]; then
    echo "  WARNUNG das ISO ist $AGE Tag(e) alt. Neuere Änderungen auf main sind darin nicht enthalten."
fi
[ -f "$NOTES" ] && ok "Release-Notizen: docs/release-notes/$VERSION.md" || fail "Release-Notizen fehlen: $NOTES"
if [ "$CHECK_ONLY" = 0 ]; then
    command -v gh >/dev/null && gh auth status >/dev/null 2>&1 && ok "gh ist angemeldet" || fail "gh fehlt oder ist nicht angemeldet (gh auth login)"
    if gh release view "$TAG" -R "$GH_REPO" >/dev/null 2>&1; then
        fail "Release $TAG gibt es schon. Version in packages/rekindle-release erhöhen oder den alten Entwurf auf GitHub löschen"
    else ok "Release $TAG ist noch frei"; fi
    if [ -n "${SF_USER:-}" ]; then command -v rsync >/dev/null && ok "rsync für SourceForge" || fail "rsync fehlt"; fi
fi
[ "$FAILED" = 0 ] || { echo "== Abbruch, siehe FEHLER oben." >&2; exit 1; }
[ "$CHECK_ONLY" = 1 ] && { echo "== Prüfung bestanden. Hochladen mit: tools/release.sh $SRC"; exit 0; }

echo "== Dateien vorbereiten in $DIST"
mkdir -p "$DIST"
ln -f "$SRC" "$DIST/$NAME" 2>/dev/null || cp --reflink=auto "$SRC" "$DIST/$NAME"
(cd "$DIST" && sha256sum "$NAME" > "$NAME.sha256" && cat "$NAME.sha256")

echo "== GitHub: Release-Entwurf $TAG anlegen und ISO hochladen (dauert je nach Leitung)"
gh release create "$TAG" -R "$GH_REPO" --draft --target main \
    --title "Rekindle OS $VERSION (beta)" --notes-file "$NOTES" \
    "$DIST/$NAME" "$DIST/$NAME.sha256"
echo "   Entwurf: https://github.com/$GH_REPO/releases (oben, mit 'Draft' markiert)"

if [ -n "${SF_USER:-}" ]; then
    echo "== SourceForge: Spiegel hochladen"
    rsync -avP -e ssh "$DIST/$NAME" "$DIST/$NAME.sha256" \
        "$SF_USER@frs.sourceforge.net:/home/frs/project/$SF_PROJECT/$VERSION/"
    echo "   Ordner: https://sourceforge.net/projects/$SF_PROJECT/files/$VERSION/"
fi

cat <<EOT
== Fertig. Nächster Schritt von Hand:
   1. Den Entwurf auf GitHub öffnen, Text und Dateien ansehen.
   2. "Set as the latest release" anhaken (NICHT "pre-release", sonst zeigt die Website nichts an).
   3. "Publish release" klicken. Danach zeigt rekindleos.org/download.html den Download an.
EOT
